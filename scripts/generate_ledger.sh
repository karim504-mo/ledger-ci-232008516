
#!/bin/bash

set -e
CARD_NUMBER=4111-2222-3333-4444

mkdir -p reports

MAINTAINER_ID=232008516
HIGH_VALUE_LIMIT=800

TOTAL_TRANSACTIONS=0
TOTAL_AMOUNT=0
APPROVED=0
PENDING=0
REJECTED=0

for file in batches/*.csv; do

    echo "Processing $file"

  while IFS=, read -r id category status amount || [[ -n "$id" ]]; do
          status="${status%$'\r'}"
          amount="${amount%$'\r'}"
        if [ "$id" = "transaction_id" ]; then
            continue
        fi

        TOTAL_TRANSACTIONS=$((TOTAL_TRANSACTIONS + 1))
        TOTAL_AMOUNT=$((TOTAL_AMOUNT + amount))

        case "$status" in
            APPROVED) APPROVED=$((APPROVED + 1)) ;;
            PENDING) PENDING=$((PENDING + 1)) ;;
            REJECTED) REJECTED=$((REJECTED + 1)) ;;
        esac

    done < "$file"

done

cat > reports/payment-ledger-report.md <<EOF
# Payment Ledger Report

## Maintainer Information

- Maintainer ID: $MAINTAINER_ID
- High Value Limit: $HIGH_VALUE_LIMIT

## Transaction Summary

- Total Transactions: $TOTAL_TRANSACTIONS
- Total Amount: $TOTAL_AMOUNT
- Approved: $APPROVED
- Pending: $PENDING
- Rejected: $REJECTED
EOF

echo "Ledger report generated successfully."

