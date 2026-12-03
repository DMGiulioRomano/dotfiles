-- Configurazione di Hammerspoon. Dopo una modifica: menu di Hammerspoon → Reload Config.

-- Senza icona nel Dock le finestre di Hammerspoon possono comparire anche
-- sopra le app a schermo intero.
hs.dockicon.hide()

-- Pausa dallo schermo. Tempi in secondi.
require('pausa').avvia {
  lavoro = 20 * 60,    -- intervallo fra una pausa e l'altra
  pausa = 20,          -- durata della pausa
  preavviso = 10,      -- quanto prima arriva la notifica
  fotogrammi = 2.5,    -- rumore: fotogrammi al secondo (alto = sfarfallio)
  pixel = 8,           -- lato di ogni pixel, in punti
}
