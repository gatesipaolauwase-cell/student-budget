#!/bin/sh
# Usage: sh test-web.sh
# The server must already be running:  python3 server.py
# This asks the website questions with curl and checks the answers.
# It is an "end-to-end" test: the request goes through the whole chain
#   curl -> server.py -> docker run -> budget (the C program) -> back to curl

URL="http://localhost:8000"
FAILED=0

# check "<name>" "<address>" "<text that must be in the answer>"
check() {
  reply=$(curl -s "$URL$2")
  if echo "$reply" | grep -qF -- "$3"; then
    echo "PASS: $1"
  else
    echo "FAIL: $1 -> got '$reply', expected it to contain '$3'"
    FAILED=1
  fi
}

# Smoke test: is the website alive?
check "home page loads"       "/"                                        "Student Budget Calculator"

# Normal cases
check "wants"                 "/calculate?budget=900&n=140&n=25&n=85&n=120"  "Wants: 265.00"
check "savings"               "/calculate?budget=900&n=140&n=25&n=85&n=120"  "Savings: 159.00"
check "emergency"             "/calculate?budget=900&n=140&n=25&n=85&n=120"  "Emergency: 106.00"

# Edge cases
check "no necessities"        "/calculate?budget=500"                    "Wants: 250.00"
check "nothing left over"     "/calculate?budget=500&n=500"              "Money left: 0.00"

# Error cases: the website must say "not ok"
check "too many necessities"  "/calculate?budget=100&n=140"              "short by 40.00"
check "abc is rejected"       "/calculate?budget=abc"                    "\"ok\": false"
check "negative is rejected"  "/calculate?budget=500&n=-5"               "not a valid amount"
check "rent only"             "/calculate?budget=1000&n=400"             "Wants: 300.00"

if [ "$FAILED" -eq 0 ]; then
  echo "All website tests passed"
else
  echo "Some website tests failed"
fi
exit $FAILED
