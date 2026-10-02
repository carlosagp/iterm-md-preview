# Broken Mermaid Test

Expect a "Mermaid render failed" quote with the parse error, then the raw source. The valid diagram below should still render.

```mermaid
flowchart LR
  A[Start --> B{{Oops
  B -- yes -->
```

```mermaid
flowchart LR
  A[Valid] --> B[Still renders]
```
