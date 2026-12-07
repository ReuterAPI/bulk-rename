--!strict
-- Builds the plugin widget and returns the handles the main script needs.
-- Kept separate so the plugin logic reads as logic instead of forty lines of
-- GUI property soup.

local UiBuilder = {}

export type Handles = {
	prefix: TextBox,
	suffix: TextBox,
	find: TextBox,
	replace: TextBox,
	startAt: TextBox,
	padding: TextBox,
	separator: TextBox,
	numbering: TextButton,
	apply: TextButton,
	reset: TextButton,
	status: TextLabel,
	preview: TextLabel,
}

export type Api = {
	onApply: ((() -> ()) -> ()),
	onReset: ((() -> ()) -> ()),
	setStatus: ((text: string, isError: boolean) -> ()),
	setPreview: ((text: string) -> ()),
}

local PADDING = 8

local function label(parent: Instance, text: string, order: number): TextLabel
	local instance = Instance.new("TextLabel")
	instance.Text = text
	instance.Size = UDim2.new(1, 0, 0, 16)
	instance.LayoutOrder = order
	instance.Font = Enum.Font.GothamMedium
	instance.TextSize = 12
	instance.TextColor3 = Color3.fromRGB(190, 196, 210)
	instance.BackgroundTransparency = 1
	instance.TextXAlignment = Enum.TextXAlignment.Left
	instance.Parent = parent
	return instance
end

local function field(parent: Instance, placeholder: string, order: number): TextBox
	local instance = Instance.new("TextBox")
	instance.PlaceholderText = placeholder
	instance.Size = UDim2.new(1, 0, 0, 26)
	instance.LayoutOrder = order
	instance.Font = Enum.Font.Gotham
	instance.TextSize = 13
	instance.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
	instance.TextColor3 = Color3.fromRGB(235, 238, 245)
	instance.PlaceholderColor3 = Color3.fromRGB(120, 126, 140)
	instance.BorderSizePixel = 0
	instance.ClearTextOnFocus = false
	instance.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = instance

	return instance
end

local function button(parent: Instance, text: string, order: number, accent: boolean): TextButton
	local instance = Instance.new("TextButton")
	instance.Text = text
	instance.Size = UDim2.new(1, 0, 0, 30)
	instance.LayoutOrder = order
	instance.Font = Enum.Font.GothamBold
	instance.TextSize = 13
	instance.BackgroundColor3 = if accent
		then Color3.fromRGB(47, 107, 255)
		else Color3.fromRGB(45, 50, 62)
	instance.TextColor3 = Color3.fromRGB(255, 255, 255)
	instance.BorderSizePixel = 0
	instance.AutoButtonColor = true
	instance.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = instance

	return instance
end

function UiBuilder.build(widget: DockWidgetPluginGui): (Handles, Api)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundColor3 = Color3.fromRGB(18, 21, 28)
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.CanvasSize = UDim2.new(0, 0, 0, 520)
	scroll.Parent = widget

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, PADDING)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, PADDING)
	pad.PaddingLeft = UDim.new(0, PADDING)
	pad.PaddingRight = UDim.new(0, PADDING)
	pad.Parent = scroll

	label(scroll, "PREFIX", 1)
	local prefix = field(scroll, "e.g. Prop_", 2)

	label(scroll, "SUFFIX", 3)
	local suffix = field(scroll, "e.g. _v2", 4)

	label(scroll, "FIND", 5)
	local find = field(scroll, "text to replace", 6)

	label(scroll, "REPLACE WITH", 7)
	local replace = field(scroll, "replacement", 8)

	label(scroll, "NUMBERING", 9)
	local numbering = button(scroll, "Sequence: OFF", 10, false)
	numbering.Size = UDim2.new(1, 0, 0, 28)

	label(scroll, "START AT", 11)
	local startAt = field(scroll, "1", 12)

	label(scroll, "ZERO PADDING", 13)
	local padding = field(scroll, "0", 14)

	label(scroll, "SEPARATOR", 15)
	local separator = field(scroll, "_", 16)

	local preview = Instance.new("TextLabel")
	preview.Size = UDim2.new(1, 0, 0, 34)
	preview.LayoutOrder = 17
	preview.Font = Enum.Font.Code
	preview.TextSize = 12
	preview.TextColor3 = Color3.fromRGB(140, 190, 255)
	preview.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
	preview.TextWrapped = true
	preview.Text = "—"
	preview.Parent = scroll

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, 0, 0, 18)
	status.LayoutOrder = 18
	status.Font = Enum.Font.Gotham
	status.TextSize = 11
	status.TextColor3 = Color3.fromRGB(130, 136, 150)
	status.BackgroundTransparency = 1
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Text = ""
	status.Parent = scroll

	local apply = button(scroll, "Rename selection", 19, true)
	local reset = button(scroll, "Strip prefixes and suffixes", 20, false)

	local handlers = {
		apply = nil :: (() -> ())?,
		reset = nil :: (() -> ())?,
	}

	local handles: Handles = {
		prefix = prefix,
		suffix = suffix,
		find = find,
		replace = replace,
		startAt = startAt,
		padding = padding,
		separator = separator,
		numbering = numbering,
		apply = apply,
		reset = reset,
		status = status,
		preview = preview,
	}

	local numberingOn = false
	numbering.Activated:Connect(function()
		numberingOn = not numberingOn
		numbering.Text = if numberingOn then "Sequence: ON" else "Sequence: OFF"
		numbering.BackgroundColor3 = if numberingOn
			then Color3.fromRGB(47, 107, 255)
			else Color3.fromRGB(45, 50, 62)
	end)

	apply.Activated:Connect(function()
		if handlers.apply then
			handlers.apply()
		end
	end)

	reset.Activated:Connect(function()
		if handlers.reset then
			handlers.reset()
		end
	end)

	local api: Api = {
		onApply = function(handler)
			handlers.apply = handler
		end,
		onReset = function(handler)
			handlers.reset = handler
		end,
		setStatus = function(text, isError)
			status.Text = text
			status.TextColor3 = if isError
				then Color3.fromRGB(255, 120, 120)
				else Color3.fromRGB(130, 200, 150)
		end,
		setPreview = function(text)
			preview.Text = text
		end,
	}

	numbering.Activated:Connect(function()
		handles.numbering:SetAttribute("On", numberingOn)
	end)

	return handles, api
end

return UiBuilder
