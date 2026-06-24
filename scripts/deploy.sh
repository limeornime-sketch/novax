#!/bin/bash
set -euo pipefail
VERSION=${1:-latest}
echo "🚀 Deploying Novax $VERSION..."
for svc in auth feed chat notification media; do
  kubectl set image deployment/${svc}-service \
    ${svc}-service=ghcr.io/limeornime-sketch/novax-${svc}:${VERSION} \
    --namespace=novax-production
  kubectl rollout status deployment/${svc}-service --namespace=novax-production --timeout=10m
  echo "✅ $svc deployed"
done
echo "🎉 Done! https://novax.app"
