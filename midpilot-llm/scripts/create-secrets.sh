#!/bin/bash
# Creates the secrets the midpilot-llm chart expects:
#   - litellm-env        : LiteLLM master/salt keys, UI login, vLLM API key
#   - vllm-env           : vLLM API_KEY (must match VLLM_API_KEY in litellm-env)
#   - litellm-postgresql : PostgreSQL username/password
#
# Override any value via environment variables before running. Keys are
# generated once - store them, they are not shown again.

set -e

NAMESPACE="${NAMESPACE:-midpilot-llm-demo}"

UI_USERNAME="${UI_USERNAME:-admin}"
UI_PASSWORD="${UI_PASSWORD:-$(openssl rand -base64 24 | tr -dc 'a-zA-Z0-9' | head -c 24)}"
# Fixed demo master key so the smart-integration / connector-gen overlays can be
# pre-wired with the same value and work out of the box. The master key doubles
# as the API key for demo traffic. Override it (and the service overlays) for
# anything beyond a local demo.
LITELLM_MASTER_KEY="${LITELLM_MASTER_KEY:-midpilot-demo-key}"
LITELLM_SALT_KEY="${LITELLM_SALT_KEY:-sk-$(openssl rand -hex 24)}"
VLLM_API_KEY="${VLLM_API_KEY:-vk-$(openssl rand -hex 24)}"
PG_USERNAME="${PG_USERNAME:-litellm}"
PG_PASSWORD="${PG_PASSWORD:-$(openssl rand -hex 24)}"

kubectl get namespace "$NAMESPACE" >/dev/null 2>&1 || kubectl create namespace "$NAMESPACE"

kubectl create secret generic litellm-env \
  --from-literal=UI_USERNAME="$UI_USERNAME" \
  --from-literal=UI_PASSWORD="$UI_PASSWORD" \
  --from-literal=LITELLM_MASTER_KEY="$LITELLM_MASTER_KEY" \
  --from-literal=LITELLM_SALT_KEY="$LITELLM_SALT_KEY" \
  --from-literal=VLLM_API_KEY="$VLLM_API_KEY" \
  --dry-run=client -o yaml | kubectl apply -n "$NAMESPACE" -f -

kubectl create secret generic vllm-env \
  --from-literal=API_KEY="$VLLM_API_KEY" \
  --dry-run=client -o yaml | kubectl apply -n "$NAMESPACE" -f -

kubectl create secret generic litellm-postgresql \
  --from-literal=username="$PG_USERNAME" \
  --from-literal=password="$PG_PASSWORD" \
  --dry-run=client -o yaml | kubectl apply -n "$NAMESPACE" -f -

echo "===== STORE THESE CREDENTIALS SECURELY ====="
echo "UI_USERNAME:        $UI_USERNAME"
echo "UI_PASSWORD:        $UI_PASSWORD"
echo "LITELLM_MASTER_KEY: $LITELLM_MASTER_KEY"
echo "LITELLM_SALT_KEY:   $LITELLM_SALT_KEY"
echo "VLLM_API_KEY:       $VLLM_API_KEY"
echo "PG_USERNAME:        $PG_USERNAME"
echo "PG_PASSWORD:        $PG_PASSWORD"
echo "============================================"
