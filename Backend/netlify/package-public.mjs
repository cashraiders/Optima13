import { cp, mkdir } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { join } from "node:path";

const root = fileURLToPath(new URL("../", import.meta.url));
const output = join(root, "dist");
await mkdir(output, { recursive: true });
for (const filename of ["index.html", "privacy.html", "support.html", "counter.css", "_headers", "_redirects", "api"]) {
  await cp(join(root, filename), join(output, filename), { recursive: true });
}
