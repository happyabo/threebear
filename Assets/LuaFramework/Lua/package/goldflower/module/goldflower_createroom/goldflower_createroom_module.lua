local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')
local stringutil = require('util.string_util')

---@class goldflower_createroom_module:ModuleBase
---@field model goldflower_createroom_model
---@field view goldflower_createroom_view
local goldflower_createroom_module = class('goldflower_createroom_module',
                                           ModuleBase)
local dialogmodule = ModuleCache.ModuleManager.show_public_module_alertdialog()
-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun
local Room_Request_Data = require('package.public.model.Room_Request_Data')
function goldflower_createroom_module:initialize(...)

    -- 开始初始化                
    ModuleBase.initialize(self, 'goldflower_createroom_view',
                          'goldflower_createroom_model', ...)

end

function goldflower_createroom_module:on_show(data) 
    self.view:on_view_show() 
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function goldflower_createroom_module:on_module_inited() end

-- 绑定module层的交互事件
function goldflower_createroom_module:on_module_event_bind() end

-- 绑定Model层事件，模块内交互
function goldflower_createroom_module:on_model_event_bind() end




local function CreateRoomREST(urlParams)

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
            ModuleCache.ModuleManager.hide_module("goldflower", "goldflower_createroom")
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                GameRoomInfo.error_info.message, nil, nil, nil, "确 定")
        end
    end)
end

local function GetTogglesSelectedGameObjectName(Togglearr)

    if Togglearr == null then return "" end

    local size = #Togglearr
    for i = 1, size do
        if Togglearr[i].isOn == true and Togglearr[i].gameObject.activeSelf then
            return Togglearr[i].gameObject.name
        end
    end

    return ""
end

local function GetCreateRoomUrlParams(self, _paytype)
    self.keepStr = ""
    self.paytype = _paytype
    self.playingmethod =
        GetTogglesSelectedGameObjectName(self.view.YazhuToggles)
    self.playingmethod = self.playingmethod ..
                             GetTogglesSelectedGameObjectName(
                                 self.view.GameTypeToggles)
    self.playingmethod = self.playingmethod ..
                             GetTogglesSelectedGameObjectName(
                                 self.view.MenTypeToggles)
    self.playingmethod = self.playingmethod ..
                             GetTogglesSelectedGameObjectName(
                                 self.view.FlowNumToggles)
    self.keepStr = self.playingmethod

    local des = "";

    des = des .. (self.view.BaoziTonghuaJiafen.isOn and "1" or "0")
    des = des .. (self.view.ShunziDayuJinhua.isOn and "1" or "0")
    des = des .. (self.view.JinzhiCuopai.isOn and "1" or "0")
    self.playingmethod = self.playingmethod .. stringutil.ToInt32(des, 2)
    self.playingmethod = self.playingmethod ..
                             (self.view.TimeLimit.isOn and "1" or "0")
    self.playingmethod = self.playingmethod .. "0";

    des = des .. (self.view.TimeLimit.isOn and "1" or "0")

    self.keepStr = self.keepStr .. des;
    self.keepStr = self.keepStr .. (self.view.TimeLimit.isOn and "1" or "0")
    self.keepStr = self.keepStr .. "," .. self.view.DizhuInput.text
    self.keepStr = self.keepStr .. "," .. self.view.RuchangJinbiInput.text
    self.keepStr = self.keepStr .. "," .. self.view.ChuchangJinbiInput.text

    local _base = tonumber(self.view.DizhuInput.text)

    self.gametype = 300
    self.maxinning = "0"
    self.scoreupperlimit = "0"
    self.maxrealplayer = "-1"
    
    --HelpFun.LogMain("playingmethod:" .. self.playingmethod)

    --HelpFun.LogMain("keepStr:" .. self.keepStr)

    UnityEngine.PlayerPrefs.SetString("goldflower_room_option_choice",
                                      self.keepStr)

    local urlParams = string.format(
                          "maxinning=%s&scoreupperlimit=%s&roomtype=%s&gametype=%s&playingmethod=%s&maxrealplayer=%s&paytype=%s&ext=%s&basechip=%s&inchip=%s&outchip=%s",
                          self.maxinning, self.scoreupperlimit, 1,
                          self.gametype, self.playingmethod, self.maxrealplayer,
                          self.paytype, ext, self.view.basechip,
                          self.view.inchip, self.view.outchip)
    --HelpFun.LogMain("urlParams:" .. urlParams)
    return urlParams
end



local function CreateRoom(self)
    local mPayType = 0;
    local _name = Room_Request_Data.GameType.ZJH .. ""
    UnityEngine.PlayerPrefs.SetInt("game_type", tonumber(_name));

    local mCreateRoomURLParams = GetCreateRoomUrlParams(self, mPayType)

    CreateRoomREST(mCreateRoomURLParams)
end

function goldflower_createroom_module:on_click(obj, arg) 
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    --HelpFun.LogMain("goldflower_createroom_module _cmd:".._cmd)
    if _cmd == "btn_create_room" then
    	CreateRoom(self)
    elseif _cmd == "btn_close" then
        ModuleCache.ModuleManager.hide_module("goldflower", "goldflower_createroom")
	end


end


return goldflower_createroom_module