#!/usr/bin/env bash
# WSL içinden Supabase CLI çağırır. Windows tarafındaki .ps1 betikleri bunu kullanır.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/../backend"
systemctl is-active -q docker || systemctl start docker
export SUPABASE_TELEMETRY_DISABLED=1
exec supabase "$@"
