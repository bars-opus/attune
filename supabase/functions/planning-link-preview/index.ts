// planning-link-preview (spec §7.1). Called by the app after a Link block
// is saved ({block_id}) or a Wishlist wish with an address is saved
// ({item_id}, Planning workspace Round 2), with the user's JWT. Also adds a
// photo from a link to a photo block ({photo_block_id, url}, owner
// 2026-12-07): the picture is fetched the same guarded way, re-encoded and
// stored, then added AS the user. Membership and the 30/min rate limit are
// checked by planning_link_preview_target AS the user before anything is
// fetched; every fetch goes through guard.ts. A failure writes
// preview.status = 'failed' -- the block itself was saved long before.

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { decode, GIF, Image } from "https://deno.land/x/imagescript@1.3.0/mod.ts";
import type { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";
import { HttpError, jsonResponse, serviceRoleClient } from "../_shared/attune_auth.ts";
import { userScopedClient } from "../_shared/user_scoped_client.ts";
import { guardedFetch, PreviewError } from "./guard.ts";
import { imageDimensions, MAX_PREVIEW_PIXELS } from "./image_size.ts";
import { mergePreviews, oembedEndpoint, parseOembed } from "./oembed.ts";
import { type ParsedPreview, parsePreview } from "./og.ts";
import { resolvePhotoImage } from "./photo_link.ts";

const HTML_MAX_BYTES = 512 * 1024;
const OEMBED_MAX_BYTES = 64 * 1024;
const IMAGE_MAX_BYTES = 2 * 1024 * 1024;
const IMAGE_LONG_EDGE = 1200;
/// A photo from a link is a real photo (a Trips cover), so larger than a
/// preview; the pixel cap still guards the decode.
const PHOTO_MAX_BYTES = 5 * 1024 * 1024;
const PHOTO_LONG_EDGE = 2048;
/// Fewer pixels than a preview may have: a 5 MB photo decodes to far more
/// memory than a 2 MB preview image.
const PHOTO_MAX_PIXELS = 16_000_000;
const CACHE_TTL_MS = 7 * 24 * 60 * 60 * 1000;

interface Target {
  /// A Link block's id, or a wish's (item) id when `kind` is "item".
  block_id: string;
  kind: "block" | "item";
  url: string;
  relationship_id: string;
  entry_id: string;
}
interface CachedPreview {
  title: string | null;
  description: string | null;
  host: string;
  image_url: string | null;
}

function log(requestId: string, outcome: string, started: number, host: string | null) {
  // Host only -- never the full URL (it can carry tokens or personal paths).
  console.log(JSON.stringify({
    fn: "planning-link-preview", request_id: requestId, outcome,
    latency_ms: Date.now() - started, host,
  }));
}

async function sha256Hex(s: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s));
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, "0")).join("");
}

async function fetchOembed(endpoint: string): Promise<ParsedPreview> {
  const res = await guardedFetch(endpoint, { maxBytes: OEMBED_MAX_BYTES, accept: "json" });
  return parseOembed(new TextDecoder("utf-8", { fatal: false }).decode(res.body));
}

/// The site's oEmbed first where it has one we know (video and social
/// sites hide their tags from servers), then the page's own tags, then the
/// oEmbed link the page itself points to for anything still missing.
async function fetchPreview(url: string): Promise<ParsedPreview> {
  const endpoint = oembedEndpoint(url, Deno.env.get("META_OEMBED_TOKEN") || undefined);
  let found: ParsedPreview | null = null;
  if (endpoint) {
    try {
      found = await fetchOembed(endpoint);
      if (found.title && found.imageUrl) return found;
    } catch {
      found = null; // fall back to the page
    }
  }
  const page = await guardedFetch(url, { maxBytes: HTML_MAX_BYTES, accept: "html" });
  let parsed = parsePreview(new TextDecoder("utf-8", { fatal: false }).decode(page.body), page.url);
  if (found) parsed = mergePreviews(found, parsed);
  if ((!parsed.title || !parsed.imageUrl) && parsed.oembedUrl) {
    try {
      parsed = mergePreviews(parsed, await fetchOembed(parsed.oembedUrl));
    } catch {
      // keep what the page gave
    }
  }
  return parsed;
}

async function loadPreview(service: SupabaseClient, url: string): Promise<CachedPreview> {
  // v2: previews made before oEmbed (e.g. YouTube's consent page) are not reused.
  const urlHash = await sha256Hex(`v2|${url}`);
  const { data: cached } = await service.from("planning_link_previews")
    .select("preview, fetched_at").eq("url_hash", urlHash).maybeSingle();
  if (cached && Date.now() - Date.parse(cached.fetched_at) < CACHE_TTL_MS) {
    return cached.preview as CachedPreview;
  }
  const parsed = await fetchPreview(url);
  const preview: CachedPreview = {
    title: parsed.title,
    description: parsed.description,
    host: new URL(url).hostname,
    image_url: parsed.imageUrl,
  };
  await service.from("planning_link_previews")
    .upsert({ url_hash: urlHash, preview, fetched_at: new Date().toISOString() });
  return preview;
}

/// Re-encodes [bytes] as a JPEG no longer than [longEdge] on its long side
/// (metadata dropped) and stores it at [path] in planning-media.
async function encodeAndStore(
  service: SupabaseClient,
  path: string,
  bytes: Uint8Array,
  longEdge: number,
  maxPixels = MAX_PREVIEW_PIXELS,
): Promise<string> {
  // A small file can declare a canvas that exhausts memory when decoded.
  const size = imageDimensions(bytes);
  if (!size || size.width * size.height > maxPixels) throw new PreviewError("image_too_big");
  let decoded;
  try {
    // First frame only: an animation's frames are never all decoded.
    decoded = await decode(bytes, true);
  } catch {
    throw new PreviewError("bad_image"); // a format the decoder can't read (WebP, say)
  }
  let image = (decoded instanceof GIF ? decoded[0] : decoded) as Image;
  if (Math.max(image.width, image.height) > longEdge) {
    image = image.width >= image.height
      ? image.resize(longEdge, Image.RESIZE_AUTO)
      : image.resize(Image.RESIZE_AUTO, longEdge);
  }
  const jpeg = await image.encodeJPEG(80);
  const { error } = await service.storage.from("planning-media")
    .upload(path, jpeg, { contentType: "image/jpeg", upsert: false });
  if (error) throw error;
  return path;
}

/// Downloads the preview image through the guard and stores a re-encoded
/// JPEG copy in this couple's folder (never shared across couples).
async function storeImage(service: SupabaseClient, target: Target, imageUrl: string): Promise<string> {
  const res = await guardedFetch(imageUrl, { maxBytes: IMAGE_MAX_BYTES, accept: "image" });
  return encodeAndStore(
    service,
    `${target.relationship_id}/${target.entry_id}/preview-${crypto.randomUUID()}.jpg`,
    res.body,
    IMAGE_LONG_EDGE,
  );
}

/// Failure codes a photo-from-link caller may see as they are.
const PHOTO_SAID = new Set(["too_large", "image_too_big"]);

/// "planning:not_found" → "not_found"; null for anything else.
function planningCode(message: string): string | null {
  return message.startsWith("planning:") ? message.slice("planning:".length) : null;
}

/// A photo from a link: checked AS the user (membership, room, rate
/// limit), fetched through the guard, stored, then added AS the user so
/// add_planning_photo's own rules apply. Answers {ok: true, block} or
/// {ok: false, code}.
async function photoFromLink(req: Request, requestId: string, started: number, blockId: string, url: unknown) {
  if (typeof url !== "string" || url.length === 0) throw new HttpError("url required", 400);
  let host: string | null = null;
  try {
    host = new URL(url).hostname;
  } catch {
    host = null;
  }
  const { client } = await userScopedClient(req);
  const { data, error } = await client.rpc("planning_photo_link_target", { p_block_id: blockId, p_url: url });
  if (error) {
    if (error.message === "planning:rate_limited") {
      log(requestId, "photo_rate_limited", started, host);
      return new Response(JSON.stringify({ error: "rate_limited" }), {
        status: 429,
        headers: { "Content-Type": "application/json", "Retry-After": "60" },
      });
    }
    // Every other refusal (not_found, inactive, limit_reached...) is an
    // expected answer, not a server error.
    const refused = planningCode(error.message);
    if (refused) {
      log(requestId, `photo_${refused}`, started, host);
      return jsonResponse({ ok: false, code: refused });
    }
    throw error;
  }
  const target = data as { relationship_id: string; entry_id: string; url: string };
  const service = serviceRoleClient();
  try {
    const bytes = await resolvePhotoImage(target.url, {
      fetchImage: async (u) => (await guardedFetch(u, { maxBytes: PHOTO_MAX_BYTES, accept: "image" })).body,
      pageImage: async (u) => (await fetchPreview(u)).imageUrl,
    });
    const path = await encodeAndStore(
      service,
      `${target.relationship_id}/${target.entry_id}/link-${crypto.randomUUID()}.jpg`,
      bytes,
      PHOTO_LONG_EDGE,
      PHOTO_MAX_PIXELS,
    );
    const added = await client.rpc("add_planning_photo", { p_block_id: blockId, p_path: path });
    if (added.error) {
      await service.storage.from("planning-media").remove([path]).then(() => {}, () => {});
      // The partner deleted the block, or filled it, while this fetched.
      const refused = planningCode(added.error.message);
      if (refused) {
        log(requestId, `photo_${refused}`, started, host);
        return jsonResponse({ ok: false, code: refused });
      }
      throw added.error;
    }
    log(requestId, "photo_ok", started, host);
    return jsonResponse({ ok: true, block: added.data });
  } catch (e) {
    if (e instanceof PreviewError) {
      log(requestId, `photo_${e.code}`, started, host);
      // An address that gave no usable picture is an expected outcome. Only
      // size is worth telling apart; network details (dns_failed,
      // blocked_address...) stay in the log, never with the caller.
      return jsonResponse({ ok: false, code: PHOTO_SAID.has(e.code) ? e.code : "no_image" });
    }
    throw e;
  }
}

/// Writes the preview through the block's or the wish's setter.
function setPreview(service: SupabaseClient, target: Target, preview: Record<string, unknown>) {
  return target.kind === "item"
    ? service.rpc("set_planning_wish_preview", { p_item_id: target.block_id, p_url: target.url, p_preview: preview })
    : service.rpc("set_planning_link_preview", { p_block_id: target.block_id, p_url: target.url, p_preview: preview });
}

serve(async (req) => {
  const requestId = crypto.randomUUID();
  const started = Date.now();
  if (req.method === "OPTIONS") return jsonResponse({ ok: true });
  if (req.method !== "POST") return jsonResponse({ error: "method_not_allowed" }, 405);

  let host: string | null = null;
  let target: Target | null = null;
  const service = serviceRoleClient();
  try {
    const body = await req.json().catch(() => ({}));
    if (typeof body.photo_block_id === "string") {
      return await photoFromLink(req, requestId, started, body.photo_block_id, body.url);
    }
    const blockId = typeof body.block_id === "string" ? body.block_id : null;
    const itemId = typeof body.item_id === "string" ? body.item_id : null;
    if (!blockId && !itemId) throw new HttpError("block_id or item_id required", 400);

    const { client } = await userScopedClient(req);
    const { data, error } = itemId
      ? await client.rpc("planning_wish_preview_target", { p_item_id: itemId })
      : await client.rpc("planning_link_preview_target", { p_block_id: blockId });
    if (error) {
      if (error.message === "planning:rate_limited") {
        log(requestId, "rate_limited", started, null);
        return new Response(JSON.stringify({ error: "rate_limited" }), {
          status: 429,
          headers: { "Content-Type": "application/json", "Retry-After": "60" },
        });
      }
      if (error.message === "planning:not_found") throw new HttpError("not_found", 404);
      throw error;
    }
    target = itemId
      ? { ...(data as Omit<Target, "block_id" | "kind">), block_id: (data as { item_id: string }).item_id, kind: "item" }
      : { ...(data as Omit<Target, "kind">), kind: "block" };
    try {
      host = new URL(target.url).hostname;
    } catch {
      host = null;
    }

    const preview = await loadPreview(service, target.url);
    const text = { status: "ok", title: preview.title, description: preview.description, host: preview.host };
    const { data: applied } = await setPreview(service, target, text);

    // The text preview is already visible; the image is a best-effort extra.
    if (applied && preview.image_url) {
      try {
        const path = await storeImage(service, target, preview.image_url);
        const { data: kept } = await setPreview(service, target, { ...text, image_path: path });
        if (!kept) await service.storage.from("planning-media").remove([path]);
      } catch (e) {
        log(requestId, `image_${e instanceof PreviewError ? e.code : "failed"}`, started, host);
      }
    }
    log(requestId, "ok", started, host);
    return jsonResponse({ ok: true });
  } catch (e) {
    if (e instanceof HttpError) {
      log(requestId, `http_${e.status}`, started, host);
      return jsonResponse({ error: e.message }, e.status);
    }
    const code = e instanceof PreviewError ? e.code : "error";
    if (target) {
      await setPreview(service, target, { status: "failed", host }).then(() => {}, () => {});
    }
    log(requestId, code, started, host);
    // A failed preview is an expected outcome, not a server error.
    return e instanceof PreviewError ? jsonResponse({ ok: false, code }) : jsonResponse({ error: "internal" }, 500);
  }
});
