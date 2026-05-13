local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local stringutil = require("util.string_util")

---@class goldflower_table_module:ModuleBase
---@field model goldflower_table_model
---@field view goldflower_table_view
local goldflower_table_module = class("goldflower_table_module", ModuleBase)
-- local dialogmodule = ModuleCache.ModuleManager.show_public_module_alertdialog()
-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local goldflower_Static_Data = require("package.goldflower.model.goldflower_static_data")
local HelpFun = HelpFun

local json = require("cjson")

local VoiceManager= require("manager.voice_manager")()





function goldflower_table_module:initialize(...)
    -- 开始初始化
    ModuleBase.initialize(self, "goldflower_table_view", "goldflower_table_model", ...)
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

function goldflower_table_module:on_show(data)
    self.view:on_view_show()
    ModuleCache.SoundManager.play_music("goldflower", "goldflower/sound/bj.bytes", "bj", true)

end

-- 模块初始化完成回调，包含了view，Model初始化完成
function goldflower_table_module:on_module_inited()
end

-- 绑定module层的交互事件
function goldflower_table_module:on_module_event_bind()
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
function goldflower_table_module:on_model_event_bind()
    self:subscibe_model_event("Event_BankerPlayer_Cast", function(eventHead, eventData) -- 庄家位置
        self:BankerPlayer_Cast(eventData)
    end)

    self:subscibe_model_event("Event_ChipInfo_Cast", function(eventHead, eventData)
        self:ChipInfo_Cast(eventData)
    end)

    self:subscibe_model_event("Event_ZJHCardsStatusList_Cast", function(eventHead, eventData)
        self:ZJHCardsStatusList_Cast(eventData)
    end)

    self:subscibe_model_event("Event_ActionReply_Cast", function(eventHead, eventData)
        self:ActionReply_Cast(eventData)
    end)

    self:subscibe_model_event("Event_CardOperation_Cast", function(eventHead, eventData)
        self:CardOperation_Cast(eventData)
    end)

    self:subscibe_model_event("Event_CardPlayAnimation_Cast", function(eventHead, eventData)
        self:CardPlayAnimation_Cast(eventData)
    end)

    self:subscibe_model_event("Event_Chips_Cast", function(eventHead, eventData)
        self:Chips_Cast(eventData)
    end)

    self:subscibe_model_event("Event_ComparePlayers_Cast", function(eventHead, eventData)
        self:ComparePlayers_Cast(eventData)
    end)

    self:subscibe_model_event("Event_Countdown_Cast", function(eventHead, eventData)
        self:Countdown_Cast(eventData)
    end)

    self:subscibe_model_event("Event_HandlingPlayer_Cast", function(eventHead, eventData)
        self:HandlingPlayer_Cast(eventData)
    end)

    self:subscibe_model_event("Event_CompareResult_Cast", function(eventHead, eventData)
        self:CompareResult_Cast(eventData)
    end)

    self:subscibe_model_event("Event_ZJHResult_Cast", function(eventHead, eventData)
        self:ZJHResult_Cast(eventData)
    end)

    self:subscibe_model_event("Event_SenCardAnimstatus_Cast", function(eventHead, eventData)
        self:SenCardAnimstatus_Cast(eventData)
    end)

    self:subscibe_model_event("Event_ShuangKouBriefSummary_Cast", function(eventHead, eventData)
        self:ShuangKouBriefSummary_Cast(eventData)
    end)

    self:subscibe_model_event("CMD_CAST_ZJHRoundEnd", function(eventHead, eventData)
        self:CMD_CAST_ZJHRoundEnd_Cast(eventData)
    end)

end

-- 退出房间
function goldflower_table_module:BeforeExit_Cast(eventData)
    CardMessageManager.ExitRoom()
end



--退出房间
function goldflower_table_module:CardSucExit_Cast()
    ModuleCache.ModuleManager.destroy_package("goldflower")
    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
end









-- 房间准备
function goldflower_table_module:ReadyRequest(eventData)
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
function goldflower_table_module:OnRoomInfo_CallBack(eventData)
    self.view:RefreshRoomInfo(eventData)
end

-- 按键显示
function goldflower_table_module:OnShowButtons(eventData)
    self.view:RefreshShowButtons(eventData)
end

-- 位置
function goldflower_table_module:OnPositionCode(eventData)
    self.myPCode = eventData.pcode
    self.view.myPCode = eventData.pcode
    local playerCount = #self.view.playerList
    local pcodeOfPlayer = eventData.pcode
    for i = 1, playerCount do
        self.view.playerList[i].pcode = pcodeOfPlayer % playerCount
        pcodeOfPlayer = pcodeOfPlayer + 1
    end
    playerCount = #self.view.pkplayerList
    pcodeOfPlayer = eventData.pcode
    for i = 1, playerCount do
        self.view.pkplayerList[i].pcode = pcodeOfPlayer % playerCount
        pcodeOfPlayer = pcodeOfPlayer + 1
    end
end

-- 玩家信息
function goldflower_table_module:OnCardPositionStatusList_Cast(eventData)
    self.players = eventData
    for i = 1, #eventData do
        self.view:RefreshPlayer(eventData[i])
    end
end

-- 玩家状态
function goldflower_table_module:OnPlayerStatus(data)
    if self.myPCode == data.pc then
        self.view:ShowReadyButton(not data.rd)
    end

    self.view:RefreshPlayerCardStatus(data)
end

-- 发牌
function goldflower_table_module:OnSendCard(data)
    self.view:RefreshSendCard(data)
end

-- 准备
function goldflower_table_module:ReadyGame()
    local CardReady = {}
    CardReady.status = true
    CardMessageManager.CardReady_Request(CardReady)
end

-- 庄家位置
function goldflower_table_module:BankerPlayer_Cast(data)
    self.view:ShowBankerPos(data)
end

function goldflower_table_module:ChipInfo_Cast(data)
    self.view:RefreshChipInfo(data)
end

function goldflower_table_module:ZJHCardsStatusList_Cast(data)
    for i = 1, #data.items do
        self.view:RefreshZJHCardsStatus(data.items[i])
    end
end

function goldflower_table_module:ActionReply_Cast(data)
    self.view:RefreshActionReply(data)
end

function goldflower_table_module:CardOperation_Cast(data)
    self.view:RefreshCardOperation(data)
end

function goldflower_table_module:OnClickAddChipBtns(AddChipBtn)
    local AddChips = {}
    AddChips.cc = AddChipBtn.cc
    AddChips.pcode = self.myPCode
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID_REQUEST.CMS_REQUEST_AddChips,
            json.encode(self:GetBaseMsg(AddChips)))
    end
end

function goldflower_table_module:GetBaseMsg(msg)
    msg.sm = 0
    msg.nic = false
    return msg
end

function goldflower_table_module:CardPlayAnimation_Cast(data)
end

function goldflower_table_module:Chips_Cast(data)
    self.view:RefreshChips(data)
end

function goldflower_table_module:ComparePlayers_Cast(data)
    self.view:RefreshComparePlayers(data)
end

function goldflower_table_module:Countdown_Cast(eventData)
    self.view:RefreshCountdown(eventData)
end

function goldflower_table_module:HandlingPlayer_Cast(eventData)
    self.view:RefreshHandlingPlayer(eventData)
end

function goldflower_table_module:CompareResult_Cast(eventData)
    self.view:RefreshCompareResult(eventData)
end

function goldflower_table_module:ZJHResult_Cast(eventData)
    self.view:RefreshZJHResult(eventData)
end

function goldflower_table_module:SenCardAnimstatus_Cast(eventData)
    self.view:RefreshSenCardAnimstatus(eventData)
end

function goldflower_table_module:ShuangKouBriefSummary_Cast(eventData)
    self.view:RefreshShuangKouBriefSummary(eventData)
end

function goldflower_table_module:CMD_CAST_ZJHRoundEnd_Cast(eventData)
    self.view:CMD_CAST_ZJHRoundEnd_Cast(eventData)
end

function goldflower_table_module:Finish_Cast(eventData)
    --[[ self:BeforeExit_Cast()
	if eventData.msg ~= "" then
		ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(eventData.msg, nil, nil, nil, "确 定")
	end
]]
end

function goldflower_table_module:RefreshCardTotalSummary(eventData)
    local msg = {}
    msg.roomInfo = self.view.mRoomInfo
    msg.TotalSummary = eventData
    msg.OnExit = function()
        self:BeforeExit_Cast()
        self:CardSucExit_Cast()
    end
    ModuleCache.ModuleManager.show_module("public", "totalsummary", msg)
end

-- 看牌
function goldflower_table_module:OnClickCheck()
    self.view:DisableOptButton()
    local ReplyOperation = {}
    ReplyOperation.param = "look"
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID_REQUEST.CMS_REQUEST_ReplyOperation,
            json.encode(self:GetBaseMsg(ReplyOperation)))
    end
end

-- 弃牌
function goldflower_table_module:OnClickGiveup()
    self.view:DisableOptButton()
    local ReplyOperation = {}
    ReplyOperation.param = "throw"
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID_REQUEST.CMS_REQUEST_ReplyOperation,
            json.encode(self:GetBaseMsg(ReplyOperation)))
    end
end

-- 比牌
function goldflower_table_module:OnClickPK()
    local ReplyOperation = {}
    ReplyOperation.param = "compare"
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID_REQUEST.CMS_REQUEST_ReplyOperation,
            json.encode(self:GetBaseMsg(ReplyOperation)))
    end
end

-- 跟注
function goldflower_table_module:OnClickFollow()
    self.view:DisableOptButton()
    local ReplyOperation = {}
    ReplyOperation.param = "follow"
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID_REQUEST.CMS_REQUEST_ReplyOperation,
            json.encode(self:GetBaseMsg(ReplyOperation)))
    end
end

-- 压满
function goldflower_table_module:OnClickAllin()
    local ReplyOperation = {}
    ReplyOperation.param = "all"
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID_REQUEST.CMS_REQUEST_ReplyOperation,
            json.encode(self:GetBaseMsg(ReplyOperation)))
    end
end

function goldflower_table_module:on_click(obj, arg)
    if obj == self.view.voicebtn.gameObject then
        --语音按钮不播声音
    else
        ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    end
    local _cmd = obj.name
    -- HelpFun.LogMain("goldflower_table_module _cmd:" .. _cmd)
    if obj == self.view.closeBtn then
        self:ExitGameBT_Event()
    elseif obj == self.view.readyButon then
        self:ReadyGame()
    elseif obj == self.view.BtnCheck.gameObject then
        self:OnClickCheck()
    elseif obj == self.view.BtnGiveup.gameObject then
        self:OnClickGiveup()
    elseif obj == self.view.BtnPK.gameObject then
        self:OnClickPK()
    elseif obj == self.view.BtnFollow.gameObject then
        self:OnClickFollow()
    elseif obj == self.view.BtnAllChip.gameObject then
        self:OnClickAllin()
    elseif obj == self.view.ShowSettingWndBtn then
        -- self.view:ShowSettingWnd()
        ModuleCache.ModuleManager.show_module("public", "roomsetting")
    elseif obj == self.view.HideSettingWndBtn or obj == self.view.ConfirmSettingWndBtn then
        self.view:HideSettingWnd()
    elseif obj == self.view.ClosePKWndBtn then
        self.view:ClosePKWnd()
    elseif _cmd == "Playerani" then
        self.view:ChoosePKPlayers(obj)
    elseif _cmd == "headimg" then
        self.view:ShowPlayerInfo(obj)
    elseif obj.transform.parent and obj.transform.parent.gameObject.name == 'infoPannel' then

        for i = 1, #self.view.playerList do
            if string.find(self.view.playerList[i].root.name, obj.name) then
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
    end
end

local isPress = false
local presspos
local nowpresspos
local isDrag = false
local pressobj

function goldflower_table_module:on_press(obj, arg)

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

function goldflower_table_module:on_press_up(obj, arg)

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

function goldflower_table_module:onBeginDrag(obj, arg)
    isDrag = true
    for i = 1, #self.view.ShufflingCard.SFCards do
        if self.view.ShufflingCard.SFCards[i].gameObject == obj then
            self.view:onBeginDragCard(self.view.ShufflingCard.SFCards[i])
        end
    end
end

function goldflower_table_module:onEndDrag(obj, arg)
    isDrag = false
    self.view:onEndDrag(obj, arg)
end

function goldflower_table_module:onDrag(obj, arg)
    self.view:onDragCard(UnityEngine.Input.mousePosition - presspos)
end

function goldflower_table_module:on_update(obj, arg)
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
function goldflower_table_module:ExitGameBT_Event()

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
function goldflower_table_module:ExitComfirm_Cast(data)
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
function goldflower_table_module:ExitConfigResult(b)
    local msg = {}
    msg.status = b
    CardMessageManager.ExitConfigResult_Request(msg)
end

-- 解散房间结果
function goldflower_table_module:ExitResult_Cast(data)
    ModuleCache.ModuleManager.show_module("public", "dissolveroom", data)
end

-- 开始按钮
function goldflower_table_module:StartGame()
    local CardReady = {}
    CardReady.status = true
    CardReady.start = true
    CardMessageManager.CardReady_Request(CardReady)
end




-- 删除
function goldflower_table_module:on_destroy()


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


function goldflower_table_module:on_app_focus( state )
    print("goldflower_table_module:on_app_focus state="..tostring(state))
    if not state then
        --如果在录音就退出
        VoiceManager.StopRecord(true)
    end
end


return goldflower_table_module
