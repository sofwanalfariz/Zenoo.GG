# Zenoo.GG

GUI modular Roblox dengan WindUI. Fitur ditemukan otomatis dari folder features/.

## Jalankan

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Sofwanalfariz/Zenoo.GG/main/main.lua"))()
```

Repo harus public.

## Tambah fitur

| Jenis | Lokasi |
| --- | --- |
| Semua game | features/universal/nama.lua |
| Game tertentu | features/games/<id>/nama.lua |
| Link script luar | features/external/Nama.txt (isi satu URL) |

Salin file _template_*.example, push, lalu Actions memperbarui manifest.json.
File atau folder berawalan _ dilewati. Setelah push, jalankan `git pull` sebelum commit berikutnya.
Di dalam UI: Settings > Hot-Reload Modules.

Script di features/external/ adalah kode pihak ketiga yang bisa berubah kapan saja. Periksa sebelum dipakai.
Memakai exploit melanggar Terms of Use Roblox dan bisa membuat akun diban.
