// Yüklenen dosyanın gerçekten görsel olduğunu doğrular. Doğrulanmayan görsel onaylanamaz.
import { json, removeFiles, serviceClient, userClient } from "../_shared/clients.ts";
import { inspectImage, rejectionReason } from "../_shared/image.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { code: "method_not_allowed" });
  try {
    const { source, image_id } = await req.json().catch(() => ({}));
    if (!["business", "review"].includes(source) || typeof image_id !== "string") {
      return json(400, { code: "invalid_request" });
    }
    const business = source === "business";
    const table = business ? "business_images" : "review_images";
    const bucket = business ? "business-images" : "review-images";
    const columns = business ? "id, moderation_status, storage_path, thumbnail_path" : "id, moderation_status, storage_path";

    // Satırı kullanıcının kendi yetkisiyle okuyoruz: göremediği görseli doğrulatamaz.
    const { data: row } = await userClient(req).from(table).select(columns).eq("id", image_id).maybeSingle();
    const image = row as { storage_path: string; thumbnail_path?: string; moderation_status: string } | null;
    if (!image || image.moderation_status !== "pending") return json(404, { code: "not_found" });

    const admin = serviceClient();
    const paths = [image.storage_path, image.thumbnail_path].filter((p): p is string => !!p);
    for (const path of paths) {
      const { data: file, error } = await admin.storage.from(bucket).download(path);
      const reason = error || !file ? "file_missing" : rejectionReason(inspectImage(new Uint8Array(await file.arrayBuffer())));
      if (reason) {
        const { error: deleteError } = await admin.from(table).delete().eq("id", image_id);
        if (deleteError) throw deleteError;
        await removeFiles(admin, paths.map((p) => ({ bucket_id: bucket, path: p })));
        return json(422, { code: reason });
      }
    }
    const { error } = await admin.rpc("service_mark_image_validated", { p_source: source, p_image_id: image_id });
    if (error) throw error;
    return json(200, { validated: true });
  } catch (e) {
    console.error("validate-image", e instanceof Error ? e.message : JSON.stringify(e));
    return json(500, { code: "server_error" });
  }
});
