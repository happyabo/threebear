

local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")

--- @class FriendRoomModule : Module
--- @field view FriendRoomView
--- @field friendRoomView FriendRoomView
local FriendRoomModule = class("friendRoomModule", Module)
local ModuleCache = ModuleCache

function FriendRoomModule:initialize(...)
    -- 开始初始化
    Module.initialize(self, "friendroom_view", "friendroom_model", ...)
end

-- 点击事件 因为效率的问题不能用C#中绑定Button的方式，
function FriendRoomModule:on_click(obj, arg)
    local _cmd = obj.name
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    
    if obj == self.friendRoomView.btn_CreateRoom.gameObject then -- 创建房间
        local sendData = {
            showType = 1,
            clickType = 1,
            data = nil
        }
        ModuleCache.ModuleManager.show_module("public", "createroom", sendData)
    elseif obj == self.friendRoomView.btn_JoinRoom.gameObject then -- 加入房间
        ModuleCache.ModuleManager.show_module("public", "joinroom", {mode = 1})
    elseif obj == self.friendRoomView.btn_Setting.gameObject then -- 设置
        ModuleCache.ModuleManager.show_module("public", "setting")
    elseif (obj == self.friendRoomView.btn_Return.gameObject) then -- 返回
        ModuleCache.ModuleManager.hide_module("public", "friendroom")
    elseif (obj == self.friendRoomView.btn_Lottery.gameObject) then -- 抽奖
    end
end

--显示
function FriendRoomModule:on_show(playerInfo)
    self.model:Battle_Request()
    
    -- 刷新玩家信息
    if playerInfo then
        self.friendRoomView:refrensh_playerinfo(playerInfo)
    end

end

--[[
绑定模块间的消息传递(个人推送)
]]
function FriendRoomModule:on_model_event_bind()
    self:subscibe_model_event("Event_BattleResponse_InfoCast", function(eventHead, eventData)
            -- 刷新对局信息
            self.friendRoomView:Refrensh_Player_BattleInfo(eventData)
    end)
end


function FriendRoomModule:on_module_event_bind()
    -- 刷新个人推送信息
    self:subscibe_module_event("hall", "HallEvent_Update_PlayerCast", function(eventHead, eventData)
        self.friendRoomView:Refrensh_Player_CurrencyInfo(eventData)
    end)
end

return FriendRoomModule
