
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')

-- ==========================================================================

---@class bull_table_view
local bull_table_view = Class('bull_table_view', View)
local stringutil = require('util.string_util')
local ModuleCache = ModuleCache
local Manager = require("manager.function_manager")
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local dn_createroomAtlasPaht = "douniu/module/createroom/dn_createroom.atlas"
local GetComponent = ModuleCache.ComponentManager.GetComponent
local bull_static_data = require('package.bullfight.model.bull_static_data')
local GameSDKInterface = ModuleCache.GameSDKInterface    
local publicAtlasPath = "public/module/public/public_public.atlas"


function bull_table_view:initialize(...)
    -- 初始View
    View.initialize(self, "bullfight/module/table/dgn_table.prefab", "DGN_Table", 1)
    
    self.PlayerRoot = self.CachedComponents["PlayerRoot"]
    self.PlayerCopy = self.CachedComponents["PlayerCopy"]
    self.wuxinhao = self.CachedComponents["wuxinhao"]

    self:init()

    self.douniu_gamecontroller = require("package.bullfight.model.bull_gamecontroller"):new(self.root)
    self.players = {}
    for i=1,bull_static_data.MAX_PLAYERNUM do
        local player = require("package.bullfight.model.bull_player")
        self.players[i] = player:new(self._playersobj[i], self.douniu_gamecontroller,i,self.infopanel)
    end

    self.tipflow = require("package.public.model.tipflow.tipflow")()
    self.tipflow:Init( self._textGrouparr )
    
    self.douniu_menuscript = require("package.bullfight.model.bull_menuscript"):new(self.root)

    self.douniu_menuscript:init( self.douniu_gamecontroller )

    self.douniu_gamecontroller:init(self, self.players)
    self.bqBtn = GetComponentWithPath(self.root, "btnbg/Buttons/bqBtn", ComponentTypeName.Transform).gameObject
    self.bqPanel = GetComponentWithPath(self.root, "btnbg/bqPannel", ComponentTypeName.Transform).gameObject
    self.voicePannel = GetComponentWithPath(self.root, "btnbg/voicePannel", ComponentTypeName.Transform).gameObject
    self.bqParent = GetComponentWithPath(self.root, "btnbg/bqPannel/bg/List1/S/Content", ComponentTypeName.Transform).gameObject
    self.yyParent = GetComponentWithPath(self.root, "btnbg/bqPannel/bg/List2/S/Content", ComponentTypeName.Transform).gameObject
    self.bqToggle = GetComponentWithPath(self.root, "btnbg/bqPannel/bg/toogleBg/Toggle_1", ComponentTypeName.Toggle)
    self.yyToggle = GetComponentWithPath(self.root, "btnbg/bqPannel/bg/toogleBg/Toggle_2", ComponentTypeName.Toggle)
    self.timeText = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/Time", ComponentTypeName.Text)
    self.xinhaoimg = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/battery_bg/4g", ComponentTypeName.Image)
    self.wifiimg = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/battery_bg/wifi", ComponentTypeName.Image)
    self.powerimg = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/Battery/value", ComponentTypeName.Image)
    self.xinhaoms = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/battery_bg/ms", ComponentTypeName.Text)
    self:BqToggleValueChanged()
    self:InitYYContent()
    
    self.voicebtn=self.CachedComponents["voicebtn"]
    self.LookBtnRoot=self.CachedComponents["LookBtnRoot"]
    self.sitdownbtn=self.CachedComponents["sitdownbtn"]
    
    self.WaitToNext = GetComponentWithPath(self.root, "btnbg/WaitToNext", ComponentTypeName.Transform).gameObject
    self.btn_CancelBanker = GetComponentWithPath(self.root, "btnbg/Buttons/btn_cancelBanker", ComponentTypeName.Transform).gameObject
    

    --刘海屏适配控制
    self.tranPlayerRoot = GetComponentWithPath(self.root, "tablebg/playerroot", ComponentTypeName.Transform)
    self.tranBtnBG = GetComponentWithPath(self.root, "btnbg", ComponentTypeName.Transform)
    ScreenAdaptat.SetTranXScale(self.tranPlayerRoot)
    ScreenAdaptat.SetTranXScale(self.tranBtnBG)

    if ScreenAdaptat.OpenTag then
        local voiceclose = GetComponentWithPath(self.root, "btnbg/voicePannel/close", ComponentTypeName.Transform)
        voiceclose.localScale = UnityEngine.Vector3(1.2, 1, 1)
    end

    self.objTrunBanker = {}
    self.objTrunBanker[1] = GetComponentWithPath(self.root, "btnbg/DNGameState/DGN_StartGame", ComponentTypeName.Transform).gameObject
    self.objTrunBanker[2] = GetComponentWithPath(self.root, "btnbg/DNGameState/DGN_XuZhuangx2", ComponentTypeName.Transform).gameObject
    self.objTrunBanker[3] = GetComponentWithPath(self.root, "btnbg/DNGameState/DGN_XuZhuangx3", ComponentTypeName.Transform).gameObject

    --先隐藏所有节点
    for i=1, bull_static_data.MAX_PLAYERNUM do
        ModuleCache.ComponentUtil.SafeSetActive(self.players[i].gameObject, false)
    end

    --下注
    self.txtPotBooms = GetComponentWithPath(self.root, "tablebg/AwardPool/Text", ComponentTypeName.Text)
    self.curRountText = GetComponentWithPath( self.root, "tablebg/AwardPool/txtRound", ComponentTypeName.Text)
    self.objPotCoins = GetComponentWithPath(self.root, "tablebg/AwardPool/Image (2)", ComponentTypeName.Transform).gameObject
    self.txtMixScore = GetComponentWithPath(self.root, "tablebg/AwardPool/mix_socre/Text", ComponentTypeName.Text)
    self.txtLowestBet = GetComponentWithPath(self.root, "btnbg/ChipSlider/Text", ComponentTypeName.Text)
    self.objShotTag = GetComponentWithPath(self.root, "btnbg/ChipSlider/Image2", ComponentTypeName.Transform).gameObject
    self.btnBet = GetComponentWithPath(self.root, "btnbg/ChipSlider/btn_XiaZhu", ComponentTypeName.Transform).gameObject
    self.btnShot = GetComponentWithPath(self.root, "btnbg/ChipSlider/btn_SheMen", ComponentTypeName.Transform).gameObject
    

    --连庄
    self.panelContinueBanker = GetComponentWithPath(self.root, "btnbg/ContinueBanker/", ComponentTypeName.Transform).gameObject
    self.txtContinueBankerTips = GetComponentWithPath(self.panelContinueBanker, "Text", ComponentTypeName.Text)

    self.objWaitFriend = GetComponentWithPath(self.root, "btnbg/WaitFriend", ComponentTypeName.Transform).gameObject --等待
end

function bull_table_view:init()
    local _textGrouparr = {}
    for i=1,2 do
        local path = "tablebg/HorseRaceLamp/VisibleAera/text_"..tostring(i)
        local _go = GetComponentWithPath(self.root, path, ComponentTypeName.Transform).gameObject
        local _Desc = GetComponentWithPath(self.root, path.."/desc", ComponentTypeName.Text)
        local _Score = GetComponentWithPath(self.root, path.."/score", ComponentTypeName.Text)
        local _textGroup = require("package.public.model.tipflow.tipflowtextgroup")(_go, _Desc, _Score)
        _textGrouparr[i] = _textGroup
    end
    self._textGrouparr = _textGrouparr

    self._playersobj = {}
    for i=1,bull_static_data.MAX_PLAYERNUM do
        local playerParent = GetComponentWithPath(self.PlayerRoot, tostring(i), ComponentTypeName.Transform).gameObject
        self._playersobj[i] = ModuleCache.ComponentManager.GetComponentWithPath(self.root, "tablebg/playerroot/" .. i .."/Player", ComponentTypeName.Transform).gameObject
    end
    self.infopanel = ModuleCache.ComponentManager.GetComponentWithPath(self.root, "tablebg/playerroot/infoPannel", ComponentTypeName.Transform).gameObject

    --下注
    self.pandleBet = GetComponentWithPath(self.root, "btnbg/ChipSlider", ComponentTypeName.Transform).gameObject
    self.sliderBet = GetComponentWithPath(self.root, "btnbg/ChipSlider/Slider", ComponentTypeName.Slider)
    self.txtBet = GetComponentWithPath(self.root, "btnbg/ChipSlider/Slider/Handle Slide Area/Handle/Text", ComponentTypeName.Text)
    self.txtBetLowest = GetComponentWithPath(self.root, "btnbg/ChipSlider/Text", ComponentTypeName.Text)
    self.sliderBet.onValueChanged:AddListener(
            function(value)
                self:OnBetSliderValueChanged(value)
            end
        )
    
    local gamestate_gameObject = GetComponentWithPath(self.root, "btnbg/DNGameState", ComponentTypeName.Transform).gameObject
    local DNGameState = require("package.bullfight.model.bull_gamestate"):new(gamestate_gameObject)
    self.DNGameState = DNGameState

    --射门
    self.objShot = GetComponentWithPath(self.root, "btnbg/DNGameState/DGN_SheMen", ComponentTypeName.Transform).gameObject

end


function bull_table_view:InitYYContent()
    local Str=bull_static_data.KuaiJieYu
    local contents = TableUtil.get_all_child(self.yyParent)
    for i=1,#contents do
        contents[i]:SetActive(false)
    end
    ----HelpFun.LogMain('--------------Str'..stringutil.table2string (Str))
    for i=1,#Str do
        contents[i]:SetActive(true)
        local sText=ModuleCache.ComponentManager.GetComponentInChildren(contents[i],ComponentTypeName.Text)
        sText.text=Str[i]
    end
end

function bull_table_view:BqToggleValueChanged()
    self.bqToggle.onValueChanged:AddListener(
        function(state)
            if state then
                ModuleCache.ComponentUtil.SafeSetActive(self.bqParent, true)
                ModuleCache.ComponentUtil.SafeSetActive(self.yyParent, false)
            else
                ModuleCache.ComponentUtil.SafeSetActive(self.bqParent, false)
                ModuleCache.ComponentUtil.SafeSetActive(self.yyParent, true)
            end
        end
    )
    self.bqToggle.isOn=true
end 

function bull_table_view:on_view_init() 
    
end

function bull_table_view:ShowPanel( data )
    
end


--播放语音
function bull_table_view:Playvoice(data)
    local playerUI = self.douniu_gamecontroller:FindPlayerByPCode(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, true)
    end
end

function bull_table_view:Onvoicestop(data)
    local playerUI = self.douniu_gamecontroller:FindPlayerByPCode(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, false)
    end
end

function bull_table_view:RefreshPowerandXinhao()------------电池电量wifi以及网络信号
    if not ModuleCache.GameManager.isEditor then
        local powernum = ModuleCache.GameSDKInterface:GetCurBatteryLevel()
        self.powerimg.fillAmount = powernum / 100
        local xinhaotype = ModuleCache.GameSDKInterface:GetCurSignalType()
        ModuleCache.ComponentUtil.SafeSetActive(self.xinhaoimg.gameObject, xinhaotype ~= "wifi" and xinhaotype ~= "none")
        ModuleCache.ComponentUtil.SafeSetActive(self.wifiimg.gameObject, xinhaotype == "wifi")        
        ModuleCache.ComponentUtil.SafeSetActive(self.wuxinhao.gameObject, xinhaotype == "none")
        if xinhaotype == "none" then
            self.xinhaoms.text =  "无信号"
            self.xinhaoms.color = Color.red
            return
        end

        local xinhaoqingdu = ModuleCache.GameSDKInterface:GetCurSignalStrenth()
        if xinhaotype ~= "wifi" and xinhaotype ~= "none" then
            self.xinhaoimg.fillAmount = 1
        end
        if xinhaotype == "wifi" then
            if xinhaoqingdu > 3 then
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_1")
            elseif xinhaoqingdu > 1 then
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_2")
            else
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_3")
            end
        end

        if xinhaoqingdu > 3 then
            self.xinhaoms.text = tostring(math.random(30, 100)) .. "ms"
            self.xinhaoms.color = Color.green
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_1")
        elseif xinhaoqingdu > 1 then
            self.xinhaoms.text = tostring(math.random(150, 300)) .. "ms"
            self.xinhaoms.color = Color.yellow
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_2")
        else
            self.xinhaoms.text = tostring(math.random(300, 500)) .. "ms"
            self.xinhaoms.color = Color.red
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_3")
        end
    end
end

--下注筹码改动
function bull_table_view:OnBetSliderValueChanged(value, bInit)
    if value < 1 then
        self.lockBetSliderTag = false
    end

    if self.lockBetSliderTag then
        return
    end

    local rule = ModuleCache.Json.decode(self.module.roomInfo.leagueinfo.leaguetableop)
    local lowestBet = self.difen[1] --最低下注额度
    self.txtLowestBet.text = tostring(lowestBet)
    local nMaxBet = math.floor(self.difen[2])    --最高下注
    self.txtBetLowest.text = tostring(lowestBet)

    --根据value计算出对应的下注量
    local nCurBet = 0
    if nMaxBet <= lowestBet then
        self.txtBet.text = tostring(lowestBet)
        self.lockBetSliderTag = true
        self.sliderBet.value = 1
        nCurBet = lowestBet
        if value < 1 and bInit == nil then
            self.cdTipsSheMen = self.cdTipsSheMen or 0
            if UnityEngine.Time.realtimeSinceStartup - self.cdTipsSheMen > 2 then
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~奖池分过低，无法调整押注倍数~')
                self.cdTipsSheMen = UnityEngine.Time.realtimeSinceStartup
            end 
        end
    else
        nCurBet = (nMaxBet - lowestBet) * value + lowestBet
        nCurBet = math.floor(nCurBet)
        self.txtBet.text = tostring(nCurBet)
    end
    self.nCurBet = nCurBet

    --按钮的显示
    if self.sliderBet.value < 0.2 then
        self.txtLowestBet.gameObject:SetActive(false)
        self.objShotTag:SetActive(true)
    elseif self.sliderBet.value > 0.8 then 
        self.txtLowestBet.gameObject:SetActive(true)
        self.objShotTag:SetActive(false)
    else
        self.txtLowestBet.gameObject:SetActive(true)
        self.objShotTag:SetActive(true)
    end
    self.btnBet.gameObject:SetActive(self.sliderBet.value < 1)
    self.btnShot.gameObject:SetActive(self.sliderBet.value >= 1)
end

function bull_table_view:SetPootAward(value)
    value = math.floor(value)
    self.txtPotBooms.text = tostring(value)
end

function bull_table_view:ShowBatteryAndTimeInfo()
    self.timeText.text = os.date("%H:%M", os.time())
end

--显示滑动面板
function bull_table_view:ShowBetPanel(bShow, difen)
    self.pandleBet:SetActive(bShow)
    if difen ~= nil then
        self.difen = difen
    end
    if bShow then
        self.sliderBet.value = 0
        self:OnBetSliderValueChanged(0, true)
    end
    
end


--刷新底池分数
function bull_table_view:UpdatePotScore(data)
    local value = math.floor(data.potscore)
    self:SetPootAward(value)
    self.curRountText.text = "第" .. tostring(data.nBankertimes) .. "局"
end

--显示下庄按钮
function bull_table_view:ShowXiaZhuangStatus(data)
    local bShow = (data.status == 1)
    self.btn_CancelBanker:SetActive(bShow)
end

--显示射门动画
function bull_table_view:CheckShot()
    if self.nCurBet >= self.difen[2] then
        self.objShot:SetActive(false)
        self.objShot:SetActive(true)
        ModuleCache.SoundManager.play_sound('bullfight', 'bullfight/sound/shotvoice.bytes', "ShotVoice")
        ModuleCache.SoundManager.play_sound('bullfight', 'bullfight/sound/shoteffect.bytes', "ShotEffect")
    end
end

--显示轮庄
function bull_table_view:ShowTrunBanker(times)
    self.objTrunBanker[times]:SetActive(false)
    self.objTrunBanker[times]:SetActive(true)
end

--显示连庄
function bull_table_view:ShowContinueBanker(bShow, nScore)
    self.panelContinueBanker:SetActive(bShow)
    if bShow then
        self.txtContinueBankerTips.text = "如果您继续上庄~锅底分数将变为" .. tostring(nScore) .. "分"
        self.btn_CancelBanker:SetActive(false)
    end
end

return bull_table_view