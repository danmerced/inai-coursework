# Deployment

Local Java implementation and proposed web deployment.

```mermaid
flowchart LR
 subgraph Local implementation
  A[Customer device JVM or Swing] --> B[OnlineStore and repositories]
  B --> C[(Local XML)]
  B --> D[Simulated payment]
 end
 subgraph Proposed web deployment
  E[Customer browser] -->|HTTPS| F[Web server Nginx]
  F --> G[Application server]
  G --> H[(PostgreSQL server)]
  G -->|Authorized API| I[Payment gateway]
 end
```

The local implementation stores orders in XML and uses a simulated payment gateway. The web deployment diagram represents the proposed architecture.
