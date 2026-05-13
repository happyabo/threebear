
local class = require("lib.middleclass")
local Module= require("core.mvvm.module_base")
local TableChatToolsModule = class("tableChatToolsModule", Module)
---@class TableChatToolsModule : ModuleBase
---@field view TableChatToolsView
---@field tableChatToolsView TableChatToolsView

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local UnityEngine = UnityEngine
local ComponentUtil = ModuleCache.ComponentUtil
local ChatInfoConfig = require("package.public.config.chatinfo_config")-- 得到信息的配置表
local Game_Base_Data = require('package.public.model.gameBase.game_base_data')

local minMsgInterval = 2
local maxChatMsgNum = 40

function TableChatToolsModule:initialize(...)
	self.allChatMsgs = TableManager.chatMsgs
	-- 开始初始化                view        loginModel           模块数据
    Module.initialize(self, "tablechattools_view", nil, ...) -- "tablechattools_model"
end

-- 点击事件
function TableChatToolsModule:on_click(obj, arg)
    if obj == self.tableChatToolsView.btn_Close.gameObject then -- 关闭按钮
        ModuleCache.ModuleManager.hide_module("public", "tablechattools")
    elseif string.match(obj.name, "faceIcon_") then
        local temp = self.tableChatToolsView:get_item_info(obj.name)
        print(temp.gameObject.name .. " => " .. temp.index)
        local data = {
            id = temp.index,
            type = Game_Base_Data.ChatType.Face
        }
        self:dispatch_package_event("Event_Chat_Game", data)
    elseif string.match(obj.name, "chatInfo_") then
        local temp = self.tableChatToolsView:get_item_info(obj.name)
        print(temp.gameObject.name .. " => " .. temp.index)
        local data = {
            id = temp.index,
            type = Game_Base_Data.ChatType.FixedChat
        }
        self:dispatch_package_event("Event_Chat_Game", data)
    else
        ModuleCache.ModuleManager.hide_module("public", "tablechattools")
    end
end



function TableChatToolsModule:on_show(data)
    self:register_toggle_event(data) -- 注册Toggle事件
end

-- 注册Toggle事件
function TableChatToolsModule:register_toggle_event(data)

    if self.toggles ~= nil then
        return
    end

    -- self.tableChatToolsView.toggleOption
    self.toggles = ComponentUtil.GetComponentsInChildren(self.tableChatToolsView.toggleOption.gameObject, typeof(UnityEngine.UI.Toggle))
    for i = 0, self.toggles.Length - 1 do
        self.toggles[i].onValueChanged:AddListener(function()
            if self.tableChatToolsView.toggle_FaceIcon.isOn then
                self.tableChatToolsView:refrensh_faceicon_view()
            elseif self.tableChatToolsView.toggle_ChatInfo.isOn then
                self.tableChatToolsView:refrensh_chatinfo_view(data)
            end
        end)
    end

end

return TableChatToolsModule