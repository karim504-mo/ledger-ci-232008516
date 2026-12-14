
#!/bin/bash

set -e

echo "Starting ledger validation..."

FAILED=0
declare -A SEEN_IDS

for file in batches/*.csv; do

    echo "Checking $file"

    LINE_NUMBER=0

    while IFS=, read -r id category status amount || [[ -n "$id" ]]; do
         amount="${amount%$'\r'}"

        LINE_NUMBER=$((LINE_NUMBER + 1))

        if [ "$LINE_NUMBER" -eq 1 ]; then
            if [ "$id,$category,$status,$amount" != "transaction_id,category,status,amount" ]; then
                echo "[FAIL] Invalid CSV header in $file"
                FAILED=1
            fi
            continue
        fi

        if [ -z "$id" ] || [ -z "$category" ] || [ -z "$status" ] || [ -z "$amount" ]; then
            echo "[FAIL] Missing field in $file line $LINE_NUMBER"
            FAILED=1
            continue
        fi

        if [[ ! "$amount" =~ ^[0-9]+$ ]]; then
            echo "[FAIL] Invalid amount: $amount"
            FAILED=1
        fi

        if [[ ! "$status" =~ ^(APPROVED|PENDING|REJECTED)$ ]]; then
            echo "[FAIL] Invalid status: $status"
            FAILED=1
        fi

        if [[ -n "${SEEN_IDS[$id]}" ]]; then
            echo "[FAIL] Duplicate transaction ID: $id"
            FAILED=1
        fi

        SEEN_IDS[$id]=1

    done < "$file"

done

if grep -nE 'CARD_NUMBER=|PASSWORD=|SECRET=' scripts/generate_ledger.sh; then
    echo "[FAIL] Possible leaked credentials detected"
    FAILED=1
fi

if [ "$FAILED" -eq 1 ]; then
    echo "Ledger validation failed."
    exit 1
fi

echo "Ledger validation passed."
