# Portfolio 5: Distributed and Cloud Database Design

So far TunMerce has been running on one MySQL and one MongoDB server both on my laptop. That's perfectly fine for a demo, but a real online shop serving customers across Nigeria can't be reliant on a single machine. If it fails the shop is down and as orders increase it will eventually hit capacity. This is how I intend to distribute and deploy the databases for TunMerce in the cloud.

## Why TunMerce needs to be distributed

- **Availability.** Customers shop 24/7. If the only database server goes down then nobody can browse or pay.
- **Scale.** 50k orders would easily fit on a single server. Millions of orders and major events such as Black Friday would be no problem at all.
- **Distance.** Customers in Lagos, Abuja and Kano will get much faster responses (it's easier to get a response when the data is closer to them).

## Architecture

I'd stick with the two database types I used earlier in the project, each one split in the manner that is most appropriate for its data:

| Database | Holds | Setup |
|---|---|---|
| MySQL | Customers, orders, payments, stock | One primary server for writes, plus replicas that copy it for reads and backup |
| MongoDB | Products, preferences, carts | A replica set of three servers, sharded later as the catalogue grows |

Both would be homogeneous (every node runs the same database software) which is obviously simpler to manage than having a mix of systems.

## Replication

Replication is about keeping copies of the same data on multiple servers.

**Mysql.** All the writes (new orders, payments, stock changes) go to the primary and the two replicas simply copy every change. The bulk of TunMerce's traffic is read traffic (browsing, order history, reports etc) so those reads can go to the replicas and take the load off the primary. If the primary does go down then a replica is promoted to take its place.

**Mongodb.** A replica set of three nodes. One is the primary and the other two are secondaries. If the primary goes down the other two nodes will have an election and one of them will become the new primary within seconds. Nothing needs to be done manually.

The course outlines two approaches. Synchronous replication will wait until all the copies have been updated (which is the safest but slowest). Asynchronous replication will update the copies shortly after the fact (faster but there's a potential for a copy to be a bit out of date). For payments I'd need at least one replica to have confirmed the write before I'd tell the customer that it's complete (semi-synchronous), so a payment is never lost if the primary fails just after that point. For the product catalogue though, async is fine.

## Sharding (fragmentation)

Sharding involves splitting a large table or collection across a number of servers with each server holding only a portion of the data. The course refers to this as horizontal fragmentation.

TunMerce wouldn't need it initially, but once we're up to millions of orders I'd be sharding the orders data by geopolitical zone (South West, North Central, North West etc) on the delivery state. So all the orders from Lagos would be on one shard and all the orders from Kano on another. Each server would therefore be dealing with a much smaller portion of the data and the data would be much closer to the customers who are actually using it.

The catch is any query that spans all the zones, e.g. national monthly revenue (Query 3 in Portfolio 2). That would have to ask every shard and then aggregate the results which is slower. That's why you'd run reports like that on a replica or a separate reporting copy rather than on the live shards.

## Consistency, availability and CAP

The CAP theorem states that if the network between the servers fails then a distributed system has to choose between consistency (everyone sees the same, latest data) and availability (every request still gets an answer). TunMerce doesn't have to pick one or the other in all cases:

| Data | Choice | Why |
|---|---|---|
| Payments, orders, stock | CP (consistency) | Better to show "please try again" than to take a payment twice or sell the same last item twice, the problem I demonstrated in Portfolio 3 |
| Product catalogue, preferences | AP (availability) | A price that's a few seconds out of date is acceptable. A shop that won't load isn't |
| Carts | AP, with read-your-writes | A customer must see their own cart changes immediately, but it doesn't matter if another server catches up a moment later |

This is the ACID vs BASE split from Portfolio 4: MySQL is handling the ACID data (the data that needs to be strongly consistent), and MongoDB is handling the data where eventual consistency is fine.

## Cloud deployment

I'd run both databases as managed cloud services (Database as a Service) i.e. Amazon RDS for MySQL and MongoDB Atlas rather than managing the servers ourselves. The provider takes care of replication, backups, patching and failover which are precisely the things a small team is most likely to get wrong.

- **Multiple availability zones.** The replicas would be in separate data centres within the same region so a power cut or fire in one wouldn't take the shop down.
- **Elasticity.** During Black Friday the cloud can automatically add capacity and then scale back down again so TunMerce only pays for the extra servers when it actually needs them.
- **Backups:** automatic daily backups with point in time recovery for the order database.

There's one constraint really. TunMerce store personal data on Nigerian customers (names, phone numbers, addresses, payment details etc). Under the Nigeria Data Protection Act 2023 (Study Session 6) personal data can only be transferred outside Nigeria where there is adequate protection in place. The region choice isn't just about speed. You'd want a region with good latency to Nigeria and you'd need to ensure that the provider's data protection terms comply with the NDPA's cross border transfer requirements or use a Nigeria based datacentre where one would meet TunMerce's requirements.

## Trade-offs

Distribution isn't free. More servers means more cost, replicas can briefly fall behind the primary and queries that span shards are going to be slower. It also adds a layer of complexity in that someone has to be looking at the replication and planning for failover. For TunMerce the trade off is absolutely worth it as the cost of the shop going down or the cost of a customer's payment being lost is vastly greater than the cost of the extra infrastructure.
