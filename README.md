# SQL-Data-warehouse-project
A my-sql based project based on data warehousing

<img width="782" height="472" alt="image" src="https://github.com/user-attachments/assets/82588ab7-8f95-4ff8-8962-f45c36c6de97" />

<img width="961" height="398" alt="image" src="https://github.com/user-attachments/assets/7a88cd27-357b-49c3-9c05-68da4ab7c5d8" />
# Gold Layer Data Catalog

This catalog documents the analytical views exposed in the `gold` schema of the SQL Server data warehouse.

- [1. `gold.dim_customers`](#1-golddim_customers)
- [2. `gold.dim_products`](#2-golddim_products)
- [3. `gold.fact_sales`](#3-goldfact_sales)

---

## 1. `gold.dim_customers`

- **Purpose:** Stores customer details enriched with demographic and geographic data.
- **Grain:** One row per unique customer (`customer_key`).

| Column Name | Data Type | Nullable | Description |
| :--- | :--- | :---: | :--- |
| `customer_key` | `INT` | No | Surrogate key uniquely identifying each customer record in the dimension table. |
| `customer_id` | `INT` | Yes | Unique numerical identifier assigned to each customer. |
| `customer_number` | `NVARCHAR(50)` | Yes | Alphanumeric identifier representing the customer, used for tracking and referencing. |
| `first_name` | `NVARCHAR(50)` | Yes | The customer's first name, as recorded in the system. |
| `last_name` | `NVARCHAR(50)` | Yes | The customer's last name or family name. |
| `country` | `NVARCHAR(50)` | No | Country of residence (e.g., `'Australia'`, `'United States'`, `'n/a'`). |
| `marital_status` | `NVARCHAR(50)` | No | Marital status of the customer (e.g., `'Married'`, `'Single'`, `'n/a'`). |
| `gender` | `NVARCHAR(50)` | No | Normalized gender prioritizing CRM with ERP fallback (e.g., `'Male'`, `'Female'`, `'n/a'`). |
| `birthdate` | `DATE` | Yes | Date of birth formatted as `YYYY-MM-DD` (e.g., `1971-10-06`). |
| `create_date` | `DATE` | Yes | Date when the customer record was created in the system. |

---

## 2. `gold.dim_products`

- **Purpose:** Provides information about current products and their attributes, categories, and maintenance metadata.
- **Grain:** One row per active product (`prd_end_dt IS NULL`).

| Column Name | Data Type | Nullable | Description |
| :--- | :--- | :---: | :--- |
| `product_key` | `INT` | No | Surrogate key uniquely identifying each product record in the dimension table. |
| `product_id` | `INT` | Yes | Unique numerical identifier assigned to each product in CRM. |
| `product_number` | `NVARCHAR(50)` | Yes | Alphanumeric product SKU/code used for tracking and joining to sales facts. |
| `product_name` | `NVARCHAR(50)` | Yes | Descriptive name of the product. |
| `category_id` | `NVARCHAR(50)` | Yes | Category identifier extracted from the product key (e.g., `'CO_RF'`). |
| `category` | `NVARCHAR(50)` | Yes | High-level product category from ERP (e.g., `'Bikes'`, `'Components'`). |
| `subcategory` | `NVARCHAR(50)` | Yes | Detailed product classification from ERP (e.g., `'Road Bikes'`). |
| `maintenance` | `NVARCHAR(50)` | Yes | Indicates whether the product requires maintenance (e.g., `'Yes'`, `'No'`). |
| `cost` | `INT` | No | Standard cost of the product (defaults to `0` when missing). |
| `product_line` | `NVARCHAR(50)` | No | Normalized product line (e.g., `'Mountain'`, `'Road'`, `'Touring'`, `'Other Sales'`, `'n/a'`). |
| `start_date` | `DATE` | Yes | Date when the current product version became active. |

---

## 3. `gold.fact_sales`

- **Purpose:** Stores transactional sales and order records linked to Gold dimension surrogate keys for star-schema analytics.
- **Grain:** One row per sales order line item.

| Column Name | Data Type | Nullable | Description |
| :--- | :--- | :---: | :--- |
| `order_number` | `NVARCHAR(50)` | Yes | Unique sales order or document identifier. |
| `product_key` | `INT` | Yes | Foreign/surrogate key referencing `gold.dim_products.product_key`. |
| `customer_key` | `INT` | Yes | Foreign/surrogate key referencing `gold.dim_customers.customer_key`. |
| `order_date` | `DATE` | Yes | Date the order was placed (`YYYY-MM-DD`). |
| `shipping_date` | `DATE` | Yes | Date the order was shipped to the customer (`YYYY-MM-DD`). |
| `due_date` | `DATE` | Yes | Date the order/payment was due (`YYYY-MM-DD`). |
| `sales_amount` | `DECIMAL(18,2)` | Yes | Total monetary value of the line item (verify against `INT` if your silver DDL uses integers). |
| `quantity` | `INT` | Yes | Number of units ordered in the transaction line. |
| `price` | `DECIMAL(18,2)` | Yes | Unit price at the time of sale (verify against `INT` if your silver DDL uses integers). |
````[cite: 2]

---

## Optional: `README.md` Overview Table

Add a compact index to your root `README.md` so visitors find the catalog immediately:

```markdown
| Gold Object | Type | Grain | Documentation |
| :--- | :--- | :--- | :--- |
| `gold.dim_customers` | View | 1 row / customer | [Data Catalog](docs/data_catalog.md#1-golddim_customers) |
| `gold.dim_products` | View | 1 row / active product | [Data Catalog](docs/data_catalog.md#2-golddim_products) |
| `gold.fact_sales` | View | 1 row / order line | [Data Catalog](docs/data_catalog.md#3-goldfact_sales) |
```

---

## Quick GitHub Tips

- **Commit directly in the browser or via CLI:** Create `docs/data_catalog.md`, paste the Markdown above, and commit to `main`.
- **Keep types honest:** If you ever alter `silver.crm_sales_details` or `gold.fact_sales` column types, update `docs/data_catalog.md` in the same PR—or generate a drift check from `INFORMATION_SCHEMA.COLUMNS` / `sys.dm_exec_describe_first_result_set`.


