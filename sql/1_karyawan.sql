-- Latihan Minggu 1 Hari 1: SELECT, WHERE, ORDER BY, LIMIT
-- Jalankan seluruh file ini sekali (F5) di Query Tool pgAdmin.
-- Aman dijalankan ulang: tabel lama akan dihapus lalu dibuat lagi.

DROP TABLE IF EXISTS karyawan;

CREATE TABLE karyawan (
    id            SERIAL PRIMARY KEY,
    nama          VARCHAR(50) NOT NULL,
    departemen    VARCHAR(30) NOT NULL,
    jabatan       VARCHAR(40) NOT NULL,
    kota          VARCHAR(30) NOT NULL,
    gaji          INTEGER NOT NULL,
    tanggal_masuk DATE NOT NULL,
    email         VARCHAR(60)
);

INSERT INTO karyawan (nama, departemen, jabatan, kota, gaji, tanggal_masuk, email) VALUES
('Andi Pratama',     'IT',          'Data Analyst',        'Bandung',     9500000,  '2021-03-15', 'andi.pratama@contoh.id'),
('Budi Santoso',     'IT',          'Software Engineer',   'Jakarta',     12000000, '2019-07-01', 'budi.santoso@contoh.id'),
('Citra Lestari',    'Keuangan',    'Akuntan',             'Tasikmalaya', 7500000,  '2022-01-10', 'citra.lestari@contoh.id'),
('Dewi Anggraini',   'HRD',         'Staf HRD',            'Bandung',     6500000,  '2023-02-20', NULL),
('Eko Wijaya',       'Pemasaran',   'Marketing Executive', 'Surabaya',    7000000,  '2020-09-05', 'eko.wijaya@contoh.id'),
('Fitri Handayani',  'Keuangan',    'Manajer Keuangan',    'Jakarta',     15000000, '2018-05-12', 'fitri.handayani@contoh.id'),
('Gilang Ramadhan',  'IT',          'DevOps Engineer',     'Bandung',     11000000, '2020-11-23', 'gilang.ramadhan@contoh.id'),
('Hana Permata',     'Pemasaran',   'Manajer Pemasaran',   'Jakarta',     14000000, '2017-08-30', 'hana.permata@contoh.id'),
('Indra Kusuma',     'Operasional', 'Supervisor Gudang',   'Tasikmalaya', 6800000,  '2021-06-14', NULL),
('Joko Susilo',      'Operasional', 'Staf Gudang',         'Garut',       4500000,  '2023-09-01', 'joko.susilo@contoh.id'),
('Kartika Sari',     'HRD',         'Manajer HRD',         'Bandung',     13500000, '2018-02-19', 'kartika.sari@contoh.id'),
('Lukman Hakim',     'IT',          'Data Analyst',        'Surabaya',    9000000,  '2022-04-04', 'lukman.hakim@contoh.id'),
('Maya Putri',       'Pemasaran',   'Content Specialist',  'Tasikmalaya', 6000000,  '2023-05-15', 'maya.putri@contoh.id'),
('Nanda Firmansyah', 'Keuangan',    'Staf Keuangan',       'Garut',       5500000,  '2024-01-08', NULL),
('Oki Setiawan',     'Operasional', 'Manajer Operasional', 'Jakarta',     14500000, '2016-10-10', 'oki.setiawan@contoh.id'),
('Putri Maharani',   'IT',          'UI/UX Designer',      'Bandung',     8500000,  '2021-12-01', 'putri.maharani@contoh.id'),
('Rizky Fauzan',     'IT',          'Software Engineer',   'Tasikmalaya', 10000000, '2022-08-22', 'rizky.fauzan@contoh.id'),
('Siti Nurhaliza',   'HRD',         'Staf HRD',            'Garut',       5800000,  '2024-03-11', 'siti.nurhaliza@contoh.id'),
('Tono Hartono',     'Operasional', 'Staf Gudang',         'Tasikmalaya', 4800000,  '2022-11-07', NULL),
('Umi Kalsum',       'Pemasaran',   'Marketing Executive', 'Bandung',     7200000,  '2021-01-25', 'umi.kalsum@contoh.id');

-- Cek: harus menghasilkan 20
SELECT COUNT(*) FROM karyawan;