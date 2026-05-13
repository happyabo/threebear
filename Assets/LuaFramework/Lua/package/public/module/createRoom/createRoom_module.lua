local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local CreateRoomModule = class("BullFight.CreateRoomModule", ModuleBase)
local stringutil = require('util.string_util')
local Room_Request_Data = require('package.public.model.Room_Request_Data')

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager


local HelpFun = HelpFun
local CardMessageManager = require("manager.cardmessage_manager")

function CreateRoomModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "createroom_view", "createroom_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function CreateRoomModule:on_module_inited()

end

-- 绑定module层的交互事件
function CreateRoomModule:on_module_event_bind()
    
end

-- 绑定Model层事件，模块内交互
function CreateRoomModule:on_model_event_bind()
    
   

end



function CreateRoomModule:on_show()
    self:ShowGameType();
end

function CreateRoomModule:ShowGameType()
    for i=1,#self.view.gameTypePart do
        self.view.gameTypePart[i]:SetActive(false);
    end
    for i=1,#self.view.gameTypeToggles do
        if self.view.gameTypeToggles[i].isOn then
            self.view.gameTypePart[i]:SetActive(true);
            return
        end
    end
end

function CreateRoomModule:GetPdkUrlParams()
    local maxinning = "0";
    local scoreupperlimit = "0";
    local roomtype='1';
    local gametype='700';
    local playingmethod=self:GetPdkPlayingmethod(); 
    local maxrealplayer=tostring(self.view.gameTypeData.pdkTypeData.playrNum);
    local paytype='0';
    local ext='0';
    local basechip='0';
    local inchip='0';
    local outchip='0';
    local urlParams = string.format("maxinning=%s&scoreupperlimit=%s&roomtype=%s&gametype=%s&playingmethod=%s&maxrealplayer=%s&paytype=%s&ext=%s&basechip=%s&inchip=%s&outchip=%s",
    maxinning, 
    scoreupperlimit, 
    roomtype, 
    gametype, 
    playingmethod, 
    maxrealplayer, 
    paytype, 
    ext, 
    basechip, 
    inchip, 
    outchip
    )
    print('urlParams+++++++++++++++++++',urlParams);
    return urlParams
end

function CreateRoomModule:GetPdkPlayingmethod()
    local str=''
    str=str..tostring(self.view.gameTypeData.pdkTypeData.type)
    str=str..tostring(self.view.gameTypeData.pdkTypeData.souJu)
    str=str..tostring(self.view.gameTypeData.pdkTypeData.boomChoose)
    str=str..tostring(self.view.gameTypeData.pdkTypeData.fourForCards)
    str=str..stringutil.ToInt32(self:GetTogglesMultiSelectedGameObjectNameByArray(self.view.pdkGamePlayToggle,0,2), 2)
    return str
end

function CreateRoomModule:GetTogglesMultiSelectedGameObjectNameByArray(Togglearr, start_index, count)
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

--创建房间请求
function CreateRoomModule:CreateRoom()
    local urlParams='';
    if self.view.gameTypeToggles[1].isOn then
        urlParams=string.format("maxinning=%s&scoreupperlimit=%s&roomtype=%s&gametype=%s&playingmethod=%s&maxrealplayer=%s" ..
        "&paytype=%s&ext=%s&groupid=%s&basechip=%s&inchip=%s&outchip=%s&apptype=%s"
        , self.view:GetSSSRound(), 0, 1, self.view:GetGameType(), self.view:GetPlayingMethod(), self.view:GetPlayerCount(), 0, 0, 0, 1, 1, 1, Const.AppType)    
    elseif self.view.gameTypeToggles[2].isOn then
        urlParams=self:GetPdkUrlParams();
    end
    self:CreateRoomREST(urlParams);
end

function CreateRoomModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj.name == "ImageBack" then
        ModuleCache.ModuleManager.hide_module("public", "createroom")
    elseif (obj.name == "CreateRoomBtn") then
        self:CreateRoom()
        --HelpFun.LogMain("点击创建房间")
    end
end


function CreateRoomModule:CreateRoomREST(urlParams)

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


return CreateRoomModule
