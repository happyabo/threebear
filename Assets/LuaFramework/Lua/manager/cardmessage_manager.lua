local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance
---@class CardMessageManager
CardMessageManager = {}
local json = require("cjson")
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local cuocard = require("package.public.model.poker.cuocard")
local GameSDKInterface = ModuleCache.GameSDKInterface
--自循环间隔时间（秒）
local updateIntervalTime = 0.5
--超时检测（秒）
local ConnectTimeOut = 6
--重连错误最大次数 到了这里就会触发检查房间
local ReConnectTimes_MAX = 8
--从游戏服务器接收到false的最大次数 到了这里就会触发检查房间
local ReceiveFalse_MAX = 6

--客户端 网络序号 自增
CardMessageManager.clientid = 0
CardMessageManager.updateTimeId = -1
CardMessageManager.isConnected = false
CardMessageManager.isConnecting = false
CardMessageManager.lastConnecTime = 0
CardMessageManager.neednetwork = false
CardMessageManager.nowclientid = -1
CardMessageManager.needConnect = false
CardMessageManager.forcereconnect = false
CardMessageManager.ReConnectTimes = 0


function CardMessageManager.GetNetClientID( ... )
    CardMessageManager.clientid = CardMessageManager.clientid + 1
    return CardMessageManager.clientid
end

function CardMessageManager.ReSet()
    -- TableUtil.clearfield(CardMessageManager,"",0)

    CardMessageManager.RetryTimes = 0
    CardMessageManager.ReConnectTimes = 0
    CardMessageManager.clientSocket = nil
    CardMessageManager.LISTENREADYCallBack = nil
    CardMessageManager.Countdown = nil
    CardMessageManager.RoomInfoCallBack = nil
    CardMessageManager.BeforeExit = nil
    CardMessageManager.PositionCode = nil
    CardMessageManager.CardPositionStatusList = nil
    CardMessageManager.PaiJiuDiFen = nil
    CardMessageManager.BROperation = nil
    CardMessageManager.FangWeiTuiZhus = nil
    CardMessageManager.PointsRemain = nil
    CardMessageManager.PJ2TuiZhu = nil
    CardMessageManager.SendCard = nil
    CardMessageManager.PaiJiuBankerList = nil
    CardMessageManager.WinLoseTrend = nil
    CardMessageManager.PointsChange = nil
    CardMessageManager.Finish = nil
    CardMessageManager.RoundFinish = nil
    CardMessageManager.BRDouOnlineList = nil
    CardMessageManager.ShowButtons = nil
    CardMessageManager.PlayerStatus = nil
    CardMessageManager.ExitComfirm = nil
    CardMessageManager.ExitResult = nil
    CardMessageManager.CardTotalSummary = nil
    CardMessageManager.CloseClientSocket = nil
    CardMessageManager.CardSucExit = nil
    CardMessageManager.CardVoice = nil

    CardMessageManager.needCancelDissoveRoom = false
end

function CardMessageManager.init()
    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMD_RECEIVE_RoomConect,
        function(data)
            --HelpFun.LogMain("房间连接" .. #data)
            local roomConnected = json.decode(data)
            CardMessageManager.RoomConnected_Receive(roomConnected)
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_LISTENREADY,
        function(data)
            --HelpFun.LogMain("广播通知准备" .. #data)
            local ready = json.decode(data)
            if CardMessageManager.LISTENREADYCallBack then
                CardMessageManager.LISTENREADYCallBack()
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_RoomInfo,
        function(data)
            --HelpFun.LogMain("房间信息" .. #data)
            CardMessageManager.RoomInfoData = json.decode(data)
            local op = CardMessageManager.RoomInfoData.leagueinfo.leaguetableop
            local op = ModuleCache.Json.decode(op)
            CardMessageManager.voicesetting = op.voicesetting
            if CardMessageManager.RoomInfoCallBack then
                CardMessageManager.RoomInfoCallBack(CardMessageManager.RoomInfoData)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_COMMON_BeforeExit,
        function(data)
            --HelpFun.LogMain("退出房间" .. #data)
            local BeforeExit = json.decode(data)
            if CardMessageManager.BeforeExit then
                CardMessageManager.BeforeExit(BeforeExit)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_PositionCode,
        function(data)
            --HelpFun.LogMain("本人位置" .. #data)
            local PositionCode = json.decode(data)
            if CardMessageManager.PositionCode then
                CardMessageManager.PositionCode(PositionCode)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_CardPositionStatusList,
        function(data)
            print("房间玩家信息" .. #data)
            local StatusList = json.decode(data)
            if CardMessageManager.CardPositionStatusList then
                -- print("CardMessageManager.CardPositionStatusList isnot nil")
                CardMessageManager.CardPositionStatusList(StatusList)
            else
                -- print("CardMessageManager.CardPositionStatusList is nil")
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_PaiJiuDiFen,
        function(data)
            --HelpFun.LogMain("牌局底分" .. #data)
            local PaiJiuDiFen = json.decode(data)
            if CardMessageManager.PaiJiuDiFen then
                CardMessageManager.PaiJiuDiFen(PaiJiuDiFen)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_Countdown,
        function(data)
            --HelpFun.LogMain("倒计时状态------------------" .. #data)
            local Countdown = json.decode(data)
            if CardMessageManager.Countdown then
                CardMessageManager.Countdown(Countdown)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_BROperation,
        function(data)
            --HelpFun.LogMain("操作" .. #data)
            local BROperation = json.decode(data)
            if CardMessageManager.BROperation then
                CardMessageManager.BROperation(BROperation)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_FangWeiTuiZhus,
        function(data)
            --HelpFun.LogMain("下注金额的变化" .. #data)
            local FangWeiTuiZhus = json.decode(data)
            if CardMessageManager.FangWeiTuiZhus then
                CardMessageManager.FangWeiTuiZhus(FangWeiTuiZhus)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_PointsRemain,
        function(data)
            --HelpFun.LogMain("玩家金额的变化" .. #data)
            local PointsRemain = json.decode(data)
            if CardMessageManager.PointsRemain then
                CardMessageManager.PointsRemain(PointsRemain)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_PJ2TuiZhu,
        function(data)
            --HelpFun.LogMain("玩家下注" .. #data)
            local PJ2TuiZhu = json.decode(data)
            if CardMessageManager.PJ2TuiZhu then
                CardMessageManager.PJ2TuiZhu(PJ2TuiZhu)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_SendCard,
        function(data)
            --HelpFun.LogMain("发牌" .. #data)
            local SendCard = json.decode(data)
            if CardMessageManager.SendCard then
                CardMessageManager.SendCard(SendCard)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_PaiJiuBankerList,
        function(data)
            --HelpFun.LogMain("庄家例表" .. #data)
            local PaiJiuBankerList = json.decode(data)
            if CardMessageManager.PaiJiuBankerList then
                CardMessageManager.PaiJiuBankerList(PaiJiuBankerList)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_WinLoseTrend,
        function(data)
            --HelpFun.LogMain("输赢记录" .. #data)
            local WinLoseTrend = json.decode(data)
            if CardMessageManager.WinLoseTrend then
                CardMessageManager.WinLoseTrend(WinLoseTrend)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_PointsChange,
        function(data)
            --HelpFun.LogMain("分数变化" .. #data)
            local PointsChange = json.decode(data)
            if CardMessageManager.PointsChange then
                CardMessageManager.PointsChange(PointsChange)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CSM_CAST_Finish,
        function(data)
            --HelpFun.LogMain("结束" .. #data)
            local Finish = json.decode(data)
            if CardMessageManager.Finish then
                CardMessageManager.Finish(Finish)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_RoundFinish,
        function(data)
            --HelpFun.LogMain("一局结束" .. #data)
            local RoundFinish = json.decode(data)
            if CardMessageManager.RoundFinish then
                CardMessageManager.RoundFinish(RoundFinish)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_TextMessage,
        function(data)
            --HelpFun.LogMain("提示" .. #data)
            local TextMessage = json.decode(data)
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(TextMessage.message)
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_COMMON_BRDouOnlineList,
        function(data)
            --HelpFun.LogMain("在线玩家" .. #data)
            local BRDouOnlineList = json.decode(data)
            if CardMessageManager.BRDouOnlineList then
                CardMessageManager.BRDouOnlineList(BRDouOnlineList)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_ShowButtons,
        function(data)
            --HelpFun.LogMain("按钮状态" .. #data)
            local ShowButtons = json.decode(data)
            if CardMessageManager.ShowButtons then
                CardMessageManager.ShowButtons(ShowButtons)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_PlayerStatus,
        function(data)
            --HelpFun.LogMain("玩家状态" .. #data)
            local PlayerStatus = json.decode(data)
            if CardMessageManager.PlayerStatus then
                CardMessageManager.PlayerStatus(PlayerStatus)
            end
        end
    )
    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_CardSitDown,
        function(data)
            --HelpFun.LogMain("广播通知坐下" .. #data)
            local sit = json.decode(data)
            if CardMessageManager.SitDownCallBack then
                CardMessageManager.SitDownCallBack(sit)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_COMMON_XiaZhuang,
        function(data)
            --HelpFun.LogMain("广播通知下庄" .. #data)
            local xz = json.decode(data)
            if CardMessageManager.XiaZhuangCallBack then
                CardMessageManager.XiaZhuangCallBack(xz)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_ExpressCardNoice,
        function(data)
            --HelpFun.LogMain("广播表情聊天" .. #data)
            local xz = json.decode(data)
            if CardMessageManager.ExpressNoiceCallBack then
                CardMessageManager.ExpressNoiceCallBack(xz)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_CardNoice,
        function(data)
            --HelpFun.LogMain("广播文字聊天" .. #data)
            local xz = json.decode(data)
            if CardMessageManager.NoiceCallBack then
                CardMessageManager.NoiceCallBack(xz)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_RECEIVE_ExitComfirm,
        function(data)
            --HelpFun.LogMain("解散房间确认")
            UnityLogBlue("收到解散房间确认=================")
            local ExitComfirm = json.decode(data)
            if CardMessageManager.ExitComfirm then
                CardMessageManager.ExitComfirm(ExitComfirm)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_RECEIVE_ExitResult,
        function(data)
            --HelpFun.LogMain("解散房间结果")
            local ExitResult = json.decode(data)
            if CardMessageManager.ExitResult then
                CardMessageManager.ExitResult(ExitResult)
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_CardTotalSummary,
        function(data)
            --HelpFun.LogMain("大结算信息")
            local CardTotalSummary = json.decode(data)
            if CardMessageManager.CardTotalSummary then
                CardMessageManager.CardTotalSummary(CardTotalSummary)
            end
            LuaBridge.ClientSocket.CloseSocket(false)
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_CloseClientSocket,
        function(data)
            --HelpFun.LogMain("关闭网络连接")
            if CardMessageManager.CloseClientSocket then
                CardMessageManager.CloseClientSocket()
            end
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_REQUEST_CardExit,
        function(data)
            --HelpFun.LogMain("成功退出房间")
            local CardExit = json.decode(data)
            CardMessageManager.CardExit_Receive(CardExit)
        end
    )

    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_Error,
        function(data)
            --HelpFun.LogMain("服务器返回报错")
            local CAST_Error = json.decode(data)

            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(CAST_Error.erroMeesage)
        end
    )


    EventSystem.AddEventListener(
        Room_Request_Data.Message_ID.CMS_CAST_CardVoice,
        function(data)
            --HelpFun.LogMain("语音消息")
            local CardVoice = json.decode(data)
            if CardMessageManager.CardVoice then
                CardMessageManager.CardVoice(CardVoice)
            end
        end
    )

    EventSystem.AddEventListener(Room_Request_Data.Message_ID.CMS_CAST_SubGameExitRoom, 
        function (data)
            CardMessageManager.SubGameExitRoom_Cast(data)
        end
    )

    EventSystem.AddEventListener(Room_Request_Data.Message_ID.CMS_CAST_CancelDissoveRoom, 
        function (data)
            CardMessageManager.CancelDissoveRoom_Cast(data)
        end
    )
end


--建立连接
function CardMessageManager.ClientSocketConect(leagueRoom)
    ModuleCache.ModuleManager.show_module("public", "lwaiting")
    CardMessageManager.isConnected = false
    CardMessageManager.isConnecting = true
    CardMessageManager.leagueRoom = leagueRoom
    CardMessageManager.lastConnecTime = Time.realtimeSinceStartup
    CardMessageManager.ReConnectTimes = CardMessageManager.ReConnectTimes + 1
    CardMessageManager.needConnect = false
    CardMessageManager.forcereconnect = false

    if PB_Message_Manager.GameType == nil then
        PB_Message_Manager.GameType = Const.gameType
    end


    --大联盟进入的不用保存
    if leagueRoom == nil then
        ModuleCache.PlayerPrefsManager.SetString(AppData.PLAYER_PERFS_KEY_ROOMID, tostring(Const.roomnumber))
    end

    print("CardMessageManager.neednetwork = true")
    CardMessageManager.neednetwork = true
    CardMessageManager.nowclientid = CardMessageManager.GetNetClientID()
    CardMessageManager.clientSocket = LuaBridge.ClientSocket.ConnectDo(
        CardMessageManager.onEventChangeFn, 
        CardMessageManager.onReceiveMessageFn, 
        tostring(CardMessageManager.nowclientid)
    )

    -- 自循环逻辑 0.5秒执行一次
    CardMessageManager.updateTimeId = CSmartTimer:Subscribe(updateIntervalTime, false, 1):OnComplete(function(t)
        CardMessageManager.client_update()
    end).id
end


function CardMessageManager.ClientSocketReConect( leagueRoom )
    ModuleCache.ServerListManager.ChangeSever(
        function ( ... )
            CardMessageManager.ClientSocketConect(leagueRoom)
        end
    )
end

function CardMessageManager.client_update()
    -- HelpFun.LogMain("CardMessageManager.client_update start")
    if CardMessageManager.neednetwork then
        --执行update
        local isreconnect = false
        if CardMessageManager.forcereconnect then
            --如果600通知过来强制重连
            isreconnect = true
            CardMessageManager.forcereconnect = false
            CardMessageManager.needConnect = false
            CardMessageManager.ClientSocketConect(CardMessageManager.leagueRoom)
        elseif CardMessageManager.needConnect then
            CardMessageManager.needConnect = false
            isreconnect = true
            CardMessageManager.ClientSocketReConect(CardMessageManager.leagueRoom)
        else
            if CardMessageManager.isConnecting then
                local now = Time.realtimeSinceStartup
                local dec = now - CardMessageManager.lastConnecTime
                --HelpFun.LogMain("ConnectTimeOut="..tostring(ConnectTimeOut).."dec="..tostring(dec))
                if dec > ConnectTimeOut then
                    --连接超时 --发起重连
                    if not CardMessageManager.isConnected then
                        -- HelpFun.LogMain('connect check not clientConnected --------')
                        isreconnect = true
                        CardMessageManager.ClientSocketReConect(CardMessageManager.leagueRoom)
                    end
                end
            end
        end
        if isreconnect then
            print("CardMessageManager.ReConnectTimes="..tostring(CardMessageManager.ReConnectTimes))
            if CardMessageManager.ReConnectTimes >= ReConnectTimes_MAX then
                --一直连不上游戏服务器 让服务器检测下房间状态
                CardMessageManager.LeagueCheckTableStatus()
            end
        end
        
        --没有重连 这个time继续检测 重连会产生新的time
        if not isreconnect then
            CardMessageManager.updateTimeId = CSmartTimer:Subscribe(updateIntervalTime, false, 1):OnComplete(function(t)
                CardMessageManager.client_update()
            end).id
        else
            CardMessageManager.updateTimeId = -1
        end
    end
end


function CardMessageManager.forcereconnect(leagueRoom)
    print("CardMessageManager.updateTimeId="..CardMessageManager.updateTimeId)
    if CardMessageManager.updateTimeId <= 0 then
        CardMessageManager.ClientSocketConect(leagueRoom)
    else
        CardMessageManager.neednetwork = true
        CardMessageManager.leagueRoom = leagueRoom
        CardMessageManager.forcereconnect = true
        CardMessageManager.ReConnectTimes = 0
    end
end

--[[
接收数据
]]
function CardMessageManager.onReceiveMessageFn( clientid, receiveData )
    --print("onReceiveMessageFn CardMessageManager.nowclientid="..tostring(CardMessageManager.nowclientid)..",clientid="..tostring(clientid))
    --print("onReceiveMessageFn CardMessageManager.nowclientid="..tostring(CardMessageManager.nowclientid)..",clientid="..tostring(clientid)..",receiveData.nMsgID="..tostring(receiveData.nMsgID))
    if clientid == tostring(CardMessageManager.nowclientid) then
        EventSystem.FireEventListener(receiveData.nMsgID, receiveData.msg)
    end
end

--[[
    网络状态变化
]]
function CardMessageManager.onEventChangeFn( clientid, status, errinfo )
    print("onEventChangeFn CardMessageManager.nowclientid="..tostring(CardMessageManager.nowclientid)
            ..",clientid="..tostring(clientid)
            ..",status="..tostring(status)
            ..",errinfo="..tostring(errinfo))
    if CardMessageManager.neednetwork and clientid == tostring(CardMessageManager.nowclientid) then
        if status == "Connected" then
            CardMessageManager.isConnected = true
            LuaBridge.ClientSocket.GetInstance():SendMessage(tostring(Const.roomId))
        elseif status == "HeartTimeout" then
            CardMessageManager.needConnect = true
        elseif status == "ConnectError" then
            CardMessageManager.needConnect = true
        elseif status == "HeartError" then
            CardMessageManager.needConnect = true
        elseif status == "ConnectFail" then
            CardMessageManager.needConnect = true
        elseif status == "SendError" then
            CardMessageManager.needConnect = true
        end
    end
end

--房间连接
function CardMessageManager.RoomConnected_Receive(data)
    coroutine.start(function()
        print("RoomConnected_Receive "..tostring(data.result))
        if data.result == true then
            if data.clientIp and data.clientIp ~= "" then
                Const.ClientIp = data.clientIp
            end
            CardMessageManager.RetryTimes = 0  
            CardMessageManager.ReConnectTimes = 0 --进到房间这里算重连结束   
            CardMessageManager.init()
            print("RoomConnected_Receive loadgameui")
            CardMessageManager:LoadGameUI()
        else
            if CardMessageManager.RetryTimes == nil or CardMessageManager.RetryTimes <= 1 then
                --如果前面2次的话 马上再来一次
                coroutine.wait(0.1)
            else
                coroutine.wait(0.5)
            end
            
            CardMessageManager.RetryTimes = (CardMessageManager.RetryTimes and CardMessageManager.RetryTimes or 0) + 1
            if CardMessageManager.RetryTimes >= ReceiveFalse_MAX then
                CardMessageManager.LeagueCheckTableStatus()
            else
                LuaBridge.ClientSocket.GetInstance():SendMessage(tostring(Const.roomId))
            end
        end
    end)
    
end

--[[
触发检查房间
]]
function CardMessageManager.LeagueCheckTableStatus( ... )
    PB_Message_Manager.LeagueCheckTableStatus_Request()
    print("结束发送请求检查房间信息")
    CardMessageManager.needConnect = true
    CardMessageManager.forcereconnect = false
    CardMessageManager.RetryTimes = 0    
    CardMessageManager.ReConnectTimes = 0 --触发保护算重连结束    
end

--成功退出房间
function CardMessageManager.CardExit_Receive(data)
    print("CardMessageManager.CardExit_Receive")
    if data.status then
        CardMessageManager.HandleCardExit()
    end
end

function CardMessageManager:LoadGameUI()
    print("LoadGameUI")
    --进界面之前把以前的回调事情清除
    CardMessageManager.ReSet()

    CardMessageManager.DestroyAllTable()
    if Const.gameType == Game_Data.GameID.BRNN then
        ModuleCache.ModuleManager.show_module("bairenniuniu", "bairenniuniu_table")
    elseif Const.gameType == Game_Data.GameID.DouNiu then
        ModuleCache.ModuleManager.show_module("douniu", "douniu_table")
    elseif Const.gameType == Game_Data.GameID.SSS then
        if CardMessageManager.subgameid==SSS_Define.SubGame.MP then
            ModuleCache.ModuleManager.show_module("sss", "sss_mptable")
        else    
            ModuleCache.ModuleManager.show_module("sss", "sss_table")
        end
    elseif Const.gameType == Game_Data.GameID.PDK then
        ModuleCache.ModuleManager.show_module("pdk", "pdk_table")
    elseif Const.gameType == Game_Data.GameID.ZJH then
        ModuleCache.ModuleManager.show_module("goldflower", "goldflower_table")
    elseif Const.gameType == Game_Data.GameID.PJ then
        ModuleCache.ModuleManager.show_module("pj", "pj_table")
    elseif Const.gameType == Game_Data.GameID.DGN then
        ModuleCache.ModuleManager.show_module("bullfight", "bull_table")
    elseif Const.gameType == Game_Data.GameID.SSSMP then
        ModuleCache.ModuleManager.show_module("sssmp", "sssmp_table")
    elseif Const.gameType == Game_Data.GameID.WZMJ then
        CardMessageManager.LoadMajiangUI("WZMJ")
    elseif Const.gameType == Game_Data.GameID.YQMJ then
        CardMessageManager.LoadMajiangUI("YQMJ")
    elseif Const.gameType == Game_Data.GameID.SCMJ then
        CardMessageManager.LoadMajiang13UI("SCMJ")
    elseif Const.gameType == Game_Data.GameID.SGD then
        ModuleCache.ModuleManager.show_module("sgd", "sgdtable")
    elseif Const.gameType == Game_Data.GameID.MPQZ then
        ModuleCache.ModuleManager.show_module("mpqz", "mpqz_table")
    end

    ModuleCache.ModuleManager.hide_module("public", "lwaiting")

    local paomadeng = ModuleCache.ModuleManager.get_module("public", "paomadeng")
    if paomadeng then
        paomadeng:CloseAllNotice()
    end
end

function CardMessageManager.LoadMajiangUI(name)
    AppData.Game_Name = name
    ModuleCache.FunctionManager.unpackLuaScript("package.majiang.module.table.table_module")
    ModuleCache.ModuleManager.show_module("majiang", "table")
end

function CardMessageManager.LoadMajiang13UI(name)
    AppData.Game_Name = name
    ModuleCache.FunctionManager.unpackLuaScript("package.majiang13.module.table.table_module")
    ModuleCache.ModuleManager.show_module("majiang13", "table")
end

--退出房间
function CardMessageManager.ExitRoom()
    if LuaBridge.ClientSocket.IsSocketExist() then
        local CardExit = {}
        CardExit.status = false
        CardMessageManager.CardExit_Request(CardExit)
    else
        CardMessageManager.HandleCardExit()
    end
end

--退出
function CardMessageManager.HandleCardExit()
    print("---------------HandleCardExit")
    CardMessageManager.DestroyAllTable()

    print("CardMessageManager.neednetwork false")
    CardMessageManager.neednetwork = false
    if CardMessageManager.updateTimeId > 0 then
        CSmartTimer:Kill(CardMessageManager.updateTimeId)
    end
    print("---------------HandleCardExit CSmartTimer:Kill")
    --关闭网络连接
    LuaBridge.ClientSocket.CloseSocket(false)

    print("---------------HandleCardExit LuaBridge.ClientSocket.CloseSocket(false)")
    ModuleCache.PlayerPrefsManager.SetString(AppData.PLAYER_PERFS_KEY_ROOMID, "")

    PB_Message_Manager.GameType = nil

    print("---------------HandleCardExit begin CardExitDo")
    CardMessageManager.CardExitDo()
    
end

--[[

退出游戏调用

]]
function CardMessageManager.CardExitDo(  )
    print("--------------- CardExitDo")
    if CardMessageManager.CardSucExit then
        pcall(CardMessageManager.CardSucExit)
    end
    if CardMessageManager.DoLeagueOnExit then
        pcall(CardMessageManager.DoLeagueOnExit)
    end

    print("--------------- CardExitDo checkshow")
    ModuleCache.ModuleManager.hide_module("public", "splash")
    ModuleCache.ModuleManager.hide_module("public", "login")
    
    local leagueModule = ModuleCache.ModuleManager.get_module("public", "leaguemain")
    if leagueModule ~= nil and leagueModule.data ~= nil then
        print("---------------show leaguemain")
        leagueModule.data.gameType = leagueModule.gameType
        leagueModule.data.childGameType = leagueModule.childGameType
        leagueModule:show(leagueModule.data)
    else    --联盟没打开就显示大厅
        print("----------------show hall")
        local data = {}
        data.justShow = true
        ModuleCache.ModuleManager.show_module("public", "hall", data)
    end
end

--发送消息
function CardMessageManager.SendMessage(id, msg)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(id, json.encode(CardMessageManager.GetBaseMsg(msg)))
    end 
end

--在线玩家请求
function CardMessageManager.BRDouOnlineList_Request(BRDouOnlineList)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_COMMON_BRDouOnlineList, json.encode(CardMessageManager.GetBaseMsg(BRDouOnlineList)))
    end
end

--下注请求
function CardMessageManager.PJ2TuiZhu_Request(PJ2TuiZhu)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_CAST_PJ2TuiZhu, json.encode(CardMessageManager.GetBaseMsg(PJ2TuiZhu)))
    end
end

--上庄请求
function CardMessageManager.PaiJiuShangZhuang_Request(PaiJiuShangZhuang)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_CAST_PaiJiuShangZhuang, json.encode(CardMessageManager.GetBaseMsg(PaiJiuShangZhuang)))
    end
end

--房间准备
function CardMessageManager.AuthInfo_Request(AuthInfo)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_REQUEST_AUTHINFO, json.encode(CardMessageManager.GetBaseMsg(AuthInfo)))
    end
end

--退出房间请求
function CardMessageManager.BeforeExit_Request(BeforeExit)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_COMMON_BeforeExit, json.encode(CardMessageManager.GetBaseMsg(BeforeExit)))
    end
end

--真正退出房间
function CardMessageManager.CardExit_Request(CardExit)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_REQUEST_CardExit, json.encode(CardMessageManager.GetBaseMsg(CardExit)))
    end
end

--退出房间申请
function CardMessageManager.CardExitApply_Request(CardExitApply)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        UnityLogBlue("退出房间申请=======")
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_REQUEST_CardExitApply, json.encode(CardMessageManager.GetBaseMsg(CardExitApply)))
    end
end

--回答解决房间申请
function CardMessageManager.ExitConfigResult_Request(ExitComfirmResult)
    UnityLogBlue("回答解散房间申请=========="..tostring(ExitComfirmResult.status))
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_REQUEST_ExitComfirmResult, json.encode(CardMessageManager.GetBaseMsg(ExitComfirmResult)))
    end
end

--玩家准备
function CardMessageManager.CardReady_Request(CardReady)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_CAST_CardReady, json.encode(CardMessageManager.GetBaseMsg(CardReady)))
    end
end

--玩家坐下
function CardMessageManager.CardSitDown_Request(CardSitDown)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_CAST_CardSitDown, json.encode(CardMessageManager.GetBaseMsg(CardSitDown)))
    end
end

--玩家下庄
function CardMessageManager.CardXiaZhuang_Request(xz)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_COMMON_XiaZhuang, json.encode(CardMessageManager.GetBaseMsg(xz)))
    end
end

function CardMessageManager.CardNoice_Request(noice)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_CAST_CardNoice, json.encode(CardMessageManager.GetBaseMsg(noice)))
    end
end

function CardMessageManager.CardExpressNoice_Request(noice)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_CAST_ExpressCardNoice, json.encode(CardMessageManager.GetBaseMsg(noice)))
    end
end


--玩家坐下
function CardMessageManager.WatchSitDown_Request(WatchSitDown)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_CAST_WatchSitDown, json.encode(CardMessageManager.GetBaseMsg(WatchSitDown)))
    end
end



--发送语音
function CardMessageManager.CardVoice_Request(CardVoice)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(Room_Request_Data.Message_ID.CMS_CAST_CardVoice, json.encode(CardMessageManager.GetBaseMsg(CardVoice)))
    end
end

--销毁所有桌子
function CardMessageManager.DestroyAllTable(bDestroyAlertLog)
    --销毁子游戏界面
    ModuleCache.ModuleManager.destroy_package("douniu")
    ModuleCache.ModuleManager.destroy_package("sss")
    ModuleCache.ModuleManager.destroy_package("pdk")
    ModuleCache.ModuleManager.destroy_package("goldflower")
    ModuleCache.ModuleManager.destroy_package("pj")
    ModuleCache.ModuleManager.destroy_package("bullfight")
    ModuleCache.ModuleManager.destroy_package("sssmp")
    ModuleCache.ModuleManager.destroy_package("majiang")
    ModuleCache.ModuleManager.destroy_package("sgd")
    ModuleCache.ModuleManager.destroy_package("mpqz")


    ModuleCache.ModuleManager.destroy_module("public", "totalsummary")
    if bDestroyAlertLog == nil or bDestroyAlertLog == true then
        ModuleCache.ModuleManager.hide_module("public", "alertdialog")
    end
    
    cuocard:hide()
end

--服务器发来退出房间 
function CardMessageManager.SubGameExitRoom_Cast(data)
    --退到联盟
    CardMessageManager.HandleCardExit()
end

--取消解散房间选择
function CardMessageManager.CancelDissoveRoom_Cast(jdata)
    local data = json.decode(jdata)
    UnityLogBlue("CardMessageManager取消解散房间选择=========="..tostring(data.result))
    if data.result == false then
        if CardMessageManager.needCancelDissoveRoom then
            local module = ModuleCache.ModuleManager.get_module("public", "alertdialog")
            module:hide()
        end
    end
end


function CardMessageManager.GetBaseMsg(msg)
    msg.sm = 0
    msg.nic = false
    return msg
end

return CardMessageManager
