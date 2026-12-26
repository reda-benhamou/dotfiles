local monitors = {
	["eDP-1"] = "edp",
	["DP-1"] = "dp",
}

for monitor, prefix in pairs(monitors) do
	local path = os.getenv("HOME") .. "/.config/waybar/colors/" .. monitor .. ".css"

	local file = io.open(path, "r")

	if file then
		local css = file:read("*a")
		file:close()

		local color4 = css:match(prefix .. "%-color4%s+#(%x%x%x%x%x%x);")
		local color6 = css:match(prefix .. "%-color6%s+#(%x%x%x%x%x%x);")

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
