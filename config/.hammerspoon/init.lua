-- Configurazione di Hammerspoon. Si ricarica da sola quando salvi un file .lua.

-- Senza icona nel Dock le finestre di Hammerspoon possono comparire anche
-- sopra le app a schermo intero.
hs.dockicon.hide()

-- Pausa dallo schermo. Tempi in secondi.
require('pausa').avvia {
  lavoro = 10 * 60,    -- intervallo fra una pausa e l'altra
  pausa = 60,          -- durata della pausa
  preavviso = 10,      -- quanto prima arriva la notifica

  -- Rumore: fra parentesi il parametro equivalente del Noise TOP di TouchDesigner
  periodo_min = 500,     -- larghezza delle onde, in punti, quando sono fitte (Period)
  periodo_max = 400,   -- e quando sono larghe (uguali = larghezza fissa)
  velocita = 0.04,      -- quanto in fretta si trasformano, 0 = ferme (Translate Z)
  armoniche = 1,       -- strati di dettaglio sopra le onde, da 0 a 8 (Harmonics)
  rugosita = 1,      -- peso di quel dettaglio, da 0 a 1 (Roughness)
  ampiezza = 1.8,      -- contrasto (Amplitude)
  grana = 1,           -- lato dei quadratini, in punti, 1 = liscio (Resolution)
  pellicola = 0.08,     -- grana fine tipo pellicola sopra le onde, 0 = assente
}

-- Ricaricamento automatico. I file in ~/.hammerspoon sono symlink (stow):
-- va osservata la cartella vera, dove avvengono i salvataggi.
local cartella = hs.fs.pathToAbsolute(hs.configdir .. '/init.lua'):match('^(.*)/')

local function ricarica()
  for _, nome in ipairs { 'init.lua', 'pausa.lua' } do
    local ok, errore = loadfile(cartella .. '/' .. nome)
    if not ok then
      -- Con un errore di sintassi resta attiva la configurazione precedente
      hs.notify.new({ title = 'Hammerspoon: config non ricaricata', informativeText = errore }):send()
      return
    end
  end
  hs.reload()
end

-- Globali perché il garbage collector non li elimini. Il ritardo raggruppa gli
-- eventi ravvicinati che un editor genera con un solo salvataggio.
ricarica_ritardata = hs.timer.delayed.new(0.5, ricarica)
osservatore = hs.pathwatcher.new(cartella, function(percorsi)
  for _, p in ipairs(percorsi) do
    if p:match('%.lua$') then return ricarica_ritardata:start() end
  end
end):start()
