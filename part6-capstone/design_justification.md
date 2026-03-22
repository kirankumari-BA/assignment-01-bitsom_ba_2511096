# Part 6 — Capstone Design Justification

---

## Storage Systems

**Goal 1 — Predict patient readmission risk**
The **Data Lake (Delta Lake / DuckDB)** stores large volumes of historical treatment data — past diagnoses, lab results, medications, and discharge records. ML model training needs this historical data in bulk, which a transactional database cannot handle efficiently. Delta Lake supports ACID transactions on raw files and DuckDB allows fast analytical queries directly on parquet files without any data movement.

**Goal 2 — Allow doctors to query patient history in plain English**
A **Vector Database** stores embeddings of patient history. When a doctor asks "Has this patient had a cardiac event before?", the system searches these embeddings semantically and returns relevant records. This is combined with an LLM using the RAG pattern to generate a clear, readable answer grounded in real patient data.

**Goal 3 — Generate monthly reports for hospital management**
The **Data Warehouse (Star Schema)** is purpose-built for this goal. Data from the SQL database and MongoDB is loaded via ETL into fact and dimension tables, making it fast to query bed occupancy, department-wise costs, and admission trends. The BI and Reporting Analytics layer connects directly to this warehouse.

**Goal 4 — Stream and store real-time ICU vitals**
The **SQL Database (RDBMS)** handles structured vitals like heart rate and blood pressure, while **MongoDB (NoSQL)** handles unstructured device logs and free-text notes. Both receive data through the ETL ingestion layer in real time and feed the BI Reporting Dashboard for live monitoring.

---

## OLTP vs OLAP Boundary

The **OLTP boundary** covers the SQL Database and MongoDB — the two live operational systems. Every patient admission, ICU reading, doctor note, and prescription is written here first. These systems are optimised for fast, consistent individual row reads and writes.

The **OLAP boundary** begins right after the ETL Process in the diagram. Once data crosses into the Data Warehouse or Data Lake, it is used only for analytical queries — monthly reports, ML training, and semantic search. No analytical query ever touches the live OLTP systems directly, which keeps the hospital's clinical operations fast and uninterrupted.

---

## Trade-offs

**Trade-off: Data duplication and consistency lag**

Patient data exists in multiple systems — SQL database, Data Lake, Data Warehouse, and Vector Database. When a record is updated in the SQL database, the change does not reach the warehouse or lake until the next ETL run, which creates a time gap where reports and ML models may use outdated information.

**Mitigation:**
1. **More frequent ETL runs** — Schedule ETL every few hours instead of nightly to reduce the lag.
2. **Change Data Capture (CDC)** — Use Debezium to stream every SQL change instantly into the Data Lake, reducing lag from hours to minutes.
3. **Direct SQL queries for urgent decisions** — For critical clinical decisions, doctors query the live SQL database directly so they always see the latest patient data.