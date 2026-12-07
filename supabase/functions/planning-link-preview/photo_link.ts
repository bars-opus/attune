// A photo from a link (owner 2026-12-07): the picture behind a web address
// for a photo block. The address may be the image itself, or a page with
// one (a Pinterest pin, a travel site): then the page's preview image.

import { PreviewError } from "./guard.ts";

export interface PhotoLinkDeps {
  /// The bytes at [url] when it answers with an image; throws
  /// PreviewError("wrong_type") when it answers with something else.
  fetchImage(url: string): Promise<Uint8Array>;
  /// The page's preview image address, or null when it has none.
  pageImage(url: string): Promise<string | null>;
}

const PAGE_RETRY = new Set(["wrong_type", "bad_response"]);

/// The picture's bytes: the address's own image, else its page's preview
/// image. "no_image" when the page has none.
export async function resolvePhotoImage(url: string, deps: PhotoLinkDeps): Promise<Uint8Array> {
  try {
    return await deps.fetchImage(url);
  } catch (e) {
    // A page answers an image request with HTML, or refuses it outright
    // (406, 403...: bad_response): either way, read it as a page. Anything
    // else (a blocked address, a timeout) stops here.
    if (!(e instanceof PreviewError) || !PAGE_RETRY.has(e.code)) throw e;
  }
  const image = await deps.pageImage(url);
  if (!image) throw new PreviewError("no_image");
  return await deps.fetchImage(image);
}
