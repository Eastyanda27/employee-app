# Employee App — Master Data Karyawan

Aplikasi master data karyawan (10 tabel) dari database sampai tampilan, untuk Test Developer Staff.

Status: inisialisasi project.

## Tech stack

| Komponen        | Versi / pilihan                                                          |
|-----------------|--------------------------------------------------------------------------|
| Backend         | PHP 8.3 native (tanpa framework), pola MVC sederhana                     |
| Driver database | `pdo_sqlsrv` 5.13 + ODBC Driver 17 for SQL Server                        |
| Database        | SQL Server, database `DB_TestDeveloper` dengan compatibility level 130 (SQL Server 2016) |
| Front end       | Bootstrap 5 + JavaScript vanilla (`fetch`), tanpa reload halaman         |
| Version control | Git + GitHub                                                             |

> **Catatan versi SQL Server.** Mesin pengembangan memakai SQL Server 2022 Express karena installer
> 2016 tidak lagi tersedia lewat winget. Database diset ke `COMPATIBILITY_LEVEL = 130`, dan semua script
> hanya memakai fitur yang ada di SQL Server 2016 (tanpa CTE, `STRING_AGG`, `TRIM`, `CONCAT_WS`,
> `CREATE OR ALTER`), sehingga tetap bisa dijalankan di SQL Server 2016.

## Prasyarat

1. PHP 8.1–8.3 dengan ekstensi `pdo_sqlsrv` dan `sqlsrv` aktif
   (unduh dari [microsoft/msphpsql releases](https://github.com/microsoft/msphpsql/releases),
   salin `php_pdo_sqlsrv_83_nts_x64.dll` dan `php_sqlsrv_83_nts_x64.dll` ke folder `ext`,
   lalu tambahkan `extension=pdo_sqlsrv_83_nts_x64` dan `extension=sqlsrv_83_nts_x64` di `php.ini`).
2. [ODBC Driver 17 for SQL Server](https://learn.microsoft.com/sql/connect/odbc/download-odbc-driver-for-sql-server).
3. SQL Server 2016 atau lebih baru dengan SQL Server Authentication (mixed mode) aktif.
4. `sqlcmd` atau SQL Server Management Studio untuk menjalankan script `.sql`.

Cek ekstensi PHP:

```bash
php -m | findstr sqlsrv
```

## Instalasi

```bash
git clone https://github.com/Eastyanda27/employee-app.git
cd employee-app
cp .env.example .env      # Windows: copy .env.example .env
```

Isi `DB_HOST`, `DB_USERNAME`, dan `DB_PASSWORD` di `.env` sesuai SQL Server Anda.

### Setup database

Jalankan script di folder `database/` secara berurutan (lewat `sqlcmd`, SSMS, atau DBeaver).
Semua script aman dijalankan ulang.

```bash
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -b -i database\01_schema.sql
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -b -i database\sample_data.sql
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -b -i database\02_index.sql -o NUL
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -b -i database\03_views.sql
sqlcmd -S localhost\SQLEXPRESS -U sa -P <password> -b -i database\04_procedures.sql
```

| File               | Isi                                                                    |
|--------------------|------------------------------------------------------------------------|
| `01_schema.sql`    | Database `DB_TestDeveloper` (compatibility level 130), 10 tabel, PK, FK, DEFAULT, CHECK |
| `sample_data.sql`  | Data contoh: master data, 12 karyawan beserta detailnya, 10 anggota    |
| `02_index.sql`     | 6 index (alasan di komentar SQL), 10.000 karyawan dummy `DMY00001`–`DMY10000`, query uji execution plan |
| `03_views.sql`     | `vw_KaryawanLengkap`, `vw_AnggotaPlafond`, indexed view `vw_JumlahKaryawanPerCabang` |
| `04_procedures.sql`| 46 stored procedure: CRUD 10 tabel (`GetList`, `Insert`, `Update`, `Delete`), prosedur khusus, 2 helper validasi |

### Stored procedure

Semua prosedur memakai awalan `usp_`, `SET NOCOUNT ON`, `TRY...CATCH`, dan melempar error lewat `THROW`.

| Prosedur khusus                | Keterangan                                                                 |
|--------------------------------|----------------------------------------------------------------------------|
| `usp_Karyawan_Save`            | `@IsNew = 1` tambah, `0` ubah; `Karyawan` + `DetailKaryawan` dalam satu transaksi (`SET XACT_ABORT ON`, `ROLLBACK` di `CATCH`) |
| `usp_Karyawan_GetPaged`        | Filter ke `#Filtered`, `@TotalRows OUTPUT` dihitung dari `#Filtered`, halaman lewat `OFFSET ... FETCH` |
| `usp_Departments_GetTree`      | Hierarki dengan `Level` dan `Path`, diisi level per level ke `#Tree` memakai `WHILE` (tanpa CTE) |
| `usp_Karyawan_Delete`          | Ditolak dengan error 50001 jika karyawan masih punya data di `Anggota`; `DetailKaryawan` ikut terhapus |
| `usp_Anggota_Delete`           | Soft delete: `void = 1`; `usp_Anggota_GetList` menyembunyikan baris void kecuali `@IncludeVoid = 1` |
| `usp_Laporan_PlafondPerCabang` | `#Step1` (anggota aktif + posisi + Amount) → `#Step2` (total per cabang & posisi) → hasil akhir + subtotal cabang |

Kode error yang dilempar prosedur (dipetakan ke HTTP oleh backend):

| Kode  | Arti                                         | HTTP |
|-------|----------------------------------------------|------|
| 50001 | Karyawan masih punya data di `Anggota`       | 409  |
| 50002 | Data masih dipakai tabel lain                | 409  |
| 50003 | ID sudah ada                                 | 409  |
| 50004 | Data tidak ditemukan                         | 404  |
| 50005 | Data referensi (foreign key) tidak ditemukan | 409  |
| 50006 | Email sudah dipakai karyawan lain            | 409  |
| 50007 | Nilai wajib kosong / tidak valid             | 422  |

### Catatan view

- **Nama lengkap** disusun dari `FirstName`, `MiddleName`, dan `LastName`. Setiap bagian hanya diberi
  spasi pembuka jika terisi, jadi tidak pernah `NULL` dan tidak ada spasi ganda. Karyawan tanpa
  `DetailKaryawan` (misalnya data dummy) bernama `-`.
- **`vw_JumlahKaryawanPerCabang`** adalah indexed view (`WITH SCHEMABINDING`, `COUNT_BIG(*)`, unique
  clustered index `UCX_vw_JumlahKaryawanPerCabang`). Karena indexed view tidak mengizinkan `OUTER JOIN`,
  cabang tanpa karyawan aktif tidak muncul. Di edisi Express/Standard, baca view ini dengan
  `WITH (NOEXPAND)` agar index-nya dipakai.
- Script yang mengubah `Karyawan` atau `Branch` harus berjalan dengan `ANSI_NULLS` dan `QUOTED_IDENTIFIER`
  `ON`, karena tabel itu dipakai indexed view. Opsi ini default di koneksi ODBC/`pdo_sqlsrv`.

### Execution plan

Query uji di akhir `02_index.sql`:

```sql
SELECT KaryawanID, BranchID, Dept_ID, PositionID
FROM dbo.Karyawan
WHERE Isactive = 1
  AND BranchID = 'JKT01';
```

Dengan 10.012 baris di `Karyawan`, plan memakai **Index Seek** pada `IX_Karyawan_Isactive_BranchID`
(seek predicate `Isactive = 1 AND BranchID = 'JKT01'`), bukan Table Scan. Tidak ada Key Lookup karena
semua kolom yang dipilih tercakup oleh key, `INCLUDE (Dept_ID, PositionID)`, dan clustered key `KaryawanID`.

Plan ditampilkan dengan `SET SHOWPLAN_TEXT ON` lewat [docs/explain-plan.sql](docs/explain-plan.sql):

```bash
sqlcmd -S localhost\SQLEXPRESS -U sa -d DB_TestDeveloper -I -W -i docs\explain-plan.sql
```

![Execution plan Index Seek](docs/execution-plan.png)

### Penyesuaian tipe kolom

Pasangan tipe kolom foreign key di soal sudah cocok semua (misalnya `Karyawan.OfficeID nchar(8)` ke
`TblOffice.OfficeID nchar(8)`, `Anggota.Plafond nchar(16)` ke `TblPlafond.PlafondID nchar(16)`),
jadi **tidak ada tipe kolom yang diubah**. Keputusan yang perlu dicatat:

- **Nullability.** Soal tidak menyebut `NULL`/`NOT NULL`. Kolom ID, kolom foreign key, deskripsi,
  `FirstName`, `MaritalStatus`, `Gender`, flag bit, dan `ModifiedDate` dibuat `NOT NULL`.
  `MiddleName`, `LastName`, `EmailAddress`, `Phone`, `BirthDate`, `BirthPlace`, `Other`, `HP`,
  `BranchAddress`, dan `dept_parentid` (departemen puncak) boleh `NULL`.
- **Keunikan `EmailAddress`.** Email boleh kosong, sedangkan `UNIQUE` constraint biasa hanya
  mengizinkan satu baris `NULL`. Keunikan ditegakkan oleh unique filtered index
  `WHERE EmailAddress IS NOT NULL` di `02_index.sql`.
- **CHECK tambahan.** Selain `CK_TblPlafond_Amount` (`Amount >= 0`), ada
  `CK_Departments_NotOwnParent`, `CK_DetailKaryawan_EmailAddress` (format dasar email), dan
  `CK_DetailKaryawan_BirthDate` (tanggal lahir tidak di masa depan).
- **Kolom `nchar`.** `nchar` selalu diisi spasi sampai panjang penuh. Perbandingan `=` di SQL Server
  mengabaikan spasi di akhir, dan hasil query dirapikan dengan `RTRIM` (bukan `TRIM`, yang baru ada
  di SQL Server 2017).

## Menjalankan

```bash
php -S localhost:8000 -t public public/index.php
```

Buka `http://localhost:8000`. Cek koneksi database di `http://localhost:8000/api/health`.

## Struktur folder

```
database/        Script SQL (schema, index, view, stored procedure) dan data contoh
docs/            Screenshot execution plan
app/
  Core/          Env loader, koneksi database, router, helper respons JSON
  Controllers/   Controller halaman dan API
  Views/         Template HTML
  bootstrap.php  Autoloader, .env, error handler
  routes.php     Daftar route (GET untuk baca, POST untuk tambah/ubah/hapus)
public/
  index.php      Front controller
```

## Tahapan pengerjaan

| Tahap | Isi                                                              | Branch               |
|-------|------------------------------------------------------------------|----------------------|
| 0     | Inisialisasi project (kerangka PHP, `.gitignore`, `.env.example`) | `main`               |
| 1     | Schema 10 tabel + constraint (`01_schema.sql`) + data contoh     | `feature/database`   |
| 2     | Index + 10.000 data dummy + execution plan (`02_index.sql`)      | `feature/database`   |
| 3     | View + indexed view (`03_views.sql`)                             | `feature/database`   |
| 4     | 46 stored procedure (`04_procedures.sql`), merge `--no-ff` ke `main` | `feature/database` |
| 5     | Core backend: base model, validasi, pemetaan error 409/422       | `feature/backend`    |
| 6     | 10 model + 10 controller API                                     | `feature/backend`    |
| 7     | Layout, menu, fungsi `api()` dan komponen CRUD generik           | `feature/frontend`   |
| 8     | Halaman 10 master data + form Karyawan                           | `feature/frontend`   |
| 9     | Latihan Git (conflict, stash, cherry-pick, rebase, revert)       | beberapa             |
| 10    | README final, jawaban Git, `git-log.txt`, tag `v1.0.0`           | `main`               |
