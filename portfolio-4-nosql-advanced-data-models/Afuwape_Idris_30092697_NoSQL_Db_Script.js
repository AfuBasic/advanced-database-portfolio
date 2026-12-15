// TunMerce NoSQL model with MongoDB

db = db.getSiblingDB("tunmerce")   // same as typing: use tunmerce

// Start clean so the script can be re-run
db.products.drop()
db.customer_preferences.drop()
db.carts.drop()


// Products: each type of product keeps only the fields that apply to it
db.products.insertMany([
  {
    name: "Samsung Galaxy A15",
    category: "Mobile Devices",
    brand: "Samsung",
    price: 185000,
    specs: { ram_gb: 6, storage_gb: 128, colour: "Black" }
  },
  {
    name: "Nike Air Max Sneakers",
    category: "Footwear",
    brand: "Nike",
    price: 95000,
    sizes_available: [40, 41, 42, 43, 44],
    colour: "White"
  },
  {
    name: "Lego City Set",
    category: "Children's Toys",
    brand: "Lego",
    price: 45000,
    age_range: "6-8",
    pieces: 350
  }
])


// Customer preferences: one document per customer, with settings embedded inside it.
db.customer_preferences.insertMany([
  {
    customer_id: 42,
    favourite_categories: ["Mobile Devices", "Gaming Consoles"],
    notifications: { email: true, sms: false, push: true },
    cookie_consent: { essential: true, analytics: true, marketing: false, updated_at: "2026-12-01" },
    preferred_delivery_time: "evening"
  },
  {
    customer_id: 100,
    favourite_categories: ["Footwear"],
    notifications: { email: true, sms: true, push: false },
    cookie_consent: { essential: true, analytics: false, marketing: false, updated_at: "2026-11-20" },
    preferred_language: "Yoruba"
  },
  {
    customer_id: 200,
    cookie_consent: { essential: true, analytics: true, marketing: true, updated_at: "2026-12-10" }
  }
])


// Carts: a TTL index deletes a cart automatically once last_updated is older than
// 60 seconds (60 for the demo; a real shop would use something like 30 days = 2592000)
db.carts.createIndex({ last_updated: 1 }, { expireAfterSeconds: 60 })

db.carts.insertMany([
  {
    customer_id: 42,
    items: [
      { product: "Samsung Galaxy A15", quantity: 1, price: 185000 },
      { product: "Oraimo Fast Charger 25W", quantity: 1, price: 9500 }
    ],
    last_updated: ISODate("2026-12-15T21:00:00Z")     // in the past, so it expires
  },
  {
    customer_id: 100,
    items: [ { product: "Nike Air Max Sneakers", quantity: 2, price: 95000 } ],
    last_updated: ISODate("2026-12-15T21:00:00Z")     // in the past, so it expires
  },
  {
    customer_id: 200,
    items: [ { product: "Lego City Set", quantity: 1, price: 45000 } ],
    last_updated: ISODate("2026-12-31T23:59:00Z")     // in the future, so it stays
  }
])

db.carts.getIndexes()
// Wait about 2 minutes, then only customer 200's cart is left:
db.carts.find()


// Queries on nested objects and lists
// Phones with at least 6 GB RAM (inside the specs object)
db.products.find({ "specs.ram_gb": { $gte: 6 } })

// Products available in size 42 (inside the sizes list)
db.products.find({ sizes_available: 42 })

// Customers who said no to marketing cookies
db.customer_preferences.find({ "cookie_consent.marketing": false }, { customer_id: 1, _id: 0 })
