# Vector DB Reflection

## Vector DB Use Case

A traditional keyword-based search would not suffice for this system, and the reason comes down to the fundamental difference between lexical matching and semantic understanding.

Keyword search works by looking for exact or near-exact word matches. If a lawyer asks *"What are the termination clauses?"*, a keyword engine scans for the literal string "termination." However, real contracts are drafted in varied legal language — the same concept might appear as "right to dissolve," "early exit provisions," "notice of discontinuation," or "grounds for rescission." A keyword search would miss all of these, returning incomplete or misleading results from a 500-page document where precision is critical.

This is precisely where a vector database becomes essential. The system would work in three stages. First, the contract is chunked into overlapping passages and each chunk is converted into a high-dimensional embedding using a language model — capturing the *meaning* of the text, not just its words. These embeddings are stored in a vector database such as Pinecone, Weaviate, or ChromaDB. Second, when a lawyer types a plain-English question, that query is embedded using the same model. Third, the vector database performs a nearest-neighbour search, retrieving the chunks whose embeddings are closest in semantic space to the query — regardless of whether the exact words match.

The result is a system that understands intent. It can surface a termination clause even if the contract calls it an "early exit provision," making it genuinely useful in legal practice where terminology is rarely standardised across clients or jurisdictions.