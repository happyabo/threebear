local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')
local stringutil = require('util.string_util')
local gameutil = require('util.game_util')

---@class mpqz_table_module:ModuleBase
---@field model mpqz_table_model
---@field view mpqz_table_view
local mpqz_table_module = require('lib.middleclass')('mpqz_table_module', ModuleBase)
-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun
local CardMessageManager = require("manager.cardmessage_manager")
local douniu_static_data = require('package.mpqz.model.mpqz_static_data')
local douniu_playerconf = require('package.mpqz.model.mpqz_playerconf')
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local json = require("cjson")
local unpack = table.unpack or unpack
local CSmartTimer = ModuleCache.SmartTimer.instance
local GetComponent = ModuleCache.ComponentManager.GetComponent
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
require('package.mpqz.model.mpqz_netjsonconf')
require('package.mpqz.model.mpqz_funceve_system')
local GameSDKInterface = ModuleCache.GameSDKInterface

local VoiceManager = require("manager.voice_manager")()

function mpqz_table_module:initialize(...)
    self.time_event_list = {}
    ModuleCache.SoundManager.play_music("mpqz", "mpqz/sound/bg.bytes", "bg", true)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'mpqz_table_view', 'mpqz_table_model', ...)

    self.douniu_gamecontroller = self.view.douniu_gamecontroller
    -- HelpFun.LogMain("set self.douniu_gamecontroller")
    self.douniu_gamecontroller:Start(self)
    self.bqTime = 5 -- 发送表情的时间限制
    self.bqDelta = self.bqTime

    self.voiceNum = 0
    self.UploadingVoice = false
    self.DownloadingVoice = false
    self.PlayingVoice = false
    self.getvoiceList = {}
    self.playvoiceList = {}
    self.lastUpdateTime = 0
    self.lastUpdateBeatTime = 0
    self.watchstatus = false
    self.isrecording = false
    self.presstimeid = -1 -- 录音的 定时器ID

    VoiceManager.Init()
    VoiceManager.OnStartRecord = function()
        self.view.voicePannel:SetActive(true)
    end

    VoiceManager.OnStopRecord = function(isRecording)
        self.view.voicePannel:SetActive(false)
        if isRecording then
            -- 结束播放释放按钮声音
            ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
        end
    end

    VoiceManager.OnStartPlayingVoice = function(data)
        self.view:Playvoice(data)
    end

    VoiceManager.OnEndPlayingVoice = function(data)
        self.view:Onvoicestop(data)
    end

end

function mpqz_table_module:on_show(data)
    self.view:ShowPanel(data)
    local leagueModule = ModuleCache.ModuleManager.get_module("public", "leaguemain")
    if leagueModule ~= nil then
        leagueModule:hide()
    end
    local hallModule = ModuleCache.ModuleManager.get_module("public", "hall")
    if hallModule ~= nil then
        hallModule:hide()
    end
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function mpqz_table_module:on_module_inited()

end

-- 绑定module层的交互事件
function mpqz_table_module:on_module_event_bind()
    CardMessageManager.LISTENREADYCallBack = function()
        self:ReadyRequest()
    end
    CardMessageManager.RoomInfoCallBack = function(data)
        local csharpdt = gameutil.Change2CSharpData(Room_Request_Data.Message_ID.CMS_CAST_RoomInfo, data,
                             MPQZ_NetJsonConf)
        self.roomInfo = csharpdt
        self.douniu_gamecontroller:SetRoomNum(csharpdt)
        self.douniu_gamecontroller:ResetPlayer(data)
        self.myroomInfo = data
        self.view.DNGameState.myroomInfo = data
        if self.modelData.leagueManger then
            self.modelData.leagueManger:SetLeagueIDAndGame(self.roomInfo.leagueid, Const.gameType)
		end
		

        self.view:OnGetroominfo(data)

    end
    CardMessageManager.PositionCode = function(data)
        self.myPCode = data.pcode
        self.view.myPCode = data.pcode
        self.douniu_gamecontroller:PositionCode(data)
    end
    CardMessageManager.Countdown = function(data)
        local csharpdt = gameutil.Change2CSharpData(Room_Request_Data.Message_ID.CMS_CAST_Countdown, data,
                             MPQZ_NetJsonConf)
        self.douniu_gamecontroller:Countdown_Cast(csharpdt)
    end
    CardMessageManager.CardPositionStatusList = function(data)
        print("douniu CardMessageManager.CardPositionStatusList")
        local csharpdt = gameutil.Change2CSharpData(Room_Request_Data.Message_ID.CMS_CAST_CardPositionStatusList, data,
                             MPQZ_NetJsonConf)
        self.douniu_gamecontroller:OnPlayerState_Cast(csharpdt)
    end
    CardMessageManager.PlayerStatus = function(data)
        local csharpdt = gameutil.Change2CSharpData(Room_Request_Data.Message_ID.CMS_CAST_PlayerStatus, data,
                             MPQZ_NetJsonConf)

        if self.myPCode == data.pc then
            ModuleCache.ComponentUtil.SafeSetActive(self.view.LookBtnRoot, data.watchstatus)
            if not data.watchstatus then -- 已经坐下 等待下一局
                self.view.WaitToNext:SetActive(data.isNeedSitDown)
            end
            self.watchstatus = data.watchstatus
        end

        self.douniu_gamecontroller:OnPlayerStatus_Cast(csharpdt)
    end
    CardMessageManager.ShowButtons = function(data)
        local csharpdt = gameutil.Change2CSharpData(Room_Request_Data.Message_ID.CMS_CAST_ShowButtons, data,
                             MPQZ_NetJsonConf)
        self.douniu_gamecontroller:ShowButtons_Cast(csharpdt)
    end
    CardMessageManager.BeforeExit = function(data)
        local csharpdt = gameutil.Change2CSharpData(Room_Request_Data.Message_ID.CMS_COMMON_BeforeExit, data,
                             MPQZ_NetJsonConf)
        self.douniu_gamecontroller:BeforeExit_Cast(csharpdt)
    end
    CardMessageManager.PointsChange = function(data)
        local csharpdt = gameutil.Change2CSharpData(Room_Request_Data.Message_ID.CMS_CAST_PointsChange, data,
                             MPQZ_NetJsonConf)
        self.douniu_gamecontroller:PointsChange_Cast(csharpdt,self.myroomInfo.leagueinfo.sgi)
    end

    CardMessageManager.ExitResult = function(data) ---解散结果广播
        self:DissolverRoom_Cast(data)
    end

    CardMessageManager.CardSucExit = function()
        -- 退出房间
        self:CardSucExit_Cast()
    end

    CardMessageManager.SendCard = function(data)
        local csharpdt = gameutil.Change2CSharpData(Room_Request_Data.Message_ID.CMS_CAST_SendCard, data,
                             MPQZ_NetJsonConf)
        self.douniu_gamecontroller:SendCard_Cast(csharpdt)
    end
    CardMessageManager.PointsRemain = function(data)
        if data.items == nil then
            data.items = {}
        end
        self.douniu_gamecontroller:PointsRemain_Cast(data)
    end
    CardMessageManager.Finish = function(data)
        self.douniu_gamecontroller:Finish_Cast(data)
    end

    CardMessageManager.CardTotalSummary = function(data)
        self:RefreshCardTotalSummary(data)
    end

    CardMessageManager.ExpressNoiceCallBack = function(data)
        ----HelpFun.LogMain('表情通知——————————————————————')
        ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
        self.douniu_gamecontroller:ShowPlayerBq(data.pcode, tonumber(data.eid))
    end

    CardMessageManager.NoiceCallBack = function(data)
        ----HelpFun.LogMain('快捷语通知——————————————————————')
        ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
        self.douniu_gamecontroller:ShowPlayerSaid(data.pcode, tonumber(data.noiceid))
    end

    CardMessageManager.ExitComfirm = function(data) ---解散房间确认

        self:ExitComfirm_Cast(data)
    end

    EventSystem.AddEventListener(douniu_static_data.Message_ID.DouNiuStartround, function(data)
        local Startround = json.decode(data)
        self.view:OnGetStartround(Startround)
    end)

    EventSystem.AddEventListener(douniu_static_data.Message_ID.DouNiuDifen, function(data)
        local DouNiuDifen = json.decode(data)
        self.view:OnGetDouNiuDifen(DouNiuDifen)
	end)
	

	EventSystem.AddEventListener(douniu_static_data.Message_ID.DouNiuJiesuan, function(data)
        local DouNiuJiesuan = json.decode(data)
        self.view:OnGetDouNiuJiesuan(DouNiuJiesuan)
    end)

end

function mpqz_table_module:RefreshCardTotalSummary(eventData)

    local msg = {}
    msg.roomInfo = self.myroomInfo
    msg.TotalSummary = eventData
    msg.OnExit = function()
        CardMessageManager.ExitRoom()
        ModuleCache.ModuleManager.destroy_package("mpqz")

        self.douniu_gamecontroller:RemoveEvent()

        -- ModuleCache.ModuleManager.show_module_only("public", "hall")
        ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
    end
    ModuleCache.ModuleManager.show_module("public", "totalsummary", msg)
end

function mpqz_table_module:ReadyRequest(...)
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

-- 刷新桌子上的牌
function mpqz_table_module:CardsStatusList_Cast(selfmodule, data)
    for i = 1, #data.items do
        if data.items[i].nr == nil or data.items[i].nr == "" or type(data.items[i].nr) == "userdata" then
            -- self.view:ClearDesk()
            return
        end
        -- self.view:OnLineShowPlayerCards(data.items[i])
    end
end

function mpqz_table_module:Event_NORMAL(eventHead, eventData)
    -- 格式  {name="",uniquetag="",param={}}
    -- --HelpFun.LogMain("NORMAL eventHead:".. tostring(eventHead))
    -- --HelpFun.LogMain("NORMAL:".. stringutil.table2string(eventData))
    if self[eventData.name] ~= nil then
        local rs = self[eventData.name](self, unpack(eventData.param))
        if eventData.name == "subscibe_time_event_on" then
            -- --HelpFun.LogMain("subscibe_time_event_on:"..stringutil.table2string(eventData)..",timedata=".. tostring(rs.id))
            local uniquetag = eventData.uniquetag
            if uniquetag ~= nil then
                self.time_event_list[uniquetag] = rs
            end
        end
    else
        -- HelpFun.LogMain("mpqz_table_module:on_model_event_bind notfound eventData.name:"..tostring(eventData.name))
    end
end

function mpqz_table_module:Event_COROUTINE(eventHead, eventData)
    -- eventData格式  function  或者 gamecontrol的函数名称
    if type(eventData) == "function" then
        self:start_unity_coroutine(eventData)
    else
        if self.douniu_gamecontroller[eventData] ~= nil then
            self:start_unity_coroutine(self.douniu_gamecontroller[eventData])
        else
            -- HelpFun.LogMain("mpqz_table_module:on_model_event_bind notfound eventData:"..tostring(eventData))
        end
    end
end

-- 绑定Model层事件，模块内交互
function mpqz_table_module:on_model_event_bind()
    local funevent = douniu_static_data.Event
    for k, v in pairs(funevent) do
        local funname = v.funname
        self:subscibe_model_event(funname, function(eventHead, eventData)
            mpqz_table_module[funname](self, eventHead, eventData)
        end)
    end
end

function mpqz_table_module:KillTimeEvent(uniquetag)
    -- --HelpFun.LogMain("KillTimeEvent:".. uniquetag)
    local timedata = self.time_event_list[uniquetag]
    -- if timedata ~= nil then
    -- 	--HelpFun.LogMain("KillTimeEvent:"..uniquetag..",timedata=".. tostring(timedata.id))
    -- end
    if timedata ~= nil and timedata.id ~= nil then
        CSmartTimer:Kill(timedata.id)
    end
end

function mpqz_table_module:on_click(obj, arg)
    if obj == self.view.voicebtn.gameObject then
        -- 语音按钮不播声音
    else
        ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    end
    local _cmd = obj.name
    -- print("mpqz_table_module _cmd:".._cmd)
    -- if _cmd == "avatar" then
    -- 	self:ShowPlayerInfo(obj)
    -- else
    if _cmd == "btn_set" then
		ModuleCache.ModuleManager.show_module("public", "roomsetting")
	elseif obj==self.view.xiazhuBtn then
        self.view:OnClickXiazhu()
    elseif _cmd == "btn_roomInfo" then
        -- self.douniu_gamecontroller.MenuObject:OpenHelpPanel()
    elseif _cmd == "btn_exit" then
        self.douniu_gamecontroller.MenuObject:ExitGame()
    elseif _cmd == "btn_ready" then
        self.douniu_gamecontroller.MenuObject:OnClickReadyEvent()
    elseif _cmd == "btn_sitDown" then
        self.douniu_gamecontroller.MenuObject:ClickSitDown()
    elseif _cmd == "btn_start" then
        self.douniu_gamecontroller.MenuObject:OnClickStart()
    elseif _cmd == "btn_cancelBanker" then
        self.douniu_gamecontroller.MenuObject:OnClickCancelBanker()
    elseif _cmd == "btn_cuo_card" then
        self.douniu_gamecontroller.MenuObject:PlayerClickCuoCardEvent()
    elseif _cmd == "btn_fan_card" then
        self.douniu_gamecontroller.MenuObject:PlayerClickShowCardEvent()
    elseif _cmd == "btn_kan_card" then
        -- 把自己的最后一张牌翻开
        if self.douniu_gamecontroller.Players ~= nil and self.douniu_gamecontroller.Players[1] ~= nil then
            self.douniu_gamecontroller.Players[1]:BtnKanCard()
        end
    elseif _cmd == "btn_tips" then
        self.douniu_gamecontroller.MenuObject:PlayerClickTipsEvent()
    elseif _cmd == "btn_show" then
        self.douniu_gamecontroller.MenuObject:PlayerClickShowCardEvent()
    elseif _cmd == "btn_buqiang" then
        self.douniu_gamecontroller.MenuObject:OnClickGrabBtn(-1)
    elseif _cmd == "btn_qiangzhuang" then
        self.douniu_gamecontroller.MenuObject:OnClickGrabBtn(0)
    elseif string.find(_cmd, "btn_xuanxiang") then
        self.douniu_gamecontroller.MenuObject:OnClickGrabBtn(_cmd)
    elseif string.find(_cmd, "btn_beishu") then
        self.douniu_gamecontroller.MenuObject:MiltiBtns(_cmd)
    elseif _cmd == "btn_msg" then
        self.douniu_gamecontroller.MenuObject:ShowInteraction(true)
    elseif _cmd == "InteractionWidget" then
        self.douniu_gamecontroller.MenuObject:ShowInteraction(false)
    elseif string.find(_cmd, "NoiceScroll") then
        self.douniu_gamecontroller.MenuObject:NoiceButtonClickEvent(_cmd)
    elseif string.find(_cmd, "expression_") then
        self.douniu_gamecontroller.MenuObject:ExpressionButtonClickEvent(_cmd)
    elseif _cmd == "BtnOK" then
        self.douniu_gamecontroller.MenuObject:OnSubmitChipSliderAdd()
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
    elseif obj == self.view.sitdownbtn.gameObject then
        self:WatchSitdown_Event()
    elseif obj.name == 'avatar' then
        local index = tonumber(obj.transform.parent.parent.parent.gameObject.name)
        ModuleCache.ComponentUtil.SafeSetActive(self.view.players[index].playerInfoBg, true)
    elseif obj.transform.parent and obj.transform.parent.gameObject.name == 'infoPannel' then
        local index = tonumber(obj.name)
        ModuleCache.ComponentUtil.SafeSetActive(self.view.players[index].playerInfoBg, false)
    end
end

function mpqz_table_module:ShowPlayerInfo(obj)
    if obj.transform.parent.name == "content" then
        local player_go = obj.transform.parent.parent.gameObject
        local name = player_go.name
        local players = self.douniu_gamecontroller.Players
        local len = #players
        for i = 1, len do
            if players[i].gameObject.name == name then
                players[i]:ShowPlayerInfo()
                break
            end
        end
    end
end

function mpqz_table_module:on_update()
    self.bqDelta = self.bqDelta + Time.deltaTime
    if self.bqDelta > self.bqTime then
        self.bqDelta = self.bqTime
    end
    local players = self.douniu_gamecontroller.Players
    local len = #players
    for i = 1, len do
        players[i].AnimationController:Update()
    end
    if #self.getvoiceList > 0 then
        self:Downloadvoice()
    end

    if #self.playvoiceList > 0 then
        self:Playvoice()
    end

    if Time.realtimeSinceStartup - self.lastUpdateTime > 5 then
        self.lastUpdateTime = Time.realtimeSinceStartup
        self.view:RefreshPowerandXinhao()
    end

    self.lastUpdateBeatTime = self.lastUpdateBeatTime + Time.deltaTime
    if self.lastUpdateBeatTime >= 1 then
        self.lastUpdateBeatTime = 0
        self.view:ShowBatteryAndTimeInfo()
    end

    VoiceManager.on_update()

end

function mpqz_table_module:pressKilled(is_on_press_up)
    self.presstimeid = -1
    self.view.voicePannel:SetActive(false)
    if not self.isrecording then
        -- 没 有录音
        return
    end

    self.isrecording = false

    -- 不是抬起事件结束的 就加提示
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
        self.UploadingVoice = true
        self.voiceNum = self.voiceNum + 1
        self.CurCardVoice = {}
        self.CurCardVoice.pcode = self.myPCode
        self.CurCardVoice.fileid = ""
        self.CurCardVoice.filepath = ""
        self.CurCardVoice.duration = size

        ModuleCache.CardVoiceMng:UploadVoice(string.format("%s_%s", self.modelData.userInfo.id, self.voiceNum))

    end
    ModuleCache.SoundManager.unpause_music()
    ModuleCache.SoundManager.set_sound_volume(ModuleCache.SoundManager.get_sound_volume())
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
end

function mpqz_table_module:on_press(obj, arg)
    self.ispress = true
    if obj == self.view.voicebtn.gameObject then
        VoiceManager.StartRecord(self.modelData.userInfo.id, self.myPCode)
    end
end

function mpqz_table_module:on_press_up(obj, arg)
    self.ispress = false
    if obj == self.view.voicebtn.gameObject then
        VoiceManager.StopRecord(true)
    end
end

-- 下载语音
function mpqz_table_module:Downloadvoice()
    if not self.DownloadingVoice then
        if #self.getvoiceList > 0 then
            local item = self.getvoiceList[1]
            self.CurDownloadVoice = item
            table.remove(self.getvoiceList, 1)
            self.DownloadingVoice = true
            ModuleCache.CardVoiceMng:DownloadVoice(item.fileid)
        end
    end
end

-- 播放语音
function mpqz_table_module:Playvoice()
    if not self.PlayingVoice then
        if #self.playvoiceList > 0 then
            local item = self.playvoiceList[1]
            table.remove(self.playvoiceList, 1)
            self.view:Playvoice(item)
            self.PlayingVoice = true
        end
    end
end

function mpqz_table_module:DissolverRoom_Cast(data) -- 解散房间结果
    ModuleCache.ModuleManager.show_module("public", "dissolveroom", data)
end

-- 退出房间
function mpqz_table_module:CardSucExit_Cast()
    ModuleCache.ModuleManager.destroy_package("mpqz")
    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
end

-- 观战玩家坐下
function mpqz_table_module:WatchSitdown_Event()
    local WatchSitdown = {}
    CardMessageManager.WatchSitDown_Request(WatchSitdown)
end

-- 解散房间确认
function mpqz_table_module:ExitComfirm_Cast(data)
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
function mpqz_table_module:ExitConfigResult(b)
    local msg = {}
    msg.status = b
    CardMessageManager.ExitConfigResult_Request(msg)
end

function mpqz_table_module:on_destroy()
    --local douniu_static_data = require("package.mpqz.model.mpqz_static_data")
    local cast = douniu_static_data.Message_ID.CAST
    for k, v in pairs(cast) do
        local id = v.id
        EventSystem.RemoveEventListener(id)
    end

    EventSystem.RemoveEventListener(douniu_static_data.Message_ID.DouNiuStartround)

    EventSystem.RemoveEventListener(douniu_static_data.Message_ID.DouNiuDifen)
	
	EventSystem.RemoveEventListener(douniu_static_data.Message_ID.DouNiuJiesuan)



    VoiceManager.ReSet()

end

function mpqz_table_module:on_app_focus(state)
    print("mpqz_table_module:on_app_focus state=" .. tostring(state))
    if not state then
        -- 如果在录音就退出
        VoiceManager.StopRecord(true)
    end
end

return mpqz_table_module
