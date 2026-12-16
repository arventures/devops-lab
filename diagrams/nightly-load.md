# Nightly orders load

What runs at 02:00, and what happens when the database doesn't answer.

```mermaid
sequenceDiagram
    participant S as Scheduler
    participant J as ETL job
    participant DB as Orders database
    participant Q as Downstream queue
    actor O as On-call analyst
    Note over S: 02:00, every night
    S->>+J: start the nightly load
    loop up to 3 tries
        J->>DB: SELECT yesterday's orders
        DB-->>J: rows, or a timeout
    end
    alt the query worked
        J-)Q: orders file ready
        J-->>S: done
    else every try failed
        J-->>S: failed
        S-)O: alert: nightly load failed
    end
    deactivate J
```
