#!/bin/bash
set -e

ENV="$1"
[ -z "$ENV" ] && {
  echo "❌ ENV not provided"
  exit 1
}

# Detect project root
if [ -n "$SRCROOT" ]; then
  PROJECT_ROOT="$(cd "$SRCROOT/.." && pwd)"
else
  PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fi

ENV_FILE="$PROJECT_ROOT/.env.$ENV"
OUT_DIR="$PROJECT_ROOT/ios/Flutter"
OUT_FILE="$OUT_DIR/Generated-env.xcconfig"

echo "PROJECT_ROOT = $PROJECT_ROOT"
echo "ENV_FILE     = $ENV_FILE"
echo "OUT_FILE     = $OUT_FILE"

[ -f "$ENV_FILE" ] || {
  echo "❌ env file not found: $ENV_FILE"
  exit 1
}

mkdir -p "$OUT_DIR"
: > "$OUT_FILE"

while IFS='=' read -r key value || [ -n "$key" ]; do
  # Skip comment & empty
  [[ -z "$key" || "$key" =~ ^# ]] && continue

  # Trim spaces
  key="$(echo "$key" | xargs)"
  value="$(echo "$value" | xargs)"

  # Remove surrounding quotes from .env
  value="${value%\"}"
  value="${value#\"}"

#   # 🔥 Quote value if needed (space, ?, &, =)
#   if [[ "$value" =~ [[:space:]\?\&=] ]]; then
#     value="\"$value\""
#   fi

  echo "$key = $value" >> "$OUT_FILE"
done < "$ENV_FILE"


echo "✅ Generated $OUT_FILE"
