local TweenService = game:GetService("TweenService")

local MovementController = {}
MovementController.__index = MovementController

function MovementController.new(renderer, config)
    local self = setmetatable({
        Renderer = renderer,
        Config = config,
        Active = false,
        Destroyed = false,
        CurrentTween = nil,
        ViewportConnection = nil
    }, MovementController)

    local camera = workspace.CurrentCamera
    if camera then
        self.ViewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if self.CurrentTween then
                self.CurrentTween:Cancel()
                self.CurrentTween = nil
            end
        end)
    end

    return self
end

function MovementController:_insideSafeZone(x, y)
    for _, zone in ipairs(self.Config.SafeZones or {}) do
        if x >= zone.MinX and x <= zone.MaxX and y >= zone.MinY and y <= zone.MaxY then
            return true
        end
    end
    return false
end

function MovementController:_randomPoint()
    local rect = self.Config.RoamRect
    local camera = workspace.CurrentCamera
    if not camera then
        return nil
    end

    local viewport = camera.ViewportSize
    local rootSize = self.Renderer.Root.AbsoluteSize
    local padding = self.Config.Movement.Padding
    local minX = math.max(padding + rootSize.X * 0.5, viewport.X * rect.MinX)
    local maxX = math.min(viewport.X - padding - rootSize.X * 0.5, viewport.X * rect.MaxX)
    local minY = math.max(padding + rootSize.Y * 0.5, viewport.Y * rect.MinY)
    local maxY = math.min(viewport.Y - padding - rootSize.Y * 0.5, viewport.Y * rect.MaxY)

    if maxX <= minX or maxY <= minY then
        return nil
    end

    for _ = 1, 16 do
        local x = math.random(math.floor(minX), math.floor(maxX))
        local y = math.random(math.floor(minY), math.floor(maxY))
        local normalizedX = x / viewport.X
        local normalizedY = y / viewport.Y
        if not self:_insideSafeZone(normalizedX, normalizedY) then
            return Vector2.new(x, y)
        end
    end

    return nil
end

function MovementController:MoveTo(point, duration)
    if self.Destroyed or not point then
        return false
    end
    if self.CurrentTween then
        self.CurrentTween:Cancel()
        self.CurrentTween = nil
    end

    local root = self.Renderer.Root
    local currentCenter = root.AbsolutePosition + root.AbsoluteSize * 0.5
    local direction = point.X >= currentCenter.X and 1 or -1
    local goal = UDim2.fromOffset(point.X, point.Y)
    root.AnchorPoint = Vector2.new(0.5, 0.5)

    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        local half = root.AbsoluteSize * 0.5
        local minX = math.min(half.X + 8, viewport.X * 0.5)
        local minY = math.min(half.Y + 8, viewport.Y * 0.5)
        local maxX = math.max(minX, viewport.X - half.X - 8)
        local maxY = math.max(minY, viewport.Y - half.Y - 8)
        local x = math.clamp(point.X, minX, maxX)
        local y = math.clamp(point.Y, minY, maxY)
        goal = UDim2.fromOffset(x, y)
    end

    root.Rotation = math.clamp(direction * 1.2, -1.2, 1.2)
    self.CurrentTween = TweenService:Create(
        root,
        TweenInfo.new(duration or 3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        {
            Position = goal,
            Rotation = 0
        }
    )
    self.CurrentTween:Play()
    return true
end

function MovementController:Start()
    if self.Active or self.Destroyed or not self.Config.Movement.Enabled or self.Config.Performance.ReducedMotion then
        return
    end
    self.Active = true
    task.spawn(function()
        while self.Active and not self.Destroyed do
            task.wait(math.random(
                self.Config.Movement.MinWait,
                self.Config.Movement.MaxWait
            ))
            if not self.Active or self.Destroyed then
                break
            end
            if self.Config.Performance.PauseWhenHidden and not self.Renderer:IsVisible() then
                continue
            end
            local point = self:_randomPoint()
            if point then
                local duration = self.Config.Movement.MinDuration
                    + math.random() * (self.Config.Movement.MaxDuration - self.Config.Movement.MinDuration)
                self:MoveTo(point, duration)
            end
        end
    end)
end

function MovementController:Stop()
    self.Active = false
    if self.CurrentTween then
        self.CurrentTween:Cancel()
        self.CurrentTween = nil
    end
end

function MovementController:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self:Stop()
    if self.ViewportConnection then
        self.ViewportConnection:Disconnect()
        self.ViewportConnection = nil
    end
end

return MovementController