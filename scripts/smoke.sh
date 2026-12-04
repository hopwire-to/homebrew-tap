#!/usr/bin/env bash
# Runs the installed hopwire in front of a small local service and sends one request through it.
# This loads the native addons of the traffic log, which "hopwire --version" does not.
# Local only: no sharing, no public URL, no inspector.
set -euo pipefail

hopwire="${1:-hopwire}"
node="$(brew --prefix node)/bin/node"
dir="$(mktemp -d)"
service_port=39917
entry_port=39918

"$node" -e '
  require("http")
    .createServer((req, res) => res.end("ok " + req.url))
    .listen(Number(process.argv[1]), "127.0.0.1")
' "$service_port" &
service=$!

"$hopwire" http "$service_port" --listen "$entry_port" --no-inspect --plain --data-dir "$dir" >"$dir/out.txt" 2>&1 &
tunnel=$!

cleanup() {
    kill "$tunnel" "$service" 2>/dev/null || true
    # the tunnel still writes its log while it stops: wait for it before the directory goes
    wait "$tunnel" "$service" 2>/dev/null || true
    rm -rf "$dir" || true
}
trap cleanup EXIT

answer=""
for _ in $(seq 1 30); do
    if answer="$(curl -fsS -m 5 "http://127.0.0.1:$entry_port/smoke" 2>/dev/null)"; then
        break
    fi
    sleep 1
done

if [[ "$answer" != "ok /smoke" ]]; then
    echo "No answer through the tunnel. Output of hopwire:" >&2
    cat "$dir/out.txt" >&2
    exit 1
fi

sleep 1
if ! grep -q "/smoke" "$dir/out.txt"; then
    echo "The request was answered but not recorded. Output of hopwire:" >&2
    cat "$dir/out.txt" >&2
    exit 1
fi

echo "A request went through the tunnel and was recorded."
