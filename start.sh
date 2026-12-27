#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo "PORT must be between 1 and 65535." >&2; exit 1; }
/usr/bin/time -p bash -c 'cd "$1"' _ "$PROJECT_DIR"
cd "$PROJECT_DIR"

# Build only into this repository; deployment metadata stays in the worker temp area.
if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    /usr/bin/time -p npm ci
  else
    /usr/bin/time -p npm install
  fi
  if /usr/bin/time -p node -e 'process.exit(require("./package.json").scripts?.build ? 0 : 1)'; then
    /usr/bin/time -p npm run build
  fi
  if [[ -f dist/index.html ]]; then
    STATIC_DIR="$PROJECT_DIR/dist"
  elif [[ -f build/index.html ]]; then
    STATIC_DIR="$PROJECT_DIR/build"
  elif [[ -f out/index.html ]]; then
    STATIC_DIR="$PROJECT_DIR/out"
  elif [[ -f public/index.html ]]; then
    STATIC_DIR="$PROJECT_DIR/public"
  else
    echo "Build completed but no supported static index.html was found inside $PROJECT_DIR." >&2
    exit 1
  fi
else
  STATIC_DIR="$PROJECT_DIR/dist"
  /usr/bin/time -p mkdir -p "$STATIC_DIR"
  if [[ ! -s "$STATIC_DIR/index.html" || "$PROJECT_DIR/start.sh" -nt "$STATIC_DIR/index.html" ]]; then
    /usr/bin/time -p tee "$STATIC_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<meta name="theme-color" content="#132b27"><title>WILD SIGNAL — Field Capture</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=Press+Start+2P&family=Space+Mono:wght@400;700&display=swap');
:root{color-scheme:dark;--ink:#d9f3d0;--lime:#b7ed74;--gold:#f4c968;--panel:#142d29;--line:#466459}*{box-sizing:border-box}body{margin:0;min-height:100svh;background:radial-gradient(ellipse at 50% -20%,#375747 0,#162d29 55%,#0b1919 100%);color:var(--ink);font-family:'Space Mono',monospace;display:grid;place-items:center;padding:22px}.shell{width:min(1100px,100%);position:relative}.top{display:flex;justify-content:space-between;align-items:end;gap:15px;margin:0 0 14px}.brand{font:12px 'Press Start 2P',monospace;color:var(--lime);letter-spacing:1px}.sub{font-size:10px;color:#91b59b;margin-top:10px;letter-spacing:2px}.tag{font-size:10px;color:#92b3a1;letter-spacing:1px}.frame{background:#0e211f;border:3px solid #6d9275;box-shadow:0 0 0 4px #203d34,0 22px 70px #0009;padding:10px;position:relative}.screen{position:relative;overflow:hidden;background:#7dbb68;aspect-ratio:960/560;image-rendering:pixelated}.screen canvas{display:block;width:100%;height:100%;image-rendering:pixelated}.hud{position:absolute;top:12px;left:12px;right:12px;display:flex;justify-content:space-between;align-items:start;pointer-events:none}.readout{background:#142b27eF;border:2px solid #759274;padding:10px 12px;box-shadow:3px 3px #1a3b31;color:#d4ebc8;font-size:10px;line-height:1.8}.readout strong{color:var(--gold)}.mission{text-align:right}.mission b{color:var(--lime)}.toast{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);background:#152a26;border:2px solid var(--gold);padding:12px 16px;font:10px 'Press Start 2P';line-height:1.9;text-align:center;box-shadow:4px 4px #263d31;display:none;pointer-events:none;white-space:nowrap}.bottom{display:flex;justify-content:space-between;align-items:center;gap:12px;margin-top:14px}.hint{font-size:10px;color:#a7c0ab;line-height:1.8}.hint b{color:var(--lime)}.count{font-size:10px;color:#96b3a1;text-align:right}.count strong{font:12px 'Press Start 2P';color:var(--gold)}.touch{display:none;justify-content:space-between;align-items:center;margin-top:12px;gap:18px}.pad{display:grid;grid-template-columns:42px 42px 42px;grid-template-rows:42px 42px 42px;gap:3px}.touch button{border:1px solid #66836c;border-radius:8px;background:#18352fd9;color:#dbf2d0;font:18px monospace;touch-action:none}.pad [data-key=up]{grid-column:2}.pad [data-key=left]{grid-column:1;grid-row:2}.pad [data-key=down]{grid-column:2;grid-row:2}.pad [data-key=right]{grid-column:3;grid-row:2}.fire{width:76px;height:76px!important;border-radius:50%!important;background:#8c5142!important;border:3px solid #d49269!important;font-size:11px!important;font-weight:bold!important}.footer{margin-top:13px;text-align:center;color:#708d7c;font-size:9px;letter-spacing:1px}@media(max-width:650px){body{padding:14px 10px;align-content:center}.top{align-items:start}.brand{font-size:9px;line-height:1.8}.tag{font-size:8px}.frame{padding:6px}.screen{aspect-ratio:4/3}.hud{top:6px;left:6px;right:6px}.readout{padding:5px 7px;font-size:8px;line-height:1.5}.mission{max-width:45%}.toast{font-size:8px;padding:8px;white-space:normal;width:max-content;max-width:90%}.bottom{margin-top:9px}.hint{font-size:8px}.count{font-size:8px}.count strong{font-size:9px}.touch{display:flex}.footer{font-size:7px;margin-top:9px}}
</style></head>
<body><main class="shell"><header class="top"><div><div class="brand">WILD SIGNAL</div><div class="sub">FIELD CAPTURE DIVISION · ROUTE 04</div></div><div class="tag">HOENN WILDS // 04:17 PM</div></header><section class="frame"><div class="screen"><canvas id="game" width="960" height="560" aria-label="Pixel art forest capture game"></canvas><div class="hud"><div class="readout">FIELD KIT <strong>·</strong> PULSE CARBINE<br>CAPTURES <strong id="score">00</strong> &nbsp; AMMO <strong id="ammo">∞</strong></div><div class="readout mission">OBJECTIVE<br><b>TAG 5 WILDS</b><br>AREA: MOSSGLEN</div></div><div class="toast" id="toast">WILD SECURED!<br><span style="color:#a5c89a">THE FIELD IS YOURS</span></div></div></section><div class="bottom"><div class="hint"><b>WASD / ARROWS</b> MOVE &nbsp;·&nbsp; <b>SPACE / CLICK</b> FIRE PULSE</div><div class="count">FIELD LOG &nbsp;<strong id="goal">0 / 5</strong></div></div><div class="touch" aria-label="Touch game controls"><div class="pad"><button data-key="up" aria-label="Move up">▲</button><button data-key="left" aria-label="Move left">◀</button><button data-key="down" aria-label="Move down">▼</button><button data-key="right" aria-label="Move right">▶</button></div><button class="fire" id="fire">PULSE</button></div><div class="footer">NO BALLS · NO BOUNDARIES · JUST ONE CLEAN SHOT</div></main>
<script>
(()=>{const c=document.querySelector('#game'),x=c.getContext('2d'),W=960,H=560; x.imageSmoothingEnabled=false;const keys={}, scoreEl=document.querySelector('#score'),goalEl=document.querySelector('#goal'),toast=document.querySelector('#toast');let score=0,tick=0,shots=[],bits=[];const player={x:480,y:382,dir:0};const critters=[];const colors=['#ffca68','#cf8fe3','#7ed3d2','#ec8d7c','#c5e06f','#e8a5c9'];for(let i=0;i<7;i++)critters.push({x:105+Math.random()*750,y:95+Math.random()*240,r:13+i%3*2,col:colors[i%colors.length],phase:Math.random()*8,alive:true,tag:0});
function rect(a,b,w,h,col){x.fillStyle=col;x.fillRect(Math.round(a),Math.round(b),w,h)}
function draw(){tick++;rect(0,0,W,H,'#8cc979'); // layered forest canopy
for(let y=0;y<560;y+=24){for(let xx=0;xx<960;xx+=26){let n=(Math.sin(xx*12.9+y*7.3)*43758.5)%1;if((xx<45||xx>915||y<32)&&n>-.55){rect(xx,y,28,25,((xx+y)%3?'#3e7651':'#477c4e'));rect(xx+5,y+5,17,12,'#558d57')}}}
// winding moss trail
x.beginPath();x.moveTo(395,560);x.bezierCurveTo(360,470,620,430,525,330);x.bezierCurveTo(445,240,600,210,505,0);x.lineTo(680,0);x.bezierCurveTo(765,210,565,250,665,330);x.bezierCurveTo(780,440,570,470,590,560);x.closePath();x.fillStyle='#b6a879';x.fill();x.strokeStyle='#8c9868';x.lineWidth=7;x.stroke();
// grass flecks and flowers
for(let i=0;i<180;i++){const gx=(i*137+31)%960,gy=(i*83+19)%560;if(gx<360||gx>700||gy<260){rect(gx,gy,3,5,i%3?'#5d9d5c':'#d9c56f')}}
// flowers / stones
for(let i=0;i<18;i++){let fx=(i*173+65)%920,fy=(i*97+70)%500;if(i%3===0){rect(fx,fy,9,5,'#ddc89c');rect(fx+2,fy-3,5,4,'#efe0ba')}else{rect(fx,fy,3,6,'#f1d96e');rect(fx-2,fy+2,7,3,'#e9f0b3')}}
// trees, trunks and leafy pixel crowns
for(let i=0;i<17;i++){let tx=(i*211+20)%960,ty=(i*137+30)%230;if(tx>310&&tx<710&&ty>100)continue;rect(tx+12,ty+23,8,26,'#74563d');rect(tx+2,ty+3,28,25,'#326847');rect(tx-3,ty+11,38,17,'#3c7950');rect(tx+5,ty,20,10,'#57905a');rect(tx+8,ty+9,6,4,'#76a95f')}
// glinting stream pool
x.beginPath();x.ellipse(760,459,91,30,-.12,0,Math.PI*2);x.fillStyle='#76c6c0';x.fill();x.strokeStyle='#b3dfbd';x.lineWidth=3;x.stroke();for(let i=0;i<5;i++)rect(718+i*19,452+(i%2)*8,12,2,'#caeee0');
// wild creatures, pixel-bodied original critters
critters.forEach((m,i)=>{if(!m.alive)return;m.phase+=.025;let bob=Math.sin(m.phase)*3;let mx=m.x+Math.sin(m.phase*.4+i)*8,my=m.y+bob;x.fillStyle='#203b36';x.globalAlpha=.25;x.beginPath();x.ellipse(mx,my+m.r+8,m.r+8,4,0,0,7);x.fill();x.globalAlpha=1;rect(mx-m.r,my-m.r,2*m.r,2*m.r,m.col);rect(mx-m.r+3,my-m.r-4,2*m.r-6,5,m.col);rect(mx-m.r-4,my-3,5,m.r,'#547b55');rect(mx+m.r-1,my-3,5,m.r,'#547b55');rect(mx-7,my-4,4,5,'#fff1bb');rect(mx+4,my-4,4,5,'#fff1bb');rect(mx-6,my-3,2,3,'#263d37');rect(mx+5,my-3,2,3,'#263d37');rect(mx-3,my+7,7,3,'#a24f52');if(m.tag>0){rect(mx-17,my-m.r-12,34,4,'#263e36');rect(mx-16,my-m.r-11,Math.max(1,32*(1-m.tag/20)),2,'#f4d269')}});
// player shadow and ranger, facing target
rect(player.x-11,player.y+17,22,5,'#628264');rect(player.x-8,player.y-17,16,31,'#e9d5aa');rect(player.x-8,player.y+5,16,12,'#315c48');rect(player.x-7,player.y-21,14,8,'#b77e54');rect(player.x-10,player.y-27,20,8,'#d9a354');rect(player.x-11,player.y-28,22,4,'#496448');rect(player.x-2,player.y-8,4,3,'#273d36');let aim=player.dir;rect(player.x+Math.cos(aim)*10-3,player.y+Math.sin(aim)*10-2,14,5,'#364843');rect(player.x+Math.cos(aim)*22-2,player.y+Math.sin(aim)*22-1,5,3,'#e6bc70');
shots.forEach((s,i)=>{s.x+=s.vx;s.y+=s.vy;s.life--;rect(s.x-3,s.y-3,7,7,'#ffed8a');rect(s.x-1,s.y-1,3,3,'#fff')});shots=shots.filter(s=>s.life>0);bits.forEach(p=>{p.x+=p.vx;p.y+=p.vy;p.life--;rect(p.x,p.y,3,3,p.col)});bits=bits.filter(p=>p.life>0);
requestAnimationFrame(draw)}draw();
function fire(tx,ty){if(score>=5)return;const dx=tx-player.x,dy=ty-player.y,d=Math.hypot(dx,dy)||1;player.dir=Math.atan2(dy,dx);shots.push({x:player.x+dx/d*20,y:player.y+dy/d*20,vx:dx/d*10,vy:dy/d*10,life:60});for(const m of critters){if(!m.alive)continue;if(Math.hypot(m.x-tx,m.y-ty)<60||Math.hypot(m.x-player.x,m.y-player.y)<95){m.tag++;if(m.tag>=1){m.alive=false;score++;scoreEl.textContent=String(score).padStart(2,'0');goalEl.textContent=score+' / 5';for(let j=0;j<16;j++)bits.push({x:m.x,y:m.y,vx:(Math.random()-.5)*5,vy:(Math.random()-.5)*5,life:25,col:m.col});if(score>=5)toast.style.display='block'}break}}}
function aimMove(){let dx=0,dy=0;if(keys.ArrowLeft||keys.a||keys.left)dx--;if(keys.ArrowRight||keys.d||keys.right)dx++;if(keys.ArrowUp||keys.w||keys.up)dy--;if(keys.ArrowDown||keys.s||keys.down)dy++;if(dx||dy){let d=Math.hypot(dx,dy);player.x=Math.max(35,Math.min(925,player.x+dx/d*3));player.y=Math.max(90,Math.min(525,player.y+dy/d*3));player.dir=Math.atan2(dy,dx)}}
setInterval(aimMove,16);window.addEventListener('keydown',e=>{keys[e.key]=true;if([' ','ArrowUp','ArrowDown','ArrowLeft','ArrowRight'].includes(e.key))e.preventDefault();if(e.key===' ')fire(player.x+Math.cos(player.dir)*160,player.y+Math.sin(player.dir)*160)});window.addEventListener('keyup',e=>keys[e.key]=false);c.addEventListener('pointerdown',e=>{const r=c.getBoundingClientRect();fire((e.clientX-r.left)*W/r.width,(e.clientY-r.top)*H/r.height)});document.querySelectorAll('.pad button').forEach(b=>{const k=b.dataset.key;b.addEventListener('pointerdown',e=>{e.preventDefault();keys[k]=true});for(const ev of ['pointerup','pointercancel','pointerleave'])b.addEventListener(ev,()=>keys[k]=false)});document.querySelector('#fire').addEventListener('pointerdown',e=>{e.preventDefault();fire(player.x+Math.cos(player.dir)*170,player.y+Math.sin(player.dir)*170)});})();
</script></body></html>
HTML
  fi
fi

STATIC_DIR="$(/usr/bin/time -p bash -c 'cd "$1" && pwd' _ "$STATIC_DIR")"
[[ "$STATIC_DIR" == "$PROJECT_DIR"/* ]] || { echo "Static output must remain inside $PROJECT_DIR." >&2; exit 1; }
[[ -s "$STATIC_DIR/index.html" ]] || { echo "Missing built index.html in $STATIC_DIR." >&2; exit 1; }
/usr/bin/time -p mkdir -p /home/runner/work/_temp/omgithub-web
/usr/bin/time -p node -e 'const fs=require("fs");fs.writeFileSync("/home/runner/work/_temp/omgithub-web/deployment-output.json",JSON.stringify({project:process.argv[1],directory:process.argv[2]}))' "$PROJECT_DIR" "$STATIC_DIR"

# Dependency-free static server; it stays in the foreground for the controller-owned tmux session.
/usr/bin/time -p node --input-type=module -e '
import { createServer } from "node:http";
import { createReadStream, statSync } from "node:fs";
import { extname, resolve, sep } from "node:path";
const root=resolve(process.argv[1]), port=Number(process.argv[2]);
const types={".html":"text/html; charset=utf-8",".js":"text/javascript; charset=utf-8",".css":"text/css; charset=utf-8",".png":"image/png",".svg":"image/svg+xml",".json":"application/json"};
createServer((req,res)=>{let path;try{path=decodeURIComponent(new URL(req.url,"http://localhost").pathname)}catch{res.writeHead(400).end("Bad request");return}let file=resolve(root,"."+path);if(file!==root&&!file.startsWith(root+sep)){res.writeHead(403).end("Forbidden");return}try{if(statSync(file).isDirectory())file=resolve(file,"index.html");const st=statSync(file);if(!st.isFile())throw Error();res.writeHead(200,{"Content-Type":types[extname(file)]||"application/octet-stream","Content-Length":st.size,"Cache-Control":"no-store"});createReadStream(file).pipe(res)}catch{res.writeHead(404,{"Content-Type":"text/plain; charset=utf-8"}).end("Not found")}}).listen(port,"0.0.0.0",()=>console.log(`Serving ${root} on port ${port}`));
' "$STATIC_DIR" "$PORT"
