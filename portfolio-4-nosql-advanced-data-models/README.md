# Portfolio 4: NoSQL and Advanced Data Models

Most of TunMerce's data belongs in MySQL. Orders, payments and stock are structured, linked and need transactions. But a few parts of the shop never fitted neatly into tables, so I modelled them in **MongoDB**, a document database, running in Docker with mongo-express and mongosh.

`Afuwape_Idris_30092697_NoSQL_Script.js` contains every command I used, and the screenshots are in `nosql_evidence/`.

## What I built

One database, `tunmerce`, with three collections. I never defined a schema: I just added documents and MongoDB created the collections.

**Products.** I added a phone, a pair of sneakers and a Lego set to the same collection. The phone has a `specs` object (RAM, storage, colour), the sneakers have a list of sizes, and the Lego set has an age range and piece count. MongoDB accepted all three. Fields that don't apply simply don't exist, rather than being stored as NULL. In Portfolio 1, I had to use a JSON column in MySQL to get around this, and the list of sizes would have needed its own table to satisfy First Normal Form.

**Customer preferences.** Each customer has one document holding their favourite categories, notification settings and cookie choices, all embedded together. Customer 42 has all of these, while customer 200 has only cookie choices. In MySQL this would take around three extra tables and three joins to load. In MongoDB it's a single read.

**Carts.** Abandoned carts shouldn't hang around forever. I added a TTL index that deletes a cart once its `last_updated` date is more than 60 seconds old (a real shop would use something like 30 days). Two abandoned carts disappeared on their own within about two minutes, while the active one stayed. In MySQL, this would need a scheduled clean-up job.

Two things caught me out here. mongo-express can't set an expiry time on an index, so I had to create it in mongosh. And the TTL index only works if `last_updated` is a real date, not text that looks like one.

## Querying nested data

MongoDB can search inside objects and lists directly:

| Question | Result |
|---|---|
| Phones with at least 6 GB RAM (`"specs.ram_gb": { $gte: 6 }`) | Samsung Galaxy A15 |
| Products in size 42 (`sizes_available: 42`) | Nike Air Max Sneakers |
| Customers who refused marketing cookies (`"cookie_consent.marketing": false`) | Customers 42 and 100 |

In MySQL, these would need JSON functions or joins.

## Why MongoDB fits, and where it doesn't

MongoDB suits data that **varies in shape** (products), is **read all at once** (preferences) or is **temporary** (carts). Study Session 1 lists a rigid schema as a limitation of traditional databases, and this is exactly where that shows.

But I kept orders, payments and stock in MySQL on purpose. Portfolio 3 showed they need transactions and locking to stay correct, and they rely on foreign keys that MongoDB doesn't enforce. MongoDB's flexibility also cuts both ways: it would happily accept one product with `colour` and another with `color`.

This is the ACID vs BASE trade-off from Study Session 2. TunMerce uses MySQL where correctness matters most, and MongoDB where flexibility matters more.
