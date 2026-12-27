# Sözleşmeler

İstemci ile sunucunun ortak anlaşması. Sunucu ileride ASP.NET Core'a taşınırsa korunacak davranış burada yazar.

- [api/rpc.md](api/rpc.md): işlemler, yetki, hata kodları
- [schemas/](schemas/): cevap biçimleri (JSON Schema)

`backend/tests/contract.test.mjs` çalışan API'nin cevabını bu şemalarla karşılaştırır.

Değişiklik sırası: şema → migration → DTO → demo repository → testler. Alan eklemek uyumludur; alan silmek veya anlamını değiştirmek yeni bir fonksiyon adı ister, çünkü eski uygulama sürümleri telefonlarda yaşamaya devam eder.
