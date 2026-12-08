# LAPORAN PROYEK AKHIR SEMESTER
## Mata Kuliah Kecerdasan Buatan

> **Petunjuk pengisian:** Ganti teks dalam tanda **[BELUM DIISI]** dengan data yang benar. Bagian bertanda **[PERLU VERIFIKASI]** tidak dapat dipastikan dari kode Flutter yang tersedia dan harus dicocokkan dengan backend atau hasil kerja kelompok. Hapus petunjuk ini sebelum laporan dikumpulkan.

---

## HALAMAN SAMPUL

**[BELUM DIISI: Judul lengkap proyek]**  
Contoh sementara: *LaporDesa: Aplikasi Pelaporan Permasalahan Desa dengan Asisten AI*

Disusun untuk memenuhi Ujian Akhir Semester Mata Kuliah Kecerdasan Buatan

**Kelas:** [BELUM DIISI]  
**Kelompok:** [BELUM DIISI: nama/nomor kelompok]

**Nama mahasiswa:** [BELUM DIISI]  
**NIM:** [BELUM DIISI]

**Anggota kelompok:**

1. [BELUM DIISI: nama dan NIM]
2. [BELUM DIISI: nama dan NIM]
3. [BELUM DIISI: tambahkan/hapus sesuai anggota]

**Program Studi:** [BELUM DIISI]  
**Institusi:** [BELUM DIISI]  
**Tahun:** 2026

---

## 1. Pendahuluan

### 1.1 Latar Belakang

LaporDesa merupakan aplikasi mobile Flutter untuk membantu warga menyampaikan laporan mengenai permasalahan atau kebutuhan di lingkungan desa. Aplikasi menyediakan fitur pelaporan dan fitur **Asisten AI LaporDesa**, yaitu chatbot untuk menjawab pertanyaan pengguna mengenai penggunaan aplikasi.

Permasalahan nyata yang melatarbelakangi proyek ini adalah **[BELUM DIISI: jelaskan kondisi nyata di desa/mitra, siapa yang mengalami masalah, dan bukti atau sumber informasinya]**. Contoh hal yang perlu dijelaskan: kesulitan warga mengetahui prosedur pelaporan, keterbatasan informasi, atau kendala komunikasi dengan pengelola laporan. Jangan menyatakan contoh tersebut sebagai fakta sebelum dikonfirmasi kepada pengguna/mitra.

### 1.2 Rumusan Masalah

1. [BELUM DIISI: masalah utama yang dialami warga/mitra]
2. [BELUM DIISI: kendala dalam memperoleh panduan penggunaan aplikasi]
3. Bagaimana mengintegrasikan asisten berbasis AI ke aplikasi LaporDesa agar pengguna dapat bertanya dalam bahasa alami? **[PERLU DISESUAIKAN dengan tujuan proyek sebenarnya]**

### 1.3 Tujuan

1. [BELUM DIISI: tujuan proyek yang terukur]
2. Menyediakan fitur Asisten AI LaporDesa di aplikasi mobile untuk menerima pertanyaan dan menampilkan jawaban melalui antarmuka percakapan.
3. [BELUM DIISI: tujuan lain sesuai hasil proyek]

### 1.4 Manfaat

- **Bagi warga:** [BELUM DIISI: manfaat berdasarkan kebutuhan nyata].
- **Bagi pengelola desa:** [BELUM DIISI: manfaat yang benar-benar didukung fitur aplikasi].
- **Bagi pengembangan aplikasi:** chatbot dapat menjadi jalur bantuan penggunaan aplikasi; efektivitasnya perlu dibuktikan melalui pengujian.

### 1.5 Analisis Kebutuhan

**Kebutuhan fungsional (lengkapi dan cocokkan dengan aplikasi yang berjalan):**

| ID | Kebutuhan | Status/bukti |
|---|---|---|
| F-01 | Pengguna dapat membuka halaman Asisten AI LaporDesa. | Antarmuka tersedia di kode Flutter; lampirkan screenshot aktual. |
| F-02 | Pengguna dapat mengetik atau memilih pertanyaan umum lalu mengirimkannya. | Pertanyaan cepat terlihat di `AiViewModel`; lampirkan bukti aplikasi berjalan. |
| F-03 | Aplikasi mengirim pertanyaan ke backend dan menampilkan jawaban. | Klien mengirim JSON `question` ke `/api/chat` dan mengharapkan `answer`; uji backend aktual. |
| F-04 | Aplikasi memberi respons jika layanan chatbot tidak dapat dihubungi. | ViewModel menampilkan pesan kegagalan; verifikasi lewat skenario gangguan. |

**Kebutuhan non-fungsional:** [BELUM DIISI: keamanan, privasi, waktu respons, kompatibilitas perangkat, koneksi internet, dan kebutuhan aksesibilitas yang benar-benar direncanakan atau diuji].

**Kebutuhan data:** [PERLU VERIFIKASI: jenis/isi dokumen atau sumber pengetahuan yang digunakan chatbot, asal dan izin penggunaan data, cara penyimpanan, serta apakah percakapan disimpan]. Kode aplikasi Flutter yang diperiksa belum menunjukkan korpus RAG atau penyimpanan riwayat percakapan pada backend.

---

## 2. Konsep Kecerdasan Buatan

### 2.1 Jenis Tugas dan Model

Pada antarmuka aplikasi, fitur diberi keterangan **“RAG + Gemini”** dan halaman chat menyebut penggunaan backend Flask. Dengan demikian, fitur dirancang sebagai chatbot berbasis pemrosesan bahasa alami yang mengirim pertanyaan pengguna ke layanan AI generatif. **[PERLU VERIFIKASI: nama/versi model Gemini, konfigurasi model, dan implementasi backend belum ada di folder kode Flutter yang diperiksa.]**

Lengkapi rincian berikut dari source code backend atau dokumentasi kelompok:

- Model/layanan dan versinya: **[BELUM DIISI]**
- Sumber model: **[BELUM DIISI: layanan API/model lain]**
- Apakah benar menggunakan RAG: **[BELUM DIISI: tunjukkan bukti retrieval dan sumber dokumen]**
- Bahasa yang didukung: **[BELUM DIISI]**
- Konfigurasi penting (misalnya parameter generasi): **[BELUM DIISI atau nyatakan tidak digunakan]**

### 2.2 Cara Kerja

**Alur yang terkonfirmasi dari klien Flutter:** pengguna mengirim pertanyaan melalui halaman chat; `AiViewModel` meneruskan teks ke `AiRepository`; repository mengirim permintaan HTTP POST ke endpoint `/api/chat` sebagai JSON `{"question": "..."}`; klien membaca respons JSON yang diharapkan memiliki field `answer`; jawaban ditampilkan sebagai pesan asisten. Permintaan memiliki batas tunggu koneksi 10 detik dan respons 90 detik. Jika permintaan gagal, aplikasi menampilkan pesan bahwa chatbot belum dapat dihubungi.

**Alur pemrosesan backend/model:** **[PERLU VERIFIKASI]**. Jelaskan berdasarkan kode backend, jangan mengarang langkahnya:

1. [BELUM DIISI: validasi/normalisasi input]
2. [BELUM DIISI: proses pencarian konteks/dokumen jika menggunakan RAG, termasuk sumber dan metode retrieval]
3. [BELUM DIISI: penyusunan prompt dan pemanggilan model]
4. [BELUM DIISI: pembentukan respons dan format output]

### 2.3 Input dan Output

- **Input:** teks pertanyaan pengguna dalam bahasa alami, dikirim sebagai nilai `question` pada request JSON.
- **Output yang diharapkan klien:** teks jawaban pada field `answer` di response JSON.
- Contoh input–output aktual: **[BELUM DIISI: masukkan percakapan nyata dari aplikasi yang diuji, jangan gunakan contoh rekaan sebagai hasil]**.

### 2.4 Data dan Pra-pemrosesan

**[PERLU VERIFIKASI]** Sebutkan dokumen FAQ/panduan atau sumber pengetahuan yang benar-benar dipakai; jelaskan pengumpulan, pembersihan, pemotongan/chunking, embedding, indeks, atau pra-pemrosesan lain hanya jika memang diterapkan. Jika tidak ada proses RAG atau pra-pemrosesan khusus, nyatakan dengan jelas.

### 2.5 Evaluasi dan Keterbatasan

Hasil evaluasi: **[BELUM DIISI: jumlah pertanyaan uji, metode, kriteria penilaian, hasil, dan bukti]**. Jangan mencantumkan akurasi atau skor yang belum diukur. Untuk chatbot, pertimbangkan menguji relevansi jawaban, kesesuaian dengan sumber, kejelasan, penanganan pertanyaan di luar cakupan, serta waktu respons.

Keterbatasan yang perlu dikonfirmasi melalui pengujian:

- Jawaban bergantung pada ketersediaan koneksi dan backend.
- Detail ketepatan jawaban, cakupan pengetahuan, privasi data, dan potensi jawaban keliru: **[BELUM DIISI berdasarkan implementasi dan pengujian]**.

---

## 3. Arsitektur dan Integrasi Sistem

### 3.1 Diagram Arsitektur

Diagram berikut menunjukkan bagian yang tampak dari kode klien. Komponen backend dan penyimpanan harus diperbarui setelah source code Flask tersedia.

```text
┌──────────────────────────────┐
│ Aplikasi Flutter LaporDesa   │
│ Halaman chat → AiViewModel   │
│ → AiRepository               │
└──────────────┬───────────────┘
               │ HTTP POST /api/chat
               │ JSON: {"question": "..."}
               ▼
┌──────────────────────────────┐
│ Backend Flask                │  [PERLU VERIFIKASI source/API]
│ Validasi / RAG / pemanggilan │
│ model                        │
└──────────────┬───────────────┘
               │ [PERLU VERIFIKASI]
               ▼
┌──────────────────────────────┐
│ Layanan Gemini               │  [PERLU VERIFIKASI model/versi]
└──────────────────────────────┘

Penyimpanan/korpus pengetahuan: [BELUM DIISI; jelaskan jika digunakan]
```

### 3.2 Penjelasan Alur Integrasi

1. Pengguna memasukkan pertanyaan di halaman Asisten AI.
2. `AiViewModel` menambahkan pesan pengguna, mengatur status loading, dan meminta jawaban melalui `AiRepository`.
3. `AiRepository` mengirim request POST ke alamat backend yang dikonfigurasi dan menunggu JSON berisi `answer`.
4. Setelah menerima jawaban, aplikasi menampilkannya sebagai bubble asisten. Jika terjadi error, aplikasi menampilkan pesan fallback.
5. Cara backend Flask memproses pertanyaan dan berkomunikasi dengan Gemini: **[PERLU VERIFIKASI dan uraikan dari kode backend]**.

Alamat default chat di kode Flutter adalah `http://10.0.2.2:5000/api/chat` untuk Android Emulator. Jelaskan alamat konfigurasi yang dipakai saat demo/penerapan: **[BELUM DIISI]**. Jangan menaruh API key atau rahasia di laporan.

### 3.3 Metodologi Pengembangan

Metodologi: **[BELUM DIISI: misalnya Agile/iteratif atau metode lain yang benar-benar digunakan]**. Uraikan tahapan analisis, desain UI, implementasi, integrasi AI, dan evaluasi beserta bukti atau pembagian iterasinya.

---

## 4. Implementasi dan Hasil

### 4.1 Fitur yang Diimplementasikan

Kode Flutter yang tersedia memuat halaman chat, pesan pembuka asisten, lima pertanyaan cepat, input pesan teks, indikator loading, serta pesan fallback jika backend gagal dihubungi. **[PERLU VERIFIKASI: pastikan build aplikasi terbaru dan backend benar-benar berjalan saat demonstrasi.]**

### 4.2 Screenshot Aplikasi

Masukkan screenshot asli dari aplikasi yang berjalan. Beri nomor, keterangan, dan penjelasan singkat untuk tiap gambar.

**Gambar 1. Halaman Asisten AI LaporDesa**  
**[BELUM DIISI: tempel screenshot aktual di sini]**  
Penjelasan: [BELUM DIISI]

**Gambar 2. Contoh pertanyaan dan jawaban chatbot**  
**[BELUM DIISI: tempel screenshot percakapan aktual di sini]**  
Penjelasan: [BELUM DIISI: apa inputnya, jawaban yang muncul, dan apakah sesuai sumber]

**Gambar 3. [BELUM DIISI: hasil/skenario lain yang relevan]**  
**[BELUM DIISI: screenshot aktual]**

### 4.3 Pengujian

| No. | Skenario | Hasil yang diharapkan | Hasil aktual | Status/bukti |
|---|---|---|---|---|
| 1 | Mengirim pertanyaan umum yang didukung | Jawaban relevan ditampilkan | [BELUM DIISI] | [BELUM DIISI] |
| 2 | Mengirim pertanyaan kosong | Tidak mengirim pesan kosong | [BELUM DIISI] | [BELUM DIISI] |
| 3 | Backend tidak tersedia | Pesan fallback tampil | [BELUM DIISI] | [BELUM DIISI] |
| 4 | Pertanyaan di luar cakupan | [BELUM DIISI: perilaku yang diharapkan] | [BELUM DIISI] | [BELUM DIISI] |

Jumlah skenario/pertanyaan yang diuji: **[BELUM DIISI]**. Lampirkan hasil aktual; jangan mengubah hasil yang belum diuji menjadi “berhasil”.

### 4.4 Pembahasan Hasil

[BELUM DIISI: rangkum bukti bahwa fitur berjalan, kualitas jawaban, kendala integrasi, serta perbedaan hasil dengan harapan. Hubungkan pembahasan dengan kebutuhan pengguna dan tujuan proyek.]

---

## 5. Kontribusi Individu

Nama mahasiswa: **[BELUM DIISI]**  
NIM: **[BELUM DIISI]**

Kontribusi utama yang saya kerjakan:

1. [BELUM DIISI: tugas spesifik yang benar-benar dikerjakan]
2. [BELUM DIISI: berkas/fitur/artefak yang dihasilkan]
3. [BELUM DIISI: kontribusi pada desain, backend, AI, pengujian, dokumentasi, atau presentasi]

Bukti kontribusi: **[BELUM DIISI: commit, file, catatan kerja, atau bukti lain yang sesuai]**.

---

## 6. Saran Pengembangan Berikutnya

1. [BELUM DIISI: saran yang berangkat dari kendala/hasil evaluasi aktual].
2. Menambahkan atau memperjelas sumber pengetahuan chatbot serta mengevaluasi kesesuaian jawabannya dengan sumber, apabila pendekatan RAG memang digunakan.
3. [BELUM DIISI: saran terkait privasi, keamanan, waktu respons, aksesibilitas, atau integrasi sesuai temuan].

---

## 7. Kesimpulan

[BELUM DIISI: jawab rumusan masalah secara ringkas. Nyatakan fitur yang berhasil dibuat berdasarkan hasil uji yang benar-benar dilakukan, keterbatasan utama, dan apakah tujuan tercapai.]

---

## Tautan Video Presentasi

YouTube: **[BELUM DIISI: URL video, pastikan status Public atau Unlisted]**  
Durasi: **[BELUM DIISI: 10–30 menit]**

Pastikan video menjelaskan dasar teori AI, diagram arsitektur, demonstrasi aplikasi, dan source code terkait pemuatan/konfigurasi model, pra-pemrosesan, inferensi, serta integrasi backend–aplikasi. Sesuaikan daftar ini dengan langkah yang benar-benar ada pada implementasi.

---

## Daftar Pemeriksaan Sebelum Dikumpulkan

- [ ] Identitas mahasiswa, kelas, kelompok, judul, dan daftar anggota telah lengkap.
- [ ] Latar belakang didukung kondisi nyata dan sumber/bukti yang dapat disebutkan.
- [ ] Teori, nama/versi model, dan klaim RAG telah diverifikasi dari source backend.
- [ ] Diagram arsitektur menunjukkan komponen dan alur aktual.
- [ ] Screenshot berasal dari aplikasi yang berjalan dan memiliki penjelasan.
- [ ] Input–output dan hasil pengujian adalah hasil aktual, bukan contoh rekaan.
- [ ] Kontribusi individu ditulis spesifik dan sesuai pekerjaan yang dilakukan.
- [ ] Tautan YouTube dapat dibuka, Public/Unlisted, dan durasi 10–30 menit.
- [ ] Tidak ada API key, token, atau data pribadi yang tidak perlu di dalam laporan.
- [ ] Nama file mengikuti pola: `Laporan_Kelas_Kelompok_Nama_NIM.pdf`.
- [ ] Dokumen akhir diekspor ke PDF dan diperiksa sebelum diunggah.
