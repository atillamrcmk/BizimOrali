# Backend

Supabase: PostgreSQL + PostGIS, Auth, Storage, Edge Functions. İş kuralları ve yetki veritabanındadır.

```
supabase/migrations/   şema, RLS, RPC (sırayla uygulanır)
supabase/functions/    validate-image · delete-account · cleanup-orphans
supabase/templates/    Türkçe e-posta şablonları
supabase/tests/        pgTAP: yetki, iş kuralları, coğrafi arama
supabase/seed.sql      sentetik veri, YALNIZCA yerel
tests/                 HTTP testleri (Auth, RPC, Storage, Edge Functions)
scripts/               il/ilçe, kategori ve seed üreticisi
```

Başlatma: `scripts\start-backend.ps1`. Canlıya alma: [docs/SUPABASE_SETUP.md](../docs/SUPABASE_SETUP.md).

`supabase/config.jsonc` CLI yapılandırmasıdır. CLI 3 bu dosyayı `supabase/` kökünde aradığı için ayrı bir `config/` klasörü yoktur.
