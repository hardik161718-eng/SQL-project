INSERT INTO silver.crm_prd_info (
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt
)
SELECT
    prd_id,
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
    SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
    prd_nm,
    ISNULL(prd_cost, 0) AS prd_cost,
    CASE UPPER(TRIM(prd_line))
        WHEN 'M' THEN 'Mountain'
        WHEN 'R' THEN 'Road'
        WHEN 'S' THEN 'Other Sales'
        WHEN 'T' THEN 'Touring'
        ELSE 'n/a'
    END AS prd_line,
    CAST(prd_start_dt AS DATE) AS prd_start_dt,
    DATEADD(
        DAY,
        -1,
        CAST(
            LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)
            AS DATE
        )
    ) AS prd_end_dt
FROM bronze.crm_prd_info;

-------------------------------------------------------------------
INSERT INTO silver.crm_sales_details (
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt,
    sls_sales,
    sls_quantity,
    sls_price
)
SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    CASE
        WHEN sls_order_dt IS NULL OR sls_order_dt = 0 OR LEN(CAST(sls_order_dt AS VARCHAR(20))) != 8 THEN NULL
        ELSE TRY_CAST(CAST(sls_order_dt AS VARCHAR(20)) AS DATE)
    END AS sls_order_dt,
    CASE
        WHEN sls_ship_dt IS NULL OR sls_ship_dt = 0 OR LEN(CAST(sls_ship_dt AS VARCHAR(20))) != 8 THEN NULL
        ELSE TRY_CAST(CAST(sls_ship_dt AS VARCHAR(20)) AS DATE)
    END AS sls_ship_dt,
    CASE
        WHEN sls_due_dt IS NULL OR sls_due_dt = 0 OR LEN(CAST(sls_due_dt AS VARCHAR(20))) != 8 THEN NULL
        ELSE TRY_CAST(CAST(sls_due_dt AS VARCHAR(20)) AS DATE)
    END AS sls_due_dt,
    CASE
        WHEN sales_num IS NULL
             OR sales_num <= 0
             OR (
                 qty_num IS NOT NULL
                 AND price_num IS NOT NULL
                 AND sales_num != qty_num * ABS(price_num)
             )
        THEN qty_num * ABS(price_num)
        ELSE sales_num
    END AS sls_sales,
    CAST(qty_num AS INT) AS sls_quantity,
    CASE
        WHEN price_num IS NULL
             OR price_num <= 0
             OR (
                 qty_num != 0
                 AND sales_num IS NOT NULL
                 AND price_num != sales_num / NULLIF(qty_num, 0)
             )
        THEN sales_num / NULLIF(qty_num, 0)
        ELSE price_num
    END AS sls_price
FROM (
    SELECT
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,
        sls_order_dt,
        sls_ship_dt,
        sls_due_dt,
        TRY_CAST(NULLIF(TRIM(CAST(sls_sales AS NVARCHAR(50))), '') AS DECIMAL(18, 2))    AS sales_num,
        TRY_CAST(NULLIF(TRIM(CAST(sls_quantity AS NVARCHAR(50))), '') AS DECIMAL(18, 2)) AS qty_num,
        TRY_CAST(NULLIF(TRIM(CAST(sls_price AS NVARCHAR(50))), '') AS DECIMAL(18, 2))    AS price_num
    FROM bronze.crm_sales_details
) AS src;

-----------------------------------------------------------------------------
INSERT INTO silver.erp_cust_az12 (
    cid,
    gen
)
SELECT
    CASE
        WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
        ELSE cid
    END AS cid,
    CASE
        WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'FEMALE'
        WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')   THEN 'MALE'
        ELSE 'n/a'
    END AS cntry
FROM bronze.erp_cust_az12;

----------------------------------------------------------------------------------
INSERT INTO silver.erp_loc_a101 (
    cid,
    cntry
)
SELECT
    REPLACE(cid, '-', '') AS cid,
    CASE
        WHEN TRIM(cntry) = 'DE' THEN 'GERMANY'
        WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
        ELSE TRIM(cntry)
    END AS cntry
FROM bronze.erp_loc_a101;
-----------------------------------------------------------------------------

INSERT INTO silver.crm_cust_info (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    dwh_create_date
)
SELECT
    cst_id,
    cst_key,
    TRIM(cst_firstname) AS cst_firstname,
    TRIM(cst_lastname)  AS cst_lastname,
    CASE UPPER(TRIM(cst_marital_status))
        WHEN 'S' THEN 'Single'
        WHEN 'M' THEN 'Married'
        ELSE 'n/a'
    END AS cst_marital_status,
    CASE UPPER(TRIM(cst_gndr))
        WHEN 'F' THEN 'Female'
        WHEN 'M' THEN 'Male'
        ELSE 'n/a'
    END AS cst_gndr,
    TRY_CONVERT(DATE, NULLIF(TRIM(CAST(cst_create_date AS VARCHAR(50))), '')) AS dwh_create_date
FROM (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY cst_id
            ORDER BY TRY_CONVERT(DATETIME2, NULLIF(TRIM(CAST(cst_create_date AS VARCHAR(50))), '')) DESC
        ) AS flag_last
    FROM bronze.crm_cust_info
) AS t
WHERE flag_last = 1;
-----------------------------------------------------------------------------------

INSERT INTO silver.erp_px_cat_g1v2 (
    id,
    cat,
    subcat,
    maintenance
)
SELECT
    TRIM(id)          AS id,
    TRIM(cat)         AS cat,
    TRIM(subcat)      AS subcat,
    TRIM(maintenance) AS maintenance
FROM bronze.erp_px_cat_g1v2;
