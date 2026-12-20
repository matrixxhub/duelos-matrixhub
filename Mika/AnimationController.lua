local TweenService = game:GetService("TweenService")

local AnimationController = {}
AnimationController.__index = AnimationController

function AnimationController.new(renderer, config)
    return setmetatable({
        Renderer = renderer,
        Config = config,
        Active = false,
        Destroyed = false,
        CurrentState = "idle",
        ActiveTweens = {}
    }, AnimationController)
end

function AnimationController:_tween(object, duration, properties, style, direction)
    if not object or not object.Parent then
        return
    end
    local previous = self.ActiveTweens[object]
    if previous then
        previous:Cancel()
    end
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration, style or Enum.EasingStyle.Sine, direction or Enum.EasingDirection.InOut),
        properties
    )
    self.ActiveTweens[object] = tween
    tween.Completed:Connect(function()
        if self.ActiveTweens[object] == tween then
            self.ActiveTweens[object] = nil
        end
    end)
    tween:Play()
    return tween
end

function AnimationController:SetState(state)
    if self.Destroyed or type(state) ~= "string" then
        return
    end
    self.CurrentState = state
    self.Renderer:SetExpression(state)
    if state ~= "dragging" then
        self.Renderer:SetHairTilt(0)
    end
    local root = self.Renderer.Root
    if not root or not root.Parent then
        return
    end

    local targetRotation = 0
    local targetScale = UDim2.fromScale(1, 1)
    if state == "happy" then
        targetRotation = -2
        targetScale = UDim2.fromScale(1.025, 1.025)
    elseif state == "thinking" then
        targetRotation = 1.5
    elseif state == "surprised" then
        targetRotation = -2.5
        targetScale = UDim2.fromScale(1.035, 1.035)
    elseif state == "sleepy" then
        targetRotation = 2
        targetScale = UDim2.fromScale(0.985, 0.985)
    elseif state == "annoyed" then
        targetRotation = -1.5
    elseif state == "dragging" then
        targetRotation = 0
        targetScale = UDim2.fromScale(1.04, 1.04)
    end

    self:_tween(root, 0.28, {
        Rotation = targetRotation,
        Size = UDim2.new(
            self.Config.Size.X.Scale * targetScale.X.Scale,
            self.Config.Size.X.Offset * targetScale.X.Scale,
            self.Config.Size.Y.Scale * targetScale.Y.Scale,
            self.Config.Size.Y.Offset * targetScale.Y.Scale
        )
    }, Enum.EasingStyle.Quad)
end

function AnimationController:Blink()
    if self.Destroyed or self.CurrentState ~= "idle" then
        return
    end
    local blinkImage = self.Config.ExpressionImages.blink
    if type(blinkImage) ~= "string" or blinkImage == "" then
        return
    end
    local character = self.Renderer.Character
    local idleImage = self.Config.ExpressionImages.idle or self.Config.Image
    if not character or not character.Parent then
        return
    end
    character.Image = blinkImage
    if self.Renderer.AvatarFallback then
        self.Renderer.AvatarFallback.Visible = false
    end
    task.wait(0.12)
    if not self.Destroyed and self.Renderer:IsVisible() and self.CurrentState == "idle" and character.Parent then
        character.Image = idleImage
        if self.Renderer.AvatarFallback then
            self.Renderer.AvatarFallback.Visible = idleImage == "rbxassetid://0"
        end
    end
end

function AnimationController:PlayGesture(name)
    if self.Destroyed then
        return
    end
    local root = self.Renderer.Root
    if not root or not root.Parent then
        return
    end
    if name == "wave" then
        self:_tween(root, 0.18, { Rotation = -7 }, Enum.EasingStyle.Quad)
        task.wait(0.2)
        if self.Destroyed or not self.Renderer:IsVisible() then return end
        self:_tween(root, 0.22, { Rotation = 6 }, Enum.EasingStyle.Quad)
        task.wait(0.24)
        if self.Destroyed or not self.Renderer:IsVisible() then return end
        self:_tween(root, 0.25, { Rotation = 0 }, Enum.EasingStyle.Quad)
    elseif name == "nod" then
        self:_tween(root, 0.16, { Rotation = 4 }, Enum.EasingStyle.Quad)
        task.wait(0.18)
        if self.Destroyed or not self.Renderer:IsVisible() then return end
        self:_tween(root, 0.2, { Rotation = 0 }, Enum.EasingStyle.Quad)
    elseif name == "stretch" then
        self:_tween(root, 0.35, { Size = self.Config.Size + UDim2.fromOffset(5, 8) })
        task.wait(0.4)
        if self.Destroyed or not self.Renderer:IsVisible() then return end
        self:_tween(root, 0.4, { Size = self.Config.Size })
    end
end

function AnimationController:Start()
    if self.Active or self.Destroyed or self.Config.Performance.ReducedMotion then
        return
    end
    self.Active = true
    task.spawn(function()
        while self.Active and not self.Destroyed do
            task.wait(math.random(
                self.Config.Animation.MinIdleWait,
                self.Config.Animation.MaxIdleWait
            ))
            if not self.Active or self.Destroyed then
                break
            end
            if self.Config.Performance.PauseWhenHidden and not self.Renderer:IsVisible() then
                continue
            end
            if self.CurrentState ~= "idle" then
                continue
            end
            if self.Renderer.HairLayer and math.random(1, 100) <= 35 then
                self.Renderer:SetHairTilt(math.random(-2, 2))
                task.wait(0.45)
                if self.Destroyed or not self.Renderer:IsVisible() or self.CurrentState ~= "idle" then
                    continue
                end
                self.Renderer:SetHairTilt(0)
            end
            local roll = math.random(1, 100)
            if roll <= 32 then
                self:Blink()
            elseif roll <= 48 then
                self:PlayGesture("nod")
            elseif roll <= 64 then
                self:PlayGesture("wave")
            elseif roll <= 82 then
                self:SetState("thinking")
                task.wait(math.random(1, 2))
                self:SetState("idle")
            else
                self:SetState("happy")
                task.wait(1.2)
                self:SetState("idle")
            end
        end
    end)
end

function AnimationController:Stop()
    self.Active = false
    for object, tween in pairs(self.ActiveTweens) do
        tween:Cancel()
        self.ActiveTweens[object] = nil
    end
end

function AnimationController:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self:Stop()
end

return AnimationController