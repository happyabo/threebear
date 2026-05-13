function NewSSSBaseModule()

local SSSBaseModule = {}

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
local json = require("cjson")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local SSS_Static_Data = require('package.sssbase.model.sss_static_data')
local VoiceManager= require("manager.voice_manager")()






function SSSBaseModule:Init(module,view,viewroot)

    view:Init(self,viewroot)
    self.moduleroot=module
    self.modelData=module.modelData
    self.dispatch_package_event=module.dispatch_package_event
    self.view=view
    self.betList = {}
    self.bqTime = 5
    --发送表情的时间限制
    self.bqDelta = self.bqTime

    self.voiceNum = 0
    self.UploadingVoice = false
    self.DownloadingVoice = false
    self.PlayingVoice = false
    self.getvoiceList = {}
    self.playvoiceList = {}
    self.presstimeid = -1 --录音的 定时器ID

    self.lastUpdateBeatTime = 0



    VoiceManager.Init()
    VoiceManager.OnStartRecord=function()
        self.view.voicePannel:SetActive(true)
    end 

    VoiceManager.OnStopRecord=function(isRecording)
        self.view.voicePannel:SetActive(false)
        if isRecording then
            --结束播放释放按钮声音
            ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
        end
    end

    VoiceManager.OnStartPlayingVoice=function(data)
        self.view:Playvoice(data)
    end

    VoiceManager.OnEndPlayingVoice=function(data)
        self.view:Onvoicestop(data)
    end






end

function SSSBaseModule:on_show()
    ModuleCache.SoundManager.play_music("sssbase", "sssbase/sound/table.bytes", "table", true)
    local leagueModule = ModuleCache.ModuleManager.get_module("public", "leaguemain")
	if leagueModule ~= nil then
		leagueModule:hide()
	end
    local hallModule = ModuleCache.ModuleManager.get_module("public", "hall")
    if hallModule ~= nil then
        hallModule:hide()
    end 
end

function SSSBaseModule:on_model_event_bind()

    EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_RECEIVE_CardsStatusList,
		function(data)
			local CardsStatusList = json.decode(data)
			SSSBaseModule:CardsStatusList_Cast(CardsStatusList)
		end
	)

	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_ThirteenSingleRoadChoices,
		function(data)
            --HelpFun.LogMain('发牌')
            UnityLogBlue("----AddEventListener打开------")

			local ThirteenSingleRoadChoices = json.decode(data)
			SSSBaseModule:ThirteenSingleRoadChoices_Cast(ThirteenSingleRoadChoices)
		end
	)
	
	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_RoadsPrepare,
		function(data)
			--HelpFun.LogMain('选牌完成')
			local RoadsPrepare = json.decode(data)
			SSSBaseModule:RoadsPrepare_Cast(RoadsPrepare)
		end
	)

	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_RoadPoints,
		function(data)
			local RoadPoints = json.decode(data)
            SSSBaseModule:RoadPoints_Cast(RoadPoints)
		end
	)

	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_BigAnimation,
		function(data)
			--HelpFun.LogMain('特殊牌型动画')
			local BigAnimation = json.decode(data)
			SSSBaseModule:BigAnimation_Cast(BigAnimation)

		end
	)
	
	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_ThirteenSpecialChoice,
		function(data)
			--HelpFun.LogMain('特殊牌型')
			local ThirteenSpecialChoice = json.decode(data)
			SSSBaseModule:ThirteenSpecialChoice_Cast(ThirteenSpecialChoice)

		end
	)
	
	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_BankerPlayer,
		function(data)
			--HelpFun.LogMain('庄家位置')
			local BankerPlayer = json.decode(data)
			SSSBaseModule:BankerPlayer_Cast(BankerPlayer)

		end
	)

	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_Shot,
		function(data)
			--HelpFun.LogMain('打枪')
			local Shot = json.decode(data)
			SSSBaseModule:Shot_Cast(Shot)

		end
	)
	
	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_ShowRoad,
		function(data)
			--HelpFun.LogMain('显示牌')
			local ShowRoad = json.decode(data)
            SSSBaseModule:ShowRoad_Cast(ShowRoad)
		end
	)


	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_PointResult,
		function(data)
			--HelpFun.LogMain('牌局分数结果')
			local ShowRoad = json.decode(data)
            SSSBaseModule:PointResult_Cast(ShowRoad)
		end
	)


    EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_SSSStartround,
        function(data)
            self.view:ShowStartGame()
		end
	)

end

function SSSBaseModule:on_module_event_bind()
	CardMessageManager.LISTENREADYCallBack = function()
        SSSBaseModule:ReadyRequest()
    end

    CardMessageManager.RoomInfoCallBack = function(data)
        SSSBaseModule:RoomInfo_Cast(data)
        SSSBaseModule.view:ResetPlayers(data)
    end
    CardMessageManager.CardPositionStatusList = function(data)
        SSSBaseModule:CardPositionStatusList_Cast(data.items)
    end

    CardMessageManager.PositionCode = function(data)
        SSSBaseModule:PositionCode_Cast(data)
    end

    CardMessageManager.ShowButtons = function(data)
        SSSBaseModule:ShowButtons_Cast(data)
    end

    CardMessageManager.PlayerStatus = function(data)
        SSSBaseModule:PlayerStatus_Cast(data)
    end

    CardMessageManager.Countdown = function(data)
        SSSBaseModule:Countdown_Cast(data)
    end

    CardMessageManager.SendCard = function(data)
        SSSBaseModule:SendCard_Cast(data)
    end

    CardMessageManager.PointsChange = function(data)
        SSSBaseModule:PointsChange_Cast(data)
    end

    CardMessageManager.RoundFinish = function(data)
        SSSBaseModule:RoundFinish_Cast(data)
    end

    CardMessageManager.Finish = function(data)
        SSSBaseModule:Finish_Cast(data)
    end

    CardMessageManager.ExitComfirm = function(data)
        SSSBaseModule:ExitComfirm_Cast(data)
    end

    CardMessageManager.ExitResult = function(data)
        SSSBaseModule:ExitResult_Cast(data)
    end

    CardMessageManager.CardTotalSummary = function(data)
        SSSBaseModule:CardTotalSummary_Cast(data)
    end

    CardMessageManager.CloseClientSocket = function()
        SSSBaseModule:CloseClientSocket_Cast()
    end

    CardMessageManager.PointsRemain = function(data)
        SSSBaseModule:PointsRemain_Cast(data)
    end



    CardMessageManager.ExpressNoiceCallBack = function(data)
        ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.bqPanel, false)
        ----HelpFun.LogMain('表情通知——————————————————————')
        SSSBaseModule.view:ShowPlayerBq(data.pcode, tonumber(data.eid))
    end

    CardMessageManager.NoiceCallBack = function(data)
        ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.bqPanel, false)
        ----HelpFun.LogMain('快捷语通知——————————————————————')
        SSSBaseModule.view:ShowPlayerSaid(data.pcode, tonumber(data.noiceid))
    end

	CardMessageManager.BeforeExit = function(data)
        SSSBaseModule:BeforeExit_Cast(data)
    end

    CardMessageManager.CardSucExit = function()
        --退出房间
        SSSBaseModule:CardSucExit_Cast()
    end
end

------------------------------------------

------------------------------------------------------------
--消息处理
function SSSBaseModule:ReadyRequest()
    local authInfo = {}
    authInfo.teahouseid = 0
    authInfo.username = Const.Username
    authInfo.access_token = Const.Access_Token
    authInfo.clientip = Const.ClientIp

    local Location = ModuleCache.GPSManager.GetLocation( self.modelData.userInfo.showLocation )
    authInfo.latitude =  Location.Latitude
    authInfo.longitude = Location.Longitude
    authInfo.address = Location.Address
    
    authInfo.clientversion = Const.Version

    CardMessageManager.AuthInfo_Request(authInfo)
    --self.msgList = {}
end

--房间消息
function SSSBaseModule:RoomInfo_Cast(eventData)
    self.roomInfo = eventData
    self.view:ShowRoomInfo(eventData)

    if self.modelData.leagueManger then
        self.modelData.leagueManger:SetLeagueIDAndGame(self.roomInfo.leagueid, Const.gameType)
    end
end






--本人位置
function SSSBaseModule:PositionCode_Cast(data)
    self.myPCode = data.pcode
    if data.pcode >= 0 then
        local playerCount = #self.view.playerList
        local pcodeOfPlayer = data.pcode
        for i = 1, #self.view.playerList do
            self.view.playerList[i].pcode = pcodeOfPlayer % playerCount
            pcodeOfPlayer = pcodeOfPlayer + 1
        end
    else
        local playerCount = #self.view.playerList
        local pcodeOfPlayer = playerCount-1
        for i = 1, #self.view.playerList do
            self.view.playerList[i].pcode = pcodeOfPlayer % playerCount
            pcodeOfPlayer = pcodeOfPlayer + 1
        end

    end
end

--房间玩家的信息
function SSSBaseModule:CardPositionStatusList_Cast(players)
    self.players = players
    for i = 1, #players do
        self.view:ShowPlayer(players[i])
    end
end

--玩家金额变化
function SSSBaseModule:PointsRemain_Cast(data)
    for i = 1, #data.items do
        local player = self:GetPlayerForCode(data.items[i].pcode)
        if player ~= nil then
            player.pr = data.items[i].points
            self.view:ShowPlayer(player)
        end
    end
end

--得到玩家
function SSSBaseModule:GetPlayerForCode(code)
    for i = 1, #self.players do
        if self.players[i].pcode == code then
            return self.players[i]
        end
    end
    return nil
end

--按钮状态
function SSSBaseModule:ShowButtons_Cast(data)
    self.view:ShowButtnState(data)
end

--玩家状态
function SSSBaseModule:PlayerStatus_Cast(data)
    if self.myPCode == data.pc then
        self.view:ShowReadyButton(not data.rd and not data.watchstatus and not data.isNeedSitDown)
        self.view:ShowLookObjRoot(data.watchstatus, data.isNeedSitDown)
        if data.watchstatus then
            if PB_Message_Manager.NeedSitDown then
                self:WatchSitdown_Event()
                PB_Message_Manager.NeedSitDown=false
            end
        end
    end

    self.view:ShowPlayerCardStatus(data)
end

--时间状态
function SSSBaseModule:Countdown_Cast(data)

    self.view:ShowCountDOwnTime(data.cd)
    self:dispatch_package_event("Event_CardTypeChosse_UpdateCountDownTime", data)
end

--发牌
function SSSBaseModule:SendCard_Cast(data)
    self.view:ShowSendHandCard(data.pcode, data.cardsCount)
    self.view:ShowHandCardReadyAni(data.pcode)
    self.view:ShowPlayerReadyState(data.pcode, false)
    self.haveSpecial=false
end

--分数变化
function SSSBaseModule:PointsChange_Cast(data)
    self.view:SetAllScoreColumn(data)
end

--选牌
function SSSBaseModule:CardsStatusList_Cast(data)
    for i = 1, #data.items do
        self.view:ShowPlayerState(data.items[i])

        --本人
        if data.items[i].pcode == self.myPCode then
            if data.items[i].sc~=nil and data.items[i].sc~=json.null and string.tostring(data.items[i].sc) then
                self.haveSpecial=true
            end
            if data.items[i].icp then
                self:dispatch_package_event("Event_CardTypeChosse_Close", data)
            else
                if data.items[i].scs~=nil and string.tostring(data.items[i].scs) ~= "" then
                    self:ThirteenSingleRoadChoices_Cast(data.items[i].scs)
                end
            end
        end
    end
end

--选牌
function SSSBaseModule:ThirteenSingleRoadChoices_Cast(data)
    ModuleCache.ModuleManager.show_module("sssbase", "sss_cardtypechoose", data)
end

--选牌结束
function SSSBaseModule:RoadsPrepare_Cast(data)
    if not data.status then
        return
    end

    self.view:ShowReadyCardPos(data.pcode)

    --本人
    if data.pcode == self.myPCode then
        self:dispatch_package_event("Event_CardTypeChosse_Close", data)
    end
end

function SSSBaseModule:RoadPoints_Cast(data)
    self.view:SetDaoScoreColumn(data, true)
end

--特殊牌动画
function SSSBaseModule:BigAnimation_Cast(data)
    local msg = {}
    msg.bigAnimation = data
    msg.player = self:GetPlayerForCode(data.pcode)
    if data.code == 100 then --全
        ModuleCache.ModuleManager.show_module("sssbase", "sss_homerun",msg)
    else
        ModuleCache.ModuleManager.hide_module("sssbase", "sss_specialcard", msg)
        ModuleCache.ModuleManager.show_module("sssbase", "sss_specialcard", msg) --特殊动画

        self.view:ShowSpecialCard(data.pcode, data.c, data.code)
    end
end

--特殊牌
function SSSBaseModule:ThirteenSpecialChoice_Cast(data)
    UnityLogError("ThirteenSpecialChoice_Cast============="..tostring(data.status==nil))
    if data.status==nil  or data.status==1 then
        if data.pcode == self.myPCode then
        self:dispatch_package_event("Event_CardTypeChosse_Close", data)
        end
        UnityLogError("ShowSpecialCardFlag")
        self.view:ShowSpecialCardFlag(data.pcode)
    elseif  data.status==0 then
        if data.pcode==self.myPCode then
            self.haveSpecial=true
        end

    end
end

--庄家位置
function SSSBaseModule:BankerPlayer_Cast(data)
    self.view:ShowBankerPos(data)
end

--打枪
function SSSBaseModule:Shot_Cast(data)
    self.view:ShotAni(data)
end

--显示牌
function SSSBaseModule:ShowRoad_Cast(data)
    self.view:ShowRoadCard(data, true)
end

--牌局分数结果
function SSSBaseModule:PointResult_Cast(data)
    self.view:ShowPointResult(data)
end

--服务器主动下发退出
function SSSBaseModule:Finish_Cast(data)
    --[[if not (self.roomInfo.leagueid > 0 and self.roomInfo.rdl > 1 ) then
		self:BeforeExit_Cast()
	end 
	
	if data.msg ~= "" then
		ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(data.msg, nil, nil, nil, "确 定")
	end--]]
end

--关闭连接
function SSSBaseModule:CloseClientSocket_Cast()
    self.alreadyClose = true
    LuaBridge.ClientSocket.CloseSocket(false)
end

--小局结束
function SSSBaseModule:RoundFinish_Cast(data)
    --HelpFun.LogMain("清理")
end

--解散房间确认
function SSSBaseModule:ExitComfirm_Cast(data)
    CardMessageManager.needCancelDissoveRoom = true
    ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(
        data.msg,
        function()
            CardMessageManager.needCancelDissoveRoom = false
            self:ExitConfigResult(true)
        end,
        function()
            CardMessageManager.needCancelDissoveRoom = false
            self:ExitConfigResult(false)
        end
    )
end

--解散房间结果
function SSSBaseModule:ExitResult_Cast(data)
    ModuleCache.ModuleManager.show_module("public", "dissolveroom", data)
end

--大结算返回
function SSSBaseModule:CardTotalSummary_Cast(data)
    local msg = {}
    msg.roomInfo = self.roomInfo
    msg.TotalSummary = data
    msg.OnExit = function()
        SSSBaseModule:BeforeExit_Cast()
        SSSBaseModule:CardSucExit_Cast()
    end
    ModuleCache.ModuleManager.show_module("public", "totalsummary", msg)
end


function SSSBaseModule:BeforeExit_Cast(eventData)

    CardMessageManager.ExitRoom()
end

function SSSBaseModule:CardSucExit_Cast()
    ModuleCache.ModuleManager.destroy_package("sss")
    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
end









------------------------------------------------------

function SSSBaseModule:on_click(obj, arg)
    if obj == self.view.voicebtn.gameObject then
        --语音按钮不播声音
    else
        ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    end

    print("on_click:"..obj.name)

    if obj == self.view.exitButton then
        self:ExitGameBT_Event()
    elseif obj == self.view.readyButon then
        self:CardReadyBT_Event()
    elseif obj == self.view.settingButon then
        ModuleCache.ModuleManager.show_module("public", "roomsetting")
    elseif obj == self.view.startGameButton then --开始游戏
        self:StartGameBT_Event()
    elseif obj == self.view.showtableinfobtn then
        self.view:ShowTableInfo()
    elseif obj == self.view.closetableinfobtn then
        self.view:CloseTableInfo()
    elseif obj == self.view.bqBtn then
        ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, true)
    elseif obj == self.view.bqPanel then
        ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
    elseif obj.transform.parent and obj.transform.parent.gameObject == self.view.bqParent then ---发送表情
        if self.bqDelta < self.bqTime then
            local lTime = self.bqTime - self.bqDelta
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~  请" .. math.ceil(lTime) .. "秒后再发!")
            return
        end
        local noice = {}
        noice.pcode = self.myPCode
        noice.eid = obj.name
        CardMessageManager.CardExpressNoice_Request(noice)
        self.bqDelta = 0
    elseif obj.transform.parent and obj.transform.parent.gameObject == self.view.yyParent then ---发送快捷文字
        if self.bqDelta < self.bqTime then
            local lTime = self.bqTime - self.bqDelta
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~  请" .. math.ceil(lTime) .. "秒后再发!")
            return
        end
        local noice = {}
        noice.pcode = self.myPCode
        noice.noiceid = obj.name
        CardMessageManager.CardNoice_Request(noice)
        self.bqDelta = 0
    elseif obj == self.view.sitdownbtn.gameObject then
        self:WatchSitdown_Event()
    elseif obj.name=='avatar' then
        local index = tonumber(obj.transform.parent.parent.parent.gameObject.name)
        ModuleCache.ComponentUtil.SafeSetActive(self.view.playerList[index].playerInfoBg, true)
    elseif obj.transform.parent and  obj.transform.parent.gameObject.name=='infoPannel' then
        local index = tonumber(obj.name)
        ModuleCache.ComponentUtil.SafeSetActive(self.view.playerList[index].playerInfoBg, false)
    end
end

--准备按钮
function SSSBaseModule:CardReadyBT_Event()
    local CardReady = {}
    CardReady.status = true
    CardMessageManager.CardReady_Request(CardReady)
end

--开始按钮
function SSSBaseModule:StartGameBT_Event()
    local CardReady = {}
    CardReady.status = true
    CardReady.start = true
    CardMessageManager.CardReady_Request(CardReady)
end

--观战玩家坐下
function SSSBaseModule:WatchSitdown_Event()
    local WatchSitdown = {}
    CardMessageManager.WatchSitDown_Request(WatchSitdown)
end

--退出房间请求
function SSSBaseModule:ExitGameBT_Event()
    if self.roomInfo and self.roomInfo.rdn > 0 and self.roomInfo.rt == 1  and self.myPCode and self.myPCode>=0 then --申请解散
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(
            "是否确定申请解散房间？",
            function()
                local CardExitApply = {}
                CardExitApply.status = false
                CardMessageManager.CardExitApply_Request(CardExitApply)
            end,
            nil
        )
    else
        local BeforeExit = {}
        BeforeExit.exittype = 0
        CardMessageManager.BeforeExit_Request(BeforeExit)
    end
end

--回答解决房间
function SSSBaseModule:ExitConfigResult(b)
    local msg = {}
    msg.status = b
    CardMessageManager.ExitConfigResult_Request(msg)
end

--在来一局
function SSSBaseModule:AgainGame()
    PB_Message_Manager.GameType = nil
    local opration = {}
    opration.type = 0
    PB_Message_Manager.LeagueTableJoinS2C_Request(self.roomInfo.leagueid, self.roomInfo.tableid, ModuleCache.Json.encode(opration))
    LuaBridge.ClientSocket.CloseSocket(false)
end

function SSSBaseModule:on_hide()
end

function SSSBaseModule:on_destroy()

    ModuleCache.ModuleManager.destroy_module("sssbase", "sss_cardtypechoose")
    ModuleCache.ModuleManager.destroy_module("sssbase", "sss_homerun")



    self.isrecording = false
    if self.presstimeid >= 0 then
        CSmartTimer:Kill(self.presstimeid)
    end

    VoiceManager.ReSet()

end

function SSSBaseModule:UpdateBeat()
    self.lastUpdateBeatTime = self.lastUpdateBeatTime + Time.deltaTime
    if self.lastUpdateBeatTime >= 1 then
        self.lastUpdateBeatTime = 0
        self.view:ShowBatteryAndTimeInfo()
    end
end

function SSSBaseModule:on_update()
    self.view:on_update()
    self.bqDelta = self.bqDelta + Time.deltaTime
    if self.bqDelta > self.bqTime then
        self.bqDelta = self.bqTime
    end

    self:UpdateBeat()
    VoiceManager.on_update()

end

function SSSBaseModule:pressKilled( is_on_press_up )
    self.presstimeid = -1
    self.view.voicePannel:SetActive(false)
    if not self.isrecording then
        --没 有录音
        return
    end
    
    self.isrecording = false
    
    --不是抬起事件结束的 就加提示
    if not is_on_press_up then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("录音时间超过10秒自动发送")
    end

    local size = tonumber(GameSDKInterface:StopRecord())
    if size < 100 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("录音时间过短")
        size = 0
    end
    self.isrecording = false
    if size > 0 then
        --local objkey = GameSDKInterface:OssPush(tostring(Time.realtimeSinceStartup))
        self.UploadingVoice = true
        self.voiceNum = self.voiceNum + 1
        self.CurCardVoice = {}
        self.CurCardVoice.pcode = self.myPCode
        self.CurCardVoice.fileid = ""
        self.CurCardVoice.filepath = ""
        self.CurCardVoice.duration = size

        ModuleCache.CardVoiceMng:UploadVoice(string.format("%s_%s", self.modelData.userInfo.id, self.voiceNum))

    --GameSDKInterface:StartPlay(path, size)
    end
    ModuleCache.SoundManager.unpause_music()
    ModuleCache.SoundManager.set_sound_volume(ModuleCache.SoundManager.get_sound_volume())
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
end

function SSSBaseModule:on_press(obj, arg)
    self.ispress = true
    if ModuleCache.GameManager.isEditor then
        return
    end
    if obj == self.view.voicebtn.gameObject then
        VoiceManager.StartRecord(self.modelData.userInfo.id, self.myPCode)
    end
end

function SSSBaseModule:on_press_up(obj, arg)
    self.ispress = false
    if obj == self.view.voicebtn.gameObject then
        self.view.voicePannel:SetActive(false)
    end
    if ModuleCache.GameManager.isEditor then
        return
    end
    if obj == self.view.voicebtn.gameObject then
        VoiceManager.StopRecord(true)
    end
end

function SSSBaseModule:on_app_focus( state )
    print("SSSTableModule:on_app_focus state="..tostring(state))
    if not state then
        VoiceManager.StopRecord(true)
    end
end







return SSSBaseModule

end

return NewSSSBaseModule
