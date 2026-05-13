local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')
local stringutil = require('util.string_util')

---@class douniu_createroom_module:ModuleBase
---@field model douniu_createroom_model
---@field view douniu_createroom_view
local douniu_createroom_module = require('lib.middleclass')('douniu_createroom_module', ModuleBase)
-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun

function douniu_createroom_module:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'douniu_createroom_view', 'douniu_createroom_model', ...)


end

function douniu_createroom_module:on_show(data)
    self.view:ShowPanel(data)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function douniu_createroom_module:on_module_inited()


end

-- 绑定module层的交互事件
function douniu_createroom_module:on_module_event_bind()

end

-- 绑定Model层事件，模块内交互
function douniu_createroom_module:on_model_event_bind()

end

local function SetTopParent( self , cmd)
	
end

local function GetTogglesSelectedGameObjectName(Togglearr)
    
    if Togglearr == null then
        return ""
    end

    local size = #Togglearr
    for i=1,size do
        if Togglearr[i].isOn == true and Togglearr[i].gameObject.activeSelf then
            return Togglearr[i].gameObject.name
        end
    end

    return ""
end

local function GetTogglesMultiSelectedGameObjectNameByArray(Togglearr, start_index, count)
    if Togglearr == null then
        return ""
    end
    local str = ""
    local size = #Togglearr
    for i=start_index+1,size do
        if Togglearr[i].gameObject.activeSelf then
            str = str .. (Togglearr[i].isOn and "1" or "0")
        else
            str = str .. "0"
        end

        count = count - 1

        if count <= 0 then
            break
        end
    end

    return str
end

local function KeepTogglesSelectedGameObject(Togglearr)
    
    if Togglearr == null then
        return ""
    end
    local size = #Togglearr
    for i=1,size do
        if Togglearr[i].isOn == true and Togglearr[i].gameObject.activeSelf then
            return tostring(i) .. ","
        end
    end

    return "";
end

local function KeepTogglesMultiSelectedGameObject(Togglearr)
   if Togglearr == null then
        return ""
    end

    local str = ""
    local size = #Togglearr
    for i=1,size do
        str = str .. (Togglearr[i].isOn and "1" or "0")
        if i == size then
            str = str .. "_"
        else
            str = str .. ","
        end
    end

    return str
end

local function GetCreateRoomUrlParams( self, _paytype )
    self.keepStr = ""
    self.paytype = _paytype
    self.playingmethod = ""
    self.playingmethod = self.playingmethod .. GetTogglesSelectedGameObjectName(self.view.GameTypeToggles)
    self.playingmethod = self.playingmethod .. GetTogglesSelectedGameObjectName(self.view.DiFenToggles)
    self.playingmethod = self.playingmethod .. (self.view.FanBeiGuiZeDropdown.value + 1)
    self.playingmethod = self.playingmethod .. GetTogglesSelectedGameObjectName(self.view.ShangZhuangFenShuToggles)
    self.playingmethod = self.playingmethod .. GetTogglesSelectedGameObjectName(self.view.ZuiDaQiangZhuangToggles)

    local str = GetTogglesMultiSelectedGameObjectNameByArray(self.view.TeShuPaiXingToggles, 0, 3)
    self.playingmethod = self.playingmethod .. stringutil.ToInt32(str, 2)
    str = GetTogglesMultiSelectedGameObjectNameByArray(self.view.OptToggles, 0, 3)
    self.playingmethod = self.playingmethod .. stringutil.ToInt32(str, 2)

    self.playingmethod = self.playingmethod .. GetTogglesSelectedGameObjectName(self.view.PaiShuToggles)
    self.playingmethod = self.playingmethod .. "1";

    str = GetTogglesMultiSelectedGameObjectNameByArray(self.view.TeShuPaiXingToggles, 3, 4)
    local ext = stringutil.ToString(stringutil.ToInt32(str, 2), 16);

    local _base = BasicSettings.yb_100_dz_min
    self.view.basechip = ""

    if stringutil.IsNullOrEmpty(self.view.BaseInputField.text) then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲，你还没有设置房间底分", nil, nil, nil, "确 定")
        return "";
    else
        _base = tonumber(self.view.BaseInputField.text)

        if _base > 0 then
            self.view.basechip = tostring(_base)
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲，你设置的底分必须大于0！", nil, nil, nil, "确 定")
        end
    end

    if stringutil.IsNullOrEmpty(self.view.InInputField.text) then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲，你还没有设置房间入场分", nil, nil, nil, "确 定")
        return ""
    else
        local _in = tonumber(self.view.InInputField.text);
        if _in >= self.view.inchip then
            self.view.inchip = _in
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲，你设置的入场金币必须大于等于默认入场金币", nil, nil, nil, "确 定")
            return ""
        end
    end

    if stringutil.IsNullOrEmpty(self.view.OutInputField.text) then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲，你还没有设置房间出场分", nil, nil, nil, "确 定")
        return ""
    else
        local _out = tonumber(self.view.OutInputField.text)
        if _out >= self.view.outchip then
            self.view.outchip = _out
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲，你设置的出场金币必须大于等于默认出场金币", nil, nil, nil, "确 定")
            return ""
        end
    end

    self.gametype = 100
    self.maxinning = "0"
    self.scoreupperlimit = "0"
    self.maxrealplayer = "-1"

    self.keepStr = ""
    self.keepStr = self.keepStr .. KeepTogglesSelectedGameObject(self.view.GameTypeToggles)
    self.keepStr = self.keepStr .. KeepTogglesSelectedGameObject(self.view.PaiShuToggles)
    self.keepStr = self.keepStr .. KeepTogglesSelectedGameObject(self.view.DiFenToggles)
    self.keepStr = self.keepStr .. self.view.FanBeiGuiZeDropdown.value .. ","
    self.keepStr = self.keepStr .. KeepTogglesSelectedGameObject(self.view.ShangZhuangFenShuToggles)
    self.keepStr = self.keepStr .. self.keepStr .. KeepTogglesSelectedGameObject(self.view.ZuiDaQiangZhuangToggles)
    self.keepStr = self.keepStr .. KeepTogglesMultiSelectedGameObject(self.view.TeShuPaiXingToggles)
    self.keepStr = self.keepStr .. KeepTogglesMultiSelectedGameObject(self.view.OptToggles)
    self.keepStr = self.keepStr .. self.view.BaseInputField.text .. ","
    self.keepStr = self.keepStr .. self.view.InInputField.text .. ","
    self.keepStr = self.keepStr .. self.view.OutInputField.text
    --HelpFun.LogMain("keepStr:" .. self.keepStr)

    UnityEngine.PlayerPrefs.SetString("dn_room_option_choice", self.keepStr)

    local urlParams = string.format("maxinning=%s&scoreupperlimit=%s&roomtype=%s&gametype=%s&playingmethod=%s&maxrealplayer=%s&paytype=%s&ext=%s&basechip=%s&inchip=%s&outchip=%s",
                                     self.maxinning, 
                                     self.scoreupperlimit, 
                                     1, 
                                     self.gametype, 
                                     self.playingmethod, 
                                     self.maxrealplayer, 
                                     self.paytype, 
                                     ext, 
                                     self.view.basechip, 
                                     self.view.inchip, 
                                     self.view.outchip
                                )

    return urlParams
end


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
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( GameRoomInfo.error_info.message, nil, nil, nil, "确 定")
        end
    end)
end

--创建房间
local function CreateRoom( self )
	--HelpFun.LogMain("CreateRoom:")
	local mPayType = 0;

    local _name = self.view:GetGameChoose()
    --HelpFun.LogMain("_name:".._name)
    UnityEngine.PlayerPrefs.SetInt("game_type", tonumber(_name));
    
    local mCreateRoomURLParams = GetCreateRoomUrlParams( self, mPayType )
    --HelpFun.LogMain("mCreateRoomURLParams:"..mCreateRoomURLParams)
    CreateRoomREST(mCreateRoomURLParams)
end


function douniu_createroom_module:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    --HelpFun.LogMain("douniu_createroom_module _cmd:".._cmd)
    if _cmd == "btn_create_room" then
    	CreateRoom(self)
    elseif _cmd == "btn_close" then
        ModuleCache.ModuleManager.hide_module("douniu", "douniu_createroom")
	end
end


return douniu_createroom_module
