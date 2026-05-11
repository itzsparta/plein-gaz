#!/usr/bin/env bash
# Active les hooks git versionnés (tool/hooks/).
set -e
cd "$(dirname "$0")/.."
git config core.hooksPath carbu-simul-mobile/tool/hooks
chmod +x tool/hooks/* 2>/dev/null || true
echo "✓ core.hooksPath → carbu-simul-mobile/tool/hooks"
echo "  Hooks actifs : $(ls tool/hooks)"
