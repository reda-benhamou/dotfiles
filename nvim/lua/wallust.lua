-- Dynamic Wallust theme for Neovim

-- Blend two hexadecimal colors
local function blend(first, second, amount)
	local function channel(index)
		local a = tonumber(first:sub(index, index + 1), 16)
		local b = tonumber(second:sub(index, index + 1), 16)

		return math.floor(a * (1 - amount) + b * amount + 0.5)
	end

	return string.format("#%02x%02x%02x", channel(2), channel(4), channel(6))
end

-- Monitor configuration
local monitors = {
	["eDP-1"] = "edp",
	["DP-1"] = "dp",
}

local window_address = nil
local last_monitor = "eDP-1"

-- Read JSON data from Hyprland
local function hyprctl(command)
	local output = vim.fn.system({
		"hyprctl",
		"-j",
		command,
	})

	if vim.v.shell_error ~= 0 then
		return nil
	end

	local ok, data = pcall(vim.json.decode, output)

	if ok then
		return data
	end
	return nil
end

-- Identify Neovim's terminal window
local function identify_window()
	local active = hyprctl("activewindow")

	if active and active.address then
		window_address = active.address
	end
end

-- Detect the monitor containing our window
local function get_monitor()
	if not window_address then
		identify_window()
	end

	local clients = hyprctl("clients")
	local displays = hyprctl("monitors")

	if not clients or not displays then
		return last_monitor
	end

	for _, client in ipairs(clients) do
		if client.address == window_address then
			for _, display in ipairs(displays) do
				if display.id == client.monitor and monitors[display.name] then
					last_monitor = display.name
					return last_monitor
				end
			end
		end
	end

	return last_monitor
end

-- Read the correct Wallust palette
local function get_colors()
	local monitor = get_monitor()
	local prefix = monitors[monitor]

	local path = vim.fn.expand("~/.config/waybar/colors/" .. monitor .. ".css")

	local file = io.open(path, "r")
	if not file then
		return nil
	end

	local css = file:read("*a")
	file:close()

	local colors = {}

	local pattern = prefix .. "%-([%w]+)%s+(#%x%x%x%x%x%x)"

	for name, hex in css:gmatch(pattern) do
		colors[name] = hex
	end

	if not colors.color7 or not colors.color5 then
		return nil
	end

	return colors
end

-- Generate balanced colors
local function generate_theme(colors)
	local accent = colors.color7

	return {
		bg = blend("#11131c", accent, 0.07),
		bg_dark = blend("#0c0e16", accent, 0.05),
		bg_bar = blend("#191b26", accent, 0.10),
		bg_highlight = blend("#202330", accent, 0.14),
		bg_visual = blend("#252836", accent, 0.25),

		accent = blend(accent, "#ffffff", 0.25),
		secondary = blend(colors.color5, "#ffffff", 0.55),

		fg = blend("#e2e4ef", accent, 0.08),
		muted = blend("#9a9daf", accent, 0.12),
		comment = blend("#9296aa", accent, 0.12),

		border = blend("#343747", accent, 0.30),
		black = "#11131b",
	}
end

local function apply_colors()
	local colors = get_colors()
	if not colors then
		return
	end

	local c = generate_theme(colors)
	local hl = vim.api.nvim_set_hl

	-- Dashboard
	hl(0, "WallustBackground", {
		bg = c.bg,
		fg = c.fg,
	})

	hl(0, "WallustHeader", {
		fg = c.accent,
		bold = true,
	})

	hl(0, "WallustButtons", {
		fg = c.fg,
	})

	hl(0, "WallustShortcut", {
		fg = c.secondary,
		italic = true,
	})

	hl(0, "WallustSelection", {
		bg = c.bg_highlight,
	})

	-- Editor
	hl(0, "Normal", {
		bg = c.bg,
		fg = c.fg,
	})

	hl(0, "NormalNC", {
		bg = c.bg,
		fg = c.fg,
	})

	hl(0, "EndOfBuffer", {
		bg = c.bg,
		fg = c.bg,
	})

	hl(0, "SignColumn", {
		bg = c.bg,
	})

	hl(0, "LineNr", {
		fg = c.muted,
	})

	hl(0, "CursorLineNr", {
		fg = c.accent,
		bold = true,
	})

	hl(0, "CursorLine", {
		bg = c.bg_highlight,
	})

	hl(0, "Visual", {
		bg = c.bg_visual,
	})

	hl(0, "Comment", {
		fg = c.comment,
		italic = true,
	})

	hl(0, "WinSeparator", {
		fg = c.border,
		bg = c.bg,
	})

	-- Floating windows
	hl(0, "NormalFloat", {
		bg = c.bg_dark,
		fg = c.fg,
	})

	hl(0, "FloatBorder", {
		fg = c.accent,
		bg = c.bg_dark,
	})

	-- File explorer
	hl(0, "NvimTreeNormal", {
		bg = c.bg_dark,
		fg = c.fg,
	})

	hl(0, "NvimTreeNormalNC", {
		bg = c.bg_dark,
		fg = c.fg,
	})

	hl(0, "NvimTreeFolderName", {
		fg = c.secondary,
	})

	hl(0, "NvimTreeFolderIcon", {
		fg = c.accent,
	})

	hl(0, "NvimTreeCursorLine", {
		bg = c.bg_highlight,
	})

	-- Folder arrows
	hl(0, "NvimTreeFolderArrowClosed", {
		fg = c.secondary,
	})

	hl(0, "NvimTreeFolderArrowOpen", {
		fg = c.accent,
	})

	-- Empty folders
	hl(0, "NvimTreeEmptyFolderName", {
		fg = c.muted,
	})

	hl(0, "NvimTreeOpenedFolderName", {
		fg = c.accent,
		bold = true,
	})

	-- Root directory
	hl(0, "NvimTreeRootFolder", {
		fg = c.accent,
		bold = true,
	})

	-- Line numbers
	hl(0, "NvimTreeLineNr", {
		fg = c.muted,
		bg = c.bg_dark,
	})

	hl(0, "NvimTreeCursorLineNr", {
		fg = c.accent,
		bg = c.bg_highlight,
		bold = true,
	})

	-- Vertical separator
	hl(0, "NvimTreeWinSeparator", {
		fg = c.border,
		bg = c.bg_dark,
	})

	-- Indentation lines
	hl(0, "NvimTreeIndentMarker", {
		fg = c.border,
	})

	-- Cursor
	hl(0, "Cursor", {
		fg = c.bg,
		bg = c.accent,
	})

	hl(0, "lCursor", {
		fg = c.bg,
		bg = c.accent,
	})

	-- Relative line numbers
	hl(0, "LineNrAbove", {
		fg = c.muted,
	})

	hl(0, "LineNrBelow", {
		fg = c.muted,
	})

	hl(0, "NvimTreeLineNrAbove", {
		fg = c.muted,
		bg = c.bg_dark,
	})

	hl(0, "NvimTreeLineNrBelow", {
		fg = c.muted,
		bg = c.bg_dark,
	})

	-- Command line
	hl(0, "MsgArea", {
		fg = c.fg,
		bg = c.bg,
	})

	hl(0, "MsgSeparator", {
		fg = c.border,
		bg = c.bg,
	})

	hl(0, "ModeMsg", {
		fg = c.accent,
		bg = c.bg,
	})

	-- Status bar separators
	hl(0, "StatusLine", {
		fg = c.fg,
		bg = c.bg_bar,
	})

	hl(0, "StatusLineNC", {
		fg = c.muted,
		bg = c.bg_bar,
	})

	hl(0, "NvimTreeStatusLine", {
		fg = c.fg,
		bg = c.bg_bar,
	})

	hl(0, "NvimTreeStatusLineNC", {
		fg = c.muted,
		bg = c.bg_bar,
	})

	-- Cursor shape and highlight
	vim.opt.guicursor = "n-v-c:block-Cursor,i:ver25-Cursor,r:hor20-Cursor"

	-- Telescope
	hl(0, "TelescopeNormal", {
		bg = c.bg_dark,
		fg = c.fg,
	})

	hl(0, "TelescopeBorder", {
		fg = c.border,
		bg = c.bg_dark,
	})

	hl(0, "TelescopeSelection", {
		bg = c.bg_highlight,
		fg = c.accent,
	})

	hl(0, "TelescopeMatching", {
		fg = c.accent,
		bold = true,
	})

	-- Bufferline
	hl(0, "BufferLineFill", {
		bg = c.bg_dark,
	})

	hl(0, "BufferLineBackground", {
		bg = c.bg_dark,
		fg = c.muted,
	})

	hl(0, "BufferLineBufferSelected", {
		bg = c.bg_bar,
		fg = c.accent,
		bold = true,
		italic = true,
	})

	hl(0, "BufferLineBufferVisible", {
		bg = c.bg_dark,
		fg = c.fg,
	})

	hl(0, "BufferLineIndicatorSelected", {
		fg = c.accent,
		bg = c.bg_bar,
	})

	hl(0, "BufferLineCloseButtonSelected", {
		fg = c.secondary,
		bg = c.bg_bar,
	})

	hl(0, "BufferLineCloseButton", {
		fg = c.muted,
		bg = c.bg_dark,
	})

	hl(0, "BufferLineSeparator", {
		fg = c.bg_dark,
		bg = c.bg_dark,
	})

	hl(0, "BufferLineSeparatorSelected", {
		fg = c.bg_dark,
		bg = c.bg_bar,
	})

	hl(0, "BufferLineDevIconDefaultSelected", {
		fg = c.accent,
		bg = c.bg_bar,
	})

	hl(0, "BufferLineDevIconDefault", {
		fg = c.muted,
		bg = c.bg_dark,
	})

	hl(0, "BufferLineDevIconDefaultInactive", {
		fg = c.muted,
		bg = c.bg_dark,
	})

	-- Lualine
	local lualine = package.loaded["lualine"]

	if lualine then
		local config = lualine.get_config()

		local function mode(accent)
			return {
				a = {
					bg = accent,
					fg = c.black,
					gui = "bold",
				},
				b = {
					bg = c.bg_highlight,
					fg = c.fg,
				},
				c = {
					bg = c.bg_bar,
					fg = c.fg,
				},
				z = {
					bg = c.secondary,
					fg = c.black,
					gui = "bold",
				},
			}
		end

		config.options.theme = {
			normal = mode(c.accent),
			insert = mode("#9eceb0"),
			visual = mode("#c4a7e7"),
			command = mode("#e0c58f"),
			replace = mode("#f28fad"),
			inactive = mode(c.muted),
		}

		lualine.setup(config)
	end
end

-- Automatic theme refresh
local group = vim.api.nvim_create_augroup("WallustDashboard", { clear = true })

identify_window()
apply_colors()

vim.api.nvim_create_autocmd({
	"VimEnter",
	"FocusGained",
	"ColorScheme",
	"VimResized",
}, {
	group = group,
	callback = function(event)
		vim.schedule(function()
			if event.event == "FocusGained" then
				identify_window()
			end

			apply_colors()
		end)
	end,
})

-- Manual monitor detection for testing
vim.api.nvim_create_user_command("WallustMonitor", function()
	print("Current monitor: " .. get_monitor())
end, { force = true })

-- Dashboard appearance
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = "alpha",
	callback = function()
		local win = vim.api.nvim_get_current_win()
		local original = vim.wo[win].winhighlight
		local original_fill = vim.wo[win].fillchars

		vim.wo[win].winhighlight = "Normal:WallustBackground,"
			.. "NormalNC:WallustBackground,"
			.. "CursorLine:WallustSelection"

		vim.opt_local.fillchars:append({ eob = " " })
		vim.opt_local.cursorline = true

		vim.api.nvim_create_autocmd("BufWinLeave", {
			group = group,
			buffer = 0,
			once = true,
			callback = function()
				if vim.api.nvim_win_is_valid(win) then
					vim.wo[win].winhighlight = original
					vim.wo[win].fillchars = original_fill
				end
			end,
		})
	end,
})
