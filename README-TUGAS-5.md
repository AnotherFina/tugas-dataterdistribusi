# DVD Rental Database Schema PostgreSQL

## 1. Deskripsi Project

Project ini dibuat untuk memenuhi tugas **Create Schema of ER Diagram on PostgreSQL** berdasarkan ERD **DVD Rental System**.

Database ini dirancang menggunakan PostgreSQL dan berisi beberapa tabel utama seperti `film`, `actor`, `category`, `inventory`, `customer`, `rental`, `payment`, `staff`, `store`, `address`, `city`, dan `country`.

Tujuan dari project ini adalah untuk mengimplementasikan ERD ke dalam bentuk schema database PostgreSQL dengan menerapkan:

- Primary Key
- Foreign Key
- Relasi antar tabel
- Constraint
- Index
- Struktur schema yang rapi

---

## 2. Teknologi yang Digunakan

| Teknologi | Keterangan |
|---|---|
| PostgreSQL | Database utama yang digunakan |
| pgAdmin | Tools GUI untuk mengelola PostgreSQL |
| Docker | Menjalankan PostgreSQL dan pgAdmin dalam container |
| Docker Compose | Mengatur beberapa service container |
| SQL | Bahasa untuk membuat schema, table, constraint, dan relasi |

---

## 3. Studi Kasus

Studi kasus yang digunakan adalah **DVD Rental System**.

Sistem ini digunakan untuk mengelola data penyewaan DVD, mulai dari data film, kategori film, aktor, stok film di toko, customer, staff, rental, sampai pembayaran.

Secara umum, flow sistemnya adalah:

```text
Customer datang ke Store
        ↓
Customer memilih Film yang tersedia di Inventory
        ↓
Staff melayani proses Rental
        ↓
Customer melakukan Payment
        ↓
Data rental dan pembayaran disimpan ke database
```

---

## 4. Struktur Schema Database

Database menggunakan schema bernama:

```sql
dvd_rental
```

Di dalam schema `dvd_rental`, terdapat beberapa tabel berikut:

| No | Tabel | Fungsi |
|---|---|---|
| 1 | `country` | Menyimpan data negara |
| 2 | `city` | Menyimpan data kota |
| 3 | `address` | Menyimpan data alamat |
| 4 | `store` | Menyimpan data toko DVD |
| 5 | `staff` | Menyimpan data pegawai toko |
| 6 | `customer` | Menyimpan data pelanggan |
| 7 | `language` | Menyimpan data bahasa film |
| 8 | `film` | Menyimpan data film |
| 9 | `category` | Menyimpan data kategori film |
| 10 | `actor` | Menyimpan data aktor |
| 11 | `film_category` | Tabel penghubung film dan category |
| 12 | `film_actor` | Tabel penghubung film dan actor |
| 13 | `inventory` | Menyimpan stok film di store |
| 14 | `rental` | Menyimpan data penyewaan film |
| 15 | `payment` | Menyimpan data pembayaran rental |

---

## 5. ER Diagram

Berikut bentuk ERD dalam format Mermaid:

```mermaid
erDiagram
    COUNTRY ||--o{ CITY : has
    CITY ||--o{ ADDRESS : has
    ADDRESS ||--o{ CUSTOMER : used_by
    ADDRESS ||--o{ STAFF : used_by
    ADDRESS ||--o{ STORE : used_by

    STORE ||--o{ CUSTOMER : serves
    STORE ||--o{ STAFF : employs
    STORE ||--o{ INVENTORY : stores

    STAFF ||--o{ RENTAL : handles
    STAFF ||--o{ PAYMENT : receives
    STAFF ||--|| STORE : manages

    CUSTOMER ||--o{ RENTAL : makes
    CUSTOMER ||--o{ PAYMENT : pays

    LANGUAGE ||--o{ FILM : used_in
    FILM ||--o{ INVENTORY : available_as

    FILM ||--o{ FILM_CATEGORY : has
    CATEGORY ||--o{ FILM_CATEGORY : contains

    FILM ||--o{ FILM_ACTOR : has
    ACTOR ||--o{ FILM_ACTOR : plays

    INVENTORY ||--o{ RENTAL : rented
    RENTAL ||--o{ PAYMENT : has
```

---

## 6. Flow ERD

Flow ERD pada DVD Rental System dapat dibagi menjadi beberapa bagian.

### 6.1 Flow Data Lokasi

```text
Country
   ↓
City
   ↓
Address
```

Penjelasan:

- Satu `country` dapat memiliki banyak `city`.
- Satu `city` dapat memiliki banyak `address`.
- Data `address` digunakan oleh `customer`, `staff`, dan `store`.

---

### 6.2 Flow Data Store dan Staff

```text
Address
   ↓
Store
   ↓
Staff
```

Penjelasan:

- Satu `store` memiliki alamat dari tabel `address`.
- Satu `store` dapat memiliki banyak `staff`.
- Satu `store` memiliki satu manager yang berasal dari tabel `staff`.

---

### 6.3 Flow Data Customer

```text
Store
   ↓
Customer
   ↓
Rental
   ↓
Payment
```

Penjelasan:

- Customer terdaftar pada satu store.
- Customer dapat melakukan banyak rental.
- Customer dapat melakukan banyak pembayaran.

---

### 6.4 Flow Data Film

```text
Language
   ↓
Film
   ↓
Inventory
   ↓
Rental
```

Penjelasan:

- Satu bahasa dapat digunakan oleh banyak film.
- Satu film dapat memiliki banyak stok di inventory.
- Inventory adalah stok film yang tersedia di store.
- Rental dilakukan berdasarkan data film yang tersedia di inventory.

---

### 6.5 Flow Data Film, Category, dan Actor

```text
Film
   ↓
Film_Category
   ↓
Category
```

```text
Film
   ↓
Film_Actor
   ↓
Actor
```

Penjelasan:

- Satu film bisa memiliki banyak category.
- Satu category bisa dimiliki oleh banyak film.
- Maka diperlukan tabel penghubung `film_category`.

Selain itu:

- Satu film bisa memiliki banyak actor.
- Satu actor bisa bermain di banyak film.
- Maka diperlukan tabel penghubung `film_actor`.

---

## 7. Relasi Antar Tabel

### 7.1 Relasi `country` dan `city`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `country.country_id` |
| Foreign key | `city.country_id` |

Penjelasan:

Satu negara dapat memiliki banyak kota. Contohnya, negara Indonesia dapat memiliki kota Jakarta, Bandung, Surabaya, dan lainnya.

---

### 7.2 Relasi `city` dan `address`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `city.city_id` |
| Foreign key | `address.city_id` |

Penjelasan:

Satu kota dapat memiliki banyak alamat. Contohnya, kota Jakarta dapat memiliki banyak alamat customer, staff, atau store.

---

### 7.3 Relasi `address` dan `customer`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `address.address_id` |
| Foreign key | `customer.address_id` |

Penjelasan:

Tabel `customer` membutuhkan data alamat. Setiap customer memiliki satu alamat, sedangkan satu alamat dapat digunakan sebagai referensi oleh data customer.

---

### 7.4 Relasi `address` dan `staff`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `address.address_id` |
| Foreign key | `staff.address_id` |

Penjelasan:

Setiap staff memiliki alamat yang diambil dari tabel `address`.

---

### 7.5 Relasi `address` dan `store`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `address.address_id` |
| Foreign key | `store.address_id` |

Penjelasan:

Setiap store memiliki alamat yang terhubung dengan tabel `address`.

---

### 7.6 Relasi `store` dan `customer`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `store.store_id` |
| Foreign key | `customer.store_id` |

Penjelasan:

Satu store dapat memiliki banyak customer. Customer terdaftar pada salah satu store.

---

### 7.7 Relasi `store` dan `staff`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `store.store_id` |
| Foreign key | `staff.store_id` |

Penjelasan:

Satu store dapat memiliki banyak staff. Setiap staff bekerja pada satu store tertentu.

---

### 7.8 Relasi `staff` dan `store` sebagai Manager

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to One |
| Primary key | `staff.staff_id` |
| Foreign key | `store.manager_staff_id` |

Penjelasan:

Setiap store memiliki satu manager. Manager tersebut adalah salah satu data staff yang tersimpan pada tabel `staff`.

Relasi ini sedikit khusus karena tabel `store` dan `staff` saling berhubungan. Oleh karena itu, foreign key `manager_staff_id` dibuat setelah tabel `staff` selesai dibuat.

---

### 7.9 Relasi `language` dan `film`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `language.language_id` |
| Foreign key | `film.language_id` |

Penjelasan:

Satu bahasa dapat digunakan oleh banyak film. Contohnya, bahasa English dapat digunakan oleh banyak film.

---

### 7.10 Relasi `film` dan `inventory`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `film.film_id` |
| Foreign key | `inventory.film_id` |

Penjelasan:

Satu film dapat memiliki banyak stok di inventory. Misalnya satu film bisa tersedia di beberapa store atau memiliki beberapa copy.

---

### 7.11 Relasi `store` dan `inventory`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `store.store_id` |
| Foreign key | `inventory.store_id` |

Penjelasan:

Satu store dapat memiliki banyak inventory film. Inventory menunjukkan film apa saja yang tersedia pada store tersebut.

---

### 7.12 Relasi `customer` dan `rental`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `customer.customer_id` |
| Foreign key | `rental.customer_id` |

Penjelasan:

Satu customer dapat melakukan banyak rental. Setiap rental hanya dimiliki oleh satu customer.

---

### 7.13 Relasi `inventory` dan `rental`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `inventory.inventory_id` |
| Foreign key | `rental.inventory_id` |

Penjelasan:

Data rental mengambil data dari inventory. Artinya, film yang disewa customer harus tersedia terlebih dahulu di inventory.

---

### 7.14 Relasi `staff` dan `rental`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `staff.staff_id` |
| Foreign key | `rental.staff_id` |

Penjelasan:

Satu staff dapat melayani banyak proses rental. Setiap rental dilayani oleh satu staff.

---

### 7.15 Relasi `rental` dan `payment`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `rental.rental_id` |
| Foreign key | `payment.rental_id` |

Penjelasan:

Satu rental dapat memiliki data pembayaran. Pada sistem sederhana, biasanya satu rental memiliki satu payment. Namun desain ini memungkinkan satu rental memiliki lebih dari satu payment jika diperlukan.

---

### 7.16 Relasi `customer` dan `payment`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `customer.customer_id` |
| Foreign key | `payment.customer_id` |

Penjelasan:

Satu customer dapat melakukan banyak pembayaran.

---

### 7.17 Relasi `staff` dan `payment`

| Keterangan | Detail |
|---|---|
| Jenis relasi | One to Many |
| Primary key | `staff.staff_id` |
| Foreign key | `payment.staff_id` |

Penjelasan:

Satu staff dapat menerima atau memproses banyak pembayaran.

---

### 7.18 Relasi `film` dan `category`

| Keterangan | Detail |
|---|---|
| Jenis relasi | Many to Many |
| Tabel penghubung | `film_category` |

Penjelasan:

Satu film dapat memiliki banyak kategori, dan satu kategori dapat digunakan oleh banyak film.

Contoh:

- Film A memiliki kategori Action dan Adventure.
- Kategori Action bisa dimiliki oleh banyak film.

Karena relasinya many-to-many, maka dibuat tabel penghubung `film_category`.

---

### 7.19 Relasi `film` dan `actor`

| Keterangan | Detail |
|---|---|
| Jenis relasi | Many to Many |
| Tabel penghubung | `film_actor` |

Penjelasan:

Satu film dapat dimainkan oleh banyak actor, dan satu actor dapat bermain di banyak film.

Contoh:

- Actor A bermain di Film 1 dan Film 2.
- Film 1 dimainkan oleh Actor A, Actor B, dan Actor C.

Karena relasinya many-to-many, maka dibuat tabel penghubung `film_actor`.

---

## 8. Struktur Folder Project

Contoh struktur folder project:

```text
dvd-rental-postgresql/
│
├── docker-compose.yml
├── schema_dvd_rental.sql
├── insert_sample_data.sql
└── README.md
```

Keterangan:

| File | Fungsi |
|---|---|
| `docker-compose.yml` | Untuk menjalankan PostgreSQL dan pgAdmin |
| `schema_dvd_rental.sql` | Berisi script pembuatan schema dan tabel |
| `insert_sample_data.sql` | Berisi data contoh untuk testing |
| `README.md` | Dokumentasi project |

---

## 9. Cara Menjalankan Project

### Step 1: Jalankan Docker Compose

Pastikan Docker Desktop sudah berjalan, lalu jalankan command berikut:

```bash
docker compose up -d
```

Command tersebut akan menjalankan PostgreSQL dan pgAdmin.

---

### Step 2: Cek Container

Gunakan command berikut:

```bash
docker ps
```

Pastikan container PostgreSQL dan pgAdmin sudah berjalan.

---

### Step 3: Buka pgAdmin

Buka browser, lalu akses:

```text
http://localhost:5050
```

Login menggunakan akun pgAdmin yang sudah ditentukan pada file `docker-compose.yml`.

Contoh:

```text
Email    : pgadmin4@pgadmin.org
Password : admin
```

---

### Step 4: Register Server PostgreSQL di pgAdmin

Pada pgAdmin:

1. Klik kanan menu **Servers**
2. Pilih **Register**
3. Pilih **Server**

Pada tab **General**, isi:

```text
Name: DVD Rental PostgreSQL
```

Pada tab **Connection**, isi sesuai konfigurasi Docker.

Contoh:

```text
Host name/address : postgresql-account-master
Port              : 5432
Maintenance DB    : account_db
Username          : account_master_db
Password          : secret_password
```

Catatan:

Jika pgAdmin berjalan di dalam Docker, gunakan host:

```text
postgresql-account-master
```

Jika menggunakan aplikasi luar Docker seperti DBeaver, TablePlus, atau psql dari laptop, gunakan host:

```text
localhost
```

---

### Step 5: Jalankan Script Schema

Setelah berhasil masuk ke database:

1. Klik database yang digunakan
2. Klik kanan
3. Pilih **Query Tool**
4. Copy isi file `schema_dvd_rental.sql`
5. Klik tombol **Execute / Run**

Jika berhasil, schema berikut akan terbentuk:

```text
dvd_rental
```

---

### Step 6: Jalankan Script Insert Data

Setelah schema berhasil dibuat, jalankan script data contoh dari file:

```text
insert_sample_data.sql
```

Script ini digunakan untuk mengisi data contoh seperti:

- Country
- City
- Address
- Store
- Staff
- Customer
- Language
- Film
- Category
- Actor
- Inventory
- Rental
- Payment

---

## 10. Query untuk Mengecek Schema

Gunakan query berikut untuk memastikan schema `dvd_rental` sudah berhasil dibuat:

```sql
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name = 'dvd_rental';
```

Jika berhasil, hasilnya akan menampilkan:

```text
dvd_rental
```

---

## 11. Query untuk Mengecek Semua Tabel

Gunakan query berikut:

```sql
SELECT 
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'dvd_rental'
ORDER BY table_name;
```

Hasil yang diharapkan:

```text
actor
address
category
city
country
customer
film
film_actor
film_category
inventory
language
payment
rental
staff
store
```

---

## 12. Query untuk Mengecek Relasi Foreign Key

Query berikut digunakan untuk melihat relasi foreign key antar tabel:

```sql
SELECT
    tc.table_schema,
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
    ON ccu.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'dvd_rental'
ORDER BY tc.table_name;
```

Query ini akan menampilkan tabel mana yang memiliki foreign key dan mengarah ke tabel mana.

---

## 13. Query untuk Melihat Data Rental Lengkap

Query berikut digunakan untuk menampilkan informasi rental secara lengkap:

```sql
SELECT
    r.rental_id,
    r.rental_date,
    c.first_name || ' ' || c.last_name AS customer_name,
    f.title AS film_title,
    ct.name AS category_name,
    s.first_name || ' ' || s.last_name AS staff_name,
    p.amount AS payment_amount,
    p.payment_date
FROM dvd_rental.rental r
JOIN dvd_rental.customer c
    ON r.customer_id = c.customer_id
JOIN dvd_rental.inventory i
    ON r.inventory_id = i.inventory_id
JOIN dvd_rental.film f
    ON i.film_id = f.film_id
JOIN dvd_rental.film_category fc
    ON f.film_id = fc.film_id
JOIN dvd_rental.category ct
    ON fc.category_id = ct.category_id
JOIN dvd_rental.staff s
    ON r.staff_id = s.staff_id
JOIN dvd_rental.payment p
    ON r.rental_id = p.rental_id;
```

Query ini membuktikan bahwa tabel `rental`, `customer`, `inventory`, `film`, `category`, `staff`, dan `payment` saling terhubung sesuai ERD.

---

## 14. Query untuk Melihat Daftar Film dan Kategori

```sql
SELECT
    f.film_id,
    f.title,
    c.name AS category_name
FROM dvd_rental.film f
JOIN dvd_rental.film_category fc
    ON f.film_id = fc.film_id
JOIN dvd_rental.category c
    ON fc.category_id = c.category_id
ORDER BY f.title;
```

Query ini digunakan untuk melihat relasi many-to-many antara `film` dan `category`.

---

## 15. Query untuk Melihat Daftar Film dan Actor

```sql
SELECT
    f.film_id,
    f.title,
    a.first_name || ' ' || a.last_name AS actor_name
FROM dvd_rental.film f
JOIN dvd_rental.film_actor fa
    ON f.film_id = fa.film_id
JOIN dvd_rental.actor a
    ON fa.actor_id = a.actor_id
ORDER BY f.title;
```

Query ini digunakan untuk melihat relasi many-to-many antara `film` dan `actor`.

---

## 16. Query untuk Melihat Inventory Film di Store

```sql
SELECT
    i.inventory_id,
    f.title AS film_title,
    s.store_id,
    a.address AS store_address,
    ci.city,
    co.country
FROM dvd_rental.inventory i
JOIN dvd_rental.film f
    ON i.film_id = f.film_id
JOIN dvd_rental.store s
    ON i.store_id = s.store_id
JOIN dvd_rental.address a
    ON s.address_id = a.address_id
JOIN dvd_rental.city ci
    ON a.city_id = ci.city_id
JOIN dvd_rental.country co
    ON ci.country_id = co.country_id
ORDER BY i.inventory_id;
```

Query ini digunakan untuk melihat film yang tersedia pada store beserta lokasi store.

---

## 17. Constraint yang Digunakan

Beberapa constraint yang digunakan pada schema ini adalah:

| Constraint | Fungsi |
|---|---|
| `PRIMARY KEY` | Menentukan identitas unik setiap data |
| `FOREIGN KEY` | Menghubungkan antar tabel |
| `NOT NULL` | Mencegah data kosong pada kolom penting |
| `UNIQUE` | Mencegah data duplikat |
| `CHECK` | Membatasi nilai yang boleh dimasukkan |
| `DEFAULT` | Memberikan nilai bawaan otomatis |

Contoh constraint:

```sql
CONSTRAINT chk_film_rating
CHECK (rating IN ('G', 'PG', 'PG-13', 'R', 'NC-17'))
```

Constraint tersebut memastikan bahwa rating film hanya boleh berisi nilai:

```text
G, PG, PG-13, R, NC-17
```

---

## 18. Index yang Digunakan

Index digunakan untuk mempercepat pencarian data pada kolom tertentu.

Contoh index:

```sql
CREATE INDEX idx_film_title
ON film(title);
```

Index tersebut digunakan untuk mempercepat pencarian film berdasarkan judul.

Beberapa index yang dibuat antara lain:

| Index | Fungsi |
|---|---|
| `idx_film_title` | Mempercepat pencarian berdasarkan judul film |
| `idx_actor_last_name` | Mempercepat pencarian aktor berdasarkan nama belakang |
| `idx_customer_last_name` | Mempercepat pencarian customer |
| `idx_rental_rental_date` | Mempercepat pencarian rental berdasarkan tanggal |
| `idx_payment_payment_date` | Mempercepat pencarian payment berdasarkan tanggal |

---

## 19. Penjelasan Desain Database

Database DVD Rental System dirancang berdasarkan ERD yang terdiri dari tabel lokasi, toko, staff, customer, film, inventory, rental, dan payment.

Data lokasi dimulai dari tabel `country`, kemudian terhubung ke `city`, lalu ke `address`. Tabel `address` digunakan oleh `store`, `staff`, dan `customer`.

Data film disimpan pada tabel `film`. Setiap film memiliki bahasa yang berasal dari tabel `language`. Film juga memiliki relasi dengan `category` dan `actor`. Karena relasi antara film dengan category dan film dengan actor adalah many-to-many, maka dibuat tabel penghubung yaitu `film_category` dan `film_actor`.

Tabel `inventory` digunakan untuk menyimpan stok film yang tersedia pada store. Ketika customer menyewa film, data penyewaan dicatat pada tabel `rental`. Tabel `rental` terhubung dengan `customer`, `inventory`, dan `staff`.

Setelah proses rental dilakukan, pembayaran dicatat pada tabel `payment`. Tabel `payment` terhubung dengan `customer`, `staff`, dan `rental`.

Dengan desain ini, sistem dapat menyimpan informasi lengkap mengenai penyewaan DVD, mulai dari data film, customer, staff yang melayani, store tempat penyewaan, hingga pembayaran rental.

---

## 20. Kesimpulan

Project ini berhasil mengimplementasikan ERD DVD Rental System ke dalam schema PostgreSQL. Setiap tabel telah dibuat berdasarkan entity pada ERD dan dihubungkan menggunakan primary key serta foreign key.

Relasi yang digunakan dalam database ini meliputi:

- One to One
- One to Many
- Many to Many

Relasi many-to-many diterapkan menggunakan tabel penghubung, yaitu `film_category` dan `film_actor`.

Dengan adanya constraint dan index, database menjadi lebih terstruktur, konsisten, dan lebih optimal untuk digunakan dalam proses query.

---

## 21. Troubleshooting

### 21.1 Muncul Notice Schema Tidak Ada

Jika muncul pesan seperti ini:

```text
NOTICE: schema "dvd_rental" does not exist, skipping
```

Pesan tersebut bukan error. Itu hanya pemberitahuan bahwa schema `dvd_rental` belum ada saat command berikut dijalankan:

```sql
DROP SCHEMA IF EXISTS dvd_rental CASCADE;
```

Jika baru pertama kali menjalankan script, pesan tersebut normal dan aman.

---

### 21.2 Tabel Tidak Muncul di pgAdmin

Jika tabel belum terlihat di pgAdmin:

1. Klik kanan pada schema `dvd_rental`
2. Pilih **Refresh**
3. Buka menu **Schemas**
4. Buka schema `dvd_rental`
5. Buka bagian **Tables**

---

### 21.3 Foreign Key Error Saat Insert Data

Jika terjadi error foreign key saat insert data, pastikan urutan insert sudah benar.

Urutan insert yang benar:

```text
country
city
address
store
staff
customer
language
film
category
actor
film_category
film_actor
inventory
rental
payment
```

Namun karena tabel `store` dan `staff` saling berhubungan, script insert menggunakan:

```sql
BEGIN;
SET CONSTRAINTS ALL DEFERRED;
...
COMMIT;
```

Tujuannya agar PostgreSQL menunda pengecekan foreign key sampai semua data selesai dimasukkan.

---

### 21.4 Ingin Reset Ulang Database

Jika ingin menghapus dan membuat ulang schema, jalankan ulang script schema yang memiliki perintah:

```sql
DROP SCHEMA IF EXISTS dvd_rental CASCADE;
CREATE SCHEMA dvd_rental;
```

Perintah tersebut akan menghapus schema lama beserta seluruh tabel dan data di dalamnya.

---

## 22. Author

Nama        : Pramudya Bimo  
Project     : DVD Rental Database Schema  
Database    : PostgreSQL  
Tugas       : Create Schema of ER Diagram on PostgreSQL  