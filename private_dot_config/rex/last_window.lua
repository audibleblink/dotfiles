-- Run with: rex do --all ~/.config/rex/last_window.lua
-- Remembers the previous window per session so ctrl+a>a can jump back to it.
local dir = os.getenv("HOME") .. "/.local/state/rex/"
local function path(sid) return dir .. "last_window_" .. sid:gsub("[^%w%-_]", "_") end

rex.on("active_window_changed", function(ctx, ev)
  local new = ev.window_id or (ev.payload and ev.payload.window_id)
  if not new then return end
  local f = io.open(path(ctx.session_id), "r")
  local prev, cur
  if f then prev = f:read("*l"); cur = f:read("*l"); f:close() end
  if cur == new then return end
  f = io.open(path(ctx.session_id), "w")
  if f then f:write((cur or ""), "\n", new, "\n"); f:close() end
end)
