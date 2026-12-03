
local stage = "เริ่มรัน"
local finished = false

local function showProblem(message)
	warn("[AnimeValkyrie] " .. message)
	pcall(function()
		local gotHui, hui = pcall(function()
			return gethui()
		end)
		local parent = gotHui and hui or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		local old = parent:FindFirstChild("AnimeValkyrieProblem")
		if old then
			old:Destroy()
		end
		local screen = Instance.new("ScreenGui")
		screen.Name = "AnimeValkyrieProblem"
		screen.ResetOnSpawn = false
		screen.DisplayOrder = 999999
		local box = Instance.new("TextButton")
		box.Size = UDim2.fromScale(0.7, 0.6)
		box.Position = UDim2.fromScale(0.15, 0.2)
		box.BackgroundColor3 = Color3.new(0, 0, 0)
		box.TextColor3 = Color3.new(1, 1, 1)
		box.Font = Enum.Font.Code
		box.TextSize = 14
		box.TextWrapped = true
		box.Text = message .. "\n\n(แตะเพื่อปิด)"
		box.Activated:Connect(function()
			screen:Destroy()
		end)
		box.Parent = screen
		screen.Parent = parent
	end)
end


local ICONS = {
	swords = 81872698913435,
	castle = 119275077187784,
	sparkles = 138635884129147,
	coins = 116510979641930,
	gift = 109855212076373,
	pin = 84279202219901,
	settings = 80758916183665,
	search = 121018724060431,
	sidebar = 97419752870313,
	back = 73780377692148,
	forward = 92473583511724,
	updown = 131833120209646,
	check = 93898873302694,
	activity = 94212016861936,
	target = 87563802520297,
	shield = 110987169760162,
}

local COLORS = {
	window = Color3.fromHex("#1d1d1f"),
	side = Color3.fromHex("#262628"),
	card = Color3.fromHex("#272729"),
	control = Color3.fromHex("#3a3a3c"),
	line = Color3.fromHex("#37373a"),
	text = Color3.fromHex("#f2f2f7"),
	sub = Color3.fromHex("#8e8e93"),
	accent = Color3.fromHex("#ff375f"),
	green = Color3.fromHex("#30d158"),
	red = Color3.fromHex("#ff453a"),
	white = Color3.new(1, 1, 1),
}

local function make(class, properties, parent)
	local item = Instance.new(class)
	for key, value in pairs(properties) do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function rounded(item, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, item)
	return item
end

local function face(weight)
	return Font.new("rbxasset://fonts/families/BuilderSans.json", weight or Enum.FontWeight.SemiBold)
end

local function textLabel(parent, properties)
	local label = make("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = face(),
		TextSize = 20,
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
	}, nil)
	for key, value in pairs(properties) do
		label[key] = value
	end
	label.Parent = parent
	return label
end

local function icon(parent, name, size, color, position)
	return make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = "rbxassetid://" .. ICONS[name],
		ImageColor3 = color or COLORS.white,
		Size = UDim2.fromOffset(size, size),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position or UDim2.fromScale(0.5, 0.5),
	}, parent)
end

local function plainButton(parent, properties)
	local button = make("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 1 }, nil)
	for key, value in pairs(properties) do
		button[key] = value
	end
	button.Parent = parent
	return button
end

local function resolve(source)
	if type(source) == "function" then
		return source()
	end
	return source
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function createUI(options)
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local WIDTH, HEIGHT, SIDE, HEADER = 860, 570, 236, 64
	local MIN_WIDTH, MIN_HEIGHT = 720, 440

	local ui = { Alive = true }
	local binds, connections, pages, history, future = {}, {}, {}, {}, {}
	local current, popup = nil, nil
	local width, height = WIDTH, HEIGHT

	local function connect(signal, handler)
		local connection = signal:Connect(handler)
		table.insert(connections, connection)
		return connection
	end

	local function bind(apply)
		table.insert(binds, apply)
		apply()
	end

	local function tween(item, goal, seconds)
		TweenService:Create(item, TweenInfo.new(seconds or 0.16, Enum.EasingStyle.Quad), goal):Play()
	end

	local screen = make("ScreenGui", {
		Name = "AnimeValkyrieHub",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999990,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, nil)


	local window = rounded(make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
		BackgroundColor3 = COLORS.window,
		BorderSizePixel = 0,
		Active = true,
	}, screen), 14)
	make("UIStroke", { Color = Color3.fromHex("#48484a"), Thickness = 1 }, window)
	local scale = make("UIScale", {}, window)

	local function fit()
		local view = workspace.CurrentCamera.ViewportSize
		if view.X < 200 or view.Y < 200 then
			return
		end
		scale.Scale = math.min(1, (view.X - 24) / WIDTH, (view.Y - 24) / HEIGHT)
	end
	fit()
	connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit)

	local side = rounded(make("Frame", { Size = UDim2.new(0, SIDE, 1, 0), BackgroundColor3 = COLORS.side, BorderSizePixel = 0 }, window), 14)
	local sideEdge = make("Frame", { Position = UDim2.new(1, -14, 0, 0), Size = UDim2.new(0, 14, 1, 0), BackgroundColor3 = COLORS.side, BorderSizePixel = 0 }, side)
	make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = COLORS.line, BorderSizePixel = 0 }, sideEdge)

	local main = make("Frame", { Position = UDim2.fromOffset(SIDE, 0), Size = UDim2.new(1, -SIDE, 1, 0), BackgroundTransparency = 1 }, window)

	local function closePopup()
		if popup then
			popup:Destroy()
			popup = nil
		end
	end


	local function draggable(handle, target)
		local from, origin, held, moved = nil, nil, nil, false
		connect(handle.InputBegan, function(input)
			if isPress(input) then
				held, from, origin, moved = input, input.Position, target.Position, false
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if not held then
				return
			end
			local same = input == held or (held.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
			if same then
				local delta = input.Position - from
				if moved or delta.Magnitude > 8 then
					moved = true
					closePopup()
					target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
				end
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if held and isPress(input) then
				held = nil
			end
		end)
		return function()
			return moved
		end
	end


	local pill = rounded(plainButton(screen, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(250, 42),
		BackgroundColor3 = COLORS.side,
		BackgroundTransparency = 0,
		Visible = false,
	}), 21)
	make("UIStroke", { Color = COLORS.accent, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pill)
	icon(pill, "swords", 18, COLORS.accent, UDim2.new(0, 22, 0.5, 0))
	textLabel(pill, { Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -50, 1, 0), Text = options.title, FontFace = face(), TextSize = 18 })

	local function setVisible(visible)
		closePopup()
		window.Visible = visible
		pill.Visible = not visible
	end
	local pillDragged = draggable(pill, pill)
	connect(pill.Activated, function()
		if not pillDragged() then
			setVisible(true)
		end
	end)

	local lights = {}
	for index, color in ipairs({ "#ff5f57", "#febc2e", "#28c840" }) do
		local light = rounded(plainButton(side, {
			Position = UDim2.fromOffset(18 + (index - 1) * 22, 18),
			Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = Color3.fromHex(color),
			BackgroundTransparency = 0,
		}), 7)
		lights[index] = light
	end


	local avatar = rounded(make("ImageLabel", {
		Position = UDim2.fromOffset(16, 52),
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = COLORS.control,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. options.player.UserId .. "&w=150&h=150",
	}, side), 19)
	textLabel(side, { Position = UDim2.new(0, avatar.Position.X.Offset + 48, 0, 53), Size = UDim2.new(1, -74, 0, 22), Text = options.player.DisplayName, FontFace = face(Enum.FontWeight.Bold), TextSize = 21 })
	textLabel(side, { Position = UDim2.fromOffset(64, 74), Size = UDim2.new(1, -74, 0, 18), Text = "@" .. options.player.Name, TextColor3 = COLORS.sub, TextSize = 17 })

	local nav = make("ScrollingFrame", {
		Position = UDim2.fromOffset(10, 108),
		Size = UDim2.new(1, -20, 1, -118),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, side)
	make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, nav)
	local navOrder = 0
	local function nextNav()
		navOrder += 1
		return navOrder
	end


	local header = make("Frame", { Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1, Active = true }, main)
	make("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = COLORS.line, BorderSizePixel = 0 }, header)
	draggable(header, window)
	draggable(avatar, window)

	local function headerButton(x, name)
		local button = rounded(plainButton(header, { Position = UDim2.fromOffset(x, 18), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = COLORS.control }), 7)
		local image = icon(button, name, 18, COLORS.sub)
		connect(button.MouseEnter, function()
			button.BackgroundTransparency = 0.3
		end)
		connect(button.MouseLeave, function()
			button.BackgroundTransparency = 1
		end)
		return button, image
	end
	local sidebarButton = headerButton(12, "sidebar")
	local backButton, backImage = headerButton(46, "back")
	local forwardButton, forwardImage = headerButton(74, "forward")

	local title = textLabel(header, { Position = UDim2.fromOffset(112, 7), Size = UDim2.new(1, -342, 0, 28), FontFace = face(Enum.FontWeight.Bold), TextSize = 25 })
	textLabel(header, { Position = UDim2.fromOffset(112, 36), Size = UDim2.new(1, -342, 0, 21), Text = options.title, TextColor3 = COLORS.sub, TextSize = 17 })

	local searchFrame = rounded(make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.fromOffset(210, 36), BackgroundColor3 = COLORS.card }, header), 8)
	make("UIStroke", { Color = COLORS.line }, searchFrame)
	icon(searchFrame, "search", 15, COLORS.sub, UDim2.new(0, 16, 0.5, 0))
	local search = make("TextBox", {
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -88, 1, 0),
		BackgroundTransparency = 1,
		FontFace = face(),
		TextSize = 18,
		TextColor3 = COLORS.text,
		PlaceholderColor3 = COLORS.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Text = "",
	}, searchFrame)
	bind(function()
		search.PlaceholderText = resolve(options.text.search)
	end)
	textLabel(searchFrame, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0, 46, 1, 0), Text = "Ctrl K", TextColor3 = COLORS.sub, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right })


	local function applySearch()
		if not current then
			return
		end
		local query = string.lower(search.Text)
		for _, section in ipairs(current.Sections) do
			local shown = 0
			for _, row in ipairs(section.Rows) do
				local hit = query == "" or string.find(string.lower(row.TitleLabel.Text .. " " .. row.DescLabel.Text), query, 1, true) ~= nil
				row.Frame.Visible = hit
				if row.Line then
					row.Line.Visible = hit and shown > 0
				end
				if hit then
					shown += 1
				end
			end
			section.Frame.Visible = shown > 0
		end
	end
	connect(search:GetPropertyChangedSignal("Text"), applySearch)

	local function paintNav()
		for _, page in ipairs(pages) do
			local selected = page == current
			page.Button.BackgroundTransparency = selected and 0 or 1
			page.Label.TextColor3 = selected and COLORS.white or COLORS.text
			page.Frame.Visible = selected
		end
		backImage.ImageTransparency = #history > 0 and 0 or 0.65
		forwardImage.ImageTransparency = #future > 0 and 0 or 0.65
		title.Text = current and resolve(current.Title) or ""
	end

	local function open(page)
		closePopup()
		search.Text = ""
		current = page
		paintNav()
		applySearch()
	end

	function ui.Show(page)
		if page == current then
			return
		end
		if current then
			table.insert(history, current)
			table.clear(future)
		end
		open(page)
	end
	connect(backButton.Activated, function()
		if #history > 0 then
			table.insert(future, current)
			open(table.remove(history))
		end
	end)
	connect(forwardButton.Activated, function()
		if #future > 0 then
			table.insert(history, current)
			open(table.remove(future))
		end
	end)

	local sideShown = true
	connect(sidebarButton.Activated, function()
		closePopup()
		sideShown = not sideShown
		side.Visible = sideShown
		main.Position = UDim2.fromOffset(sideShown and SIDE or 0, 0)
		main.Size = UDim2.new(1, sideShown and -SIDE or 0, 1, 0)
	end)

	function ui.Group(source)
		local label = textLabel(nav, { Size = UDim2.new(1, 0, 0, 30), TextColor3 = COLORS.sub, TextSize = 17, FontFace = face(Enum.FontWeight.Bold), TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = nextNav() })
		make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingBottom = UDim.new(0, 3) }, label)
		bind(function()
			label.Text = resolve(source)
		end)
	end


	local function openMenu(anchor, width, height)
		closePopup()
		popup = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50 }, screen)
		local catcher = plainButton(popup, { Size = UDim2.fromScale(1, 1), Modal = true })
		catcher.Activated:Connect(closePopup)
		local s = scale.Scale
		local at = anchor.AbsolutePosition - screen.AbsolutePosition
		local x = math.max(6, at.X + anchor.AbsoluteSize.X - width * s)
		local y = at.Y + anchor.AbsoluteSize.Y + 4
		if y + height * s > screen.AbsoluteSize.Y - 6 then
			y = math.max(6, at.Y - height * s - 4)
		end
		local menu = rounded(make("TextButton", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(width, height),
			BackgroundColor3 = Color3.fromHex("#2c2c2e"),
			AutoButtonColor = false,
			Text = "",
			ZIndex = 2,
		}, popup), 10)
		make("UIStroke", { Color = Color3.fromHex("#545458"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, menu)
		make("UIScale", { Scale = s }, menu)
		local list = make("ScrollingFrame", {
			Position = UDim2.fromOffset(5, 5),
			Size = UDim2.new(1, -10, 1, -10),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, menu)
		make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		return list
	end


	local function newRow(section, titleSource, descSource, controlWidth)
		local line = nil
		if #section.Rows > 0 then
			line = make("Frame", { Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0), BackgroundColor3 = COLORS.line, BorderSizePixel = 0, LayoutOrder = #section.Rows * 2 }, section.Card)
		end
		local frame = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = #section.Rows * 2 + 1 }, section.Card)
		make("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 14) }, frame)
		local texts = make("Frame", { Size = UDim2.new(1, -(controlWidth + 12), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, frame)
		make("UIListLayout", { Padding = UDim.new(0, 2), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, texts)
		make("UISizeConstraint", { MinSize = Vector2.new(0, 34) }, texts)
		local wrapped = { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None }
		local titleLabel = textLabel(texts, wrapped)
		local descLabel = textLabel(texts, wrapped)
		descLabel.LayoutOrder, descLabel.TextSize, descLabel.TextColor3, descLabel.Visible = 1, 17, COLORS.sub, false

		local row = { Frame = frame, Line = line, TitleLabel = titleLabel, DescLabel = descLabel }
		function row:SetTitle(value)
			titleLabel.Text = value
		end
		function row:SetDesc(value)
			descLabel.Text = value or ""
			descLabel.Visible = value ~= nil and value ~= ""
		end
		bind(function()
			row:SetTitle(resolve(titleSource))
		end)
		if descSource then
			bind(function()
				row:SetDesc(resolve(descSource))
			end)
		end
		table.insert(section.Rows, row)
		return row
	end

	local function controlAt(row, class, width, height, properties)
		local item = make(class, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(width, height),
			BorderSizePixel = 0,
		}, nil)
		for key, value in pairs(properties) do
			item[key] = value
		end
		item.Parent = row.Frame
		return item
	end

	local Section = {}
	Section.__index = Section

	function Section:Text(config)
		return newRow(self, config.title, config.desc, 0)
	end

	function Section:Toggle(config)
		local row = newRow(self, config.title, config.desc, 50)
		local track = rounded(controlAt(row, "TextButton", 48, 28, { Text = "", AutoButtonColor = false }), 14)
		local knob = rounded(make("Frame", { Size = UDim2.fromOffset(24, 24), BackgroundColor3 = COLORS.white, BorderSizePixel = 0 }, track), 12)
		local state = false
		local control = { Row = row }
		function control:Set(value, fire)
			state = value == true
			tween(track, { BackgroundColor3 = state and COLORS.green or COLORS.control })
			tween(knob, { Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2) })
			if fire ~= false and config.callback then
				config.callback(state)
			end
		end
		track.BackgroundColor3 = COLORS.control
		knob.Position = UDim2.fromOffset(2, 2)
		control:Set(config.value, false)
		connect(track.Activated, function()
			control:Set(not state)
		end)
		return control
	end

	function Section:Button(config)
		local row = newRow(self, config.title, config.desc, 134)
		local color = config.danger and COLORS.red or COLORS.control
		local button = rounded(controlAt(row, "TextButton", 132, 36, { Text = "", AutoButtonColor = true, BackgroundColor3 = color }), 7)
		local label = textLabel(button, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 20, FontFace = face() })
		bind(function()
			label.Text = resolve(config.text)
		end)
		connect(button.Activated, function()
			closePopup()
			task.spawn(config.callback)
		end)
		return { Row = row, Button = button }
	end

	function Section:Input(config)
		local row = newRow(self, config.title, config.desc, 222)
		local holder = rounded(controlAt(row, "Frame", 220, 36, { BackgroundColor3 = COLORS.control }), 7)
		local box = make("TextBox", {
			Position = UDim2.fromOffset(9, 0),
			Size = UDim2.new(1, -18, 1, 0),
			BackgroundTransparency = 1,
			FontFace = face(),
			TextSize = 20,
			TextColor3 = COLORS.text,
			PlaceholderColor3 = COLORS.sub,
			TextXAlignment = Enum.TextXAlignment.Right,
			ClearTextOnFocus = false,
			Text = "",
		}, holder)
		bind(function()
			box.PlaceholderText = resolve(config.placeholder) or ""
		end)
		connect(box.FocusLost, function()
			local understood = config.callback(box.Text)
			if understood then
				box.Text = understood
			end
		end)
		return { Row = row, Box = box }
	end

	function Section:Dropdown(config)
		local row = newRow(self, config.title, config.desc, 248)
		local button = rounded(controlAt(row, "TextButton", 246, 36, { Text = "", AutoButtonColor = true, BackgroundColor3 = COLORS.control }), 7)
		local shownText = textLabel(button, { Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -34, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 20 })
		icon(button, "updown", 14, COLORS.sub, UDim2.new(1, -13, 0.5, 0))

		local items = config.items
		local chosen = {}
		local function nameOf(item)
			return type(item) == "table" and item.Title or item
		end
		local function show()
			local names = {}
			for _, item in ipairs(items) do
				if chosen[nameOf(item)] then
					table.insert(names, nameOf(item))
				end
			end
			shownText.Text = #names > 0 and table.concat(names, ", ") or "-"
		end

		local control = { Row = row, Button = button }
		function control:Select(value)
			table.clear(chosen)
			local list = (config.multi and type(value) == "table" and value) or { value }
			for _, item in ipairs(list) do
				if item ~= nil then
					chosen[nameOf(item)] = true
				end
			end
			show()
		end
		function control:Refresh(newItems)
			items = newItems
			show()
		end

		connect(button.Activated, function()
			local height, hasDesc = 0, false
			for _, item in ipairs(items) do
				local tall = type(item) == "table" and item.Desc
				hasDesc = hasDesc or tall ~= nil
				height += (tall and 58 or 42) + 2
			end
			local list = openMenu(button, hasDesc and 350 or 310, math.min(height + 10, 400))
			local checks = {}
			for index, item in ipairs(items) do
				local name = nameOf(item)
				local desc = type(item) == "table" and item.Desc
				local entry = rounded(plainButton(list, { Size = UDim2.new(1, -4, 0, desc and 58 or 42), BackgroundColor3 = COLORS.accent, LayoutOrder = index }), 6)
				local check = icon(entry, "check", 17, COLORS.white, UDim2.new(0, 14, 0.5, 0))
				check.Visible = chosen[name] == true
				checks[name] = check
				textLabel(entry, { Position = UDim2.fromOffset(30, desc and 5 or 0), Size = UDim2.new(1, -34, 0, desc and 26 or 42), Text = name, TextSize = 20 })
				if desc then
					textLabel(entry, { Position = UDim2.fromOffset(30, 31), Size = UDim2.new(1, -34, 0, 22), Text = desc, TextSize = 17, TextColor3 = COLORS.sub })
				end
				entry.MouseEnter:Connect(function()
					entry.BackgroundTransparency = 0.25
				end)
				entry.MouseLeave:Connect(function()
					entry.BackgroundTransparency = 1
				end)
				entry.Activated:Connect(function()
					if config.multi then
						chosen[name] = not chosen[name] or nil
						checks[name].Visible = chosen[name] == true
						show()
						local picked = {}
						for _, other in ipairs(items) do
							if chosen[nameOf(other)] then
								table.insert(picked, other)
							end
						end
						config.callback(picked)
					else
						control:Select(item)
						closePopup()
						config.callback(item)
					end
				end)
			end
		end)

		control:Select(config.value)
		return control
	end


	function ui.Page(config)
		local page = { Title = config.title, Sections = {} }
		local button = rounded(plainButton(nav, { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = COLORS.accent, LayoutOrder = nextNav() }), 9)
		local badge = rounded(make("Frame", { Position = UDim2.fromOffset(7, 8), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Color3.fromHex(config.color), BorderSizePixel = 0 }, button), 6)
		icon(badge, config.icon, 17)
		local label = textLabel(button, { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -46, 1, 0), FontFace = face() })
		bind(function()
			label.Text = resolve(config.title)
		end)
		page.Button, page.Label = button, label

		page.Frame = make("ScrollingFrame", {
			Position = UDim2.fromOffset(0, HEADER),
			Size = UDim2.new(1, -4, 1, -HEADER - 6),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, main)
		make("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, page.Frame)
		make("UIPadding", { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 18) }, page.Frame)
		connect(page.Frame:GetPropertyChangedSignal("CanvasPosition"), closePopup)

		function page.Section(titleSource, iconName, color)
			local frame = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = #page.Sections }, page.Frame)
			make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
			local heading = make("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 }, frame)
			icon(heading, iconName, 20, Color3.fromHex(color), UDim2.new(0, 12, 0.5, 0))
			local headingText = textLabel(heading, { Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -30, 1, 0), FontFace = face(Enum.FontWeight.Bold), TextSize = 21 })
			bind(function()
				headingText.Text = resolve(titleSource)
			end)
			local card = rounded(make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = COLORS.card, BorderSizePixel = 0, LayoutOrder = 1 }, frame), 11)
			make("UIStroke", { Color = COLORS.line }, card)
			make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)
			local section = setmetatable({ Frame = frame, Card = card, Rows = {} }, Section)
			table.insert(page.Sections, section)
			return section
		end

		connect(button.Activated, function()
			ui.Show(page)
		end)
		table.insert(pages, page)
		return page
	end


	local toasts = make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.new(0, 350, 0.6, 0), BackgroundTransparency = 1, ZIndex = 60 }, screen)
	make("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder }, toasts)

	function ui.Notify(heading, content)
		local toast = rounded(make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = COLORS.side, BorderSizePixel = 0 }, toasts), 10)
		make("UIStroke", { Color = Color3.fromHex("#48484a") }, toast)
		make("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, toast)
		make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, toast)
		textLabel(toast, { Size = UDim2.new(1, 0, 0, 20), Text = heading, FontFace = face(Enum.FontWeight.Bold), TextSize = 20 })
		textLabel(toast, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = content, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextSize = 17, TextColor3 = COLORS.sub, LayoutOrder = 1 })
		task.delay(5, function()
			toast:Destroy()
		end)
	end

	local function confirmClose()
		closePopup()
		popup = plainButton(screen, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, Modal = true, ZIndex = 55 })
		local box = rounded(make("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(380, 180), BackgroundColor3 = COLORS.side, AutoButtonColor = false, Text = "" }, popup), 12)
		make("UIScale", { Scale = scale.Scale }, box)
		textLabel(box, { Position = UDim2.fromOffset(18, 16), Size = UDim2.new(1, -36, 0, 24), Text = resolve(options.text.closeTitle), FontFace = face(Enum.FontWeight.Bold), TextSize = 22 })
		textLabel(box, { Position = UDim2.fromOffset(18, 48), Size = UDim2.new(1, -36, 0, 66), Text = resolve(options.text.closeAsk), TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextColor3 = COLORS.sub, TextSize = 18, TextYAlignment = Enum.TextYAlignment.Top })
		for index, entry in ipairs({ { options.text.cancel, COLORS.control, false }, { options.text.closeTitle, COLORS.red, true } }) do
			local button = rounded(make("TextButton", { Position = UDim2.new(0, 18 + (index - 1) * 177, 1, -54), Size = UDim2.fromOffset(167, 38), BackgroundColor3 = entry[2], Text = "", BorderSizePixel = 0 }, box), 7)
			textLabel(button, { Size = UDim2.fromScale(1, 1), Text = resolve(entry[1]), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 20, FontFace = face() })
			button.Activated:Connect(function()
				closePopup()
				if entry[3] then
					task.spawn(options.onClose)
				end
			end)
		end
	end

	connect(lights[1].Activated, confirmClose)
	connect(lights[2].Activated, function()
		setVisible(false)
	end)
	local function limits()
		local view = workspace.CurrentCamera.ViewportSize
		return math.max(MIN_WIDTH, (view.X - 24) / scale.Scale), math.max(MIN_HEIGHT, (view.Y - 24) / scale.Scale)
	end

	local function resize(newWidth, newHeight)
		local maxWidth, maxHeight = limits()
		width, height = math.clamp(newWidth, MIN_WIDTH, maxWidth), math.clamp(newHeight, MIN_HEIGHT, maxHeight)
		window.Size = UDim2.fromOffset(width, height)
	end

	local grip = plainButton(window, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(30, 30), ZIndex = 5 })
	for _, line in ipairs({ { 18, 18, 16 }, { 22, 22, 7 } }) do
		make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(line[1], line[2]),
			Size = UDim2.fromOffset(line[3], 2),
			Rotation = -45,
			BackgroundColor3 = COLORS.sub,
			BorderSizePixel = 0,
		}, grip)
	end

	local sizing = nil
	connect(grip.InputBegan, function(input)
		if isPress(input) then
			closePopup()
			sizing = { input = input, from = input.Position, width = width, height = height, position = window.Position }
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if not sizing then
			return
		end
		local mouse = sizing.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
		if input == sizing.input or mouse then
			local delta = (input.Position - sizing.from) / scale.Scale
			resize(sizing.width + delta.X, sizing.height + delta.Y)
			local start = sizing.position
			window.Position = UDim2.new(
				start.X.Scale,
				start.X.Offset + (width - sizing.width) * scale.Scale / 2,
				start.Y.Scale,
				start.Y.Offset + (height - sizing.height) * scale.Scale / 2
			)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if sizing and isPress(input) then
			sizing = nil
		end
	end)

	connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
		local view = workspace.CurrentCamera.ViewportSize
		if view.X >= 200 and view.Y >= 200 then
			resize(width, height)
		end
	end)

	local maximised = false
	connect(lights[3].Activated, function()
		closePopup()
		maximised = not maximised
		if maximised then
			resize(limits())
		else
			resize(WIDTH, HEIGHT)
		end
		window.Position = UDim2.fromScale(0.5, 0.5)
	end)
	function ui.Size()
		return width, height
	end

	connect(UserInputService.InputBegan, function(input, processed)
		if input.KeyCode == options.toggleKey and not processed then
			setVisible(not window.Visible)
		elseif input.KeyCode == Enum.KeyCode.K and window.Visible and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			search:CaptureFocus()
		end
	end)

	function ui.Refresh()
		closePopup()
		for _, apply in ipairs(binds) do
			apply()
		end
		paintNav()
		applySearch()
	end

	function ui.Bind(apply)
		bind(apply)
	end

	function ui.Destroy()
		if not ui.Alive then
			return
		end
		ui.Alive = false
		closePopup()
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
		screen:Destroy()
	end

	local hidden, hui = pcall(function()
		return gethui()
	end)
	screen.Parent = hidden and hui or options.player:WaitForChild("PlayerGui")
	return ui
end

local function start()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local VirtualUser = game:GetService("VirtualUser")

	local LocalPlayer = Players.LocalPlayer
	local env = getgenv()

	local Config = {
		Title = "Anime Valkyrie Simulator",
		GameId = 10364436711,
		ToggleKey = Enum.KeyCode.RightShift,

		QuestGivers = {
			Map1_Giver = Vector3.new(5211.15, 72.21, -41.98),
			Map2_Giver = Vector3.new(358.14, 4.04, 3570.99),
			Map3_Giver = Vector3.new(8913.37, 182.12, 3248.21),
		},
		WorldBossSpawns = {
			{ MapID = "Map1", Position = Vector3.new(5567.95, 169.96, -436.87) },
			{ MapID = "Map1", Position = Vector3.new(5995.48, 222.36, 102.32) },
			{ MapID = "Map2", Position = Vector3.new(2310.75, 48.67, 4273.68) },
			{ MapID = "Map2", Position = Vector3.new(817.41, 4.42, 3566.98) },
			{ MapID = "Map3", Position = Vector3.new(8335.58, 208.50, 2949.27) },
			{ MapID = "Map4", Position = Vector3.new(6065.35, 4.69, 7193.87) },
			{ MapID = "Map4", Position = Vector3.new(6136.62, 13.32, 8064.58) },
		},
	}

	if game.GameId ~= Config.GameId then
		showProblem("สคริปต์นี้ใช้ได้เฉพาะแมพ Anime Valkyrie Simulator")
		return nil
	end

	if env.__AnimeValkyrieUnload then
		pcall(env.__AnimeValkyrieUnload)
		task.wait(0.6)
	end


	local Hub = { Alive = true, Cleanups = {} }

	local function onUnload(fn)
		table.insert(Hub.Cleanups, fn)
	end

	local function unload()
		if not Hub.Alive then
			return
		end
		Hub.Alive = false
		for index = #Hub.Cleanups, 1, -1 do
			local ok, err = pcall(Hub.Cleanups[index])
			if not ok then
				warn("[AnimeValkyrie] cleanup: " .. tostring(err))
			end
		end
		table.clear(Hub.Cleanups)
		if env.__AnimeValkyrieUnload == unload then
			env.__AnimeValkyrieUnload = nil
		end
	end

	env.__AnimeValkyrieUnload = unload


	stage = "อ่านโมดูลของเกม"

	local loaded, Game = pcall(function()
		local Shared = ReplicatedStorage:WaitForChild("Shared", 20)
		local Registries = Shared:WaitForChild("DataRegistries", 20)
		return {
			Packets = require(ReplicatedStorage:WaitForChild("Network", 20):WaitForChild("ByteNetPacket", 20)),
			Store = require(Shared.ClientStore),
			Maps = require(Registries.MapRegistry),
			Enemies = require(Registries.EnemyRegistry),
			Instances = require(Registries.InstanceRegistry),
			Banners = require(Registries.BannerRegistry),
			Weapons = require(Registries.WeaponDataModule),
			Index = require(Registries.IndexRegistry),
			Mounts = require(Registries.MountRegistry),
			QuestConfig = require(Shared.Quests.QuestConfig),
			QuestLogic = require(Shared.Quests.QuestLogic),
			PeriodicConfig = require(Shared.Quests.PeriodicQuestConfig),
			PeriodicLogic = require(Shared.Quests.PeriodicQuestLogic),
			DailyLogin = require(Shared.DailyLogin.DailyLoginLogic),
			Achievements = require(Shared.Achievements.AchievementLogic),
			StarPass = require(Shared.StarPass.StarPassLogic),
			WorldBoss = require(Shared.WorldBoss.WorldBossConfig),
			TeleportPoints = require(Shared.Teleport.TeleportConfig),
			AutoStars = require(Shared.AutoFeatures.AutoStarsRules),
			PassEffects = require(Shared.ExclusiveShop.PassEffects),
			Progression = require(Shared.Progression.ProgressionBonus),
			Waifus = require(Registries.WaifuRegistry),
			Filters = require(Shared.UI.ListFilters),
			SkinStorage = require(Shared.UnitSkin.UnitSkinStorage),
			Looks = ReplicatedStorage.Assets.GUIs.Rarity.UIGradient,
			EnemyFolder = workspace:WaitForChild("EnemyRender", 20):WaitForChild("Server", 20),
			ServerConfig = ReplicatedStorage:WaitForChild("ServerConfig", 20),
		}
	end)

	if not loaded then
		showProblem("เกมอัปเดตแล้ว สคริปต์อ่านข้อมูลเกมไม่ได้:\n" .. tostring(Game))
		unload()
		return nil
	end

	stage = "รอข้อมูลผู้เล่น"

	do
		local deadline = os.clock() + 40
		while Hub.Alive and Game.Store.Get("Inventory") == nil and os.clock() < deadline do
			task.wait(0.5)
		end
		if not Hub.Alive then
			return nil
		end
		if Game.Store.Get("Inventory") == nil then
			showProblem("ข้อมูลผู้เล่นโหลดไม่เสร็จ เข้าเกมให้เรียบร้อยแล้วรันใหม่")
			unload()
			return nil
		end
	end


	local Texts = {
		tabFarm = { "ฟาร์ม", "Farm" },
		tabRaid = { "เรด / ดันเจี้ยน", "Raid / Dungeon" },
		tabSummon = { "สุ่มตัวละคร", "Summon" },
		tabRewards = { "รางวัล", "Rewards" },
		tabTeleport = { "วาร์ป", "Teleport" },
		tabSettings = { "ตั้งค่า", "Settings" },
		status = { "สถานะ", "Status" },
		autoFarm = { "ฟาร์มอัตโนมัติ", "Auto Farm" },
		autoFarmDesc = { "ไปหาศัตรูที่เลือกแล้วตี", "Goes to the selected enemies and attacks them" },
		enemies = { "ศัตรู", "Enemies" },
		enemiesDesc = { "เลือกได้หลายตัว ในรายการบอกเลือดและ Yen", "Pick one or more; the list shows health and Yen" },
		world = { "โลก", "World" },
		worldDesc = { "เลือกโลกก่อน แล้วค่อยเลือกศัตรู", "Pick the world first, then the enemies" },
		unlocked = { "ปลดล็อกแล้ว", "Unlocked" },
		lockedWorld = { "ยังไม่ปลดล็อก", "Locked" },
		boss = { "บอส", "Boss" },
		secFarm = { "ฟาร์ม", "Farming" },
		secAuto = { "เควส / บอส", "Quest / Boss" },
		unitWarp = { "ลูกน้องวาปตาม", "Units warp with you" },
		unitWarpDesc = { "ลูกน้องไปถึงเราหรือตัวที่จะตีทันที ไม่ต้องวิ่งตาม", "Your units reach you or their target at once" },
		skipCutscene = { "ข้ามคัทซีนตอนสุ่ม", "Skip summon animation" },
		skipCutsceneDesc = { "มีผลกับตอนกดสุ่มเองในเกมด้วย", "Also applies when you summon by hand" },
		bossFirst = { "ตีบอสก่อน", "Bosses first" },
		autoQuest = { "ทำเควสหลักอัตโนมัติ", "Auto Main Quest" },
		autoQuestDesc = { "รับเควส ฟาร์ม ส่งเควส แล้วไปแมพถัดไป", "Accepts, farms, hands in, then goes to the next map" },
		autoBoss = { "ตีเวิลด์บอสอัตโนมัติ", "Auto World Boss" },
		autoBossDesc = { "เกิดทุก 30 นาที เฉพาะแมพที่ปลดล็อกแล้ว", "Every 30 minutes, in maps you have unlocked" },
		result = { "ผลลัพธ์", "Result" },
		mode = { "โหมด", "Mode" },
		modeDesc = { "เลือกได้หลายรายการ ตัวบนมาก่อน ติดคูลดาวน์จะไปตัวถัดไป", "Pick several: the higher one goes first, one on cooldown is skipped" },
		autoRaid = { "ลงเรด / ดันเจี้ยนอัตโนมัติ", "Auto Raid / Dungeon" },
		autoRaidDesc = { "เริ่ม ตี และกด Return ตอนจบ สำคัญกว่าเควสและฟาร์ม", "Starts, fights and presses Return at the end; comes before quest and farm" },
		autoRetry = { "เล่นซ้ำอัตโนมัติ", "Auto Retry" },
		autoRetryDesc = { "เกมมีให้เฉพาะ Event และไม่เล่นซ้ำถ้ารายการบนกว่าพร้อมแล้ว", "Events only; no retry when a mode higher in the list is ready" },
		private = { "ปาร์ตี้ส่วนตัว", "Private party" },
		privateDesc = { "คนอื่นเข้าปาร์ตี้ไม่ได้", "Strangers cannot join your party" },
		summon = { "สุ่มตัวละคร", "Summon" },
		banner = { "ตู้สุ่ม", "Banner" },
		keepYen = { "เก็บ Yen ไว้อย่างน้อย", "Keep at least (Yen)" },
		rewards = { "รางวัล", "Rewards" },
		autoClaim = { "รับรางวัลอัตโนมัติ", "Auto Claim" },
		autoClaimDesc = { "เควสรายวัน/รายสัปดาห์ ล็อกอินรายวัน ความสำเร็จ สมุดภาพ กล่องจดหมาย สตาร์พาส", "Daily/weekly quests, daily login, achievements, index, inbox, star pass" },
		claimNow = { "รับรางวัลตอนนี้", "Claim now" },
		code = { "โค้ด", "Code" },
		codePlaceholder = { "พิมพ์โค้ด", "Type a code" },
		redeem = { "ใช้โค้ด", "Redeem code" },
		map = { "แมพ", "Map" },
		mapDesc = { "ปิดฟาร์มก่อน ไม่งั้นตัวละครจะถูกดึงกลับ", "Turn farming off first, or it will pull you back" },
		toMap = { "วาร์ปไปแมพ", "Teleport to map" },
		place = { "สถานที่", "Place" },
		toPlace = { "วาร์ปไปสถานที่", "Teleport to place" },
		antiAfk = { "กันหลุดตอน AFK", "Anti AFK" },
		antiAfkDesc = { "กันโดนเตะเพราะอยู่นิ่ง และกันเกมย้ายเซิร์ฟ", "Stops the idle kick and the game's idle rejoin" },
		showHide = { "ซ่อน / แสดงหน้าต่าง", "Show / hide" },
		showHideDesc = { "คอมกด %s ส่วนมือถือกดปุ่ม - แล้วเปิดจากปุ่มบนจอ", "Press %s, or tap - and reopen from the on-screen button" },
		unload = { "ปิดสคริปต์", "Unload script" },
		idle = { "ว่าง", "Idle" },
		off = { "ปิดอยู่", "Off" },
		mounted = { "ลงจากสัตว์ขี่ก่อนถึงจะตีได้", "Get off your mount to attack" },
		pickUnlocked = { "เลือกศัตรูจากแมพที่ปลดล็อกแล้ว", "Pick an enemy from a map you have unlocked" },
		farming = { "กำลังฟาร์ม %s", "Farming %s" },
		lookingEnemies = { "กำลังหาศัตรูที่เลือก", "Looking for the selected enemies" },
		handingIn = { "กำลังส่งเควส %s", "Handing in %s" },
		accepting = { "กำลังรับเควส %s", "Accepting %s" },
		questHanded = { "ส่งเควส %s แล้ว", "%s handed in" },
		questAccepted = { "รับเควส %s แล้ว", "%s accepted" },
		questNoAnswer = { "NPC เควสไม่ตอบ", "The quest NPC did not answer" },
		bossNoDamage = { "ตีเวิลด์บอสไม่เข้า (แมพนั้นน่าจะยังไม่ปลดล็อก)", "World boss takes no damage from you (its map is probably locked)" },
		bossHp = { "เวิลด์บอส: เหลือเลือด %.0f", "World boss: %.0f HP left" },
		bossLooking = { "กำลังหาเวิลด์บอส", "Looking for the world boss" },
		bossLocked = { "เวิลด์บอสไม่ได้อยู่ในแมพที่ปลดล็อกแล้ว", "World boss is not in any map you have unlocked" },
		locked = { "%s ยังไม่ปลดล็อก", "%s is locked" },
		pickOne = { "เลือกโหมดก่อน", "Pick one first" },
		cooldown = { "%s ติดคูลดาวน์: %d:%02d", "%s on cooldown: %d:%02d" },
		ready = { "%s พร้อมแล้ว", "%s is ready" },
		waitingParty = { "รอปาร์ตี้เริ่ม", "Waiting for the party to start" },
		nextRun = { "เดี๋ยวเริ่ม %s รอบต่อไป", "Next %s in a moment" },
		starting = { "กำลังเริ่ม %s", "Starting %s" },
		startFailed = { "เริ่ม %s ไม่ได้ 3 ครั้ง ปิดการลงเรดอัตโนมัติแล้ว", "Could not start %s three times, Auto Raid turned off" },
		startSkipped = { "เริ่ม %s ไม่ได้ 3 ครั้ง พัก 5 นาที ไปตัวอื่นก่อน", "Could not start %s three times, skipping it for 5 minutes" },
		fight = { "%s: ด่าน %s/%s เหลือศัตรู %s", "%s: stage %s/%s, %s enemies left" },
		waitingChar = { "รอตัวละคร", "Waiting for your character" },
		inInstance = { "อยู่ในด่าน: เปิดลงเรดหรือฟาร์มอัตโนมัติเพื่อให้ตี", "In an instance: turn on Auto Raid or Auto Farm to fight here" },
		noQuest = { "ไม่มีเควสหลักเหลือในแมพที่ปลดล็อกแล้ว", "No main quest left in your unlocked maps" },
		waitingBoss = { "รอเวิลด์บอส", "Waiting for the world boss" },
		raidPrefix = { "เรด / ดันเจี้ยน: ", "Raid / Dungeon: " },
		claimed = { "รับแล้วรอบนี้: %d", "Claimed this session: %d" },
		claimProblem = { "มีปัญหาที่ %s", "Problem in %s" },
		pickBanner = { "เลือกตู้สุ่มก่อน", "Pick a banner" },
		waitingYen = { "รอ Yen (มี %d ต้องมี %d)", "Waiting for Yen (%d, needs %d)" },
		autoStars = { "สุ่มอัตโนมัติ (Auto Stars)", "Auto Summon (Auto Stars)" },
		autoStarsDesc = { "ระบบสุ่มของเกมเอง อยู่ตรงไหนก็สุ่มได้", "The game's own system, summons from anywhere" },
		starsLocked = { "ปลดล็อก Free Autos ในเกมก่อน (เข้ากลุ่มและกดถูกใจ)", "Unlock Free Autos in the game first (join the group and favourite)" },
		slotLine = { "ช่อง %d: %s", "Slot %d: %s" },
		stateRolling = { "กำลังสุ่ม", "Summoning" },
		stateStorageFull = { "ช่องเก็บเต็ม (เปิดขายอัตโนมัติช่วยได้)", "Storage full (Auto Sell can help)" },
		stateNoYen = { "Yen ไม่พอ", "Not enough Yen" },
		stateIdle = { "หยุด", "Stopped" },
		tabSell = { "ขายตัว", "Sell" },
		autoSell = { "ขายอัตโนมัติ", "Auto Sell" },
		autoSellDesc = { "ขายตัวที่เข้าเงื่อนไขทุกๆ ไม่กี่วินาที ขายแล้วเอาคืนไม่ได้", "Sells matching units every few seconds; a sale cannot be undone" },
		pickSell = { "เลือกตัวที่จะขาย", "Choose what to sell" },
		pickProtect = { "ล็อกความแรร์ที่ห้ามขาย", "Lock rarities from being sold" },
		safety = { "กันขายพลาด", "Safety" },
		safetyDesc = { "ไม่ขายตัวที่ใส่อยู่หรือล็อกไว้ ตัวที่ชอบ, Shiny, Evolved หรือมี Trait ขายเฉพาะเมื่อติ๊กเลือกไว้", "Never sells equipped or locked units. Favourite, shiny, evolved or traited units only when you tick them" },
		secRarity = { "ความแรร์", "Rarity" },
		secStatus = { "สถานะ", "Status" },
		secTrait = { "Trait", "Trait" },
		reset = { "ล้าง", "Reset" },
		defaults = { "ค่าเริ่มต้น", "Defaults" },
		donePlain = { "ตกลง", "Done" },
		done = { "ตกลง (%d)", "Done (%d)" },
		sellNone = { "ยังไม่ได้เลือกความแรร์ที่จะขาย", "No rarity chosen to sell yet" },
		sellMatching = { "เข้าเงื่อนไขตอนนี้: %d ตัว", "Matching now: %d" },
		sellSold = { "ขายแล้ว %d ตัว", "Sold %d" },
		sellList = { "ขาย: %s", "Sell: %s" },
		protectList = { "ห้ามขาย: %s", "Never sell: %s" },
		sellFailed = { "เซิร์ฟเวอร์ไม่ยอมขาย จะลองใหม่ภายหลัง", "The server refused the sale, trying again later" },
		teleported = { "วาร์ปไป %s แล้ว", "Teleported to %s" },
		teleportRefused = { "เซิร์ฟเวอร์ไม่ให้วาร์ปไป %s", "The server refused the teleport to %s" },
		lastRun = { "รอบล่าสุด: %s %s ด่าน %s", "Last run: %s %s, stage %s" },
		typeCode = { "พิมพ์โค้ดก่อน", "Type a code first" },
		codeOk = { "ใช้โค้ดแล้ว", "Code redeemed" },
		codeFailed = { "ใช้โค้ดไม่ได้", "Code failed" },
		noAnswer = { "เซิร์ฟเวอร์ไม่ตอบ", "No answer from the server" },
		closeTitle = { "ปิดหน้าต่าง", "Close" },
		closeAsk = { "ต้องการปิดหน้าต่างนี้ไหม ปิดแล้วต้องรันสคริปต์ใหม่", "Do you want to close this window? You will not be able to open it again." },
		cancel = { "ยกเลิก", "Cancel" },
		groupOverview = { "ภาพรวม", "Overview" },
		groupSystem = { "ระบบ", "System" },
		search = { "ค้นหา", "Search" },
		general = { "ทั่วไป", "General" },
		go = { "วาร์ป", "Go" },
		choose = { "เลือก", "Choose" },
		edit = { "แก้ไข", "Edit" },
		claim = { "รับ", "Claim" },
		use = { "ใช้", "Use" },
		close = { "ปิด", "Close" },
		secGear = { "สลับ Loadout ตอนบอสใกล้ตาย", "Boss finisher loadout" },
		luckSwap = { "สลับเป็นชุด Luck", "Swap to Luck loadout" },
		luckSwapDesc = { "บอสเลือดถึงที่ตั้งไว้จะใส่ชุด Luck แล้วสลับกลับหลังบอสตาย เซฟ Loadout ทั้งสองชุดในเกมก่อน", "Puts the Luck loadout on when a boss is low and swaps back after it dies. Save both loadouts in the game first" },
		luckPercent = { "สลับเมื่อบอสเหลือเลือด", "Swap when boss health is" },
		luckSlot = { "ชุด Luck", "Luck loadout" },
		mainSlot = { "ชุดฟาร์มปกติ", "Normal loadout" },
		loadoutPart = { "สลับส่วนไหน", "What to swap" },
		loadoutPartDesc = { "All = ตัวละครกับเครื่องแต่งตัว, Units = ตัวละครอย่างเดียว", "All = units and cosmetics, Units = units only" },
		loadoutOn = { "ใส่ Loadout %d แล้ว", "Loadout %d is on" },
		equipPaused = { "พัก Auto Equip Best ไว้ระหว่างใส่ชุด Luck", "Auto Equip Best waits while the Luck loadout is on" },
		loadoutFail = { "สลับ Loadout %d ไม่ได้: %s", "Could not load loadout %d: %s" },
		leaveStage = { "ดันเจี้ยน: ออกหลังผ่านด่านที่", "Dungeon: leave after stage" },
		leaveStageDesc = { "ใส่เลขด่าน เว้นว่างหรือ 0 = ฟาร์มจนจบ ใช้ตอนเปิดลงเรด/ดันเจี้ยนอัตโนมัติ", "Stage number; empty or 0 plays it to the end. Needs Auto Raid / Dungeon on" },
		leaving = { "ผ่าน %d ด่านแล้ว กำลังออก", "%d stages cleared, leaving" },
		loadingRun = { "กำลังโหลดด่าน", "Loading into the run" },
		rewardLine = { "ของที่ได้ %d รายการ, RewardPercent %s", "%d drops, RewardPercent %s" },
		saveConfig = { "จำการตั้งค่า", "Save settings" },
		saveConfigDesc = { "เซฟเองในเครื่อง รันใหม่ค่ากลับมา (ยกเว้นขายอัตโนมัติและสุ่มอัตโนมัติที่ต้องเปิดเอง)", "Saved on this device and restored next run (Auto Sell and Auto Summon always start off)" },
		saveUnsupported = { "ตัวรันนี้เขียนไฟล์ไม่ได้ เลยจำการตั้งค่าไม่ได้", "This executor cannot write files, so settings are not saved" },
		saveFailed = { "เซฟการตั้งค่าไม่ได้", "Could not save the settings" },
	}

	local Language = "th"

	local function t(key, ...)
		local entry = Texts[key]
		local value = entry and entry[Language == "en" and 2 or 1] or key
		if select("#", ...) > 0 then
			return string.format(value, ...)
		end
		return value
	end

	local function say(key, ...)
		local args = table.pack(...)
		return function()
			return t(key, table.unpack(args, 1, args.n))
		end
	end



	stage = "เตรียมฟีเจอร์"

	local State = {
		Farm = false,
		Quest = false,
		Boss = false,
		Instance = false,
		Retry = true,
		Private = true,
		BossFirst = true,
		Summon = false,
		Sell = false,
		SkipCutscene = true,
		UnitWarp = true,
		Claim = false,
		AntiAfk = true,
		LuckSwap = false,
	}

	local Options = {
		Targets = {},
		Distance = 5,
		InstanceIds = {},
		BannerId = nil,
		KeepYen = 0,
		Code = "",
		LuckPercent = 5,
		LuckSlot = 2,
		MainSlot = 1,
		LoadoutPart = "All",
		LeaveStage = 0,
	}

	local Status = { Main = say("idle"), Instance = say("-"), Summon = say("off"), Claim = say("off"), Sell = say("sellNone") }
	local Toggles = {}
	local notify = function(_) end

	local function turnOff(name)
		State[name] = false
		if Toggles[name] then
			Toggles[name]:Set(false, false)
		end
	end


	local function mapUnlocked(mapId)
		if mapId == nil then
			return true
		end
		return Game.Maps:GetState(mapId, Game.Store.Get("UnlockedMaps")) == "Unlocked"
	end

	local MapList = {}
	local MapById = {}
	for _, map in pairs(Game.Maps:GetMaps()) do
		table.insert(MapList, map)
		MapById[map.MapID] = map
	end
	table.sort(MapList, function(a, b)
		return a.Index < b.Index
	end)

	local function mapName(mapId)
		return MapById[mapId] and MapById[mapId].DisplayName or tostring(mapId)
	end

	local EnemyData = Game.Enemies.GetAllEnemies()
	local EnemyList = {}
	for id, data in pairs(EnemyData) do
		if data.MapID and MapById[data.MapID] then
			table.insert(EnemyList, { id = id, data = data })
		end
	end
	table.sort(EnemyList, function(a, b)
		local left, right = MapById[a.data.MapID].Index, MapById[b.data.MapID].Index
		if left ~= right then
			return left < right
		end
		return a.data.MaxHealth < b.data.MaxHealth
	end)

	local WorldEnemies = {}
	for _, enemy in ipairs(EnemyList) do
		local list = WorldEnemies[enemy.data.MapID] or {}
		table.insert(list, enemy)
		WorldEnemies[enemy.data.MapID] = list
	end
	Options.World = MapList[1] and MapList[1].MapID
	if EnemyList[1] then
		Options.Targets = { EnemyList[1].id }
	end

	local function short(number)
		for _, unit in ipairs({ { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }) do
			if number >= unit[1] then
				return (string.gsub(string.format("%.1f", number / unit[1]), "%.0$", "")) .. unit[2]
			end
		end
		return tostring(number)
	end

	local function worldItems()
		local items, byTitle = {}, {}
		for _, map in ipairs(MapList) do
			table.insert(items, { Title = map.DisplayName, Desc = t(mapUnlocked(map.MapID) and "unlocked" or "lockedWorld") })
			byTitle[map.DisplayName] = map.MapID
		end
		return items, byTitle
	end

	local function enemyItems(mapId)
		local items, byTitle = {}, {}
		for _, enemy in ipairs(WorldEnemies[mapId] or {}) do
			local data = enemy.data
			local desc = "HP " .. short(data.MaxHealth)
			if data.Reward and data.Reward.YenDrop then
				desc ..= "  ·  ¥" .. short(data.Reward.YenDrop)
			end
			if data.IsBoss then
				desc ..= "  ·  " .. t("boss")
			end
			table.insert(items, { Title = data.DisplayName, Desc = desc })
			byTitle[data.DisplayName] = enemy.id
		end
		return items, byTitle
	end

	local InstanceLabels, InstanceByLabel, InstanceById = {}, {}, {}
	for _, mode in ipairs({ "Raid", "Dungeon", "Event" }) do
		local defs = {}
		for _, def in pairs(Game.Instances:GetInstances(mode)) do
			table.insert(defs, def)
		end
		table.sort(defs, function(a, b)
			return tostring(a.ID) < tostring(b.ID)
		end)
		for _, def in ipairs(defs) do
			local difficulty = nil
			if def.Difficulty then
				difficulty = def.Difficulty.Easy and "Easy" or next(def.Difficulty)
			end
			local entry = { id = def.ID, mode = mode, name = def.DisplayName, def = def, difficulty = difficulty }
			local label = mode .. " | " .. def.DisplayName
			table.insert(InstanceLabels, label)
			InstanceByLabel[label] = entry
			InstanceById[def.ID] = entry
		end
	end
	Options.InstanceIds = InstanceLabels[1] and { InstanceByLabel[InstanceLabels[1]].id } or {}

	local BannerList, BannerById = {}, {}
	for id, data in pairs(Game.Banners.GetAllBanners()) do
		local banner = { id = id, MapID = data.MapID, Price = data.Price }
		table.insert(BannerList, banner)
		BannerById[id] = banner
	end
	table.sort(BannerList, function(a, b)
		return a.Price < b.Price
	end)

	local BannerLabels, BannerByLabel = {}, {}
	for _, banner in ipairs(BannerList) do
		local label = mapName(banner.MapID) .. " (" .. banner.Price .. " Yen)"
		table.insert(BannerLabels, label)
		BannerByLabel[label] = banner.id
	end
	Options.BannerId = BannerList[1] and BannerList[1].id

	local MainQuests = {}
	for _, quest in pairs(Game.QuestConfig.List) do
		if quest.Category == "Main" then
			table.insert(MainQuests, quest)
		end
	end
	table.sort(MainQuests, function(a, b)
		return a.Order < b.Order
	end)


	local Save = {
		Folder = "VortexHub/AnimeValkyrie",
		Path = "VortexHub/AnimeValkyrie/" .. LocalPlayer.UserId .. ".json",
		Enabled = true,
		Last = nil,
		Data = nil,
		Switches = { "Farm", "Quest", "Boss", "Instance", "Retry", "Private", "BossFirst", "SkipCutscene", "UnitWarp", "Claim", "AntiAfk", "LuckSwap" },
		Supported = type(writefile) == "function"
			and type(readfile) == "function"
			and type(isfile) == "function"
			and type(isfolder) == "function"
			and type(makefolder) == "function",
	}

	if Save.Supported then
		pcall(function()
			if isfile(Save.Path) then
				local data = game:GetService("HttpService"):JSONDecode(readfile(Save.Path))
				if type(data) == "table" then
					Save.Enabled = data.Enabled ~= false
					Save.Data = Save.Enabled and data or nil
				end
			end
		end)
	end

	local function list(value)
		return type(value) == "table" and value or {}
	end

	function Save.Apply()
		local data = Save.Data
		if not data then
			return
		end
		if data.Language == "en" or data.Language == "th" then
			Language = data.Language
		end
		local switches = list(data.Switches)
		for _, name in ipairs(Save.Switches) do
			if type(switches[name]) == "boolean" then
				State[name] = switches[name]
			end
		end
		local saved = list(data.Options)
		if MapById[saved.World] then
			Options.World = saved.World
			Options.Targets = {}
			for _, id in ipairs(list(saved.Targets)) do
				if EnemyData[id] and EnemyData[id].MapID == saved.World then
					table.insert(Options.Targets, id)
				end
			end
		end
		if type(saved.InstanceIds) == "table" then
			Options.InstanceIds = {}
			for _, id in ipairs(saved.InstanceIds) do
				if InstanceById[id] then
					table.insert(Options.InstanceIds, id)
				end
			end
		end
		if BannerById[saved.BannerId] then
			Options.BannerId = saved.BannerId
		end
		local function number(key, low, high)
			local value = saved[key]
			if type(value) == "number" and value >= low and value <= high then
				Options[key] = math.floor(value)
			end
		end
		number("KeepYen", 0, 1e15)
		number("LuckPercent", 1, 90)
		number("LuckSlot", 1, 10)
		number("MainSlot", 1, 10)
		number("LeaveStage", 0, 100000)
		if saved.LoadoutPart == "All" or saved.LoadoutPart == "Units" then
			Options.LoadoutPart = saved.LoadoutPart
		end
	end

	Save.Apply()


	local function character()
		local model = LocalPlayer.Character
		local humanoid = model and model:FindFirstChildOfClass("Humanoid")
		local root = model and model:FindFirstChild("HumanoidRootPart")
		if root and humanoid and humanoid.Health > 0 then
			return model, root
		end
		return nil, nil
	end

	local function invoke(query, data)
		local done, result = false, nil
		task.spawn(function()
			local ok, response = pcall(query.invoke, data)
			if ok then
				result = response
			end
			done = true
		end)
		local deadline = os.clock() + 8
		while not done and os.clock() < deadline and Hub.Alive do
			task.wait(0.05)
		end
		return result
	end

	local held = nil

	local function release()
		if held then
			held.Anchored = false
			held = nil
		end
	end
	onUnload(release)

	local function moveTo(position, lookAt)
		local model, root = character()
		if not root then
			return false
		end
		local goal = lookAt and CFrame.lookAt(position, lookAt) or CFrame.new(position)
		if (root.Position - position).Magnitude <= 250 then
			root.CFrame = goal
			root.AssemblyLinearVelocity = Vector3.zero
			return true
		end
		held = root
		root.Anchored = true
		root.CFrame = goal
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { model, Game.EnemyFolder.Parent }
		local deadline = os.clock() + 4
		repeat
			task.wait(0.25)
		until not Hub.Alive
			or os.clock() > deadline
			or workspace:Raycast(position + Vector3.new(0, 5, 0), Vector3.new(0, -80, 0), params) ~= nil
		release()
		return Hub.Alive
	end


	local Combat = {
		Target = nil,
		Health = 0,
		HealthAt = 0,
		LastAttack = 0,
		LastSeen = 0,
		Triggered = false,
		Ignored = setmetatable({}, { __mode = "k" }),
	}

	local function healthOf(part)
		return part:GetAttribute("Health") or 0
	end

	local function targetable(part, match)
		if not part or part.Parent ~= Game.EnemyFolder or not part:IsA("BasePart") then
			return false
		end
		local id = part:GetAttribute("EnemyID")
		local floor = part:GetAttribute("MinHealth") or 0
		return id ~= nil and not part:GetAttribute("IsDead") and healthOf(part) > floor and match(id)
	end

	local function isBoss(id)
		if EnemyData[id] then
			return EnemyData[id].IsBoss == true
		end
		return string.find(id, "Boss", 1, true) ~= nil
	end

	function Combat.IsIgnored(part)
		local untilTime = Combat.Ignored[part]
		return untilTime ~= nil and os.clock() < untilTime
	end

	function Combat.Reset()
		Combat.Target = nil
	end

	function Combat.Pick(match)
		local current = Combat.Target
		if current and targetable(current, match) and not Combat.IsIgnored(current) then
			return current
		end
		local _, root = character()
		if not root then
			return nil
		end
		local best, bestScore = nil, math.huge
		for _, part in ipairs(Game.EnemyFolder:GetChildren()) do
			if targetable(part, match) and not Combat.IsIgnored(part) then
				local score = (part.Position - root.Position).Magnitude
				if State.BossFirst and isBoss(part:GetAttribute("EnemyID")) then
					score -= 1e7
				end
				if score < bestScore then
					best, bestScore = part, score
				end
			end
		end
		return best
	end

	local function attackCooldown(model)
		local weapon = Game.Weapons[model:GetAttribute("WeaponID") or "_Default"] or Game.Weapons._Default
		return weapon.AttackCooldown
	end

	function Combat.Hit(part, ignoreSeconds)
		local model, root = character()
		if not root then
			return
		end
		if Combat.Target ~= part then
			Combat.Target = part
			Combat.Health = healthOf(part)
			Combat.HealthAt = os.clock()
			Combat.Triggered = false
		end

		if os.clock() - Combat.HealthAt > 10 and healthOf(part) >= Combat.Health then
			Combat.Ignored[part] = os.clock() + ignoreSeconds
			Combat.Reset()
			return
		end

		local back = -part.CFrame.LookVector
		back = Vector3.new(back.X, 0, back.Z)
		back = back.Magnitude > 0.1 and back.Unit or Vector3.zAxis
		local want = part.Position + back * Options.Distance
		local off = root.Position - want
		local aim = Vector3.new(part.Position.X - root.Position.X, 0, part.Position.Z - root.Position.Z)
		local facing = aim.Magnitude < 0.1 or root.CFrame.LookVector:Dot(aim.Unit) > 0.7
		if Vector3.new(off.X, 0, off.Z).Magnitude > 2 or math.abs(off.Y) > 6 or not facing then
			moveTo(want, Vector3.new(part.Position.X, want.Y, part.Position.Z))
			return
		end

		local mountAttribute = Game.Mounts.Config.ActiveMountAttribute
		if model:GetAttribute(mountAttribute) then
			Status.Main = say("mounted")
			Combat.HealthAt = os.clock()
			return
		end

		if not Combat.Triggered then
			Combat.Triggered = true
			Game.Packets.WaifuEvents.packets.EnemyTargetTrigger.send({ EnemyGUID = part.Name, Action = "All" })
		end

		if os.clock() - Combat.LastAttack >= attackCooldown(model) then
			Combat.LastAttack = os.clock()
			Game.Packets.Player_Network.packets.AttackRequest.send()
		end

		if healthOf(part) < Combat.Health then
			Combat.Health = healthOf(part)
			Combat.HealthAt = os.clock()
		end
	end

	local Travel = { At = 0, Index = 0 }

	local function spawnPoints(ids)
		local points = {}
		local guide = Game.ServerConfig:FindFirstChild("QuestGuide")
		local folder = guide and guide:FindFirstChild("EnemySpawns")
		if not folder then
			return points
		end
		for _, id in ipairs(ids) do
			local node = folder:FindFirstChild(id)
			if node then
				for _, value in ipairs(node:GetChildren()) do
					if value:IsA("Vector3Value") then
						table.insert(points, value.Value)
					end
				end
			end
		end
		return points
	end

	local function farmStep(ids, match)
		local enemy = Combat.Pick(match)
		if enemy then
			Combat.LastSeen = os.clock()
			Combat.Hit(enemy, 60)
			return true
		end
		Combat.Reset()
		if os.clock() - Combat.LastSeen > 7 and os.clock() - Travel.At > 5 then
			local points = spawnPoints(ids)
			if #points > 0 then
				Travel.Index = Travel.Index % #points + 1
				moveTo(points[Travel.Index] + Vector3.new(0, 4, 0))
				Travel.At = os.clock()
			end
		end
		return false
	end


	local function selectedTargets()
		local ids, set = {}, {}
		for _, id in ipairs(Options.Targets) do
			if EnemyData[id] and mapUnlocked(EnemyData[id].MapID) then
				table.insert(ids, id)
				set[id] = true
			end
		end
		return ids, set
	end

	local function farmSelected()
		local ids, set = selectedTargets()
		if #ids == 0 then
			Combat.Reset()
			Status.Main = say("pickUnlocked")
			return
		end
		local fighting = farmStep(ids, function(id)
			return set[id] == true
		end)
		if fighting and Combat.Target then
			local data = EnemyData[Combat.Target:GetAttribute("EnemyID")]
			Status.Main = say("farming", data and data.DisplayName or "?")
		elseif not fighting then
			Status.Main = say("lookingEnemies")
		end
	end


	local Quest = { NextTry = 0, LastMessage = nil }

	local function giverPosition(quest)
		local world = workspace:FindFirstChild("World")
		local npcs = world and world:FindFirstChild("NPCs")
		local npc = npcs and npcs:FindFirstChild("QuestGiver_" .. quest.MapID)
		if npc and npc:IsA("PVInstance") then
			return npc:GetPivot().Position
		end
		return Config.QuestGivers[quest.GiverID]
	end

	local function questStep()
		local profile = Game.Store.Get("Quests")
		if not profile then
			return false
		end

		local quest, state, entry = nil, nil, nil
		for _, candidate in ipairs(MainQuests) do
			local saved = profile.Entries and profile.Entries[candidate.Id]
			local current = Game.QuestLogic.GetState(candidate, saved)
			if current ~= "Claimed" and current ~= "Unavailable" then
				quest, state, entry = candidate, current, saved
				break
			end
		end
		if not quest or not mapUnlocked(quest.MapID) then
			return false
		end

		if state == "Active" then
			local step = Game.QuestLogic.GetCurrentStep(quest, entry)
			local objective = step and quest.Objectives[step]
			if not objective then
				return false
			end
			local enemyId = objective.EnemyID
			farmStep({ enemyId }, function(id)
				return id == enemyId
			end)
			local data = EnemyData[enemyId]
			local progress = string.format(
				"%s: %s %d/%d",
				quest.Title,
				data and data.DisplayName or enemyId,
				entry.Progress[enemyId] or 0,
				objective.Amount
			)
			Status.Main = function()
				return progress
			end
			return true
		end

		local position = giverPosition(quest)
		if not position then
			return false
		end
		Combat.Reset()
		Status.Main = say(state == "Ready" and "handingIn" or "accepting", quest.Title)

		local _, root = character()
		if not root then
			return true
		end
		if (root.Position - position).Magnitude > 12 then
			moveTo(position + Vector3.new(0, 2, 6), position + Vector3.new(0, 2, 0))
			return true
		end
		if os.clock() >= Quest.NextTry and State.Quest then
			local action = state == "Ready" and "ClaimFromNPC" or "AcceptFromNPC"
			local result = invoke(Game.Packets.Quests.queries.Action, { Action = action, QuestId = quest.Id })
			Quest.NextTry = os.clock() + (result and result.success and 3 or 10)
			local message = result and result.success and t(state == "Ready" and "questHanded" or "questAccepted", quest.Title)
				or (result and result.message)
				or t("questNoAnswer")
			if message ~= Quest.LastMessage then
				Quest.LastMessage = message
				notify(message)
			end
		end
		return true
	end


	local Boss = { Key = nil, Index = 0, Done = false, HopAt = 0 }

	local function giveUpBoss(reason)
		Boss.Done = true
		Combat.Reset()
		notify(reason)
	end

	local function bossStep()
		local info = Game.ServerConfig:FindFirstChild("WorldBoss")
		if not info or info:GetAttribute("State") ~= "Alive" then
			return false
		end
		local key = info:GetAttribute("EndsAt")
		if Boss.Key ~= key then
			Boss.Key, Boss.Index, Boss.Done, Boss.HopAt = key, 0, false, 0
		end
		if Boss.Done then
			return false
		end

		local bossId = Game.WorldBoss.EnemyID
		local function match(id)
			return id == bossId
		end
		for _, part in ipairs(Game.EnemyFolder:GetChildren()) do
			if targetable(part, match) then
				if Combat.IsIgnored(part) then
					giveUpBoss(t("bossNoDamage"))
					return false
				end
				Status.Main = say("bossHp", healthOf(part))
				Combat.Hit(part, 600)
				return true
			end
			if part:GetAttribute("EnemyID") == bossId and not part:GetAttribute("IsDead") and healthOf(part) > 0 then
				Combat.Reset()
				Status.Main = say("bossHp", healthOf(part))
				return true
			end
		end

		Status.Main = say("bossLooking")
		if os.clock() - Boss.HopAt < 4 then
			return true
		end
		local points = {}
		for _, spot in ipairs(Config.WorldBossSpawns) do
			if mapUnlocked(spot.MapID) then
				table.insert(points, spot.Position)
			end
		end
		Boss.Index += 1
		if Boss.Index > #points then
			giveUpBoss(t("bossLocked"))
			return false
		end
		moveTo(points[Boss.Index] + Vector3.new(0, 4, 20))
		Boss.HopAt = os.clock()
		return true
	end


	local Auto = { NextTry = 0, Fails = 0, FailsId = nil, Blocked = {}, CurrentId = nil, RetryUntil = 0, ResultAt = nil, PressedAt = 0 }
	Auto.LeftAt = 0
	Auto.Played = setmetatable({}, { __mode = "k" })

	local function myParty()
		local folder = Game.ServerConfig:FindFirstChild("Party")
		if not folder then
			return nil
		end
		local me = tostring(LocalPlayer.UserId)
		for _, party in ipairs(folder:GetChildren()) do
			if party:GetAttribute("Owner") == LocalPlayer.UserId or party:FindFirstChild(me) then
				return party
			end
		end
		return nil
	end

	local function instanceWanted()
		return Hub.Alive and State.Instance
	end

	local function waitFor(condition, seconds)
		local deadline = os.clock() + seconds
		while instanceWanted() and os.clock() < deadline do
			local value = condition()
			if value then
				return value
			end
			task.wait(0.25)
		end
		return nil
	end

	local PARTY_GAP = 1

	local function partyPause()
		task.wait(PARTY_GAP)
		return instanceWanted()
	end

	local function createRun(choice)
		local packets = Game.Packets.Party.packets
		packets.CreatePartyRequest.send({ Gamemode = choice.mode })
		local party = waitFor(myParty, 6)
		if not party or not partyPause() then
			return false
		end
		if State.Private then
			packets.SetPrivateRequest.send({ Private = true })
			if not partyPause() then
				return false
			end
		end
		packets.SelectInstanceRequest.send({ InstanceID = choice.id })
		if not waitFor(function()
			return party:GetAttribute("InstanceID") == choice.id
		end, 5) or not partyPause() then
			return false
		end
		if choice.difficulty then
			packets.SetOptionRequest.send({ Key = "Difficulty", Value = choice.difficulty })
			if not partyPause() then
				return false
			end
		end
		for _ = 1, 3 do
			packets.StartPartyRequest.send()
			local started = waitFor(function()
				return party:GetAttribute("Start")
			end, 4)
			if started or not instanceWanted() then
				break
			end
		end
		return party:GetAttribute("Start") == true
	end

	local function leaveLobby()
		local party = myParty()
		if party
			and party:GetAttribute("Owner") == LocalPlayer.UserId
			and not party:GetAttribute("Start")
			and not party:GetAttribute("Playing")
		then
			Game.Packets.Party.packets.LeavePartyRequest.send()
		end
	end

	local function cooldownLeft(instanceId)
		local cooldowns = Game.Store.Get("GamemodeCooldown")
		local readyAt = cooldowns and cooldowns[instanceId]
		return readyAt and math.max(0, readyAt - workspace:GetServerTimeNow()) or 0
	end

	local function instanceStatus(line)
		Status.Instance = function()
			return Auto.LastRun and (line() .. "\n" .. Auto.LastRun()) or line()
		end
	end

	local function usable(instanceId)
		local choice = InstanceById[instanceId]
		return choice ~= nil
			and os.clock() >= (Auto.Blocked[instanceId] or 0)
			and Game.Instances:IsUnlocked(choice.def, Game.Store.Get("UnlockedMaps"))
	end

	local function nextInstance()
		local waiting, shortest, locked = nil, math.huge, nil
		for _, id in ipairs(Options.InstanceIds) do
			if usable(id) then
				local left = cooldownLeft(id)
				if left <= 0 then
					return InstanceById[id]
				end
				if left < shortest then
					waiting, shortest = InstanceById[id], left
				end
			elseif InstanceById[id] and not Game.Instances:IsUnlocked(InstanceById[id].def, Game.Store.Get("UnlockedMaps")) then
				locked = locked or InstanceById[id]
			end
		end
		return nil, waiting, shortest, locked
	end

	local function startFailedFor(choice)
		if Auto.FailsId ~= choice.id then
			Auto.FailsId, Auto.Fails = choice.id, 0
		end
		Auto.Fails += 1
		Auto.NextTry = os.clock() + 12
		if Auto.Fails < 3 then
			return
		end
		Auto.Fails = 0
		Auto.Blocked[choice.id] = os.clock() + 300
		for _, id in ipairs(Options.InstanceIds) do
			if usable(id) then
				notify(t("startSkipped", choice.name))
				return
			end
		end
		table.clear(Auto.Blocked)
		turnOff("Instance")
		notify(t("startFailed", choice.name))
	end

	local function instanceStep(party)
		local choice, waiting, left, locked = nextInstance()
		local ownLobby = party ~= nil
			and party:GetAttribute("Owner") == LocalPlayer.UserId
			and not party:GetAttribute("Start")

		if ownLobby then
			local lobbyId = party:GetAttribute("InstanceID")
			if lobbyId and cooldownLeft(lobbyId) > 0 then
				leaveLobby()
				return choice ~= nil
			end
		end

		if not choice then
			if waiting then
				instanceStatus(say("cooldown", waiting.name, left // 60, left % 60))
			else
				instanceStatus(locked and say("locked", locked.name) or say("pickOne"))
			end
			return false
		end
		instanceStatus(say("ready", choice.name))

		if party then
			Status.Main = say("waitingParty")
			if party:GetAttribute("Owner") == LocalPlayer.UserId and not party:GetAttribute("Start") and os.clock() >= Auto.NextTry then
				Auto.NextTry = os.clock() + 12
				Game.Packets.Party.packets.StartPartyRequest.send()
			end
			return true
		end

		Combat.Reset()
		if os.clock() < Auto.NextTry or os.clock() < Auto.RetryUntil then
			Status.Main = say("nextRun", choice.name)
			return true
		end

		Status.Main = say("starting", choice.name)
		if createRun(choice) then
			Auto.Fails = 0
			Auto.NextTry = os.clock() + 6
		else
			leaveLobby()
			if instanceWanted() then
				startFailedFor(choice)
			end
		end
		return true
	end

	local function returnButton()
		local gui = LocalPlayer:FindFirstChild("PlayerGui")
		local screen = gui and gui:FindFirstChild("GameResult")
		local container = screen and screen:FindFirstChild("Container")
		if not container or not container.Visible then
			return nil
		end
		local content = container:FindFirstChild("Content")
		return content and content:FindFirstChild("ReturnButton")
	end

	local function pressButton(button)
		if type(firesignal) == "function" then
			pcall(firesignal, button.Activated)
		elseif type(getconnections) == "function" then
			pcall(function()
				for _, connection in ipairs(getconnections(button.Activated)) do
					connection:Fire()
				end
			end)
		end
	end

	function Auto.ReturnStep()
		local button = State.Instance and returnButton()
		if not button then
			Auto.ResultAt = nil
			return 0.5
		end
		Auto.ResultAt = Auto.ResultAt or os.clock()
		if os.clock() - Auto.ResultAt >= 3 and os.clock() >= Auto.RetryUntil and os.clock() - Auto.PressedAt >= 3 then
			Auto.PressedAt = os.clock()
			pressButton(button)
		end
		return 0.5
	end

	local function fightInstance(party)
		local id = tostring(party:GetAttribute("InstanceID"))
		Auto.CurrentId = id
		Auto.NextTry = os.clock() + 5
		local limit = Options.LeaveStage
		if State.Instance
			and limit > 0
			and party:GetAttribute("Gamemode") == "Dungeon"
			and (party:GetAttribute("StagesCleared") or 0) >= limit
		then
			Combat.Reset()
			Status.Main = say("leaving", limit)
			if os.clock() - Auto.LeftAt >= 5 then
				Auto.LeftAt = os.clock()
				Game.Packets.Party.packets.LeavePartyRequest.send()
			end
			return
		end
		local prefix = id .. "/"
		local enemy = Combat.Pick(function(enemyId)
			return string.sub(enemyId, 1, #prefix) == prefix
		end)
		if enemy then
			Combat.Hit(enemy, 5)
		else
			Combat.Reset()
		end
		local choice = InstanceById[id]
		Status.Main = say(
			"fight",
			choice and choice.name or id,
			tostring(party:GetAttribute("StagesCleared") or 0),
			tostring(party:GetAttribute("MaxStages") or "?"),
			tostring(party:GetAttribute("RemainingEnemies") or "?")
		)
	end


	local Gear = { Luck = false, Pending = false, LowAt = -math.huge, RetryAt = 0, Fails = 0 }

	Gear.Ready = pcall(function()
		assert(Game.Packets.Loadout.queries.Load.invoke)
	end)

	function Gear.Low(part)
		if not part or part.Parent ~= Game.EnemyFolder or part:GetAttribute("IsDead") then
			return false
		end
		local id = part:GetAttribute("EnemyID")
		if not id or not (id == Game.WorldBoss.EnemyID or isBoss(id)) then
			return false
		end
		local health, maxHealth = healthOf(part), part:GetAttribute("MaxHealth")
		return type(maxHealth) == "number"
			and maxHealth > 0
			and health > 0
			and health <= maxHealth * Options.LuckPercent / 100
	end

	function Gear.Step()
		if not Gear.Ready then
			return 5
		end
		local fighting = (State.Farm or State.Quest or State.Boss or State.Instance) and character() ~= nil
		if State.LuckSwap and fighting and Gear.Low(Combat.Target) then
			Gear.LowAt = os.clock()
		end
		local want = State.LuckSwap and Options.LuckSlot ~= Options.MainSlot and os.clock() - Gear.LowAt < 3
		if want == Gear.Luck or os.clock() < Gear.RetryAt then
			return 0.1
		end
		local slot = want and Options.LuckSlot or Options.MainSlot
		Gear.Pending = want
		local result = invoke(Game.Packets.Loadout.queries.Load, { Index = slot, Part = Options.LoadoutPart })
		Gear.Pending = false
		if result and result.success then
			Gear.Luck, Gear.Fails = want, 0
			Gear.RetryAt = os.clock() + 0.5
			Combat.Triggered = false
			Combat.HealthAt = os.clock()
			notify(t("loadoutOn", slot))
			return 0.1
		end
		Gear.Fails += 1
		Gear.RetryAt = os.clock() + 2
		if Gear.Fails >= 3 then
			Gear.Fails = 0
			notify(t("loadoutFail", slot, tostring(result and result.message or t("noAnswer"))))
			if want then
				Gear.RetryAt = os.clock() + 30
			else
				Gear.Luck = false
			end
		end
		return 0.1
	end

	pcall(function()
		local query = Game.Packets.WaifuStorage.queries.EquipBest
		local original = query.invoke
		local function hold(...)
			if Gear.Luck or Gear.Pending then
				return { success = false, message = t("equipPaused") }
			end
			return original(...)
		end
		query.invoke = hold
		onUnload(function()
			if query.invoke == hold then
				query.invoke = original
			end
		end)
	end)

	onUnload(function()
		if Gear.Luck or Gear.Pending then
			Gear.Luck = false
			task.spawn(pcall, Game.Packets.Loadout.queries.Load.invoke, { Index = Options.MainSlot, Part = Options.LoadoutPart })
		end
	end)


	local Stars = { Mine = {}, State = {}, SentAt = {}, Pending = {}, Refused = 0, Active = false }

	function Stars.Slots()
		local passes = Game.Store.Get("Passes")
		local slots = {}
		for _, key in ipairs({ "Slot1", "Slot2" }) do
			local slot = Game.AutoStars.GetSlot(key)
			if slot and Game.AutoStars.OwnsSlot(slot, passes) then
				table.insert(slots, key)
			end
		end
		return slots
	end

	function Stars.Saved(key)
		return Game.AutoStars.GetSaved(Game.Store.Get("AutoStars"), key)
	end

	function Stars.Set(key, bannerId, running)
		Stars.SentAt[key] = os.clock()
		Game.Packets.AutoStars.packets.SetSlot.send({ Slot = key, BannerID = bannerId, Running = running })
	end

	function Stars.Stop()
		for key in pairs(Stars.Mine) do
			local saved = Stars.Saved(key)
			if saved.Running or Stars.Pending[key] then
				Stars.Set(key, saved.Running and saved.BannerID or Options.BannerId, false)
			end
		end
		table.clear(Stars.Mine)
		table.clear(Stars.Pending)
	end
	onUnload(Stars.Stop)

	function Stars.Step()
		if not State.Summon then
			if next(Stars.Mine) then
				Stars.Stop()
			end
			if Stars.Active then
				Stars.Active = false
				Status.Summon = say("off")
			end
			return 0.5
		end
		Stars.Active = true
		local banner = BannerById[Options.BannerId]
		if not banner then
			Status.Summon = say("pickBanner")
			return 1
		end
		if not Game.AutoStars.IsStarOpen(banner.id, Game.Store.Get("UnlockedMaps")) then
			Status.Summon = say("locked", mapName(banner.MapID))
			return 1
		end

		local inventory = Game.Store.Get("Inventory")
		local yen = inventory and inventory.Stackable and inventory.Stackable.yen or 0
		local passes = Game.Store.Get("Passes")
		local profile = {}
		for _, key in ipairs(Game.Progression.PROFILE_KEYS) do
			profile[key] = Game.Store.Get(key)
		end
		local amount = Game.AutoStars.FullRoundAmount(passes, Game.Progression.GetMultiSummonBonus(profile))
		local cost = Game.PassEffects.GetBannerCost(banner.Price, amount, passes)
		local want = Options.KeepYen <= 0 or yen - Options.KeepYen >= cost

		local lines = {}
		for index, key in ipairs(Stars.Slots()) do
			local saved = Stars.Saved(key)
			local waited = os.clock() - (Stars.SentAt[key] or 0) > 4
			if want then
				Stars.Mine[key] = true
				if saved.Running and saved.BannerID == banner.id then
					Stars.Pending[key], Stars.Refused = nil, 0
				elseif waited then
					if Stars.Pending[key] then
						Stars.Refused += 1
					end
					Stars.Pending[key] = true
					Stars.Set(key, banner.id, true)
				end
			elseif Stars.Mine[key] and saved.Running and waited then
				Stars.Set(key, saved.BannerID, false)
			end
			table.insert(lines, { index = index, state = saved.Running and (Stars.State[key] or "Rolling") or "Idle" })
		end

		if Stars.Refused >= 3 then
			Stars.Refused = 0
			turnOff("Summon")
			Stars.Stop()
			Stars.Active = false
			Status.Summon = say("starsLocked")
			notify(t("starsLocked"))
			return 1
		end

		if not want then
			Status.Summon = say("waitingYen", yen, cost + Options.KeepYen)
		else
			Status.Summon = function()
				local text = {}
				for _, line in ipairs(lines) do
					table.insert(text, t("slotLine", line.index, t("state" .. line.state)))
				end
				return table.concat(text, "\n")
			end
		end
		return 1
	end


	local Sell = {
		Pick = { Rarity = {}, Status = {}, Trait = {} },
		Protect = {},
		ProtectDefaults = { "Limited", "Valkyrie", "Secret", "Mythical", "Legendary" },
		Count = 0,
		RetryAt = 0,
		Refused = false,
	}

	function Sell.ProtectReset()
		table.clear(Sell.Protect)
		for _, rarity in ipairs(Sell.ProtectDefaults) do
			Sell.Protect[rarity] = true
		end
	end
	Sell.ProtectReset()

	if Save.Data then
		local function fill(target, names)
			if type(names) ~= "table" then
				return
			end
			table.clear(target)
			for _, name in ipairs(names) do
				if type(name) == "string" then
					target[name] = true
				end
			end
		end
		local saved = list(Save.Data.Sell)
		for _, section in ipairs({ "Rarity", "Status", "Trait" }) do
			fill(Sell.Pick[section], saved[section])
		end
		fill(Sell.Protect, saved.Protect)
	end

	function Save.Encode()
		local function names(set)
			local out = {}
			for name in pairs(set) do
				table.insert(out, name)
			end
			table.sort(out)
			return out
		end
		local switches = {}
		for _, name in ipairs(Save.Switches) do
			switches[name] = State[name]
		end
		local options = {}
		for _, key in ipairs({ "World", "Targets", "InstanceIds", "BannerId", "KeepYen", "LuckPercent", "LuckSlot", "MainSlot", "LoadoutPart", "LeaveStage" }) do
			options[key] = Options[key]
		end
		return game:GetService("HttpService"):JSONEncode({
			Version = 1,
			Enabled = Save.Enabled,
			Language = Language,
			Switches = switches,
			Options = options,
			Sell = {
				Rarity = names(Sell.Pick.Rarity),
				Status = names(Sell.Pick.Status),
				Trait = names(Sell.Pick.Trait),
				Protect = names(Sell.Protect),
			},
		})
	end

	function Save.Write(body)
		local ok, err = pcall(function()
			for _, folder in ipairs({ "VortexHub", Save.Folder }) do
				if not isfolder(folder) then
					makefolder(folder)
				end
			end
			writefile(Save.Path, body)
		end)
		if not ok then
			warn("[AnimeValkyrie] save: " .. tostring(err))
			if not Save.Failed then
				Save.Failed = true
				notify(t("saveFailed"))
			end
		end
	end

	function Save.Step()
		if Save.Supported and Save.Enabled then
			local body = Save.Encode()
			if body ~= Save.Last then
				Save.Last = body
				Save.Write(body)
			end
		end
		return 2
	end

	function Sell.Allowed(unit)
		if unit.Equipped or unit.Locked or Game.SkinStorage.IsSkin(unit) then
			return false
		end
		local data = unit.WaifuID and Game.Waifus:GetWaifuDataByWaifuID(unit.WaifuID)
		local rarity = data and data.Rarity
		if not rarity or Sell.Protect[rarity] or not Sell.Pick.Rarity[rarity] then
			return false
		end
		for _, status in ipairs({ "Favorite", "Shiny", "Evolved" }) do
			if unit[status] and not Sell.Pick.Status[status] then
				return false
			end
		end
		local trait = unit.Traits and unit.Traits[1]
		if trait and not Sell.Pick.Trait[trait] then
			return false
		end
		return Game.Filters.MatchUnit({ Selected = Sell.Pick }, unit)
	end

	function Sell.Matching()
		local list = {}
		for guid, unit in pairs(Game.Store.Get("WaifuStorage") or {}) do
			if Sell.Allowed(unit) then
				table.insert(list, guid)
			end
		end
		return list
	end

	function Sell.Names(section, picked)
		local names = {}
		for _, part in ipairs(Game.Filters.SellSelect.Sections) do
			if part.ID == section then
				for _, option in ipairs(part.Options) do
					if picked[option.ID] then
						table.insert(names, option.Text)
					end
				end
			end
		end
		return #names > 0 and table.concat(names, ", ") or "-"
	end

	function Sell.Report(matching)
		local count, sold, refused = matching, Sell.Count, Sell.Refused
		local hasRarity = next(Sell.Pick.Rarity) ~= nil
		Status.Sell = function()
			local lines = { hasRarity and t("sellMatching", count) or t("sellNone") }
			for _, section in ipairs({ "Rarity", "Status", "Trait" }) do
				if next(Sell.Pick[section]) then
					table.insert(lines, t("sellList", Sell.Names(section, Sell.Pick[section])))
				end
			end
			table.insert(lines, t("protectList", Sell.Names("Rarity", Sell.Protect)))
			if sold > 0 then
				table.insert(lines, t("sellSold", sold))
			end
			if refused then
				table.insert(lines, t("sellFailed"))
			end
			return table.concat(lines, "\n")
		end
	end

	function Sell.Step()
		if not Game.Store.Get("WaifuStorage") then
			return 2
		end
		local list = Sell.Matching()
		if State.Sell and #list > 0 and os.clock() >= Sell.RetryAt then
			local batch = {}
			for index = 1, math.min(#list, 50) do
				batch[index] = list[index]
			end
			local result = invoke(Game.Packets.WaifuStorage.queries.Sell, { WaifuGUID = batch, Copies = {} })
			Sell.Refused = not (result and result.success)
			if Sell.Refused then
				Sell.RetryAt = os.clock() + 30
			else
				Sell.Count += #batch
				Sell.RetryAt = os.clock() + 3
			end
			list = Sell.Matching()
		end
		Sell.Report(#list)
		return 1.5
	end


	local function step()
		if not (State.Farm or State.Quest or State.Boss or State.Instance) then
			Combat.Reset()
			Status.Main = say("idle")
			return
		end
		if not character() then
			Combat.Reset()
			Status.Main = say("waitingChar")
			return
		end

		local party = myParty()
		if party and party:GetAttribute("Playing") then
			Auto.Played[party] = true
			if State.Instance or State.Farm then
				fightInstance(party)
			else
				Combat.Reset()
				Status.Main = say("inInstance")
			end
			return
		end
		if party and party:GetAttribute("Start") and not Auto.Played[party] then
			if Auto.Loading ~= party then
				Auto.Loading, Auto.LoadingAt = party, os.clock()
			end
			if os.clock() - Auto.LoadingAt < 90 then
				Combat.Reset()
				Status.Main = say("loadingRun")
				return
			end
		end
		if State.Boss and bossStep() then
			return
		end
		if State.Instance and instanceStep(party) then
			return
		end
		if State.Quest and questStep() then
			return
		end
		if State.Farm then
			farmSelected()
			return
		end
		Combat.Reset()
		if State.Quest then
			Status.Main = say("noQuest")
		elseif State.Boss then
			Status.Main = say("waitingBoss")
		else
			local instance = Status.Instance
			Status.Main = function()
				return t("raidPrefix") .. instance()
			end
		end
	end


	local Claim = { Retry = {}, Count = 0, Running = false }

	local function tryClaim(key, query, data)
		if not Hub.Alive or os.clock() < (Claim.Retry[key] or 0) then
			return
		end
		local result = invoke(query, data)
		if result and result.success then
			Claim.Count += 1
			Claim.Retry[key] = os.clock() + 10
		else
			Claim.Retry[key] = os.clock() + 300
		end
		task.wait(0.5)
	end

	local ClaimSources = {
		function(now)
			local quests = Game.Store.Get("Quests")
			if not quests then
				return
			end
			local query = Game.Packets.Quests.queries.Action
			for _, kind in ipairs({ "Daily", "Weekly" }) do
				local data = quests[kind]
				if data and data.Period == Game.PeriodicLogic.GetPeriod(kind, now) then
					for _, id in ipairs(Game.PeriodicLogic.GetClaimable(kind, data)) do
						tryClaim("quest:" .. id, query, { Action = "ClaimPeriodic", QuestId = id })
					end
					if kind == "Daily" and Game.PeriodicLogic.GetBonusState(data) == "Ready" then
						tryClaim("quest:bonus", query, { Action = "ClaimBonus", QuestId = Game.PeriodicConfig.BONUS_ID })
					end
				end
			end
		end,
		function(now)
			local data = Game.Store.Get("DailyLogin")
			if not data then
				return
			end
			local day = Game.DailyLogin.GetState(data, Game.DailyLogin.GetDayNumber(now)).NextDay
			if day then
				tryClaim("login:" .. day, Game.Packets.DailyLogin.queries.Claim, { Day = day, Track = "Free" })
			end
		end,
		function()
			local data = {}
			for _, key in ipairs(Game.Achievements.GetProfileKeys()) do
				data[key] = Game.Store.Get(key)
			end
			for _, entry in pairs(Game.Achievements.GetAllStatus(data)) do
				if entry.State == "Claimable" then
					tryClaim(
						"achievement:" .. entry.Chain.ID .. ":" .. tostring(entry.TierIndex),
						Game.Packets.Achievements.queries.Action,
						{ Action = "Claim", Id = entry.Chain.ID }
					)
				end
			end
		end,
		function()
			local kills = Game.Store.Get("EnemyKills") or {}
			local claimed = Game.Store.Get("ClaimedKillRewards") or {}
			for id, count in pairs(kills) do
				local goal = Game.Index:GetKillGoal(id)
				if goal and count >= goal and not claimed[id] and Game.Index:GetKillReward(id) then
					tryClaim("index:" .. id, Game.Packets.Index.queries.ClaimKillReward, { EnemyID = id })
				end
			end
		end,
		function(now)
			for _, mail in pairs(Game.Store.Get("Inbox") or {}) do
				if mail.Rewards and next(mail.Rewards) and not mail.Claimed and (not mail.ExpiresAt or mail.ExpiresAt > now) then
					tryClaim("inbox", Game.Packets.Inbox.queries.ClaimAll, nil)
					return
				end
			end
		end,
		function()
			local data = Game.Store.Get("StarPass")
			if data and Game.StarPass.CountReady(data) > 0 then
				tryClaim("starpass", Game.Packets.StarPass.queries.Action, { Action = "ClaimAll" })
			end
		end,
	}

	local function claimAll()
		if Claim.Running then
			return
		end
		Claim.Running = true
		local now = workspace:GetServerTimeNow()
		local failed = nil
		for index, source in ipairs(ClaimSources) do
			if not Hub.Alive then
				break
			end
			local ok, err = pcall(source, now)
			if not ok then
				failed = "source " .. index .. ": " .. tostring(err)
			end
		end
		Claim.Running = false
		local count = Claim.Count
		Status.Claim = function()
			return t("claimed", count) .. (failed and ("\n" .. t("claimProblem", failed)) or "")
		end
	end


	local function teleport(query, data, label)
		local result = invoke(query, data)
		notify(t(result and result.success and "teleported" or "teleportRefused", label))
	end

	local MapLabels, MapByLabel = {}, {}
	local PointLabels, PointByLabel = {}, {}
	for _, map in ipairs(MapList) do
		table.insert(MapLabels, map.DisplayName)
		MapByLabel[map.DisplayName] = map.MapID
		local keys = {}
		for key in pairs(Game.TeleportPoints[map.MapID] or {}) do
			table.insert(keys, key)
		end
		table.sort(keys, function(a, b)
			if (a == "Event") ~= (b == "Event") then
				return b == "Event"
			end
			return a < b
		end)
		for _, key in ipairs(keys) do
			local label = map.DisplayName .. " | " .. key
			table.insert(PointLabels, label)
			PointByLabel[label] = { MapID = map.MapID, Key = key }
		end
	end


	local Rejoin = Game.Packets.AntiAfk.packets.Rejoin
	local originalRejoin = Rejoin.send

	local function setAntiAfk(enabled)
		State.AntiAfk = enabled
		Rejoin.send = enabled and function() end or originalRejoin
	end

	setAntiAfk(State.AntiAfk)
	onUnload(function()
		Rejoin.send = originalRejoin
	end)

	local idled = LocalPlayer.Idled:Connect(function()
		if State.AntiAfk then
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end
	end)
	onUnload(function()
		idled:Disconnect()
	end)


	local showcasePlay = nil
	pcall(function()
		local showcase = require(LocalPlayer.PlayerScripts:WaitForChild("Controllers", 10):WaitForChild("SummonShowcase", 10))
		local original = showcase.Play
		local function play(options)
			local keep = type(options) == "table" and options.KeepGui
			if State.SkipCutscene and keep and keep.Name == "StarBanner" and options.OnFinished then
				task.defer(options.OnFinished)
				return
			end
			return original(options)
		end
		showcase.Play = play
		showcasePlay = original
		onUnload(function()
			if showcase.Play == play then
				showcase.Play = original
			end
		end)
	end)


	local UNIT_WARP_SPEED = 2000
	local unitSpeeds = setmetatable({}, { __mode = "k" })
	local unitWarpReady = false
	pcall(function()
		local controllers = LocalPlayer.PlayerScripts:WaitForChild("Controllers", 10)
		local movement = require(controllers:WaitForChild("WaifuClientRender", 10):WaitForChild("WaifuMovementModule", 10))
		local original = movement.ApplyMovement
		local function apply(self, character, units, ...)
			if character == LocalPlayer.Character then
				for _, unit in ipairs(units) do
					if State.UnitWarp then
						if unit.WalkSpeed ~= UNIT_WARP_SPEED then
							unitSpeeds[unit] = unit.WalkSpeed
							unit.WalkSpeed = UNIT_WARP_SPEED
						end
					elseif unitSpeeds[unit] then
						unit.WalkSpeed = unitSpeeds[unit]
						unitSpeeds[unit] = nil
					end
				end
			end
			return original(self, character, units, ...)
		end
		movement.ApplyMovement = apply
		unitWarpReady = true
		onUnload(function()
			if movement.ApplyMovement == apply then
				movement.ApplyMovement = original
			end
			for unit, speed in pairs(unitSpeeds) do
				unit.WalkSpeed = speed
			end
			table.clear(unitSpeeds)
		end)
	end)


	onUnload(Game.Packets.AutoStars.packets.SlotState.listen(function(info)
		Stars.State[info.Slot] = info.State
	end))

	local votedFor = nil
	onUnload(Game.Packets.Party.packets.RetryState.listen(function(info)
		if not info.Open then
			Auto.RetryUntil = 0
			return
		end
		if not instanceWanted() or info.Voted or votedFor == info.EndsAt then
			return
		end
		votedFor = info.EndsAt
		local ready = nextInstance()
		local again = State.Retry and (ready == nil or ready.id == Auto.CurrentId)
		if again then
			Auto.RetryUntil = os.clock() + math.max(0, info.EndsAt - workspace:GetServerTimeNow()) + 5
		end
		Game.Packets.Party.packets.RetryVote.send({ Yes = again })
	end))

	onUnload(Game.Packets.Party.packets.GameResult.listen(function(result)
		local first = say(
			"lastRun",
			tostring(result.Gamemode),
			tostring(result.State),
			tostring(result.Stage or "-")
		)
		local drops = 0
		for _, player in ipairs(result.Players or {}) do
			if player.UserId == LocalPlayer.UserId then
				drops = #(player.Drops or {})
			end
		end
		local second = say("rewardLine", drops, tostring(result.RewardPercent or "-"))
		Auto.LastRun = function()
			return first() .. "\n" .. second()
		end
		Status.Instance = Auto.LastRun
	end))


	stage = "สร้างหน้าต่าง"

	local UI = createUI({
		title = Config.Title,
		player = LocalPlayer,
		toggleKey = Config.ToggleKey,
		text = { search = say("search"), closeTitle = say("closeTitle"), closeAsk = say("closeAsk"), cancel = say("cancel") },
		onClose = unload,
	})
	onUnload(UI.Destroy)

	notify = function(content)
		if Hub.Alive then
			UI.Notify(Config.Title, content)
		end
	end

	local function addToggle(section, name, titleKey, descKey)
		Toggles[name] = section:Toggle({
			title = say(titleKey),
			desc = descKey and say(descKey),
			value = State[name],
			callback = function(value)
				State[name] = value
				if value and name == "Instance" then
					Auto.Fails = 0
					table.clear(Auto.Blocked)
				end
				if not value and (name == "Farm" or name == "Quest" or name == "Boss" or name == "Instance") then
					Combat.Reset()
				end
			end,
		})
	end

	local function addDropdown(section, config, titleKey, descKey)
		config.title = say(titleKey)
		config.desc = descKey and say(descKey)
		return section:Dropdown(config)
	end

	local function addButton(section, titleKey, textKey, callback, danger)
		return section:Button({ title = say(titleKey), text = say(textKey), callback = callback, danger = danger })
	end

	local function addStatus(section, key)
		return section:Text({
			title = say("status"),
			desc = function()
				return Status[key]()
			end,
		})
	end


	local picker = nil

	local function closePicker()
		if picker then
			picker:Destroy()
			picker = nil
		end
	end
	onUnload(closePicker)

	local function pickerButton(parent, properties)
		local button = rounded(make("TextButton", {
			Text = "",
			AutoButtonColor = true,
			BackgroundColor3 = Color3.fromHex("#2c2c2e"),
			BorderSizePixel = 0,
		}, parent), 9)
		for key, value in pairs(properties) do
			button[key] = value
		end
		return button
	end

	local function label(parent, text, size, properties)
		local item = make("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.FredokaOne,
			Text = text,
			TextSize = size,
			TextColor3 = Color3.new(1, 1, 1),
		}, parent)
		for key, value in pairs(properties or {}) do
			item[key] = value
		end
		return item
	end

	local function openPicker(titleKey, sections, picks, protecting)
		closePicker()
		picker = make("ScreenGui", { Name = "AnimeValkyriePicker", ResetOnSpawn = false, DisplayOrder = 999998, IgnoreGuiInset = true })
		local shade = make("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.45,
			AutoButtonColor = false,
			Text = "",
			Modal = true,
		}, picker)
		local panel = rounded(make("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(420, protecting and 300 or 530),
			BackgroundColor3 = Color3.fromHex("#1c1c1e"),
			AutoButtonColor = false,
			Text = "",
		}, shade), 14)
		make("UIStroke", { Color = Color3.fromHex("#48484a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)
		local view = workspace.CurrentCamera.ViewportSize
		make("UIScale", { Scale = math.clamp(math.min((view.X - 30) / 420, (view.Y - 70) / 530), 0.4, 1) }, panel)

		label(panel, t(titleKey), 24, { Position = UDim2.fromOffset(40, 8), Size = UDim2.new(1, -80, 0, 30) })
		local close = rounded(make("TextButton", {
			Position = UDim2.fromOffset(14, 14),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = Color3.fromHex("#ff5f57"),
			Text = "",
			BorderSizePixel = 0,
		}, panel), 7)
		close.Activated:Connect(closePicker)

		local list = make("ScrollingFrame", {
			Position = UDim2.fromOffset(12, 46),
			Size = UDim2.new(1, -24, 1, -112),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, panel)
		make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, list)

		local doneText = nil
		local ticks = {}
		local function refresh()
			for _, tick in ipairs(ticks) do
				tick.stroke.Color = picks[tick.section][tick.id] and Game.Filters.Config.TickedColor or Color3.fromHex("#48484a")
				tick.stroke.Thickness = picks[tick.section][tick.id] and 2.5 or 1
				if tick.section == "Rarity" and not protecting then
					tick.name.Text = tick.text .. (Sell.Protect[tick.id] and " 🔒" or "")
				end
			end
			local matching = #Sell.Matching()
			Sell.Report(matching)
			doneText.Text = protecting and t("donePlain") or t("done", matching)
		end

		local order = 0
		for _, part in ipairs(Game.Filters.SellSelect.Sections) do
			if table.find(sections, part.ID) then
				order += 1
				label(list, t("sec" .. part.ID), 21, {
					Size = UDim2.new(1, 0, 0, 24),
					TextColor3 = Color3.fromRGB(255, 200, 60),
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = order * 2,
				})
				local grid = make("Frame", {
					Size = UDim2.new(1, -6, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = order * 2 + 1,
				}, list)
				make("UIGridLayout", {
					CellSize = UDim2.new(0.333, -6, 0, 48),
					CellPadding = UDim2.fromOffset(7, 7),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}, grid)
				make("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 3) }, grid)
				for index, option in ipairs(part.Options) do
					local button = pickerButton(grid, { LayoutOrder = index })
					local stroke = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
					local name = label(button, option.Text, 21, { TextColor3 = option.Color or Color3.new(1, 1, 1), TextScaled = false })
					local look = option.Look and Game.Looks:FindFirstChild(option.Look)
					if look then
						look:Clone().Parent = name
					end
					table.insert(ticks, { section = part.ID, id = option.ID, stroke = stroke, name = name, text = option.Text })
					button.Activated:Connect(function()
						picks[part.ID][option.ID] = not picks[part.ID][option.ID] or nil
						refresh()
					end)
				end
			end
		end

		local reset = pickerButton(panel, {
			Position = UDim2.new(0, 14, 1, -56),
			Size = UDim2.new(0.5, -20, 0, 44),
			BackgroundColor3 = Color3.fromHex("#636366"),
		})
		label(reset, t(protecting and "defaults" or "reset"), 21)
		reset.Activated:Connect(function()
			if protecting then
				Sell.ProtectReset()
			else
				for _, section in ipairs(sections) do
					table.clear(picks[section])
				end
			end
			refresh()
		end)
		local done = pickerButton(panel, {
			Position = UDim2.new(0.5, 6, 1, -56),
			Size = UDim2.new(0.5, -20, 0, 44),
			BackgroundColor3 = Color3.fromHex("#30d158"),
		})
		doneText = label(done, "", 21)
		done.Activated:Connect(closePicker)

		refresh()
		local hidden, hui = pcall(function()
			return gethui()
		end)
		picker.Parent = hidden and hui or LocalPlayer:WaitForChild("PlayerGui")
	end


	UI.Group(say("groupOverview"))

	local FarmPage = UI.Page({ title = say("tabFarm"), icon = "swords", color = "#0a84ff" })
	local MainStatus = addStatus(FarmPage.Section(say("status"), "activity", "#ff375f"), "Main")
	local farmSection = FarmPage.Section(say("secFarm"), "swords", "#0a84ff")
	addToggle(farmSection, "Farm", "autoFarm", "autoFarmDesc")

	local function resetFarmTarget()
		Combat.Reset()
		Travel.Index = 0
		Combat.LastSeen = 0
	end

	local worldList, worldByTitle = worldItems()
	local enemyList, enemyByTitle = enemyItems(Options.World)
	local enemyDropdown = nil

	local worldValue = worldList[1]
	for _, item in ipairs(worldList) do
		if worldByTitle[item.Title] == Options.World then
			worldValue = item
		end
	end
	local enemyValue = {}
	for _, item in ipairs(enemyList) do
		if table.find(Options.Targets, enemyByTitle[item.Title]) then
			table.insert(enemyValue, item)
		end
	end

	local worldDropdown = addDropdown(farmSection, {
		items = worldList,
		value = worldValue,
		callback = function(item)
			local mapId = worldByTitle[item.Title]
			if not mapId or mapId == Options.World then
				return
			end
			Options.World = mapId
			local first = WorldEnemies[mapId] and WorldEnemies[mapId][1]
			Options.Targets = first and { first.id } or {}
			enemyList, enemyByTitle = enemyItems(mapId)
			enemyDropdown:Refresh(enemyList)
			enemyDropdown:Select({ enemyList[1] })
			resetFarmTarget()
		end,
	}, "world", "worldDesc")

	enemyDropdown = addDropdown(farmSection, {
		items = enemyList,
		value = enemyValue,
		multi = true,
		callback = function(selected)
			local targets = {}
			for _, item in ipairs(selected) do
				table.insert(targets, enemyByTitle[item.Title])
			end
			Options.Targets = targets
			resetFarmTarget()
		end,
	}, "enemies", "enemiesDesc")

	local function refreshLists()
		worldList, worldByTitle = worldItems()
		worldDropdown:Refresh(worldList)
		enemyList, enemyByTitle = enemyItems(Options.World)
		enemyDropdown:Refresh(enemyList)
	end
	UI.Bind(refreshLists)

	addToggle(farmSection, "BossFirst", "bossFirst")
	if unitWarpReady then
		addToggle(farmSection, "UnitWarp", "unitWarp", "unitWarpDesc")
	end
	local autoSection = FarmPage.Section(say("secAuto"), "target", "#ff9f0a")
	addToggle(autoSection, "Quest", "autoQuest", "autoQuestDesc")
	addToggle(autoSection, "Boss", "autoBoss", "autoBossDesc")

	if Gear.Ready then
		local gearSection = FarmPage.Section(say("secGear"), "sparkles", "#30d158")
		addToggle(gearSection, "LuckSwap", "luckSwap", "luckSwapDesc")
		local percents = { "3%", "5%", "10%", "15%", "20%", "30%" }
		addDropdown(gearSection, {
			items = percents,
			value = Options.LuckPercent .. "%",
			callback = function(value)
				Options.LuckPercent = tonumber((string.gsub(value, "%%", "")))
			end,
		}, "luckPercent")
		local teams = Game.Store.Get("UnitTeams")
		local count = math.min(10, 4 + (teams and tonumber(teams.Bought) or 0))
		local slotNames = {}
		for index = 1, math.max(count, Options.LuckSlot, Options.MainSlot) do
			table.insert(slotNames, "Loadout " .. index)
		end
		for _, entry in ipairs({ { "LuckSlot", "luckSlot" }, { "MainSlot", "mainSlot" } }) do
			addDropdown(gearSection, {
				items = slotNames,
				value = "Loadout " .. Options[entry[1]],
				callback = function(value)
					Options[entry[1]] = tonumber(string.match(value, "%d+"))
				end,
			}, entry[2])
		end
		addDropdown(gearSection, {
			items = { "All", "Units" },
			value = Options.LoadoutPart,
			callback = function(value)
				Options.LoadoutPart = value
			end,
		}, "loadoutPart", "loadoutPartDesc")
	end

	local RaidPage = UI.Page({ title = say("tabRaid"), icon = "castle", color = "#bf5af2" })
	local InstanceStatus = addStatus(RaidPage.Section(say("status"), "activity", "#ff375f"), "Instance")
	local raidSection = RaidPage.Section(say("tabRaid"), "castle", "#bf5af2")
	local pickedModes = {}
	for _, entry in ipairs(InstanceLabels) do
		if table.find(Options.InstanceIds, InstanceByLabel[entry].id) then
			table.insert(pickedModes, entry)
		end
	end
	addDropdown(raidSection, {
		items = InstanceLabels,
		value = pickedModes,
		multi = true,
		callback = function(selected)
			local ids = {}
			for _, label in ipairs(selected) do
				table.insert(ids, InstanceByLabel[label].id)
			end
			Options.InstanceIds = ids
			Auto.Fails = 0
			table.clear(Auto.Blocked)
		end,
	}, "mode", "modeDesc")
	addToggle(raidSection, "Instance", "autoRaid", "autoRaidDesc")
	addToggle(raidSection, "Retry", "autoRetry", "autoRetryDesc")
	addToggle(raidSection, "Private", "private", "privateDesc")
	local leaveInput = raidSection:Input({
		title = say("leaveStage"),
		desc = say("leaveStageDesc"),
		placeholder = "0",
		callback = function(value)
			local text = (string.gsub(value, "%s", ""))
			if text == "" then
				Options.LeaveStage = 0
			elseif string.match(text, "^%d+$") then
				Options.LeaveStage = math.min(tonumber(text), 100000)
			end
			return Options.LeaveStage > 0 and tostring(Options.LeaveStage) or ""
		end,
	})
	leaveInput.Box.Text = Options.LeaveStage > 0 and tostring(Options.LeaveStage) or ""

	local SummonPage = UI.Page({ title = say("tabSummon"), icon = "sparkles", color = "#ff375f" })
	local SummonStatus = addStatus(SummonPage.Section(say("status"), "activity", "#ff375f"), "Summon")
	local summonSection = SummonPage.Section(say("tabSummon"), "sparkles", "#ff375f")
	local bannerValue = BannerLabels[1]
	for entry, id in pairs(BannerByLabel) do
		if id == Options.BannerId then
			bannerValue = entry
		end
	end
	addDropdown(summonSection, {
		items = BannerLabels,
		value = bannerValue,
		callback = function(value)
			Options.BannerId = BannerByLabel[value]
			Stars.Refused = 0
		end,
	}, "banner")
	local keepInput = summonSection:Input({
		title = say("keepYen"),
		placeholder = "0",
		callback = function(value)
			local text = string.lower((string.gsub(value, "[%s,]", "")))
			local number, unit = string.match(text, "^(%d*%.?%d+)([kmb]?)$")
			if number then
				local scale = { k = 1e3, m = 1e6, b = 1e9 }
				Options.KeepYen = math.floor(tonumber(number) * (scale[unit] or 1))
			elseif text == "" then
				Options.KeepYen = 0
			end
			return Options.KeepYen > 0 and string.format("%.0f", Options.KeepYen) or ""
		end,
	})
	keepInput.Box.Text = Options.KeepYen > 0 and string.format("%.0f", Options.KeepYen) or ""
	addToggle(summonSection, "Summon", "autoStars", "autoStarsDesc")
	if showcasePlay then
		addToggle(summonSection, "SkipCutscene", "skipCutscene", "skipCutsceneDesc")
	end

	local SellPage = UI.Page({ title = say("tabSell"), icon = "coins", color = "#30d158" })
	local SellStatus = addStatus(SellPage.Section(say("status"), "activity", "#ff375f"), "Sell")
	local sellSection = SellPage.Section(say("tabSell"), "coins", "#30d158")
	addButton(sellSection, "pickSell", "choose", function()
		openPicker("pickSell", { "Rarity", "Status", "Trait" }, Sell.Pick)
	end)
	addButton(sellSection, "pickProtect", "edit", function()
		openPicker("pickProtect", { "Rarity" }, { Rarity = Sell.Protect }, true)
	end)
	addToggle(sellSection, "Sell", "autoSell", "autoSellDesc")
	SellPage.Section(say("safety"), "shield", "#ff9f0a"):Text({ title = say("safety"), desc = say("safetyDesc") })

	local RewardPage = UI.Page({ title = say("tabRewards"), icon = "gift", color = "#ff9f0a" })
	local ClaimStatus = addStatus(RewardPage.Section(say("status"), "activity", "#ff375f"), "Claim")
	local rewardSection = RewardPage.Section(say("tabRewards"), "gift", "#ff9f0a")
	addToggle(rewardSection, "Claim", "autoClaim", "autoClaimDesc")
	addButton(rewardSection, "claimNow", "claim", function()
		table.clear(Claim.Retry)
		claimAll()
	end)
	rewardSection:Input({
		title = say("code"),
		placeholder = say("codePlaceholder"),
		callback = function(value)
			Options.Code = value
		end,
	})
	addButton(rewardSection, "redeem", "use", function()
		local code = string.gsub(Options.Code, "^%s*(.-)%s*$", "%1")
		if code == "" then
			notify(t("typeCode"))
			return
		end
		local result = invoke(Game.Packets.Codes.queries.Redeem, { Code = code })
		notify(result and (result.message or t(result.success and "codeOk" or "codeFailed")) or t("noAnswer"))
	end)

	local TeleportPage = UI.Page({ title = say("tabTeleport"), icon = "pin", color = "#30b0c7" })
	local teleportSection = TeleportPage.Section(say("tabTeleport"), "pin", "#30b0c7")
	local chosenMap, chosenPoint = MapLabels[1], PointLabels[1]
	addDropdown(teleportSection, {
		items = MapLabels,
		value = chosenMap,
		callback = function(label)
			chosenMap = label
		end,
	}, "map", "mapDesc")
	addButton(teleportSection, "toMap", "go", function()
		teleport(Game.Packets.Teleport.queries.TeleportToMap, { MapID = MapByLabel[chosenMap] }, chosenMap)
	end)
	addDropdown(teleportSection, {
		items = PointLabels,
		value = chosenPoint,
		callback = function(label)
			chosenPoint = label
		end,
	}, "place")
	addButton(teleportSection, "toPlace", "go", function()
		local point = PointByLabel[chosenPoint]
		if point then
			teleport(Game.Packets.Teleport.queries.TeleportToPoint, { Key = point.Key, MapID = point.MapID }, chosenPoint)
		end
	end)

	UI.Group(say("groupSystem"))
	local SettingsPage = UI.Page({ title = say("tabSettings"), icon = "settings", color = "#8e8e93" })
	local generalSection = SettingsPage.Section(say("general"), "settings", "#8e8e93")
	generalSection:Dropdown({
		title = "ภาษา / Language",
		items = { "ไทย", "English" },
		value = Language == "en" and "English" or "ไทย",
		callback = function(label)
			Language = label == "English" and "en" or "th"
			UI.Refresh()
		end,
	})
	Toggles.AntiAfk = generalSection:Toggle({ title = say("antiAfk"), desc = say("antiAfkDesc"), value = State.AntiAfk, callback = setAntiAfk })
	generalSection:Toggle({
		title = say("saveConfig"),
		desc = say(Save.Supported and "saveConfigDesc" or "saveUnsupported"),
		value = Save.Supported and Save.Enabled,
		callback = function(value)
			if not Save.Supported then
				return
			end
			Save.Enabled = value
			Save.Last = nil
			if value then
				Save.Step()
			else
				Save.Write('{"Version":1,"Enabled":false}')
			end
		end,
	})
	generalSection:Text({ title = say("showHide"), desc = say("showHideDesc", Config.ToggleKey.Name) })
	addButton(generalSection, "unload", "close", unload, true)

	UI.Show(FarmPage)


	local function loop(body)
		task.spawn(function()
			local lastError = nil
			while Hub.Alive do
				local ok, delayOrError = pcall(body)
				if ok then
					task.wait(delayOrError or 0.1)
				else
					release()
					if delayOrError ~= lastError then
						lastError = delayOrError
						warn("[AnimeValkyrie] " .. tostring(delayOrError))
					end
					task.wait(1)
				end
			end
		end)
	end

	loop(function()
		step()
		return 0.1
	end)

	loop(Stars.Step)
	loop(Sell.Step)
	loop(Auto.ReturnStep)
	loop(Gear.Step)

	if Save.Supported and Save.Enabled then
		Save.Last = Save.Encode()
	end
	loop(Save.Step)
	onUnload(Save.Step)

	loop(function()
		if State.Claim then
			claimAll()
			return 10
		end
		return 1
	end)

	local shown = {}
	local function show(element, key)
		local value = Status[key]()
		if shown[key] ~= value then
			shown[key] = value
			element:SetDesc(value)
		end
	end

	local unlockedShown = nil
	loop(function()
		local unlocked = ""
		for _, map in ipairs(MapList) do
			unlocked ..= mapUnlocked(map.MapID) and "1" or "0"
		end
		if unlockedShown ~= unlocked then
			unlockedShown = unlocked
			refreshLists()
		end
		show(MainStatus, "Main")
		show(InstanceStatus, "Instance")
		show(SummonStatus, "Summon")
		show(SellStatus, "Sell")
		show(ClaimStatus, "Claim")
		return 0.5
	end)

	return {
		Unload = unload,
		State = State,
		Options = Options,
		Status = Status,
		Toggles = Toggles,
		UI = UI,
	}
end

pcall(function()
	game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Anime Valkyrie", Text = "กำลังโหลด...", Duration = 5 })
end)
task.delay(60, function()
	if not finished then
		showProblem("ผ่านไป 60 วินาทียังโหลดไม่เสร็จ ค้างตอน" .. stage)
	end
end)

local ok, result = xpcall(start, debug.traceback)
finished = true
if not ok then
	pcall(function()
		local cleanup = getgenv().__AnimeValkyrieUnload
		if cleanup then
			cleanup()
		end
	end)
	showProblem("สคริปต์พังตอน" .. stage .. ":\n" .. tostring(result))
	return nil
end
return result
