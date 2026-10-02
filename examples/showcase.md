# Orbit — Payments Platform Design

> **Status:** Draft · **Owner:** Platform Team · **Updated:** 2026-10-02

A realistic design doc used to showcase `iterm-md-preview`: headings, tables, task lists, code, quotes and Mermaid diagrams.

---

## 1. Overview

Orbit handles **checkout**, **settlement** and **refunds** for all storefronts. Goals:

- [x] Sub-200ms p95 authorization latency
- [x] Idempotent writes on every endpoint
- [ ] Multi-region active/active failover
- [ ] Self-serve merchant onboarding

## 2. Architecture

```mermaid
flowchart LR
    Client([Client App]) --> GW[API Gateway]
    GW --> Auth{Auth}
    Auth -->|valid| Pay[Payment Service]
    Auth -->|invalid| Deny[401 Unauthorized]
    Pay --> Ledger[(Ledger DB)]
    Pay --> Queue>Settlement Queue]
    Queue --> Settle[Settlement Worker]
    Settle --> Bank[[Bank Gateway]]
```

## 3. Payment flow

```mermaid
sequenceDiagram
    autonumber
    participant C as Client
    participant G as Gateway
    participant P as Payments
    participant B as Bank
    C->>G: POST /payments
    G->>P: authorize(amount, token)
    P->>B: hold funds
    B-->>P: approved
    P-->>G: 201 Created
    G-->>C: payment_id
    Note over P,B: Capture runs async via queue
```

## 4. Payment state machine

```mermaid
stateDiagram-v2
    [*] --> Pending
    Pending --> Authorized: bank approves
    Pending --> Failed: bank declines
    Authorized --> Captured: capture
    Authorized --> Voided: void
    Captured --> Refunded: refund
    Failed --> [*]
    Voided --> [*]
    Refunded --> [*]
```

## 5. Rollout timeline

```mermaid
gantt
    title Q4 Rollout
    dateFormat  YYYY-MM-DD
    section Core
    Ledger migration     :done,    a1, 2026-10-01, 14d
    Idempotency keys     :active,  a2, 2026-10-10, 10d
    section Scale
    Multi-region         :         b1, 2026-10-25, 30d
    Load testing         :         b2, after b1, 10d
```

## 6. API surface

| Method | Endpoint              | Description           | Idempotent |
|--------|-----------------------|-----------------------|:----------:|
| POST   | `/v1/payments`        | Create a payment      | ✅ |
| GET    | `/v1/payments/{id}`   | Fetch a payment       | ✅ |
| POST   | `/v1/payments/{id}/capture` | Capture funds   | ✅ |
| POST   | `/v1/refunds`         | Refund a payment      | ✅ |

## 7. Example

```go
type Payment struct {
	ID       string
	Amount   int64
	Currency string
	Status   Status
}

func (s *Service) Authorize(ctx context.Context, req AuthorizeRequest) (*Payment, error) {
	if existing, ok := s.idem.Get(ctx, req.IdempotencyKey); ok {
		return existing, nil
	}
	p, err := s.bank.Hold(ctx, req.Token, req.Amount)
	if err != nil {
		return nil, fmt.Errorf("authorize: %w", err)
	}
	return s.idem.Put(ctx, req.IdempotencyKey, p)
}
```

```bash
curl -X POST https://api.orbit.dev/v1/payments \
  -H "Idempotency-Key: 7f3c-91ab" \
  -d '{"amount": 4200, "currency": "USD"}'
```

## 8. Risks

> **Warning**
> Bank gateway timeouts can leave a payment in `Pending`. A reconciliation job must sweep stale rows every 5 minutes.

1. Double-capture on retry — mitigated by idempotency keys
2. Ledger drift — nightly reconciliation
3. Region failover — *not yet implemented*

---

*Rendered in an iTerm2 split pane with live reload.* ✨
