





local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
---@class roomSettingModule : ModuleBase
---@field roomSettingView RoomSettingView
local RewardModule = class("rewardModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local UnityEngine = UnityEngine
local PlayerPrefs = UnityEngine.PlayerPrefs
local ComponentUtil = ModuleCache.ComponentUtil



function RewardModule:initialize(...)
    ModuleBase.initialize(self, "reward_view", nil, ...)
end


function RewardModule:on_show(rewarData)
    self.rewardView:refreshView(rewarData)
end



function RewardModule:on_click(obj, arg)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    
    if obj == self.rewardView.btn_Confirm.gameObject then -- 确认
        ModuleCache.ModuleManager.hide_module("public", "reward")
    end
end


return RewardModule
