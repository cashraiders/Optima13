import { serviceWorksheet, styles } from "../../service/sushi-cadence.ts";

export const config = { path: "/api/v1/plans/:filename" };
export default function handleWorksheet(request: Request): Response {
  if (!["GET", "HEAD"].includes(request.method)) return new Response(null, { status: 405, headers: { Allow: "GET, HEAD" } });
  const filename = new URL(request.url).pathname.split("/").pop();
  const style = styles.find(candidate => filename === candidate + ".json");
  if (!style) return new Response(null, { status: 404 });
  const headers = { "Content-Type": "application/json", "Cache-Control": "public, max-age=3600" };
  return new Response(request.method === "HEAD" ? null : JSON.stringify(serviceWorksheet(style)), { headers });
}
