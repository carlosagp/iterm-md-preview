# mdpreview Sample — Order Lifecycle

> Test file for the iTerm2 `mdpreview` pane. Open it with `mdpreview examples/sample.md`, then edit and save to watch it refresh.

## 1. Basic Formatting

An **order** moves through *several states* before it is ***delivered***. ~~Manual tracking~~ is not needed.

Inline code: `order-service`, link: [iTerm2](https://iterm2.com).

### Roles
- **Customer** — places the order
  - pays at checkout
  - tracks delivery
    - nested level three: receives notifications
- **Merchant** — confirms and packs
- **Courier** — delivers

### Steps
1. Checkout
2. Payment
3. Fulfillment
4. Delivery

### Checklist
- [x] Order placed
- [x] Payment captured
- [ ] Packed
- [ ] Delivered

> **Note:** an order, a payment, and a shipment are three distinct entities.
>
> > Nested quote: keep them separate in your data model.

---

## 2. Tables

| Order ID | Customer | Channel | Amount (USD) | Days late | Status |
|:---------|:---------|:-------:|-------------:|----------:|:-------|
| O-0001 | Alice | Web | 50.00 | 0 | `PAID` |
| O-0002 | Bob | App | 125.00 | 2 | `DELAYED` |
| O-0003 | Carol | Web | 30.00 | 0 | `DELIVERED` |
| O-0004 | Dave | App | 80.00 | 9 | `ESCALATED` |

## 3. Code Blocks

```go
type LineItem struct {
	SKU      string
	Quantity int
	Price    decimal.Decimal
}

func (l LineItem) Total() decimal.Decimal {
	return l.Price.Mul(decimal.NewFromInt(int64(l.Quantity)))
}
```

```sql
SELECT o.order_id, o.status, MAX(CURRENT_DATE - s.eta) AS days_late
FROM orders o
JOIN shipments s ON s.order_id = o.order_id AND s.delivered_at IS NULL
GROUP BY o.order_id, o.status;
```

```json
{
  "topic": "orders.status-changed",
  "order_id": "O-0002",
  "from": "PAID",
  "to": "SHIPPED"
}
```

## 4. Mermaid Diagrams

### Flowchart

```mermaid
flowchart LR
  C[Checkout] --> P{Payment OK?}
  P -- yes --> F[Fulfillment]
  P -- no --> X[Cancelled]
  F --> S[Shipped]
  S --> D[Delivered]
```

### Sequence

```mermaid
sequenceDiagram
  participant U as Customer
  participant A as App
  participant O as Order Service
  participant Q as Queue
  U->>A: Place order
  A->>O: POST /orders
  O->>O: Reserve stock
  O-->>Q: order.created
  Q-->>A: Push status update
```

### State

```mermaid
stateDiagram-v2
  [*] --> CREATED
  CREATED --> PAID
  CREATED --> CANCELLED
  PAID --> SHIPPED
  SHIPPED --> DELIVERED
  SHIPPED --> DELAYED: ETA passed
  DELAYED --> DELIVERED
  DELIVERED --> [*]
```

### ER

```mermaid
erDiagram
  CUSTOMER ||--o{ ORDER : places
  ORDER ||--|{ LINE_ITEM : contains
  ORDER ||--o{ PAYMENT : paid_by
  ORDER ||--o| SHIPMENT : fulfilled_by
```

## 5. Edge Cases

### Long line
This is a deliberately long line to test wrapping in a narrow split pane: order-order-order-order-order-order-order-order-order-order-order-order-order-order-order-order-order-order-end.

### Long code line
```bash
curl -s -X POST "https://api.example.com/v1/orders/O-0002/refunds?include=payments,shipments,line_items&dry_run=true" -H "Content-Type: application/json"
```

### Relative image (missing on purpose)
![missing image](./does-not-exist.png)

### Deep nesting
- Level 1
  - Level 2
    - Level 3
      - Level 4
        1. Ordered inside unordered
        2. Second

### Escaped characters
\*not italic\*, \`not code\`, pipes in a table cell:

| Expression | Meaning |
|------------|---------|
| `a \| b` | either |

### Broken Mermaid
See `broken-mermaid.md` — one invalid diagram renders as an error note while the rest of the file still renders.
