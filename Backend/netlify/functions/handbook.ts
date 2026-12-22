import handbook from "../../api/v1/handbook.json" with { type: "json" };

const catalog = JSON.stringify(handbook);
const validator = crypto.subtle.digest("SHA-256", new TextEncoder().encode(catalog)).then(buffer =>
  '"' + Array.from(new Uint8Array(buffer), byte => byte.toString(16).padStart(2, "0")).join("") + '"');
const catalogHeaders = {
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "public, max-age=0, must-revalidate",
  "X-Content-Type-Options": "nosniff",
};

export const config = { path: "/api/v1/handbook.json" };

export default async function serveHandbook(request: Request): Promise<Response> {
  const etag = await validator;
  const headers = { ...catalogHeaders, ETag: etag };
  if (request.method !== "GET" && request.method !== "HEAD") {
    return new Response(null, { status: 405, headers: { Allow: "GET, HEAD" } });
  }
  const validators = (request.headers.get("if-none-match") || "").split(",").map(value => value.trim());
  if (validators.some(value => value === "*" || value.replace(/^W\//, "") === etag)) {
    return new Response(null, { status: 304, headers });
  }
  return new Response(request.method === "HEAD" ? null : catalog, { status: 200, headers });
}
