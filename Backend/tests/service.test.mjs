import { test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createCounterLoopback } from "../netlify/local-counter.mjs";
import batch from "../netlify/functions/batch-plan.ts";
import guide from "../netlify/functions/handbook.ts";
import worksheet from "../netlify/functions/worksheets.ts";
import { planService, readBatchInput, serviceWorksheet, styles } from "../service/sushi-cadence.ts";

const site = "https://counter.test";
const standard = { style: "maki", rolls: 12, mats: 2 };
const post = (body, contentType = "application/json") => new Request(site + "/api/v1/batch-plan", {
  method: "POST", headers: { "content-type": contentType }, body,
});

test("one roll reaches the pass after all three operations", () => {
  const plan = planService({ style: "maki", rolls: 1, mats: 1 });
  assert.equal(plan.readySeconds, 108);
  assert.equal(plan.firstPlateSeconds, plan.readySeconds);
  assert.equal(plan.riceGrams, 90);
});

test("every supported batch balances finite mats and preserves the plate order", () => {
  for (const style of styles) {
    for (let rolls = 1; rolls <= 48; rolls++) {
      let previous = Infinity;
      for (let mats = 1; mats <= 4; mats++) {
        const result = planService({ style, rolls, mats });
        assert.ok(result.firstPlateSeconds <= result.readySeconds);
        assert.ok(result.boardDoneSeconds <= result.matsDoneSeconds);
        assert.ok(result.matsDoneSeconds < result.readySeconds);
        assert.ok(result.readySeconds <= previous);
        previous = result.readySeconds;
      }
    }
  }
});

test("invalid size, fractional counts, unknown styles and extra business fields are rejected", async () => {
  for (const input of [null, [], 1, {}, {...standard, mats:0}, {...standard, mats:5}, {...standard, rolls:49},
      {...standard, rolls:2.5}, {...standard, style:"custom"}, {...standard, ticket:"Window"}, {...standard, mats:"2"}]) {
    assert.equal(readBatchInput(input), undefined);
    assert.equal((await batch(post(JSON.stringify(input)))).status, 422);
  }
  assert.equal((await batch(post("{"))).status, 400);
  assert.equal((await batch(post("{}", "text/plain"))).status, 415);
  assert.equal((await batch(post(" ".repeat(1025)))).status, 413);
  assert.equal((await batch(new Request(site))).status, 405);
});

test("generated worksheets match the three prebuilt Drop responses byte for byte after decoding", async () => {
  for (const style of styles) {
    const live = worksheet(new Request(site + "/api/v1/plans/" + style + ".json"));
    const stored = JSON.parse(await readFile(new URL("../api/v1/plans/" + style + ".json", import.meta.url)));
    assert.deepEqual(await live.json(), stored);
    assert.deepEqual(stored, serviceWorksheet(style));
    assert.equal(stored.plans.length, 192);
  }
  assert.equal(worksheet(new Request(site + "/api/v1/plans/other.json")).status, 404);
  assert.equal(await worksheet(new Request(site + "/api/v1/plans/maki.json", {method:"HEAD"})).text(), "");
});

test("handbook supports HEAD, conditional reads and every shipped technique", async () => {
  const response = await guide(new Request(site));
  const bundled = JSON.parse(await readFile(new URL("../api/v1/handbook.json", import.meta.url)));
  assert.deepEqual(await response.json(), bundled);
  assert.equal(bundled.techniques.length, 12);
  const etag = response.headers.get("etag");
  assert.ok(etag);
  const revalidated = await guide(new Request(site, {headers: {"if-none-match": "W/" + etag}}));
  assert.equal(revalidated.status, 304);
  assert.equal(await revalidated.text(), "");
  assert.equal(await (await guide(new Request(site,{method:"HEAD"}))).text(), "");
  assert.equal((await guide(post("{}"))).status, 405);
});

test("HTTP client sends real batch and handbook requests to a loopback listener", async () => {
  const server = createCounterLoopback();
  await new Promise((resolve, reject) => server.once("error", reject).listen(0, "127.0.0.1", resolve));
  try {
    const origin = "http://127.0.0.1:" + server.address().port;
    const remote = await fetch(origin + "/api/v1/batch-plan", {
      method: "POST", headers: {"Content-Type": "application/json"}, body: JSON.stringify(standard),
    });
    assert.equal(remote.status, 200);
    assert.deepEqual(await remote.json(), planService(standard));
    assert.equal((await (await fetch(origin + "/api/v1/handbook.json")).json()).schemaVersion, 1);
  } finally { await new Promise(resolve => server.close(resolve)); }
});
