# Database Fragmentation Design with PostgreSQL

## 1. Deskripsi Project

Project ini dibuat untuk memenuhi tugas **Design the Fragmentation** dan **Create Schema of ER Diagram on PostgreSQL**.

Pada project ini dibuat rancangan database menggunakan PostgreSQL dengan studi kasus **Sistem Account, Funds, dan Transaction**. Database dirancang menggunakan konsep **ER Diagram**, **schema separation**, **vertical fragmentation**, dan **horizontal fragmentation**.

Tujuan dari project ini adalah untuk menunjukkan bagaimana sebuah database dapat dibagi menjadi beberapa bagian agar lebih rapi, mudah dikelola, dan lebih efisien ketika data semakin besar.

---

## 2. Teknologi yang Digunakan

Project ini menggunakan beberapa teknologi berikut:

| Teknologi | Keterangan |
|---|---|
| PostgreSQL | Database utama |
| pgAdmin | Tools GUI untuk mengelola PostgreSQL |
| Docker | Menjalankan PostgreSQL dan pgAdmin dalam container |
| Docker Compose | Mengatur beberapa container sekaligus |
| SQL | Bahasa untuk membuat schema, table, constraint, dan query |

---

## 3. Konsep Fragmentation yang Digunakan

Pada project ini terdapat beberapa konsep fragmentation, yaitu:

### 3.1 Schema Fragmentation

Database dibagi menjadi beberapa schema berdasarkan fungsi utama sistem.

| Schema | Fungsi |
|---|---|
| `account_master` | Menyimpan data customer dan account |
| `funds_master` | Menyimpan data saldo rekening |
| `transaction_master` | Menyimpan data transaksi |

---

### 3.2 Vertical Fragmentation

Vertical fragmentation dilakukan dengan memisahkan data customer menjadi dua tabel.

| Tabel | Fungsi |
|---|---|
| `customer_identity` | Menyimpan data identitas customer |
| `customer_address` | Menyimpan data alamat customer |

Dengan pemisahan ini, data customer menjadi lebih terstruktur dan mudah dikelola.

---

### 3.3 Horizontal Fragmentation

Horizontal fragmentation dilakukan pada tabel transaksi menggunakan **partitioning berdasarkan tanggal transaksi**.

Tabel utama:

```sql
transaction_master.transactions
```

Kemudian tabel tersebut dibagi menjadi beberapa partisi:

| Partisi | Periode |
|---|---|
| `transactions_2026_q1` | Januari - Maret 2026 |
| `transactions_2026_q2` | April - Juni 2026 |
| `transactions_2026_q3` | Juli - September 2026 |
| `transactions_2026_q4` | Oktober - Desember 2026 |
| `transactions_default` | Data di luar periode yang ditentukan |

---

## 4. Struktur Database

Database terdiri dari beberapa tabel utama berikut:

| Schema | Tabel | Keterangan |
|---|---|---|
| `account_master` | `customer_identity` | Data identitas customer |
| `account_master` | `customer_address` | Data alamat customer |
| `account_master` | `account_types` | Data jenis rekening |
| `account_master` | `accounts` | Data rekening customer |
| `funds_master` | `account_balances` | Data saldo rekening |
| `transaction_master` | `transactions` | Data transaksi utama |
| `transaction_master` | `transactions_2026_q1` | Fragment transaksi Q1 |
| `transaction_master` | `transactions_2026_q2` | Fragment transaksi Q2 |
| `transaction_master` | `transactions_2026_q3` | Fragment transaksi Q3 |
| `transaction_master` | `transactions_2026_q4` | Fragment transaksi Q4 |

---

## 5. ER Diagram

Berikut rancangan ER Diagram dari database yang dibuat:

```mermaid
erDiagram
    CUSTOMER_IDENTITY ||--|| CUSTOMER_ADDRESS : has
    CUSTOMER_IDENTITY ||--o{ ACCOUNTS : owns
    ACCOUNT_TYPES ||--o{ ACCOUNTS : categorizes
    ACCOUNTS ||--|| ACCOUNT_BALANCES : has
    ACCOUNTS ||--o{ TRANSACTIONS : source
    ACCOUNTS ||--o{ TRANSACTIONS : destination

    CUSTOMER_IDENTITY {
        bigint customer_id PK
        varchar full_name
        varchar email
        varchar phone
        timestamp created_at
    }

    CUSTOMER_ADDRESS {
        bigint customer_id PK, FK
        text street_address
        varchar city
        varchar province
        varchar region
        varchar postal_code
    }

    ACCOUNT_TYPES {
        smallint account_type_id PK
        varchar type_name
        numeric minimum_balance
    }

    ACCOUNTS {
        bigint account_id PK
        bigint customer_id FK
        smallint account_type_id FK
        varchar account_number
        varchar branch_region
        varchar account_status
        timestamp opened_at
    }

    ACCOUNT_BALANCES {
        bigint balance_id PK
        bigint account_id FK
        char currency_code
        numeric available_balance
        numeric hold_balance
        timestamp updated_at
    }

    TRANSACTIONS {
        bigint transaction_id PK
        date transaction_date PK
        bigint source_account_id FK
        bigint destination_account_id FK
        varchar transaction_type
        numeric amount
        varchar transaction_status
        text description
        timestamp created_at
    }
```

---

## 6. Relasi Antar Tabel

Berikut penjelasan relasi antar tabel:

| Relasi | Jenis Relasi | Keterangan |
|---|---|---|
| `customer_identity` ke `customer_address` | One to One | Satu customer memiliki satu alamat |
| `customer_identity` ke `accounts` | One to Many | Satu customer dapat memiliki banyak rekening |
| `account_types` ke `accounts` | One to Many | Satu jenis rekening dapat digunakan oleh banyak account |
| `accounts` ke `account_balances` | One to One | Satu account memiliki satu saldo |
| `accounts` ke `transactions` | One to Many | Satu account dapat memiliki banyak transaksi |

---

## 7. Struktur Folder Project

Contoh struktur folder project:

```text
database-fragmentation-postgresql/
│
├── docker-compose.yml
├── database_fragmentation.sql
└── README.md
```

Keterangan:

| File | Fungsi |
|---|---|
| `docker-compose.yml` | Untuk menjalankan PostgreSQL dan pgAdmin |
| `database_fragmentation.sql` | Berisi script SQL pembuatan schema dan tabel |
| `README.md` | Dokumentasi project |

---

## 8. Cara Menjalankan Project

### Step 1: Jalankan Docker Container

Pastikan Docker sudah berjalan di laptop, lalu jalankan command berikut:

```bash
docker compose up -d
```

Command tersebut akan menjalankan container PostgreSQL dan pgAdmin.

---

### Step 2: Cek Container

Untuk memastikan container berjalan, gunakan command berikut:

```bash
docker ps
```

Pastikan container berikut muncul:

```text
postgresql-account-master
pgadmin
```

---

### Step 3: Buka pgAdmin

Buka browser, lalu akses:

```text
http://localhost:5050
```

Login menggunakan akun berikut:

```text
Email    : pgadmin4@pgadmin.org
Password : admin
```

---

### Step 4: Register Server PostgreSQL di pgAdmin

Setelah masuk ke pgAdmin, lakukan langkah berikut:

1. Klik kanan menu **Servers**
2. Pilih **Register**
3. Pilih **Server**

Pada tab **General**, isi:

```text
Name: PostgreSQL Account Master
```

Pada tab **Connection**, isi:

```text
Host name/address : postgresql-account-master
Port              : 5432
Maintenance DB    : account_db
Username          : account_master_db
Password          : secret_password
```

Kemudian klik **Save**.

---

### Step 5: Jalankan Script SQL

Setelah server PostgreSQL berhasil terhubung:

1. Klik database `account_db`
2. Klik kanan
3. Pilih **Query Tool**
4. Copy script dari file `database_fragmentation.sql`
5. Klik tombol **Execute / Run**

Jika berhasil, maka schema berikut akan terbentuk:

```text
account_master
funds_master
transaction_master
```

---

## 9. Query untuk Mengecek Schema

Gunakan query berikut untuk melihat schema yang sudah dibuat:

```sql
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('account_master', 'funds_master', 'transaction_master');
```

---

## 10. Query untuk Mengecek Daftar Tabel

Gunakan query berikut untuk melihat daftar tabel:

```sql
SELECT 
    table_schema, 
    table_name
FROM information_schema.tables
WHERE table_schema IN ('account_master', 'funds_master', 'transaction_master')
ORDER BY table_schema, table_name;
```

---

## 11. Query untuk Melihat Data Customer Lengkap

Karena data customer menggunakan vertical fragmentation, maka data customer dipisah menjadi dua tabel:

- `customer_identity`
- `customer_address`

Untuk menampilkan data customer secara lengkap, gunakan query berikut:

```sql
SELECT
    ci.customer_id,
    ci.full_name,
    ci.email,
    ci.phone,
    ca.street_address,
    ca.city,
    ca.province,
    ca.region,
    ca.postal_code
FROM account_master.customer_identity ci
JOIN account_master.customer_address ca
    ON ci.customer_id = ca.customer_id;
```

---

## 12. Query untuk Melihat Account dan Saldo

Query berikut digunakan untuk menampilkan data rekening beserta saldo:

```sql
SELECT
    a.account_id,
    a.account_number,
    ci.full_name,
    at.type_name,
    a.branch_region,
    ab.currency_code,
    ab.available_balance,
    ab.hold_balance,
    a.account_status
FROM account_master.accounts a
JOIN account_master.customer_identity ci
    ON a.customer_id = ci.customer_id
JOIN account_master.account_types at
    ON a.account_type_id = at.account_type_id
JOIN funds_master.account_balances ab
    ON a.account_id = ab.account_id;
```

---

## 13. Query untuk Membuktikan Horizontal Fragmentation

Query berikut digunakan untuk membuktikan bahwa data transaksi masuk ke partisi yang berbeda berdasarkan tanggal transaksi:

```sql
SELECT
    tableoid::regclass AS physical_fragment,
    transaction_id,
    transaction_date,
    transaction_type,
    amount,
    transaction_status,
    description
FROM transaction_master.transactions
ORDER BY transaction_date;
```

Contoh hasil yang diharapkan:

```text
transaction_master.transactions_2026_q1
transaction_master.transactions_2026_q2
transaction_master.transactions_2026_q3
transaction_master.transactions_2026_q4
```

Jika hasil tersebut muncul, berarti horizontal fragmentation berhasil diterapkan.

---

## 14. Query untuk Melihat Fragment Berdasarkan Region

Selain partition berdasarkan tanggal, dibuat juga view untuk melihat data account berdasarkan wilayah.

### Melihat Account Region WEST

```sql
SELECT *
FROM account_master.accounts_west;
```

### Melihat Account Region CENTRAL

```sql
SELECT *
FROM account_master.accounts_central;
```

### Melihat Account Region EAST

```sql
SELECT *
FROM account_master.accounts_east;
```

---

## 15. Penjelasan Desain Database

Pada project ini, database dirancang dengan pendekatan fragmentation agar data dapat dikelola dengan lebih baik. Fragmentation dilakukan dengan membagi data ke dalam beberapa schema, yaitu `account_master`, `funds_master`, dan `transaction_master`.

Schema `account_master` digunakan untuk menyimpan data customer dan rekening. Pada schema ini diterapkan vertical fragmentation, yaitu pemisahan data customer menjadi tabel `customer_identity` dan `customer_address`. Pemisahan ini membuat data identitas dan data alamat menjadi lebih terstruktur.

Schema `funds_master` digunakan untuk menyimpan informasi saldo rekening. Data saldo dipisahkan dari data account agar pengelolaan data keuangan menjadi lebih jelas.

Schema `transaction_master` digunakan untuk menyimpan data transaksi. Pada schema ini diterapkan horizontal fragmentation menggunakan partitioning berdasarkan kolom `transaction_date`. Data transaksi dipisahkan menjadi beberapa partisi berdasarkan kuartal, yaitu Q1, Q2, Q3, dan Q4.

Dengan rancangan ini, database menjadi lebih rapi, mudah dikembangkan, dan lebih efisien untuk menangani data dalam jumlah besar.

---

## 16. Keunggulan Desain

Beberapa keunggulan dari desain database ini adalah:

1. Struktur database lebih rapi karena dibagi berdasarkan domain data.
2. Data customer lebih terorganisir karena identitas dan alamat dipisahkan.
3. Data transaksi lebih efisien karena menggunakan partitioning berdasarkan tanggal.
4. Relasi antar tabel tetap terjaga menggunakan primary key dan foreign key.
5. Database lebih mudah dikembangkan jika sistem semakin besar.
6. Query transaksi dapat lebih optimal karena data sudah dibagi ke beberapa partisi.

---

## 17. Kesimpulan

Project ini berhasil membuat rancangan schema database berdasarkan ER Diagram menggunakan PostgreSQL. Database dirancang dengan menerapkan konsep schema fragmentation, vertical fragmentation, dan horizontal fragmentation.

Schema fragmentation diterapkan dengan membagi database menjadi tiga schema utama, yaitu `account_master`, `funds_master`, dan `transaction_master`. Vertical fragmentation diterapkan pada data customer dengan memisahkan identitas dan alamat customer. Horizontal fragmentation diterapkan pada data transaksi dengan membagi tabel transaksi berdasarkan tanggal transaksi menggunakan partitioning.

Dengan desain ini, database menjadi lebih terstruktur, mudah dipahami, dan sesuai dengan konsep fragmentation pada sistem basis data terdistribusi.

---

## 18. Troubleshooting

### Masalah 1: pgAdmin tidak bisa connect ke PostgreSQL

Pastikan bagian connection di pgAdmin menggunakan host berikut:

```text
postgresql-account-master
```

Bukan:

```text
localhost
```

Jika pgAdmin berjalan di dalam Docker, maka host harus menggunakan nama service/container PostgreSQL.

---

### Masalah 2: Port 5432 sudah digunakan

Jika port `5432` sudah digunakan oleh PostgreSQL lain di laptop, ubah bagian port pada `docker-compose.yml`.

Contoh:

```yaml
ports:
  - "5433:5432"
```

Jika menggunakan port ini, maka koneksi dari luar Docker menggunakan port `5433`.

---

### Masalah 3: Container tidak berjalan

Cek log container dengan command:

```bash
docker logs postgresql-account-master
```

atau:

```bash
docker logs pgadmin
```

---

### Masalah 4: Ingin reset ulang database

Hentikan dan hapus container dengan command:

```bash
docker compose down
```

Jika ingin menghapus volume database juga, gunakan:

```bash
docker compose down -v
```

Setelah itu jalankan ulang:

```bash
docker compose up -d
```

---

## 19. Author

Nama  : Fina Valentina
Tugas : Design the Fragmentation and Create Schema of ER Diagram on PostgreSQL  
DBMS  : PostgreSQL  