#!/bin/bash
# Usage: bash live-probe.sh <scratch-dir> <backend-dir> <compose-dir> <project> <service>
set -u
SP="$1"; BACK="$2"; COMPOSE_DIR="$3"; PROJ="$4"; SVC="$5"
URL="http://localhost:5099"
mkdir -p "$SP/e2edata"

( cd "$COMPOSE_DIR" && docker compose up -d >/dev/null 2>&1 )
sleep 4

export ASPNETCORE_ENVIRONMENT=Development
export Database__ConnectionString="Data Source=$SP/e2edata/app.db"
export ComposeDiscovery__RootPath="$COMPOSE_DIR"
cd "$BACK" || exit 1
dotnet run --no-launch-profile --urls "$URL" > "$SP/e2edata/backend.log" 2>&1 &
PID=$!

for i in $(seq 1 90); do
  if curl -s "$URL/health" >/dev/null 2>&1; then break; fi
  sleep 1
done

TOKEN=$(curl -s -X POST "$URL/api/auth/login" -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"adminadmin"}' | py -3 -c 'import sys,json; print(json.load(sys.stdin)["data"]["accessToken"])')

echo "=== project"
curl -s "$URL/api/compose/projects?refreshState=true" -H "Authorization: Bearer $TOKEN" | py -3 -c '
import sys,json
for p in json.load(sys.stdin)["data"]:
    if p["name"]!="'"$PROJ"'": continue
    print("project state:", p["state"])
    for s in p["services"]:
        print(" ", s["serviceName"], s["state"], "oneShot=", s["isOneShot"], s["oneShotStatus"], "exit=", s["exitCode"], "finished=", s["finishedAt"])
'

echo "=== dashboard"
curl -s "$URL/api/dashboard/stats" -H "Authorization: Bearer $TOKEN" | py -3 -c 'import sys,json; d=json.load(sys.stdin)["data"]; print({k:d.get(k) for k in ("totalContainers","runningContainers","stoppedContainers","activeProjects")})'

echo "=== rerun $SVC"
WEB="${PROJ}-web-1"
docker inspect "$WEB" --format 'web before: {{.State.StartedAt}}' 2>/dev/null
curl -s -X POST "$URL/api/compose/projects/$PROJ/services/$SVC/rerun" -H "Authorization: Bearer $TOKEN" | py -3 -c 'import sys,json; d=json.load(sys.stdin); print("success:", d.get("success"), d.get("message"))'
docker inspect "$WEB" --format 'web after:  {{.State.StartedAt}}' 2>/dev/null

echo "=== rerun web (regular service, expected refused)"
curl -s -X POST "$URL/api/compose/projects/$PROJ/services/web/rerun" -H "Authorization: Bearer $TOKEN" | py -3 -c 'import sys,json; d=json.load(sys.stdin); print("success:", d.get("success"), d.get("message"))'

kill $PID 2>/dev/null
taskkill //F //T //PID $PID >/dev/null 2>&1
echo done
