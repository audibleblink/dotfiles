rex.bind("shift+enter", "pane.send_key", { key = "ctrl+j" })
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>b", "pane.move_to_new_tab")
rex.bind("ctrl+a>ctrl+l", "pane.send_key", { key = "ctrl+l" })

-- tmux `bind a last-window`; needs: rex do --all ~/.config/rex/last_window.lua
rex.action({
	name = "last_window",
	title = "Last Window",
	run = function(ctx, args)
		local sid = ctx.session_id or os.getenv("REX_SESSION")
		local f = io.open(os.getenv("HOME") .. "/.local/state/rex/last_window_" .. sid:gsub("[^%w%-_]", "_"), "r")
		if not f then
			return
		end
		local prev = f:read("*l")
		f:close()
		if prev and prev ~= "" then
			rex.session.focus_window({ window_id = prev })
		end
	end,
})
rex.bind("ctrl+a>a", "last_window")

-- vim-tmux-navigator style pane focus
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })

-- tmux copy-mode substitute: snapshot scrollback into a pager window (q to close)
rex.action{
  name  = "scrollback_pager",
  title = "Scrollback in Pager",
  run   = function(ctx, args)
    local term = "com.superlogical.terminal"
    local r = rex.block.call(term, "format", { format = "text", trim = true, unwrap = true })
    if not r or not r.content then return end
    local path = os.getenv("HOME") .. "/.local/state/rex/scrollback.txt"
    local f = io.open(path, "w")
    if not f then return end
    f:write(r.content); f:close()
    local w = rex.session.new_window{
      window_label = "scrollback",
      focus = true,
      layout = rex.layout.block{ flavor = term .. ".shell" },
    }
    local id = w and w.block_ids and w.block_ids[1]
    if not id then return end
    if w.window_id then
      rex.session.focus_window{ window_id = w.window_id }
      -- the app keeps its own tab selection, so also switch its tab (1-based position)
      local v = rex.session.view{}
      for i, win in ipairs(v and v.windows or {}) do
        if win.window_id == w.window_id then
          -- wait so the app has the new tab before the queued switch runs
          rex.exec({ "sleep", "0.4" })
          rex.client.queue("client.tab.goto", { index = i })
        end
      end
    end
    rex.block.call(term, "write", { block_id = id, data =
      "(command -v nvim >/dev/null && nvim -R +'normal G' " .. path .. " || less +G " .. path .. "); exit\n" })
  end,
}
rex.bind("ctrl+a>[", "scrollback_pager")
