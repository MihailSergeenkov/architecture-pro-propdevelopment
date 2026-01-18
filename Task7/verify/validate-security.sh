#!/bin/bash

set -e

echo "=== Security Configuration Validation ==="
echo ""

# Check namespace labels
echo "1. Checking namespace PodSecurity labels..."
kubectl get namespace audit-zone -o jsonpath='{.metadata.labels}' | jq '.'
echo ""

# Check Gatekeeper installation
echo "2. Checking Gatekeeper installation..."
if kubectl get deployment gatekeeper-controller-manager -n gatekeeper-system &>/dev/null; then
  echo "✓ Gatekeeper is installed"
else
  echo "✗ Gatekeeper is not installed"
  echo "Install with: kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml"
  exit 1
fi
echo ""

# Check ConstraintTemplates
echo "3. Checking ConstraintTemplates..."
kubectl get constrainttemplates
echo ""

# Check Constraints
echo "4. Checking Constraints..."
kubectl get constraints
echo ""

# Check Constraint status
echo "5. Checking Constraint enforcement status..."
for constraint in psp-privileged-container psp-host-filesystem psp-run-as-non-root; do
  echo "Constraint: $constraint"
  kubectl get constraint "$constraint" -o jsonpath='{.status.totalViolations}' 2>/dev/null || echo "0"
  echo " violations"
done
echo ""

echo "6. Testing policy enforcement..."
echo "Attempting to create privileged pod..."
if kubectl run test-privileged --image=nginx --restart=Never -n audit-zone \
  --overrides='{"spec":{"containers":[{"name":"nginx","image":"nginx","securityContext":{"privileged":true}}]}}' \
  2>&1 | grep -q "denied\|forbidden\|violat"; then
  echo "✓ Privileged pod correctly blocked"
else
  echo "✗ Privileged pod was not blocked"
  kubectl delete pod test-privileged -n audit-zone --ignore-not-found=true
fi
echo ""

echo "=== Validation Complete ==="
