#!/usr/bin/env bash

kubectl apply -f - <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: developer-binding
  namespace: applications
subjects:
  - kind: ServiceAccount
    name: developer-sa
roleRef:
  kind: Role
  name: developer
  apiGroup: rbac.authorization.k8s.io
EOF

kubectl apply -f - <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: devops-binding
subjects:
  - kind: ServiceAccount
    name: devops-sa
    namespace: kube-system
roleRef:
  kind: ClusterRole
  name: devops
  apiGroup: rbac.authorization.k8s.io
EOF

kubectl apply -f - <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: administrator-binding
subjects:
  - kind: ServiceAccount
    name: administrator-sa
    namespace: kube-system
roleRef:
  kind: ClusterRole
  name: administrator
  apiGroup: rbac.authorization.k8s.io
EOF
