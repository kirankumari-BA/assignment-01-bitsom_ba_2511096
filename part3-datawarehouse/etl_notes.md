# ETL Notes

## ETL Decisions

### Decision 1 — Date Format Standardisation
**Problem:** The `date` column in `retail_transactions.csv` contained three different formats across rows — `DD/MM/YYYY` (e.g. `29/08/2023`), `DD-MM-YYYY` (e.g. `20-02-2023`), and ISO 8601 `YYYY-MM-DD` (e.g. `2023-01-15`). This inconsistency would cause silent errors or wrong dates if loaded directly, since MySQL interprets `YYYY-MM-DD` natively but would reject or misparse the other two formats. For example, `29/08/2023` loaded as a string would not sort or filter correctly in `dim_date`.

**Resolution:** All dates were parsed using Python's `dateutil.parser.parse()` with `dayfirst=True` to correctly handle the ambiguous `DD/MM` and `DD-MM` formats. Every date was then written out in ISO 8601 format (`YYYY-MM-DD`) before being inserted into `dim_date`. The integer surrogate key `date_key` was derived from this cleaned value as `YYYYMMDD` (e.g. `2023-08-29` → `20230829`), ensuring fast range filtering without string comparison in the warehouse.

---

### Decision 2 — Category Casing and Label Inconsistency
**Problem:** The `category` column had five distinct raw values for what should have been three categories: `'electronics'`, `'Electronics'`, `'Grocery'`, `'Groceries'`, and `'Clothing'`. The lowercase `'electronics'` and mixed `'Grocery'`/`'Groceries'` variants would produce duplicate groups in any GROUP BY query, splitting revenue that belongs to the same category across multiple rows — directly corrupting Q1's output.

**Resolution:** A lookup map was applied during the transformation step to collapse all variants into three canonical values: `'electronics'` and `'Electronics'` → `'Electronics'`; `'Grocery'` → `'Groceries'`; `'Clothing'` remained unchanged. The standardised label was stored in `dim_product.category`, making it the single source of truth. All fact rows reference `dim_product` via a foreign key, so no raw category string ever reaches the warehouse — the fix is enforced structurally.

---

### Decision 3 — NULL Resolution for `store_city`
**Problem:** 19 rows in `retail_transactions.csv` had a NULL value in the `store_city` column. Since `dim_store` requires a non-null `store_city` (it is a descriptive attribute used in store-level reporting), these rows could not be loaded as-is without either rejecting them or producing incomplete dimension records. Dropping 19 rows would silently reduce the dataset by over 6%.

**Resolution:** Rather than dropping or flagging these rows, the NULL city was imputed deterministically using the `store_name` column, which was always populated. A fixed mapping was defined — e.g. `'Mumbai Central'` → `'Mumbai'`, `'Delhi South'` → `'Delhi'` — derived from rows where both columns were present. This is a safe imputation because each store name maps to exactly one city with no ambiguity. The resolved city was written into `dim_store`, and the 19 affected transactions were retained in full in `fact_sales`.