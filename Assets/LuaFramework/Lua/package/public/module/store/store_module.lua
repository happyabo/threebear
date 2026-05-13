local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")
---@class StoreModule : Module
---@field view StoreView
---@field storeView StoreView
local StoreModule = class("BullFight.StoreModule", Module)
local Util = Util
-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local ComponentUtil = ModuleCache.ComponentUtil
local ComponentTypeName = ModuleCache.ComponentTypeName

function StoreModule:initialize(...)
    -- 开始初始化
    Module.initialize(self, "store_view", "store_model", ...)
end

--[[
弹窗类型
]]
-- ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("很遗憾, 您的余额不足 !")-- 显示Tips提示
-- ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("很遗憾, 您的余额不足 !", nil, nil, nil, "确 定")-- 显示一个按钮的弹窗
-- ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel("服务器端已关闭 !!!!!! ~~~~~~~~~~~~~~~")-- 显示两个按钮的弹窗(可添加事件)
function StoreModule:on_click(obj, arg)

    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    if obj == self.storeView.store_CloseBtn.gameObject then -- 关闭按钮
        ModuleCache.ModuleManager.hide_module("public", "store")
    
    elseif obj == self.storeView.store_VipBtn.gameObject then -- VIP按钮
        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("敬请期待")
    
    elseif string.match(obj.name, "Bean") then -- 购买金币类型的商品
        local tempBean = self.storeView:get_item_data(obj)
        self.model:send_purchase_msg(tempBean)

    elseif string.match(obj.name, "Diamond") then -- 购买钻石类型的商品
        local tempDiamond = self.storeView:get_item_data(obj)
        self.model:send_purchase_msg(tempDiamond)
    
    elseif string.match(obj.name, "Prop") then -- 购买点券类型的商品
        local tempProp = self.storeView:get_item_data(obj)
        self.model:send_purchase_msg(tempProp)

    elseif obj == self.storeView.btn_AddBea.gameObject then -- 添加金币按钮
        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("后续功能, 有待补全(添加金币)")
        
    elseif obj == self.storeView.btn_AddDiam.gameObject then -- 添加钻石按钮
        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("后续功能, 有待补全(添加钻石)")

    elseif obj == self.storeView.btn_AddCoup.gameObject then
        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("后续功能, 有待补全(添加点券)")
        
    end
end


function StoreModule:on_show(currencyInfo)
    self:register_toggle_event()

    local result_Bean = (math.floor(self.modelData.roleData.bean_Num / 10000) > 0) and ((math.floor(self.modelData.roleData.bean_Num / 10000) >= 1000) and string.format("%.0f", self.modelData.roleData.bean_Num / 10000) .. "万" or string.format("%.1f", self.modelData.roleData.bean_Num / 10000) .. "万") or self.modelData.roleData.bean_Num
    local result_Diamond = (math.floor(self.modelData.roleData.diamond_Num / 10000) > 0) and ((math.floor(self.modelData.roleData.diamond_Num / 10000) >= 1000) and string.format("%.0f", self.modelData.roleData.diamond_Num / 10000) .. "万" or string.format("%.1f", self.modelData.roleData.diamond_Num / 10000) .. "万") or self.modelData.roleData.diamond_Num

    self.storeView.text_Diamond.text = result_Diamond
    self.storeView.text_Beans.text = result_Bean
    self.storeView.text_Coupon.text = ''

end


-- 绑定Model层的事件
function StoreModule:on_model_event_bind()
    self:subscibe_model_event("StoreEvent_Purchase_Msg", function(eventHead,eventData)

        if eventData.code == 1 then -- Success
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("支付成功 !", nil, nil, nil, "确 定")
        elseif eventData.code == 0 then -- Fail
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("很遗憾, 您的余额不足 !", nil, nil, nil, "确 定")
        else -- Unusual
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("服务器反馈数据异常 ...")-- 显示Tips提示
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("很遗憾, 您的余额不足 !", nil, nil, nil, "确 定")
        end
    end)

end

function StoreModule:on_module_event_bind()
    -- 刷新个人推送信息
    self:subscibe_module_event("hall", "HallEvent_Update_PlayerCast", function(eventHead, eventData)
        self.storeView:refrensh_player_currencyinfo(eventData)
    end)
end


function StoreModule:register_toggle_event()
    local toggles = ComponentUtil.GetComponentsInChildren(self.storeView.store_OptionToggleGroup.gameObject, typeof(UnityEngine.UI.Toggle))
    for i = 0, toggles.Length - 1 do
        toggles[i].onValueChanged:AddListener(function()
            if self.storeView.toggle_Bean.isOn then
                self.storeView:refrensh_store_bean_itemlist()
            elseif self.storeView.toggle_Diamond.isOn then
                self.storeView:refrensh_store_diamond_itemlist()
            elseif self.storeView.toggle_Prop.isOn then
                self.storeView:refrensh_store_prop_itemlist()
            end
        end)
    end
end

function StoreModule:register_itembtn_event(btn, act)
-- local trigger = ComponentUtil.GetComponent(btn.gameObject,typeof("GameEventTriggerClickListener"))
end

return StoreModule
