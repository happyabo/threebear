local ModuleBase = require("core.mvvm.module_base")
local Class = require("lib.middleclass")

local Manager = require("package.public.module.function_manager")

local ModuleCache = ModuleCache

local PlaybackModule = Class("HuZi.PlaybackModule", ModuleBase)

function PlaybackModule:initialize(...)
    ModuleBase.initialize(self, "playback_view", nil, ...)
end

function PlaybackModule:on_show(data)
    self.view:SetPlaybackData(data.msgList, data.PlaybackParam)
    self.view:StartPlayback()
end

return PlaybackModule