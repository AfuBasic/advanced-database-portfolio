<img width="1800" height="1127" alt="image" src="https://github.com/user-attachments/assets/90ca9212-53ab-447e-8016-8a3f8df27d37" /># Actions Description

### Dirty Read

We can see below that the iPhone price is 1,500,000

<hr />
<img width="1800" height="1128" alt="image" src="https://github.com/user-attachments/assets/efd7c631-1c57-4ab0-8747-eb6387ba5c17" />

Ada commenced a transaction but hasn't commited it yet, at that same time, Bayo queried for the details of the iPhone, due to our isolation settings of 
```sql
  READ UNCOMMITTED
```

Bayo gets that price update even though Ada hasn't finalized the transaction, Ada can decide to rollback, this displays a situation where there's no conncurrency control
<img width="1798" height="1127" alt="image" src="https://github.com/user-attachments/assets/2d195cb1-68c0-493c-a4ba-ebe351000b85" />

## Concurrency Control

Now we Rollback and update our Isolation level to Read Committed which is Concurrency Control
<img width="1800" height="1133" alt="image" src="https://github.com/user-attachments/assets/aaeb1fb1-753f-42b3-8d91-fd5ee69cb488" />

Then we begin another transaction to update the price.
<img width="1800" height="1127" alt="image" src="https://github.com/user-attachments/assets/23685d38-0448-4dcd-9977-b7a0e50cfd78" />

As we can see in the screenshot, the second user is still seeing the actual price and won't see the updated price until the transaction is commited
