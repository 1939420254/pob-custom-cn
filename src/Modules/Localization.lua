-- Path of Building
--
-- Module: Localization
-- Lightweight display-time translation support for PoeCharm CSV dictionaries.

local pairs = pairs
local ipairs = ipairs
local type = type
local io_open = io.open
local s_sub = string.sub
local s_gsub = string.gsub
local s_match = string.match

local localization = {
	lang = nil,
	dict = { },
	loaded = false,
}

local function parseCsvLine(line)
	local fields = { }
	local field = { }
	local inQuotes = false
	local i = 1
	while i <= #line do
		local ch = s_sub(line, i, i)
		if ch == '"' then
			if inQuotes and s_sub(line, i + 1, i + 1) == '"' then
				field[#field + 1] = '"'
				i = i + 1
			else
				inQuotes = not inQuotes
			end
		elseif ch == "," and not inQuotes then
			fields[#fields + 1] = table.concat(field)
			field = { }
		else
			field[#field + 1] = ch
		end
		i = i + 1
	end
	fields[#fields + 1] = table.concat(field)
	return fields
end

local function normaliseValue(value)
	if not value then
		return nil
	end
	value = s_gsub(value, "\r$", "")
	value = s_gsub(value, "\\n", "\n")
	return value
end

local function loadCsvFile(path, dict)
	local file = io_open(path, "r")
	if not file then
		return 0
	end
	local count = 0
	for line in file:lines() do
		if line ~= "" then
			local fields = parseCsvLine(line)
			local source = normaliseValue(fields[1])
			local translated = normaliseValue(fields[2])
			if source and translated and source ~= "" and translated ~= "" then
				dict[source] = translated
				count = count + 1
			end
		end
	end
	file:close()
	return count
end

local function loadDirectory(lang)
	local dict = { }
	local root = GetScriptPath() .. "/Localization/PoeCharm/" .. lang
	local handle = NewFileSearch(root .. "/*.csv")
	local files = 0
	local entries = 0
	while handle do
		local fileName = handle:GetFileName()
		files = files + 1
		entries = entries + loadCsvFile(root .. "/" .. fileName, dict)
		if not handle:NextFile() then
			break
		end
	end
	return dict, files, entries
end

local function splitLeadingColorCodes(text)
	local prefix = ""
	local rest = text
	while true do
		local code = s_match(rest, "^(%^x%x%x%x%x%x)")
		if code then
			prefix = prefix .. code
			rest = s_sub(rest, #code + 1)
		else
			code = s_match(rest, "^(%^.)")
			if code then
				prefix = prefix .. code
				rest = s_sub(rest, #code + 1)
			else
				break
			end
		end
	end
	return prefix, rest
end

function localization:Translate(text)
	if type(text) ~= "string" or text == "" then
		return text
	end
	local direct = self.dict[text]
	if direct then
		return direct
	end
	local prefix, rest = splitLeadingColorCodes(text)
	if prefix ~= "" then
		local translated = self.dict[rest]
		if translated then
			return prefix .. translated
		end
	end
	return text
end

function localization:Install(lang)
	if self.loaded then
		return
	end
	lang = lang or "translate_cn"
	self.lang = lang
	self.dict, self.fileCount, self.entryCount = loadDirectory(lang)
	self.loaded = true
	ConPrintf("Localization loaded: %s (%d files, %d entries)", lang, self.fileCount or 0, self.entryCount or 0)

	local originalDrawString = DrawString
	local originalDrawStringWidth = DrawStringWidth
	DrawString = function(x, y, align, height, font, text, ...)
		return originalDrawString(x, y, align, height, font, localization:Translate(text), ...)
	end
	DrawStringWidth = function(height, font, text, ...)
		return originalDrawStringWidth(height, font, localization:Translate(text), ...)
	end
end

return localization
