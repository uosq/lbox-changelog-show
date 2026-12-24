--- made by navet

local changelog_link = "https://lmaobox.net/changelog"

-- amount of most recent logs to show
local amount = 2

local font = draw.CreateFont("Arial", 12, 1000, FONTFLAG_GAUSSIANBLUR | FONTFLAG_ANTIALIAS)

-- padding around text inside window
local padding_x, padding_y = 15, 15
-- spacing between entries
local spacing = 8

local function TextShadow(x, y, text)
	draw.Color(46, 52, 64, 255)
	draw.Text(x + 1, y + 1, text)
	draw.Color(236, 239, 244, 255)
	draw.Text(x, y, text)
end

local function parse_changelog(html, limit)
	limit = limit or 3
	local entries = {}

	-- match pairs of <dt>...</dt> followed by <dd>...</dd>
	-- have i said how much i hate pattern matching?
	for dt, dd in html:gmatch("<dt[^>]*>(.-)</dt>%s*<dd[^>]*>(.-)</dd>") do
		local items = {}

		for li in dd:gmatch("<li[^>]*>(.-)</li>") do
			local cleaned = (li)
			if cleaned ~= "" then
				table.insert(items, cleaned)
			end
		end

		-- i tried
		if #items == 0 then
			local fallback = (dd)
			if fallback ~= "" then
				table.insert(items, fallback)
			end
		end

		table.insert(entries, {date = ((dt)), items = items,})

		if #entries >= limit then
			break
		end
	end

	return entries
end

local changelog_content = http.Get(changelog_link)
local changelog = parse_changelog(changelog_content, amount)

callbacks.Register("Draw", "changelog_window", function ()
	draw.SetFont(font)

	local sw, sh = draw.GetScreenSize()
	local count = math.min(amount, #changelog)

	-- measure text total needed for window size
	local content_width, content_height = 0, 0
	if count == 0 then
		local fallback = "No changelog entries available"
		local tw, th = draw.GetTextSize(fallback)
		content_width = tw
		content_height = th
	else
		for i = 1, count do
			local entry = changelog[i]
			local title = entry.date or ""
			local tw, th = draw.GetTextSize(title)
			content_width = math.max(content_width, tw)
			content_height = content_height + th + spacing

			for _, line in ipairs(entry.items) do
				tw, th = draw.GetTextSize(line)
				content_width = math.max(content_width, tw)
				content_height = content_height + th + spacing
			end
			content_height = content_height + spacing
		end
	end

	-- final window dimensions
	local win_w = content_width + padding_x * 2
	local win_h = content_height + padding_y * 2
	local win_x = (sw - win_w) // 2
	local win_y = (sh - win_h) // 2

	-- background window
	draw.Color(30, 30, 30, 253)
	draw.FilledRect(win_x, win_y, win_x + win_w, win_y + win_h)

	-- borders
	draw.Color(136, 192, 208, 255)
	draw.FilledRect(win_x, win_y - 21, win_x + win_w, win_y + 2) -- top
	draw.FilledRect(win_x, win_y + win_h - 2, win_x + win_w, win_y + win_h) -- bottom
	draw.FilledRect(win_x, win_y, win_x + 2, win_y + win_h) -- left
	draw.FilledRect(win_x + win_w - 2, win_y, win_x + win_w, win_y + win_h) -- right

	local mx, my = table.unpack(input.GetMousePos())

	-- close button
	local btnw, btnh = 15, 15
	local btnx, btny = win_x + win_w - btnw - 5, win_y - 21 + ((21 - btnh) // 2)

	draw.Color(191, 97, 106, 255)
	draw.FilledRect(btnx, btny, btnx + btnw, btny + btnh)

	local tw, th = draw.GetTextSize("x")
	draw.Color(255, 255, 255, 255)
	draw.Text(btnx + (btnw // 2) - (tw // 2), btny + (btnh // 2) - (th // 2), "x")

	if mx >= btnx and mx <= btnx + btnw and my >= btny and my <= btny + btnh then
		if input.IsButtonDown(E_ButtonCode.MOUSE_LEFT) then
			callbacks.Unregister("Draw", "changelog_window")
		end
	end

	-- draw log content
	local y = win_y + padding_y
	if count == 0 then
		local fallback = "No changelog entries available"
		tw, th = draw.GetTextSize(fallback)
		TextShadow(win_x + (win_w - tw) // 2, y, fallback)
		return
	end

	for i = 1, count do
		local entry = changelog[i]
		local title = entry.date or ""
		tw, th = draw.GetTextSize(title)
		local tx = win_x + (win_w - tw) // 2
		draw.Color(235, 203, 139, 255)
		draw.Text(tx, y, title)
		y = y + th + spacing

		for _, line in ipairs(entry.items) do
			tw, th = draw.GetTextSize(line)
			tx = win_x + (win_w - tw) // 2
			TextShadow(tx, y, line)
			y = y + th + spacing
		end

		y = y + spacing
	end
end)