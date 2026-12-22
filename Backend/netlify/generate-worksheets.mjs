import { writeFile } from "node:fs/promises";
import { styles, serviceWorksheet } from "../service/sushi-cadence.ts";

for (const style of styles) {
  const file = new URL("../api/v1/plans/" + style + ".json", import.meta.url);
  await writeFile(file, JSON.stringify(serviceWorksheet(style)) + "\n");
}
