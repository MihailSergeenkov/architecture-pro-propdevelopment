#!/bin/bash

set -e

echo "=== Verifying PodSecurity Admission Controller ==="
echo ""

NAMESPACE="audit-zone"
FAILED=0
PASSED=0

test_fail_manifest() {
  local file=$1
  local name=$2
  
  echo "Testing: $name"
  
  if kubectl apply -n "$NAMESPACE" -f "$file" 2>&1 | grep -q "Forbidden"; then
    echo "✓ PASS: $name correctly blocked"
    ((PASSED++))
  else
    echo "✗ FAIL: $name should have been blocked"
    ((FAILED++))
    kubectl delete -n "$NAMESPACE" -f "$file" --ignore-not-found=true 2>/dev/null
  fi
  echo ""
}

test_allow_manifest() {
  local file=$1
  local name=$2
  
  echo "Testing: $name"
  
  if kubectl apply -n "$NAMESPACE" -f "$file" 2>&1 | grep -q "Forbidden"; then
    echo "✗ FAIL: $name should have been allowed"
    ((FAILED++))
  else
    echo "✓ PASS: $name correctly allowed"
    ((PASSED++))
    kubectl delete -n "$NAMESPACE" -f "$file" --ignore-not-found=true 2>/dev/null
  fi
  echo ""
}

echo "1. Testing insecure manifests (should be blocked)..."
echo "---"
test_fail_manifest "./Task7/insecure-manifests/01-privileged-pod.yaml" "Privileged Pod"
test_fail_manifest "./Task7/insecure-manifests/02-hostpath-pod.yaml" "HostPath Pod"
test_fail_manifest "./Task7/insecure-manifests/03-root-user-pod.yaml" "Root User Pod"

echo "2. Testing secure manifests (should be allowed)..."
echo "---"
test_allow_manifest "./Task7/secure-manifests/01-secure.yaml" "Secure Pod 01"
test_allow_manifest "./Task7/secure-manifests/02-secure.yaml" "Secure Pod 02"
test_allow_manifest "./Task7/secure-manifests/03-secure.yaml" "Secure Pod 03"

echo "==================================="
echo "Results: $PASSED passed, $FAILED failed"
echo "==================================="

if [ $FAILED -gt 0 ]; then
  exit 1
fi
