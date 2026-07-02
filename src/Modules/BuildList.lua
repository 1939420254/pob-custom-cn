-- Path of Building
--
-- Module: Build List
-- Displays the list of builds.
--
local pairs = pairs
local ipairs = ipairs
local t_insert = table.insert
local m_max = math.max
local m_min = math.min
local s_format = string.format

local buildListHelpers = LoadModule("Modules/BuildListHelpers")
local buildSortDropList = buildListHelpers.buildSortDropList

local listMode = new("ControlHost")

local function getWorkspaceWidth()
	return m_min(m_max(main.screenW - 96, 760), 1180)
end

local function getWorkspaceLeft()
	return -getWorkspaceWidth() / 2
end

local function drawRect(x, y, width, height, color)
	SetDrawColor(color[1], color[2], color[3], color[4])
	DrawImage(nil, x, y, width, height)
end

local function countEntries(list)
	local builds = 0
	local folders = 0
	for _, entry in ipairs(list) do
		if entry.folderName then
			folders = folders + 1
		else
			builds = builds + 1
		end
	end
	return builds, folders
end

function listMode:DrawWorkspace()
	local width = getWorkspaceWidth()
	local left = (main.screenW - width) / 2
	local headerY = 24
	local listY = 176
	local listH = main.screenH - listY - 32
	local builds, folders = countEntries(self.list)
	local selected = self.controls.buildList and self.controls.buildList.selValue

	drawRect(0, 0, main.screenW, main.screenH, {0.025, 0.029, 0.037, 0.94})
	drawRect(left, headerY, width, 136, {0.055, 0.065, 0.08, 0.96})
	drawRect(left, headerY, 4, 136, {0.16, 0.48, 0.76, 1})
	drawRect(left + 18, headerY + 92, width - 36, 1, {0.22, 0.27, 0.32, 1})
	drawRect(left, listY, width, listH, {0.035, 0.041, 0.052, 0.96})
	drawRect(left, listY, width, 1, {0.22, 0.27, 0.32, 1})
	drawRect(left, listY + listH - 1, width, 1, {0.12, 0.15, 0.18, 1})

	SetDrawColor(1, 1, 1)
	DrawString(left + 24, headerY + 16, "LEFT", 24, "VAR BOLD", "^7Build Library")
	DrawString(left + 24, headerY + 46, "LEFT", 14, "VAR", "^xAAB4C0Fast access to local builds, folders, and imports.")
	DrawString(left + 24, headerY + 70, "LEFT", 12, "VAR", s_format("^x7E8B99%d builds  /  %d folders", builds, folders))

	local summaryX = left + width - 360
	drawRect(summaryX, headerY + 16, 330, 68, {0.075, 0.089, 0.11, 1})
	drawRect(summaryX, headerY + 16, 330, 1, {0.16, 0.48, 0.76, 1})
	if selected then
		local name = selected.folderName or selected.buildName or "Selected"
		DrawString(summaryX + 14, headerY + 26, "LEFT", 14, "VAR", "^x7E8B99Selected")
		DrawString(summaryX + 14, headerY + 46, "LEFT", 18, "VAR BOLD", "^7" .. name)
		if selected.buildName then
			DrawString(summaryX + 14, headerY + 68, "LEFT", 12, "VAR", s_format("^xAAB4C0Level %d %s", selected.level or 1, (selected.ascendClassName ~= "None" and selected.ascendClassName) or selected.className or "Unknown"))
		else
			DrawString(summaryX + 14, headerY + 68, "LEFT", 12, "VAR", "^xAAB4C0Folder")
		end
	else
		DrawString(summaryX + 14, headerY + 32, "LEFT", 18, "VAR BOLD", "^7No build selected")
		DrawString(summaryX + 14, headerY + 58, "LEFT", 12, "VAR", "^xAAB4C0Choose a build to preview details.")
	end
end

function listMode:Init(selBuildName, subPath)
	if self.initialised then
		self.subPath = subPath or self.subPath
		self.controls.buildList.controls.path:SetSubPath(self.subPath)
		self.controls.buildList:SelByFileName(selBuildName and selBuildName..".xml")
		--if main.showPublicBuilds then
		if false then
			self.controls.ExtBuildList = self:getPublicBuilds()
		else
			self.controls.ExtBuildList = nil
		end
		self:BuildList()
		self:SelectControl(self.controls.buildList)
		return
	end

	self.anchor = new("Control", nil, {0, 4, 0, 0})
	self.anchor.x = function()
		return main.screenW / 2
	end

	self.subPath = subPath or ""
	self.list = { }

	self.controls.new = new("ButtonControl", {"TOP",self.anchor,"TOP"}, {-259, 0, 88, 22}, "New Build", function()
		main:SetMode("BUILD", false, "Unnamed build")
	end)
	self.controls.new.x = getWorkspaceLeft
	self.controls.new.y = 100
	self.controls.newFolder = new("ButtonControl", {"LEFT",self.controls.new,"RIGHT"}, {8, 0, 104, 22}, "New Folder", function()
		self.controls.buildList:NewFolder()
	end)
	self.controls.open = new("ButtonControl", {"LEFT",self.controls.newFolder,"RIGHT"}, {8, 0, 72, 22}, "Open", function()
		self.controls.buildList:LoadBuild(self.controls.buildList.selValue)
	end)
	self.controls.open.enabled = function() return self.controls.buildList.selValue ~= nil end
	self.controls.copy = new("ButtonControl", {"LEFT",self.controls.open,"RIGHT"}, {8, 0, 72, 22}, "Copy", function()
		self.controls.buildList:RenameBuild(self.controls.buildList.selValue, true)
	end)
	self.controls.copy.enabled = function() return self.controls.buildList.selValue ~= nil end
	self.controls.rename = new("ButtonControl", {"LEFT",self.controls.copy,"RIGHT"}, {8, 0, 80, 22}, "Rename", function()
		self.controls.buildList:RenameBuild(self.controls.buildList.selValue)
	end)
	self.controls.rename.enabled = function() return self.controls.buildList.selValue ~= nil end
	self.controls.delete = new("ButtonControl", {"LEFT",self.controls.rename,"RIGHT"}, {8, 0, 72, 22}, "Delete", function()
		self.controls.buildList:DeleteBuild(self.controls.buildList.selValue)
	end)
	self.controls.delete.enabled = function() return self.controls.buildList.selValue ~= nil end
	self.controls.sort = new("DropDownControl", {"TOP",self.anchor,"TOP"}, {0, 128, 190, 22}, buildSortDropList, function(index, value)
		main.buildSortMode = value.sortMode
		self:SortList()
	end)
	self.controls.sort.x = function()
		return getWorkspaceWidth() / 2 - 190
	end
	self.controls.sort:SelByValue(main.buildSortMode, "sortMode")
	self.controls.buildList = new("BuildListControl", {"TOP",self.anchor,"TOP"}, {0, 176, 900, 0}, self)
	self.controls.buildList.height = function()
		return main.screenH - 208
	end
	local buildListWidth = function ()
		--if main.showPublicBuilds then
		if false then
			return math.min((main.screenW / 2), 900)
		else
			return getWorkspaceWidth()
		end
	end
	local buildListOffset = function ()
		--if main.showPublicBuilds then
		if false then
			local offset = math.min(450, main.screenW / 4)
			return offset - 450
		else
			return 0
		end
	end

	self.controls.buildList.width = buildListWidth
	self.controls.buildList.x = buildListOffset

	--if main.showPublicBuilds then
	if false then
		self.controls.ExtBuildList = self:getPublicBuilds()
	end

	self.controls.searchText = new("EditControl", {"TOP",self.anchor,"TOP"}, {0, 128, 640, 22}, self.filterBuildList, "Search builds", "%c%(%)", 100, function(buf)
		main.filterBuildList = buf
		self:BuildList()
	end, nil, nil, true)
	self.controls.searchText.width = function()
		return getWorkspaceWidth() - 210
	end
	self.controls.searchText.x = function()
		return getWorkspaceLeft()
	end

	self:BuildList()
	self.controls.buildList:SelByFileName(selBuildName and selBuildName..".xml")
	self:SelectControl(self.controls.buildList)

	self.initialised = true
end

function listMode:getPublicBuilds()
	local buildProviders = {
		{
			name = "PoB Archives",
			impl = new("PoBArchivesProvider", "builds")
		}
	}
	local extBuildList = new("ExtBuildListControl", {"LEFT",self.controls.buildList,"RIGHT"}, {25, 0, main.screenW * 1 / 4 - 50, 0}, buildProviders)
	extBuildList:Init("PoB Archives")
	extBuildList.height = function()
		return main.screenH - 80
	end
	extBuildList.width = function ()
		return math.max((main.screenW / 4 - 50), 400)
	end
	return extBuildList
end
function listMode:Shutdown()
end

function listMode:GetArgs()
	return self.controls.buildList.selValue and self.controls.buildList.selValue.buildName or false, self.subPath
end

function listMode:OnFrame(inputEvents)
	for id, event in ipairs(inputEvents) do
		if event.type == "KeyDown" then
			if event.key == "v" and IsKeyDown("CTRL") then
				if self.controls.buildList.copyBuild then
					local build = self.controls.buildList.copyBuild
					if build.subPath ~= self.subPath then
						if build.folderName then
							main:CopyFolder(build.folderName, main.buildPath..build.subPath, main.buildPath..self.subPath)
						else
							copyFile(build.fullFileName, self:GetDestName(self.subPath, build.fileName))
						end
						self:BuildList()
					else
						self.controls.buildList:RenameBuild(build, true)
					end
					self.controls.buildList.copyBuild = nil
				elseif self.controls.buildList.cutBuild then
					local build = self.controls.buildList.cutBuild
					if build.subPath ~= self.subPath then
						if build.folderName then
							main:MoveFolder(build.folderName, main.buildPath..build.subPath, main.buildPath..self.subPath)
						else
							os.rename(build.fullFileName, self:GetDestName(self.subPath, build.fileName))
						end
						self:BuildList()
					end
					self.controls.buildList.cutBuild = nil
				end
			elseif event.key == "n" and IsKeyDown("CTRL") then
				main:SetMode("BUILD", false, "Unnamed build")
			elseif event.key == "MOUSE4" then
				self.controls.buildList.controls.path:Undo()
			elseif event.key == "MOUSE5" then
				self.controls.buildList.controls.path:Redo()
			end
		end
	end
	self:ProcessControlsInput(inputEvents, main.viewPort)

	main:DrawBackground(main.viewPort)
	self:DrawWorkspace()

	self:DrawControls(main.viewPort)
end

function listMode:GetDestName(subPath, fileName)
	local i = 2
	local destName = fileName
	while true do
		local test = io.open(destName, "r")
		if test then
			destName = fileName .. "[" .. i .. "]"
			i = i + 1
		else
			break
		end
	end
	return main.buildPath..subPath..destName
end

function listMode:BuildList()
	wipeTable(self.list)
	local scanned = buildListHelpers.ScanFolder(self.subPath, main.filterBuildList or "")
	for _, entry in ipairs(scanned) do
		t_insert(self.list, entry)
	end
	self:SortList()
end

function listMode:SortList()
	local oldSelFileName = self.controls.buildList.selValue and self.controls.buildList.selValue.fileName
	buildListHelpers.SortList(self.list, main.buildSortMode)
	if oldSelFileName then
		self.controls.buildList:SelByFileName(oldSelFileName)
	end
end

return listMode
