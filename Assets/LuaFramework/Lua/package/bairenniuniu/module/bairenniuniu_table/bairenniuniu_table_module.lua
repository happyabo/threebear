




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local BaiRenNiuNiuTableModule = class('BaiRenNiuNiuTableModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')

function BaiRenNiuNiuTableModule:initialize(...)

	ModuleBase.initialize(self, "bairenniuniu_table_view", "bairenniuniu_table_model", ...)
	
	self.packageName = "bairenniuniu"
	self.moduleName = "bairenniuniu_table"
	--self.config = require('package.RedEnvelopes.config')
	--self.playSound = PlaySound
	self.betList = {}
end

function BaiRenNiuNiuTableModule:on_show()
	--HelpFun.LogMain("进入")
	--ModuleCache.SoundManager.play_music("redenvelopes",  "redenvelopes/sound/bg.bytes", "bg", true)

	
end




function BaiRenNiuNiuTableModule:on_model_event_bind()


	self:subscibe_model_event("Event_BRDouNiuCardsStatusList_Cast", function(eventHead, eventData)     --广播开始		
		self:BRDouNiuCardsStatusList_Cast(eventData)
	end)

	
	self:subscibe_model_event("Event_BRDouNiuStatusList_Cast", function(eventHead, eventData)     --押注情况		
		self:BRDouNiuStatusList_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_ShowBRDouNiuResult_Cast", function(eventHead, eventData)     --押注情况		
		self:ShowBRDouNiuResult_Cast(eventData)
	end)
	

end

function BaiRenNiuNiuTableModule:on_module_event_bind()
	self:subscibe_package_event("Event_ReloadUserInfo", function(eventHead, eventData)--刷新玩家信息
       -- self:BoxUpdate()
	end)
	
	
	CardMessageManager.LISTENREADYCallBack = function ()
		self:ReadyRequest()
	end

	CardMessageManager.RoomInfoCallBack = function (data)
		self:RoomInfo_Cast(data)
	end

	CardMessageManager.BeforeExit = function ( data )
		self:BeforeExit_Cast(data)
	end

	CardMessageManager.CardPositionStatusList = function(data)
		print("baiirennn CardMessageManager.CardPositionStatusList")
		self:OnPlayerState_Cast(data.items)
	end

	CardMessageManager.PaiJiuDiFen = function(data)
		self:PaiJiuDiFen_Cast(data)
	end

	CardMessageManager.Countdown = function(data  )
		self:Countdown_Cast(data)
	end

	CardMessageManager.BROperation = function(data  )
		self:BRDouNiuOperation_Cast(data)
	end

	CardMessageManager.FangWeiTuiZhus = function(data )
		self:FangWeiTuiZhus_Cast(data)
	end

	CardMessageManager.PointsRemain = function ( data)
		self:PointsRemain_Cast(data)
	end

	CardMessageManager.PJ2TuiZhu = function ( data)
		self:PJ2TuiZhu_Cast(data)
	end

	CardMessageManager.SendCard = function(data )
		self:SendCard_Cast(data)
	end

	CardMessageManager.PaiJiuBankerList = function( data)
		self:PaiJiuBankerList_Cast(data)
	end

	CardMessageManager.WinLoseTrend = function ( data)
		self:WinLoseTrend_Cast(data)
	end

	CardMessageManager.PointsChange = function(data )
		self:PointsChange_Cast(data)
	end

	CardMessageManager.Finish =  function(data )
		self:Finish_Cast(data)
	end
	
	CardMessageManager.RoundFinish = function( data)
		self:RoundFinish_Cast(data)
	end

	CardMessageManager.BRDouOnlineList =  function( data)
		self:BRDouOnlineList_Cast(data)
	end
end


------------------------------------------

------------------------------------------------------------
--消息处理
function BaiRenNiuNiuTableModule:ReadyRequest( )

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
	--self.msgList = {}
end



--房间消息
function BaiRenNiuNiuTableModule:RoomInfo_Cast(eventData)
	self.view:ShowRoomInfo(eventData)
end 




--退出房间之前
function BaiRenNiuNiuTableModule:BeforeExit_Cast(eventData )
	
	CardMessageManager.ExitRoom( )

	ModuleCache.ModuleManager.destroy_package("bairenniuniu")
	ModuleCache.ModuleManager.show_module_only("public", "hall")
	--ModuleCache.SoundManager.play_music("public",  "public/sound/bgmmusic/main.bytes", "main", true)
	
end


--房间玩家的信息
function BaiRenNiuNiuTableModule:OnPlayerState_Cast(players)
	local p = {}
	local pos = 1
	self.players = {}
	for i = 1, #players do
		--庄家
		if players[i].ib == true then
			self.view:ShowPlayer(players[i], 8)
			self.players[8] = players[i]
		end

		--神算子
		if players[i].im == true then
			self.view:ShowPlayer(players[i], 1)
			self.players[1] = players[i]
		end

		--富豪
		if players[i].ir == true then
			self.view:ShowPlayer(players[i], 2)
			self.players[2] = players[i]
		end

		--自己
		if players[i].uid == Const.Username then
			self.view:ShowPlayer(players[i], 7)
			self.players[7] = players[i]
		end

		if players[i].ib == false and players[i].im == false and players[i].ir == false and players[i].uid ~= Const.Username then
			p[pos] = players[i]
			pos = pos + 1
		end
	end

	table.sort( p, function ( a, b)

        return a.pcode > b.pcode
    end )


	for i = 1, 4 do
		if i >#p then
			self.view:ShowPlayer(nil, 2 + i)
			self.players[2 + i] = nil
		else
			self.view:ShowPlayer(p[i], 2 + i)
			self.players[2 + i] = p[i]
		end
	end
	
end

--底分显示
function BaiRenNiuNiuTableModule:PaiJiuDiFen_Cast( data)
	self.forbiddifenValue = {}
	if data.fd and data.fd ~= nil and type(data.fd) ~= "userdata" then
		self.forbiddifenValue = string.split(data.fd, ',')
	end
	
	self.difenList = string.split(data.df, ",")
	self.showIndex = {}

	 self.currentBit = 1
	for i = 1, #self.difenList do
		local isShow = self:IsContains(self.difenList[i])
		self.showIndex[i] = not isShow
		self.view:ShowBet(i, self.difenList[i], not isShow)
		if tonumber(self.difenList[i] == data.cd) then
			self.currentBit = i
		end
	end

	self.view:SetCurrentSelectBet(self.currentBit)
end

-- 是否包含这个底分
function BaiRenNiuNiuTableModule:IsContains(difen)
	for i = 1, #self.forbiddifenValue do
		if self.forbiddifenValue[i] == difen then
			return true
		end
	end

	return false
end

--刷新桌子上的牌
function BaiRenNiuNiuTableModule:BRDouNiuCardsStatusList_Cast(data )
	for i = 1, #data.items do
		if data.items[i].nr == nil or data.items[i].nr == "" or type(data.items[i].nr) == "userdata" then
			self.view:ClearDesk()
			return
		end
		self.view:OnLineShowPlayerCards(data.items[i])
	end
end

--房间操作
function BaiRenNiuNiuTableModule:BRDouNiuOperation_Cast( data)
	self.CanXiaZhu = data.show
	for i = 1, #self.view.betList do
		self.view:ShowBetState(i, data.show and self.showIndex[i])
	end	
end

--押注情况
function BaiRenNiuNiuTableModule:BRDouNiuStatusList_Cast(data )
	self.view:ClearDesk()
	self.betList = {}

	for i = 1, #data.items do
		for j = 1, #data.items[i].tuizhulist do
			--当前区域
			local area = self.betList[data.items[i].tuizhulist[j].fangwei]
			if area == nil then
				area = {}
				self.betList[data.items[i].tuizhulist[j].fangwei] = area
			end

			local count = #area + 1
			area[count] = data.items[i].tuizhulist[j]

			local pos, player = self:GetPlayerForCode(data.items[i].tuizhulist[j].pcode)
			self.view:ShowBetItem(data.items[i].tuizhulist[j], count, self.players[7].pcode, pos)
		end
	end
end

--房间状态
function BaiRenNiuNiuTableModule:Countdown_Cast(data)
	if data.cd == nil or data.cd == "" or type(data.cd) == "userdata" then
			self.view:HideClock(false)
		return
	end

	if data.cp ~= 6 then
		self.view.clockTimeText.text = data.cd
	end

	if data.cp == 0 then --下注时间
		self.view:HideClock(true)
		self.view:ShowStartXiaZhu(false)
		self.view:ShowStopXiaZhu(false)
		self.view:ShowWaitNext(false)
		if data.cd == "0" then
			self.view:ShowStopXiaZhu(true)
		end
	elseif data.cp == 1 then --开牌时间
		self.view:HideClock(false)
	elseif data.cp == 2 then --等待时间
		self.view:HideClock(true)
	elseif data.cp == 6 then 
		if data.cd == "1" then
			self.view:ShowStartXiaZhu(true)
			self.view:ShowWaitNext(false)
			self.view:ClearDesk()
		end
	elseif data.cp == 5 then 
		self.view:ShowWaitNext(true)
	else
		self.view:HideClock(false)
	end
end


--下注金额
function BaiRenNiuNiuTableModule:FangWeiTuiZhus_Cast(data )
	self.view:ShowTotalXiaZhuCount(data)
end

--玩家金额变化
function BaiRenNiuNiuTableModule:PointsRemain_Cast(data )
	for i = 1, #data.items do
		local pos, player = self:GetPlayerForCode(data.items[i].pcode)
		if player ~= nil then
			player.pr = data.items[i].points
			self.view:ShowPlayer(player, pos)
		end
	end
end

--玩家下注
function BaiRenNiuNiuTableModule:PJ2TuiZhu_Cast(data )
	--当前区域
	local area = self.betList[data.fangwei]
	if area == nil then
		area = {}
		self.betList[data.fangwei] = area
	end

	local count = #area + 1
	area[count] = data

	local pos, player = self:GetPlayerForCode(data.pcode)
	self.view:ShowBetItem(data, count, self.players[7].pcode, pos)
end


--发牌
function BaiRenNiuNiuTableModule:SendCard_Cast( data)
	self.view:NorShowPlayerCards(data)
end


--牌型结果
function BaiRenNiuNiuTableModule:ShowBRDouNiuResult_Cast(data )
	self.view:NorShowCardResult(data)
end


--庄家例表
function BaiRenNiuNiuTableModule:PaiJiuBankerList_Cast(data )
	self.view:ShowZhangButtonState(data.status)
	self.bankerList = data.list
end

--输赢情况
function BaiRenNiuNiuTableModule:WinLoseTrend_Cast(data)
	self.winOrLoseList = data.wtl
	for i = 1, #data.wtl do
		if #data.wtl[i] == 4 then
			for j = 1, 4 do
				local result = string.sub(data.wtl[i], j, j)
				self.view:ShowHistoryResult(i, j, result)
			end
		end
	end
end


--金币变化
function BaiRenNiuNiuTableModule:PointsChange_Cast(data )

	local point = math.abs(data.pt)

	--庄家
	if data.pcode == self.players[8].pcode then
		for i = 1, #data.wl do
			local bet = self.betList[data.wl[i].fw]
			if bet ~= nil then
				local count = #bet
				for j = 1, count do
					--输了
					if data.wl[i].wf == 0 then
						bet[count + j] =  bet[j]
						--HelpFun.LogMain("增加")
						self.view:ShowBetItem(bet[j], count + j, -1,  8)
					else
						self.view:FlayItem(bet[j], j, 8)
					end	
				end
			end
		end

		--玩家总输赢
		if point > 0.000001 then
			self.view:ShowPoint(data.pt, 8)
		end
		
	else
		local pos, player = self:GetPlayerForCode(data.pcode)
		for i = 1, #data.wl do
			local bet = self.betList[data.wl[i].fw]
			if bet ~= nil then
				--HelpFun.LogMain("飞回")
				for j = 1, #bet do
					--赢了并且是本人的筹码
					if data.wl[i].wf == 1 and bet[j].pcode == data.pcode then
						self.view:FlayItem(bet[j], j, pos)
					end
				end
			end
		end

		if pos ~= nil and point > 0.000001 then
			self.view:ShowPoint(data.pt, pos)
		end
		
	end
end


--服务器主动下发退出
function BaiRenNiuNiuTableModule:Finish_Cast(data)
	self:BeforeExit_Cast()
	if data.msg ~= "" then
		ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( data.msg, nil, nil, nil, "确 定")
	end
end

--小局结束
function BaiRenNiuNiuTableModule:RoundFinish_Cast(data )
	--HelpFun.LogMain("清理")
	--self.view:ClearDesk()
end

--在线玩家信息
function BaiRenNiuNiuTableModule:BRDouOnlineList_Cast(data)
	local info = {}
	info.items = data.items
	info.pcode = self.players[7].pcode
	ModuleCache.ModuleManager.show_module("public", "onlineplayerlist", info)
end

------------------------------------------------------


function BaiRenNiuNiuTableModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.exitButton then
		local BeforeExit = {}
		BeforeExit.exittype = 0
		CardMessageManager.BeforeExit_Request(BeforeExit)
	elseif obj == self.view.xiaZhuangButton then
		self:ShangXiaZhuangRequest(0)
	elseif obj == self.view.shangZhuangButton then
		self:ShangXiaZhuangRequest(1)
	elseif obj == self.view.BetAreaList[1].root then
		self:XiaZhuBt_Event(1)
	elseif obj == self.view.BetAreaList[2].root then
		self:XiaZhuBt_Event(2)
	elseif obj == self.view.BetAreaList[3].root then
		self:XiaZhuBt_Event(3)
	elseif obj == self.view.BetAreaList[4].root then
		self:XiaZhuBt_Event(4)
	elseif obj.transform.parent.gameObject == self.view.betParent then
		local pos = tonumber(obj.name)
		if pos ~= nil then
			self:SelectZhuBt_Event(pos)
		end
	elseif obj == self.view.zhuangListButton then
		local data = {}
		data.bankerList = self.bankerList
		data.pcode = self.players[7].pcode
		ModuleCache.ModuleManager.show_module("public", "bankerlist", data)
	elseif obj == self.view.onLinePlayerButton then
		local msg = {}
		CardMessageManager.BRDouOnlineList_Request(msg)
	elseif obj == self.view.probabilityButton then
		ModuleCache.ModuleManager.show_module("bairenniuniu", "bairenniuniu_winorlose", self.winOrLoseList)
	end
	
end


--上下庄请求
function BaiRenNiuNiuTableModule:ShangXiaZhuangRequest( state)
	local PaiJiuShangZhuang = {}
	PaiJiuShangZhuang.st = state
	CardMessageManager.PaiJiuShangZhuang_Request(PaiJiuShangZhuang)
end

--得到玩家信息
function BaiRenNiuNiuTableModule:GetPlayerForCode( code)
	for k, v in pairs(self.players) do
        if v ~=nil and v.pcode == code then
            return k, v
        end
	end
	return nil, nil
end

--下注请求
function BaiRenNiuNiuTableModule:XiaZhuBt_Event( pos)
	if self.CanXiaZhu then
		local PJ2TuiZhu = {}
		PJ2TuiZhu.pcode = self.players[7].pcode
		if pos == 1 then
			PJ2TuiZhu.fangwei = 2
		elseif pos == 2 then
			PJ2TuiZhu.fangwei = 1
		elseif pos == 3 then
			PJ2TuiZhu.fangwei = 3
		elseif pos == 4 then
			PJ2TuiZhu.fangwei = 4
		end

		PJ2TuiZhu.difen = tonumber(self.difenList[self.currentBit])
		CardMessageManager.PJ2TuiZhu_Request(PJ2TuiZhu)
	end
end

--选择注
function BaiRenNiuNiuTableModule:SelectZhuBt_Event( pos)
	self.currentBit = pos
	self.view:SetCurrentSelectBet(pos)
end

return BaiRenNiuNiuTableModule 