local Config = require(script.Parent.Config)
local CharacterRenderer = require(script.Parent.CharacterRenderer)
local AnimationController = require(script.Parent.AnimationController)
local MovementController = require(script.Parent.MovementController)
local InteractionController = require(script.Parent.InteractionController)
local PersonalityController = require(script.Parent.PersonalityController)
local DialogueUI = require(script.Parent.DialogueUI)
local LocalResponseSystem = require(script.Parent.LocalResponseSystem)

local Mika = {}
Mika.__index = Mika

local function copyValue(value)
    if type(value) ~= "table" then
        return value
    end
    local result = {}
    for key, item in pairs(value) do
        result[key] = copyValue(item)
    end
    return result
end

local function merge(target, source)
    if type(source) ~= "table" then
        return target
    end
    for key, value in pairs(source) do
        if type(value) == "table" and type(target[key]) == "table" then
            merge(target[key], value)
        else
            target[key] = value
        end
    end
    return target
end

local function boundedNumber(value, fallback, minimum, maximum)
    local number = tonumber(value)
    if not number or number ~= number or number == math.huge or number == -math.huge then
        return fallback
    end
    return math.clamp(number, minimum, maximum)
end

local settingsPath = "MATRIXHUB/MikaSettings.json"

local function getExecutorFunction(name)
    local environment = _G
    if type(getgenv) == "function" then
        local ok, result = pcall(getgenv)
        if ok and type(result) == "table" then
            environment = result
        end
    end
    local candidate = environment and environment[name]
    if type(candidate) == "function" then
        return candidate
    end
    candidate = _G and _G[name]
    if type(candidate) == "function" then
        return candidate
    end
    return nil
end

local function loadInteractionSetting()
    local read = getExecutorFunction("readfile")
    if not read then
        return nil
    end
    local ok, raw = pcall(read, settingsPath)
    if not ok or type(raw) ~= "string" then
        return nil
    end
    local decodedOk, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(raw)
    end)
    if decodedOk and type(data) == "table" and type(data.InteractionEnabled) == "boolean" then
        return data.InteractionEnabled
    end
    return nil
end

local function saveInteractionSetting(enabled)
    local write = getExecutorFunction("writefile")
    if not write then
        return
    end
    local makeFolder = getExecutorFunction("makefolder")
    local isFolder = getExecutorFunction("isfolder")
    if makeFolder and (not isFolder or not isFolder("MATRIXHUB")) then
        pcall(makeFolder, "MATRIXHUB")
    end
    pcall(write, settingsPath, game:GetService("HttpService"):JSONEncode({
        InteractionEnabled = enabled == true
    }))
end

local function normalizeConfig(config)
    if type(config.Name) ~= "string" or config.Name == "" then
        config.Name = Config.Name
    else
        config.Name = string.sub(config.Name, 1, 24)
    end
    if type(config.Image) ~= "string" then
        config.Image = "rbxassetid://0"
    end
    if type(config.HairImage) ~= "string" then
        config.HairImage = ""
    end
    if type(config.ExpressionImages) ~= "table" then
        config.ExpressionImages = {}
    end
    for state, image in pairs(config.ExpressionImages) do
        if type(state) ~= "string" or type(image) ~= "string" then
            config.ExpressionImages[state] = nil
        end
    end
    if typeof(config.Size) ~= "UDim2" or config.Size.X.Scale ~= 0 or config.Size.Y.Scale ~= 0 then
        config.Size = Config.Size
    else
        config.Size = UDim2.fromOffset(
            boundedNumber(config.Size.X.Offset, 154, 80, 240),
            boundedNumber(config.Size.Y.Offset, 214, 120, 300)
        )
    end
    if typeof(config.StartPosition) ~= "UDim2" then
        config.StartPosition = Config.StartPosition
    else
        local start = config.StartPosition
        config.StartPosition = UDim2.new(
            boundedNumber(start.X.Scale, 0.82, 0, 1),
            boundedNumber(start.X.Offset, 0, -500, 500),
            boundedNumber(start.Y.Scale, 0.72, 0, 1),
            boundedNumber(start.Y.Offset, 0, -500, 500)
        )
    end
    if typeof(config.Accent) ~= "Color3" then
        config.Accent = Config.Accent
    end
    if typeof(config.AccentSoft) ~= "Color3" then
        config.AccentSoft = Config.AccentSoft
    end
    if typeof(config.Gold) ~= "Color3" then
        config.Gold = Config.Gold
    end
    if typeof(config.Panel) ~= "Color3" then
        config.Panel = Config.Panel
    end
    if typeof(config.PanelSoft) ~= "Color3" then
        config.PanelSoft = Config.PanelSoft
    end
    if typeof(config.Text) ~= "Color3" then
        config.Text = Config.Text
    end
    if typeof(config.Muted) ~= "Color3" then
        config.Muted = Config.Muted
    end

    if type(config.RoamRect) ~= "table" then
        config.RoamRect = copyValue(Config.RoamRect)
    end
    local rect = config.RoamRect
    rect.MinX = boundedNumber(rect.MinX, Config.RoamRect.MinX, 0, 0.95)
    rect.MaxX = boundedNumber(rect.MaxX, Config.RoamRect.MaxX, 0.05, 1)
    rect.MinY = boundedNumber(rect.MinY, Config.RoamRect.MinY, 0, 0.95)
    rect.MaxY = boundedNumber(rect.MaxY, Config.RoamRect.MaxY, 0.05, 1)
    if rect.MinX >= rect.MaxX or rect.MinY >= rect.MaxY then
        config.RoamRect = copyValue(Config.RoamRect)
    end

    if type(config.SafeZones) ~= "table" then
        config.SafeZones = {}
    end
    local safeZones = {}
    for _, zone in ipairs(config.SafeZones) do
        if type(zone) == "table" then
            local minX = tonumber(zone.MinX)
            local maxX = tonumber(zone.MaxX)
            local minY = tonumber(zone.MinY)
            local maxY = tonumber(zone.MaxY)
            if minX and maxX and minY and maxY
                and minX >= 0 and maxX <= 1 and minX < maxX
                and minY >= 0 and maxY <= 1 and minY < maxY then
                table.insert(safeZones, {
                    MinX = minX,
                    MaxX = maxX,
                    MinY = minY,
                    MaxY = maxY
                })
            end
        end
    end
    config.SafeZones = safeZones

    if type(config.Movement) ~= "table" then
        config.Movement = copyValue(Config.Movement)
    end
    config.Movement.MinWait = math.floor(boundedNumber(config.Movement.MinWait, 8, 3, 60))
    config.Movement.MaxWait = math.floor(boundedNumber(config.Movement.MaxWait, 17, config.Movement.MinWait, 120))
    config.Movement.MinDuration = boundedNumber(config.Movement.MinDuration, 2.8, 0.5, 12)
    config.Movement.MaxDuration = boundedNumber(config.Movement.MaxDuration, 5.5, config.Movement.MinDuration, 18)
    config.Movement.Padding = math.floor(boundedNumber(config.Movement.Padding, 12, 0, 80))
    config.Movement.Enabled = config.Movement.Enabled ~= false

    if type(config.Animation) ~= "table" then
        config.Animation = copyValue(Config.Animation)
    end
    config.Animation.MinIdleWait = math.floor(boundedNumber(config.Animation.MinIdleWait, 4, 2, 30))
    config.Animation.MaxIdleWait = math.floor(boundedNumber(config.Animation.MaxIdleWait, 9, config.Animation.MinIdleWait, 60))
    config.Animation.Enabled = config.Animation.Enabled ~= false

    if type(config.Interaction) ~= "table" then
        config.Interaction = copyValue(Config.Interaction)
    end
    config.Interaction.DragThreshold = boundedNumber(config.Interaction.DragThreshold, 8, 3, 30)
    config.Interaction.Enabled = config.Interaction.Enabled ~= false
    config.Interaction.DragEnabled = config.Interaction.DragEnabled ~= false

    if type(config.Dialogue) ~= "table" then
        config.Dialogue = copyValue(Config.Dialogue)
    end
    config.Dialogue.Width = math.floor(boundedNumber(config.Dialogue.Width, 286, 180, 420))
    config.Dialogue.Height = math.floor(boundedNumber(config.Dialogue.Height, 310, 180, 560))
    config.Dialogue.MaxMessages = math.floor(boundedNumber(config.Dialogue.MaxMessages, 12, 4, 30))
    config.Dialogue.TypeSpeed = boundedNumber(config.Dialogue.TypeSpeed, 0.012, 0.004, 0.05)
    config.Dialogue.Enabled = config.Dialogue.Enabled ~= false

    if type(config.Performance) ~= "table" then
        config.Performance = copyValue(Config.Performance)
    end
    config.Performance.PauseWhenHidden = config.Performance.PauseWhenHidden ~= false
    config.Performance.ReducedMotion = config.Performance.ReducedMotion == true

    if config.OnQuestion ~= nil and type(config.OnQuestion) ~= "function" then
        config.OnQuestion = nil
    end
    if config.OnMoodChanged ~= nil and type(config.OnMoodChanged) ~= "function" then
        config.OnMoodChanged = nil
    end
    if config.OnInteraction ~= nil and type(config.OnInteraction) ~= "function" then
        config.OnInteraction = nil
    end

    return config
end

function Mika.new(overrides)
    local config = normalizeConfig(merge(copyValue(Config), overrides or {}))
    local savedInteraction = loadInteractionSetting()
    if savedInteraction ~= nil then
        config.Interaction.Enabled = savedInteraction
    end
    config.OnInteractionChanged = saveInteractionSetting
    local registry = _G
    if type(getgenv) == "function" then
        local ok, environment = pcall(getgenv)
        if ok and type(environment) == "table" then
            registry = environment
        end
    end
    local previous = registry.__MATRIXHUB_MIKA_INSTANCE
    if type(previous) == "table" and type(previous.Destroy) == "function" then
        pcall(previous.Destroy, previous)
    end

    local self = setmetatable({
        Config = config,
        Started = false,
        Destroyed = false,
        Registry = registry
    }, Mika)

    self.Renderer = CharacterRenderer.new(config)
    self.Animation = AnimationController.new(self.Renderer, config)
    self.Movement = MovementController.new(self.Renderer, config)
    self.Personality = PersonalityController.new(self.Animation, config)
    self.Responses = LocalResponseSystem.new()
    self.Responses:SetHandler(config.OnQuestion)
    self.Dialogue = nil
    if config.Dialogue.Enabled then
        self.Dialogue = DialogueUI.new(self.Renderer, config, self.Animation, self.Responses)
    end

    self.Interaction = InteractionController.new(
        self.Renderer,
        self.Animation,
        self.Movement,
        config,
        {
            OnSelect = function()
                if self.Destroyed then
                    return
                end
                self.Personality:ReactToInteraction()
                if self.Dialogue then
                    self.Dialogue:Open()
                end
            end,
            OnHotkey = function()
                if not self.Destroyed and self.Dialogue then
                    self.Dialogue:Toggle()
                end
            end,
            OnDragStart = function()
                if not self.Destroyed then
                    self.Personality:SetMood("surprised")
                end
            end,
            OnDragEnd = function()
                if not self.Destroyed then
                    self.Personality:SetMood("happy")
                end
            end
        }
    )

    registry.__MATRIXHUB_MIKA_INSTANCE = self
    return self
end

function Mika:Start()
    if self.Destroyed or self.Started then
        return false
    end
    self.Started = true
    if self.Config.Animation.Enabled then
        self.Animation:Start()
    end
    return true
end

function Mika:OpenDialogue()
    if self.Dialogue then
        self.Dialogue:Open()
    end
end

function Mika:CloseDialogue()
    if self.Dialogue then
        self.Dialogue:Close()
    end
end

function Mika:SetVisible(visible)
    if self.Destroyed or not self.Renderer then
        return
    end
    local shouldShow = visible == true
    self.Renderer:SetVisible(shouldShow)
    if not shouldShow then
        if self.Dialogue then
            self.Dialogue:Close()
        end
        if self.Config.Performance.PauseWhenHidden then
            self.Movement:Stop()
            self.Animation:Stop()
        end
    elseif self.Started and self.Config.Performance.PauseWhenHidden then
        self.Animation:SetState("idle")
        if self.Config.Animation.Enabled then
            self.Animation:Start()
        end
        if self.Config.Movement.Enabled then
            self.Movement:Start()
        end
    end
end

function Mika:SetImage(image)
    if self.Destroyed or type(image) ~= "string" or image == "" then
        return false
    end
    self.Config.Image = image
    self.Renderer.Character.Image = image
    return true
end

function Mika:SetExpressionImage(state, image)
    if self.Destroyed or type(state) ~= "string" or type(image) ~= "string" or image == "" then
        return false
    end
    self.Config.ExpressionImages[state] = image
    if self.Animation.CurrentState == state and self.Renderer.Character.Parent then
        self.Renderer.Character.Image = image
    end
    return true
end

function Mika:SetResponseHandler(handler)
    return self.Responses:SetHandler(handler)
end

function Mika:AddKnowledge(question, answer)
    return self.Responses:AddKnowledge(question, answer)
end

function Mika:SetMood(mood)
    self.Personality:SetMood(mood)
end

function Mika:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    if self.Registry and self.Registry.__MATRIXHUB_MIKA_INSTANCE == self then
        self.Registry.__MATRIXHUB_MIKA_INSTANCE = nil
    end
    if self.Interaction then
        self.Interaction:Destroy()
    end
    if self.Movement then
        self.Movement:Destroy()
    end
    if self.Animation then
        self.Animation:Destroy()
    end
    if self.Personality then
        self.Personality:Destroy()
    end
    if self.Dialogue then
        self.Dialogue:Destroy()
    end
    if self.Responses then
        self.Responses:Destroy()
    end
    if self.Renderer then
        self.Renderer:Destroy()
    end
end

return Mika