#!/bin/sh
# Tests for the budget calculator (runs the Docker image)

IMAGE=budget:1.0
PASS=0
FAIL=0

# check "test name" "text we expect" arguments...
check() {
    name="$1"
    expected="$2"
    shift 2
    output=$(docker run --rm $IMAGE "$@" 2>&1)
    if echo "$output" | grep -q "$expected"; then
        echo "PASS: $name"
        PASS=$((PASS + 1))
    else
        echo "FAIL: $name"
        FAIL=$((FAIL + 1))
    fi
}

check "normal case, wants" "Wants: 265.00" 900 140 25 85 120
check "normal case, savings" "Savings: 159.00" 900 140 25 85 120
check "normal case, emergency" "Emergency: 106.00" 900 140 25 85 120
check "no necessities" "Wants: 250.00" 500
check "nothing left over" "Money left: 0.00" 500 500
check "necessities too high" "short by 40.00" 100 140
check "budget is not a number" "must be a number" abc
check "necessity is negative" "not a valid amount" 500 -5
check "no arguments" "Usage" 
check "rent only" "Wants: 300.00" 1000 400

echo "Passed: $PASS  Failed: $FAIL"

if [ $FAIL -ne 0 ]; then
    exit 1
fi