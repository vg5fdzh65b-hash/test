import assert from "node:assert/strict";
import test from "node:test";

async function render(path = "/") {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("test", `${process.pid}-${Date.now()}-${path}`);
  const { default: worker } = await import(workerUrl.href);

  return worker.fetch(
    new Request(`https://closer.example${path}`, {
      headers: { accept: "text/html", host: "closer.example" },
    }),
    {
      ASSETS: {
        fetch: async () => new Response("Not found", { status: 404 }),
      },
    },
    {
      waitUntil() {},
      passThroughOnException() {},
    },
  );
}

test("renders the Closer landing page with public resources", async () => {
  const response = await render();
  assert.equal(response.status, 200);
  const html = await response.text();

  assert.match(html, /Closer · A Daily Journey with God/);
  assert.match(html, /Download Closer/);
  assert.match(html, /apps\.apple\.com\/app\/closer-daily-journey-with-god\/id6797621396/);
  assert.match(html, /apple-itunes-app/);
  assert.match(html, /app-id=6797621396/);
  assert.match(html, /No account/);
  assert.match(html, /Get support/);
  assert.match(html, />Privacy</);
  assert.match(html, /https:\/\/closer\.example\/og\.png/);
  assert.doesNotMatch(html, /_vinext\/image/);
  assert.doesNotMatch(html, /codex-preview|SkeletonPreview|Starter Project/);
});

test("renders support, privacy, and accessibility routes", async () => {
  const supportResponse = await render("/support");
  const privacyResponse = await render("/privacy");
  const accessibilityResponse = await render("/accessibility");
  assert.equal(supportResponse.status, 200);
  assert.equal(privacyResponse.status, 200);
  assert.equal(accessibilityResponse.status, 200);

  const [support, privacy, accessibility] = await Promise.all([
    supportResponse.text(),
    privacyResponse.text(),
    accessibilityResponse.text(),
  ]);
  assert.match(support, /How can we help\?/);
  assert.match(support, /Send Beta Feedback/);
  assert.match(privacy, /Your reflections stay yours\./);
  assert.match(privacy, /Datenschutzerklärung/);
  assert.match(privacy, /No advertising tracking/);
  assert.match(accessibility, /A calm journey should be open to everyone\./);
  assert.match(accessibility, /Differentiate Without Color/);
  assert.match(accessibility, /Bedienungshilfen in Closer/);
});
