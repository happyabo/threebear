




local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance
---@class PB_Message_Manager
PB_Message_Manager = { }
local json = require("cjson")
local PB_Static_Data = require('package.public.model.pb_static_data')
local NetClientManager = ModuleCache.net.NetClientManager
local pbData  = require('package.public.model.net.protol.MessageStruct_pb')
local stringutil = require('util.string_util')
local PackageModuleEvent = require("core.package_module_event")

local GameSDKInterface = ModuleCache.GameSDKInterface


PB_Message_Manager.client = nil
PB_Message_Manager.lastUpdateTime = 0
PB_Message_Manager.UpdateBeatTime = 5
PB_Message_Manager.GameType = nil

--最大重连次数 目前已加盾重连次数加大（相当于不限制重连次数）
PB_Message_Manager.MaxReconectNum=1000000
PB_Message_Manager.ReconectNum=0

PB_Message_Manager.BullFightInRoomTag = false   --斗公牛在房间的标记


function PB_Message_Manager.ReSet()
    PB_Message_Manager.LeagueListS2C = nil
    PB_Message_Manager.LoginS2C = nil
    PB_Message_Manager.SetDefaultC2S = nil
    PB_Message_Manager.LeagueMemberListS2C = nil
    PB_Message_Manager.LeagueMemberS2C = nil
    PB_Message_Manager.LeagueMemberRefresh = nil
    PB_Message_Manager.FindPlayerForPhoneNumber = nil
    PB_Message_Manager.LeagueAddMember = nil
    PB_Message_Manager.LeagueTableListS2C = nil
    PB_Message_Manager.LeagueTableDetailS2C = nil
    PB_Message_Manager.LeagueTableRefresh = nil
    PB_Message_Manager.LeagueApplyListS2C = nil
    PB_Message_Manager.LeagueApplyHandleS2C = nil
    PB_Message_Manager.LeaguePartnerListS2C = nil
    PB_Message_Manager.LeagueRefresh = nil
    PB_Message_Manager.LeaguePartnerDetailS2C = nil
    PB_Message_Manager.CreateTableC2S = nil
    PB_Message_Manager.LeaguePartnerUpdateS2C = nil
    PB_Message_Manager.LeagueTableDeleteS2C = nil
    PB_Message_Manager.LeagueSetS2C=nil
    PB_Message_Manager.LeaguePartberPriListS2C = nil
    PB_Message_Manager.LeagueAdListS2C = nil
    PB_Message_Manager.LeagueAllRecordListS2C = nil
    PB_Message_Manager.LeaguePartnerRecordListS2C = nil
    PB_Message_Manager.LeaguePartnerPuisneS2C = nil
    PB_Message_Manager.KickoutLeagueS2C = nil
    PB_Message_Manager.LeagueKickout = nil
    PB_Message_Manager.GoldRefresh = nil
    PB_Message_Manager.RedMessage= nil
    PB_Message_Manager.BroadcastS2C= nil
    PB_Message_Manager.LeagueTableOprationS2C=nil
    PB_Message_Manager.LeagueTotalCommissionListS2C=nil
    PB_Message_Manager.LeagueUserCommissionListS2C=nil
    PB_Message_Manager.LeagueGetMyAdS2C = nil
    PB_Message_Manager.SystemAdS2C = nil
    PB_Message_Manager.LeagueListS2C_Data = nil

    PB_Message_Manager.StopHeart()
end

--[[
关闭心跳
]]
function PB_Message_Manager.StopHeart( ... )
    UpdateBeat:Remove(PB_Message_Manager.UpdateBeat, PB_Message_Manager)
    PB_Message_Manager.HeartBeat = true
end

--[[
重置心跳
]]
function PB_Message_Manager.ResetHeart( ... )
    PB_Message_Manager.StopHeart()
    UpdateBeat:Add(PB_Message_Manager.UpdateBeat, PB_Message_Manager)
    --HelpFun.LogMain("UpdateBeat:Add")
end

function PB_Message_Manager.init()
    PB_Message_Manager.StopHeart()

    PB_Message_Manager.client = NetClientManager.init_client('League')

    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.Heartbeat,
        function(data)
            PB_Message_Manager.Heartbeat_Response()
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LoginS2C,
        function(data)
            local LoginS2C = pbData.LoginS2C()
            LoginS2C:ParseFromString(data)
            PB_Message_Manager.LoginS2C_Response(LoginS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueCreateC2S,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.LeagueCreateC2S_Response(MsgS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.JoinLeagueC2S,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.JoinLeagueC2S_Response(MsgS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueListC2S,
        function(data)
            local LeagueListS2C = pbData.LeagueListS2C()
            LeagueListS2C:ParseFromString(data)
            PB_Message_Manager.LeagueListC2S_Response(LeagueListS2C)
            
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.BroadcastS2C,
        function(data)
            local BroadcastS2C = pbData.BroadcastS2C()
            BroadcastS2C:ParseFromString(data)
            PB_Message_Manager.BroadcastS2C_Response(BroadcastS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.ErrorS2C,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.ErrorS2C_Response(MsgS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.SetDefaultC2S,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.SetDefaultC2S_Response(MsgS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueMemberListS2C,
        function(data)
            local LeagueMemberListS2C = pbData.LeagueMemberListS2C()
            LeagueMemberListS2C:ParseFromString(data)
            PB_Message_Manager.LeagueMemberListS2C_Response(LeagueMemberListS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LookAtLeagueMember,
        function(data)
            local LeagueMemberS2C = pbData.LeagueMemberS2C()
            LeagueMemberS2C:ParseFromString(data)
            PB_Message_Manager.LookAtLeagueMember_Response(LeagueMemberS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.SetLeagueMemberPower,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.SetLeagueMemberPower_Response(MsgS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueSinglePushMsgS2C,
        function(data)
            local LeagueSinglePushMsgS2C = pbData.LeagueSinglePushMsgS2C()
            LeagueSinglePushMsgS2C:ParseFromString(data)
            PB_Message_Manager.LeagueSinglePushMsgS2C_Response(LeagueSinglePushMsgS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.FindPlayerForPhoneNumber,
        function(data)
            local LeagueMemberS2C = pbData.LeagueMemberS2C()
            LeagueMemberS2C:ParseFromString(data)
            PB_Message_Manager.FindPlayerForPhoneNumber_Response(LeagueMemberS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueAddMember,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.LeagueAddMember_Response(MsgS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.CreateTableC2S,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.CreateTableC2S_Response(MsgS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueTableListS2C,
        function(data)
            local LeagueTableListS2C = pbData.LeagueTableListS2C()
            LeagueTableListS2C:ParseFromString(data)
            PB_Message_Manager.LeagueTableListS2C_Response(LeagueTableListS2C)
        end
    )
    
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueTableDetailS2C,
        function(data)
            local LeagueTableDetailS2C = pbData.LeagueTableDetailS2C()
            LeagueTableDetailS2C:ParseFromString(data)
            PB_Message_Manager.LeagueTableDetailS2C_Response(LeagueTableDetailS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueTableJoinS2C,
        function(data)
            local LeagueTableOprationS2C = pbData.LeagueTableOprationS2C()
            LeagueTableOprationS2C:ParseFromString(data)
            PB_Message_Manager.LeagueTableJoinS2C_Response(LeagueTableOprationS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.JoinGameRoomS2C,
        function(data)
            local RoomStructS2C = pbData.RoomStructS2C()
            RoomStructS2C:ParseFromString(data)
            PB_Message_Manager.RoomStructS2C_Response(RoomStructS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueTableClearS2C,
        function(data)
            local LeagueTableOprationS2C = pbData.LeagueTableOprationS2C()
            LeagueTableOprationS2C:ParseFromString(data)
            PB_Message_Manager.LeagueTableClearS2C_Response(LeagueTableOprationS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueTableDeleteS2C,
        function(data)
            local LeagueTableOprationS2C = pbData.LeagueTableOprationS2C()
            LeagueTableOprationS2C:ParseFromString(data)
            PB_Message_Manager.LeagueTableDeleteS2C_Response(LeagueTableOprationS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueApplyListS2C,
        function(data)
            local LeagueApplyListS2C = pbData.LeagueApplyListS2C()
            LeagueApplyListS2C:ParseFromString(data)
            PB_Message_Manager.LeagueApplyListS2C_Response(LeagueApplyListS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueApplyHandleS2C,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.LeagueApplyHandleS2C_Response(MsgS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeaguePartnerListC2S,
        function(data)
            local LeaguePartnerListS2C = pbData.LeagueCommissionLogListS2C()
            LeaguePartnerListS2C:ParseFromString(data)
            PB_Message_Manager.LeaguePartnerListS2C_Response(LeaguePartnerListS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeaguePartnerDetailC2S,
        function(data)
            local LeaguePartnerDetailS2C = pbData.LeaguePartnerDetailS2C()
            LeaguePartnerDetailS2C:ParseFromString(data)
            PB_Message_Manager.LeaguePartnerDetailS2C_Response(LeaguePartnerDetailS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.SetLeaguePartnerUpdata,
        function(data)
            local LeaguePartnerUpdateS2C = pbData.LeaguePartnerUpdateS2C()
            LeaguePartnerUpdateS2C:ParseFromString(data)
            PB_Message_Manager.LeaguePartnerUpdateS2C_Response(LeaguePartnerUpdateS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueSetC2S,
        function(data)
            local LeagueSetS2C = pbData.IdWithStrS2C()
            LeagueSetS2C:ParseFromString(data)
            PB_Message_Manager.LeagueSetS2C_Response(LeagueSetS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeaguePartberPriListS2S,
        function(data)
            local LeaguePartberPriListS2C = pbData.LeaguePartberPriListS2C()
            LeaguePartberPriListS2C:ParseFromString(data)
            PB_Message_Manager.LeaguePartberPriListS2C_Response(LeaguePartberPriListS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueNoticeC2S,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.LeagueNoticeS2C_Response(MsgS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueGetNoticeC2S,
        function(data)
            local LeagueAdListS2C = pbData.LeagueAdListS2C()
            LeagueAdListS2C:ParseFromString(data)
            PB_Message_Manager.LeagueAdListS2C_Response(LeagueAdListS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueAllRecordListC2S,
        function(data)
            local LeagueAllRecordListS2C = pbData.LeagueCommissionLogListS2C()
            LeagueAllRecordListS2C:ParseFromString(data)
            PB_Message_Manager.LeagueAllRecordListS2C_Response(LeagueAllRecordListS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeaguePartnerLogC2S,
        function(data)
            local LeaguePartnerRecordListS2C = pbData.LeaguePlayerCommissionLogListS2C()
            LeaguePartnerRecordListS2C:ParseFromString(data)
            PB_Message_Manager.LeaguePartnerRecordListC2S_Response(LeaguePartnerRecordListS2C)
        end
    )
    
    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeaguePartnerPuisneC2S,
        function(data)
            local LeaguePartnerPuisneS2C = pbData.LeagueCommissionLogListS2C()
            LeaguePartnerPuisneS2C:ParseFromString(data)
            PB_Message_Manager.LeaguePartnerPuisneS2C_Response(LeaguePartnerPuisneS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.QuitLeagueC2S,
        function(data)
            local MsgS2C = pbData.MsgS2C()
            MsgS2C:ParseFromString(data)
            PB_Message_Manager.QuitLeagueC2S_Response(MsgS2C)
        end
    )


    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.KickoutLeagueC2S,
        function(data)
            local ThreeIdC2S = pbData.ThreeIdC2S()
            ThreeIdC2S:ParseFromString(data)
            PB_Message_Manager.KickoutLeagueC2S_Response(ThreeIdC2S)
        end
    )


    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.RepeatLogin,
        function(data)
            ModuleCache.GameManager.logout()
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                "账号在其它地方登陆，请重新登陆",
                function()
                    
                end
            )

        end
    )


    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueTotalCommissionLogC2S,
        function(data)
            local LeagueTotalCommissionListS2C = pbData.LeagueTotalCommissionListS2C()
            LeagueTotalCommissionListS2C:ParseFromString(data)
            PB_Message_Manager.LeagueTotalCommissionListS2C_Response(LeagueTotalCommissionListS2C)
        end
    )


    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueUserTotalCommissionLogC2S,
        function(data)
            local LeagueUserCommissionListS2C = pbData.LeagueUserCommissionListS2C()
            LeagueUserCommissionListS2C:ParseFromString(data)
            PB_Message_Manager.LeagueUserCommissionListS2C_Response(LeagueUserCommissionListS2C)
        end
    )

    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.LeagueGetMyAdC2S,
        function(data)
            local LeagueAdS2C = pbData.LeagueAdS2C()
            LeagueAdS2C:ParseFromString(data)
            PB_Message_Manager.LeagueGetMyAdS2C_Response(LeagueAdS2C)
        end
    )


    PBEventSystem.AddEventListener(
        PB_Static_Data.Message_ID.SystemAdS2C,
        function(data)
            local SystemAdListS2C = pbData.SystemAdListS2C()
            SystemAdListS2C:ParseFromString(data)
            if PB_Message_Manager.SystemAdS2C then
                PB_Message_Manager.SystemAdS2C(SystemAdListS2C)
            end
        end
    )


end


-- 客户端主动断开重新连接
function PB_Message_Manager.ReConect()
    PB_Message_Manager.GameType=nil
    ModuleCache.net.NetClientManager.disconnect_all_client()
    PB_Message_Manager.ClientConect(true)
end








--建立连接
function PB_Message_Manager.ClientConect(isOnLine)
    PB_Message_Manager.isOnLine = isOnLine
    PB_Message_Manager.init()
    local ip = ""
    local port = 0
    ModuleCache.ServerListManager.ChangeSever(
        function ( ... )
            if Const.IsTest and Const.LuagueServerinfo and Const.LuagueServerinfo.uri ~= "" then
                ip = Const.LuagueServerinfo.ip
                port = Const.LuagueServerinfo.port
                if Const.LuagueServerinfo.usesdk then
                    local js = GameSDKInterface:GetServerIPAndPort(ip, port)
                    UnityLogBlue("联盟获取盾返回：" .. js)
                    if js ~= json.null and js ~= "" then
                        js = json.decode(js)
                        ip = js.ip 
                        port= js.port
                    end 
                end
            else

            end
            
            --计数 5次没连接上茶楼 则强制删除所有缓存 重启游戏
            PB_Message_Manager.nConnectHallTimes = PB_Message_Manager.nConnectHallTimes or 0
            if PB_Message_Manager then
                PB_Message_Manager.nConnectHallTimes = PB_Message_Manager.nConnectHallTimes + 1
            end
            print("统计重连大厅次数,当前连接次数为:" .. PB_Message_Manager.nConnectHallTimes)
            if PB_Message_Manager.nConnectHallTimes > PB_Message_Manager.MaxReconectNum then
                --要断开所有连接 并停止各种心跳
                PB_Message_Manager.GameType=nil
                PB_Message_Manager.StopHeart()
                ModuleCache.net.NetClientManager.disconnect_all_client()
                LuaBridge.ClientSocket.CloseSocket(false)
                PB_Message_Manager.nConnectHallTimes = 0
                --重启
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                    "当前网络异常,请点击确定重新登录",
                    function()
                        ModuleCache.GameManager.logout()
                    end
                )
                return
            end

            print("开始连接茶楼")
            NetClientManager.connect_client('League', ip, port , PB_Message_Manager.WebLoginC2S_Request)
        end
    )
    
end


--心跳检测
function PB_Message_Manager.UpdateBeat( )
    if Time.realtimeSinceStartup - PB_Message_Manager.lastUpdateTime > PB_Message_Manager.UpdateBeatTime then
        PB_Message_Manager.lastUpdateTime = Time.realtimeSinceStartup
        pcall(PB_Message_Manager.Heartbeat_Request)
    end
    
end


--------------------------------------------------------------------------------------------------------------------
--发送请求

--连接成功 后发登录请求
function PB_Message_Manager.WebLoginC2S_Request()

    --PB_Message_Manager.HeartBeat = true
    PB_Message_Manager.ResetHeart()

    --HelpFun.LogMain("连接成功")
    local WebLoginC2S = pbData.WebLoginC2S()
    WebLoginC2S.username = Const.Username
    WebLoginC2S.accesstoken = Const.Access_Token
    WebLoginC2S.clientid = Const.WebApiClientId
    WebLoginC2S.timestamp = math.floor(HelpFun.Get1970TimeStamp())
   
    local key = "3!2@5#9$8"
    local str = WebLoginC2S.username .. WebLoginC2S.accesstoken .. WebLoginC2S.clientid .. WebLoginC2S.timestamp .. key
    WebLoginC2S.sign = ModuleCache.SecurityUtil.GetMd5HashFromStr(str)

    PB_Message_Manager.client:send_msg(WebLoginC2S, PB_Static_Data.Message_ID.WebLoginC2S)

    PackageModuleEvent:dispatch_module_event(nil, nil, "Event_UpdatePlayer", "")
end

--心跳请求
function PB_Message_Manager.Heartbeat_Request()
    ----HelpFun.LogMain('心跳请求: '..tostring(PB_Message_Manager.HeartBeat))
    if PB_Message_Manager.HeartBeat == false then
        PB_Message_Manager.ClientConect(true)
    else
        PB_Message_Manager.HeartBeat = false
        PB_Message_Manager.client:send_msg_no_pb("", PB_Static_Data.Message_ID.Heartbeat)
    end
    
end

--创建大联盟请求
function PB_Message_Manager.LeagueCreateC2S_Request(name, privilege,headurl, wechat)
    local LeagueCreateC2S = pbData.LeagueCreateC2S()
    LeagueCreateC2S.name = name
    LeagueCreateC2S.privilege = privilege
    LeagueCreateC2S.headurl = headurl
    LeagueCreateC2S.strweixin = wechat
    PB_Message_Manager.client:send_msg(LeagueCreateC2S, PB_Static_Data.Message_ID.LeagueCreateC2S)
end

--加入大联盟请求
function PB_Message_Manager.JoinLeagueC2S_Request(id)
    local IdC2S = pbData.IdC2S()
    IdC2S.id = id

    PB_Message_Manager.client:send_msg(IdC2S, PB_Static_Data.Message_ID.JoinLeagueC2S)
end

--请求联盟列表
function PB_Message_Manager.LeagueListC2S_Request()
    local OnlyPageC2S = pbData.OnlyPageC2S()
    OnlyPageC2S.pageindex = 1
    OnlyPageC2S.pagesize = PB_Static_Data.LeagueMaxCount

    PB_Message_Manager.client:send_msg(OnlyPageC2S, PB_Static_Data.Message_ID.LeagueListC2S)
end

--设置默认联盟请求
function PB_Message_Manager.SetDefaultC2S_Request(leagueId)
    local SetDefaultC2S = pbData.SetDefaultC2S()
    SetDefaultC2S.leagueid = leagueId
    PB_Message_Manager.client:send_msg(SetDefaultC2S, PB_Static_Data.Message_ID.SetDefaultC2S)
end

--请求联盟成员列表
function PB_Message_Manager.LeagueMemberListS2C_Request(leaguedID, pageID, pageMax)
    local ThreeIdC2S = pbData.ThreeIdC2S()
    ThreeIdC2S.id1 = leaguedID
    ThreeIdC2S.id2 = pageID
    ThreeIdC2S.id3 = pageMax
    PB_Message_Manager.client:send_msg(ThreeIdC2S, PB_Static_Data.Message_ID.LeagueMemberListS2C)
end

--查询联盟成员
function PB_Message_Manager.LookAtLeagueMember_Reuqest(leagueID, groupID, memberID)
    local ThreeIdC2S = pbData.ThreeIdC2S()
    ThreeIdC2S.id1 = leagueID
    ThreeIdC2S.id2 = groupID
    ThreeIdC2S.id3 = memberID
    PB_Message_Manager.client:send_msg(ThreeIdC2S, PB_Static_Data.Message_ID.LookAtLeagueMember) 
end

--设置联盟权限请求
function PB_Message_Manager.SetLeagueMemberPower_Request(leagueID, memberID, operation)
    local msg = pbData.IdWithUserIdAndOperationC2S()
    msg.id = leagueID
    msg.userId = memberID
    msg.operation = operation
    PB_Message_Manager.client:send_msg(msg, PB_Static_Data.Message_ID.SetLeagueMemberPower) 
end

--查找玩家请求
function PB_Message_Manager.FindPlayerForPhoneNumber_Request(leagueID, phoneNumber)
    local IdC2S = pbData.IdC2S()
    IdC2S.id = leagueID
    IdC2S.sid = phoneNumber
    PB_Message_Manager.client:send_msg(IdC2S, PB_Static_Data.Message_ID.FindPlayerForPhoneNumber) 
end

--添加成员请求
function PB_Message_Manager.LeagueAddMember_Request(leagueID, playerID, operation)
    local msg = pbData.IdWithUserIdAndOperationC2S()
    msg.id = leagueID
    msg.userId = playerID
    msg.operation = operation
    PB_Message_Manager.client:send_msg(msg, PB_Static_Data.Message_ID.LeagueAddMember) 
end

--创建桌子请求
function PB_Message_Manager.CreateTableC2S_Request(CreateTableC2S)
    local msg = pbData.CreateTableC2S()
    msg.leagueid = CreateTableC2S.leagueid
    msg.num = CreateTableC2S.num
    msg.op = CreateTableC2S.op
    msg.gameid = CreateTableC2S.gameid
    msg.subgameid = CreateTableC2S.subgameid 
    msg.ispri = CreateTableC2S.ispri 
    msg.desc = CreateTableC2S.desc
    PB_Message_Manager.client:send_msg(msg, PB_Static_Data.Message_ID.CreateTableC2S) 
end

--桌子例表请求
function PB_Message_Manager.LeagueTableListS2C_Request(leagueID, gameID, subgameid, start, size, nulltable)
    start = start or 1
    nulltable = nulltable or 0
    
    local LeagueTableListC2S = pbData.LeagueTableListC2S()
    LeagueTableListC2S.leagueid  = leagueID
    LeagueTableListC2S.start  = start
    LeagueTableListC2S.size  = size 
    LeagueTableListC2S.gameid  = gameID
    LeagueTableListC2S.subgameid  = subgameid 
    --LeagueTableListC2S.nulltable  = nulltable  目前由客户端做空桌    
    PB_Message_Manager.client:send_msg(LeagueTableListC2S, PB_Static_Data.Message_ID.LeagueTableListS2C) 
end

--桌子详细信息请求
function PB_Message_Manager.LeagueTableDetailS2C_Request(leagueId, deskID)
    local IdWithLongC2S = pbData.IdWithLongC2S()
    IdWithLongC2S.id = leagueId
    IdWithLongC2S.long = deskID
    PB_Message_Manager.client:send_msg(IdWithLongC2S, PB_Static_Data.Message_ID.LeagueTableDetailS2C) 
end

--加入桌子请求
function PB_Message_Manager.LeagueTableJoinS2C_Request(leaguedID, deskID, opration)
    local msg  = pbData.LeagueTableOprationC2S()
    msg.leagueid  = leaguedID
    msg.tableid  = deskID
    msg.opration = opration
    PB_Message_Manager.client:send_msg(msg, PB_Static_Data.Message_ID.LeagueTableJoinS2C)
end

--清理桌子请求
function PB_Message_Manager.LeagueTableClearS2C_Request(leaguedID, deskID, opration)
    local msg  = pbData.LeagueTableOprationC2S()
    msg.leagueid  = leaguedID
    msg.tableid  = deskID
    msg.opration = opration
    PB_Message_Manager.client:send_msg(msg, PB_Static_Data.Message_ID.LeagueTableClearS2C)
end

--删除桌子请求
function PB_Message_Manager.LeagueTableDeleteS2C_Request(leaguedID, deskID, opration)
    local msg  = pbData.LeagueTableOprationC2S()
    msg.leagueid  = leaguedID
    msg.tableid  = deskID
    msg.opration = opration
    PB_Message_Manager.client:send_msg(msg, PB_Static_Data.Message_ID.LeagueTableDeleteS2C)
end

--请求联盟申请记录请求
function PB_Message_Manager.LeagueApplyListS2C_Request(leaguedID, pageID, pageMax)
    local ThreeIdC2S = pbData.ThreeIdC2S()
    ThreeIdC2S.id1 = leaguedID
    ThreeIdC2S.id2 = pageID
    ThreeIdC2S.id3 = pageMax
    PB_Message_Manager.client:send_msg(ThreeIdC2S, PB_Static_Data.Message_ID.LeagueApplyListS2C)
end

--联盟申请处理请求
function PB_Message_Manager.LeagueApplyHandleS2C_Request(id, str)
    local IdWithStrC2S = pbData.IdWithStrC2S()
    IdWithStrC2S.id = id
    IdWithStrC2S.str = str
    PB_Message_Manager.client:send_msg(IdWithStrC2S, PB_Static_Data.Message_ID.LeagueApplyHandleS2C)
end

--请求联盟合伙人请求
function PB_Message_Manager.LeaguePartnerListC2S_Request(leagueid, start, size, partneruid, startdate,enddate,downuid)
    local LeagueCommissionLogC2S = pbData.LeagueCommissionLogC2S()
    LeagueCommissionLogC2S.leagueid = leagueid
    LeagueCommissionLogC2S.start = start
    LeagueCommissionLogC2S.size = size
    LeagueCommissionLogC2S.partneruid = partneruid
    LeagueCommissionLogC2S.startdate = startdate
    LeagueCommissionLogC2S.enddate = enddate
    LeagueCommissionLogC2S.downuid = downuid

    PB_Message_Manager.client:send_msg(LeagueCommissionLogC2S, PB_Static_Data.Message_ID.LeaguePartnerListC2S)
end

--请求合伙人详细信息
function PB_Message_Manager.LeaguePartnerDetailC2S_Request(leaguedID, partneruid)
    local LeaguePartnerDetailC2S = pbData.LeaguePartnerDetailC2S()
    LeaguePartnerDetailC2S.leagueid = leaguedID
    LeaguePartnerDetailC2S.partneruid = partneruid

    PB_Message_Manager.client:send_msg(LeaguePartnerDetailC2S, PB_Static_Data.Message_ID.LeaguePartnerDetailC2S)
end

--设置合伙人属性
function PB_Message_Manager.SetLeaguePartnerUpdata_Request(leagueID, userid, operation)
    local msg = pbData.IdWithUserIdAndOperationC2S()
    msg.id = leagueID
    msg.userId = userid
    msg.operation = operation
    PB_Message_Manager.client:send_msg(msg, PB_Static_Data.Message_ID.SetLeaguePartnerUpdata) 
end

--大联盟设置请求
function PB_Message_Manager.LeagueSetC2S_Request(id, str, privilege)
    local LeagueSetC2S = pbData.IdWithStrAndOperationC2S()
    LeagueSetC2S.id = id
    LeagueSetC2S.str = str
    LeagueSetC2S.operation = privilege

    PB_Message_Manager.client:send_msg(LeagueSetC2S, PB_Static_Data.Message_ID.LeagueSetC2S)
end

--设置合伙人权限请求
function PB_Message_Manager.LeaguePartberPriListS2S_Request(id,page,size)
    local IdWithPageC2S = pbData.IdWithPageC2S()
    IdWithPageC2S.id = id
    IdWithPageC2S.pageindex = page
    IdWithPageC2S.pagesize = size
    
    PB_Message_Manager.client:send_msg(IdWithPageC2S, PB_Static_Data.Message_ID.LeaguePartberPriListS2S)
end

--大联盟公告设置请求
function PB_Message_Manager.LeagueNoticeC2S_Request(id, str)
    local LeagueNoticeC2S = pbData.IdWithStrC2S()
    LeagueNoticeC2S.id = id
    LeagueNoticeC2S.str = str

    PB_Message_Manager.client:send_msg(LeagueNoticeC2S, PB_Static_Data.Message_ID.LeagueNoticeC2S)
end

function PB_Message_Manager.LeagueGetC2S_Request(id)
    local LeagueGetNoticeC2S = pbData.IdWithStrC2S()
    LeagueGetNoticeC2S.id = id

    PB_Message_Manager.client:send_msg(LeagueGetNoticeC2S, PB_Static_Data.Message_ID.LeagueGetNoticeC2S)
end

--请求联盟总日志请求
function PB_Message_Manager.LeagueAllRecordListC2S_Request(leagueid, start, size, partneruid, startdate,enddate,downuid)
    local LeagueCommissionLogC2S = pbData.LeagueCommissionLogC2S()
    LeagueCommissionLogC2S.leagueid = leagueid
    LeagueCommissionLogC2S.start = start
    LeagueCommissionLogC2S.size = size
    LeagueCommissionLogC2S.partneruid = partneruid
    LeagueCommissionLogC2S.startdate = startdate
    LeagueCommissionLogC2S.enddate = enddate
    LeagueCommissionLogC2S.downuid = downuid
    PB_Message_Manager.client:send_msg(LeagueCommissionLogC2S, PB_Static_Data.Message_ID.LeagueAllRecordListC2S)
end

--请求和合伙人日志请求
function PB_Message_Manager.LeaguePartnerRecordListC2S_Request(leagueid, start, size, puid, date,gametype)
    local LeaguePlayerCommissionLogC2S = pbData.LeaguePlayerCommissionLogC2S()
    LeaguePlayerCommissionLogC2S.leagueid = leagueid
    LeaguePlayerCommissionLogC2S.start = start
    LeaguePlayerCommissionLogC2S.size = size
    LeaguePlayerCommissionLogC2S.puid = puid
    LeaguePlayerCommissionLogC2S.date = date
    LeaguePlayerCommissionLogC2S.gametype = gametype
    PB_Message_Manager.client:send_msg(LeaguePlayerCommissionLogC2S, PB_Static_Data.Message_ID.LeaguePartnerLogC2S)
end

--请求下属玩家请求
function PB_Message_Manager.LeaguePartnerPuisneC2S_Request(leagueid, start, size, partneruid, startdate,enddate,downuid)
    local LeagueCommissionLogC2S = pbData.LeagueCommissionLogC2S()
    LeagueCommissionLogC2S.leagueid = leagueid
    LeagueCommissionLogC2S.start = start
    LeagueCommissionLogC2S.size = size
    LeagueCommissionLogC2S.partneruid = partneruid
    LeagueCommissionLogC2S.startdate = startdate
    LeagueCommissionLogC2S.enddate = enddate
    LeagueCommissionLogC2S.downuid = downuid
    PB_Message_Manager.client:send_msg(LeagueCommissionLogC2S, PB_Static_Data.Message_ID.LeaguePartnerPuisneC2S)
end

--退出大联盟请求
function PB_Message_Manager.QuitLeagueC2S_Request(id)
    local IdC2S = pbData.IdC2S()
    IdC2S.id = id

    PB_Message_Manager.client:send_msg(IdC2S, PB_Static_Data.Message_ID.QuitLeagueC2S)
end

--踢出大联盟请求
function PB_Message_Manager.KickoutLeagueC2S_Request(leagueid,id)
    local ThreeIdC2S = pbData.ThreeIdC2S()
    ThreeIdC2S.id1 = leagueid
    ThreeIdC2S.id2 = id

    PB_Message_Manager.client:send_msg(ThreeIdC2S, PB_Static_Data.Message_ID.KickoutLeagueC2S)
end

--请求申请人红点显示
function PB_Message_Manager.LeagueApplyRedC2S_Request(leagueid)
    --判断权限是否足够 没权限不请求
    local hall_module = ModuleCache.ModuleManager.get_module("public", "hall")
    local leagueList = hall_module.modelData.leagueManger.leagueList
    if leagueList == nil then
        return
    end
    for i=1, #leagueList do
        if leagueList[i].leagueid == leagueid then
            if leagueList[i].role ~= 2 and leagueList[i].role ~= 1 then
                return
            end
        end
    end

    local IdC2S = pbData.IdC2S()
    IdC2S.id = leagueid
    --HelpFun.LogMain("请求红点显示")
    PB_Message_Manager.client:send_msg(IdC2S, PB_Static_Data.Message_ID.LeagueApplyRedC2S)
end



--获取联盟总佣金日志
function PB_Message_Manager.LeagueTotalCommissionLogC2S_Request(leagueid, start, size, puid)
   -- print("+++++++++++++++++++++++++++++++++++"..leagueid)
    local LeagueTotalCommissionLogC2S = pbData.LeagueTotalCommissionLogC2S()
    LeagueTotalCommissionLogC2S.leagueid = leagueid
    LeagueTotalCommissionLogC2S.start = start
    LeagueTotalCommissionLogC2S.size = size
    LeagueTotalCommissionLogC2S.puid = puid
    PB_Message_Manager.client:send_msg(LeagueTotalCommissionLogC2S, PB_Static_Data.Message_ID.LeagueTotalCommissionLogC2S)
end



--获取联盟总佣金日志详情
function PB_Message_Manager.LeagueUserTotalCommissionLogC2S_Request(leagueid, start, size,pid,fid, gametype)
    local LeagueUserTotalCommissionLogC2S = pbData.LeagueUserTotalCommissionLogC2S()
    --print("LMid:"..leagueid.."PID:"..pid.."FID:"..fid.."start:"..start.."size"..size)
    LeagueUserTotalCommissionLogC2S.leagueid = leagueid
    LeagueUserTotalCommissionLogC2S.start = start
    LeagueUserTotalCommissionLogC2S.size = size
    LeagueUserTotalCommissionLogC2S.pid = pid
    LeagueUserTotalCommissionLogC2S.fid = fid
    LeagueUserTotalCommissionLogC2S.gametype = gametype
    PB_Message_Manager.client:send_msg(LeagueUserTotalCommissionLogC2S, PB_Static_Data.Message_ID.LeagueUserTotalCommissionLogC2S)
end

function PB_Message_Manager.LeagueCheckTableStatus_Request()
    print("开始发送请求检查房间信息")
    local pbData  = require('package.public.model.net.protol.MessageStruct_pb')
    local PB_Static_Data = require('package.public.model.pb_static_data')
    local msg = pbData.LeagueCheckTableStatusC2S()
    msg.roomid = Const.roomId
    PB_Message_Manager.client:send_msg(msg, PB_Static_Data.Message_ID.LeagueCheckTableStatus)
    
end


------------------------------------------------------------------------------------------------------------------------
--返回响应

--心跳返回
function PB_Message_Manager.Heartbeat_Response( )
    ----HelpFun.LogMain('心跳响应: ')
    PB_Message_Manager.HeartBeat = true
end

--登录返回
function PB_Message_Manager.LoginS2C_Response(LoginS2C)
    --HelpFun.LogMain('登录返回: ' ..  tostring(LoginS2C))
    PB_Message_Manager.nConnectHallTimes = 0
    if PB_Message_Manager.isOnLine then --断线重连

    else
        --请求联盟列表
        -- if PB_Message_Manager.LoginS2C then
        --     PB_Message_Manager.LoginS2C()
        -- end

        PB_Message_Manager.LeagueListC2S_Request()
    end
    

    PB_Message_Manager.lastUpdateTime = Time.realtimeSinceStartup
    --PB_Message_Manager.Test()
end

--创建大联盟返回
function PB_Message_Manager.LeagueCreateC2S_Response(MsgS2C)
    --HelpFun.LogMain('创建大联盟返回: ' ..  tostring(MsgS2C))
    if MsgS2C.code == 200 then --成功
        PB_Message_Manager.LeagueListC2S_Request()
        ModuleCache.ModuleManager.hide_module("public", "createleague")
    end

    if MsgS2C.msg ~= "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips( MsgS2C.msg)
    end
    
end

--加入大联盟返回
function PB_Message_Manager.JoinLeagueC2S_Response(MsgS2C)
    --HelpFun.LogMain('加入大联盟返回: ' ..  tostring(MsgS2C))

    if MsgS2C.msg ~= "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips( MsgS2C.msg)
    end
    
end

--联盟列表返回
function PB_Message_Manager.LeagueListC2S_Response(LeagueListS2C)
    HelpFun.LogMain('联盟列表返回: ' ..  tostring(LeagueListS2C))
    PB_Message_Manager.LeagueListS2C_Data = LeagueListS2C  --缓存数据
    
    if PB_Message_Manager.LeagueListS2C then
        PB_Message_Manager.LeagueListS2C(LeagueListS2C)
    end
    
end

--服务器广播消息 跑马灯消息
function PB_Message_Manager.BroadcastS2C_Response(BroadcastS2C)
    --HelpFun.LogMain('跑马灯消息: ' ..  tostring(BroadcastS2C))
    --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( BroadcastS2C.msg, nil, nil, nil, "确 定")    
    if PB_Message_Manager.BroadcastS2C ~= nil then
        PB_Message_Manager.BroadcastS2C(BroadcastS2C)
    end
   
end

--错误操作返回
function PB_Message_Manager.ErrorS2C_Response(MsgS2C)
    if MsgS2C.msg ~= "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(MsgS2C.msg)
    end
end

--设置默认联盟返回
function PB_Message_Manager.SetDefaultC2S_Response(MsgS2C)
    if MsgS2C.code == 200 then
        if PB_Message_Manager.SetDefaultC2S then
            PB_Message_Manager.SetDefaultC2S(MsgS2C.id)
        end
    end

    if MsgS2C.msg ~= "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(MsgS2C.msg)
    end
end

--联盟成员列表返回
function PB_Message_Manager.LeagueMemberListS2C_Response(LeagueMemberListS2C)
    --HelpFun.LogMain('联盟成员列表返回: ' ..  tostring(LeagueMemberListS2C))
    if PB_Message_Manager.LeagueMemberListS2C then
        PB_Message_Manager.LeagueMemberListS2C(LeagueMemberListS2C)
    end
end

--查询成员返回
function PB_Message_Manager.LookAtLeagueMember_Response(LeagueMemberS2C)
    --HelpFun.LogMain('查找成员返回: ' ..  tostring(LeagueMemberS2C))
    if PB_Message_Manager.LeagueMemberS2C then
        PB_Message_Manager.LeagueMemberS2C(LeagueMemberS2C)
    end
end

--设置联盟权限返回
function PB_Message_Manager.SetLeagueMemberPower_Response(MsgS2C)
    --HelpFun.LogMain('设置权限成功: ' ..  tostring(MsgS2C))
    if MsgS2C.code == 200 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("设置成功!")
    elseif MsgS2C.code == 201 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("设置合伙人成功,请为合伙人分配点位!")
    end

end

--联盟数据同步
function PB_Message_Manager.LeagueSinglePushMsgS2C_Response(LeagueSinglePushMsgS2C)
    --HelpFun.LogMain('同步联盟数据: ' ..  tostring(LeagueSinglePushMsgS2C))
    if LeagueSinglePushMsgS2C.typeid == 1 then --联盟成员
        if PB_Message_Manager.LeagueMemberRefresh then
            for i = 1, #LeagueSinglePushMsgS2C.data do
                local LeagueMemberS2C = pbData.LeagueMemberS2C()
                LeagueMemberS2C:ParseFromString(LeagueSinglePushMsgS2C.data[i])
                --HelpFun.LogMain('成员数据: ' ..  tostring(LeagueMemberS2C))
                PB_Message_Manager.LeagueMemberRefresh(LeagueMemberS2C)
            end
        end
    elseif LeagueSinglePushMsgS2C.typeid == 2 then --联盟
        if PB_Message_Manager.LeagueRefresh then
            for i = 1, #LeagueSinglePushMsgS2C.data do
                local LeagueS2C = pbData.LeagueS2C()
                LeagueS2C:ParseFromString(LeagueSinglePushMsgS2C.data[i])
                --HelpFun.LogMain('联盟数据: ' ..  tostring(LeagueS2C))
                PB_Message_Manager.LeagueRefresh(LeagueS2C)
            end
        end
    elseif LeagueSinglePushMsgS2C.typeid == 3 then --桌子
        if PB_Message_Manager.LeagueTableRefresh then
            for i = 1, #LeagueSinglePushMsgS2C.data do
                local LeagueTableS2C = pbData.LeagueTableS2C()
                LeagueTableS2C:ParseFromString(LeagueSinglePushMsgS2C.data[i])
                --HelpFun.LogMain('桌子数据: ' ..  tostring(LeagueTableS2C))
                PB_Message_Manager.LeagueTableRefresh(LeagueTableS2C)
            end
        end
    elseif LeagueSinglePushMsgS2C.typeid == 4 then -- 踢出联盟
        if PB_Message_Manager.LeagueKickout then
            for i = 1, #LeagueSinglePushMsgS2C.data do
                local ThreeIdS2C = pbData.ThreeIdS2C()
                ThreeIdS2C:ParseFromString(LeagueSinglePushMsgS2C.data[i])
                --HelpFun.LogMain('踢出联盟数据: ' ..  tostring(ThreeIdS2C))
                PB_Message_Manager.LeagueKickout(ThreeIdS2C)
            end       
        end
    elseif LeagueSinglePushMsgS2C.typeid == 5 then -- 刷新金币
        if PB_Message_Manager.GoldRefresh then
            for i = 1, #LeagueSinglePushMsgS2C.data do
                local MessageS2C = pbData.MessageS2C()
                MessageS2C:ParseFromString(LeagueSinglePushMsgS2C.data[i])
                --HelpFun.LogMain('刷新金币: ' ..  tostring(MessageS2C))
                PB_Message_Manager.GoldRefresh(MessageS2C)
            end       
        end
    elseif LeagueSinglePushMsgS2C.typeid == 6 then -- 邮件通知
        if PB_Message_Manager.RedMessage then
            for i = 1, #LeagueSinglePushMsgS2C.data do
                local MessageTipsListS2C = pbData.MessageTipsListS2C() 
                MessageTipsListS2C:ParseFromString(LeagueSinglePushMsgS2C.data[i])
                --HelpFun.LogMain('红点消息: ' ..  tostring(MessageTipsListS2C))
                PB_Message_Manager.RedMessage(MessageTipsListS2C)
            end       
        end
    end
end

--查找玩家响应
function PB_Message_Manager.FindPlayerForPhoneNumber_Response(LeagueMemberS2C)
    --HelpFun.LogMain('查找玩家返回: ' ..  tostring(LeagueMemberS2C))
    if PB_Message_Manager.FindPlayerForPhoneNumber then
        PB_Message_Manager.FindPlayerForPhoneNumber(LeagueMemberS2C)
    end
end

--添加成员响应
function PB_Message_Manager.LeagueAddMember_Response(MsgS2C)
    --HelpFun.LogMain('添加成员返回: ' ..  tostring(MsgS2C))
    if MsgS2C.code == 200 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("设置成功!")
        if PB_Message_Manager.LeagueAddMember then
            PB_Message_Manager.LeagueAddMember()
        end
    end
end

--创建桌子返回
function PB_Message_Manager.CreateTableC2S_Response(MsgS2C)
    --HelpFun.LogMain('创建桌子返回: ' ..  tostring(MsgS2C))
    if MsgS2C.code == 200 then
        ModuleCache.ModuleManager.hide_module("public", "leagueroom")
        if PB_Message_Manager.CreateTableC2S then
            PB_Message_Manager.CreateTableC2S(MsgS2C.msg)
        end
    else
        if MsgS2C.msg ~= "" then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(MsgS2C.msg)
        end
    end
end

--桌子例表返回
function PB_Message_Manager.LeagueTableListS2C_Response(LeagueTableListS2C)
    --HelpFun.LogMain('桌子例表返回: ' ..  #LeagueTableListS2C.item .. " start " .. LeagueTableListS2C.start)
    ----HelpFun.LogMain('桌子例表返回: ' .. tostring(LeagueTableListS2C))
    if PB_Message_Manager.LeagueTableListS2C then
        PB_Message_Manager.LeagueTableListS2C(LeagueTableListS2C)
    end
end

--桌子详细信息返回
function PB_Message_Manager.LeagueTableDetailS2C_Response(LeagueTableDetailS2C)
   --HelpFun.LogMain('桌子详细信息返回: ' ..  tostring(LeagueTableDetailS2C))
   if PB_Message_Manager.LeagueTableDetailS2C then
      PB_Message_Manager.LeagueTableDetailS2C(LeagueTableDetailS2C)
   end
end


--加入桌子返回
function PB_Message_Manager.LeagueTableJoinS2C_Response(LeagueTableOprationS2C)
    --HelpFun.LogMain("加入桌子返回 " .. tostring(LeagueTableOprationS2C))
    if LeagueTableOprationS2C.code == 200 then --成功
        ModuleCache.ModuleManager.hide_module("public", "joinroom")
        ModuleCache.ModuleManager.hide_module("public", "leaguedeskinfo")
    elseif LeagueTableOprationS2C.code == 501 then --
        ModuleCache.ModuleManager.show_module("public", "joinroom", LeagueTableOprationS2C)
    end
        
    if PB_Message_Manager.LeagueTableOprationS2C then
        PB_Message_Manager.LeagueTableOprationS2C(LeagueTableOprationS2C)
    end
    --[[if LeagueTableOprationS2C.msg ~= "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(LeagueTableOprationS2C.msg)
    end--]]
end

--房间推送加入响应
function PB_Message_Manager.RoomStructS2C_Response(RoomStructS2C) 
    UnityLogBlue("服务器推送进房间 roomid="..tostring(RoomStructS2C.roomid)..",PB_Message_Manager.GameType="..tostring(PB_Message_Manager.GameType))   
    if RoomStructS2C.roomid == nil or tonumber(RoomStructS2C.roomid) == 0 then --此时已经没有房间
        -- UnityLogError("600 RoomStructS2C.roomid = 0")
        --斗公牛的提示
    
        --如果之前有房间就关掉lwaiting
        if PB_Message_Manager.GameType ~= nil then
            ModuleCache.ModuleManager.hide_module("public", "lwaiting")
            CardMessageManager.HandleCardExit()
        end
        
        if PB_Message_Manager.BullFightInRoomTag == true then
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲~网络开了点小差，您已离开当前牌桌~", nil, nil, nil, "确 定")
            PB_Message_Manager.BullFightInRoomTag = false
        end
        return
    end
    
    if PB_Message_Manager.GameType == nil then
        -- UnityLogBlue("服务器推送进房间")
        ModuleCache.FastJoinRoomManager.RoomStructS2C_Response(RoomStructS2C)
    end
   
end

--清理桌子响应
function PB_Message_Manager.LeagueTableClearS2C_Response(LeagueTableOprationS2C)
    --HelpFun.LogMain("清理桌子响应 " .. tostring(LeagueTableOprationS2C))
    if LeagueTableOprationS2C.code == 200 then --成功
        ModuleCache.ModuleManager.hide_module("public", "leaguedeskinfo")
    end

    if LeagueTableOprationS2C.msg ~= "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(LeagueTableOprationS2C.msg)
    end
end

--删除桌子响应
function PB_Message_Manager.LeagueTableDeleteS2C_Response(LeagueTableOprationS2C)
    --HelpFun.LogMain("删除桌子响应 " .. tostring(LeagueTableOprationS2C))
    if LeagueTableOprationS2C.code == 200 then --成功
        if PB_Message_Manager.LeagueTableDeleteS2C then
            PB_Message_Manager.LeagueTableDeleteS2C()
        end
        ModuleCache.ModuleManager.hide_module("public", "leaguedeskinfo")
    else
        if LeagueTableOprationS2C.msg ~= "" then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(LeagueTableOprationS2C.msg)
        end
    end
end

--申请列表响应
function PB_Message_Manager.LeagueApplyListS2C_Response(LeagueApplyListS2C)
    --HelpFun.LogMain("申请列表响应 " .. tostring(LeagueApplyListS2C))
    if PB_Message_Manager.LeagueApplyListS2C then
        PB_Message_Manager.LeagueApplyListS2C(LeagueApplyListS2C)
    end

end


--联盟申请处理响应
function PB_Message_Manager.LeagueApplyHandleS2C_Response(MsgS2C)
    --HelpFun.LogMain("联盟申请处理响应 " .. tostring(MsgS2C))
    if MsgS2C.code == 200 then
        if PB_Message_Manager.LeagueApplyHandleS2C then
            PB_Message_Manager.LeagueApplyHandleS2C(MsgS2C.msg)
        end
    end
end

--联盟合伙人列表返回
function PB_Message_Manager.LeaguePartnerListS2C_Response(LeaguePartnerListS2C)
    --HelpFun.LogMain('联盟合伙人返回: ' ..  tostring(LeaguePartnerListS2C))
    if PB_Message_Manager.LeaguePartnerListS2C then
        PB_Message_Manager.LeaguePartnerListS2C(LeaguePartnerListS2C)
    end
end

--联盟合伙人详细信息返回
function PB_Message_Manager.LeaguePartnerDetailS2C_Response(LeaguePartnerDetailS2C)
    --HelpFun.LogMain('联盟合伙人详细信息返回: ' ..  tostring(LeaguePartnerDetailS2C))
    if PB_Message_Manager.LeaguePartnerDetailS2C then
        PB_Message_Manager.LeaguePartnerDetailS2C(LeaguePartnerDetailS2C)
    end
end

--更新合伙人数据
function PB_Message_Manager.LeaguePartnerUpdateS2C_Response(LeaguePartnerUpdateS2C)
    --HelpFun.LogMain('更新合伙人数据: ' ..  tostring(LeaguePartnerUpdateS2C))
    if PB_Message_Manager.LeaguePartnerUpdateS2C then
        PB_Message_Manager.LeaguePartnerUpdateS2C(LeaguePartnerUpdateS2C)
    end

end

--大联盟设置返回
function PB_Message_Manager.LeagueSetS2C_Response(LeagueSetS2C)
    --HelpFun.LogMain('设置大联盟返回: ' ..  tostring(LeagueSetS2C))

    if PB_Message_Manager.LeagueSetS2C then
        PB_Message_Manager.LeagueSetS2C(LeagueSetS2C)
    end
    
end

function PB_Message_Manager.LeaguePartberPriListS2C_Response(LeaguePartberPriListS2C)
    --HelpFun.LogMain('设置合伙人权限返回: ' ..  tostring(LeaguePartberPriListS2C))
    if PB_Message_Manager.LeaguePartberPriListS2C then
        PB_Message_Manager.LeaguePartberPriListS2C(LeaguePartberPriListS2C)
    end
    
end

function PB_Message_Manager.LeagueNoticeS2C_Response(MsgS2C)
    --HelpFun.LogMain('设置公告返回: ' ..  tostring(MsgS2C))
    ModuleCache.ModuleManager.hide_module("public", "leaguenotice")
    ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("设置成功")
    local str = json.decode(MsgS2C.msg)
    local module = ModuleCache.ModuleManager.get_module("public", "hall")
    -- print("LeagueNoticeS2C_Response="..tostring(MsgS2C.code).."|"..module.userInfo.id)
    UnityEngine.PlayerPrefs.SetString(tostring(MsgS2C.code).."|"..module.userInfo.id, str.str)
    
end

function PB_Message_Manager.LeagueAdListS2C_Response(LeagueAdListS2C)
    --HelpFun.LogMain('获取公告返回: ' ..  tostring(LeagueAdListS2C))
    if PB_Message_Manager.LeagueAdListS2C then
        PB_Message_Manager.LeagueAdListS2C(LeagueAdListS2C)
    end
    
end



function PB_Message_Manager.LeagueAllRecordListS2C_Response(LeagueAllRecordListS2C)
    --HelpFun.LogMain('获取总日志返回: ' ..  tostring(LeagueAllRecordListS2C))
    if PB_Message_Manager.LeagueAllRecordListS2C then
        PB_Message_Manager.LeagueAllRecordListS2C(LeagueAllRecordListS2C)
    end
end

function PB_Message_Manager.LeaguePartnerRecordListC2S_Response(LeaguePartnerRecordListS2C)
    --HelpFun.LogMain('获取合伙人日志返回: ' ..  tostring(LeaguePartnerRecordListS2C))
    if PB_Message_Manager.LeaguePartnerRecordListS2C then
        PB_Message_Manager.LeaguePartnerRecordListS2C(LeaguePartnerRecordListS2C)
    end
end

function PB_Message_Manager.LeaguePartnerPuisneS2C_Response(LeaguePartnerPuisneS2C)
    --HelpFun.LogMain('获取下属玩家返回: ' ..  tostring(LeaguePartnerPuisneS2C))
    if PB_Message_Manager.LeaguePartnerPuisneS2C then
        PB_Message_Manager.LeaguePartnerPuisneS2C(LeaguePartnerPuisneS2C)
    end
end

--退出大联盟返回
function PB_Message_Manager.QuitLeagueC2S_Response(MsgS2C)
    --HelpFun.LogMain('退出大联盟返回: ' ..  tostring(MsgS2C))

    if MsgS2C.code == 200 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips( MsgS2C.msg)
        -- ModuleCache.ModuleManager.hide_module("public", "leaguemain")
    end
    
end

function PB_Message_Manager.KickoutLeagueC2S_Response(ThreeIdC2S)
    --HelpFun.LogMain('踢出大联盟返回: ' ..  tostring(ThreeIdC2S))

    if PB_Message_Manager.KickoutLeagueS2C then
        PB_Message_Manager.KickoutLeagueS2C(ThreeIdC2S)
    end
    
end


function PB_Message_Manager.LeagueTotalCommissionListS2C_Response(msg)
    if PB_Message_Manager.LeagueTotalCommissionListS2C then
        PB_Message_Manager.LeagueTotalCommissionListS2C(msg)
    end
    
end


function PB_Message_Manager.LeagueUserCommissionListS2C_Response(msg)
    if PB_Message_Manager.LeagueUserCommissionListS2C then
        PB_Message_Manager.LeagueUserCommissionListS2C(msg)
    end
    
end

function PB_Message_Manager.LeagueGetMyAdC2S_Request(id)
    local LeagueGetMyAdC2S = pbData.IdWithStrC2S()
    LeagueGetMyAdC2S.id = id

    PB_Message_Manager.client:send_msg(LeagueGetMyAdC2S, PB_Static_Data.Message_ID.LeagueGetMyAdC2S)
end

function PB_Message_Manager.LeagueGetMyAdS2C_Response(LeagueAdS2C)
    --HelpFun.LogMain('获取公告返回: ' ..  tostring(LeagueAdListS2C))
    if PB_Message_Manager.LeagueGetMyAdS2C then
        PB_Message_Manager.LeagueGetMyAdS2C(LeagueAdS2C)
    end
end



function PB_Message_Manager.SystemAdS2C_Request()
    --local SystemAdS2C = pbData.SystemAdS2C()
    PB_Message_Manager.client:send_msg_no_pb("", PB_Static_Data.Message_ID.SystemAdS2C)
end


return PB_Message_Manager