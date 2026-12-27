# İl / ilçe veri kaynağı

- **Kaynak:** TürkiyeAPI v1 (`https://api.turkiyeapi.dev/v1/provinces`, depo: `ubeydeozdmr/turkiye-api`), MIT lisansı. Alındığı tarih: 27.12.2026.
- **Kapsam:** 81 il, 973 ilçe. İlçe `id` değerleri kaynağın kararlı kimlikleridir.
- **Çapraz kontrol:** Wikidata'nın (CC0) "Türkiye'nin ilçesi" kayıtlarıyla karşılaştırıldı. 617 ilçe adı birebir eşleşti. Kalan farkların incelenen kısmı adlandırmadan geliyor ("Merkez" / "Bilecik (ilçe)" gibi) veya Wikidata'nın plaka eşlemesinden kaynaklanıyor. Resmî İçişleri Bakanlığı listesiyle satır satır karşılaştırma **yapılmadı**; canlıya çıkmadan önce önerilir.

Veriyi güncelledikten sonra `node backend/scripts/generate_data.mjs` çalıştırın.
