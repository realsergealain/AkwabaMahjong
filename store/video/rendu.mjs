// node rendu.mjs images <dossier> t1 t2 ...   -> images de contrôle
// node rendu.mjs video <sortie.mp4> <son.wav> -> vidéo complète, 30 images/s
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os';
import { spawn } from 'node:child_process'; import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url)), root = path.resolve(here, '../..');
const [mode, dest, ...rest] = process.argv.slice(2), FPS = 30, DUR = 30;
const srv = http.createServer((q, r) => {
  const u = decodeURIComponent(q.url.split('?')[0]);
  const f = u === '/police.ttf' ? 'C:/Windows/Fonts/COOPBL.TTF' : u === '/' ? path.join(here, 'pub.html') : path.join(root, u);
  fs.readFile(f, (e, b) => { r.writeHead(e ? 404 : 200, { 'content-type': f.endsWith('.html') ? 'text/html' : f.endsWith('.png') ? 'image/png' : 'font/ttf' }); r.end(b); });
}).listen(0, '127.0.0.1');
await new Promise(r => srv.once('listening', r));
const prof = fs.mkdtempSync(path.join(os.tmpdir(), 'pub-'));
const ch = spawn('C:/Program Files/Google/Chrome/Application/chrome.exe', ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${prof}`, '--no-first-run', `http://127.0.0.1:${srv.address().port}/#rendu`]);
const port = await new Promise((r, k) => { let s = ''; ch.stderr.on('data', d => { s += d; const m = s.match(/127\.0\.0\.1:(\d+)\/devtools/); if (m) r(m[1]); }); setTimeout(() => k(new Error('Chrome ne démarre pas')), 20000); });
let page; while (!(page = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(p => p.type === 'page' && p.url.includes('#rendu')))) await new Promise(r => setTimeout(r, 200));
const ws = new WebSocket(page.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r);
let id = 0; const wait = new Map(); ws.onmessage = m => { const d = JSON.parse(m.data); wait.get(d.id)?.(d); wait.delete(d.id); };
const ev = async e => { const d = await new Promise(r => { wait.set(++id, r); ws.send(JSON.stringify({ id, method: 'Runtime.evaluate', params: { expression: e, awaitPromise: true, returnByValue: true } })); }); if (d.error || d.result.exceptionDetails) throw new Error(JSON.stringify(d).slice(0, 600)); return d.result.result.value; };
try {
  while (await ev('typeof window.frame') !== 'function') await new Promise(r => setTimeout(r, 200));
  await ev('ready');
  if (mode === 'images') for (const t of rest) fs.writeFileSync(path.join(dest, `f_${(+t).toFixed(2).padStart(5, '0')}.jpg`), Buffer.from(await ev(`frame(${+t},.85)`), 'base64'));
  else {
    const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-c:v', 'mjpeg', '-r', FPS, '-i', '-', '-i', rest[0], '-vf', 'scale=out_color_matrix=bt709:out_range=tv,format=yuv420p', '-c:v', 'libx264', '-preset', 'slow', '-crf', '23', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-t', DUR, '-movflags', '+faststart', dest].map(String), { stdio: ['pipe', 'inherit', 'inherit'] });
    const end = new Promise((r, k) => ff.on('close', c => c ? k(new Error('ffmpeg ' + c)) : r()));
    for (let i = 0; i < FPS * DUR; i++) { if (!ff.stdin.write(Buffer.from(await ev(`frame(${i / FPS})`), 'base64'))) await new Promise(r => ff.stdin.once('drain', r)); }
    ff.stdin.end(); await end;
  }
  console.log('ok');
} finally { ws.close(); ch.kill(); srv.close(); srv.closeAllConnections?.(); }
process.exit(0);
