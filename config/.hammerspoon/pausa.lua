-- Ogni `lavoro` secondi copre tutti gli schermi con un rumore continuo in scala
-- di grigi per `pausa` secondi. Il conteggio non dipende da mouse e tastiera:
-- si ferma solo quando il Mac è in stop o quando lo si sospende dal menu.

local M = {}

local cfg
local rimasti         -- secondi alla fine della fase corrente
local in_pausa = false
local sospeso = false
local schermate = {}

local HTML = [[
<!DOCTYPE html>
<style>
  html, body { margin: 0; height: 100%%; overflow: hidden; background: #000; }
  canvas { display: block; image-rendering: pixelated; }
  #conto {
    position: fixed; top: 50%%; left: 50%%; transform: translate(-50%%, -50%%);
    padding: 24px 40px; background: #000; color: #fff; text-align: center;
    font: 96px Menlo, monospace;
  }
  #conto small { display: block; font-size: 18px; }
</style>
<canvas id="c"></canvas>
<div id="conto"><span id="n">%d</span><small>guarda lontano · Esc per saltare</small></div>
<script id="shader" type="x-shader/x-fragment">
  precision highp float;
  uniform vec2 centro, seme;
  uniform float grana, periodo, z, armoniche, rugosita, ampiezza, pellicola;

  // Hash su interi esatti: con i decimali due celle vicine possono arrotondare
  // in modo diverso lo stesso vertice, e nell'immagine compaiono tagli netti.
  float permuta(float x) {
    x = floor(mod(x, 289.0) + 0.5);
    return floor(mod((x * 34.0 + 1.0) * x, 289.0) + 0.5);
  }
  vec3 gradiente(vec3 p) {
    float h = permuta(permuta(permuta(p.z) + p.y) + p.x);
    float angolo = h * 2.399963, alto = 1.0 - (2.0 * h + 1.0) / 291.0;
    return vec3(sqrt(1.0 - alto * alto) * vec2(cos(angolo), sin(angolo)), alto);
  }

  // Rumore di Perlin 3D: due dimensioni sono lo schermo, la terza è il tempo
  float rumore(vec3 p) {
    vec3 i = floor(p), f = p - i;
    vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    vec2 o = vec2(0.0, 1.0);
    #define N(k) dot(gradiente(i + k), f - k)
    return mix(
      mix(mix(N(o.xxx), N(o.yxx), u.x), mix(N(o.xyx), N(o.yyx), u.x), u.y),
      mix(mix(N(o.xxy), N(o.yxy), u.x), mix(N(o.xyy), N(o.yyy), u.x), u.y), u.z);
  }

  // Rumore bianco, un valore indipendente per ogni pixel
  float bianco(vec2 p) {
    vec3 q = fract(p.xyx * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
  }

  void main() {
    // Tutti i pixel di un quadretto di lato `grana` leggono lo stesso punto
    vec2 q = ((floor(gl_FragCoord.xy / grana) + 0.5) * grana - centro) / periodo;
    // Ruota il reticolo rispetto allo schermo, per non vederne le righe
    float s = (q.x + q.y) * -0.211324865, t = z * 0.577350269;
    vec3 p = vec3(q + s + t, (q.x + q.y) * -0.577350269 + t);
    // Come nel Noise TOP: ogni armonica raddoppia la frequenza e pesa `rugosita`
    // volte la precedente. Con un numero decimale l'ultima entra in parte.
    float n = rumore(p), peso = 1.0;
    for (int k = 1; k <= 8; k++) {
      float quota = min(armoniche - float(k - 1), 1.0);
      if (quota <= 0.0) break;
      p = p * 2.0 + 17.3;
      peso *= rugosita;
      n += quota * peso * rumore(p);
    }
    float grigio = clamp(0.5 + ampiezza * n, 0.0, 1.0);
    // Grana da pellicola: sempre fine, sommata dopo tutto il resto
    vec2 g = gl_FragCoord.xy + seme;
    grigio += pellicola * (bianco(g) + bianco(g + 511.7) - 1.0);
    gl_FragColor = vec4(vec3(clamp(grigio, 0.0, 1.0)), 1.0);
  }
</script>
<script>
  const GRANA = %d, PERIODO_MIN = %f, PERIODO_MAX = %f, VELOCITA = %f;
  const c = document.getElementById('c'), gl = c.getContext('webgl');
  c.width = innerWidth;
  c.height = innerHeight;
  gl.viewport(0, 0, c.width, c.height);

  const prog = gl.createProgram();
  function compila(tipo, testo) {
    const sh = gl.createShader(tipo);
    gl.shaderSource(sh, testo);
    gl.compileShader(sh);
    gl.attachShader(prog, sh);
  }
  compila(gl.VERTEX_SHADER, 'attribute vec2 v; void main() { gl_Position = vec4(v, 0.0, 1.0); }');
  compila(gl.FRAGMENT_SHADER, document.getElementById('shader').textContent);
  gl.linkProgram(prog);
  gl.useProgram(prog);
  // Un solo triangolo che copre tutto lo schermo
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  const v = gl.getAttribLocation(prog, 'v');
  gl.enableVertexAttribArray(v);
  gl.vertexAttribPointer(v, 2, gl.FLOAT, false, 0, 0);
  const u = nome => gl.getUniformLocation(prog, nome);
  const uPeriodo = u('periodo'), uZ = u('z'), uSeme = u('seme');
  gl.uniform2f(u('centro'), c.width / 2, c.height / 2);
  gl.uniform1f(u('grana'), GRANA);
  gl.uniform1f(u('armoniche'), %f);
  gl.uniform1f(u('rugosita'), %f);
  gl.uniform1f(u('ampiezza'), %f);
  gl.uniform1f(u('pellicola'), %f);

  // Il periodo alterna bersagli stretti e larghi, in scala
  // logaritmica, passando dall'uno all'altro in 6-12 secondi.
  let largo = Math.random() < 0.5;
  function estrai() {
    largo = !largo;
    return Math.random() * 0.3 + (largo ? 0.7 : 0);
  }
  let da = estrai(), a = estrai(), k = 0, durata = 6 + Math.random() * 6;
  let periodo, z = Math.random() * 100, prima = performance.now();

  let scatto = -1;
  function disegna() {
    const ora = performance.now(), dt = Math.min((ora - prima) / 1000, 0.1);
    prima = ora;
    z += dt * VELOCITA;
    k += dt / durata;
    if (k >= 1) { da = a; a = estrai(); k = 0; durata = 6 + Math.random() * 6; }
    periodo = PERIODO_MIN * Math.pow(PERIODO_MAX / PERIODO_MIN, da + (a - da) * k * k * (3 - 2 * k));
    gl.uniform1f(uPeriodo, periodo);
    gl.uniform1f(uZ, z);
    // La grana cambia 24 volte al secondo, come al cinema
    if (Math.floor(ora * 0.024) !== scatto) {
      scatto = Math.floor(ora * 0.024);
      gl.uniform2f(uSeme, Math.floor(Math.random() * 1000), Math.floor(Math.random() * 1000));
    }
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }
  function ciclo() {
    disegna();
    requestAnimationFrame(ciclo);
  }
  ciclo();
</script>
]]

local function aggiorna_menu()
  local testo
  if sospeso then
    testo = '⏸'
  elseif in_pausa then
    testo = '👀'
  else
    testo = '👁 ' .. math.ceil(rimasti / 60) .. 'm'
  end
  M.menu:setTitle(testo)
end

local function inizia_lavoro()
  in_pausa = false
  rimasti = cfg.lavoro
  M.esc:disable()
  for _, s in ipairs(schermate) do s:delete() end
  schermate = {}
  aggiorna_menu()
end

local function inizia_pausa()
  if in_pausa then return end
  -- Prima di cambiare stato: se un valore non è valido la pausa non resta a metà
  local grana = math.max(1, math.floor(cfg.grana + 0.5))
  local html = HTML:format(math.ceil(cfg.pausa), grana, cfg.periodo_min, cfg.periodo_max,
    cfg.velocita, cfg.armoniche, cfg.rugosita, cfg.ampiezza, cfg.pellicola or 0)
  in_pausa = true
  sospeso = false
  rimasti = math.ceil(cfg.pausa)
  for _, schermo in ipairs(hs.screen.allScreens()) do
    local s = hs.webview.new(schermo:fullFrame())
    s:level(hs.canvas.windowLevels.screenSaver)
    s:behaviorAsLabels { 'canJoinAllSpaces', 'stationary', 'fullScreenAuxiliary' }
    s:html(html)
    s:show()
    table.insert(schermate, s)
  end
  M.esc:enable()
  aggiorna_menu()
end

local function secondo()
  if sospeso then return end
  rimasti = rimasti - 1
  if in_pausa then
    if rimasti <= 0 then return inizia_lavoro() end
    for _, s in ipairs(schermate) do
      s:evaluateJavaScript(("document.getElementById('n').textContent = %d"):format(rimasti))
    end
    return
  end
  if rimasti <= 0 then return inizia_pausa() end
  if rimasti == cfg.preavviso then
    hs.notify.new({
      title = 'Pausa schermo',
      informativeText = ('Fra %d secondi stacca gli occhi dallo schermo'):format(rimasti),
    }):send()
  end
  aggiorna_menu()
end

local function voci_menu()
  return {
    {
      title = sospeso and 'Riprendi' or 'Sospendi',
      disabled = in_pausa,
      fn = function()
        sospeso = not sospeso
        aggiorna_menu()
      end,
    },
    { title = 'Pausa adesso', disabled = in_pausa, fn = inizia_pausa },
    { title = 'Ricomincia il conteggio', disabled = in_pausa, fn = inizia_lavoro },
  }
end

function M.avvia(opzioni)
  cfg = opzioni
  -- I riferimenti stanno in M perché il garbage collector non li elimini.
  M.menu = hs.menubar.new()
  M.menu:setMenu(voci_menu)
  M.esc = hs.hotkey.new({}, 'escape', inizia_lavoro)
  inizia_lavoro()
  M.timer = hs.timer.doEvery(1, secondo)
end

return M
