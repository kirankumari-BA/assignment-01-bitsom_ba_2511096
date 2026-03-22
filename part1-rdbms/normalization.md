## Anomaly Analysis

### 1. Insert Anomaly : 
The inability to insert data because other data is missing.
* **Example:** We cannot add a new product (e.g., `product_id` 'P009', 'Mechanical Keyboard') into the system without an actual order being placed. Because `order_id` is likely a required field in this flat structure, product information cannot exist independently of a transaction.

### 2. Update Anomaly :
 When data is inconsistent because a change was not applied to all rows containing the same entity.
* **Example (Sales Rep Address):** * In **Row 2** (Order ORD1114), Sales Rep **Deepak Joshi (SR01)** has the office address: `"Mumbai HQ, Nariman Point, Mumbai - 400021"`.
    * In **Row 185** (Order ORD1176), the same Sales Rep **Deepak Joshi (SR01)** has the address: `"Mumbai HQ, Nariman Pt, Mumbai - 400021"`.
    * Because the address is repeated in every order row, updating his office location requires changing hundreds of rows, leading to the inconsistency seen here where "Point" was shortened to "Pt" in some records but not others.

### 3. Delete Anomaly :
 When deleting a record unintentionally results in the loss of other unrelated data.
* **Example (Customer Data):** * Look at **Row 2** (Order ORD1114) for customer **Rohan Mehta (C001)**. If this specific order is deleted from the spreadsheet to clean up old transactions, we lose all record of Rohan Mehta’s email (`rohan@gmail.com`) and city (`Mumbai`), as that information is only stored within the order rows.





## Normalization Justification :

While a single flat table may appear simpler for initial data entry, maintaining everything in one file like orders_flat.csv is not "simple"—it is a liability that leads to data corruption and operational inefficiency. Normalization to Third Normal Form (3NF) is a necessary standard for any professional retail system, and the provided dataset proves exactly why.

Firstly, the argument for simplicity is refuted by the Update Anomalies present in the data. For instance, Sales Rep Deepak Joshi (SR01) has his office address recorded differently in various rows (e.g., "Nariman Point" vs. "Nariman Pt"). In a flat table, updating a single piece of information requires searching and changing hundreds of rows, which inevitably leads to human error and inconsistent data. By normalizing this into a SalesReps table, we ensure a "single version of truth" where an address is updated once and reflected everywhere.

Secondly, the flat structure creates Insert and Delete Anomalies that hinder business growth. We cannot add a new product to our catalog, such as a "Gaming Mouse," until an order is placed for it because the table requires an order_id. Conversely, if we delete the only order for Rohan Mehta (C001) to save space, we lose his contact information entirely. Normalization separates these entities into Products and Customers tables, allowing us to manage our catalog and customer relationships independently of transactions.

Finally, the redundancy in the flat file is a waste of resources. Storing long strings like office addresses and customer emails repeatedly for every transaction increases storage costs and slows down query performance as the dataset grows. Normalization is not over-engineering; it is the fundamental practice of ensuring data integrity, scalability, and reliability.