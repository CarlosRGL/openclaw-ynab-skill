# 💰 YNAB Skill for OpenClaw

An [OpenClaw](https://github.com/openclaw/openclaw) skill that fetches read-only budget data from the [YNAB (You Need A Budget)](https://www.ynab.com/) API.

Ask your agent about your budget, spending, account balances, transactions, and more — all through natural conversation.

## What It Does

- **Budget overview** — income, spending, to-be-budgeted, age of money
- **Account balances** — all open accounts with cleared/uncleared amounts
- **Category balances** — budgeted, activity, and remaining for each category
- **Transactions** — recent transactions, filtered by account, category, or date
- **Monthly summaries** — any month's budget breakdown
- **Scheduled transactions** — upcoming recurring bills and payments
- **Payees** — list all payees in your budget

> ⚠️ **Read-only** — this skill only reads data from YNAB. It cannot create, modify, or delete anything.

## Installation

### From ClawdHub (recommended)

```bash
clawdhub install ynab
```

### Manual

Copy the skill folder to your OpenClaw skills directory:

```bash
cp -R openclaw-ynab-skill ~/.openclaw/skills/ynab
```

## Setup

1. Go to **YNAB → Settings → Developer Settings → [Personal Access Tokens](https://app.ynab.com/settings/developer)**
2. Create a new token
3. Add it to your OpenClaw environment file:

```bash
echo 'YNAB_ACCESS_TOKEN=<your-token-here>' >> ~/.openclaw/.env
```

## Available Commands

| Command | Description |
|---------|-------------|
| `summary` | Current month overview + account balances (best starting point) |
| `budgets` | List all budgets |
| `budget [budget_id]` | Budget details (default: `last-used`) |
| `accounts [budget_id]` | All open accounts with balances |
| `account [budget_id] <account_id>` | Single account details |
| `categories [budget_id]` | All categories with budgeted/activity/balance |
| `category [budget_id] <category_id>` | Single category details |
| `category-month [bid] <month> <cid>` | Category for a specific month (`YYYY-MM-01`) |
| `months [budget_id]` | List all budget months |
| `month [budget_id] [month\|current]` | Monthly summary (income/budgeted/activity) |
| `transactions [bid] [since] [type]` | Last 20 transactions (`type`: uncategorized, unapproved) |
| `transactions-account [bid] <aid> [since]` | Transactions for an account |
| `transactions-category [bid] <cid> [since]` | Transactions for a category |
| `payees [budget_id]` | List all payees |
| `scheduled [budget_id]` | Scheduled/recurring transactions |

### Notes

- `budget_id` defaults to `last-used` if omitted (works for single-budget users)
- All amounts are in **milliunits** — divide by 1000 for display (e.g., `123930` → `€123.93`)
- Dates use ISO format: `YYYY-MM-DD`, months: `YYYY-MM-01` or `current`

## Example Conversations

> **"How much did we spend on groceries this month?"**
> → Agent runs `categories` and reports the activity amount

> **"What are our account balances?"**
> → Agent runs `accounts` and lists all open accounts

> **"Show me recent transactions"**
> → Agent runs `transactions` with optional date filter

> **"What bills are coming up?"**
> → Agent runs `scheduled` and lists upcoming recurring payments

## Requirements

- `curl`
- `jq`

Both are pre-installed on macOS. On Linux: `sudo apt install curl jq`

## License

[MIT](LICENSE)
