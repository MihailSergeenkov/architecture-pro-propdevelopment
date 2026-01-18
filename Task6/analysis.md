# Отчёт по результатам анализа Kubernetes Audit Log

## Подозрительные события

1. Доступ к секретам:
   - Кто: system:serviceaccount:secure-ops:monitoring
   - Где: kubectl/v1.34.2 (darwin/arm64) kubernetes/8cc511e
   - Почему подозрительно: Попытка доступа, но система не пропустила (403 ошибка). Пользователь в названии которого есть monitoring, если пользователь назван со смыслом, то непонятно зачем такого пользователю секреты.

2. Привилегированные поды:
   - Кто: minikube-user
   - Комментарий: User-agent kubectl/v1.34.2 (darwin/arm64) kubernetes/8cc511e. Вручную создали привилегированную поду, возникает вопрос зачем.

3. Использование kubectl exec в чужом поде:
   - Кто: minikube-user
   - Что делал: User-agent kubectl/v1.34.2 (darwin/arm64) kubernetes/8cc511e. Попытка получения записей из resolv.conf контейнера coredns.

4. Создание RoleBinding с правами cluster-admin:
   - Кто: minikube-user
   - К чему привело: User-agent kubectl/v1.34.2 (darwin/arm64) kubernetes/8cc511e. Связь была создана ("code": 201)

5. Удаление audit-policy.yaml:
   - Кто: minikube-user
   - Возможные последствия: Может привести к выходу из строя части функциональности kubernetes.
   - При выполнении скрипта, сообщение "error: the path "/etc/kubernetes/audit-policy.yaml" does not exist", фактически попытка неудачная. В аудите следов не найдено.

## Вывод

Необходимо детально настраивать доступы в среде kubernetes, тк неправильные/преднамеренные действия могут привести к инцидентам.
