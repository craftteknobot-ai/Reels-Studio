# Reels Studio AI

Asisten AI lokal untuk membuat video Facebook Reels 9:16 (1080×1920, 30–60 detik) untuk halaman `salim1502`.
Alurnya: tulis ide → AI menulis naskah/storyboard → AI membuat gambar, suara narasi, dan teks layar → ffmpeg merender MP4.

## Cara menjalankan

1. Klik dua kali `jalankan-reels-studio.bat` (Windows), atau di terminal:

   ```bash
   cd reels-studio
   bun run dev
   ```

2. Buka `http://127.0.0.1:5188`.
3. Isi ide, pilih gaya visual, durasi, suara, lalu klik **Buat Naskah dengan AI**.
4. Periksa/edit naskah, klik **Render Video 9:16**. Tunggu selesai, lalu **Unduh MP4**.

Server hanya terbuka di komputer ini (127.0.0.1). Tidak ada login.

## Kunci API

Kunci Gemini dibaca otomatis dari `../.env.local` (file Guru Cakap) berurutan `GEMINI_API_KEY`, `GEMINI_API_KEY_2`, `GEMINI_API_KEY_3`.
Bila ingin kunci sendiri, salin `.env.example` menjadi `.env` di folder ini lalu isi `GEMINI_API_KEY`.

Model default (bisa diganti lewat `.env`):

| Bagian | Model | Catatan |
| --- | --- | --- |
| Naskah | `gemini-3.5-flash-lite` | Cepat (≈3 detik). Bisa diganti `GEMINI_TEXT_MODEL`. |
| Gambar | `gemini-nano-banana-3` | Butuh billing aktif di Google AI Studio. Bisa diganti `GEMINI_IMAGE_MODEL`. |
| Suara | `gemini-3.8-flash-tts` | Jalan di paket gratis. Bisa diganti `GEMINI_TTS_MODEL`. |

### Bila kunci Gemini masih gratis

Model gambar Gemini menolak permintaan (batas gratis 0). Aplikasi otomatis beralih ke **Pollinations gratis** (tanpa kunci):

- 1 gambar per 45 detik, jadi 6 gambar butuh ±5 menit.
- Gambar beresolusi 576×1024 (diperbesar ke 1080×1920) dengan watermark kecil di sudut.
- Naskah dan suara memakai Gemini (dengan cadangan gratis, lihat di bawah).

Untuk gambar CGI penuh dari Gemini (lebih cepat, lebih tajam, tanpa watermark): aktifkan billing di Google AI Studio, lalu render ulang.
Bisa juga paksa pilihan sumber gambar lewat `IMAGE_PROVIDER=auto|gemini|pollinations`.

### Bila semua kunci Gemini habis atau ditolak

Aplikasi tetap bisa jalan dengan jalur gratis tanpa kunci:

| Bagian | Cadangan gratis | Batas |
| --- | --- | --- |
| Naskah | Teks Pollinations (`text.pollinations.ai`). Layar menampilkan pemberitahuan biru bahwa naskah dibuat lewat jalur gratis. | 1 permintaan per 45 detik |
| Gambar | Gambar Pollinations | 1 gambar per 45 detik, ada watermark kecil |
| Suara | Edge TTS (`TTS_PROVIDER=auto` atau `edge`) | butuh internet, tanpa kunci |

Naskah cadangan memakai prompt ringkas dan dibersihkan dengan aturan yang sama (minimal 3 scene, gerakan valid, hashtag dirapikan). Untuk memakai Edge TTS di semua render, set `TTS_PROVIDER=edge` di `.env`.

### Paket lanjutan untuk HP

Folder `Lanjut-di-HP/` di induk proyek berisi `LANJUTKAN-DI-HP.md` (ringkasan status, konfigurasi, dan langkah berikutnya) serta `reels-studio-untuk-hp.zip` (kode sumber tanpa kunci rahasia dan tanpa video hasil).

## Biaya perkiraan (bila billing Gemini aktif)

- Gambar Nano Banana 3 ukuran 1K: sekitar $0,034 per gambar (harga per Desember 2026; cek halaman harga Google).
- Video 30 detik = 6 gambar ≈ $0,20. Video 60 detik = 9 gambar ≈ $0,30.
- Naskah dan suara memakai kuota Gemini gratis (batas laju berlaku).

## Isi video

- Format 1080×1920, 30 fps, MP4 H.264 + AAC.
- Tiap scene: gambar AI dengan gerakan kamera (zoom/geser), teks layar tebal (gaya Arial Black, kuning untuk hook), dan narasi suara AI.
- Durasi total dijaga 30–60 detik. Bila narasi terlalu panjang, tempo suara dipercepat otomatis.
- Ada nama halaman kecil di atas video (bisa dikosongkan).
- Caption dan hashtag siap disalin.

## Unggah ke Facebook (Graph API)

Setelah render selesai, kartu **Unggah ke Facebook** muncul di bawah pemutar video. Pilih mode dulu:

- **Draft dulu** (default): video diunggah ke Facebook sebagai draft. Video belum tayang ke publik. Anda memeriksa dan menerbitkannya dari Facebook → Meta Business Suite → Konten → Draft.
- **Langsung tayang**: video langsung dipublikasikan sebagai Reels di halaman.

Kedua mode mengunggah file `final.mp4` lengkap dengan caption dan hashtag.

### 1. Siapkan Page Access Token

1. Buka [developers.facebook.com](https://developers.facebook.com) dan buat aplikasi (tipe Business).
2. Di aplikasi, buka **Graph API Explorer** (atau Tools > Graph API Explorer), pilih aplikasi Anda.
3. Klik **Generate Access Token** dan setujui izin untuk halaman `salim1502`:
   - `pages_show_list`
   - `pages_read_engagement`
   - `pages_manage_posts`
   - `publish_video` (bila muncul di daftar izin)
4. Tukar token menjadi **Page Access Token** untuk halaman Anda (di Graph API Explorer pilih halaman di menu User or Page, atau panggil `GET /me/accounts`).
5. Disarankan memakai token berumur panjang (long-lived) agar tidak cepat kedaluwarsa.

### 2. Isi token di `.env`

Salin `.env.example` menjadi `.env` di folder `reels-studio`, lalu isi:

```env
FB_PAGE_ACCESS_TOKEN=token_halaman_anda
FB_PAGE_ID=id_halaman_salim1502
```

`FB_PAGE_ID` boleh dikosongkan; aplikasi akan mendeteksi ID dari token (`GET /me`). Anda juga bisa menaruh baris ini di `../.env.local` milik Guru Cakap. Setelah mengubah `.env`, **mulai ulang server**.

Jika token benar, header menampilkan chip biru `FB: nama halaman` dan tombol unggah aktif. Jika token bermasalah, muncul chip kuning `Token FB bermasalah` beserta alasannya.

### Cara kerja unggah (Graph API v27.0)

1. `POST /{page-id}/video_reels` dengan `upload_phase=start` → dapat `video_id` dan `upload_url`.
2. Kirim file `final.mp4` ke `upload_url` (host `rupload.facebook.com`) dengan header `Authorization: OAuth <token>`, `offset: 0`, `file_size`.
3. `POST /{page-id}/video_reels` dengan `upload_phase=finish`, `video_state=DRAFT` (mode draft) atau `PUBLISHED` (mode langsung tayang), `description` berisi caption + hashtag, dan `is_ai_generated=true`.
4. Mode langsung tayang: ambil `permalink_url` bila tersedia; tombol **Lihat postingan di Facebook** muncul. Mode draft: tombol **Buka Meta Business Suite** muncul (draft belum punya tautan publik).

Token hanya dipakai di server lokal dan tidak pernah dikirim ke browser. Batas Facebook: 30 Reels per halaman dalam 24 jam. Satu video yang sudah berhasil diunggah (draft atau tayang) tidak bisa diunggah ulang dari job yang sama (mencegah posting ganda).

## Mesin video AI Wan2.2 (opsional)

Folder `tools/Wan2.2` berisi kode sumber Wan2.2 (model video AI open-source dari Alibaba). Aplikasi bisa memakainya untuk membuat klip video pendek dari gambar tiap scene, menggantikan gerakan kamera biasa.

**Syarat keras (tidak bisa dilonggarkan di laptop ini):**

- GPU NVIDIA dengan **minimal 24 GB VRAM** untuk `ti2v-5B` (mis. RTX 4090) atau 80 GB untuk `i2v-A14B`.
- Python + PyTorch CUDA + dependensi `tools/Wan2.2/requirements.txt` (termasuk `flash_attn`).
- Bobot model dari Hugging Face / ModelScope, mis. `Wan-AI/Wan2.2-TI2V-5B` (belasan GB).
- Laptop tanpa GPU NVIDIA (mis. Intel HD Graphics) dan RAM 8 GB tidak bisa menjalankan model ini.

**Bila syarat terpenuhi (di PC ber-GPU NVIDIA):**

```bash
cd tools/Wan2.2
pip install -r requirements.txt
huggingface-cli download Wan-AI/Wan2.2-TI2V-5B --local-dir ./Wan2.2-TI2V-5B
```

Lalu isi di `reels-studio/.env`:

```env
VIDEO_ENGINE=wan
WAN_PYTHON=python
WAN_CKPT_DIR=tools/Wan2.2/Wan2.2-TI2V-5B
WAN_TASK=ti2v-5B
WAN_SIZE=704*1280
```

**Cara kerja di aplikasi:**

- Saat render, tiap scene memakai gambar AI sebagai gambar awal, lalu aplikasi memanggil `generate.py` Wan2.2 (image-to-video) untuk membuat klip pendek. Klip diulang, dipotong, dan diskalakan ke 1080×1920 30 fps agar pas dengan durasi scene, lalu digabung seperti biasa.
- Status kesiapan dicek di `/api/health` dan tampil di header: chip ungu **Video AI: Wan2.2 siap** atau kuning **Wan2.2: butuh GPU NVIDIA**. Arahkan kursor ke chip untuk melihat alasannya.
- Bila `VIDEO_ENGINE=wan` tetapi syarat belum lengkap (atau satu klip gagal), aplikasi otomatis kembali ke gerakan kamera biasa (slideshow) dan mencatat alasannya di job (`videoEngineNote`). Render tidak ikut gagal.

Pemakaian di aplikasi ini belum diuji dengan model Wan2.2 asli karena komputer ini tidak punya GPU NVIDIA dan ruang disk untuk bobot model. Yang sudah diuji: deteksi status dan pemanggilan perintah `generate.py` memakai Python tiruan.

## Klip video AI Agnes (gratis, cloud, tanpa GPU)

Alternatif Wan2.2 yang jalan di laptop biasa: tiap scene dibuat jadi klip video AI 4–12 detik (720P, 9:16) lewat layanan gratis Agnes AI. Komputasi di cloud; laptop hanya mengirim gambar scene dan mengunduh klip.

1. Ambil API key gratis di [platform.agnes-ai.com](https://platform.agnes-ai.com).
2. Isi di `reels-studio/.env`:

```env
VIDEO_ENGINE=agnes
AGNES_API_KEY=kunci_anda
```

3. Mulai ulang server. Header menampilkan chip ungu **Video AI: Agnes siap**.

Cara kerja: gambar scene diunggah ke Agnes (model `agnes-image-2.5-flash`) untuk dapat URL, lalu dipakai sebagai frame pertama (`mode=keyframe`, `first_frame`) pada `POST /v1/videos` dengan model `agnes-video-2.5-flash`. Server menunggu status `completed` (endpoint lama `/agnesapi` atau REST `/v1/videos/{id}`), mengunduh MP4, lalu klip diulang/dipotong ke 1080×1920 30 fps agar pas durasi scene. Bila satu klip gagal, scene itu kembali memakai gerakan kamera biasa dan alasannya dicatat di job. Kuota gratis Agnes: 1 kiriman video per menit, antrean bisa penuh (503); satu klip ±1–3 menit.

## Suara narasi gratis (Edge TTS)

Suara Microsoft gratis tanpa kunci API, ada suara Indonesia (`id-ID-GadisNeural`, `id-ID-ArdiNeural`).

- Pasang sekali: `python -m pip install --user edge-tts`.
- Mode `TTS_PROVIDER=auto` (default): Gemini TTS dipakai dulu; bila gagal, otomatis beralih ke Edge TTS.
- `TTS_PROVIDER=edge`: selalu pakai Edge TTS (gratis, tanpa kunci, butuh internet).
- `TTS_PROVIDER=gemini`: hanya Gemini.
- Ganti suara dengan `EDGE_TTS_VOICE=id-ID-ArdiNeural` (laki-laki).

## Motion graphics (`tools/motion-skills`)

Folder `tools/motion-skills` berisi paket open-source **motion-skills**: 10 skill untuk agen AI (`explainer-video`, `repo-launch-video`, `remotion-video`, `chart-animation`, `animated-infographic`, `talking-head-b-roll`, `javascript-animation`, `lower-thirds`, `motion-art-direction`, `animation-principles`), alat cek video, dan studio lokal `iart-motion`.

- Kode sumber: `tools/motion-skills/` (125 file, ±2,6 MB). Dependensi `cross-spawn` sudah dipasang lewat `bun install --force`.
- Node.js 20 portabel: `tools/node/` (Node v20.20.2, npm 10.8.2, npx 10.8.2). Tambahkan ke PATH bila perlu: `export PATH="$PWD/tools/node:$PATH"` dari folder `reels-studio`.
- `bun tools/motion-skills/packages/iart-local/bin/iart.mjs --help` dan `--version` (0.1.0) jalan.
- Pemeriksaan skill: `bun tools/motion-skills/tools/sync-skills.mjs --check` → `✓ 10 skills, unique names, every scripts/ and references/ link resolves`. Path Windows di skrip itu sudah diperbaiki.
- Alat cek video: `bash tools/motion-skills/tools/verify/probe-mp4.sh <video.mp4>` jalan. `seek-shot.sh` butuh Playwright (belum dipasang).
- Codex CLI 0.180.0 terpasang di `tools/codex/` (lewat npm portabel, 492 MB). Tambahkan `tools/codex/node_modules/.bin` ke PATH bersama `tools/node`.
- Studio `iart-motion` sekarang jalan sampai server: cek agen lolos, template disalin, `git init`, `npm install` (250 paket, ±4 menit), browser Remotion `chrome-headless-shell` diunduh, lalu server hidup di `http://127.0.0.1:5170/` (`/state` membalas dengan `agent: Codex`).
- Panduan panjang untuk Codex sekarang ditulis ke profil `~/.codex/iart-<hash>.config.toml` (kunci `developer_instructions`) dan dipanggil lewat `--profile iart-<hash>`, bukan argumen `-c`. Perbaikan lokal ada di `packages/iart-local/lib/agents.mjs`. Ini menghindari batas panjang perintah `cmd.exe` Windows. Nama folder video dicatat di baris `# project:` pada file profil.
- Profil Codex buatan iart dibersihkan otomatis: saat studio mulai, profil yang folder videonya sudah dihapus (atau profil lama tanpa info folder dan tanpa data iart) dihapus; saat studio ditutup, profil folder aktif dihapus. Profil folder yang masih ada dibiarkan.
- Setelah perbaikan, kirim pesan uji di studio berjalan sampai ke Codex dan membalas `Error: Not logged in. Run `codex login` or set CODEX_API_KEY.` (bukan lagi "The command line is too long.").
- Codex belum login: `codex login status` → "Not logged in". Langkah berikutnya: jalankan `export PATH="$PWD/tools/node:$PWD/tools/codex/node_modules/.bin:$PATH"`, lalu `codex login` (atau isi `CODEX_API_KEY`). Jalankan studio dengan: `node tools/motion-skills/packages/iart-local/bin/iart.mjs <folder-video> --agent codex`.
- Skill dipakai agen lewat `tools/motion-skills/skills/<nama>/SKILL.md`.

## Batasan

- Belum ada musik latar.
- Gerakan video default berasal dari gambar AI yang diberi gerakan kamera. Video AI penuh hanya lewat mesin Agnes AI (cloud gratis) atau Wan2.2 lokal (butuh GPU NVIDIA).
- Unggah ke Facebook hanya mengunggah sebagai Reels halaman (draft atau langsung tayang) lewat token di `.env`; tidak ada penjadwalan atau unggah otomatis.
- Hasil render dan riwayat tersimpan di folder `output/`.

## Struktur

```
reels-studio/
  server/
    index.mjs     Server Express + Vite (dev) / file statis (produksi)
    ai.mjs        Gemini: naskah, gambar, suara + cadangan gambar gratis
    facebook.mjs  Unggah Reels ke halaman Facebook (draft / langsung tayang)
    wan.mjs       Mesin video AI Wan2.2 opsional (deteksi + panggil generate.py)
    agnes.mjs     Mesin klip video AI Agnes (cloud gratis)
    edge-tts.mjs  Suara narasi gratis lewat Edge TTS
    render.mjs    Antrean job + pipeline ffmpeg (gambar, audio, teks, MP4)
    env.mjs       Pembacaan kunci dan konfigurasi
  tools/Wan2.2/   Kode sumber Wan2.2 (opsional, butuh GPU NVIDIA)
  tools/motion-skills/  Skill motion graphics + studio iart-motion
  tools/node/     Node.js 20 portabel (node, npm, npx)
  src/            Antarmuka React + Tailwind
  output/         Hasil video (dibuat otomatis)
```
