import { assertEquals, assertRejects } from "https://deno.land/std@0.177.0/testing/asserts.ts";
import { PreviewError } from "./guard.ts";
import { resolvePhotoImage } from "./photo_link.ts";

const jpeg = new Uint8Array([0xff, 0xd8, 0xff]);

function deps(images: Record<string, Uint8Array>, pages: Record<string, string | null>) {
  const fetched: string[] = [];
  return {
    fetched,
    fetchImage: (url: string) => {
      fetched.push(url);
      const body = images[url];
      return body ? Promise.resolve(body) : Promise.reject(new PreviewError("wrong_type"));
    },
    pageImage: (url: string) => Promise.resolve(pages[url] ?? null),
  };
}

Deno.test("an image's own address: its bytes, no page read", async () => {
  const d = deps({ "https://i.example/beach.jpg": jpeg }, {});
  assertEquals(await resolvePhotoImage("https://i.example/beach.jpg", d), jpeg);
  assertEquals(d.fetched, ["https://i.example/beach.jpg"]);
});

Deno.test("a page (a Pinterest pin): its preview image", async () => {
  const pin = "https://www.pinterest.com/pin/123/";
  const d = deps({ "https://i.pinimg.com/736x/a.jpg": jpeg }, { [pin]: "https://i.pinimg.com/736x/a.jpg" });
  assertEquals(await resolvePhotoImage(pin, d), jpeg);
  assertEquals(d.fetched, [pin, "https://i.pinimg.com/736x/a.jpg"]);
});

Deno.test("a page with no image: no_image", async () => {
  const d = deps({}, { "https://a.example/": null });
  const e = await assertRejects(() => resolvePhotoImage("https://a.example/", d), PreviewError);
  assertEquals((e as PreviewError).code, "no_image");
});

Deno.test("any other failure stops at once (a blocked address is never retried as a page)", async () => {
  let pageRead = false;
  const e = await assertRejects(
    () =>
      resolvePhotoImage("https://10.0.0.1/x.jpg", {
        fetchImage: () => Promise.reject(new PreviewError("blocked_address")),
        pageImage: () => {
          pageRead = true;
          return Promise.resolve(null);
        },
      }),
    PreviewError,
  );
  assertEquals((e as PreviewError).code, "blocked_address");
  assertEquals(pageRead, false);
});

Deno.test("a page that refuses an image request (406, 403): read as a page", async () => {
  const pin = "https://www.pinterest.com/pin/9/";
  let first = true;
  const img = await resolvePhotoImage(pin, {
    fetchImage: (u) => {
      if (first) {
        first = false;
        return Promise.reject(new PreviewError("bad_response"));
      }
      return u === "https://i.pinimg.com/x.jpg" ? Promise.resolve(jpeg) : Promise.reject(new PreviewError("bad_response"));
    },
    pageImage: () => Promise.resolve("https://i.pinimg.com/x.jpg"),
  });
  assertEquals(img, jpeg);
});
