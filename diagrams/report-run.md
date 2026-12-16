# A report run, end to end

What happens when the report job calls `POST https://api.shop.example/api/runs`, and what it sees when the database is slow.

```mermaid
sequenceDiagram
    participant J as Report job
    participant R as DNS resolver
    participant LB as Load balancer
    participant A as shop-api
    participant DB as Orders database
    J->>R: api.shop.example?
    R-->>J: 10.20.0.15
    J->>LB: TLS handshake, then POST /api/runs
    LB->>A: POST /api/runs
    A->>DB: INSERT the run
    alt the database answers in time
        DB-->>A: OK
        A-->>LB: 201 Created
        LB-->>J: 201 Created
    else the database is slow
        Note over LB: no answer after 30 s
        LB-->>J: 504 Gateway Timeout
    end
```
