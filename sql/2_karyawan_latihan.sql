-- 1
-- Tampilkan semua kolom dan semua baris dari karyawan
SELECT *
FROM karyawan;

-- 2
-- Tampilkan hanya nama, jabatan, gaji, dengan kolom gaji diberi alias gaji_bulanan
SELECT nama, jabatan, gaji AS gaji_bulanan
FROM karyawan;

-- 3
-- Tampilkan daftar departemen yang unik (tanpa duplikat)
SELECT DISTINCT departemen
FROM karyawan;

-- 4
-- Tampilkan karyawan yang berkota 'Tasikmalaya'
SELECT *
FROM karyawan
WHERE kota = 'Tasikmalaya';

-- 5
-- Tampilkan karyawan departemen 'IT' dengan gaji di atas 9000000
SELECT *
FROM karyawan
WHERE departemen = 'IT' AND gaji > 9000000;

-- 6
-- Tampilkan karyawan yang berkota 'Garut' atau 'Tasikmalaya', dengan "IN"
SELECT *
FROM karyawan
WHERE kota IN ('Garut', 'Tasikmalaya');

-- 7
-- Tampilkan karyawan bergaji antara 6000000 dan 8000000, diurutkan dari gaji tertinggi
SELECT *
FROM karyawan
WHERE gaji BETWEEN 6000000 AND 8000000
ORDER BY gaji DESC;

-- 8
-- Tampilkan karyawan yang jabatannya mengandung kata "Manajer"
SELECT *
FROM karyawan
WHERE jabatan LIKE '%Manajer%';

-- 9
-- Tampilkan karyawan yang belum punya email
SELECT *
FROM karyawan
WHERE email IS NULL;

-- 10
-- TANTANGAN: Tampilkan nama, departemen, dan tanggal masuk karyawan yang masuk sejak 1 januari 2022,
--		bukan dari departemen 'IT', diurutkan dari yang paling baru masuk, ambil 3 teratas
SELECT nama, departemen, tanggal_masuk
FROM karyawan
WHERE tanggal_masuk >= '2022-01-01' AND departemen <> 'IT'
ORDER BY tanggal_masuk DESC
LIMIT 3;










