local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")

--- @class GameRoomModule : Module
--- @field view HallView
--- @field hallView HallView
--- @field hallModel HallModel
--- @field model HallModel
local GameRoomModule = class("gameRoomModule", Module)
local DialogManager = require("manager.auto_dialog_manager")
local MatchingManager = require("package.public.matching_manager")
---@type JumpManager
local JumpManager = require("package.public.jump_manager")
local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance
local onAppFocusCallback
local PlayerPrefs = UnityEngine.PlayerPrefs
local audioMusic = ModuleCache.SoundManager.audioMusic
local PlayModeUtil = ModuleCache.PlayModeUtil
local CSmartTimer = ModuleCache.SmartTimer.instance

function GameRoomModule:initialize(...)
    -- 开始初始化
    Module.initialize(self, "gameroom_view", "gameroom_model", ...)
end

-- 点击事件 因为效率的问题不能用C#中绑定Button的方式，
function GameRoomModule:on_click(obj, arg)
    local _cmd = obj.name
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    
    if obj.transform.parent.gameObject == self.view.roomListParent then
        local index = tonumber(obj.name)
        self:CheckUpdateAsst(index)
    elseif obj == self.view.closeButton then
        ModuleCache.ModuleManager.hide_module("public", "gameroom")
    elseif obj == self.view.ruleButton then
        ModuleCache.ModuleManager.show_module("public", "rule", self.gameType)
    end
    
end


--进游戏之前检测是否需要更新过
function GameRoomModule:CheckUpdateAsst(index)
    if self.modelData.isUpdate then
        self:FastJoinREST(self.roomList.room[index].gametype, self.roomList.room[index].level)
    else
        ModuleCache.PackageManager.update_package_version("redenvelopes", function()
            self:FastJoinREST(self.roomList.room[index].gametype, self.roomList.room[index].level)
         end)
    end
end

--显示
function GameRoomModule:on_show(gameType)
    self.gameType = gameType
    self.view:HideAllRoom()
    self:GetRoomList()
    self.RetryTimes = 0
end


--请求玩法房间信息
function GameRoomModule:GetRoomList( )
    Util.GetRestResult("hb.gamelist/" .. self.gameType, nil, "", "", function(ret)
        self.roomList = ModuleCache.Json.decode(ret)

        if self.roomList.error_info == nil then
            self.view:ShowRoomList(self.roomList)
        end
       
    end)
end


--进入房间队列
function GameRoomModule:FastJoinREST(gametype, level)
    local urlParams = string.format("maxinning=%s&scoreupperlimit=%s&roomtype=%s&gametype=%s&playingmethod=%s&level=%s&playercount=%s"
    , 0, 0, 0, gametype, 2, level, 0);
    Util.PostRestResult("fastgameroom", urlParams, 3000, function(ret)
        local fastJoinQueue = ModuleCache.Json.decode(ret)

        if fastJoinQueue.error_info == nil then
            if fastJoinQueue.queueid == 0 then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "服务器繁忙", nil, nil, nil, "确 定")
            else
                self:FastJoinStatusREST(fastJoinQueue.queueid)
            end
         else
            if fastJoinQueue.error_info.code == "2002" then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( fastJoinQueue.error_info.message, function() 
                    self:GetRoomInfoREST(fastJoinQueue.error_info.param)
                end, nil, nil, "确 定")
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( fastJoinQueue.error_info.message, nil, nil, nil, "确 定")
            end
           
         end
    end)
end


--已经有房间的加入房间
function GameRoomModule:GetRoomInfoREST( roomID)
    local urlParams = string.format("version=%s", Const.Version);
    Util.GetRestResult("gameroom", roomID, urlParams, "", function(ret)
        local GameRoomInfo = ModuleCache.Json.decode(ret)
        if GameRoomInfo.error_info == nil then
            if GameRoomInfo.id == 0 then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "无效的房间号，请重新输入", nil, nil, nil, "确 定")
                return;
            end

            Const.IpAddress = GameRoomInfo.roomvirtualip;
            Const.Port = GameRoomInfo.port;
            Const.roomId = GameRoomInfo.id;
            Const.roomnumber = GameRoomInfo.roomnumber;
            Const.gameType = GameRoomInfo.gametype;
            Const.playercount = GameRoomInfo.playercount;

            self:ClientSocketConect()
        end
       
    end)
end

--房间信息
function GameRoomModule:FastJoinStatusREST(queueid)

    Util.PutRestResult("fastgameroom/" .. queueid, "", function(ret)
        local fastJoinQueueStatus = ModuleCache.Json.decode(ret)
        if fastJoinQueueStatus.error_info == nil then
            if fastJoinQueueStatus.id == 0 then
                CSmartTimer:Subscribe(1, false, 0):OnComplete(function(t)
                    self:FastJoinStatusREST(queueid)	
                end)
            else
                Const.IpAddress = fastJoinQueueStatus.roomvirtualip;
                Const.Port = fastJoinQueueStatus.port;
                Const.roomId = fastJoinQueueStatus.id;
                Const.roomnumber = fastJoinQueueStatus.roomnumber;
                Const.gameType = fastJoinQueueStatus.gametype;
                Const.playercount = fastJoinQueueStatus.playercount;

                --准备进入房间
                self.RetryTimes = 0
                self:ClientSocketConect()
                
            end
        else
            CSmartTimer:Subscribe(1, false, 0):OnComplete(function(t)
                self:FastJoinStatusREST(queueid)	
          end)
        end
    end)
end

--建立连接
function GameRoomModule:ClientSocketConect(leagueRoom)

     self.clientSocket = LuaBridge.ClientSocket.GetInstance()
    if self.clientSocket == nil then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "连接失败", nil, nil, nil, "确 定")
    else
        self.clientSocket.onReceiveMessageFn = function(receiveData)
           EventSystem.FireEventListener(receiveData.nMsgID, receiveData.msg)
        end

        self.clientSocket:SendMessage(tostring(Const.roomId))

    end

end

--[[
    绑定模块间的消息传递(个人推送)
]]
function GameRoomModule:on_model_event_bind()

    self:subscibe_model_event("Event_RoomConnected_Receive", function(eventHead, eventData)--
        self:RoomConnected_Receive(eventData)
    end)

end

function GameRoomModule:on_module_event_bind()
  
end


--房间连接
function GameRoomModule:RoomConnected_Receive(data)
    if data.result == true then

        if data.clientIp and data.clientIp ~= "" then
            Const.ClientIp = data.clientIp
        end
       
         --进入游戏
         ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_table")
         ModuleCache.ModuleManager.destroy_package("public")
    else
        self.RetryTimes = self.RetryTimes + 1

        if self.RetryTimes >= 8 then
            LuaBridge.ClientSocket.CloseSocket(false)
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "进入房间超时", nil, nil, nil, "确 定")
        else
            if self.clientSocket ~= nil then
                self.clientSocket:SendMessage(tostring(Const.roomId))
            end
        end
    end
end



return GameRoomModule
