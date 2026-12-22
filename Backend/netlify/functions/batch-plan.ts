import { planService, readBatchInput } from "../../service/sushi-cadence.ts";

export const config = { path: "/api/v1/batch-plan" };
const headers = { "Cache-Control": "no-store", "X-Content-Type-Options": "nosniff" };

function problem(status: number, message: string): Response {
  return Response.json({ error: message }, { status, headers });
}

/** Only an anonymous, bounded worksheet is accepted. Bodies never enter logs or storage. */
export default async function handleBatch(request: Request): Promise<Response> {
  if (request.method !== "POST") return new Response(null, { status: 405, headers: { Allow: "POST" } });
  if (request.headers.get("content-type")?.split(";")[0].trim().toLowerCase() !== "application/json") {
    return problem(415, "Send the worksheet as application/json.");
  }
  if (Number(request.headers.get("content-length")) > 1024) return problem(413, "Worksheet exceeds 1 KiB.");
  const reader = request.body?.getReader();
  if (!reader) return problem(400, "A JSON worksheet is required.");
  const decoder = new TextDecoder("utf-8", { fatal: true });
  let bytes = 0, text = "";
  try {
    while (true) {
      const chunk = await reader.read();
      if (chunk.done) break;
      bytes += chunk.value.length;
      if (bytes > 1024) { await reader.cancel(); return problem(413, "Worksheet exceeds 1 KiB."); }
      text += decoder.decode(chunk.value, { stream: true });
    }
    text += decoder.decode();
    const input = readBatchInput(JSON.parse(text));
    if (!input) return problem(422, "Choose maki, uramaki or temaki, 1–48 rolls and 1–4 staffed mats.");
    return Response.json(planService(input), { headers });
  } catch {
    return problem(400, "Worksheet must be valid UTF-8 JSON.");
  } finally { reader.releaseLock(); }
}
