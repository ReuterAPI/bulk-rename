--!strict
-- BulkRename: rename, prefix, suffix and sequence every selected instance at once.
--
-- The Studio rename dialog handles one instance. Renaming 60 parts by hand is where
-- an afternoon goes, so this exists. It only touches .Name - never properties,
-- never children - so there is nothing it can break beyond a name.

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")
local StudioService = game:GetService("StudioService")

local Builder = require(script.Ui.Builder)

local toolbar = plugin:CreateToolbar("Bulk Rename")
local button = toolbar:CreateButton(
	"Rename",
	"Rename every selected instance at once",
	"rbxasset://textures/AnimationEditor/icon_rename.png"
)

local widgetInfo = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 320, 260, 280, 220)
-- selene: allow(deprecated)
-- CreateDockWidgetPluginGui is still the only way to make a dockable panel;
-- the alternative is a floating ScreenGui that the user can lose behind the viewport.
local widget = plugin:CreateDockWidgetPluginGui("BulkRename", widgetInfo)
widget.Title = "Bulk Rename"

local ui, api = Builder.build(widget)

button.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

-- Everything that changes a name goes through here, so undo records one step
-- instead of sixty.
-- Literal replace. string.gsub treats the needle as a Lua pattern, so a user typing
-- "(" into the find box would raise an error mid-rename. This does what the label says.
local function replaceLiteral(text: string, needle: string, replacement: string): string
	if needle == "" then
		return text
	end
	local out = text
	local start = 1
	while true do
		local first, last = string.find(out, needle, start, true)
		if not first then
			break
		end
		out = string.sub(out, 1, first - 1) .. replacement .. string.sub(out, last + 1)
		start = first + #replacement
	end
	return out
end

local function stripPrefix(text: string, prefix: string): string
	if prefix == "" or string.sub(text, 1, #prefix) ~= prefix then
		return text
	end
	return string.sub(text, #prefix + 1)
end

local function stripSuffix(text: string, suffix: string): string
	if suffix == "" then
		return text
	end
	if string.sub(text, -#suffix) ~= suffix then
		return text
	end
	return string.sub(text, 1, #text - #suffix)
end
local function applyToSelection(transform: (Instance, number) -> string)
	local selection = Selection:Get()
	if #selection == 0 then
		api.setStatus("Nothing selected.", true)
		return
	end

	local recording = ChangeHistoryService:TryBeginRecording("Bulk Rename")
	local renamed = 0
	for index, instance in ipairs(selection) do
		local ok, result = pcall(transform, instance, index)
		if ok and type(result) == "string" and result ~= "" and result ~= instance.Name then
			instance.Name = result
			renamed += 1
		end
	end
	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end

	api.setStatus(("Renamed %d instance%s."):format(renamed, if renamed == 1 then "" else "s"), false)
end

local function buildName(base: string, index: number): string
	local prefix = ui.prefix.Text
	local suffix = ui.suffix.Text
	local numbered = ui.numbering:GetAttribute("On") == true
	local start = tonumber(ui.startAt.Text) or 1
	local pad = math.clamp(tonumber(ui.padding.Text) or 0, 0, 4)
	local separator = ui.separator.Text

	local middle = base
	if ui.find.Text ~= "" then
		middle = replaceLiteral(base, ui.find.Text, ui.replace.Text)
	end

	local number = ""
	if numbered then
		local value = tostring(math.floor(start) + index - 1)
		number = string.rep("0", math.max(0, pad - #value)) .. value
		if separator ~= "" then
			number = separator .. number
		end
	end

	return prefix .. middle .. number .. suffix
end

api.onApply(function()
	applyToSelection(function(instance, index)
		return buildName(instance.Name, index)
	end)
end)

api.onReset(function()
	applyToSelection(function(instance)
		-- Strip what this plugin would have added, back to the base name.
		local name = instance.Name
		name = stripPrefix(name, ui.prefix.Text)
		name = stripSuffix(name, ui.suffix.Text)
		return name
	end)
end)

-- Live preview: the reader should see the result before committing to sixty renames.
local function refreshPreview()
	local selection = Selection:Get()
	if #selection == 0 then
		api.setPreview("-")
		return
	end
	local first = buildName(selection[1].Name, 1)
	local last = buildName(selection[#selection].Name, #selection)
	api.setPreview(if #selection == 1 then first else (first .. "  …  " .. last))
end

for _, element in ipairs({ ui.prefix, ui.suffix, ui.find, ui.replace, ui.startAt, ui.padding, ui.separator }) do
	if element:IsA("TextBox") then
		element:GetPropertyChangedSignal("Text"):Connect(refreshPreview)
	end
end
ui.numbering:GetAttributeChangedSignal("On"):Connect(refreshPreview)
Selection.SelectionChanged:Connect(refreshPreview)

refreshPreview()
print(("[BulkRename] loaded, Studio %s"):format(StudioService.StudioVersion))
