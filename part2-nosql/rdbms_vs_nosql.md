# RDBMS vs NoSQL

## Database Recommendation

For a healthcare startup building a patient management system, I would recommend **MySQL** as the primary database — and here is why.

Healthcare data is inherently relational. A patient links to appointments, which link to doctors, prescriptions, billing records, and insurance claims. These relationships are structured, well-defined, and consistent — exactly the kind of data MySQL handles best through foreign keys, joins, and a rigid schema that prevents accidental data corruption.

More critically, healthcare systems demand **ACID compliance** (Atomicity, Consistency, Isolation, Durability). Consider a scenario where a doctor updates a prescription while a pharmacist is simultaneously reading it. Without ACID guarantees, the pharmacist could read a half-written record — a potentially dangerous outcome. MySQL ensures every transaction either fully completes or fully rolls back, with no partial states. MongoDB, which follows the **BASE model** (Basically Available, Soft state, Eventually consistent), trades strict consistency for availability and flexibility. That trade-off is acceptable in social media or e-commerce, but is a liability in patient care.

From a **CAP theorem** perspective, MySQL prioritises **Consistency and Partition Tolerance (CP)**, while MongoDB leans toward **Availability and Partition Tolerance (AP)**. In healthcare, consistency must never be compromised — a patient's medical record must always reflect the true, latest state.

**If a fraud detection module is added**, the recommendation changes partially. Fraud detection involves analysing large volumes of unstructured, fast-moving transaction logs, behavioural patterns, and network relationships — workloads where MongoDB's flexible schema and horizontal scalability genuinely excel. In this case, a **hybrid architecture** makes the most sense: MySQL for core patient records and MongoDB (or even a graph database like Neo4j) for the fraud detection pipeline, allowing each system to play to its strengths.