
## Развёртывание

### 1. Установка Gatekeeper

```bash
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/v3.15.0/deploy/gatekeeper.yaml
kubectl wait --for=condition=Ready pod -l control-plane=controller-manager -n gatekeeper-system --timeout=120s
```

### 2. Создание namespace
```bash
kubectl apply -f ./Task7/01-create-namespace.yaml
```

### 3. Установка Gatekeeper политик
```bash
kubectl apply -f ./Task7/gatekeeper/constraint-templates/
sleep 5
kubectl apply -f ./Task7/gatekeeper/constraints/
```

### 4. Проверка блокировки небезопасных манифестов
```bash
./Task7/verify/verify-admission.sh
```

### 5. Проверка конфигурации безопасности
```bash
./Task7/verify/validate-security.sh
```
