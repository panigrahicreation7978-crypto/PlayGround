#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${PROJECT_DIR:-$(cd "$(dirname "$0")" && pwd)}"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
STATIC_SOURCE="$PROJECT_DIR/public"
STATIC_OUTPUT="$PROJECT_DIR/dist"

run() { /usr/bin/time -p "$@"; }

run test -f "$STATIC_SOURCE/index.html"
if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    run npm ci --no-audit --no-fund
  elif [[ -f yarn.lock ]]; then
    run yarn install --frozen-lockfile
  elif [[ -f pnpm-lock.yaml ]]; then
    run pnpm install --frozen-lockfile
  fi
fi

run mkdir -p "$STATIC_OUTPUT"
run cp -a "$STATIC_SOURCE/." "$STATIC_OUTPUT/"
run mkdir -p "${OPENCODE_WEB_DIR:?}"
run node -e 'const fs=require("node:fs"); const path=require("node:path"); const project=path.resolve(process.env.PROJECT_DIR); const directory=path.resolve(project,"dist"); fs.writeFileSync(path.join(process.env.OPENCODE_WEB_DIR,"deployment-output.json"),JSON.stringify({project,directory}));'

# Serve the built static directory in the foreground for the controller-owned tmux session.
run node -e '
const http=require("node:http");
const fs=require("node:fs");
const path=require("node:path");
const root=path.resolve(process.argv[1]);
const mime={".html":"text/html; charset=utf-8",".js":"application/javascript; charset=utf-8",".css":"text/css; charset=utf-8",".json":"application/json; charset=utf-8",".svg":"image/svg+xml",".png":"image/png",".jpg":"image/jpeg",".webp":"image/webp"};
http.createServer((req,res)=>{
  let requested;
  try { requested=decodeURIComponent(new URL(req.url,"http://localhost").pathname); } catch { res.writeHead(400).end("Bad request"); return; }
  let file=path.resolve(root,"."+requested);
  if(file!==root&&!file.startsWith(root+path.sep)){res.writeHead(403).end("Forbidden");return;}
  try { if(fs.statSync(file).isDirectory()) file=path.join(file,"index.html"); const data=fs.readFileSync(file); res.writeHead(200,{"Content-Type":mime[path.extname(file)]||"application/octet-stream","Cache-Control":"no-cache"}); if(req.method==="HEAD")res.end();else res.end(data); }
  catch {res.writeHead(404,{"Content-Type":"text/plain; charset=utf-8"}).end("Not found");}
}).listen(Number(process.env.PORT||3000),"0.0.0.0",()=>console.log(`Serving ${root} on port ${process.env.PORT||3000}`));
' "$STATIC_OUTPUT"
