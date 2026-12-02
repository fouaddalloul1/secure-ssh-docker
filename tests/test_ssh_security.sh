#!/usr/bin/env bash

set -uo pipefail

CONTAINER="secure-ssh-portfolio"
PASSED=0
FAILED=0

pass() {
    echo "[PASS] $1"
    ((PASSED+=1))
}

fail() {
    echo "[FAIL] $1"
    ((FAILED+=1))
}

check_setting() {
    local expected="$1"
    local description="$2"

    if grep -Fxq "$expected" <<< "$CONFIG"; then
        pass "$description"
    else
        fail "$description"
    fi
}

echo "=== Secure SSH Security Tests ==="

# Test 1: Container is running
if [[ "$(docker inspect -f '{{.State.Running}}' "$CONTAINER" 2>/dev/null)" == "true" ]]; then
    pass "Container is running"
else
    fail "Container is running"
    exit 1
fi

# Test 2: SSH configuration syntax
if docker exec "$CONTAINER" sshd -t 2>/dev/null; then
    pass "SSH configuration is valid"
else
    fail "SSH configuration is valid"
fi

# Read effective SSH settings
CONFIG=$(docker exec "$CONTAINER" sshd -T) || exit 1

# Test 3-7: Security settings
check_setting "permitrootlogin no" "Root login disabled"
check_setting "passwordauthentication no" "Password login disabled"
check_setting "pubkeyauthentication yes" "Public key authentication enabled"
check_setting "kbdinteractiveauthentication no" "Keyboard-interactive auth disabled"
check_setting "allowusers sshstudent" "Only sshstudent allowed"

# Test 8: Port binding
PORT=$(docker port "$CONTAINER" 22/tcp 2>/dev/null)

if [[ "$PORT" == "127.0.0.1:2223" ]]; then
    pass "SSH bound to localhost:2223"
else
    fail "SSH port binding"
fi

echo
echo "Results: $PASSED passed, $FAILED failed"

if [[ "$FAILED" -eq 0 ]]; then
    echo "All configuration tests passed!"
    exit 0
else
    exit 1
fi
