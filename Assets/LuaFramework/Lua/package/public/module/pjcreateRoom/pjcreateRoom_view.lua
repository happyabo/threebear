local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local CreateRoomView = Class('createRoomView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function CreateRoomView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/pjcreateroom/createroompanel.prefab", "CreateRoomPanel", 1)
    --View.set_1080p(self)
    --所有的游戏

    self.btnCreate = GetComponentWithPath(self.root, "bg/BottomParents/btn_create_room", ComponentTypeName.Button)    --创建按钮
    self.btnClose = GetComponentWithPath(self.root, "bg/btn_close", ComponentTypeName.Button)    --关闭按钮

    self.txtDiFen = GetComponentWithPath(self.root, "bg/ContentParent/1000/VerticalLayout/DiZhuSheZhi_HorizontalLayout/InputField", ComponentTypeName.InputField)    --底分数量
    self.txtInScore = GetComponentWithPath(self.root, "bg/ContentParent/1000/VerticalLayout/RuChangChuChang_HorizontalLayout/ru_InputField", ComponentTypeName.InputField)    --入场金币
    self.txtOutScore = GetComponentWithPath(self.root, "bg/ContentParent/1000/VerticalLayout/RuChangChuChang_HorizontalLayout/chu_InputField", ComponentTypeName.InputField)    --出场金币
    
    self:InitEvent()
end



--初始化事件
function CreateRoomView:InitEvent()
   self.btnCreate.onClick:AddListener(handler(self, self.OnClick_CreateRoom))
   self.btnClose.onClick:AddListener(handler(self, self.OnClick_Close))
end

--创建房间事件
function CreateRoomView:OnClick_CreateRoom()
    --底分判断
    local baseScore = tonumber(self.txtDiFen.text) or 0 --底分
    local inScore = tonumber(self.txtInScore.text) or 0 --入场倍数
    local outScore = tonumber(self.txtOutScore.text) or 0 --出场倍数
    local lowestScore = BasicSettings.yb_1000_dz_min --服务器最低底分

    local baseInChip = BasicSettings.yb_1000_dz_min * BasicSettings.yb_dzrate_1000
    
    if baseScore == 0 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips( "亲，你设置的底分必须大于0！")
        return
    end
    if inScore < baseInChip then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips( "亲，你设置的入场金币必须大于等于默认入场金币")
        return
    end

    if outScore < baseInChip then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips( "亲，你设置的出场金币必须大于等于默认出场金币")
        return
    end

    local gametype = 1000;
    local maxinning = "0";
	local maxrealplayer = "-1";
    local scoreupperlimit = "0";
    local paytype = "0"
    local ext = "0"


    local urlParams = string.format("maxinning=%s&scoreupperlimit=%s&roomtype=%s&gametype=%s&playingmethod=%s&maxrealplayer=%s&paytype=%s&ext=%s&basechip=%s&inchip=%s&outchip=%s",
                    maxinning, scoreupperlimit, 1, gametype, 10, maxrealplayer, paytype, ext, baseScore, inScore, outScore)
    
    Util.PostRestResult("gameroom", urlParams, 3000, function(ret)
        local GameRoomInfo = ModuleCache.Json.decode(ret)
        if GameRoomInfo.error_info == nil then
            Const.IpAddress = GameRoomInfo.roomvirtualip
            Const.Port = GameRoomInfo.port
            Const.roomId = GameRoomInfo.id
            Const.roomnumber = GameRoomInfo.roomnumber
            Const.gameType = GameRoomInfo.gametype
            Const.playercount = GameRoomInfo.playercount
            CardMessageManager.ClientSocketConect()
            ModuleCache.ModuleManager.hide_module("public", "createroom")
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( GameRoomInfo.error_info.message, nil, nil, nil, "确 定")
        end
    end)
                                         
end

function CreateRoomView:OnClick_Close()
    ModuleCache.ModuleManager.destroy_module('public', 'pjcreateroom')
end


return CreateRoomView
