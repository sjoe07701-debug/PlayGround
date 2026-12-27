#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo 'PORT must be a number.' >&2; exit 1; }

if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    /usr/bin/time -p npm ci --no-audit --no-fund
  else
    /usr/bin/time -p npm install --no-audit --no-fund
  fi
  if node -e 'process.exit(require("./package.json").scripts?.build ? 0 : 1)'; then
    /usr/bin/time -p npm run build
  fi
  STATIC_DIR="$PROJECT_DIR/dist"
  [[ -f "$STATIC_DIR/index.html" ]] || { echo 'Build must produce dist/index.html.' >&2; exit 1; }
elif [[ -f index.html ]]; then
  STATIC_DIR="$PROJECT_DIR/dist"
  /usr/bin/time -p mkdir -p "$STATIC_DIR"
  /usr/bin/time -p cp index.html "$STATIC_DIR/index.html"
else
  # This repository currently has no application source. Generate a self-contained
  # static fallback build so the preview remains usable without external packages.
  STATIC_DIR="$PROJECT_DIR/dist"
  /usr/bin/time -p mkdir -p "$STATIC_DIR"
  /usr/bin/time -p cat > "$STATIC_DIR/index.html" <<'HTML'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#111c28"><title>Islamabad Rally · Margalla Run</title><style>
*{box-sizing:border-box}body{margin:0;background:#101923;color:#f7f5ed;font:15px/1.4 system-ui,-apple-system,Segoe UI,sans-serif;min-height:100svh;display:grid;place-items:center;padding:24px}.game{width:min(1120px,100%);border:1px solid #ffffff22;border-radius:22px;overflow:hidden;background:#17232d;box-shadow:0 28px 90px #0008}.top{display:flex;justify-content:space-between;align-items:center;padding:16px 22px}.brand{font-size:13px;letter-spacing:.17em;font-weight:800;color:#b9d9c2}.brand b{color:white}.chip{border:1px solid #ffffff28;border-radius:99px;padding:7px 12px;color:#e9dfbd;font-size:12px}.scene{position:relative;aspect-ratio:16/8.4;background:#b4d8e0;overflow:hidden}canvas{display:block;width:100%;height:100%}.hud{position:absolute;top:18px;left:18px;display:flex;gap:9px}.stat{background:#12202cce;border:1px solid #ffffff33;border-radius:12px;padding:9px 13px;min-width:84px}.stat small{display:block;color:#b9c6c7;font-size:10px;letter-spacing:.12em}.stat strong{font-size:18px}.intro{position:absolute;inset:0;display:grid;place-items:center;background:linear-gradient(90deg,#101923a8,#10192350,#10192388);text-align:center;padding:20px}.card{max-width:520px}.eyebrow{color:#d9c47e;font-size:11px;font-weight:800;letter-spacing:.2em}.card h1{font:500 clamp(34px,6vw,66px)/.98 Georgia,serif;margin:12px 0}.card p{color:#e0e8e4;margin:12px auto 20px;max-width:410px}.button{border:0;border-radius:999px;background:#e4bd69;color:#17212a;font-weight:850;letter-spacing:.08em;padding:14px 24px;cursor:pointer;box-shadow:0 8px 25px #0005}.button:hover{background:#f4d68d;transform:translateY(-1px)}.bottom{display:flex;justify-content:space-between;gap:16px;align-items:center;padding:13px 20px;color:#b4c0bd;font-size:12px}.keys{color:#eee5cd}.touch{display:none;gap:10px}.touch button{width:52px;height:48px;border:1px solid #ffffff55;border-radius:14px;background:#13212dcc;color:white;font-size:20px;touch-action:none}@media(max-width:650px){body{padding:0;place-items:stretch}.game{border-radius:0;border:0;min-height:100svh;display:flex;flex-direction:column;justify-content:center}.top{padding:12px 15px}.scene{aspect-ratio:4/5;max-height:72svh}.hud{top:10px;left:10px}.stat{min-width:70px;padding:7px 9px}.stat strong{font-size:15px}.bottom{padding:10px 14px}.keys{display:none}.touch{display:flex}.card h1{font-size:45px}}
</style></head><body><main class="game"><header class="top"><div class="brand">ISLAMABAD <b>RALLY</b></div><div class="chip">MARGALLA RUN · SECTOR F-6</div></header><section class="scene"><canvas id="world" aria-label="A stylized driving view of Islamabad"></canvas><div class="hud"><div class="stat"><small>CHECKPOINT</small><strong id="check">01 / 05</strong></div><div class="stat"><small>TIME</small><strong id="time">00:00</strong></div><div class="stat"><small>PACE</small><strong id="speed">0 km/h</strong></div></div><div class="intro" id="intro"><div class="card"><div class="eyebrow">THE CAPITAL IS YOURS</div><h1>Margalla<br>Run</h1><p>Wind through Islamabad’s green avenues, pass the Faisal Mosque and chase all five checkpoints before sunset.</p><button class="button" id="start">START YOUR DRIVE&nbsp; →</button></div></div></section><footer class="bottom"><span class="keys">STEER <b>← →</b> &nbsp; ACCELERATE <b>↑</b> &nbsp; BRAKE <b>↓</b></span><div class="touch"><button data-key="ArrowLeft" aria-label="Steer left">←</button><button data-key="ArrowUp" aria-label="Accelerate">↑</button><button data-key="ArrowRight" aria-label="Steer right">→</button></div><span>Faisal Avenue · Islamabad, Pakistan</span></footer></main><script>
const c=document.querySelector('#world'),ctx=c.getContext('2d'),intro=document.querySelector('#intro');let w=0,h=0,steer=0,drive=false,offset=0,passed=0,started=0,frame=0;const keys=new Set();function resize(){const r=c.getBoundingClientRect(),d=Math.min(devicePixelRatio||1,2);w=r.width;h=r.height;c.width=w*d;c.height=h*d;ctx.setTransform(d,0,0,d,0,0)}new ResizeObserver(resize).observe(c);function poly(points,color){ctx.fillStyle=color;ctx.beginPath();points.forEach(([x,y],i)=>i?ctx.lineTo(x,y):ctx.moveTo(x,y));ctx.closePath();ctx.fill()}function draw(){frame++;ctx.clearRect(0,0,w,h);let horizon=h*.43;let sky=ctx.createLinearGradient(0,0,0,horizon);sky.addColorStop(0,'#8ec4d3');sky.addColorStop(1,'#e9d9b5');ctx.fillStyle=sky;ctx.fillRect(0,0,w,horizon);let sun=ctx.createRadialGradient(w*.78,h*.17,3,w*.78,h*.17,h*.21);sun.addColorStop(0,'#fff2c3aa');sun.addColorStop(1,'#fff2c300');ctx.fillStyle=sun;ctx.fillRect(0,0,w,h*.42);poly([[0,horizon],[w*.12,h*.28],[w*.24,h*.35],[w*.39,h*.2],[w*.54,h*.34],[w*.7,h*.19],[w*.83,h*.32],[w,h*.22],[w,horizon]],'#55766e');poly([[0,horizon],[w*.08,h*.36],[w*.2,h*.39],[w*.34,h*.27],[w*.48,h*.4],[w*.68,h*.27],[w*.85,h*.39],[w,h*.3],[w,horizon]],'#789183');ctx.fillStyle='#859984';ctx.fillRect(0,horizon,w,h-horizon);
// Faisal Mosque silhouette, on the distant right of the avenue
const mx=w*.76,my=h*.365,scale=Math.max(.5,w/900);ctx.save();ctx.translate(mx,my);ctx.scale(scale,scale);ctx.fillStyle='#f1eee1';ctx.strokeStyle='#faf8ed';ctx.lineWidth=2;poly([[-56,14],[0,-20],[56,14],[45,24],[-45,24]],'#f4f0df');ctx.fillRect(-38,22,76,22);ctx.beginPath();ctx.moveTo(-28,22);ctx.lineTo(0,-10);ctx.lineTo(28,22);ctx.stroke();for(const x of [-53,53]){ctx.fillRect(x-2,-17,4,59);poly([[x-5,-17],[x,-30],[x+5,-17]],'#f5f1e6')}ctx.restore();
// avenue and roadside landscaping
poly([[w*.43,horizon],[w*.57,horizon],[w*.98,h],[w*.02,h]],'#4b5255');poly([[w*.477,horizon],[w*.523,horizon],[w*.57,h],[w*.43,h]],'#d5c69d');for(let i=0;i<12;i++){let z=((i/12+offset*.14)%1),y=horizon+z*z*(h-horizon),x=w/2+(w*.47)*z;ctx.fillStyle='#f4e7bd';ctx.fillRect(x-2,y,4,Math.max(2,z*19));ctx.fillRect(w-x-2,y,4,Math.max(2,z*19))}for(let i=0;i<15;i++){let z=((i/15+offset*.07)%1),y=horizon+z*z*(h-horizon),side=i%2?1:-1,x=w/2+side*(w*.12+z*w*.47);ctx.fillStyle='#31594e';ctx.beginPath();ctx.arc(x,y-z*18,z*15+2,0,7);ctx.fill();ctx.fillStyle='#725e47';ctx.fillRect(x-2,y,z*4+1,z*15+2)}
// player car
let carX=w/2+steer*w*.3,carY=h*.82;ctx.fillStyle='#0005';ctx.beginPath();ctx.ellipse(carX,carY+16,36,10,0,0,7);ctx.fill();poly([[carX-34,carY+12],[carX-28,carY-12],[carX-17,carY-26],[carX+17,carY-26],[carX+28,carY-12],[carX+34,carY+12]],'#bd543f');poly([[carX-18,carY-12],[carX-12,carY-22],[carX+12,carY-22],[carX+18,carY-12]],'#b5d1d1');ctx.fillStyle='#f7d997';ctx.fillRect(carX-28,carY+3,7,4);ctx.fillRect(carX+21,carY+3,7,4);
if(drive){offset+=.012;let elapsed=Math.floor((Date.now()-started)/1000);document.querySelector('#time').textContent=String(Math.floor(elapsed/60)).padStart(2,'0')+':'+String(elapsed%60).padStart(2,'0');document.querySelector('#speed').textContent=(keys.has('ArrowUp')||keys.has('w')?'96':'62')+' km/h';if(frame%340===0&&passed<5){passed++;document.querySelector('#check').textContent=String(Math.min(passed+1,5)).padStart(2,'0')+' / 05';if(passed===5){drive=false;intro.querySelector('h1').innerHTML='Run<br>complete';intro.querySelector('p').textContent='Five checkpoints cleared. The Margalla Hills are waiting for your next run.';document.querySelector('#start').textContent='DRIVE AGAIN  →';intro.style.display='grid'}}}requestAnimationFrame(draw)}function start(){drive=true;started=Date.now();passed=0;offset=0;intro.style.display='none';document.querySelector('#check').textContent='01 / 05';document.querySelector('#time').textContent='00:00'}document.querySelector('#start').addEventListener('click',start);addEventListener('keydown',e=>{if(['ArrowLeft','ArrowRight','ArrowUp','ArrowDown',' '].includes(e.key))e.preventDefault();keys.add(e.key);steer=Math.max(-1,Math.min(1,steer+(e.key==='ArrowLeft'||e.key==='a'?-.09:e.key==='ArrowRight'||e.key==='d'?.09:0)))});addEventListener('keyup',e=>keys.delete(e.key));document.querySelectorAll('[data-key]').forEach(b=>{const k=b.dataset.key;b.addEventListener('pointerdown',e=>{e.preventDefault();keys.add(k);if(k==='ArrowLeft')steer=Math.max(-1,steer-.18);if(k==='ArrowRight')steer=Math.min(1,steer+.18)});for(const type of ['pointerup','pointercancel','pointerleave'])b.addEventListener(type,()=>keys.delete(k))});resize();draw();
</script></body></html>
HTML
fi

STATIC_DIR="$(cd "$STATIC_DIR" && pwd)"
case "$STATIC_DIR/" in "$PROJECT_DIR/"*) ;; *) echo 'Static output must stay inside the project directory.' >&2; exit 1 ;; esac
META_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
/usr/bin/time -p mkdir -p "$META_DIR"
/usr/bin/time -p node -e 'const fs=require("node:fs"); fs.writeFileSync("/home/runner/work/_temp/omgithub-web/deployment-output.json", JSON.stringify({project:process.argv[1],directory:process.argv[2]}))' "$PROJECT_DIR" "$STATIC_DIR"
export PROJECT_DIR STATIC_DIR PORT
/usr/bin/time -p node --input-type=module <<'NODE'
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
const root = path.resolve(process.env.STATIC_DIR);
const mime = {'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8','.json':'application/json','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg','.webp':'image/webp'};
const server = http.createServer((req,res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); }
  catch { res.writeHead(400).end('Bad request'); return; }
  let file = path.resolve(root, `.${pathname}`);
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403).end('Forbidden'); return; }
  try {
    if (fs.statSync(file).isDirectory()) file = path.join(file, 'index.html');
    const body = fs.readFileSync(file);
    res.writeHead(200, {'Content-Type':mime[path.extname(file)] || 'application/octet-stream','Cache-Control':'no-cache'});
    res.end(body);
  } catch { res.writeHead(404, {'Content-Type':'text/plain; charset=utf-8'}).end('Not found'); }
});
server.listen(Number(process.env.PORT), '0.0.0.0', () => console.log(`Serving ${root} on port ${process.env.PORT}`));
for (const signal of ['SIGINT','SIGTERM']) process.on(signal, () => server.close(() => process.exit(0)));
NODE
