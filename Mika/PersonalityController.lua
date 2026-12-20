local PersonalityController = {}
PersonalityController.__index = PersonalityController

function PersonalityController.new(animation, config)
    return setmetatable({
        Animation = animation,
        Config = config,
        Mood = "idle",
        LastInteraction = 0,
        InteractionCount = 0,
        Destroyed = false
    }, PersonalityController)
end

function PersonalityController:SetMood(mood)
    if self.Destroyed or type(mood) ~= "string" then
        return
    end
    self.Mood = mood
    self.Animation:SetState(mood)
    if type(self.Config.OnMoodChanged) == "function" then
        task.spawn(function()
            pcall(self.Config.OnMoodChanged, mood)
        end)
    end
end

function PersonalityController:ReactToInteraction()
    if self.Destroyed then
        return
    end
    local now = os.clock()
    if now - self.LastInteraction < 1.1 then
        self.InteractionCount += 1
        if self.InteractionCount >= 4 then
            self:SetMood("annoyed")
            task.delay(2.2, function()
                if not self.Destroyed then
                    self.InteractionCount = 0
                    self:SetMood("idle")
                end
            end)
        end
        return
    end

    self.LastInteraction = now
    self.InteractionCount = math.max(0, self.InteractionCount - 1)
    self:SetMood(math.random(1, 100) <= 72 and "happy" or "surprised")
    task.delay(1.4, function()
        if not self.Destroyed and self.Mood ~= "thinking" then
            self:SetMood("idle")
        end
    end)

    if type(self.Config.OnInteraction) == "function" then
        task.spawn(function()
            pcall(self.Config.OnInteraction)
        end)
    end
end

function PersonalityController:Think()
    self:SetMood("thinking")
end

function PersonalityController:Sleep()
    self:SetMood("sleepy")
end

function PersonalityController:Destroy()
    self.Destroyed = true
end

return PersonalityController