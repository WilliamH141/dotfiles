local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Font
config.font = wezterm.font('JetBrains Mono')
config.font_size = 13.0

-- Window
config.window_padding = { left = 12, right = 12, top = 12, bottom = 12 }
config.window_decorations = "RESIZE"

-- Tabs
config.hide_tab_bar_if_only_one_tab = false

-- Colors
config.color_scheme = 'Tokyo Night'

-- Pane focus: dim inactive panes (tweak brightness/saturation; 1.0 = no dimming)
config.inactive_pane_hsb = { saturation = 0.7, brightness = 0.5 }

-- Line between split panes: subtle dark grey; active-pane cursor: bright cyan
config.colors = {
  split = '#3b4261',
  cursor_bg = '#7dcfff',
  cursor_fg = '#1a1b26',
  cursor_border = '#7dcfff',
}

-- Check often so the previous-pane tracking (Ctrl+Tab) doesn't miss quick hops
config.status_update_interval = 200

-- Never flash or beep on terminal bells
config.audible_bell = 'Disabled'
config.visual_bell = { fade_in_duration_ms = 0, fade_out_duration_ms = 0 }

-- Claude Code alerts: tab colour while a tab needs attention (orange on dark)
local alert_bg = '#ff9e64'
local alert_fg = '#1a1b26'

-- Keybindings (Mac-style pane shortcuts, no leader key)
-- Avoids Alt+letter/number/minus/equal, which AeroSpace uses.
local act = wezterm.action

-- Remember the current and previous pane of each tab, so Ctrl+Tab can flip back
wezterm.GLOBAL.pane_cur = wezterm.GLOBAL.pane_cur or {}
wezterm.GLOBAL.pane_prev = wezterm.GLOBAL.pane_prev or {}
local function track_pane(tab, active_id)
  local k = tostring(tab:tab_id())
  local cur = wezterm.GLOBAL.pane_cur[k]
  if cur ~= active_id then
    wezterm.GLOBAL.pane_prev[k] = cur
    wezterm.GLOBAL.pane_cur[k] = active_id
  end
end

config.keys = {
  -- Cmd+D: split into left/right panes (new pane on the right, same directory)
  { key = 'd', mods = 'CMD', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },

  -- Cmd+Shift+D: split into top/bottom panes (new pane below, same directory)
  { key = 'd', mods = 'CMD|SHIFT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },

  -- Cmd+[: go to the previous pane
  { key = '[', mods = 'CMD', action = act.ActivatePaneDirection 'Prev' },

  -- Cmd+]: go to the next pane
  { key = ']', mods = 'CMD', action = act.ActivatePaneDirection 'Next' },

  -- Cmd+Shift+S: swap this pane with another (press the letter shown on a pane)
  { key = 's', mods = 'CMD|SHIFT', action = act.PaneSelect { mode = 'SwapWithActive' } },

  -- Cmd+Shift+Enter: zoom the current pane to full size, or back to normal
  { key = 'Enter', mods = 'CMD|SHIFT', action = act.TogglePaneZoomState },

  -- Ctrl+Tab: jump back to the pane I was in before (in this tab); again flips back
  { key = 'Tab', mods = 'CTRL', action = wezterm.action_callback(function(window, pane)
      local tab = window:active_tab()
      track_pane(tab, pane:pane_id())
      local prev = wezterm.GLOBAL.pane_prev[tostring(tab:tab_id())]
      if not prev then return end
      for _, p in ipairs(tab:panes()) do
        if p:pane_id() == prev then
          p:activate()
          track_pane(tab, prev)
          return
        end
      end
    end) },

  -- Ctrl+backtick: jump back to the previously used tab
  { key = '`', mods = 'CTRL', action = act.ActivateLastTab },

  -- Cmd+Shift+R: rename the current tab (empty name = back to the folder name)
  { key = 'r', mods = 'CMD|SHIFT', action = act.PromptInputLine {
      description = 'Rename tab (empty = default):',
      action = wezterm.action_callback(function(window, pane, line)
        if line ~= nil then window:active_tab():set_title(line) end
      end),
    } },

  -- Cmd+W: close the current pane straight away, without asking
  { key = 'w', mods = 'CMD', action = act.CloseCurrentPane { confirm = false } },
}

-- Ctrl+1 to Ctrl+8: go to that tab (added to the same config.keys list)
for i = 1, 8 do
  table.insert(config.keys, { key = tostring(i), mods = 'CTRL', action = act.ActivateTab(i - 1) })
end

-- Ctrl+9: go to the last tab, like a browser
table.insert(config.keys, { key = '9', mods = 'CTRL', action = act.ActivateTab(-1) })

-- Claude Code alerts --------------------------------------------------------
-- The Claude Code hooks (~/.claude/hooks/wezterm-notify.sh) set the user
-- variable "claude_status" ("done:<time>" or "input:<time>") in the pane.
wezterm.GLOBAL.claude_alert_tabs = wezterm.GLOBAL.claude_alert_tabs or {}

local function any_window_focused()
  for _, w in ipairs(wezterm.gui.gui_windows()) do
    if w:is_focused() then return true end
  end
  return false
end

wezterm.on('user-var-changed', function(window, pane, name, value)
  if name ~= 'claude_status' then return end
  local kind = value:match('^(%a+)')
  local tab = pane:tab()
  local tab_id = tab:tab_id()
  local focused = any_window_focused()

  local on_active_tab = focused and tab:window():window_id() == window:window_id()
    and window:active_tab():tab_id() == tab_id

  -- Colour the tab unless I'm already looking at it
  if not on_active_tab then
    wezterm.GLOBAL.claude_alert_tabs[tostring(tab_id)] = true
  end

  -- macOS notification only when WezTerm isn't the focused app
  if not focused then
    local cwd = pane:get_current_working_dir()
    local folder = cwd and cwd.file_path and cwd.file_path:match('([^/]+)/?$') or pane:get_title()
    local what = (kind == 'input') and 'needs your input' or 'finished'
    window:toast_notification('Claude Code ' .. what, folder, nil, 5000)
  end
end)

-- Reset the tab colour once I'm on that tab with WezTerm focused
wezterm.on('update-status', function(window, pane)
  track_pane(window:active_tab(), pane:pane_id())
  if not window:is_focused() then return end
  local alerts = wezterm.GLOBAL.claude_alert_tabs
  alerts[tostring(window:active_tab():tab_id())] = nil
end)

-- Tab titles: "<number>: <name>", where name is the tab's own name if set,
-- otherwise the current folder. Long names are cut with an ellipsis.
local max_title = 16
wezterm.on('format-tab-title', function(tab)
  local name = tab.tab_title
  if not name or #name == 0 then
    local cwd = tab.active_pane.current_working_dir
    local path = cwd and cwd.file_path
    name = path and (path:match('([^/]+)/?$') or '/') or tab.active_pane.title
  end
  if wezterm.column_width(name) > max_title then
    name = wezterm.truncate_right(name, max_title - 1) .. '…'
  end
  local title = ' ' .. (tab.tab_index + 1) .. ': ' .. name .. ' '

  if wezterm.GLOBAL.claude_alert_tabs[tostring(tab.tab_id)] then
    return {
      { Background = { Color = alert_bg } },
      { Foreground = { Color = alert_fg } },
      { Text = title },
    }
  end
  return title
end)

return config
