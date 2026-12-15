<img width="1800" height="1130" alt="image" src="https://github.com/user-attachments/assets/1871ecd4-4d4d-4133-a274-69c1470be8ce" />### Isolation

We can see below that the iPhone price is 1,500,000

<hr />
<img width="1800" height="1128" alt="image" src="https://github.com/user-attachments/assets/efd7c631-1c57-4ab0-8747-eb6387ba5c17" />

Ada commenced a transaction but hasn't commited it yet, at that same time, Bayo queried for the details of the iPhone, due to our isolation settings of 
```sql
  READ UNCOMMITTED
```

Bayo gets that price update even though Ada hasn't finalized the transaction, Ada can decide to rollback, this displays a situation where there's no Isolation
<img width="1798" height="1127" alt="image" src="https://github.com/user-attachments/assets/2d195cb1-68c0-493c-a4ba-ebe351000b85" />

## Enforcing Isolation

Now we Rollback and update our Isolation level to Read Committed
<img width="1800" height="1133" alt="image" src="https://github.com/user-attachments/assets/aaeb1fb1-753f-42b3-8d91-fd5ee69cb488" />

Then we begin another transaction to update the price.
<img width="1800" height="1127" alt="image" src="https://github.com/user-attachments/assets/23685d38-0448-4dcd-9977-b7a0e50cfd78" />

As we can see in the screenshot, the second user is still seeing the actual price and won't see the updated price until the transaction is commited



### Concurrency Control

Our use case is here is that there's only one playstation 5 left in stock, Ada and Bayo are trying to buy at the same time

<img width="1798" height="1098" alt="image" src="https://github.com/user-attachments/assets/9684721b-efb3-4169-8a51-0e58aba531c7" /> (Both See that there's 1 PS5 in stock)

Without Concurrency control, two users just ordered for the same PS5 and both orders were recorded.
<img width="1798" height="1129" alt="image" src="https://github.com/user-attachments/assets/7948a587-6012-402f-9ca1-ce0d35576ebd" />


After we implemented ConCurrency Control, with the help of the `FOR UPDATE` directive, we notice that the second transaction waits for the first to be done since there's a lock on the record it needs.
<img width="1800" height="1100" alt="image" src="https://github.com/user-attachments/assets/567eed7d-b49a-41af-8d0c-e161f85e57ee" />



