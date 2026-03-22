# Architecture Choice — Part 5 (Subjective)

## Architecture Recommendation

**Recommended architecture: Data Lakehouse**

For a fast-growing food delivery startup ingesting GPS location logs, customer text reviews, payment transactions, and restaurant menu images, a **Data Lakehouse** is the most appropriate storage architecture. Here are four specific reasons:

**1. Native support for all data modalities.**
The startup's four data types span structured (payments), semi-structured (GPS streams, JSON reviews), and unstructured (menu images) formats. A traditional Data Warehouse ingests only structured, pre-modelled data and would reject images or raw GPS logs without expensive ETL pipelines. A Lakehouse stores all formats natively on cheap object storage using open formats (Delta Lake / Apache Iceberg) while still exposing a SQL query layer for analysts.

**2. ACID transactions for payment correctness.**
Payment records require exactly-once write guarantees, support for late-arriving corrections, and the ability to roll back erroneous writes. Lakehouse table formats (Delta Lake, Iceberg) provide full ACID semantics directly on object storage — something a raw Data Lake cannot guarantee — without the per-TB cost of a fully managed Data Warehouse.

**3. Unified batch and real-time ingestion.**
GPS logs arrive as high-frequency streams; payment reconciliation runs in nightly batches; ML teams need months of review history for sentiment models. A Lakehouse supports both streaming writes (via Kafka or Spark Structured Streaming) and batch reads against the same tables, eliminating the dual-pipeline complexity of a Lambda architecture.

**4. Cost-efficient scalability with governance.**
As the startup expands across cities, data volumes grow rapidly. Object storage costs a fraction of Data Warehouse compute-attached storage. The Lakehouse layer adds schema enforcement, column-level access control, and time-travel versioning on top of that cheap storage — providing the governance of a Warehouse at the economics of a Lake.

In summary, the Lakehouse combines the flexibility and cost-efficiency of a Data Lake with the reliability and queryability of a Data Warehouse, making it the ideal fit for a multi-modal, fast-scaling food delivery platform.
