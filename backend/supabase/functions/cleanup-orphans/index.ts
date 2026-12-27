// 24 saatten eski, veritabanında karşılığı olmayan dosyaları siler. Zamanlanmış görev çağırır.
import { json, removeFiles, serviceClient, type StoredFile } from "../_shared/clients.ts";

Deno.serve(async (req) => {
  const secret = Deno.env.get("CLEANUP_SECRET");
  if (!secret || req.headers.get("x-cleanup-secret") !== secret) return json(401, { code: "unauthorized" });
  try {
    const admin = serviceClient();
    const { data, error } = await admin.rpc("service_list_orphan_objects", {});
    if (error) throw error;
    await removeFiles(admin, (data ?? []) as StoredFile[]);
    return json(200, { removed: (data ?? []).length });
  } catch (e) {
    console.error("cleanup-orphans", e instanceof Error ? e.message : JSON.stringify(e));
    return json(500, { code: "server_error" });
  }
});
