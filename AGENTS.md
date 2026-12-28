# Aturan AI Agent untuk Zenoo.GG

## Wajib
1. Jangan edit main.lua atau core/ui_adapter.lua hanya untuk mendaftarkan fitur. Satu fitur = satu file di features/.
2. Semua koneksi, loop, thread, dan instance didaftarkan ke ctx.Maid atau maid dari ctx:EachCharacter.
3. Toggle OFF dan Unload tidak memanggil logic "matikan" kamu. Taruh restore nilai asli sebagai task Maid, didaftarkan setelah koneksinya.
4. Setelah membuat atau mengubah file di features/, cek sintaks (luau-compile). Perbarui manifest.json lokal jika diminta; di GitHub, Actions yang mengurus.
5. Jika user menempel log dari tab Diagnostics, perbaiki hanya modul yang disebut.

## Memproses inbox/ atau permintaan fitur baru

Folder:
- Link script luar atau hub lain: features/external/
- Game tertentu (PlaceId / GameId): features/games/<Id>/ plus field PlaceIds / GameIds
- Umum untuk semua game: features/universal/

Kontrol UI:
- Angka, jarak, kecepatan, intensitas, delay, FOV, skala: Slider (tambah Toggle jika perlu On/Off)
- Status aktif terus atau loop: Toggle
- Aksi sekali klik atau memuat script eksternal: Button
- Pilihan dari daftar tetap: Dropdown
- Teks bebas atau ID aset: Input
- Pintasan keyboard: Keybind

Nilai disimpan per (Name modul + Title elemen). Mengganti Title berarti setting lama hilang.
