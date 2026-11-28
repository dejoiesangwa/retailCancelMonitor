# Retail cancellation monitoring process

GitHub renders this Mermaid diagram. Edit `business_process.mmd` to change the source.

```mermaid
flowchart LR
  A[Data operator chooses the 1,000-row CSV] --> B[Python creates a batch]
  B --> C[Python inserts all values as text]
  C --> D[PL/SQL validates and records issues]
  D --> E{Row result}
  E -->|Valid or warning only| F[Load normalized parents and lines]
  E -->|Error or later duplicate| G[Keep staging evidence]
  F --> H[Oracle views]
  G --> H
  H --> I[Analyst filters the dashboard]
```
