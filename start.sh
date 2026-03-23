#!/bin/bash
set -e

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║      todo-app — arranque en K8s          ║"
echo "╚══════════════════════════════════════════╝"

# ── 1. Imágenes en el registry ──────────────────────────────────
echo ""
echo "▶ [1/5] Construyendo y pusheando imágenes..."
bash imagesEnRegistry.sh

# ── 2. Clúster Kubernetes ───────────────────────────────────────
echo ""
echo "▶ [2/5] Creando clúster kind..."
bash createCluster.sh

# ── 3. Secrets y ConfigMap ──────────────────────────────────────
echo ""
echo "▶ [3/5] Aplicando secrets y configmap..."

kubectl create secret generic mysql-secret \
  --from-literal=root-password='rootpassword' \
  --from-literal=user='todouser' \
  --from-literal=password='todopassword' \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create configmap mysql-init-script \
  --from-file=init.sql=mysql-init/init.sql \
  --dry-run=client -o yaml | kubectl apply -f -

# ── 4. Manifiestos K8s ─────────────────────────────────────────
echo ""
echo "▶ [4/5] Aplicando manifiestos K8s..."
kubectl apply -f k8s/

# ── 5. Esperar pods ────────────────────────────────────────────
echo ""
echo "▶ [5/5] Esperando a que los pods estén listos..."
kubectl wait --for=condition=ready pod --all --timeout=180s

echo ""
kubectl get pods,svc,hpa

echo ""
echo "✅ ¡Todo listo!"
echo "   Ejecuta: kubectl port-forward service/backend 3000:3000"
echo "   Luego accede en: http://localhost:3000"
