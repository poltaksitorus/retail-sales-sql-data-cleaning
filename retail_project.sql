USE retail;
-- Buat tabel staging untuk menyalin semua data dari sumber
--SELECT 
--	* 
--INTO retail_sales_staging 
--FROM retail_sales;

-- Data Cleaning
SELECT * FROM retail_sales;

-- 1. Remove Duplicates
-- 2. Standardize the Data
-- 3. Null Values or blank values
-- 4. Remove Any Columns


-- Cek Konsistensi penulisan 
SELECT DISTINCT Category FROM retail_sales_staging;
SELECT DISTINCT Payment_Method FROM retail_sales_staging;
SELECT DISTINCT Location FROM retail_sales_staging;
SELECT DISTINCT Discount_Applied FROM retail_sales_staging;

-- Buat CTE untuk cek data duplikat
WITH check_duplicate AS (
	SELECT 
		*,
		ROW_NUMBER() OVER (
			PARTITION BY 
				Transaction_ID
			ORDER BY Transaction_ID
		) AS row_num
	FROM retail_sales_staging
)
SELECT * FROM check_duplicate
WHERE row_num > 1;

-- Hapus data duplikat dari check_duplicate yang memiliki row_num > 1
WITH check_duplicate AS (
	SELECT 
		*,
		ROW_NUMBER() OVER (
			PARTITION BY 
				Transaction_ID
			ORDER BY Transaction_ID
		) AS row_num
	FROM retail_sales_staging
)
DELETE FROM check_duplicate
WHERE row_num > 1;


-- Standardizing Data: untuk melihat apakah ada penulisan yang salah
SELECT DISTINCT
	Customer_ID
FROM retail_sales_staging;

SELECT DISTINCT 
	Payment_Method
FROM retail_sales_staging;

SELECT DISTINCT 
	Location
FROM retail_sales_staging;

SELECT DISTINCT 
	Item
FROM retail_sales_staging
ORDER BY Item;



-- Delete Data yang bernilai NULL (Pastikan menghapus data yang tidak dapat dipertahankan)

-- Menghapus data yang Quantity dan Total_Spent nya NULL
SELECT
	*
FROM retail_sales_staging
WHERE Quantity IS NULL AND Total_Spent IS NULL;

DELETE FROM retail_sales_staging
WHERE Quantity IS NULL AND Total_Spent IS NULL;

-- Mengali Total_Spent menjadi 10x lipat agar menjadi harga yang seharusnya
SELECT
	*,
	(Price_Per_Unit * Quantity) AS Seharusnya
FROM retail_sales_staging
WHERE Price_Per_Unit IS NOT NULL
AND Quantity IS NOT NULL
AND Total_Spent IS NOT NULL
AND (Price_Per_Unit * Quantity) <> Total_Spent;

UPDATE retail_sales_staging
SET Total_Spent = Total_Spent * 10
WHERE Total_Spent IS NOT NULL;

-- Hitung Price_Per_Unit yang NULL berdasarkan nilai Quantity dan Total_Spent
UPDATE retail_sales_staging
SET Price_Per_Unit = Total_Spent / NULLIF(Quantity, 0)
WHERE Price_Per_Unit IS NULL
AND Total_Spent IS NOT NULL
AND Quantity IS NOT NULL;


-- Deskripsikan Item berdasarkan Category dan Price_Per_Unit

-- a. Membuat Tabel acuan yang Item nya lengkap (menggunakan Common Table Expression)
WITH daftar_item AS (
	SELECT
		Category,
		Price_Per_Unit,
		MIN(Item) AS Nama_Item
	FROM retail_sales_staging
	WHERE Item IS NOT NULL AND Price_Per_Unit IS NOT NULL
	GROUP BY Category, Price_Per_Unit
	HAVING COUNT(DISTINCT Item) = 1
)
SELECT * FROM daftar_item;

-- b. Mapping kolom Item pada tabel retail_sales_staging dengan daftar_item
WITH daftar_item AS (
	SELECT
		Category,
		Price_Per_Unit,
		MIN(Item) AS Nama_Item
	FROM retail_sales_staging
	WHERE Item IS NOT NULL AND Price_Per_Unit IS NOT NULL
	GROUP BY Category, Price_Per_Unit
	HAVING COUNT(DISTINCT Item) = 1
)
UPDATE tabel_utama
SET tabel_utama.Item = tabel_acuan.Nama_Item
FROM retail_sales_staging AS tabel_utama
JOIN daftar_item AS  tabel_acuan
	ON tabel_utama.Category = tabel_acuan.Category
AND tabel_utama.Price_Per_Unit = tabel_acuan.Price_Per_Unit
WHERE tabel_utama.Item IS NULL;


-- Ubah NULL pada Discount_Applied menjadi 0
ALTER TABLE retail_sales_staging
ALTER COLUMN Discount_Applied VARCHAR(10);

UPDATE retail_sales_staging
SET Discount_Applied = CASE
	WHEN Discount_Applied = '1' THEN 'Yes'
	WHEN Discount_Applied = '0' THEN 'No'
	ELSE 'Unknown'
END;

SELECT * FROM retail_sales_staging