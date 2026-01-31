# YNAB API Endpoints Reference

Base URL: `https://api.ynab.com/v1`

## Data Formats
- **Amounts**: Milliunits (divide by 1000). Example: `123930` = `$123.93`, `-2990` = `-€2.99`
- **Dates**: ISO 8601 (`YYYY-MM-DD`). Month format: `YYYY-MM-01` or `current`
- **budget_id**: UUID or `last-used` or `default`

## Endpoints

### User
| Method | Path | Description |
|--------|------|-------------|
| GET | `/user` | Authenticated user info |

### Budgets
| Method | Path | Description |
|--------|------|-------------|
| GET | `/budgets` | List budgets (add `?include_accounts=true` for accounts) |
| GET | `/budgets/{id}` | Full budget export. Supports `?last_knowledge_of_server` for deltas |
| GET | `/budgets/{id}/settings` | Budget settings (currency, date format) |

### Accounts
| Method | Path | Description |
|--------|------|-------------|
| GET | `/budgets/{id}/accounts` | All accounts. Supports delta requests |
| GET | `/budgets/{id}/accounts/{account_id}` | Single account |

### Categories
| Method | Path | Description |
|--------|------|-------------|
| GET | `/budgets/{id}/categories` | All categories grouped by group. Amounts for current month |
| GET | `/budgets/{id}/categories/{cat_id}` | Single category (current month amounts) |
| GET | `/budgets/{id}/months/{month}/categories/{cat_id}` | Category for specific month |

### Months
| Method | Path | Description |
|--------|------|-------------|
| GET | `/budgets/{id}/months` | All budget months. Supports delta requests |
| GET | `/budgets/{id}/months/{month}` | Single month with all category details |

### Transactions
| Method | Path | Description |
|--------|------|-------------|
| GET | `/budgets/{id}/transactions` | All transactions. Params: `since_date`, `type` (uncategorized, unapproved) |
| GET | `/budgets/{id}/accounts/{acct}/transactions` | Transactions for account |
| GET | `/budgets/{id}/categories/{cat}/transactions` | Transactions for category |
| GET | `/budgets/{id}/transactions/{txn_id}` | Single transaction |

### Payees
| Method | Path | Description |
|--------|------|-------------|
| GET | `/budgets/{id}/payees` | All payees |
| GET | `/budgets/{id}/payees/{payee_id}` | Single payee |

### Scheduled Transactions
| Method | Path | Description |
|--------|------|-------------|
| GET | `/budgets/{id}/scheduled_transactions` | All scheduled/recurring transactions |
| GET | `/budgets/{id}/scheduled_transactions/{st_id}` | Single scheduled transaction |

### Payee Locations
| Method | Path | Description |
|--------|------|-------------|
| GET | `/budgets/{id}/payee_locations` | All payee locations |
| GET | `/budgets/{id}/payees/{payee_id}/payee_locations` | Locations for a payee |

## Delta Requests
Many endpoints accept `?last_knowledge_of_server=<int>` to return only changes since that point. The response includes `server_knowledge` to use in the next request.

## Rate Limiting
200 requests per hour per access token. Returns `429 Too Many Requests` when exceeded.

## Error Codes
| HTTP | ID | Name |
|------|----|------|
| 400 | 400 | bad_request |
| 401 | 401 | not_authorized |
| 404 | 404.2 | resource_not_found |
| 429 | 429 | too_many_requests |
| 500 | 500 | internal_server_error |
