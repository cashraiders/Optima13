import { createServer } from "node:http";
import { pathToFileURL } from "node:url";
import guide from "./functions/handbook.ts";
import batch from "./functions/batch-plan.ts";
import worksheet from "./functions/worksheets.ts";

/** Local transport for running the same Fetch handlers that Netlify bundles. */
export function createCounterLoopback() {
  return createServer(async (req, res) => {
    try {
      const url = new URL(req.url, "http://127.0.0.1");
      const chunks = [];
      let size = 0;
      for await (const chunk of req) {
        size += chunk.length;
        if (size > 1024) { res.writeHead(413).end(); return; }
        chunks.push(chunk);
      }
      const request = new Request(url, { method: req.method, headers: req.headers,
        body: chunks.length ? Buffer.concat(chunks) : undefined });
      let response;
      switch (url.pathname) {
      case "/api/v1/batch-plan": response = await batch(request); break;
      case "/api/v1/handbook.json": response = await guide(request); break;
      default:
        response = url.pathname.startsWith("/api/v1/plans/") ? worksheet(request) : new Response(null, { status: 404 });
      }
      res.writeHead(response.status, Object.fromEntries(response.headers));
      res.end(Buffer.from(await response.arrayBuffer()));
    } catch { res.writeHead(500).end(); }
  });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const port = Number(process.argv[2] || 8765);
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new RangeError("Choose a port from 1 to 65535.");
  createCounterLoopback().listen(port, "127.0.0.1");
}
