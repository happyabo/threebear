
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================
---@class RewardView
local RewardView = Class('rewardView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local ComponentUtil = ModuleCache.ComponentUtil
local Util = require("util.game_util")
local typeSpritePath = 'public/module/reward/public_reward.atlas'

function RewardView:initialize(...)
    
    -- 初始View
    View.initialize(self, "public/module/reward/public_windowreward.prefab", "Public_WindowReward", 2)
    
    self.btn_Confirm = GetComponentWithPath(self.root, "btn_Confirm", ComponentTypeName.Button)

    -- 设置奖励数量
    self.text_RewardNum = GetComponentWithPath(self.root, "text_RewardNum", ComponentTypeName.Text)
    
    -- 设置奖励类型
    self.img_rewardType = GetComponentWithPath(self.root, "img_rewardType", ComponentTypeName.Image)
    
end

-- 刷新界面信息
function RewardView:refreshView(rewardData)

    if rewardData == nil then
        --HelpFun.LogMain('奖励数据为空~')
        return
    end

    if rewardData.beanNum ~= nil then
        self.text_RewardNum.text = Util.formatnumberthousands(rewardData.beanNum) .. '豆'
    end
    if rewardData.rewardType ~= nil then
        self.img_rewardType.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(typeSpritePath, rewardData.rewardType)
    end
end

return RewardView
