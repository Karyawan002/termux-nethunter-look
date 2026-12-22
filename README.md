# Termux NetHunter Look

Script untuk mengubah tampilan Termux menjadi gaya **Kali NetHunter**, **Ubuntu**, atau **Debian GNU/Linux**, tanpa root.

Yang diubah:

- Warna terminal (`~/.termux/colors.properties`)
- Font terminal Nerd Font pilihan: JetBrainsMono, FiraCode, Hack, atau UbuntuMono (`~/.termux/font.ttf`)
- Warna font pilihan: hijau neon, cyan, putih, kuning, merah, ungu, atau oranye
- Extra keys dan cursor (`~/.termux/termux.properties`)
- Logo Kali NetHunter penuh dari neofetch saat Termux dibuka, dengan spek HP di sampingnya (Android, model HP, chipset, CPU, kernel, RAM, storage, baterai, uptime)
- Perintah `spek` atau `jangkung` untuk menampilkan logo + spek lagi
- Prompt dua baris gaya Kali:

```text
┌──(Jangkung㉿nethunter)-[~]
└─$
```

- Alias: `ll`, `la`, `cls`, `update`, `debian`, `ubuntu`, `kali`

Opsional, script juga bisa memasang **Debian / Ubuntu / Kali asli** (userland Linux) di dalam Termux memakai `proot-distro`, tetap tanpa root.

> Catatan jujur: ini tampilan + userland Linux. Bukan kernel NetHunter, jadi fitur yang butuh kernel khusus/root seperti monitor mode Wi-Fi tidak akan aktif.

## Cara pakai di HP

Buka Termux, lalu jalankan satu perintah ini:

```bash
curl -fsSL https://raw.githubusercontent.com/Karyawan002/termux-nethunter-look/main/install.sh | bash
```

Lalu:

1. Pilih tema `1` untuk Kali NetHunter, `2` Ubuntu, atau `3` Debian, lalu pilih font dan warna font.
2. Nama tampilan bawaan adalah **Jangkung**; tekan Enter untuk memakainya.
3. Pilih distro jika mau Linux asli, atau `0` untuk tampilan saja.
4. Tutup Termux sepenuhnya, lalu buka lagi.

Cara manual tanpa installer:

```bash
git clone https://github.com/Karyawan002/termux-nethunter-look.git
cd termux-nethunter-look
bash termux-nethunter-look.sh
```

## Masuk ke Linux aslinya

Jika memilih memasang distro:

```bash
debian
# atau
ubuntu
# atau
kali
```

Keluar kembali ke Termux:

```bash
exit
```

Di dalam Debian/Ubuntu/Kali, pasang paket seperti biasa:

```bash
apt update
apt install -y neofetch htop curl wget git python3
```

## Kembalikan tampilan semula

Jalankan script lagi lalu pilih menu `4`. Backup tampilan lama disimpan di:

```text
~/.termux-nethunter-look-backup/
```
