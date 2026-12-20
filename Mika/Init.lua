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

function Mika.new(overrides)
    local config = merge(copyValue(Config), overrides or {})
    local self = setmetatable({
        Config = config,
        Started = false,
        Destroyed = false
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
    if self.Config.Movement.Enabled then
        self.Movement:Start()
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
    if self.Renderer then
        self.Renderer:SetVisible(visible == true)
    end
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