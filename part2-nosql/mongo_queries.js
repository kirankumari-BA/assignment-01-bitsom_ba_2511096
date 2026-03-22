// =============================================================
//  part2-nosql/mongo_queries.js
//  MongoDB operations for the products collection
// =============================================================

// OP1: insertMany() — insert all 3 documents from sample_documents.json
db.products.insertMany([
  {
    "product_id": "P-ELEC-101",
    "category": "Electronics",
    "name": "UltraView 4K Smart TV",
    "brand": "VisionTech",
    "price": 45000,
    "specifications": {
      "display": "55-inch OLED",
      "resolution": "3840 x 2160",
      "voltage": "110-240V",
      "connectivity": ["HDMI 2.1", "USB 3.0", "Wi-Fi 6", "Bluetooth 5.2"]
    },
    "warranty": {
      "duration_months": 24,
      "type": "On-site Service",
      "covered": ["Panel", "Motherboard"]
    }
  },
  {
    "product_id": "P-CLOTH-202",
    "category": "Clothing",
    "name": "Classic Slim Fit Denim",
    "brand": "UrbanWear",
    "price": 2499,
    "attributes": {
      "material": "98% Cotton, 2% Elastane",
      "fit": "Slim Fit",
      "color_options": ["Indigo", "Black", "Light Blue"],
      "size_chart": ["30", "32", "34", "36"]
    },
    "care_instructions": [
      "Machine wash cold",
      "Do not bleach",
      "Tumble dry low"
    ]
  },
  {
    "product_id": "P-GROC-303",
    "category": "Groceries",
    "name": "Organic Almond Milk",
    "brand": "PureNature",
    "price": 250,
    "inventory": {
      "stock_quantity": 150,
      "expiry_date": "2026-08-20",
      "batch_no": "BN-9981"
    },
    "nutritional_info": {
      "serving_size": "200ml",
      "calories": 60,
      "fat": "2.5g",
      "protein": "1g",
      "allergens": ["Tree Nuts"]
    }
  }
]);


// OP2: find() — retrieve all Electronics products with price > 20000
db.products.find(
  {
    category: "Electronics",
    price: { $gt: 20000 }
  },
  {
    _id: 0,
    product_id: 1,
    name: 1,
    brand: 1,
    price: 1
  }
);


// OP3: find() — retrieve all Groceries expiring before 2025-01-01
db.products.find(
  {
    category: "Groceries",
    "inventory.expiry_date": { $lt: "2025-01-01" }
  },
  {
    _id: 0,
    product_id: 1,
    name: 1,
    "inventory.expiry_date": 1,
    "inventory.stock_quantity": 1
  }
);


// OP4: updateOne() — add a "discount_percent" field to a specific product
db.products.updateOne(
  { product_id: "P-ELEC-101" },
  {
    $set: { discount_percent: 10 }
  }
);


// OP5: createIndex() — create an index on category field and explain why
//
// WHY: The category field is used as a filter in OP2 and OP3 (and likely
// in most product queries). Without an index, MongoDB performs a full
// collection scan (COLLSCAN) — reading every document to find matches.
// With this index, MongoDB jumps directly to the matching category bucket
// (IXSCAN), making reads significantly faster as the collection grows.
db.products.createIndex(
  { category: 1 },
  { name: "idx_category_asc" }
);