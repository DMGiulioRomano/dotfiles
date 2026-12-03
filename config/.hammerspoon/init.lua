-- Configurazione di Hammerspoon. Si ricarica da sola quando salvi un file .lua.

-- Senza icona nel Dock le finestre di Hammerspoon possono comparire anche
-- sopra le app a schermo intero.
hs.dockicon.hide()

-- Pausa dallo schermo. Tempi in secondi.
require('pausa').avvia {
  lavoro = 20 * 60,    -- intervallo fra una pausa e l'altra
  pausa = 60,          -- durata della pausa
  preavviso = 10,      -- quanto prima arriva la notifica
  fotogrammi = 5,      -- rumore: fotogrammi al secondo (alto = sfarfallio)
  pixel_min = 1,       -- lato dei quadratini, in punti, quando la grana è fine
  pixel_max = 80,      -- e quando è grossa (uguali = grandezza fissa)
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
