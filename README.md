# Retail Sales Data Cleaning
* Tools: SQL Server Management Studio (SSMS)
* Dataset Source: Kaggle - Retail Store Dataset
* Total data awal: 12.575
* Total data bersih: 11.971

## Tujuan Proyek
1. Mengidentifikasi Missing Fields, Duplicate Records, dan Inconsistent Formatting
2. Menghasilkan dataset yang bersih dan siap dipakai untuk membuat keputusan bisnis

## Analisa
Beberapa masalah ditemukan pada dataset awal, yaitu:
1. Kesalahan pada Skala nilai Total_Spent yang dimana bernilai 10x lebih kecil.
   <img width="442" height="176" alt="image" src="https://github.com/user-attachments/assets/5fe0037a-d5e1-43ca-9161-2b717054d396" />
2. 609 row memiliki Quantity dan Total_Spent yang bernilai NULL secara bersamaan sehingga tidak dapat menghitung Price_Per_Unit nya
3. 1.213 row memiliki Items yang bernilai NULL. Hal ini dapat diatasi dengan melihat Category dan Price_Per_Unit suatu Item.
4. 4.199 row memiliki Discount_Applied yang bernilai NULL. Hal ini diatasi dengan mengubah nilai NULL menjadi 'Unknown', nilai 0 menjadi 'No', dan nilai 1 menjadi 'Yes'.

Beberapa pengecekan dilakukan untuk validasi data:
1. Pengecekan data duplikat
   ```sql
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
   ```
2. Pengecekan kesalahan penulisan pada Category, Payment_Method, Location, dan Dicsount_Applied
   ```sql
   SELECT DISTINCT Category FROM retail_sales_staging;
   SELECT DISTINCT Payment_Method FROM retail_sales_staging;
   SELECT DISTINCT Location FROM retail_sales_staging;
   SELECT DISTINCT Discount_Applied FROM retail_sales_staging;
   ```
4. Tidak langsung menghapus seluruh data yang memiliki baris NULL
