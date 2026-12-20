local DialogueUI = {}
DialogueUI.__index = DialogueUI

local function prefixUtf8(value, maximum)
    local ok, length = pcall(utf8.len, value)
    if not ok or not length then
        return string.sub(value, 1, math.min(#value, maximum * 4))
    end
    if length <= maximum then
        return value
    end
    local nextByte = utf8.offset(value, maximum + 1)
    if not nextByte then
        return value
    end
    return string.sub(value, 1, nextByte - 1)
end

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(parent, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

function DialogueUI.new(renderer, config, animation, responseSystem)
    local self = setmetatable({
        Renderer = renderer,
        Config = config,
        Animation = animation,
        ResponseSystem = responseSystem,
        Messages = {},
        Opened = false,
        Destroyed = false,
        TypingToken = 0,
        Connections = {}
    }, DialogueUI)

    self:_build()
    return self
end

function DialogueUI:_connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function DialogueUI:_build()
    local config = self.Config
    local theme = config
    self.Panel = create("Frame", {
        Name = "MikaDialogue",
        Size = UDim2.fromOffset(config.Dialogue.Width, config.Dialogue.Height),
        BackgroundColor3 = theme.Panel,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 20
    }, self.Renderer.Gui)
    addCorner(self.Panel, 14)
    create("UIStroke", {
        Color = theme.Accent,
        Transparency = 0.62,
        Thickness = 1
    }, self.Panel)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12)
    }, self.Panel)

    self.Header = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32),
        ZIndex = 21
    }, self.Panel)

    create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -38, 1, 0),
        Text = "MIKA  /  ASISTENTE LOCAL",
        TextColor3 = theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 22
    }, self.Header)

    self.InteractionButton = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -34, 0, 0),
        Size = UDim2.fromOffset(86, 28),
        BackgroundColor3 = config.Interaction.Enabled and theme.AccentSoft or theme.PanelSoft,
        BorderSizePixel = 0,
        Text = config.Interaction.Enabled and "TOQUE ON" or "TOQUE OFF",
        TextColor3 = theme.Text,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        ZIndex = 22
    }, self.Header)
    addCorner(self.InteractionButton, 8)

    self.CloseButton = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = theme.PanelSoft,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = theme.Muted,
        TextSize = 20,
        Font = Enum.Font.Gotham,
        AutoButtonColor = true,
        ZIndex = 22
    }, self.Header)
    addCorner(self.CloseButton, 8)

    self.History = create("ScrollingFrame", {
        Name = "History",
        Position = UDim2.fromOffset(0, 40),
        Size = UDim2.new(1, 0, 1, -94),
        BackgroundColor3 = theme.PanelSoft,
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 21
    }, self.Panel)
    addCorner(self.History, 9)
    create("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8)
    }, self.History)
    self.HistoryLayout = create("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, self.History)

    self.Input = create("TextBox", {
        Name = "QuestionInput",
        Position = UDim2.new(0, 0, 1, -43),
        Size = UDim2.new(1, -48, 0, 36),
        BackgroundColor3 = theme.PanelSoft,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        PlaceholderText = "Escribe una pregunta...",
        PlaceholderColor3 = theme.Muted,
        Text = "",
        TextColor3 = theme.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 22
    }, self.Panel)
    addCorner(self.Input, 8)
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 9),
        PaddingRight = UDim.new(0, 7)
    }, self.Input)

    self.Send = create("TextButton", {
        Name = "Send",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 1, -43),
        Size = UDim2.fromOffset(40, 36),
        BackgroundColor3 = theme.AccentSoft,
        BorderSizePixel = 0,
        Text = "↑",
        TextColor3 = theme.Text,
        TextSize = 19,
        Font = Enum.Font.GothamBold,
        ZIndex = 22
    }, self.Panel)
    addCorner(self.Send, 8)

    self:_connect(self.InteractionButton.Activated, function()
        self.Config.Interaction.Enabled = not self.Config.Interaction.Enabled
        self.InteractionButton.Text = self.Config.Interaction.Enabled and "TOQUE ON" or "TOQUE OFF"
        self.InteractionButton.BackgroundColor3 = self.Config.Interaction.Enabled and self.Config.AccentSoft or self.Config.PanelSoft
        if type(self.Config.OnInteractionChanged) == "function" then
            self.Config.OnInteractionChanged(self.Config.Interaction.Enabled)
        end
    end)
    self:_connect(self.CloseButton.Activated, function()
        self:Close()
    end)
    self:_connect(self.Send.Activated, function()
        self:Submit()
    end)
    self:_connect(self.Input.FocusLost, function(enterPressed)
        if enterPressed then
            self:Submit()
        end
    end)
    self:_connect(self.Renderer.Root:GetPropertyChangedSignal("AbsolutePosition"), function()
        self:_position()
    end)
    self:_connect(self.Renderer.Root:GetPropertyChangedSignal("AbsoluteSize"), function()
        self:_position()
    end)
    local camera = workspace.CurrentCamera
    if camera then
        self:_connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
            self:_position()
        end)
    end

    self:AddMessage("Mika", "Hola. Toca mi personaje para abrir este chat. Puedes desactivar la interacción aquí; usa RightShift para volver a abrirlo.", false)
    self:_position()
end

function DialogueUI:_position()
    if not self.Panel or not self.Panel.Parent then
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local viewport = camera.ViewportSize
    local width = math.max(160, math.min(self.Config.Dialogue.Width, viewport.X - 16))
    local height = math.max(180, math.min(self.Config.Dialogue.Height, viewport.Y - 16))
    self.Panel.Size = UDim2.fromOffset(width, height)

    local root = self.Renderer.Root
    local center = root.AbsolutePosition + root.AbsoluteSize * 0.5
    local x = center.X + root.AbsoluteSize.X * 0.5 + 12
    if x + width > viewport.X - 8 then
        x = center.X - root.AbsoluteSize.X * 0.5 - width - 12
    end
    local y = math.clamp(center.Y - height * 0.5, 8, math.max(8, viewport.Y - height - 8))
    x = math.clamp(x, 8, math.max(8, viewport.X - width - 8))
    self.Panel.Position = UDim2.fromOffset(x, y)
end

function DialogueUI:AddMessage(speaker, text, animate)
    if self.Destroyed then
        return
    end
    text = prefixUtf8(tostring(text), 1200)
    local entry = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 22
    }, self.History)

    local title = create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 14),
        Text = string.upper(tostring(speaker)),
        TextColor3 = speaker == "Tú" and self.Config.Gold or self.Config.Accent,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 23
    }, entry)

    local body = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 16),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = animate and "" or tostring(text),
        TextColor3 = self.Config.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 23
    }, entry)

    table.insert(self.Messages, {
        Speaker = speaker,
        Text = text,
        Frame = entry
    })

    while #self.Messages > self.Config.Dialogue.MaxMessages do
        local old = table.remove(self.Messages, 1)
        if old.Frame then
            old.Frame:Destroy()
        end
    end

    if animate then
        self.TypingToken += 1
        local token = self.TypingToken
        task.spawn(function()
            local value = tostring(text)
            local length = utf8.len(value) or #value
            for index = 1, length do
                if self.Destroyed or token ~= self.TypingToken or not body.Parent then
                    return
                end
                local nextByte = utf8.offset(value, index + 1)
                body.Text = nextByte and string.sub(value, 1, nextByte - 1) or value
                task.wait(self.Config.Dialogue.TypeSpeed)
            end
        end)
    end

    task.defer(function()
        if self.History and self.History.Parent then
            self.History.CanvasPosition = Vector2.new(0, self.History.AbsoluteCanvasSize.Y)
        end
    end)
end

function DialogueUI:Open()
    if self.Destroyed or self.Opened then
        return
    end
    self.Opened = true
    self.Panel.Visible = true
    self:_position()
    self.Animation:SetState("thinking")
end

function DialogueUI:Close()
    if self.Destroyed or not self.Opened then
        return
    end
    self.Opened = false
    self.Panel.Visible = false
    self.Input:ReleaseFocus()
    self.Animation:SetState("idle")
end

function DialogueUI:Toggle()
    if self.Opened then
        self:Close()
    else
        self:Open()
    end
end

function DialogueUI:Submit()
    if self.Destroyed then
        return
    end
    local question = self.Input.Text
    if type(question) ~= "string" or question:match("^%s*$") then
        return
    end
    question = prefixUtf8(question, 500)
    self.Input.Text = ""
    self:AddMessage("Tú", question, false)
    self.Animation:SetState("thinking")

    task.spawn(function()
        local answer = self.ResponseSystem:Ask(question)
        if self.Destroyed then
            return
        end
        self:AddMessage("Mika", answer, true)
        self.Animation:SetState("idle")
    end)
end

function DialogueUI:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self.TypingToken += 1
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    table.clear(self.Connections)
    if self.Panel then
        self.Panel:Destroy()
    end
end

return DialogueUI