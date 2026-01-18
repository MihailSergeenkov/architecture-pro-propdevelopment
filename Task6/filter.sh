#!/bin/bash

AUDIT_LOG="audit.log"
OUTPUT_FILE="audit-extract.json"

{
  echo '{'
  echo '  "secrets_accessed_by_monitoring_sa": ['
  jq -c 'select(.objectRef.resource=="secrets" and .impersonatedUser.username=="system:serviceaccount:secure-ops:monitoring")' "$AUDIT_LOG" | sed '$!s/$/,/'
  echo '  ],'
  echo '  "pods_with_audit_id": ['
  jq -c 'select(.objectRef.resource=="pods" and .auditID=="6d81b011-6362-41e3-9f8c-eaef95f63a11")' "$AUDIT_LOG" | sed '$!s/$/,/'
  echo '  ],'
  echo '  "exec_operations": ['
  jq -c 'select(.objectRef.subresource=="exec")' "$AUDIT_LOG" | sed '$!s/$/,/'
  echo '  ],'
  echo '  "cluster_admin_rolebindings": ['
  jq -c 'select(.objectRef.resource=="rolebindings" and .requestObject.roleRef.name=="cluster-admin")' "$AUDIT_LOG" | sed '$!s/$/,/'
  echo '  ]'
  echo '}'
} > "$OUTPUT_FILE"

echo "Report generated: $OUTPUT_FILE"
