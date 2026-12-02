# Kalp Bekçisi (Heart Defender)

Godot 4.7 ile yapılmış 2D savunma oyunu.

## Oynamak (derlemeye gerek yok)

Hazır Windows sürümü:

1. **En kolay: [KalpBekcisi.exe indir (105 MB)](https://github.com/serhanardadursunees-collab/HeartDefender/releases/download/v1.0/KalpBekcisi.exe)** — inen dosyaya çift tıkla, oyun açılır. Kurulum/zip yok.
   - Chrome/Edge "bu tür dosya indirilemez" derse: **İndirmeyi sürdür / Keep**.
   - Windows SmartScreen uyarısı çıkarsa: **Daha fazla bilgi → Yine de çalıştır**.
2. Alternatif: **[KalpBekcisi-win64.zip (37 MB)](https://github.com/serhanardadursunees-collab/HeartDefender/releases/download/v1.0/KalpBekcisi-win64.zip)** veya depodaki `build/KalpBekcisi-win64.zip`.

> **Önemli:** Depodaki `build/KalpBekcisi.exe` Git LFS ile saklıyor. GitHub'ın **"Download ZIP"** butonu veya LFS kurulu olmayan bir `git clone` bu dosyayı 105 MB'lık oyun yerine **130 baytlık bir metin dosyası** olarak indirir — o zaman Windows "Bu uygulama bu bilgisayarda çalışamıyor" der. Doğru dosya 105.4 MB olmalı; 130 bayt görüyorsan yanlış dosyayı indirmişsin.
> Exe'yi dosya listesinden tek tek indireceksen: dosyaya tıkla → sağ üstteki **Download** butonu.
> Git ile klonlayacaksan: `git lfs install` → `git clone <repo>`.

## Kontroller

| Tuş | İşlev |
| --- | --- |
| `A` / `Sol` | Sola |
| `D` / `Sağ` | Sağa |
| `W` / `Yukarı` | Yukarı |
| `S` / `Aşağı` | Aşağı |
| `Space` / `R` | Ateş / yeniden başlat |

## Kaynaktan çalıştırma

1. Godot 4.7 (Forward+ renderer) kur.
2. `project.godot` dosyasını Godot'da aç.
3. **F5** ile çalıştır.

Yeniden derleme için `export_presets.cfg` içindeki **Windows Desktop** preset'i hazır; export çıktısı `build/KalpBekcisi.exe` olarak ayarlı. Godot'un export template'leri kurulu olmalı.

Not: `addons/godot_ai/` (editör eklentisi) depoya dahil değil. Editörde açarken `_mcp_game_helper` autoload / eklenti uyarısı görürsen **Project > Project Settings > Autoload** altından o satırı silebilirsin; oyunun çalışmasını etkilemez.
