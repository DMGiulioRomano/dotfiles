-- Ogni `lavoro` secondi copre tutti gli schermi con pixel casuali bianchi e
-- neri per `pausa` secondi. Il conteggio non dipende da mouse e tastiera:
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
<script>
  const c = document.getElementById('c'), g = c.getContext('2d');
  // Il lato dei quadratini scivola verso un bersaglio casuale, che cambia ogni
  // 2-5 secondi e alterna grana fine e grossa (le due metà, in scala logaritmica,
  // dell'intervallo MIN-MAX).
  const MIN = %d, MAX = %d;
  let grossa = Math.random() < 0.5;
  function estrai() {
    grossa = !grossa;
    return MIN * Math.pow(MAX / MIN, (Math.random() + (grossa ? 1 : 0)) / 2);
  }
  let lato = estrai(), bersaglio = estrai(), cambio = 0;
  function disegna() {
    if (Date.now() >= cambio) {
      bersaglio = estrai();
      cambio = Date.now() + 2000 + Math.random() * 3000;
    }
    lato *= Math.pow(bersaglio / lato, 0.2);
    const l = Math.round(lato);
    c.width = Math.ceil(innerWidth / l);
    c.height = Math.ceil(innerHeight / l);
    c.style.width = c.width * l + 'px';
    c.style.height = c.height * l + 'px';
    const img = g.createImageData(c.width, c.height);
    const px = new Uint32Array(img.data.buffer);
    for (let i = 0; i < px.length; i++) px[i] = Math.random() < 0.5 ? 0xff000000 : 0xffffffff;
    g.putImageData(img, 0, 0);
  }
  disegna();
  setInterval(disegna, 1000 / %f);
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
  in_pausa = true
  sospeso = false
  rimasti = cfg.pausa
  local html = HTML:format(cfg.pausa, cfg.pixel_min, cfg.pixel_max, cfg.fotogrammi)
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
