# Employee App

Aplikasi master data karyawan (10 tabel) untuk Test Developer Staff.

Status: selesai (v1.0.0).

## Tech stack

- PHP 8.3 native + `pdo_sqlsrv` (ODBC Driver 17 for SQL Server)
- SQL Server, database `DB_TestDeveloper` (compatibility level 130)
- Bootstrap 5 + JavaScript (fetch)

Catatan: di laptop saya pakai SQL Server 2022 Express karena installer 2016 sudah tidak ada di winget.
Database-nya saya set ke compatibility level 130 (SQL Server 2016) dan script-nya tidak pakai fitur
setelah 2016 (CTE, `STRING_AGG`, `TRIM`, `CONCAT_WS`, `CREATE OR ALTER`).

## Prasyarat

1. PHP 8.1 - 8.3 dengan ekstensi `pdo_sqlsrv` dan `sqlsrv`
   (download dari https://github.com/microsoft/msphpsql/releases, taruh dll-nya di folder `ext`,
   lalu tambahkan `extension=pdo_sqlsrv_83_nts_x64` dan `extension=sqlsrv_83_nts_x64` di `php.ini`)
2. ODBC Driver 17 for SQL Server
3. SQL Server dengan SQL Server Authentication (mixed mode)

## Instalasi

```bash
git clone https://github.com/Eastyanda27/employee-app.git
cd employee-app
copy .env.example .env
```

Isi `DB_HOST`, `DB_USERNAME`, `DB_PASSWORD` di `.env`.

### Database

Jalankan script di folder `database/` sesuai urutan (bisa lewat sqlcmd, SSMS, atau DBeaver):

```bash
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -i database\01_schema.sql
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -i database\sample_data.sql
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -i database\02_index.sql
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -i database\03_views.sql
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -i database\04_procedures.sql
```

- `01_schema.sql` - database dan 10 tabel + PK, FK, default, check
- `sample_data.sql` - data contoh (master, 12 karyawan, 10 anggota)
- `02_index.sql` - index + 10.000 data dummy karyawan (beserta data pribadinya di `DetailKaryawan`)
- `03_views.sql` - `vw_KaryawanLengkap`, `vw_AnggotaPlafond`, `vw_JumlahKaryawanPerCabang` (indexed view)
- `04_procedures.sql` - stored procedure CRUD 10 tabel + prosedur khusus

Semua script bisa dijalankan ulang.

### Penyesuaian tipe kolom

Tipe kolom foreign key di soal sudah cocok semua dengan tabel induknya, jadi tidak ada tipe yang saya ubah.
Yang saya tentukan sendiri:

- Kolom yang boleh `NULL`: `MiddleName`, `LastName`, `EmailAddress`, `Phone`, `BirthDate`, `BirthPlace`,
  `Other`, `HP`, `BranchAddress`, `dept_parentid`. Sisanya `NOT NULL`.
- `EmailAddress` boleh kosong tapi harus unik, jadi pakai unique filtered index
  (`WHERE EmailAddress IS NOT NULL`) di `02_index.sql`, bukan UNIQUE constraint (yang cuma boleh satu NULL).
- Kolom `nchar` berisi spasi di belakang, jadi di view/prosedur dirapikan pakai `RTRIM`.

### Kode error stored procedure

| Kode  | Arti                                  |
|-------|---------------------------------------|
| 50001 | Karyawan masih punya data di Anggota  |
| 50002 | Data masih dipakai tabel lain         |
| 50003 | Data sudah ada (ID / email duplikat)  |
| 50004 | Data tidak ditemukan                  |
| 50005 | Data tidak valid                      |

### Execution plan

Query di akhir `02_index.sql` (`WHERE Isactive = 1 AND BranchID = 'JKT01'`) memakai Index Seek di
`IX_Karyawan_Isactive_BranchID`. Plan diambil pakai `SET SHOWPLAN_TEXT ON` ([docs/explain-plan.sql](docs/explain-plan.sql)):

![Execution plan](docs/execution-plan.png)

## Menjalankan

```bash
php -S localhost:8000 -t public public/index.php
```

Buka http://localhost:8000. Menu di samping kiri berisi halaman untuk 10 tabel.
Halaman Karyawan memakai satu form untuk data karyawan dan detailnya (nama, email, dsb.).
Cek koneksi database di http://localhost:8000/api/health.

## API

Dokumentasi lengkap (Swagger UI): http://localhost:8000/docs (spec: `public/openapi.yaml`).

Setiap tabel punya 5 endpoint, contoh untuk `position`:

| Method | URL                         | Keterangan |
|--------|-----------------------------|------------|
| GET    | `/api/position?search=`     | daftar     |
| GET    | `/api/position/{id}`        | detail     |
| POST   | `/api/position/add`         | tambah     |
| POST   | `/api/position/update/{id}` | ubah       |
| POST   | `/api/position/delete/{id}` | hapus      |

Nama resource: `marital-status`, `gender-type`, `position`, `office`, `departments`, `plafond`, `branch`,
`karyawan`, `detail-karyawan`, `anggota`. Tambahan: `GET /api/departments/tree` dan
`GET /api/laporan/plafond-per-cabang`.

- `karyawan` menyimpan data karyawan + detailnya sekaligus (`usp_Karyawan_Save`, satu transaksi),
  dan daftarnya pakai paging: `?search=&branch=&active=&page=&pageSize=`.
- Hapus `anggota` hanya mengisi `void = 1` (soft delete).
- Response selalu `{ "status", "message", "data" }`. Validasi gagal = 422 (error per field di `data`),
  data tidak ditemukan = 404, konflik (duplikat / masih dipakai / referensi tidak ada) = 409.

## Git

Branch: `main`, `feature/database`, `feature/backend`, `feature/frontend`, `docs/final-readme`.
Tiap bagian dikerjakan di branch sendiri lalu di-merge ke `main` dengan `--no-ff`.
Riwayat commit ada di [git-log.txt](git-log.txt), versi akhir diberi tag `v1.0.0`.

Yang dipraktikkan selama pengerjaan:

- `.env` sempat ikut ter-commit, lalu dikeluarkan dari tracking dengan `git rm --cached .env`
  (file lokalnya tetap ada dan sudah masuk `.gitignore`).
- Konflik README: `feature/backend` dan `feature/frontend` sama-sama mengubah baris `Status:`.
  Merge pertama dibatalkan dengan `git merge --abort`, lalu di-merge ulang dan konfliknya diselesaikan manual.
- `git commit --amend` untuk memperbaiki commit terakhir, `git stash` untuk menyimpan perubahan sebelum merge.
- `git restore`, `git restore --staged`, `git reset --soft`, `git reset --mixed`, dan `git revert`.
- `git cherry-pick` commit data pribadi karyawan dummy dari `main` ke `feature/frontend`.
- `git rebase main` di branch `docs/final-readme` sebelum di-merge.
- `git pull --rebase`, `git push origin --all`, `git push origin --tags`.

### Pertanyaan

**`git fetch` vs `git pull`**
`fetch` hanya mengunduh commit baru dari remote ke `origin/<branch>`; branch lokal tidak berubah, jadi
perubahannya bisa dicek dulu (misalnya `git log main..origin/main`). `pull` adalah `fetch` lalu langsung
`merge` (atau `rebase` kalau pakai `--rebase`) ke branch yang sedang aktif.

**`git reset --hard` vs `git revert`**
`reset --hard <commit>` memundurkan branch ke commit tersebut dan membuang semua perubahan sesudahnya,
termasuk yang belum di-commit. History-nya berubah, jadi berbahaya untuk commit yang sudah di-push.
`revert <commit>` membuat commit baru yang membalik perubahan commit tersebut, history lama tetap ada,
sehingga aman dipakai di branch yang sudah di-push.

**merge vs rebase**
Merge menggabungkan dua branch lewat merge commit; history asli tetap utuh dan terlihat bercabang.
Rebase memindahkan commit-commit sebuah branch ke atas ujung branch lain sehingga history lurus,
tapi hash commit-nya berubah. Karena itu rebase sebaiknya hanya untuk branch sendiri yang belum dipakai orang lain.

**`git reflog`**
Reflog mencatat setiap perpindahan HEAD di repo lokal (commit, checkout, reset, rebase, merge).
Kalau ada commit yang "hilang" karena `reset --hard` atau rebase yang salah, hash-nya bisa dicari di
`git reflog` lalu dikembalikan dengan `git reset --hard HEAD@{n}` atau `git branch <nama> <hash>`.
Reflog hanya ada di lokal dan tidak ikut di-push.
