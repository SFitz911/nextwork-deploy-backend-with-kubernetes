#!/usr/bin/env bash
set -euo pipefail
docker build -q -t nextwork-flask-backend:latest backend
kind load docker-image nextwork-flask-backend:latest --name nextwork-eks-cluster
sed 's#IMAGE_PLACEHOLDER#nextwork-flask-backend:latest#' k8s/flask-deployment.yaml | kubectl apply -f -
kubectl apply -f k8s/flask-service.yaml
kubectl rollout status deploy/nextwork-flask-backend --timeout=240s
kubectl get pods -l app=nextwork-flask-backend -o wide
kubectl get svc nextwork-flask-backend
NODEPORT=$(kubectl get svc nextwork-flask-backend -o jsonpath='{.spec.ports[0].nodePort}')
NODE_IP=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
echo "Calling the backend through NodePort: http://$NODE_IP:$NODEPORT/contents/aws"
out=$(curl -s --retry 5 --retry-connrefused "http://$NODE_IP:$NODEPORT/contents/aws")
echo "$out" | head -c 300; echo
n=$(echo "$out" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)["outcome"]))'); echo "stories: $n"; [ "$n" -gt 0 ]
echo "Self-healing: deleting one pod"
kubectl delete "$(kubectl get pods -l app=nextwork-flask-backend -o name | head -1)" --wait=false
sleep 3; kubectl rollout status deploy/nextwork-flask-backend --timeout=120s
[ "$(kubectl get deploy nextwork-flask-backend -o jsonpath='{.status.readyReplicas}')" = "3" ]
kubectl delete -f k8s/flask-service.yaml >/dev/null; kubectl delete deploy nextwork-flask-backend >/dev/null
echo "PASS: backend deployed, reachable via NodePort, self-healed to 3/3"
