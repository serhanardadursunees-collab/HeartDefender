# Kalp Bekçisi (Heart Defender)

Godot 4.7 ile yapılmış 2D savunma oyunu.

## Oynamak (derlemeye gerek yok)

Hazır Windows sürümü:

1. `build/KalpBekcisi.exe` dosyasını indir (GitHub'da dosyaya tıkla → **Download**).
   - Dosya Git LFS ile saklandığı için 105 MB'lık gerçek exe olarak iner.
   - Alternatif olarak **Releases** sayfasından `KalpBekcisi-win64.zip` (37 MB) indirilebilir.
2. `KalpBekcisi.exe` dosyasını çalıştır. Kurulum gerekmez.

> Git ile klonlayacaksan önce Git LFS kurulu olmalı:
> `git lfs install` → `git clone <repo>`. Aksi halde exe yerine kısa bir LFS işaretçi dosyası iner.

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
