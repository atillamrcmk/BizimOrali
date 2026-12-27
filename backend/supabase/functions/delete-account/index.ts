// Hesap silme: veritabanını hazırla -> dosyaları sil -> auth kullanıcısını sil (kalanlar cascade).
// Adımlar tekrar çalıştırılabilir; yarıda kalırsa kullanıcı işlemi yeniden başlatabilir.
import { json, removeFiles, serviceClient, type StoredFile, userClient } from "../_shared/clients.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { code: "method_not_allowed" });
  try {
    const { data: { user } } = await userClient(req).auth.getUser();
    if (!user) return json(401, { code: "unauthenticated" });
    const body = await req.json().catch(() => ({}));
    if (body.confirm !== true) return json(400, { code: "confirmation_required" });

    const admin = serviceClient();
    const { data: files, error } = await admin.rpc("service_prepare_account_deletion", { p_user_id: user.id });
    if (error) throw error;
    await removeFiles(admin, (files ?? []) as StoredFile[]);
    const { error: deleteError } = await admin.auth.admin.deleteUser(user.id);
    if (deleteError) throw deleteError;
    return json(200, { deleted: true });
  } catch (e) {
    console.error("delete-account", e instanceof Error ? e.message : JSON.stringify(e));
    return json(500, { code: "server_error" });
  }
});
