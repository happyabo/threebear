
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local list = require("list")
local ModuleBase = require('core.mvvm.module_base')
local GameBaseModule = class('gameBaseModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System

local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager

local TableManagerPoker = require('package.public.table_manager_poker')
local Time = Time
local audioMusic = ModuleCache.SoundManager.audioMusic
local bgMusic2 = "bgmfight2"

local Game_Base_Data = require('package.public.model.gameBase.game_base_data')
local MessageCodeDes_Config = require('package.public.config.MessageCodeDes_Config')
local HelpFun = HelpFun
local string = string

function GameBaseModule:initialize(...)
    ModuleBase.initialize(self, ...)
    self._module_init_time = Time.realtimeSinceStartup
    self.TableManager = TableManagerPoker
    self.click_interval = 1
    
    self.SoundManager = SoundManager
    self.Application = Application
    self.CSmartTimer = CSmartTimer
    self.GameSDKInterface = GameSDKInterface
    self.WechatManager = WechatManager
    
    self.table_gift_module = ModuleCache.ModuleManager.show_module('public', 'table_gift')
    self.table_voice_module = ModuleCache.ModuleManager.show_module('public', 'table_voice')
    
    self.onAppFocusCallback = function(eventHead, eventData)
            --print_debug("onAppFocusCallback", eventData)
            --self.model:request_TempLeave(not eventData)
            local onFocus = eventData
            local text = 'leave'
            if (onFocus) then
                text = ''
            end
    --self.model:request_chat(ChatMsgType.tmpLeave, text)
    end
    ApplicationEvent.subscibe_app_focus_event(self.onAppFocusCallback)
--[[self:begin_location(function()
self:UploadIpAndAddress()
end)
self:check_activity_is_open()

self.museumData = self:get_museum_data()
self.view:set_museum_data(self.museumData, self.modelData.roleData.userID, self.modelData.defaultHead)--]]
end

function GameBaseModule:on_module_event_bind()
    
    self:subscibe_package_event("Event_DissolvedRoom", function(eventHead, eventData)--回答解散房间
        self.model:DissolveChoose_Request(eventData)
    end)
    
    self:subscibe_package_event("Event_Ready_Game", function(eventHead, eventData)--准备
        self.model:Ready_Request()
    end)
    
    self:subscibe_package_event("Event_Chat_Game", function(eventHead, eventData)--聊天
        self.model:SendChat_Request(eventData.id, eventData.type)
    end)
end

function GameBaseModule:on_model_event_bind()
    
    self:subscibe_model_event("Event_Leave_Room", function(eventHead, eventData)--离开房间
        self:Leave_Room_Response(eventData)
    end)
    
    self:subscibe_model_event("Event_CastLeave_Room", function(eventHead, eventData)--广播离开房间
        self:Leave_CastRoom_Response(eventData)
    end)
    
    self:subscibe_model_event("Event_Ready_Room", function(eventHead, eventData)--准备
        self:Ready_Response(eventData)
    end)
    
    self:subscibe_model_event("Event_CastReady_Room", function(eventHead, eventData)--广播准备
        self:Ready_Cast(eventData)
    end)
    
    self:subscibe_model_event("Event_CastJoin_Room", function(eventHead, eventData)--玩家进入
        self:PlayerJoin(eventData)
    end)
    
    self:subscibe_model_event("Event_GameStartCast_Room", function(eventHead, eventData)--游戏开始
        self:GameStart_Cast(eventData)
    end)
    
    self:subscibe_model_event("Event_Dissolve_Room", function(eventHead, eventData)--申请解散房间
        self:DissolveRoom_Response(eventData)
    end)
    
    self:subscibe_model_event("Event_DissolveCast_Room", function(eventHead, eventData)--解散房间广播
        self:DissolveRoom_Cast(eventData)
    end)
    
    self:subscibe_model_event("Event_DissolveChoose_Room", function(eventHead, eventData)--解散房间选择
        self:DissolveChoose_Response(eventData)
    end)
    
    self:subscibe_model_event("Event_ChatResponse_Room", function(eventHead, eventData)--聊天返回
        self:Chat_Response(eventData)
    end)
    
    
    self:subscibe_model_event("Event_ChatCast_Room", function(eventHead, eventData)--聊天广播
        self:Chat_Cast(eventData)
    end)


end

function GameBaseModule:_on_model_event_unbind()

end


function GameBaseModule:on_click(obj, arg)
    
    if obj == self.view.buttonLeave.gameObject then --离开房间
        if self.roomInfo.currRound > 0 then
            self.model:DissolveRoom_Request()
        else
            self.model:LeaveRoom_Request()
        end
    elseif obj == self.view.buttonReady.gameObject then
        self.model:Ready_Request()
    elseif obj == self.view.ButtonChat.gameObject then
        ModuleCache.ModuleManager.show_module('public', "tablechattools", self.chatInfoConfig)
    
    elseif obj == self.view.buttonSetting.gameObject then
        ModuleCache.ModuleManager.show_module('public', "roomsetting")
    
    elseif obj.name == "headBk" and obj.transform.parent.parent.name == "AllPlayer" then
        --[[
        <传入[表]结构>
        playerInfo.headimg -- 头像
        playerInfo.sex -- 性别
        playerInfo.vipLevel -- VIP等级
        playerInfo.nickname -- 昵称
        playerInfo.uid -- UserID
        playerInfo.ip -- IP地址
        playerInfo.level -- 等级
        playerInfo.beans -- 金币数量
        ]]
        local index = self:GetPlayerIndexFromLocalIndex(tonumber(obj.transform.parent.name))
        if self.roomInfo.playerList[index] == nil then
            return
        end
        ModuleCache.ModuleManager.show_module('public', "playerinfo", self.roomInfo.playerList[index])-- 需传入玩家信息
    elseif obj == self.view.buttonLocation.gameObject then
        ModuleCache.ModuleManager.show_module("public", "gps", self.roomInfo)
    end
end



--离开房间
function GameBaseModule:Leave_Room_Response(eventData)
    if eventData.code == 1 then
        self:LeaveRoomSuccess()
    else
        print(eventData.code)
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(MessageCodeDes_Config[eventData.code] and
            MessageCodeDes_Config[eventData.code].des or "离开房间失败code: " .. eventData.code, nil, nil, nil, "确 定")
    end
end

--广播离开房间
function GameBaseModule:Leave_CastRoom_Response(eventData)
    
    if eventData.seatIndex == self.roomInfo.selfSeatIndex then
        --self:LeaveRoomSuccess()
        else
        self.roomInfo:RemovePlayer(eventData.seatIndex)
        local localIndex = self:GetLocalIndexFromSeatIndex(eventData.seatIndex)
        self:ShowOnePlayerBaseInfo(localIndex)
    end
end

--成功离开房间，删除UI
function GameBaseModule:LeaveRoomSuccess()
    ModuleCache.ModuleManager.destroy_package(self.packageName)
end

--准备返回
function GameBaseModule:Ready_Response(eventData)
    if eventData.code == 1 then
        self.view:ShowReadyBtn(false)
    --self:HandReady(self.roomInfo.selfSeatIndex)
    else
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(MessageCodeDes_Config[eventData.code] and
            MessageCodeDes_Config[eventData.code].des or "准备失败code: " .. eventData.code, nil, nil, nil, "确 定")
    end
end

--准备广播
function GameBaseModule:Ready_Cast(eventData)
    self:HandReady(eventData.seatIndex)
end

function GameBaseModule:HandReady(playerIndex)
    local localIndex = self:GetLocalIndexFromSeatIndex(playerIndex)
    self.roomInfo:SetPlayerState(playerIndex, Game_Base_Data.Player_State.Already_Ready)
    self.view:ShowPlayerReadyState(localIndex, self.roomInfo.playerList[playerIndex])
end

--玩家进入
function GameBaseModule:PlayerJoin(eventData)
    self.roomInfo:AddPlayer(eventData.userInfo)
    
    local localIndex = self:GetLocalIndexFromSeatIndex(eventData.userInfo.seatIndex)
    self:ShowOnePlayerBaseInfo(localIndex)
end

--游戏开始
function GameBaseModule:GameStart_Cast(eventData)
    self.roomInfo:SetRoomState(Game_Base_Data.Room_State.Already_Start)
    for i = 1, self.roomInfo.playNum do
        self.roomInfo:SetPlayerState(i, Game_Base_Data.Player_State.Already_Start)
        local localIndex = self:GetLocalIndexFromSeatIndex(i)
        self.view:ShowPlayerReadyState(localIndex, self.roomInfo.playerList[i])
    end
end


--申请解散房间
function GameBaseModule:DissolveRoom_Response(eventData)
    if eventData.code == 1 then
        
        else
        --HelpFun.LogMain('申请解散房间失败 ' .. eventData.code)
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(MessageCodeDes_Config[eventData.code] and
            MessageCodeDes_Config[eventData.code].des or "申请解散房间失败code: " .. eventData.code, nil, nil, nil, "确 定")
    end
end


--解散房间选择
function GameBaseModule:DissolveChoose_Response(eventData)
    if eventData.code == 1 then
        
        else
        --HelpFun.LogMain('解散房间选择失败 ' .. eventData.code)
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(MessageCodeDes_Config[eventData.code] and
            MessageCodeDes_Config[eventData.code].des or "解散房间选择失败code: " .. eventData.code, nil, nil, nil, "确 定")
    end
end

--广播解散房间信息 0等待 1成功 2失败
function GameBaseModule:DissolveRoom_Cast(eventData)
    if eventData.status == 0 then
        ModuleCache.ModuleManager.show_module("public", "dissolveroom", eventData)
    elseif eventData.status == 1 then
        --self:LeaveRoomSuccess()
        ModuleCache.ModuleManager.hide_module("public", "dissolveroom")
    elseif eventData.status == 2 then
        ----HelpFun.LogMain('解散房间失败 '.. eventData.code)
        ModuleCache.ModuleManager.hide_module("public", "dissolveroom")
    end
end


--聊天返回
function GameBaseModule:Chat_Response(eventData)
    ModuleCache.ModuleManager.hide_module("public", "tablechattools")
    if eventData.code == 1 then
        
        else
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(MessageCodeDes_Config[eventData.code] and
            MessageCodeDes_Config[eventData.code].des or "发关聊天失败code: " .. eventData.code, nil, nil, nil, "确 定")
    end
end

--聊天广播
function GameBaseModule:Chat_Cast(eventData)
    local localIndex = self:GetLocalIndexFromSeatIndex(eventData.seetIndex)
    if eventData.type == Game_Base_Data.ChatType.Face then
        self.view:ShowEmoji(localIndex, self.faceIconConfig[eventData.id])
    elseif eventData.type == Game_Base_Data.ChatType.FixedChat then
        self.view:ShowChatBubble(localIndex, true, self.chatInfoConfig[eventData.id])
        self:PlayChInfoSound(eventData.seetIndex, self.chatInfoConfig[eventData.id])
    end

end


------------------------------------------
------------------------------------------
--将服务器的做座位索引转换为本地位置索引
function GameBaseModule:GetLocalIndexFromSeatIndex(playerIndex)
    local myIndex = self.roomInfo.selfSeatIndex
    local playerNum = self.roomInfo.playNum
    local localIndex = 1 + playerIndex - myIndex + playerNum
    if (localIndex > playerNum) then
        return localIndex - playerNum
    else
        return localIndex
    end
end

--将本地的做座位索引转换为服务器位置索引
function GameBaseModule:GetPlayerIndexFromLocalIndex(localIndex)
    local myIndex = self.roomInfo.selfSeatIndex
    local playerNum = self.roomInfo.playNum
    local playerIndex = localIndex + myIndex - 1
    if playerIndex > playerNum then
        return playerIndex - playerNum
    else
        return playerIndex
    end
end

--不同游戏根据人数不一样要隐藏相应的UI，例如2人是要把其他人隐藏
function GameBaseModule:HidePlayerUI()

end

function GameBaseModule:on_show(roomInfo)
    --不同的游戏可能不一样
	self:LoadConfig()
	self:HidePlayerUI()

	self.lastUpdateBeatTime = 0
	UpdateBeat:Add(self.UpdateBeat, self)

	self.view:SetRoomInfo(roomInfo)
	self:ShowAllPlayerBaseInfo()
	self:ShowReadButton()
	self.view:ShowBatteryAndTimeInfo()
end

function GameBaseModule:LoadConfig( )
	--不同的游戏可能不一样
	self.faceIconConfig = require("package.public.config.faceicon_config")
	self.chatInfoConfig = require("package.public.config.chatinfo_config")-- 得到信息的配置表
end

--显示玩家信息
function GameBaseModule:ShowAllPlayerBaseInfo()
    for i = 1, #self.view.allPlayerUI do
        self:ShowOnePlayerBaseInfo(i)
    end
end

function GameBaseModule:ShowOnePlayerBaseInfo(localIndex)
    local playerIndex = self:GetPlayerIndexFromLocalIndex(localIndex)
    local userInfo = self.roomInfo.playerList[playerIndex]
    self.view:ShowPlayerBaseInfo(localIndex, userInfo)
    self.view:ShowPlayerReadyState(localIndex, userInfo)
end

--刷新所有玩家分数
function GameBaseModule:UpdateAllPlayerScore()
    for i = 1, #self.roomInfo.playerList do
        local localIndex = self:GetLocalIndexFromSeatIndex(i)
        self.view:UpdatePlayerScore(localIndex, self.roomInfo.playerList[i])
    end
end

function GameBaseModule:ShowReadButton()
    --if self.roomInfo.roomState == 1 then
    --endUpdateAllPlayerScore
    local userInfo = self.roomInfo.playerList[self.roomInfo.selfSeatIndex]
    if userInfo.state == 0 then
        self.view:ShowReadyBtn(true)
    end
end

--播放快捷语言
function GameBaseModule:PlayChInfoSound(playerIndex, chatInfo)
    local userInfo = self.roomInfo.playerList[self.roomInfo.selfSeatIndex]
    if userInfo ~= nil and chatInfo ~= nil then
        local soundName = userInfo.sex == 2 and chatInfo.womanSound_Path or chatInfo.manSound_Path
        if soundName ~= nil then
            local data = string.split(soundName, '/')
            
            ModuleCache.SoundManager.play_sound("publictable", soundName .. ".bytes", data[#data])
        end
    
    end
end

function GameBaseModule:on_hide()
    UpdateBeat:Remove(self.UpdateBeat, self)
end

function GameBaseModule:on_destroy()
    UpdateBeat:Remove(self.UpdateBeat, self)
end



function GameBaseModule:UpdateBeat()
    self.lastUpdateBeatTime = self.lastUpdateBeatTime + Time.deltaTime
    if self.lastUpdateBeatTime >= 1 then
        self.lastUpdateBeatTime = 0
        self.view:ShowBatteryAndTimeInfo()
    end
end


return GameBaseModule
