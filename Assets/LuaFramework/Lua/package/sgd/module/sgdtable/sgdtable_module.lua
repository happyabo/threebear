local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local sgdtable_module = class('sgdtable_module', ModuleBase)

local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local HelpFun = HelpFun

local json = require("cjson")

local VoiceManager= require("manager.voice_manager")()
local SGD_Static_Data = require('package.sgd.sgd_static_data')
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")




function sgdtable_module:initialize(...)
    -- 开始初始化
    ModuleBase.initialize(self, "sgdtable_view", "sgdtable_model", ...)
    self.bqTime = 5 -- 发送表情的时间限制
    self.bqDelta = self.bqTime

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

function sgdtable_module:on_show(data)
    self.view:on_view_show()
    ModuleCache.SoundManager.play_music("sgd", "sgd/sound/bg.bytes", "bg", true)

end

-- 模块初始化完成回调，包含了view，Model初始化完成
function sgdtable_module:on_module_inited()
end

-- 绑定module层的交互事件
function sgdtable_module:on_module_event_bind()
    CardMessageManager.BeforeExit = function(data)
        self:BeforeExit_Cast(data)
    end

    CardMessageManager.LISTENREADYCallBack = function()
        self:ReadyRequest()
    end

    CardMessageManager.RoomInfoCallBack = function(data)
        self:OnRoomInfo_CallBack(data)
        self.view:ResetPlayers(data)
    end

    CardMessageManager.ShowButtons = function(data)
        self:OnShowButtons(data)
    end

    CardMessageManager.PositionCode = function(data)
        self:OnPositionCode(data)
    end

    CardMessageManager.CardPositionStatusList = function(data)
        self:OnCardPositionStatusList_Cast(data.items)
    end

    CardMessageManager.PlayerStatus = function(data)
        self:OnPlayerStatus(data)
    end
    CardMessageManager.SendCard = function(data)
        self:OnSendCard(data)
    end

    CardMessageManager.PointsRemain = function(data)
        if data.items == nil then
            data.items = {}
        end
        self.view:RefreshPointsRemain(data)
    end

    CardMessageManager.RoundFinish = function(data)
        self.view:RefreshRoundFinish(data)
    end

    CardMessageManager.Finish = function(data)
        self:Finish_Cast(data)
    end

    CardMessageManager.CardTotalSummary = function(data)
        self:RefreshCardTotalSummary(data)
    end

    CardMessageManager.ExpressNoiceCallBack = function(data)
        ----HelpFun.LogMain('表情通知——————————————————————')
        ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
        self.view:ShowPlayerBq(data.pcode, tonumber(data.eid))
    end

    CardMessageManager.NoiceCallBack = function(data)
        ----HelpFun.LogMain('快捷语通知——————————————————————')
        ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
        self.view:ShowPlayerSaid(data.pcode, tonumber(data.noiceid))
    end

    CardMessageManager.ExitComfirm = function(data)
        self:ExitComfirm_Cast(data)
    end

    CardMessageManager.ExitResult = function(data)
        self:ExitResult_Cast(data)
    end


    CardMessageManager.CardSucExit = function()
        --退出房间
        self:CardSucExit_Cast()
    end

end

-- 绑定Model层事件，模块内交互
function sgdtable_module:on_model_event_bind()



    

 





	EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_CardPlayAnimation,
		function(data)
			--HelpFun.LogMain('Event_CardPlayAnimation_Cast'..#data)
			local CardPlayAnimation = json.decode(data)			
			self:CardPlayAnimation_Cast(CardPlayAnimation)
		end
	)









	EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_Countdown,
		function(data)
			--HelpFun.LogMain('Event_Countdown_Cast'..#data)
			local Countdown = json.decode(data)			
			self:Countdown_Cast(Countdown)

		end
	)







	
	
	EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_SGDJiesuan,
		function(data)
			--HelpFun.LogMain('Event_ShuangKouBriefSummary_Cast'..#data)
			local SGDJiesuan = json.decode(data)			
			self.view:SGDJiesuan(SGDJiesuan)
            --self.view:RefreshShuangKouBriefSummary(eventData)

		end
	)


	EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_ZJHRoundEnd,
		function(data)
			local CMD_CAST_ZJHRoundEnd = json.decode(data)			
			self:CMD_CAST_ZJHRoundEnd_Cast(CMD_CAST_ZJHRoundEnd)
		end
	)


    EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_SendCard,
		function(data)
			local SendCard = json.decode(data)			
			self.view:OnGetSendCard(SendCard)
		end
	)


    EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_SGDXiaZhu,
		function(data)
			local Xiazhu = json.decode(data)			
			self.view:OnGetSGDXiaZhu(Xiazhu)
		end
	)


    EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_SGDShowCard,
		function(data)
			local SGDShowCard = json.decode(data)			
			self.view:OnGetSGDShowCard(SGDShowCard)
		end
	)




    EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_SGDShowTanpai,
		function(data)
			local SGDShowTanpai = json.decode(data)			
			self.view:OnGetSGDShowTanpai(SGDShowTanpai)
		end
	)


    EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_SGDCardsStatusList,
		function(data)
			local SGDCardsStatusList = json.decode(data)			
			self.view:OnGetSGDCardsStatusList(SGDCardsStatusList)
		end
	)



    EventSystem.AddEventListener(
		SGD_Static_Data.Message_ID.CMD_CAST_SGDRoundStart,
		function(data)
			local SGDRoundStart = json.decode(data)			
			self.view:OnGetSGDRoundStart()
		end
	)


end

-- 退出房间
function sgdtable_module:BeforeExit_Cast(eventData)
    CardMessageManager.ExitRoom()
end



--退出房间
function sgdtable_module:CardSucExit_Cast()
    ModuleCache.ModuleManager.destroy_package("sgd")
    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
end









-- 房间准备
function sgdtable_module:ReadyRequest(eventData)
    local authInfo = {}
    authInfo.teahouseid = 0
    authInfo.username = Const.Username
    authInfo.access_token = Const.Access_Token
    authInfo.clientip = Const.ClientIp

    local Location = ModuleCache.GPSManager.GetLocation(self.modelData.userInfo.showLocation)
    authInfo.latitude = Location.Latitude
    authInfo.longitude = Location.Longitude
    authInfo.address = Location.Address

    authInfo.clientversion = Const.Version

    CardMessageManager.AuthInfo_Request(authInfo)
end

-- 房间消息
function sgdtable_module:OnRoomInfo_CallBack(eventData)
    self.view:RefreshRoomInfo(eventData)
end

-- 按键显示
function sgdtable_module:OnShowButtons(eventData)
    self.view:RefreshShowButtons(eventData)
end

-- 位置
function sgdtable_module:OnPositionCode(eventData)
    self.myPCode = eventData.pcode
    self.view.myPCode = eventData.pcode
    local playerCount = #self.view.playerList
    local pcodeOfPlayer = eventData.pcode
    for i = 1, playerCount do
        self.view.playerList[i].pcode = pcodeOfPlayer % playerCount
        pcodeOfPlayer = pcodeOfPlayer + 1
    end
end

-- 玩家信息
function sgdtable_module:OnCardPositionStatusList_Cast(eventData)
    self.players = eventData
    for i = 1, #eventData do
        self.view:RefreshPlayer(eventData[i])
    end
end

-- 玩家状态
function sgdtable_module:OnPlayerStatus(data)
    if self.myPCode == data.pc then
        self.view.mystatusdata=data
        self.view:ShowReadyButton(not data.rd)
        self.view:ShowLookObjRoot(data.watchstatus, data.isNeedSitDown)
        if data.watchstatus then
            if PB_Message_Manager.NeedSitDown then
                self:WatchSitdown_Event()
                PB_Message_Manager.NeedSitDown=false
            end
        end
    end

    self.view:RefreshPlayerCardStatus(data)
end

-- 发牌
function sgdtable_module:OnSendCard(data)
    self.view:RefreshSendCard(data)
end

-- 准备
function sgdtable_module:ReadyGame()
    local CardReady = {}
    CardReady.status = true
    CardMessageManager.CardReady_Request(CardReady)
end

--观战玩家坐下
function sgdtable_module:WatchSitdown_Event()
    local WatchSitdown = {}
    CardMessageManager.WatchSitDown_Request(WatchSitdown)
end







function sgdtable_module:OnClickAddChipBtns(AddChipBtn)
    local AddChips = {}
    AddChips.cc = AddChipBtn.cc
    AddChips.pcode = self.myPCode
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(SGD_Static_Data.Message_ID_REQUEST.CMS_REQUEST_AddChips,
            json.encode(self:GetBaseMsg(AddChips)))
    end
end

function sgdtable_module:GetBaseMsg(msg)
    msg.sm = 0
    msg.nic = false
    return msg
end

function sgdtable_module:CardPlayAnimation_Cast(data)
end




function sgdtable_module:Countdown_Cast(eventData)
    self.view:RefreshCountdown(eventData)
end





--function sgdtable_module:ShuangKouBriefSummary_Cast(eventData)
--    self.view:RefreshShuangKouBriefSummary(eventData)
--end

function sgdtable_module:CMD_CAST_ZJHRoundEnd_Cast(eventData)
    self.view:CMD_CAST_ZJHRoundEnd_Cast(eventData)
end

function sgdtable_module:Finish_Cast(eventData)
    --[[ self:BeforeExit_Cast()
	if eventData.msg ~= "" then
		ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(eventData.msg, nil, nil, nil, "确 定")
	end
]]
end

function sgdtable_module:RefreshCardTotalSummary(eventData)
    local msg = {}
    msg.roomInfo = self.view.mRoomInfo
    msg.TotalSummary = eventData
    msg.OnExit = function()
        self:BeforeExit_Cast()
        self:CardSucExit_Cast()
    end
    ModuleCache.ModuleManager.show_module("public", "totalsummary", msg)
end


function sgdtable_module:on_click(obj, arg)
    if obj == self.view.voicebtn.gameObject then
        --语音按钮不播声音
    else
        ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    end
    local _cmd = obj.name
    -- HelpFun.LogMain("sgdtable_module _cmd:" .. _cmd)
    if obj == self.view.closeBtn then
        self:ExitGameBT_Event()
    elseif obj == self.view.readyButon then
        self:ReadyGame()
    elseif obj == self.view.ShowSettingWndBtn then
        -- self.view:ShowSettingWnd()
        ModuleCache.ModuleManager.show_module("public", "roomsetting")
    elseif obj == self.view.HideSettingWndBtn or obj == self.view.ConfirmSettingWndBtn then
        self.view:HideSettingWnd()
    elseif obj == self.view.ClosePKWndBtn then
        self.view:ClosePKWnd()
    elseif _cmd == "headimg" then
        self.view:ShowPlayerInfo(obj)
    elseif obj.transform.parent and obj.transform.parent.gameObject.name == 'infoPannel' then

        for i = 1, #self.view.playerList do
            if self.view.playerList[i].root.transform.parent.gameObject.name==obj.name then
                ModuleCache.ComponentUtil.SafeSetActive(self.view.playerList[i].playerInfoBg, false)
            end

        end

    elseif obj == self.view.bqBtn then
        ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, true)
    elseif obj == self.view.bqPanel then
        ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
    elseif obj.transform.parent and obj.transform.parent.gameObject == self.view.bqParent then ---发送表情
        if self.bqDelta < self.bqTime then
            local lTime = self.bqTime - self.bqDelta
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~  请' .. math.ceil(lTime) .. '秒后再发!')
            return
        end
        local noice = {}
        noice.pcode = self.myPCode;
        noice.eid = obj.name
        CardMessageManager.CardExpressNoice_Request(noice)
        self.bqDelta = 0
    elseif obj.transform.parent and obj.transform.parent.gameObject == self.view.yyParent then ---发送快捷文字
        if self.bqDelta < self.bqTime then
            local lTime = self.bqTime - self.bqDelta
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~  请' .. math.ceil(lTime) .. '秒后再发!')
            return
        end
        local noice = {}
        noice.pcode = self.myPCode;
        noice.noiceid = obj.name
        CardMessageManager.CardNoice_Request(noice)
        self.bqDelta = 0
    elseif obj == self.view.showtableinfobtn then
        self.view:ShowTableInfo()
    elseif obj == self.view.closetableinfobtn then
        self.view:CloseTableInfo()
    elseif obj == self.view.settingButon then
        ModuleCache.ModuleManager.show_module("public", "roomsetting")

    elseif obj == self.view.startBtn then
        self:StartGame()
    elseif obj == self.view.addchipbtn then
        self.view:Showaddchipwnd(true)
    elseif obj == self.view.closeaddchipbtn then
        self.view:Showaddchipwnd(false)
    elseif obj == self.view.addchipquedingbtn then
        self.view:OnClickAddChipBtns()
    elseif obj==self.view.xiazhuBtn then
        self.view:OnClickXiazhu()
    elseif obj==self.view.tanpaibtn then
        self.view:OnClickTanpai()
    elseif obj == self.view.sitdownbtn.gameObject then
        self:WatchSitdown_Event()

    end
end

local isPress = false
local presspos
local nowpresspos
local isDrag = false
local pressobj

function sgdtable_module:on_press(obj, arg)

    if obj==nil then
        return 
    end

    local _cmd = obj.name
    isPress = true
    presspos = UnityEngine.Input.mousePosition
    nowpresspos = presspos
    pressobj = obj

    if obj == self.view.voicebtn.gameObject then
        VoiceManager.StartRecord(self.modelData.userInfo.id, self.myPCode)
    end




end

function sgdtable_module:on_press_up(obj, arg)

    if obj==nil then
    return 
    end

    local _cmd = obj.name
    isPress = false
    self:onEndDrag(obj, arg)
    if obj == self.view.voicebtn.gameObject then
        VoiceManager.StopRecord(true)
    end

end

function sgdtable_module:onBeginDrag(obj, arg)
    isDrag = true
end

function sgdtable_module:onEndDrag(obj, arg)
    isDrag = false
end

function sgdtable_module:onDrag(obj, arg)
    --self.view:onDragCard(UnityEngine.Input.mousePosition - presspos)
end

function sgdtable_module:on_update(obj, arg)
    self.view:on_update(obj, arg)
    if isPress then
        if nowpresspos ~= UnityEngine.Input.mousePosition then
            if not isDrag then
                self:onBeginDrag(pressobj, arg)
            else
                self:onDrag(pressobj, arg)
            end
            nowpresspos = UnityEngine.Input.mousePosition
        end
    end
    self.bqDelta = self.bqDelta + Time.deltaTime
    if self.bqDelta > self.bqTime then
        self.bqDelta = self.bqTime
    end
    VoiceManager.on_update()
end

-- 退出房间请求
function sgdtable_module:ExitGameBT_Event()

    if self.view.mRoomInfo and self.view.mRoomInfo.rdn > 0 and self.view.mRoomInfo.rt == 1 and self.myPCode and
        self.myPCode >= 0 then -- 申请解散
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(
            "是否确定申请解散房间？", function()
                local CardExitApply = {}
                CardExitApply.status = false
                CardMessageManager.CardExitApply_Request(CardExitApply)
            end, nil)
    else
        local BeforeExit = {}
        BeforeExit.exittype = 0
        CardMessageManager.BeforeExit_Request(BeforeExit)
    end
end

-- 解散房间确认
function sgdtable_module:ExitComfirm_Cast(data)
    CardMessageManager.needCancelDissoveRoom = true
    ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(data.msg, function()
        CardMessageManager.needCancelDissoveRoom = false
        self:ExitConfigResult(true)
    end, function()
        CardMessageManager.needCancelDissoveRoom = false
        self:ExitConfigResult(false)
    end)
end

-- 回答解决房间
function sgdtable_module:ExitConfigResult(b)
    local msg = {}
    msg.status = b
    CardMessageManager.ExitConfigResult_Request(msg)
end

-- 解散房间结果
function sgdtable_module:ExitResult_Cast(data)
    ModuleCache.ModuleManager.show_module("public", "dissolveroom", data)
end

-- 开始按钮
function sgdtable_module:StartGame()
    local CardReady = {}
    CardReady.status = true
    CardReady.start = true
    CardMessageManager.CardReady_Request(CardReady)
end




-- 删除
function sgdtable_module:on_destroy()


    CardMessageManager.BeforeExit = nil

    CardMessageManager.LISTENREADYCallBack = nil

    CardMessageManager.RoomInfoCallBack = nil

    CardMessageManager.ShowButtons = nil

    CardMessageManager.PositionCode = nil

    CardMessageManager.CardPositionStatusList = nil

    CardMessageManager.PlayerStatus = nil
    CardMessageManager.SendCard = nil

    CardMessageManager.PointsRemain = nil

    CardMessageManager.RoundFinish = nil
    CardMessageManager.Finish = nil

    CardMessageManager.CardTotalSummary =nil

    CardMessageManager.ExpressNoiceCallBack = nil

    CardMessageManager.NoiceCallBack = nil

    CardMessageManager.ExitComfirm = nil
    CardMessageManager.ExitResult = nil
    VoiceManager.ReSet()

end


function sgdtable_module:on_app_focus( state )
    print("sgdtable_module:on_app_focus state="..tostring(state))
    if not state then
        --如果在录音就退出
        VoiceManager.StopRecord(true)
    end
end





return sgdtable_module 