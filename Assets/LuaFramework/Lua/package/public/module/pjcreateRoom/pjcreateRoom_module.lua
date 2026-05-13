local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local CreateRoomModule = class("BullFight.CreateRoomModule", ModuleBase)
local Room_Request_Data = require('package.public.model.Room_Request_Data')

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager


local HelpFun = HelpFun
local CardMessageManager = require("manager.cardmessage_manager")

function CreateRoomModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "pjcreateroom_view", "pjcreateroom_model", ...)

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
    
end

--创建房间请求
function CreateRoomModule:CreateRoom()
    local urlParams = string.format("maxinning=%s&scoreupperlimit=%s&roomtype=%s&gametype=%s&playingmethod=%s&maxrealplayer=%s" ..
    "&paytype=%s&ext=%s&groupid=%s&basechip=%s&inchip=%s&outchip=%s&apptype=%s"
    , self.view:GetSSSRound(), 0, 1, self.view:GetGameType(), self.view:GetPlayingMethod(), self.view:GetPlayerCount(), 0, 0, 0, 1, 1, 1, Const.AppType)

    self:CreateRoomREST(urlParams)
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
