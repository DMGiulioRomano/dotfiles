local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Le tue impostazioni esistenti (font, colori, ecc.)
config.font = wezterm.font('JetBrains Mono')
config.font_size = 15.0

-- tasto option sinistro invia il carattere composto ~
config.send_composed_key_when_left_alt_is_pressed = true

-- disabilita 'dead key' per evitare che tilde richieda secondo tasto
config.use_dead_keys = false
-- anche Option destro compone i caratteri
config.send_composed_key_when_right_alt_is_pressed = true

-- Finestra
config.window_padding = { left = 12, right = 12, top = 8, bottom = 8 }
config.initial_cols = 220
config.initial_rows = 50

-- Tab bar a riquadri (necessaria per le tab a freccia di format-tab-title)
config.use_fancy_tab_bar = false
config.tab_max_width = 60

-- Niente campanella, scrollback ampio
config.audible_bell = 'Disabled'
config.visual_bell = { fade_in_duration_ms = 0, fade_out_duration_ms = 0 }
config.scrollback_lines = 10000

-- Link cliccabili: URL, link markdown [testo](url) e percorsi assoluti
local hyperlink_rules = wezterm.default_hyperlink_rules()
table.insert(hyperlink_rules, 1, {
  -- markdown [testo](https://...) -> solo l'URL
  regex = [=[\[[^\]]*\]\((https?://[^\s)]+)\)]=],
  format = '$1',
  highlight = 1,
})
-- Percorso Unix con 2+ barre, assoluto o relativo -> scheme openpath (vedi open-uri)
table.insert(hyperlink_rules, {
  regex = [[[\w.~-]*/(?:[\w.~-]+/)+[\w.~-]*]],
  format = 'openpath:$0',
})
-- File .md anche con una sola barra o nessuna (README.md, docs/nota.md)
table.insert(hyperlink_rules, {
  regex = [[[\w.~/-]+\.md\b]],
  format = 'openpath:$0',
})
config.hyperlink_rules = hyperlink_rules

-- Definizione delle scorciatoie personalizzate
config.keys = {
  -- Aumenta la dimensione del font con Cmd + Shift + = (cioè Cmd + +)
  {
    key = '+',
    mods = 'SUPER',
    action = wezterm.action.IncreaseFontSize,
  },
  -- Diminuisce la dimensione del font con Cmd + -
  {
    key = '-',
    mods = 'SUPER',
    action = wezterm.action.DecreaseFontSize,
  },
  -- Ripristina la dimensione del font con Cmd + 0
  {
    key = '0',
    mods = 'SUPER',
    action = wezterm.action.ResetFontSize,
  },
  -- Option + 9 → backtick (`), assente nel layout Italian - Pro
  {
    key = '9',
    mods = 'OPT',
    action = wezterm.action.SendString '`',
  },
  -- Option + Freccia Sinistra → Alt+b (indietro di una parola)
  {
    key = 'LeftArrow',
    mods = 'OPT',
    action = wezterm.action.SendKey { mods = 'ALT', key = 'b' },
  },
  -- Option + Freccia Destra → Alt+f (avanti di una parola)
  {
    key = 'RightArrow',
    mods = 'OPT',
    action = wezterm.action.SendKey { mods = 'ALT', key = 'f' },
  },
  -- Cmd + Freccia Sinistra → Ctrl+A (inizio riga)
  {
    key = 'LeftArrow',
    mods = 'SUPER',
    action = wezterm.action.SendKey { mods = 'CTRL', key = 'a' },
  },
  -- Cmd + Freccia Destra → Ctrl+E (fine riga)
  {
    key = 'RightArrow',
    mods = 'SUPER',
    action = wezterm.action.SendKey { mods = 'CTRL', key = 'e' },
  },
  -- Cmd + Freccia Su → Pagina su (scorre la chat di Claude Code)
  {
    key = 'UpArrow',
    mods = 'SUPER',
    action = wezterm.action.SendKey { key = 'PageUp' },
  },
  -- Cmd + Freccia Giù → Pagina giù
  {
    key = 'DownArrow',
    mods = 'SUPER',
    action = wezterm.action.SendKey { key = 'PageDown' },
  },
  -- Finestre e tab
  { key = 'n', mods = 'SUPER', action = wezterm.action.SpawnWindow },
  { key = 't', mods = 'SUPER', action = wezterm.action.SpawnTab 'CurrentPaneDomain' },
  { key = 'w', mods = 'SUPER', action = wezterm.action.CloseCurrentTab { confirm = true } },
  -- Split (i default usano ^, scomodo sulla tastiera italiana)
  { key = 'd', mods = 'SUPER', action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = 'd', mods = 'SUPER|SHIFT', action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' } },
  -- Chiude solo il pane attivo (Cmd+W chiude tutta la tab)
  { key = 'w', mods = 'SUPER|SHIFT', action = wezterm.action.CloseCurrentPane { confirm = true } },
  -- Navigazione tra pane
  { key = 'LeftArrow', mods = 'ALT|SHIFT', action = wezterm.action.ActivatePaneDirection 'Left' },
  { key = 'RightArrow', mods = 'ALT|SHIFT', action = wezterm.action.ActivatePaneDirection 'Right' },
  { key = 'UpArrow', mods = 'ALT|SHIFT', action = wezterm.action.ActivatePaneDirection 'Up' },
  { key = 'DownArrow', mods = 'ALT|SHIFT', action = wezterm.action.ActivatePaneDirection 'Down' },
}

-- Cmd + click apre il link sotto il cursore nel browser.
-- Le varianti con mouse_reporting = true servono quando il programma in
-- esecuzione (es. Claude Code) cattura il mouse: senza, il click non arriva
-- a WezTerm. Il binding su Down con Nop evita che il click venga inoltrato.
config.mouse_bindings = {
  -- Click semplice: copia la selezione, non apre link
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'NONE',
    action = wezterm.action.CompleteSelection 'ClipboardAndPrimarySelection',
  },
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'SUPER',
    action = wezterm.action.OpenLinkAtMouseCursor,
  },
  {
    event = { Down = { streak = 1, button = 'Left' } },
    mods = 'SUPER',
    action = wezterm.action.Nop,
  },
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'SUPER',
    mouse_reporting = true,
    action = wezterm.action.OpenLinkAtMouseCursor,
  },
  {
    event = { Down = { streak = 1, button = 'Left' } },
    mods = 'SUPER',
    mouse_reporting = true,
    action = wezterm.action.Nop,
  },
}

-- Tema in funzione della modalità di sistema (chiara/scura).
-- WezTerm ricarica la config da solo quando la modalità cambia.
local function tema_per_aspetto()
  if wezterm.gui and not wezterm.gui.get_appearance():find('Dark') then
    return 'Catppuccin Latte'
  end
  return 'Catppuccin Mocha'
end

config.color_scheme = tema_per_aspetto()

-- WezTerm non avvisa i programmi quando cambia tema (DEC mode 2031, issue
-- wezterm #6454), quindi Claude Code terrebbe link e accenti con i colori
-- vecchi. Al ricaricamento della config gli mandiamo noi la notifica:
-- 1 = scuro, 2 = chiaro. Solo ai pane con Claude: altrove sarebbe testo spurio.
wezterm.on('window-config-reloaded', function(window)
  local mux_window = window:mux_window()
  if not mux_window then return end
  local modo = window:get_appearance():find('Dark') and '1' or '2'
  for _, tab in ipairs(mux_window:tabs()) do
    for _, pane in ipairs(tab:panes()) do
      if (pane:get_foreground_process_name() or ''):find('claude') then
        pane:send_text('\x1b[?997;' .. modo .. 'n')
      end
    end
  end
end)

-- Tab nella barra del titolo, alla stessa altezza dei pulsanti della finestra
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'

-- Barra del titolo e tab dello stesso colore di sfondo del tema
local tema = wezterm.color.get_builtin_schemes()[config.color_scheme]
config.window_frame = {
  active_titlebar_bg = tema.background,
  inactive_titlebar_bg = tema.background,
}
config.colors = {
  tab_bar = {
    inactive_tab_edge = tema.background,
    active_tab = { bg_color = tema.ansi[5], fg_color = tema.foreground },
    inactive_tab = { bg_color = tema.background, fg_color = tema.foreground },
    inactive_tab_hover = { bg_color = tema.ansi[5], fg_color = tema.foreground },
    new_tab = { bg_color = tema.background, fg_color = tema.foreground },
    new_tab_hover = { bg_color = tema.ansi[5], fg_color = tema.foreground },
  },
}

-- Nel tema chiaro il testo di Catppuccin Latte è grigio (#4c4f69): lo voglio nero
if config.color_scheme == 'Catppuccin Latte' then
  config.colors.foreground = '#000000'
end

local function esiste(path)
  local f = io.open(path, 'r')
  if f then f:close() end
  return f ~= nil
end

-- Percorso assoluto di un link: ~ e' la home; i relativi si cercano nella
-- cartella del pane e poi in quelle superiori. nil se non esiste.
local function risolvi_percorso(path, pane)
  path = path:gsub('(%w)%.+$', '%1') -- punto di fine frase
  if path:match('^~/') then path = os.getenv('HOME') .. path:sub(2) end
  if path:match('^/') then return esiste(path) and path or nil end
  local cwd = pane:get_current_working_dir()
  local dir = cwd and (cwd.file_path or ''):gsub('/+$', '') or ''
  while dir ~= '' do
    if esiste(dir .. '/' .. path) then return dir .. '/' .. path end
    dir = dir:match('^(.*)/[^/]*$') or ''
  end
  return nil
end

-- true se il file sta in un vault registrato in Obsidian (fuori dai vault
-- Obsidian non apre nulla)
local function in_vault_obsidian(path)
  local f = io.open(os.getenv('HOME') .. '/Library/Application Support/obsidian/obsidian.json', 'r')
  if not f then return false end
  local ok, dati = pcall(wezterm.json_parse, f:read('*a'))
  f:close()
  for _, vault in pairs(ok and dati.vaults or {}) do
    local radice = vault.path .. '/'
    if path:sub(1, #radice) == radice then return true end
  end
  return false
end

-- Cmd+click: cartella -> nuova tab li'; .md in un vault -> Obsidian; altro
-- file di testo -> nuova tab con nvim; file binario -> app predefinita;
-- URL -> browser predefinito
wezterm.on('open-uri', function(window, pane, uri)
  if uri:match('^openpath:') then
    local link = uri:gsub('^openpath:', '')
    local path = risolvi_percorso(link, pane)
    if not path then
      window:toast_notification('WezTerm', 'File non trovato: ' .. link, nil, 4000)
      return false
    end
    local last = path:match('([^/]+)/?$') or ''
    local is_file = not path:match('/$') and last:match('%.')
    if is_file then
      -- ponytail: deny-list di estensioni non editabili, da allungare se ne serve un'altra
      local binary_exts = {
        pdf=true, sv=true,
        mp3=true, wav=true, aif=true, aiff=true, flac=true, ogg=true, m4a=true, caf=true,
        mp4=true, mov=true, mkv=true, avi=true, m4v=true, webm=true,
        jpg=true, jpeg=true, png=true, gif=true, bmp=true, tiff=true, tif=true, webp=true, ico=true, heic=true,
        zip=true, gz=true, tar=true, dmg=true, pkg=true, app=true,
      }
      local ext = path:match('%.([^.]+)$')
      if ext and binary_exts[ext:lower()] then
        wezterm.open_with('file://' .. path)
      elseif ext == 'md' and in_vault_obsidian(path) then
        local codificato = path:gsub('[^%w/._~-]', function(c)
          return string.format('%%%02X', c:byte())
        end)
        wezterm.open_with('obsidian://open?path=' .. codificato)
      else
        local dir = path:match('^(.*)/[^/]*$') or '.'
        window:perform_action(
          -- shell di login: dal Dock WezTerm non ha nel PATH MacPorts/Homebrew
          wezterm.action.SpawnCommandInNewTab {
            cwd = dir,
            args = { os.getenv('SHELL') or '/bin/zsh', '-lc', 'exec nvim "$0"', path },
          },
          pane
        )
      end
    else
      window:perform_action(
        wezterm.action.SpawnCommandInNewTab { cwd = path:gsub('/$', '') },
        pane
      )
    end
    return false
  end
  wezterm.open_with(uri)
  return false
end)

-- A destra: cartella del pane attivo e ora
wezterm.on('update-status', function(window, _)
  window:set_left_status('')
  local pane = window:active_pane()
  local uri = pane and pane:get_current_working_dir()
  local path = uri and (uri.file_path or '') or ''
  path = path:gsub('^' .. os.getenv('HOME'), '~'):gsub('/$', '')
  window:set_right_status(wezterm.format({
    { Background = { Color = tema.background } }, { Foreground = { Color = tema.brights[1] } },
    { Text = '  ' .. path .. '   ' .. wezterm.strftime('%H:%M') .. '  ' },
  }))
end)

-- Titolo delle tab: riquadro a freccia con "cartella  processo", colori dal tema
wezterm.on('format-tab-title', function(tab)
  local pane = tab.active_pane
  local tab_bg = tab.is_active and tema.ansi[5] or tema.brights[1]
  local tab_fg = tab.is_active and tema.background or tema.foreground

  local uri = pane.current_working_dir
  local folder = uri and ((uri.file_path or ''):match('([^/]+)/*$') or '') or ''
  local proc = (pane.foreground_process_name or ''):match('([^/]+)$') or ''
  if proc:find('claude') then proc = 'Claude Code' end
  local label = folder ~= '' and (folder .. '  ' .. proc) or proc

  return wezterm.format({
    { Background = { Color = tema.background } }, { Foreground = { Color = tab_bg } },
    { Text = '\u{e0b2}' },
    { Background = { Color = tab_bg } }, { Foreground = { Color = tab_fg } },
    { Text = ' ' .. label .. ' ' },
    { Background = { Color = tema.background } }, { Foreground = { Color = tab_bg } },
    { Text = '\u{e0b0}' },
  })
end)

return config
