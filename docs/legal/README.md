# Kebijakan privasi Basya Investama

Disusun 2 Desember 2026 atas permintaan pemilik aplikasi. Naskah telah disiapkan untuk publikasi melalui Sites dengan tanggal berlaku 2 Desember 2026.

Pemilik menjelaskan bahwa pembayaran/transfer bank dilakukan di luar aplikasi; pengguna mengirim bukti pembayaran melalui aplikasi untuk konfirmasi layanan. Penjelasan ini dimasukkan ke bagian 2. Batasan tersebut merujuk pada perpindahan dana melalui bank, bukan meniadakan pemrosesan data keuangan atau pencatatan transaksi di aplikasi.

- `kebijakan-privasi.md`: naskah utama yang dapat diedit atau disalin ke Google Sites.
- `kebijakan-privasi.html`: HTML mandiri, tanpa script, font eksternal, atau pelacak.
- `privacy-site/`: checkout publikasi terpisah; hanya HTML publik di `dist/index.html` dan manifest hosting yang dikirim. Tidak berisi kode aplikasi, key.properties, atau keystore.

## Publikasi Sites

Pembaruan lokal 11 Desember 2026 menambahkan tautan `#hapus-akun`, petunjuk email dan Bantuan WhatsApp, serta ringkasan data yang dihapus/ditahan. Setelah HTML diunggah ke hosting perusahaan, gunakan `https://basyainvestama.id/kebijakan-privasi#hapus-akun` untuk kolom Delete account URL. Perubahan ini belum dipublikasikan otomatis ke hosting perusahaan maupun Sites. Pastikan pemberitahuan pembaruan kebijakan diberikan sesuai bagian 10.

Tombol Bantuan pada login mengambil `contact.whatsapp_url` dari opsi registrasi backend. Pemeriksaan sumber mengonfirmasi jalur pembukaan tautan, bukan keberhasilan chat atau pelaksanaan penghapusan. Untuk kemudahan penemuan di aplikasi, sediakan label/menu eksplisit Hapus akun dan data; label Bantuan umum saja tidak membuktikan jalur penghapusan sudah cukup jelas.

- Project ID: `appgprj_6b0f923fd528819185d7fa36f38db476`.
- Alamat situs: https://basya-investama-privacy.confidentcherry9.chatgpt.site
- Akses publik diaktifkan melalui Sites; tidak memakai daftar undangan.
- Versi sumber pertama: `9622042969a81276481e38c2b10ab5dd09cd574a`.
- Situs dan versi pertama sudah dibuat; status penyelesaian deployment mengikuti hasil Sites pada percakapan publikasi. Jangan menganggap keberadaan alamat saja sebagai bukti halaman sudah aktif.
- Konten dan struktur HTML diperiksa secara lokal; pemeriksaan browser anonim terhadap URL produksi perlu dilakukan setelah deployment selesai.

Untuk pembaruan, edit naskah Markdown, jalankan renderer, salin HTML ke `privacy-site/dist/index.html`, lalu publikasikan versi baru ke project ID yang sama. Perubahan file lokal tidak otomatis mengubah situs publik. Kredensial unggah Sites bersifat sementara dan tidak disimpan dalam repository.

Setelah mengedit Markdown, jalankan `python docs/legal/render_privacy.py` dari root proyek untuk memperbarui HTML. Renderer memakai sintaks terbatas yang digunakan naskah ini. Pengaturan `noindex` tidak menghalangi akses publik; ubah bila halaman hendak diindeks mesin pencari.

Identitas diperbarui sesuai konfirmasi pengelola menjadi PT Mahirland Wastu Kencana, dengan kontak info@basyainvestama.id. Alamat kantor dipertahankan dari kebijakan sebelumnya yang diberikan pengguna: https://www.termsfeed.com/live/87fcf872-bb97-4000-a9e2-b7c96ffb8eef.

## Konfirmasi pengelola dan batas verifikasi

Pengelola mengonfirmasi data anggota di server termasuk NIK, foto KTP dan alamat; notifikasi hanya untuk fungsi aplikasi tanpa informasi transaksi atau promosi; akses operasional hanya pengelola; server berada di Indonesia; data tidak dijual atau dibagikan untuk pemasaran; pemrosesan untuk fungsi aplikasi berdasarkan persetujuan; serta perlindungan server, petugas, dokumen, backup, dan penanganan insiden. Usia pengguna di atas 18 tahun. Perubahan kebijakan diberitahukan melalui aplikasi dan/atau email.

Retensi 24 bulan diterapkan sesuai kategori pada kebijakan sebelumnya: akun sampai 24 bulan setelah penutupan dan dukungan sampai 24 bulan setelah penutupan permintaan. Retensi catatan keuangan tetap memakai kriteria kebutuhan layanan, penyelesaian transaksi, dan kewajiban hukum; persetujuan angka generator tidak ditafsirkan sebagai masa seragam bagi seluruh data. Jadwal backup dan metode verifikasi terperinci belum diberikan; tidak dibuat angka atau prosedur teknis baru.

Alur penghapusan email telah disetujui. Naskah menjelaskan tanggapan dan penyelesaian dalam 2 x 24 jam sejak permintaan diterima jika verifikasi dan kewajiban telah selesai; kendala tetap mendapat tanggapan dalam batas tersebut serta pembaruan status. Transaksi yang berjalan diselesaikan dengan persetujuan kedua pihak.

Pernyataan tanpa pencatatan IP/log dan tanpa pihak ketiga dibatasi pada sistem operasional pengelola. Firebase tetap disebut karena Google memproses pengenal instalasi dan dapat memproses data teknis layanan, termasuk IP, pada infrastruktur global. Rujukan: https://firebase.google.com/support/privacy (Cloud Messaging, Firebase Service Data, Data storage and processing locations). Penjelasan ini mencegah pernyataan mutlak yang bertentangan dengan penggunaan Firebase.

Konfirmasi operasional berasal dari pengelola, bukan audit server, pengujian email, atau verifikasi pelaksanaan penghapusan oleh asisten. Penghapusan token backend tidak otomatis membuktikan penghapusan Firebase installation ID.

Penanda naskah belum dipublikasikan telah dihapus dari konten untuk deployment pertama. Setelah situs aktif, pasang URL di aplikasi dan Play Console; selaraskan jawaban Data safety. Periksa akses lewat browser tanpa login sebelum mengajukan review.

Jika aplikasi memungkinkan pembuatan akun, evaluasi kewajiban jalur permintaan penghapusan dalam aplikasi dan halaman web eksternal; naskah ini sendiri tidak mengimplementasikan penghapusan backend.

## Dasar penyusunan

Inspeksi sumber, bukan audit backend atau pengujian layanan langsung:

- `lib/features/auth/domain/auth_profile.dart`: identitas, kontak, rekening, status verifikasi.
- `lib/features/auth/data/secure_session_repository.dart`: kredensial dan token sesi di secure storage.
- `lib/features/profile/data/profile_edit_api.dart`: perubahan profil dan upload foto.
- `lib/features/savings/data/savings_topup_api.dart`: simpanan/buy power dan bukti pembayaran.
- `lib/features/multiguna/data/multiguna_application_api.dart`: data pengajuan pembiayaan.
- `lib/features/multiguna/data/multiguna_payment_api.dart`: pembayaran dan bukti.
- `lib/core/notifications/fcm_registration.dart` dan `fcm_token_api.dart`: notifikasi serta pendaftaran token.
- `lib/features/navigation/data/last_destination_store.dart`: preferensi tujuan navigasi lokal.

Rujukan untuk pemeriksaan final:

- Google Play User Data: https://support.google.com/googleplay/android-developer/answer/10144311
- Penghapusan akun Google Play: https://support.google.com/googleplay/android-developer/answer/13327111
- Firebase Privacy and Security: https://firebase.google.com/support/privacy

Naskah ditulis khusus dari konteks aplikasi dan konfirmasi pengelola. Tinjau kewajiban hukum sesuai layanan dan wilayah operasi bersama penanggung jawab sebelum memberlakukan naskah.
