#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

namespace=app
registry=495866908020.dkr.ecr.ap-southeast-2.amazonaws.com

kubectl get ns "$namespace" >/dev/null 2>&1 || kubectl create ns "$namespace"

password="$(aws ecr get-login-password --region ap-southeast-2)"
kubectl create secret docker-registry ecr \
  --namespace "$namespace" \
  --docker-server="$registry" \
  --docker-username=AWS \
  --docker-password="$password" \
  --dry-run=client -o yaml | kubectl apply -f -

werf converge \
  --without-images \
  --namespace "$namespace" \
  --release app
