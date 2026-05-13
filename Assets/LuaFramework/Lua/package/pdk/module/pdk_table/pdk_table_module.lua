




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local Json  = require("cjson")
local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local PDKTableModule = class('PDKTableModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local stringutil = require('util.string_util')
local CardMessageManager = require("manager.cardmessage_manager")
local PDK_Static_Data = require('package.pdk.model.pdk_static_data')
local json = require("cjson")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")
local VoiceManager= require("manager.voice_manager")()




function PDKTableModule:initialize(...)
	ModuleBase.initialize(self, "pdk_table_view", "pdk_table_model", ...)
	self.validPatterns={}--有效出牌牌型
	self.forbidCards=''--无效牌
	self.suggestIndex=1 
	self.roundIndex=1 --此轮玩家Index
	self.isAutReady=false-----进房是否自动准备
	self.bqIsShow=false
	self.bqTime=5--发送表情的时间限制
	self.bqDelta=self.bqTime
	self.voiceNum = 0
    self.UploadingVoice = false
    self.DownloadingVoice = false
    self.PlayingVoice = false
    self.getvoiceList = {}
	self.playvoiceList = {}
	self.lastUpdateBeatTime = 0
	self.presstimeid = -1 --录音的 定时器ID
	-- self.alreadyClose = false

	self.totalsummaryMsg=nil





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

function PDKTableModule:on_show()
	print("PDKTableModule=================进入")
	ModuleCache.SoundManager.play_music("pdk",  "pdk/sound/table.bytes", "table", true)
	self.logic = require('package.pdk.module.pdk_table.pdk_game_logic'):new(self)
	self.view:OnShow()
	--UpdateBeat:Add(self.UpdateBeat, self)
	local leagueModule = ModuleCache.ModuleManager.get_module("public", "leaguemain")
	if leagueModule ~= nil then
		leagueModule:hide()
	end
	local hallModule = ModuleCache.ModuleManager.get_module("public", "hall")
	if hallModule ~= nil then
		hallModule:hide()
	end	
	self.alreadyClose = false
end

function PDKTableModule:on_click(obj, arg)
	----HelpFun.LogMain('——————————————————obj.name—————————————————：'..obj.name)
	if obj  and obj.transform.parent and obj.transform.parent.parent and obj.transform.parent.parent.gameObject== self.view.handCards then
	elseif obj==self.view.mainBg then

	elseif obj == self.view.voicebtn.gameObject then

	else
		ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
	end
	if obj == self.view.exitButton then--------退出按钮
		self:ClickExitBtn()
	elseif obj == self.view.readyButon then----准备按钮
		self:ClickReadyBtn()
	elseif obj == self.view.startBtn then------开始按钮
		self:ClickStartBtn()
	elseif obj == self.view.moreButon then
		self.view:ShowMoreTip(true)
	elseif obj == self.view.tip then
		self.view:ShowMoreTip(false)
	elseif obj == self.view.settingButon then--设置按钮
		ModuleCache.ModuleManager.show_module("public", "roomsetting")
	elseif obj == self.view.suggestButton.gameObject then----提示按钮
		self:SetSuggestCards()
	elseif obj == self.view.playButton.gameObject then-------出牌按钮
		local str=self.view:GetSelectedCards()
		if not stringutil.IsNullOrEmpty(str)  then 
			self:SendMsgForPlayCards(str)
		end
	elseif obj==self.view.mainBg then------------------------点击桌面背景放下竖起的牌
		self.logic.isClickBg=true
		self:DownAllCards()
	elseif obj==self.view.bqBtn then
		ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, true)
	elseif obj==self.view.bqPanel then-----------------------隐藏表情界面
		ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
	elseif  obj.transform.parent and obj.transform.parent.gameObject==self.view.bqParent then---发送表情
		if self.bqDelta<self.bqTime then
			local lTime =self.bqTime-self.bqDelta
			ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~  请'..math.ceil(lTime)..'秒后再发!')
			return
		end
		self:sendMsg2Server(function( ... )
			local noice={}
			noice.pcode = self.view.myIndex;
			noice.eid =obj.name
			CardMessageManager.CardExpressNoice_Request(noice)
			self.bqDelta=0
		end)
		
	elseif  obj.transform.parent and obj.transform.parent.gameObject==self.view.yyParent then---发送快捷文字
		if self.bqDelta<self.bqTime then
			local lTime =self.bqTime-self.bqDelta
			ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~  请'..math.ceil(lTime)..'秒后再发!')
			return
		end
		self:sendMsg2Server(function( ... )
			local noice={}
			noice.pcode = self.view.myIndex;
			noice.noiceid =obj.name
			CardMessageManager.CardNoice_Request(noice)
			self.bqDelta=0
		end)
		
	elseif obj.name=='avatarbg' then
		local index = tonumber(obj.transform.parent.parent.gameObject.name)
		ModuleCache.ComponentUtil.SafeSetActive(self.view.playerList[index].playerInfoBg, true)
	elseif obj.transform.parent and  obj.transform.parent.gameObject.name=='infoPannel' then
		local index = tonumber(obj.name)
		ModuleCache.ComponentUtil.SafeSetActive(self.view.playerList[index].playerInfoBg, false)
	
	end
end
function PDKTableModule:on_hide()
    --UpdateBeat:Remove(self.UpdateBeat, self)
end

function PDKTableModule:on_destroy()
	
	VoiceManager.ReSet()
end

function PDKTableModule:on_press_up(obj, arg)
	self.logic:on_press_up(obj, arg)
	if obj == self.view.voicebtn.gameObject then
        VoiceManager.StopRecord(true)
    end
end


function PDKTableModule:on_drag(obj, arg)	
	self.logic:on_drag(obj, arg)
end

function PDKTableModule:pressKilled( is_on_press_up )
	print("PDKTableModule pressKilled"..self.presstimeid..",self.isrecording="..tostring(self.isrecording))
	self.presstimeid = -1
	self.view.voicePannel:SetActive(false)
	if not self.isrecording then
		--没 有录音
		return
	end
	
	self.isrecording = false
	print("PDKTableModule pressKilled self.is_on_press_up="..tostring(is_on_press_up))
	
	--不是抬起事件结束的 就加提示
	if not is_on_press_up then
		ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("录音时间超过10秒自动发送")
	end

	local size = tonumber(GameSDKInterface:StopRecord())
    if size < 100 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("录音时间过短")
        size = 0
    end
    
    if size > 0 then
    	
    	-- self.CurCardVoice = {}
    	-- self.CurCardVoice.pcode = self.view.myIndex
    	-- self.CurCardVoice.fileid = ""
    	-- self.CurCardVoice.filepath = UnityEngine.Application.persistentDataPath .. "/voice"..self.voiceNum..".3gp"
    	-- self.CurCardVoice.duration = size

    	-- self.voiceNum = self.voiceNum + 1
     --    table.insert(self.playvoiceList, self.CurCardVoice)

        --local objkey = GameSDKInterface:OssPush(tostring(Time.realtimeSinceStartup))
        self.UploadingVoice = true
        self.voiceNum = self.voiceNum + 1
        self.CurCardVoice = {}
        self.CurCardVoice.pcode = self.view.myIndex
        self.CurCardVoice.fileid = ""
        self.CurCardVoice.filepath = ""
        self.CurCardVoice.duration = size

		print("ModuleCache.CardVoiceMng11111111111:UploadVoice")
        ModuleCache.CardVoiceMng:UploadVoice(string.format("%s_%s", self.modelData.userInfo.id, self.voiceNum))
        print("ModuleCache.CardVoiceMng222222222222:UploadVoice")
    -- GameSDKInterface:StartPlay(path, size)
	end
	ModuleCache.SoundManager.set_sound_volume(ModuleCache.SoundManager.get_sound_volume())
    ModuleCache.SoundManager.unpause_music()

    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
end

function PDKTableModule:on_press(obj, arg)
	-- print("on press ", obj.name)
	self.logic:on_press(obj, arg)
	
	if obj == self.view.voicebtn.gameObject then
        VoiceManager.StartRecord(self.modelData.userInfo.id,self.view.myIndex)
	end
	
	
end

-- function PDKTableModule:on_begin_drag(obj, arg)
-- 	--HelpFun.LogMain('on_begin_drag----------------------'..obj.name)
-- end

function PDKTableModule:on_update()
	self.view:on_update()
	self.bqDelta=self.bqDelta+Time.deltaTime
	if self.bqDelta>self.bqTime then
		self.bqDelta=self.bqTime
	end
	self.lastUpdateBeatTime = self.lastUpdateBeatTime + Time.deltaTime
    if self.lastUpdateBeatTime >= 1 then
        self.lastUpdateBeatTime = 0
        self.view:ShowBatteryAndTimeInfo()
    end
	
	VoiceManager.on_update()

end


function PDKTableModule:on_model_event_bind()

	self:subscibe_model_event("Event_PDKStatusList_Cast", function(eventHead, eventData)--同步桌面卡牌状态广播		
		self:CardsStatusList_Cast(eventData)
	end)
	self:subscibe_model_event("Event_PDKValidPatterns_Cast", function(eventHead, eventData)--有效无效牌型通知	
		self:PDKValidPatterns_Cast(eventData)
	end)
	self:subscibe_model_event("Event_PlaySpadeThree_Cast", function(eventHead, eventData)--先手通知		
		self:PlaySpadeThree_Cast(eventData)
	end)
	self:subscibe_model_event("Event_HandlingPlayer_Cast", function(eventHead, eventData)--出牌倒计时通知		
		self:HandlingPlayer_Cast(eventData)
	end)
	self:subscibe_model_event("Event_CardActionFire_Cast", function(eventHead, eventData)--玩家自动出牌通知		
		self:CardActionFire_Cast(eventData)
	end)
	self:subscibe_model_event("Event_LeftCards_Cast", function(eventHead, eventData)--玩家剩余牌通知
		self:LeftCards_Cast(eventData)
	end)
	self:subscibe_model_event("Event_CardOperation_Cast", function(eventHead, eventData)--自己操作按钮状态通知		
		self:CardOperation_Cast(eventData)
	end)
	self:subscibe_model_event("Event_ShowPlayCards_Cast", function(eventHead, eventData)--建议出牌返回	
		self:ShowPlayCards_Cast(eventData)
	end)
	self:subscibe_model_event("Event_PointsChange_Cast", function(eventHead, eventData)--玩家分数变化
		self:PointsChange_Cast(eventData)
	end)
	self:subscibe_model_event("Event_PointResult_Cast", function(eventHead, eventData)--牌局分数变化
		self:PointResult_Cast(eventData)
	end)
	self:subscibe_model_event("Event_PointsRemain_Cast", function(eventHead, eventData)--玩家金额变化
		self:PointsRemain_Cast(eventData)
	end)
	self:subscibe_model_event("Event_ShowLeftCard_Cast", function(eventHead, eventData)--展示剩余手牌	
		self:ShowLeftCard_Cast(eventData)
	end)
	self:subscibe_model_event("Event_ShuangKouBriefSummary_Cast", function(eventHead, eventData)--普通对局结算通知	
		self:ShuangKouBriefSummary_Cast(eventData)
	end)
	self:subscibe_model_event("Event_Finish_Cast", function(eventHead, eventData)--对局结束
		self:Finish_Cast(eventData)
	end)
	self:subscibe_model_event("Event_PDKBaoDan_Cast", function(eventHead, eventData)--报单通知
		self:PDKBaoDan_Cast(eventData)
	end)
	self:subscibe_model_event("Event_PDKBoomCalcPoints", function(eventHead, eventData)--炸弹即时结算
		self:BoomCalcPoint(eventData)  
	end)
	
	self:subscibe_package_event("Event_pdk_ExitGame", function(eventHead, eventData)--退出
		self:BeforeExit_Cast()
	end)
	self:subscibe_package_event("Event_PDK_Again", function(eventHead, eventData)--在来一局
		self:AgainGame()
	end)

end

function PDKTableModule:on_module_event_bind()
	CardMessageManager.LISTENREADYCallBack = function ()--广播通知准备
		self:ReadyRequest()
	end

	CardMessageManager.RoomInfoCallBack = function (data)--房间消息推送
		self:RoomInfo_Cast(data)
	end

	CardMessageManager.CardPositionStatusList = function(data)--房间玩家的信息
		print("pdk CardMessageManager.CardPositionStatusList")
		self:CardPositionStatusList_Cast(data.items)
	end

	CardMessageManager.ShowButtons = function ( data )--按钮状态
		self:ShowButtons_Cast(data)
	end

	CardMessageManager.PositionCode = function ( data )--玩家自己位置信息
		self:PositionCode_Cast(data)
	end

	CardMessageManager.PlayerStatus = function ( data )--玩家状态
		self:PlayerStatus_Cast(data)
	end

	CardMessageManager.BeforeExit = function ( data )---退出房间之前
		self:BeforeExit_Cast(data)
	end

	CardMessageManager.Countdown = function(data)--倒计时准备
		self:Countdown_Cast(data)

	end

	CardMessageManager.SendCard = function (data)--发牌
		self:SendCard_Cast(data)
	end
	CardMessageManager.CardTotalSummary = function(data)---大联盟结算推送
        self:RefreshCardTotalSummary(data)
	end

	CardMessageManager.ExitComfirm=function(data)---解散房间确认

		self:ExitComfirm_Cast(data)
	end

	CardMessageManager.ExitResult = function( data)---解散结果广播
		self:ExitResult_Cast(data)
	end

	CardMessageManager.ExpressNoiceCallBack=function(data)
		----HelpFun.LogMain('表情通知——————————————————————')
		ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
		self.view:ShowPlayerBq(data.pcode, tonumber(data.eid))
	end

	CardMessageManager.NoiceCallBack=function(data)
		----HelpFun.LogMain('快捷语通知——————————————————————')
		ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
		self.view:ShowPlayerSaid(data.pcode, tonumber(data.noiceid))
	end

	CardMessageManager.RoundFinish = function ( data)
		----HelpFun.LogMain('局结算通知——————————————————————')
		self.view:ClearUIWhenJs()
	end

	CardMessageManager.CardSucExit = function()
        --退出房间
        self:CardSucExit_Cast()
    end


end


--下载语音
function PDKTableModule:Downloadvoice()
    if not self.DownloadingVoice then
        if #self.getvoiceList > 0 then
            local item = self.getvoiceList[1]
            self.CurDownloadVoice = item
            table.remove(self.getvoiceList, 1)
            self.DownloadingVoice = true
            print("ModuleCache.CardVoiceMng111111111111:DownloadVoice")
            ModuleCache.CardVoiceMng:DownloadVoice(item.fileid)
            print("ModuleCache.CardVoiceMng22222222222222222:DownloadVoice")
        end
    end
end

--播放语音
function PDKTableModule:Playvoice()
	print("lua Playvoice 111111111:")
    if not self.PlayingVoice then
    	print("lua Playvoice #self.playvoiceList=:"..tostring(#self.playvoiceList))
        if #self.playvoiceList > 0 then
            local item = self.playvoiceList[1]
            table.remove(self.playvoiceList, 1)
            self.view:Playvoice(item)
            self.PlayingVoice = true
        end
    else
     	print("lua Playvoice self.PlayingVoice = true:")
    end
end

--广播通知准备
function PDKTableModule:ReadyRequest()
	self:sendMsg2Server(function( ... )
		local authInfo =  {}
		authInfo.teahouseid = 0
		authInfo.username = Const.Username;
		authInfo.access_token = Const.Access_Token;
		authInfo.clientip = Const.ClientIp;

		local Location = ModuleCache.GPSManager.GetLocation( self.modelData.userInfo.showLocation )
		authInfo.latitude =  Location.Latitude
		authInfo.longitude = Location.Longitude
		authInfo.address = Location.Address
		
		authInfo.clientversion = Const.Version
		CardMessageManager.AuthInfo_Request(authInfo)
		if self.isAutReady then
			self:ClickReadyBtn()
		end
	end)
	
end


--房间消息推送
function PDKTableModule:RoomInfo_Cast(eventData)
	self.roomInfo = eventData
	self.view:ShowRoomInfo(eventData)
	if self.modelData.leagueManger then
        self.modelData.leagueManger:SetLeagueIDAndGame(self.roomInfo.leagueid, Const.gameType)
	end
end 


--房间玩家的信息
function PDKTableModule:CardPositionStatusList_Cast(players)
	self.players = players
	for i = 1, #players do
		self.view:ShowPlayer(players[i])
	end

end

--设置uiplayer的index
function PDKTableModule:PositionCode_Cast(data)
	self.view:SetPlayerIndex(data.pcode)

end

--按钮状态
function PDKTableModule:ShowButtons_Cast(data)
	--ModuleCache.ComponentUtil.SafeSetActive(self.view.startBtn, true)
	--ModuleCache.ComponentUtil.SafeSetActive(self.view.startBtn, data.ss)------显示或者隐藏开始游戏按钮
end


--刷新玩家状态  离线状态、准备状态
function PDKTableModule:PlayerStatus_Cast(data)
	if self.view.myIndex == data.pc then----自己没准备则显示准备按钮
		self.view:ShowReadyButton(not data.rd)
	end
	------刷新状态
	self.view:ShowPlayerCardStatus(data)
end


--退出房间之前
function PDKTableModule:BeforeExit_Cast(eventData )
	CardMessageManager.ExitRoom()
	-- ModuleCache.ModuleManager.destroy_package("pdk")
	-- ModuleCache.ModuleManager.show_module_only("public", "hall")
	-- ModuleCache.SoundManager.play_music("public",  "public/sound/bgmmusic/main.bytes", "main", true)
end

function PDKTableModule:AgainGame()
	PB_Message_Manager.GameType = nil
	local opration = {}
	opration.type = 0
	PB_Message_Manager.LeagueTableJoinS2C_Request(self.roomInfo.leagueid, self.roomInfo.tableid, ModuleCache.Json.encode(opration)) 
	LuaBridge.ClientSocket.CloseSocket(false)
end

--准备按钮
function PDKTableModule:ClickReadyBtn()
	self:sendMsg2Server(function( ... )
		local CardReady = {}
		CardReady.status = true
		CardMessageManager.CardReady_Request(CardReady)
	end)
	
end

function PDKTableModule:ClickStartBtn()
	self:sendMsg2Server(function( ... )
				local ready={}
	    ready.start = true;
	    ready.status = true;
		local clientSocket = LuaBridge.ClientSocket.GetInstance()
		if clientSocket ~= nil then
			clientSocket:SendMessageForLua(PDK_Static_Data.Message_ID.CMS_ready, json.encode(CardMessageManager.GetBaseMsg(ready)))
		end
	end)
	
end

--退出房间
function PDKTableModule:CardSucExit_Cast()
    ModuleCache.ModuleManager.destroy_package("pdk")
    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
end

--退出房间请求
function PDKTableModule:ClickExitBtn( )
	if self.roomInfo and self.roomInfo.rdn > 0 and self.roomInfo.rt == 1 then --申请解散
		ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel("是否确定申请解散房间？", function()
			self:sendMsg2Server(function( ... )
				local CardExitApply = {}
				CardExitApply.status = false
				CardMessageManager.CardExitApply_Request(CardExitApply)
			end)

		  end , nil)
	else
		ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel("是否确定退出房间？", function()
			self:sendMsg2Server(function( ... )
				local BeforeExit = {}
				BeforeExit.exittype = 0
				CardMessageManager.BeforeExit_Request(BeforeExit)
			end)

		  end , nil)
	end
end

function PDKTableModule:SendCard_Cast(data)--发牌广播
	if data.pcode==self.view.myIndex then
		self.view:AddHandCards(data.cards,data.cardsCount,true)
		self.view:NewRoundInit()
	end
end

function PDKTableModule:Countdown_Cast(data)--操作的时间状态
	self.view:ShowCountDownTime(data.cd)
	self:dispatch_package_event("Event_UpdateTotalSummaryCountDownTime", data)
end


function PDKTableModule:CardsStatusList_Cast(data)--同步桌面上的卡牌
	self.view:ShowPlayerCardsState(data)
end

function PDKTableModule:PDKValidPatterns_Cast(data)--有效无效牌型通知
	--ValidPatterns:{"items":[{"pt":1,"cs":"D11"},{"pt":1,"cs":"C13"}],"forbidcards":"D10,B10,C08,A08,B06,A06,C05,B05,B04,C03","id":48,"guid":null,"sm":0,"nci":false}
	self.suggestIndex=1 
	self.validPatterns=data.items
	self.forbidCards=data.forbidcards
	----HelpFun.LogMain('--------------self.validPatterns'..stringutil.table2string (data))
	--if self.roundIndex==self.view.myIndex then
		--self.logic.selectGrayList={}
		--self.logic.isTrigger=false------------------------------滑牌过程中如果轮到自己出牌 则取消此次滑牌操作
		--牌先全部点亮
		if self.view.handCardChild ~= nil then
			for j=1,#self.view.handCardChild do
				self.view.handCardChild[j].face.color = Color.New(1, 1, 1, 1)
			end
		end
		
		if not stringutil.IsNullOrEmpty(self.forbidCards)  then 
			local list = string.split(self.forbidCards, ",")
			for j=1,#self.view.handCardChild do
				local isHave=false
				for i = 1, #list do
					if self.view.handCardChild[j].moveRoot.name==list[i] then
						isHave=true
					end
				end
				if isHave then
					ModuleCache.CustomerUtil.SetLocalPos(self.view.handCardChild[j].moveRoot, 0, 0, 0)
					self.view.handCardChild[j].face.color = Color.New(150/255, 150/255, 150/255, 1)
					--self.view.handCardChild[j].button.interactable=false
					self.logic.selectCardList[j]=nil
				else
					-- local isHavez =false
					-- for k,v in pairs(self.logic.selectGrayList) do
					-- 	if v ~= nil then
					-- 		if k==j then
					-- 			isHavez=true
					-- 			break
					-- 		end
					-- 	end
					-- end
					-- if not isHavez then
					-- 	self.view.handCardChild[j].face.color=Color.New(1, 1, 1, 1)
					-- end
				end
			end
		end
		if #self.validPatterns==1 then
			self.logic.isTrigger=false------------------------------滑牌过程中如果轮到自己出牌 则取消此次滑牌操作
			if not stringutil.IsNullOrEmpty(self.forbidCards)  then 
				local list = string.split(self.forbidCards, ",")
				for j=1,#self.view.handCardChild do
					local isHave=false
					for i = 1, #list do
						if self.view.handCardChild[j].moveRoot.name==list[i] then
							isHave=true
						end
					end
					if not isHave then
						local isHavez =false
						for k,v in pairs(self.logic.selectGrayList) do
							if v ~= nil then
								if k==j then
									isHavez=true
									break
								end
							end
						end
						if isHavez then
							self.view.handCardChild[j].face.color=Color.New(1, 1, 1, 1)
						end
					end
				end
			end
			self.logic.selectCardList={}
			self.logic.selectGrayList={}
			self:SetSuggestCards()
		end
	--end
	--self.view:ShowPlayerCardsState(data)
end

function PDKTableModule:PlaySpadeThree_Cast(data)--先手显示通知
	self.view:ShowXianShouSp(data.pcode)
end

function PDKTableModule:HandlingPlayer_Cast(data)--出牌倒计时通知
	self.roundIndex=data.pcode
	self.view:ShowPlayerRound(data.pcode,data.hsc, data.subSeconds)
end

function PDKTableModule:CardActionFire_Cast(data)
	self.view:PlayCardAction(data)
end

function PDKTableModule:LeftCards_Cast(data)
	self.view:ShowLeftCardsNum(data)
end

function PDKTableModule:CardOperation_Cast(data)
	self.view:CardOperation(data)
end

--发送消息 : ShowPlayCards {"cards":"B12,A11,C11,D11","sm":0,"nci":false}
function PDKTableModule:ShowPlayCards_Cast(data)
	if not stringutil.IsNullOrEmpty(data.cards) then
		self.logic:MyRoundDargCards(data.cards)
	else
		self.logic:NotMyRoundDargCards()
	end
end

function PDKTableModule:PointsChange_Cast(data)
	--self.view:ShowPlayerPointsChange(data.pcode,data.pt)
end

function PDKTableModule:PointResult_Cast(data)
	self.view:ShowPlayerPointsChange(data.items)
end

function PDKTableModule:PointsRemain_Cast(data)
	self.view:PlayerPointsRemain(data.items)
end

function PDKTableModule:ShowLeftCard_Cast(data)
	if data.type==1 then
		self.view:ShowPlayerLeftCard(data.pcode,data.cards)
	end
end

function PDKTableModule:ShuangKouBriefSummary_Cast(data)
	local msg = {}
	msg.myInfo = self.view.myInfo
	msg.totalSummary = data
	msg.roomInfo=self.roomInfo
	msg.OnClickNextBtn=function ()
        self:ClickReadyBtn()
	end
	msg.on_hidewnd=function()
		if self.totalsummaryMsg then
		    ModuleCache.ModuleManager.show_module("public", "totalsummary", self.totalsummaryMsg)
		end
	end
	self.view:ReceiveJsMessage(data)
	coroutine.start(function ()
		coroutine.wait(0.2)
		ModuleCache.ModuleManager.show_module("pdk", "pdk_totalsummary", msg)
	end)
   
	
end

function PDKTableModule:Finish_Cast(data)--{"msg":"由于您没点击继续按钮,现已返回大厅","id":130,"guid":null,"sm":0,"nci":false}code
	--self:BeforeExit_Cast()
	--ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(data.msg, nil, nil, nil, "确 定")--'由于您没点击继续按钮,现已返回大厅'
end

function PDKTableModule:PDKBaoDan_Cast(data)
	self.view:ShowPDKBaoDan(data.pcode)
end

function PDKTableModule:SetSuggestCards()
	--ValidPatterns:{"items":[{"pt":1,"cs":"D11"},{"pt":1,"cs":"C13"}],"forbidcards":"D10,B10,C08,A08,B06,A06,C05,B05,B04,C03","id":48,"guid":null,"sm":0,"nci":false}
	----HelpFun.LogMain('--------------可选择牌型'..stringutil.table2string (self.validPatterns))
	if not stringutil.IsNullOrEmpty(self.validPatterns)  then 
		if self.suggestIndex > #self.validPatterns then
			self.suggestIndex=1
		end
		local cardsStr=self.validPatterns[self.suggestIndex].cs
		----HelpFun.LogMain('--------------得到提示的牌cardsStr'..cardsStr)
		local list = string.split(cardsStr, ",")
		self.logic.selectCardList={}
		for j=1,#self.view.handCardChild do
			local isHave=false
			for i=1 ,#list do
				if self.view.handCardChild[j].moveRoot.name == list[i] then
					isHave=true
					break
				end
			end
			if isHave then
				self.logic.selectCardList[j]=self.view.handCardChild[j]
				self.view.handCardChild[j].moveRoot.transform.localPosition =  Vector3.New(0, self.view.MoveDistance, 0)
			else
				self.view.handCardChild[j].moveRoot.transform.localPosition =  Vector3.New(0, 0, 0)
			end
		end
		self.suggestIndex=self.suggestIndex+1
		self:SendMsgForValidPlayCards(cardsStr)
	end
	--发送消息 : CardClientValidPlayCards {"cards":"B12,A11,C11,D11","sm":0,"nci":false}
end


function PDKTableModule:DownAllCards()
	local isHaveSelect=false
	for k,v in pairs(self.logic.selectCardList) do
		if v~=nil then
			isHaveSelect=true
			break
		end
	end
	if not isHaveSelect then
		return
	end
	self.view.playButton.interactable = false;
	self.logic.selectCardList={}
	self.logic.selectGrayList={}
	if self.roundIndex==self.view.myIndex and not stringutil.IsNullOrEmpty(self.forbidCards) then
		for i=1,#self.view.handCardChild do
			if self.view.handCardChild[i].root.activeSelf then
				local chooseObj=self.view.handCardChild[i].moveRoot
				local list = string.split(self.forbidCards, ",")
				local isHave=false
				for k,v in pairs(list) do
					if v==chooseObj.name then
						isHave=true
						break
					end
				end
				if not isHave then
					chooseObj.transform.localPosition =  Vector3.New(0, 0, 0)
					self.view.handCardChild[i].face.color = Color.New(1, 1, 1, 1)
				end
			end
		end
	else
		for i=1,#self.view.handCardChild do
			if self.view.handCardChild[i].root.activeSelf then
				self.view.handCardChild[i].moveRoot.transform.localPosition =  Vector3.New(0, 0, 0)
				self.view.handCardChild[i].face.color = Color.New(1, 1, 1, 1)
			end
		end
	end
	
end

function PDKTableModule:RefreshCardTotalSummary(eventData)--大联盟解散广播
	local msg = {}
    msg.roomInfo = self.roomInfo
    msg.TotalSummary = eventData
    msg.OnExit=function ( )
    	CardMessageManager.HandleCardExit()
        -- self:BeforeExit_Cast() 
	end
	----HelpFun.LogMain('--------------大联盟解散广播------------------------------------------')
	self.view.startAutoJsPlay=true
	self.alreadyClose = true
	self.totalsummaryMsg=msg

    --ModuleCache.ModuleManager.show_module("public", "totalsummary", msg)
end

function PDKTableModule:ExitResult_Cast(data)--解散房间结果
	ModuleCache.ModuleManager.show_module("public", "dissolveroom", data)
end

function PDKTableModule:BoomCalcPoint(data)
	self.view:ShowPlayerPointsChange(data.iChangetems)
end

----------------------------------------------------------------------发送消息
function PDKTableModule:SendMsgForValidPlayCards(cardsStr)

	self:sendMsg2Server(function( ... )
		local pack = {}
		pack.cards = cardsStr
		local clientSocket = LuaBridge.ClientSocket.GetInstance()
		if clientSocket ~= nil then
			clientSocket:SendMessageForLua(PDK_Static_Data.Message_ID.CMS_CardClientValidPlayCards, json.encode(CardMessageManager.GetBaseMsg(pack)))
		end
	end)
	
end

function PDKTableModule:SendMsgForPlayCards(cardsStr)

	self:sendMsg2Server(function( ... )
		local pack={}
		pack.opt = "Play";
		pack.prams = cardsStr;
		local clientSocket = LuaBridge.ClientSocket.GetInstance()
		if clientSocket ~= nil then
			clientSocket:SendMessageForLua(PDK_Static_Data.Message_ID.CMS_CardClientOperationReply, json.encode(CardMessageManager.GetBaseMsg(pack)))
		end
	end)
	
end

function PDKTableModule:SendMsgForShowPlayCards(cardsStr)

	self:sendMsg2Server(function( ... )
		local pack={}
		pack.cards = cardsStr;
		local clientSocket = LuaBridge.ClientSocket.GetInstance()
		if clientSocket ~= nil then
			clientSocket:SendMessageForLua(PDK_Static_Data.Message_ID.CMS_RECEIVE_ShowPlayCards, json.encode(CardMessageManager.GetBaseMsg(pack)))
		end
	end)
	
end

--关闭连接
function PDKTableModule:CloseClientSocket_Cast()
	self.alreadyClose = true
	LuaBridge.ClientSocket.CloseSocket(false)
end

--解散房间确认
function PDKTableModule:ExitComfirm_Cast(data)
	CardMessageManager.needCancelDissoveRoom = true
	ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(data.msg, function( )
		CardMessageManager.needCancelDissoveRoom = false
		self:ExitConfigResult(true)
	end, function( )
		CardMessageManager.needCancelDissoveRoom = false
		self:ExitConfigResult(false)
	end)
end

--回答解决房间
function PDKTableModule:ExitConfigResult(b)
	self:sendMsg2Server(function( ... )
		local msg = {}
		msg.status = b
		CardMessageManager.ExitConfigResult_Request(msg)
	end)
end

function PDKTableModule:sendMsg2Server(netfun)
	print("sendMsg2Server self.alreadyClose="..tostring(self.alreadyClose))
	if self.alreadyClose then
		return 	
	end
	if netfun then
		netfun()
	end
end

function PDKTableModule:on_app_focus( state )
    print("PDKTableModule:on_app_focus state="..tostring(state))
    if not state then
        --如果在录音就退出
        VoiceManager.StopRecord(true)
    end
end

return PDKTableModule 