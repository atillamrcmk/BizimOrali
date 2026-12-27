import { createClient } from "npm:@supabase/supabase-js@2";

const env = (name: string) => {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Eksik ortam değişkeni: ${name}`);
  return value;
};
const options = { auth: { persistSession: false, autoRefreshToken: false } };

/** İsteği yapan kullanıcının yetkisiyle çalışır; RLS uygulanır. */
export const userClient = (req: Request) =>
  createClient(env("SUPABASE_URL"), env("SUPABASE_ANON_KEY"), {
    ...options,
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });

/** RLS'i atlar. Yalnızca yetki kontrolü yapıldıktan sonra kullanılmalıdır. */
export const serviceClient = () => createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"), options);

export const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });

export type StoredFile = { bucket_id: string; path: string };

export async function removeFiles(client: ReturnType<typeof serviceClient>, files: StoredFile[]) {
  const buckets = new Map<string, string[]>();
  for (const f of files) buckets.set(f.bucket_id, [...(buckets.get(f.bucket_id) ?? []), f.path]);
  for (const [bucket, paths] of buckets) {
    for (let i = 0; i < paths.length; i += 100) {
      const { error } = await client.storage.from(bucket).remove(paths.slice(i, i + 100));
      if (error) throw error;
    }
  }
}
