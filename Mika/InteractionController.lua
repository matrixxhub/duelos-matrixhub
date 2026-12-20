local UserInputService = game:GetService("UserInputService")

local InteractionController = {}
InteractionController.__index = InteractionController

function InteractionController.new(renderer, animation, movement, config, callbacks)
    local self = setmetatable({
        Renderer = renderer,
        Animation = animation,
        Movement = movement,
        Config = config,
        Callbacks = callbacks or {},
        Connections = {},
        Dragging = false,
        DragInput = nil,
        DragStart = nil,
        StartCenter = nil,
        HasMoved = false,
        SuppressActivated = false,
        Destroyed = false
    }, InteractionController)

    self:_bind()
    return self
end

function InteractionController:_connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function InteractionController:_pointerPosition(input)
    if input and input.UserInputType == Enum.UserInputType.Touch then
        return Vector2.new(input.Position.X, input.Position.Y)
    end
    return UserInputService:GetMouseLocation()
end

function InteractionController:_begin(input)
    if self.Destroyed or not self.Config.Interaction.Enabled or not self.Config.Interaction.DragEnabled then
        return
    end
    local inputType = input.UserInputType
    if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
        return
    end

    self.Dragging = true
    self.HasMoved = false
    self.DragInput = input
    self.DragStart = self:_pointerPosition(input)
    local root = self.Renderer.Root
    self.StartCenter = root.AbsolutePosition + root.AbsoluteSize * 0.5
    self.Movement:Stop()
    self.Animation:SetState("surprised")
    self.Renderer:SetHairTilt(0)

    if type(self.Callbacks.OnDragStart) == "function" then
        self.Callbacks.OnDragStart()
    end
end

function InteractionController:_update(input)
    if not self.Dragging or self.Destroyed then
        return
    end
    if self.DragInput and self.DragInput.UserInputType == Enum.UserInputType.Touch then
        if input ~= self.DragInput then
            return
        end
    elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
        return
    end

    local pointer = self:_pointerPosition(self.DragInput)
    if self.DragInput.UserInputType ~= Enum.UserInputType.Touch then
        pointer = self:_pointerPosition(input)
    end

    local delta = pointer - self.DragStart
    if delta.Magnitude >= self.Config.Interaction.DragThreshold then
        self.HasMoved = true
        self.Animation:SetState("dragging")
    end
    if not self.HasMoved then
        return
    end

    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local viewport = camera.ViewportSize
    local root = self.Renderer.Root
    local half = root.AbsoluteSize * 0.5
    local minX = math.min(half.X + 6, viewport.X * 0.5)
    local minY = math.min(half.Y + 6, viewport.Y * 0.5)
    local maxX = math.max(minX, viewport.X - half.X - 6)
    local maxY = math.max(minY, viewport.Y - half.Y - 6)
    local x = math.clamp(self.StartCenter.X + delta.X, minX, maxX)
    local y = math.clamp(self.StartCenter.Y + delta.Y, minY, maxY)
    root.Position = UDim2.fromOffset(x, y)
    root.Rotation = math.clamp(delta.X * 0.025, -7, 7)
    self.Renderer:SetHairTilt(-delta.X * 0.035)
end

function InteractionController:_finish()
    if not self.Dragging then
        return
    end
    local wasDragging = self.HasMoved
    self.Dragging = false
    self.Renderer:SetHairTilt(0)
    self.DragInput = nil
    self.DragStart = nil
    self.StartCenter = nil

    if wasDragging then
        self.SuppressActivated = true
        self.Animation:SetState("happy")
        self.Animation:PlayGesture("nod")
        if type(self.Callbacks.OnDragEnd) == "function" then
            self.Callbacks.OnDragEnd()
        end
    end

    task.delay(0.12, function()
        self.SuppressActivated = false
        if not self.Destroyed then
            self.Animation:SetState("idle")
            if self.Config.Movement.Enabled then
                self.Movement:Start()
            end
        end
    end)
end

function InteractionController:SetEnabled(enabled)
    self.Config.Interaction.Enabled = enabled == true
end

function InteractionController:_bind()
    local button = self.Renderer.Character
    self:_connect(button.InputBegan, function(input)
        self:_begin(input)
    end)
    self:_connect(UserInputService.InputChanged, function(input)
        self:_update(input)
    end)
    self:_connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            self:_finish()
        end
    end)
    self:_connect(UserInputService.InputBegan, function(input, gameProcessed)
        if self.Destroyed or gameProcessed then
            return
        end
        if input.KeyCode == Enum.KeyCode.RightShift and type(self.Callbacks.OnHotkey) == "function" then
            self.Callbacks.OnHotkey()
        end
    end)
    self:_connect(button.Activated, function()
        if self.Destroyed or not self.Config.Interaction.Enabled or self.SuppressActivated then
            return
        end
        if self.HasMoved then
            self.HasMoved = false
            return
        end
        self.Animation:SetState("happy")
        if type(self.Callbacks.OnSelect) == "function" then
            self.Callbacks.OnSelect()
        end
    end)
end

function InteractionController:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self.Dragging = false
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    table.clear(self.Connections)
end

return InteractionController