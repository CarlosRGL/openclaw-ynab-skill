---
name: ynab
description: >-
  Fetch budget, account, category, and transaction data from YNAB (You Need A Budget) API.
  Use when the user asks about their budget, spending, account balances, category balances,
  transactions, monthly overview, scheduled transactions, or anything related to personal
  finance tracking in YNAB. Triggers on: "budget", "spending", "YNAB", "how much did we spend",
  "account balance", "category balance", "transactions", "what's left in", "monthly budget",
  "bills", "scheduled payments", "age of money", "ready to assign".
---

# YNAB Skill

Fetch read-only budget data from the YNAB API via `scripts/ynab.sh`.

## Setup

- Requires `YNAB_ACCESS_TOKEN` in `~/.openclaw/.env`
- Requires `curl` and `jq` (standard on macOS)

## Usage

Run the script:

```bash
bash /Users/carlosrgl/.openclaw/skills/ynab/scripts/ynab.sh <command> [args...]
```

### Quick Commands

| Command | What it does |
|---------|-------------|
| `summary` | Current month overview + account balances (best starting point) |
| `accounts` | All open accounts with balances |
| `categories` | All categories with budgeted/activity/balance |
| `transactions [bid] [since_date]` | Last 20 transactions |
| `month [bid] [current]` | Monthly income/budgeted/activity/to-be-budgeted |
| `scheduled` | Upcoming recurring transactions |

### All Commands

Run `ynab.sh help` for full command list.

### Common Patterns

**"How much did we spend on groceries?"**
1. Run `categories` to find the category and its activity amount
2. Or run `transactions-category` with the category ID for transaction details

**"What are our account balances?"**
→ Run `accounts`

**"What's our budget looking like this month?"**
→ Run `summary` (combines month overview + account balances)

**"Show recent transactions"**
→ Run `transactions` (optionally with `since_date` YYYY-MM-DD)

**"What bills are coming up?"**
→ Run `scheduled`

## Data Format Notes

- All amounts are in **milliunits** — divide by 1000 for display (e.g., `123930` → `€123.93`)
- Negative amounts = spending/outflows, positive = income/inflows
- `budget_id` defaults to `last-used` if omitted (works for single-budget users)
- Dates use ISO format: `YYYY-MM-DD`, months: `YYYY-MM-01` or `current`

## API Reference

For full endpoint details, see [references/api-endpoints.md](references/api-endpoints.md).
