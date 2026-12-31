-- Dynamic per-monitor border colours

local directory = os.getenv("HOME") .. "/.config/waybar/colors/"

-- Discover generated monitor palettes
local handle = io.popen('find "$HOME/.config/waybar/colors" -maxdepth 1 -type f -name "*.css" -printf "%f\\n"')

if not handle then
	return
end

for filename in handle:lines() do
	local monitor = filename:match("^([%w_%-]+)%.css$")

	if monitor then
		local file = io.open(directory .. filename, "r")

		if file then
			local css = file:read("*a")
			file:close()

			-- Extract colours independently of monitor prefix
			local color4 = css:match("%-color4%s+#(%x%x%x%x%x%x);")

			local color6 = css:match("%-color6%s+#(%x%x%x%x%x%x);")

			if color4 and color6 then
				hl.window_rule({
					match = {
						workspace = "m[" .. monitor .. "]",
						focus = true,
					},
					border_color = {
						colors = {
							"rgba(" .. color4 .. "ee)",
							"rgba(" .. color6 .. "ee)",
						},
						angle = 45,
					},
				})
			end
		end
	end
end

handle:close()
