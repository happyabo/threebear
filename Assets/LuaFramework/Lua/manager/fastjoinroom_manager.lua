




local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance
---@class FastJoinRoomManager
FastJoinRoomManager = { }
local json = require("cjson")
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local CardMessageManager = require("manager.cardmessage_manager")


function FastJoinRoomManager.ReSet()
    
end

function FastJoinRoomManager.init()

end

--进入房间队列
function FastJoinRoomManager.FastJoinREST(gametype, level)
    local urlParams = string.format("maxinning=%s&scoreupperlimit=%s&roomtype=%s&gametype=%s&playingmethod=%s&level=%s&playercount=%s"
    , 0, 0, 0, gametype, 2, level, 0);
    Util.PostRestResult("fastgameroom", urlParams, 3000, function(ret)
        local fastJoinQueue = ModuleCache.Json.decode(ret)

        if fastJoinQueue.error_info == nil then
            if fastJoinQueue.queueid == 0 then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "服务器繁忙", nil, nil, nil, "确 定")
            else
                FastJoinRoomManager.FastJoinStatusREST(fastJoinQueue.queueid)
            end
         else
            if fastJoinQueue.error_info.code == "2002" then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( fastJoinQueue.error_info.message, function() 
                    FastJoinRoomManager.GetRoomInfoREST(fastJoinQueue.error_info.param)
                end, nil, nil, "确 定")
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( fastJoinQueue.error_info.message, nil, nil, nil, "确 定")
            end
           
         end
    end)
end


--已经有房间的加入房间
function FastJoinRoomManager.GetRoomInfoREST( roomID)
    local urlParams = string.format("version=%s", Const.Version);
    Util.GetRestResult("gameroom", roomID, urlParams, "", function(ret)
        local GameRoomInfo = ModuleCache.Json.decode(ret)
        if GameRoomInfo.error_info == nil then
            if GameRoomInfo.id == 0 then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "无效的房间号，请重新输入", nil, nil, nil, "确 定")
                return;
            end

            local GameServerinfo=ClientData.ServerInfo()
            GameServerinfo.uri=GameRoomInfo.roomvirtualip..":"..GameRoomInfo.port
            GameServerinfo.usesdk=(GameRoomInfo.isusesdk==1)
            GameServerinfo.ip = GameRoomInfo.roomvirtualip
            GameServerinfo.port = GameRoomInfo.port
            Const.GameServerinfo=GameServerinfo

            Const.roomId = GameRoomInfo.id;
            Const.roomnumber = GameRoomInfo.roomnumber;
            Const.gameType = GameRoomInfo.gametype;
            Const.playercount = GameRoomInfo.playercount;

            --HelpFun.LogMain('上线进入房间: ')
            FastJoinRoomManager.EnterRoom()

            ModuleCache.ModuleManager.hide_module("public", "joinroom")

        else
            ModuleCache.PlayerPrefsManager.SetString(AppData.PLAYER_PERFS_KEY_ROOMID, "")
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(GameRoomInfo.error_info.message, nil, nil, nil, "确 定")
        end
    end)
end

--房间信息
function FastJoinRoomManager.FastJoinStatusREST(queueid)

    Util.PutRestResult("fastgameroom/" .. queueid, "", function(ret)
        local fastJoinQueueStatus = ModuleCache.Json.decode(ret)
        if fastJoinQueueStatus.error_info == nil then
            if fastJoinQueueStatus.id == 0 then
                CSmartTimer:Subscribe(1, false, 0):OnComplete(function(t)
                    FastJoinRoomManager.FastJoinStatusREST(queueid)	
                end)
            else
                local GameServerinfo=ClientData.ServerInfo()
                GameServerinfo.uri=fastJoinQueueStatus.roomvirtualip..":"..fastJoinQueueStatus.port
                GameServerinfo.usesdk=(fastJoinQueueStatus.isusesdk==1)
                GameServerinfo.ip = fastJoinQueueStatus.roomvirtualip
                GameServerinfo.port = fastJoinQueueStatus.port
                Const.GameServerinfo=GameServerinfo


                Const.roomId = fastJoinQueueStatus.id
                Const.roomnumber = fastJoinQueueStatus.roomnumber
                Const.gameType = fastJoinQueueStatus.gametype
                Const.playercount = fastJoinQueueStatus.playercount

                --准备进入房间               
                FastJoinRoomManager.EnterRoom()
                
            end
        else
            CSmartTimer:Subscribe(1, false, 0):OnComplete(function(t)
                FastJoinRoomManager.FastJoinStatusREST(queueid)	
          end)
        end
    end)
end


function FastJoinRoomManager.EnterRoom(leagueRoom)
    CardMessageManager.ClientSocketConect(leagueRoom)
end

--服务器推送进入房间信息
function FastJoinRoomManager.RoomStructS2C_Response(RoomStructS2C )
    HelpFun.LogMain('PB推送进入房间: ' ..  tostring(RoomStructS2C))

    local GameServerinfo=ClientData.ServerInfo()
    GameServerinfo.uri=RoomStructS2C.roomvirtualip..":"..RoomStructS2C.port
    GameServerinfo.usesdk=(RoomStructS2C.isusesdk==1)
    GameServerinfo.ip = RoomStructS2C.roomvirtualip
    GameServerinfo.port = RoomStructS2C.port
    Const.GameServerinfo=GameServerinfo

    Const.roomId = RoomStructS2C.roomid
    Const.roomnumber = tonumber(RoomStructS2C.roomnumber)
    Const.gameType = RoomStructS2C.gametype
    CardMessageManager.subgameid=RoomStructS2C.subgameid

    local package = ""
    if Game_Data.GamePackageName[Const.gameType] ~= nil then
        package = Game_Data.GamePackageName[Const.gameType]
    end

    if (package ~= "") then
        ModuleCache.ModuleManager.show_module("public", "lwaiting")
        coroutine.start(function()
            while ModuleCache.PackageManager.loadingAssetBundleData[package] ~= nil do
                coroutine.wait(0.1)
            end
            --进房间 需要下载完成
            local updateinfo=ModuleCache.PackageManager.new_get_app_package_update_info(package)
            if updateinfo ~= nil and #updateinfo > 0 then
                ModuleCache.PackageManager.new_update_package_version(
                    package,
                    function()
                        FastJoinRoomManager.EnterRoom(1)
                    end
                )
            else
                FastJoinRoomManager.EnterRoom(1)
            end
        end)
    else
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
            string.format("未知游戏类型：%s", tostring(Const.gameType)),
            function()
            end
        )
    end

end

return FastJoinRoomManager;