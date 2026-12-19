#!/usr/bin/env bash
set -u

PROJECT_DIR="${1:-$HOME/projects}"
PASS=0
WARN=0
FAIL=0

ok()   { printf "[OK]   %s\n" "$1"; PASS=$((PASS + 1)); }
warn() { printf "[WARN] %s\n" "$1"; WARN=$((WARN + 1)); }
fail() { printf "[FAIL] %s\n" "$1"; FAIL=$((FAIL + 1)); }

echo "=== Audit Termux : $PROJECT_DIR ==="

echo "-- 1. Python & venv --"
if [ -n "${VIRTUAL_ENV:-}" ]; then
  ok "venv actif : $VIRTUAL_ENV"
elif [ -f "$PROJECT_DIR/.venv/bin/activate" ]; then
  warn "venv présent mais non activé ($PROJECT_DIR/.venv)"
else
  fail "aucun .venv trouvé dans $PROJECT_DIR"
fi

if command -v python >/dev/null 2>&1; then
  ok "$(python --version 2>&1)"
else
  fail "python introuvable"
fi

echo "-- 2. Git --"
if [ -d "$PROJECT_DIR/.git" ]; then
  remote_url=$(git -C "$PROJECT_DIR" remote get-url origin 2>/dev/null || true)
  branch=$(git -C "$PROJECT_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null || true)
  [ -n "$remote_url" ] && ok "origin : $remote_url (branche $branch)" || warn "remote origin non configuré"
  dirty=$(git -C "$PROJECT_DIR" status -s 2>/dev/null || true)
  [ -z "$dirty" ] && ok "working tree propre" || warn "modifications non commitées détectées"
else
  fail "pas un dépôt Git : $PROJECT_DIR"
fi

echo "-- 3. Espace disque --"
if df -h "$PROJECT_DIR" >/dev/null 2>&1; then
  df -h "$PROJECT_DIR" | awk 'NR==2 {printf "Espace libre : %s sur %s (%s utilisé)\n", $4, $2, $5}'
  avail_kb=$(df -k "$PROJECT_DIR" | awk 'NR==2 {print $4}')
  if [ "${avail_kb:-0}" -lt 524288 ]; then
    warn "moins de 512 Mo libres"
  else
    ok "espace disque suffisant"
  fi
else
  fail "impossible de lire df"
fi

echo "-- 4. Réseau & GitHub SSH --"
if command -v ssh >/dev/null 2>&1; then
  ssh_out=$(ssh -T -o BatchMode=yes -o ConnectTimeout=8 git@github.com 2>&1 || true)
  case "$ssh_out" in
    *"successfully authenticated"*) ok "authentification SSH GitHub OK" ;;
    *) warn "SSH GitHub à vérifier (${ssh_out%%$'\n'*})" ;;
  esac
else
  warn "ssh non installé"
fi

if command -v curl >/dev/null 2>&1; then
  if curl -fsS --max-time 8 https://api.github.com/rate_limit >/dev/null 2>&1; then
    ok "accès HTTPS GitHub OK"
  else
    warn "accès HTTPS GitHub indisponible ou bloqué"
  fi
elif command -v python >/dev/null 2>&1; then
  if python -c "import urllib.request; urllib.request.urlopen('https://api.github.com/rate_limit', timeout=8)" >/dev/null 2>&1; then
    ok "accès HTTPS GitHub OK (urllib)"
  else
    warn "accès HTTPS GitHub indisponible"
  fi
fi

echo "=== Résumé : $PASS OK, $WARN WARN, $FAIL FAIL ==="
[ "$FAIL" -eq 0 ]
