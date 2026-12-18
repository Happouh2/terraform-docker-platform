# Architecture

```mermaid
flowchart LR
  B["Browser"] -- ":8090" --> DL
  B -- ":8091" --> SL
  subgraph D["dockerlab (Docker)"]
    subgraph DEV["module.dev: dev-net"]
      DL["dev-lb (nginx)"] --> W1["dev-web-1"]
      DL --> W2["dev-web-2"]
      DL --> W3["dev-web-3"]
    end
    subgraph STG["module.staging: staging-net"]
      SL["staging-lb (nginx)"] --> S1["staging-web-1"]
    end
    ST["tf-state-store (RustFS) bucket tfstate, versioned"]
  end
  TF["terraform apply"] --> DEV
  TF --> STG
  TF -- "state + lock file (S3 API, :9000)" --> ST
  BS["bootstrap/ (own local state)"] -- "builds" --> ST
```
