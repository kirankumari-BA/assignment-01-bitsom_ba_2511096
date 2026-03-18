## Anomaly Analysis

Based on the data in `orders_flat.csv`, here are specific examples of database anomalies:

### 1. Insert Anomaly
**Definition:** The inability to insert data because other data is missing.
* **Example:** We cannot add a new product (e.g., `product_id` 'P009', 'Mechanical Keyboard') into the system without an actual order being placed. Because `order_id` is likely a required field in this flat structure, product information cannot exist independently of a transaction.

### 2. Update Anomaly
**Definition:** When data is inconsistent because a change was not applied to all rows containing the same entity.
* **Example (Sales Rep Address):** * In **Row 2** (Order ORD1114), Sales Rep **Deepak Joshi (SR01)** has the office address: `"Mumbai HQ, Nariman Point, Mumbai - 400021"`.
    * In **Row 185** (Order ORD1176), the same Sales Rep **Deepak Joshi (SR01)** has the address: `"Mumbai HQ, Nariman Pt, Mumbai - 400021"`.
    * Because the address is repeated in every order row, updating his office location requires changing hundreds of rows, leading to the inconsistency seen here where "Point" was shortened to "Pt" in some records but not others.

### 3. Delete Anomaly
**Definition:** When deleting a record unintentionally results in the loss of other unrelated data.
* **Example (Customer Data):** * Look at **Row 2** (Order ORD1114) for customer **Rohan Mehta (C001)**. If this specific order is deleted from the spreadsheet to clean up old transactions, we lose all record of Rohan Mehta’s email (`rohan@gmail.com`) and city (`Mumbai`), as that information is only stored within the order rows.