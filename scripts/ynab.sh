#!/usr/bin/env bash
# ynab.sh — Lightweight YNAB API wrapper for OpenClaw agents
# Usage: ynab.sh <command> [args...]
#
# Requires: YNAB_ACCESS_TOKEN env var (or ~/.openclaw/.env with YNAB_ACCESS_TOKEN=...)
# All amounts are in milliunits (divide by 1000 for display).

set -euo pipefail

# Load token from env or .env file (supports YNAB_ACCESS_TOKEN or YNAB_API_KEY)
if [[ -z "${YNAB_ACCESS_TOKEN:-}" ]]; then
  ENV_FILE="${HOME}/.openclaw/.env"
  if [[ -f "$ENV_FILE" ]]; then
    YNAB_ACCESS_TOKEN=$(grep -E '^YNAB_(ACCESS_TOKEN|API_KEY)=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d '"' | tr -d "'")
  fi
fi

if [[ -z "${YNAB_ACCESS_TOKEN:-}" ]]; then
  echo "ERROR: YNAB_ACCESS_TOKEN or YNAB_API_KEY not set. Add it to ~/.openclaw/.env" >&2
  exit 1
fi

BASE="https://api.ynab.com/v1"
AUTH="Authorization: Bearer ${YNAB_ACCESS_TOKEN}"

# Helper: curl wrapper
api() {
  local endpoint="$1"
  shift
  curl -sS -H "$AUTH" -H "Content-Type: application/json" "$@" "${BASE}${endpoint}"
}

# Format milliunits to currency string
fmt_amount() {
  local mu="$1"
  awk "BEGIN { printf \"%.2f\", ${mu}/1000 }"
}

cmd="${1:-help}"
shift || true

# Allow help without token
if [[ "$cmd" == "help" ]]; then
  cat <<'EOF'
ynab.sh — YNAB API CLI for OpenClaw

Commands:
  budgets                              List all budgets
  budget [budget_id]                   Budget details (default: last-used)
  accounts [budget_id]                 List open accounts with balances
  account [budget_id] <account_id>     Single account details
  categories [budget_id]               All categories with budgeted/activity/balance
  category [budget_id] <category_id>   Single category details
  category-month [bid] <month> <cid>   Category for specific month (YYYY-MM-01)
  months [budget_id]                   List all budget months
  month [budget_id] [month|current]    Monthly summary (income/budgeted/activity)
  transactions [bid] [since] [type]    Last 20 transactions (type: uncategorized|unapproved)
  transactions-account [bid] <aid> [s] Transactions for an account
  transactions-category [bid] <cid> [s] Transactions for a category
  payees [budget_id]                   List all payees
  scheduled [budget_id]                Scheduled/recurring transactions
  summary [budget_id]                  Quick budget overview (month + accounts)

Notes:
  - budget_id defaults to "last-used" if omitted
  - All amounts are in milliunits (divide by 1000 for currency)
  - since_date format: YYYY-MM-DD
EOF
  exit 0
fi

case "$cmd" in

  # --- Budgets ---
  budgets)
    api "/budgets" | jq -r '.data.budgets[] | "\(.id)\t\(.name)\t\(.last_modified_on)"'
    ;;

  budget)
    # Usage: ynab.sh budget [budget_id|last-used]
    BID="${1:-last-used}"
    api "/budgets/${BID}" | jq '.data.budget | {id, name, first_month, last_month, currency_format}'
    ;;

  # --- Accounts ---
  accounts)
    BID="${1:-last-used}"
    api "/budgets/${BID}/accounts" | jq -r '.data.accounts[] | select(.closed == false) | "\(.name)\t\(.type)\tBalance: \(.balance)\tCleared: \(.cleared_balance)"'
    ;;

  account)
    BID="${1:-last-used}"
    AID="${2:?Usage: ynab.sh account [budget_id] <account_id>}"
    api "/budgets/${BID}/accounts/${AID}" | jq '.data.account'
    ;;

  # --- Categories ---
  categories)
    BID="${1:-last-used}"
    api "/budgets/${BID}/categories" | jq -r '
      .data.category_groups[] | select(.hidden == false and .name != "Internal Master Category") |
      "\n=== \(.name) ===",
      (.categories[] | select(.hidden == false) |
        "  \(.name)\tBudgeted: \(.budgeted)\tActivity: \(.activity)\tBalance: \(.balance)")
    '
    ;;

  category)
    BID="${1:-last-used}"
    CID="${2:?Usage: ynab.sh category [budget_id] <category_id>}"
    api "/budgets/${BID}/categories/${CID}" | jq '.data.category'
    ;;

  category-month)
    # Usage: ynab.sh category-month [budget_id] <month> <category_id>
    BID="${1:-last-used}"
    MONTH="${2:?Usage: ynab.sh category-month [budget_id] <month YYYY-MM-DD> <category_id>}"
    CID="${3:?Usage: ynab.sh category-month [budget_id] <month YYYY-MM-DD> <category_id>}"
    api "/budgets/${BID}/months/${MONTH}/categories/${CID}" | jq '.data.category'
    ;;

  # --- Months ---
  months)
    BID="${1:-last-used}"
    api "/budgets/${BID}/months" | jq -r '.data.months[] | "\(.month)\tTo Be Budgeted: \(.to_be_budgeted)\tAge of Money: \(.age_of_money)"'
    ;;

  month)
    # Usage: ynab.sh month [budget_id] <month|current>
    BID="${1:-last-used}"
    MONTH="${2:-current}"
    api "/budgets/${BID}/months/${MONTH}" | jq '.data.month | {month, income, budgeted, activity, to_be_budgeted, age_of_money}'
    ;;

  # --- Transactions ---
  transactions)
    # Usage: ynab.sh transactions [budget_id] [since_date] [type]
    BID="${1:-last-used}"
    SINCE="${2:-}"
    TYPE="${3:-}"
    QUERY=""
    [[ -n "$SINCE" ]] && QUERY="?since_date=${SINCE}"
    [[ -n "$TYPE" ]] && QUERY="${QUERY:+${QUERY}&}${QUERY:+}${QUERY:-?}type=${TYPE}"
    api "/budgets/${BID}/transactions${QUERY}" | jq -r '
      .data.transactions[-20:] | reverse[] |
      "\(.date)\t\(.amount)\t\(.payee_name // "N/A")\t\(.category_name // "N/A")\t\(.memo // "")"
    '
    ;;

  transactions-account)
    # Usage: ynab.sh transactions-account [budget_id] <account_id> [since_date]
    BID="${1:-last-used}"
    AID="${2:?Usage: ynab.sh transactions-account [budget_id] <account_id> [since_date]}"
    SINCE="${3:-}"
    QUERY=""
    [[ -n "$SINCE" ]] && QUERY="?since_date=${SINCE}"
    api "/budgets/${BID}/accounts/${AID}/transactions${QUERY}" | jq -r '
      .data.transactions[-20:] | reverse[] |
      "\(.date)\t\(.amount)\t\(.payee_name // "N/A")\t\(.category_name // "N/A")\t\(.memo // "")"
    '
    ;;

  transactions-category)
    # Usage: ynab.sh transactions-category [budget_id] <category_id> [since_date]
    BID="${1:-last-used}"
    CID="${2:?Usage: ynab.sh transactions-category [budget_id] <category_id> [since_date]}"
    SINCE="${3:-}"
    QUERY=""
    [[ -n "$SINCE" ]] && QUERY="?since_date=${SINCE}"
    api "/budgets/${BID}/categories/${CID}/transactions${QUERY}" | jq -r '
      .data.transactions[-20:] | reverse[] |
      "\(.date)\t\(.amount)\t\(.payee_name // "N/A")\t\(.category_name // "N/A")\t\(.memo // "")"
    '
    ;;

  # --- Payees ---
  payees)
    BID="${1:-last-used}"
    api "/budgets/${BID}/payees" | jq -r '.data.payees[] | "\(.id)\t\(.name)"'
    ;;

  # --- Scheduled Transactions ---
  scheduled)
    BID="${1:-last-used}"
    api "/budgets/${BID}/scheduled_transactions" | jq -r '
      .data.scheduled_transactions[] |
      "\(.date_next)\t\(.amount)\t\(.payee_name // "N/A")\t\(.category_name // "N/A")\t\(.frequency)\t\(.memo // "")"
    '
    ;;

  # --- Summary (quick overview) ---
  summary)
    BID="${1:-last-used}"
    echo "=== Current Month ==="
    api "/budgets/${BID}/months/current" | jq '{income: .data.month.income, budgeted: .data.month.budgeted, activity: .data.month.activity, to_be_budgeted: .data.month.to_be_budgeted, age_of_money: .data.month.age_of_money}'
    echo ""
    echo "=== Accounts ==="
    api "/budgets/${BID}/accounts" | jq -r '.data.accounts[] | select(.closed == false and .on_budget == true) | "\(.name): \(.balance)"'
    ;;

  # --- Help ---
  help|*)
    cat <<'EOF'
ynab.sh — YNAB API CLI for OpenClaw

Commands:
  budgets                              List all budgets
  budget [budget_id]                   Budget details (default: last-used)
  accounts [budget_id]                 List open accounts with balances
  account [budget_id] <account_id>     Single account details
  categories [budget_id]               All categories with budgeted/activity/balance
  category [budget_id] <category_id>   Single category details
  category-month [bid] <month> <cid>   Category for specific month (YYYY-MM-01)
  months [budget_id]                   List all budget months
  month [budget_id] [month|current]    Monthly summary (income/budgeted/activity)
  transactions [bid] [since] [type]    Last 20 transactions (type: uncategorized|unapproved)
  transactions-account [bid] <aid> [s] Transactions for an account
  transactions-category [bid] <cid> [s] Transactions for a category
  payees [budget_id]                   List all payees
  scheduled [budget_id]                Scheduled/recurring transactions
  summary [budget_id]                  Quick budget overview (month + accounts)

Notes:
  - budget_id defaults to "last-used" if omitted
  - All amounts are in milliunits (divide by 1000 for currency)
  - since_date format: YYYY-MM-DD
EOF
    ;;
esac
