


local json = require("cjson")
local stringutil = require('util.string_util')
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local Time = Time
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local PDKTableView = class('PDKTableView', View)
local Manager = require("manager.function_manager")
local PDK_Static_Data = require('package.pdk.model.pdk_static_data')
local cardIconAtlasPath = "pdk/module/table/pdk_tablecard.atlas"
local pdkTableAtlasPath = "pdk/module/table/pdk_table.atlas"
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas" 
local publicAtlasPath = "public/module/public/public_public.atlas"
local boomIconAtlasPath = "pdk/module/table/pdk_tableboom.atlas" 
local Room_Type_Data = require('package.public.model.Room_Type_Data')
local AvatarTimeController = require('package.pdk.model.AvatarTimeController')
local AnimationController = require('package.pdk.model.AnimationController')
local GameSDKInterface = ModuleCache.GameSDKInterface
local Tween = DG.Tweening
local string = string
local HelpFun = HelpFun
function PDKTableView:initialize(...)
    View.initialize(self, "pdk/module/table/pdk_table.prefab", "PDK_Table", 1)

    self.wuxinhao = self.CachedComponents["wuxinhao"]


    self.hongtaoshiTag = false
    --"UnityEngine.Animator"
    self.timeText = GetComponentWithPath(self.root, "top_right/HardwareInfoBG/Time", ComponentTypeName.Text)
    self.xinhaoimg = GetComponentWithPath(self.root, "top_right/HardwareInfoBG/battery_bg/4g", ComponentTypeName.Image)
    self.wifiimg = GetComponentWithPath(self.root, "top_right/HardwareInfoBG/battery_bg/wifi", ComponentTypeName.Image)
    self.powerimg = GetComponentWithPath(self.root, "top_right/HardwareInfoBG/Battery/value", ComponentTypeName.Image)
    self.xinhaoms = GetComponentWithPath(self.root, "top_right/HardwareInfoBG/battery_bg/ms", ComponentTypeName.Text)
    self.voicePannel = GetComponentWithPath(self.root, "voicePannel", ComponentTypeName.Transform).gameObject
    self.mainBg = GetComponentWithPath(self.root, "main_bg", ComponentTypeName.Transform).gameObject
    self.roomIDText = GetComponentWithPath(self.root, "top_left/Image/roomNum", ComponentTypeName.Text)
    self.lockobj=GetComponentWithPath(self.root, "top_left/lock", ComponentTypeName.Transform).gameObject
    self.roomTypeText = GetComponentWithPath(self.root, "gameRoomInfo/descText", ComponentTypeName.Text)
    self.wanfaSp = GetComponentWithPath(self.root, "gameRoomInfo/wanfaSp", ComponentTypeName.Image)
    self.dfText=GetComponentWithPath(self.root, "gameRoomInfo/diFen", ComponentTypeName.Text)
    self.exitButton = GetComponentWithPath(self.root, "top_right/exitBtn", ComponentTypeName.Transform).gameObject
    self.readyButon = GetComponentWithPath(self.root, "down_center/readyBtn", ComponentTypeName.Transform).gameObject
    self.settingButon = GetComponentWithPath(self.root, "top_right/settingBtn", ComponentTypeName.Transform).gameObject
    self.moreButon = GetComponentWithPath(self.root, "gameRoomInfo/more", ComponentTypeName.Transform).gameObject
    self.countdownPanel = GetComponentWithPath(self.root, "down_center/CountdownPanel", ComponentTypeName.Transform).gameObject
    self.countdownText =   GetComponentWithPath(self.root, "down_center/CountdownPanel/clock/Text", ComponentTypeName.Text)
    self.startBtn = GetComponentWithPath(self.root, "down_center/startBtn", ComponentTypeName.Transform).gameObject
    self.czBtn =GetComponentWithPath(self.root, "operationBtnParent", ComponentTypeName.Transform).gameObject
    self.suggestButton =GetComponentWithPath(self.root, "operationBtnParent/BtnSuggest", ComponentTypeName.Button)
    self.playButton =GetComponentWithPath(self.root, "operationBtnParent/BtnPlay", ComponentTypeName.Button)
    self.bqBtn = GetComponentWithPath(self.root, "down_right/bqBtn", ComponentTypeName.Transform).gameObject
    self.voicebtn = GetComponentWithPath(self.root, "down_right/sayBtn", ComponentTypeName.Transform)
    self.bqPanel = GetComponentWithPath(self.root, "bqPannel", ComponentTypeName.Transform).gameObject
    self.bqParent = GetComponentWithPath(self.root, "bqPannel/bg/List1/S/Content", ComponentTypeName.Transform).gameObject
    self.yyParent = GetComponentWithPath(self.root, "bqPannel/bg/List2/S/Content", ComponentTypeName.Transform).gameObject
    self.bqToggle = GetComponentWithPath(self.root, "bqPannel/bg/toogleBg/Toggle_1", ComponentTypeName.Toggle)
    self.yyToggle = GetComponentWithPath(self.root, "bqPannel/bg/toogleBg/Toggle_2", ComponentTypeName.Toggle)
    self.handCards =   GetComponentWithPath(self.root, "handCards/handCardParent", ComponentTypeName.Transform).gameObject
    self.tip = GetComponentWithPath(self.root, "tip", ComponentTypeName.Transform).gameObject
    self.tipText = GetComponentWithPath(self.root, "tip/bg/text", ComponentTypeName.Text)
    self.tipRoomIDText = GetComponentWithPath(self.root, "tip/bg/roomID", ComponentTypeName.Text)
    self.tipRoundText = GetComponentWithPath(self.root, "tip/bg/roundNum", ComponentTypeName.Text)
    self.cardsAni= GetComponentWithPath(self.root, "cardsAni", ComponentTypeName.Transform).gameObject 
    self.cardsAni_paidui = GetComponentWithPath(self.root, "cardsAni/paidui", ComponentTypeName.Transform).gameObject
    self.cardsAni_paiParents={}
    self.cardsAni_paiEndPos={}
    for i = 1, 3 do
        self.cardsAni_paiParents[i]= GetComponentWithPath(self.root, "cardsAni/" .. i, ComponentTypeName.Transform).gameObject
        self.cardsAni_paiEndPos[i]= GetComponentWithPath(self.root, "cardsAni/endPos"..i, ComponentTypeName.Transform).gameObject
    end
    self.bombMoveAni={}
    for i = 1, 2 do
        self.bombMoveAni[i]=GetComponentWithPath(self.root, 'boomAni/moveBoob'..i..'/bg', "UnityEngine.Animator")
    end
    self.addFont =  ModuleCache.ViewUtil.GetFontFromAssetBundle("public/module/public/font/win/win.fontsettings", "win")
    self.delFont =  ModuleCache.ViewUtil.GetFontFromAssetBundle("public/module/public/font/lose/lose.fontsettings", "lose")
    self.clockFont =  ModuleCache.ViewUtil.GetFontFromAssetBundle("public/module/public/font/naozhong_1/naozhong_1.fontsettings", "naozhong_1")
    self.goldanicopy = GetComponentWithPath(self.root, "boomAni/goldSp", ComponentTypeName.Transform).gameObject
    self.goldanicenter = GetComponentWithPath(self.root, "boomAni/goldCenter", ComponentTypeName.Transform).gameObject
    self.boomGoldCenter = GetComponentWithPath(self.root, "boomAni/boomGoldCenter", ComponentTypeName.Transform).gameObject
    self.handCardChild={}--手牌
    local childrens=TableUtil.get_all_child(self.handCards)
    --print("childrens ",#childrens,'--------------',childrens)
    for i=1 , #childrens do   
        local info = {}
        info.root=GetComponentWithPath(self.root, "handCards/handCardParent/"..i, ComponentTypeName.Transform).gameObject
        info.moveRoot =  GetComponentWithPath(self.root, "handCards/handCardParent/"..i..'/card', ComponentTypeName.Transform).gameObject
        info.face = GetComponentWithPath(self.root, "handCards/handCardParent/"..i..'/card', ComponentTypeName.Image)
        info.button=GetComponentWithPath(self.root, "handCards/handCardParent/"..i..'/card', ComponentTypeName.Button)
        info.isUp =false
        self.handCardChild[i]=info
    end
    --玩家
    --self.roomPlayType =Room_Type_Data.pdkTypeData
    self.playerList = {} 
    for i = 1, 3 do
        local obj = GetComponentWithPath(self.root, "players/" .. i, ComponentTypeName.Transform).gameObject
        local player = {}
        local isSelf = (i==1) and true or false;
        self:InitPlayer(player,obj,isSelf);
        self.playerList[i] = player
        if i==1 then 
            self.playerList[i].sDoMove=Vector3.New(player.doMovePos.x, player.doMovePos.y-200, player.doMovePos.z)
        elseif i==2 then
            self.playerList[i].sDoMove=Vector3.New(player.doMovePos.x+200, player.doMovePos.y, player.doMovePos.z)
        elseif i==3 then
            self.playerList[i].sDoMove=Vector3.New(player.doMovePos.x-200, player.doMovePos.y, player.doMovePos.z)
        end
        

        self.playerList[i].playerInfoBg = GetComponentWithPath(self.root, "infoPannel/"..i,ComponentTypeName.Transform).gameObject
        local piparent = GetComponentWithPath(self.root, "infoPannel/"..i.."/pi",ComponentTypeName.Transform).gameObject
        self.playerList[i].pi = ModuleCache.GamePlayerInfo.loadPlayerInfoPre("playerInfo", piparent)

        self.playerList[i].cardsAni_paiParent=self.cardsAni_paiParents[i]
        self.playerList[i].bombStartAni=GetComponentWithPath(self.root, 'boomAni/'..i..'/PDK_Zhadan/zhandan', "UnityEngine.Animator")
        self.playerList[i].bombEndAni=GetComponentWithPath(self.root, 'boomAni/zhadanren'..i..'/donghua', "UnityEngine.Animator")
        self.playerList[i].bombMoveEndTrans=GetComponentWithPath(self.root, 'boomAni/endPos'..i,ComponentTypeName.Transform)
        self.playerList[i].fijiAni=GetComponentWithPath(self.root, 'fijiAni/'..i..'/PDK_FeiJi/ico', "UnityEngine.Animator")
        self.playerList[i].localIndex=i

        ModuleCache.ComponentUtil.SafeSetActive(obj, false)
    end
    self:InitYYContent()--快捷语初始化
    self:BqToggleValueChanged()
    self:ClearDesk()
    self.myInfo={}
    self.myIndex=0 --pcode:自己的座位index
    self.selectCardList={}---已经选中后竖起来的牌
    self.MoveDistance=30---牌向上位移的大小
    self.leaguetableop=nil
    self.isStartJs=false
    self.havePlayClockKs=false
    self.currTime=0
    self.timeInterval=0
    self.allPlayerIndexs={}
    self.startAutoJsPlay=false
    self.goldAniItemList = {}
    self.goldForBombList = {}
    self.lastUpdateTime=0

    --整体缩小 背景图放大
    if ScreenAdaptat.OpenTag then
        ScreenAdaptat.SetTranXScale(self.root)
        local bg = GetComponentWithPath(self.root, "main_bg", ComponentTypeName.Transform)
        bg.localScale = UnityEngine.Vector3(1.2, 1, 1)

        local bgclose = GetComponentWithPath(self.root, "voicePannel/close", ComponentTypeName.Transform)
        bgclose.localScale = UnityEngine.Vector3(1.2, 1, 1)
    end
end


function PDKTableView:InitPlayer(player,obj,isSelf)
    player.root = obj
    player.objNullSit = GetComponentWithPath(obj, "NullSit", ComponentTypeName.Transform).gameObject
    player.objPlayerInfo = GetComponentWithPath(obj, "playInfos", ComponentTypeName.Transform).gameObject
    player.objPlayCards = GetComponentWithPath(obj, "playCards", ComponentTypeName.Transform).gameObject
    player.headImage = GetComponentWithPath(obj, "playInfos/avatarbg/avatar", ComponentTypeName.Image)
    player.nameText = GetComponentWithPath(obj, "playInfos/nickname", ComponentTypeName.Text)
    player.goldText = GetComponentWithPath(obj, "playInfos/goldText", ComponentTypeName.Text)--金币
    player.fangZhuObj =  GetComponentWithPath(obj, "playInfos/fangZhu", ComponentTypeName.Transform).gameObject--房主
    player.readyObj =  GetComponentWithPath(obj, "playInfos/readySp", ComponentTypeName.Transform).gameObject
    player.offlineObj =  GetComponentWithPath(obj, "playInfos/offlineSp", ComponentTypeName.Transform).gameObject--离线
    player.xianshouObj = GetComponentWithPath(obj, "playInfos/firstPlayTag", ComponentTypeName.Transform).gameObject--先手
    player.baodanImage = GetComponentWithPath(obj, "playInfos/baojingSp", ComponentTypeName.Image)
    --player.djsBg = GetComponentWithPath(obj, "playInfos/avatarbg/avatar/AvatarParticle", ComponentTypeName.Transform).gameObject--倒计时
    player.djsText = GetComponentWithPath(obj, "playInfos/avatarbg/avatar/AvatarParticle/maskSp/Text", ComponentTypeName.Text)
    player.pointsChangeText = GetComponentWithPath(obj, "playInfos/pointsChange/Text", ComponentTypeName.Text)
    if isSelf then
        player.djsBg = GetComponentWithPath(obj, "clock", ComponentTypeName.Transform).gameObject--倒计时
        player.clockAnimator=GetComponentWithPath(obj, "clock/clock", "UnityEngine.Animator")
        player.clockText=GetComponentWithPath(obj, "clock/clock/Text", ComponentTypeName.Text)
        player.passObj =  GetComponentWithPath(obj, "pass", ComponentTypeName.Transform).gameObject
    else
        player.djsBg = GetComponentWithPath(obj, "playInfos/clock", ComponentTypeName.Transform).gameObject--倒计时
        player.clockAnimator=GetComponentWithPath(obj, "playInfos/clock/clock", "UnityEngine.Animator")
        player.passObj =  GetComponentWithPath(obj, "playInfos/pass", ComponentTypeName.Transform).gameObject
        player.clockText=GetComponentWithPath(obj, "playInfos/clock/clock/Text", ComponentTypeName.Text)
    end
    player.cardParent = GetComponentWithPath(obj, "playCards/cardsParent", ComponentTypeName.Transform).gameObject
    player.maskSp = GetComponentWithPath(obj, "playInfos/avatarbg/avatar/AvatarParticle/maskSp",ComponentTypeName.Image)
    player.particle = GetComponentWithPath(obj, "playInfos/avatarbg/avatar/AvatarParticle/particleParent",ComponentTypeName.RectTransform)
    -- if isSelf then
        player.AvatarTimeController = AvatarTimeController:new(
            player.djsBg,
            20,
            player.maskSp, 
            player.particle,
            player.clockText, 
            true, 
            42,
            player.clockAnimator,
            isSelf
        )
    -- end
    player.bqSp = GetComponentWithPath(obj, "playInfos/bqSp",ComponentTypeName.Image)----表情
    player.AnimationController = AnimationController:new(player.bqSp)
    --player.boomSp = GetComponentWithPath(obj, "playCards/boomSp",ComponentTypeName.Image)----炸弹动画
    --player.boomAnimationController = AnimationController:new(player.boomSp)
    player.palyedSp=GetComponentWithPath(obj, "playCards/Image", ComponentTypeName.Transform).gameObject
    player.paixingAni=GetComponentWithPath(obj, "playCards/Image/donghua", "UnityEngine.Animator")
    player.paixingAniSp={}
    player.paixingAniSp[1]=GetComponentWithPath(obj, "playCards/Image/donghua/paixing", ComponentTypeName.Image)
    player.paixingAniSp[2]=GetComponentWithPath(obj, "playCards/Image/donghua/xiaoguo", ComponentTypeName.Image)
    player.yyBg = GetComponentWithPath(obj, "playInfos/yyBg",ComponentTypeName.Transform).gameObject----快捷语言
    player.leftCardsText=GetComponentWithPath(obj, "playInfos/leftCards/text", ComponentTypeName.Text)--剩余手牌数量
    player.doMovePos=player.cardParent.transform.localPosition
    player.voiceani= GetComponentWithPath(obj, "playInfos/yyObj", ComponentTypeName.Transform).gameObject--语音
    player.voiceaniAni= GetComponentWithPath(obj, "playInfos/yyObj/bg", "UnityEngine.Animator")
    player.qgAni= GetComponentWithPath(obj, "playInfos/qgObj/bg", "UnityEngine.Animator")--全关动画
    --player.doMovePointsChangePos=player.pointsChangeText.gameObject.transform.localPosition
    -------------玩家关键数据，进入房间时赋值
    player.index=0
    player.playerInfo={}
end

function PDKTableView:OnShow()
    self:ShowMoreTip(true)
end

function PDKTableView:InitEvent()
    
end

function PDKTableView:BqToggleValueChanged()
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

function PDKTableView:ClearDesk()
    for i = 1, #self.playerList do
        local playerUI=self.playerList[i]
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.xianshouObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.fangZhuObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.passObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardParent, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.baodanImage.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.djsBg, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.pointsChangeText.transform.parent.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.palyedSp, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.bqSp.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.yyBg.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.leftCardsText.transform.parent.gameObject, false)
        playerUI.leftCardsText.text='0'
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.playerInfoBg, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardsAni_paiParent, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.bombStartAni.transform.parent.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.bombEndAni.transform.parent.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.fijiAni.transform.parent.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.qgAni.transform.parent.gameObject, false)
    end
    ModuleCache.ComponentUtil.SafeSetActive(self.readyButon, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.startBtn, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.playerList[2].root, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.playerList[3].root, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.czBtn, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.handCards, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.bombMoveAni[1].transform.parent.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.bombMoveAni[2].transform.parent.gameObject, false)
    self:ShowCountDownTime()
end

function PDKTableView:on_update()
    for i = 1, #self.playerList do
        self.playerList[i].AvatarTimeController:Update()
        self.playerList[i].AnimationController:Update()
        --self.playerList[i].boomAnimationController:Update()
    end

    if self.startAutoJsPlay then---自动给服务端发送选取的能打的牌
        self.currTime = self.currTime + Time.deltaTime;
        if self.currTime >= self.timeInterval then
            if self.myIndex==self.module.roundIndex and self.czBtn.activeSelf and self.playButton.interactable then
                local str=self:GetSelectedCards()
                self.module:SendMsgForPlayCards(str)
            end
            self.startAutoJsPlay=false
        end
    end
    if Time.realtimeSinceStartup - self.lastUpdateTime > 5 then
        self.lastUpdateTime = Time.realtimeSinceStartup
        self:RefreshPowerandXinhao()
    end
end

--通过自己的index绑定所有玩家UIplayer
function PDKTableView:SetPlayerIndex(selfIndex)
	self.myIndex = selfIndex
	local playerCount = #self.playerList
	local indexOfPlayer = selfIndex
	for i = 1, #self.playerList do
		self.playerList[i].index = indexOfPlayer % playerCount
        indexOfPlayer = indexOfPlayer + 1
    end
    
    --如果是两人玩法 则第三个玩家的位置隐藏
	if string.find(self.module.roomInfo.rdd, "两人") then
		local playerUI = self:GetPlayer(2)
		local transform = playerUI.root.transform
		transform.localScale = UnityEngine.Vector3.zero
	end
end

function PDKTableView:GetPlayer(index)--通过玩家index获取UIplayer
    for i = 1, #self.playerList do
        if self.playerList[i].index == index then
            return self.playerList[i]
        end
    end
    return nil
end

function PDKTableView:GetPlayerByLocalIndex(index)--通过玩家index获取UIplayer
    for i = 1, #self.playerList do
        if self.playerList[i].localindex == index then
            return self.playerList[i]
        end
    end
    return nil
end

function PDKTableView:NewRoundInit()--发牌时完全清理玩家桌面信息
	self:ShowReadyButton(false)
    for i = 1, #self.playerList do
        local playerUI=self.playerList[i]
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.djsBg, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj,false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardParent, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.baodanImage.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.palyedSp, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.qgAni.transform.parent.gameObject, false)
        playerUI.leftCardsText.text='0'
    end
    ModuleCache.ModuleManager.hide_module("pdk", "pdk_totalsummary")
end

function PDKTableView:ClearPlayerUI(index)--简单清理单个玩家uI
	local playerUI= self:GetPlayer(index) 
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardParent, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.palyedSp, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.qgAni.transform.parent.gameObject, false)
    playerUI.leftCardsText.text='0'
end


function PDKTableView:ClearUIWhenJs()--结算时清理玩家小局信息
    self.startAutoJsPlay=false
    self:ShowReadyButton(false)
    for i = 1, #self.playerList do
        local playerUI=self.playerList[i]
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.passObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.djsBg, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.baodanImage.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.pointsChangeText.transform.parent.gameObject, false)
    end
end

function PDKTableView:ShowRoomInfo(roomInfo)
    if  not stringutil.IsNullOrEmpty(roomInfo.leagueinfo.leaguetableop) then 
        self.leaguetableop=json.decode(roomInfo.leagueinfo.leaguetableop)
        ModuleCache.ComponentUtil.SafeSetActive(self.lockobj, roomInfo.leagueinfo.ipr)
    end
    self.roomIDText.text ='房号:'..roomInfo.rn..'  第'..roomInfo.rdn..'/'..roomInfo.rdl..'局'
    self.roomTypeText.text = roomInfo.rdd
    local str=''
    if roomInfo.pdkt==1 then
        str='jindain'
    elseif roomInfo.pdkt==2 then
        str='shiwuzhnag'
    end
    self.wanfaSp.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(pdkTableAtlasPath, str)
    self.tipText.text = roomInfo.rdd
    self.tipRoomIDText.text =roomInfo.rd
    if not stringutil.IsNullOrEmpty(self.leaguetableop) then
        self.dfText.text ='x'..self.leaguetableop.basechip
    end
    --self.tipRoundText.text = roomInfo.rd  

    --红桃十中鸟标记
    if string.find(roomInfo.rdd, "红桃十中鸟") ~= nil then
        self.hongtaoshiTag = true
    else
        self.hongtaoshiTag = false
    end
end

--显示玩家UI
function PDKTableView:ShowPlayer(player)
    local playerUI = self:GetPlayer(player.pcode)
    if playerUI ~= nil then
        playerUI.playerInfo = player
        if player.uid == nil or player.uid == "" then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, true)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.objNullSit, true)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.objPlayerInfo, false)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.objPlayCards, false)
        else
            if self.myIndex==player.pcode then
                self.myInfo=player
            end
            local isHave=false
            for k,v in pairs(self.allPlayerIndexs) do
                if v ~= nil then
                    if v==player.pcode then
                        isHave=true
                        break
                    end
                end
            end
            if not isHave then
                table.insert(self.allPlayerIndexs, player.pcode)
            end
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, true)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.objNullSit, false)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.objPlayerInfo, true)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.objPlayCards, true)
            playerUI.nameText.text = player.un
            playerUI.goldText.text = player.pr
            HelpFun.DownLoadAndSetImage(player.ua, playerUI.headImage)
            ----详细信息面板
            GamePlayerInfo.setPlayerInfo( playerUI.pi, player )
            self:ShowPlayerMoreFromGameType(player.pcode)
        end  
    end
end

function PDKTableView:ShowPlayerMoreFromGameType(index)
    local playerUI = self:GetPlayer(index)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardsAni_paiParent, true)
    if index==self.myIndex then
        return
    end
    if not stringutil.IsNullOrEmpty(self.leaguetableop) then
        local str=tostring(self.leaguetableop.playingmethod)
        local ts = string.sub(str, 5, 5) 
        if tonumber(ts) >= 2 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.leftCardsText.transform.parent.gameObject, true)
            --playerUI.leftCardsText.text='0'
        end
    end
end

--刷新玩家状态  离线状态、准备状态
function PDKTableView:ShowPlayerCardStatus(PlayerStatus)
    local playerUI = self:GetPlayer(PlayerStatus.pc)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj,  not PlayerStatus.ol)
        --房间未开始并已经准备则显示准备
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, PlayerStatus.rd and not PlayerStatus.rp)
    end
    if PlayerStatus.rd and not PlayerStatus.rp then
        self:ClearPlayerUI(PlayerStatus.pc)
    end
end

--准备倒计时
function PDKTableView:ShowCountDownTime( cd )
    if string.tostring(cd) == "" then
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, false)
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, true)
        self.countdownText.text = cd
    end
end

---显示玩家是否处于准备状态
function PDKTableView:ShowPlayerReadyState(index, isShow )
    local playerUI = self:GetPlayer(index)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj,isShow)
    end
end

--显示/隐藏准备按钮
function PDKTableView:ShowReadyButton(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.readyButon, isShow)
end

--显示/隐藏玩家打出去的牌堆
function PDKTableView:HidePlayedCardList(index,isShow)
    local playerUI = self:GetPlayer(index)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardParent, isShow)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.palyedSp, isShow)
end

--同步桌面卡牌
function PDKTableView:ShowPlayerCardsState(data)
    ----HelpFun.LogMain('--------------同步桌面卡牌data'..stringutil.table2string (data))
    for i = 1, #data.items do
        local playerData=data.items[i]
        if playerData.pcode==self.myIndex then---显示自己的手牌
            self:AddHandCards(playerData.leftCards.lcs, playerData.leftCards.lcc, false)
        end
        if not stringutil.IsNullOrEmpty(playerData.lastdropedCards) then--显示已经打出去的牌
            self:OnCardStatusPlayCards(playerData.pcode,playerData.lastdropedCards,0,false,playerData.leftCards.lcc)
        end
        self:OnBaoJing(playerData.pcode,playerData.leftCards.lcc)
	end
end


function PDKTableView:AddHandCards(cards,cardsCount,isFapai)
    if not stringutil.IsNullOrEmpty(cards)  then 
        local list = string.split(cards, ",")
        for i=1,#self.handCardChild do
            ModuleCache.ComponentUtil.SafeSetActive(self.handCardChild[i].root, false)
            ModuleCache.ComponentUtil.SafeSetActive(self.handCardChild[i].moveRoot, false)
            ModuleCache.CustomerUtil.SetLocalPos(self.handCardChild[i].moveRoot, 0, 0, 0)
            self.handCardChild[i].face.color = Color.New(1, 1, 1, 1)
        end
        for i = 1, #list do
            local cardImage = self.handCardChild[i].face--ModuleCache.ComponentManager.GetComponentsInChildren(contents[i], ComponentTypeName.Image)
            if self.hongtaoshiTag and list[i] == "B10" then
               list[i] = "B10A" 
            end
            cardImage.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, list[i])
            if self.hongtaoshiTag and list[i] == "B10A" then
                list[i] = "B10" 
            end
            ModuleCache.ComponentUtil.SafeSetActive(self.handCardChild[i].root,not isFapai)
            ModuleCache.ComponentUtil.SafeSetActive(self.handCardChild[i].moveRoot, true)
            self.handCardChild[i].moveRoot.name=list[i]
            self.handCardChild[i].button.interactable=true
        end
        ModuleCache.ComponentUtil.SafeSetActive(self.handCards, true)
        if isFapai then
            self:SoundBeginGame()
            self:SoundFaPai()
            self:StartFaPaiAni(0.07)
            coroutine.start(function ()
                for i = 1, #list do
                    coroutine.wait(0.07)
                    ModuleCache.ComponentUtil.SafeSetActive(self.handCardChild[i].root,true)
                end
            end)
        end
    end
end

function PDKTableView:OnCardStatusPlayCards(index,cards,px,isHide,leftCount)---显示打出去的牌堆  isHide：是否隐藏手牌
    local list = string.split(cards, ",")
    -- if px==11 then----------处理连对时服务端发过来的数据没排序
    --     table.sort(list, function(a,b)
	-- 		return a>b
    --     end)
    -- end
    local contents = TableUtil.get_all_child(self:GetPlayer(index).cardParent)
    for i=1,#contents do
        ModuleCache.ComponentUtil.SafeSetActive(contents[i], false)
    end
    for i = 1, #list do
        local cardImage = ModuleCache.ComponentManager.GetComponent(contents[i], ComponentTypeName.Image)
        if self.hongtaoshiTag and list[i] == "B10" then
            list[i] = "B10A" 
         end
        cardImage.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, list[i])
        if self.hongtaoshiTag and list[i] == "B10A" then
            list[i] = "B10" 
        end
        ModuleCache.ComponentUtil.SafeSetActive(contents[i], true)
    end
    if px~=0 then
        self:OnPlaySoundAndSp(index,px,cards)
    end
    ModuleCache.ComponentUtil.SafeSetActive(self:GetPlayer(index).cardParent, true)
    if isHide then
        if index==self.myIndex  then-------------自己打出去的牌隐藏
            ----HelpFun.LogMain('自己出牌隐藏手牌————————————————————————————————————————————'..cards)
            self.module.forbidCards=''
            self.module.logic.selectCardList={}-----------已选牌数据清零
            for i = 1, #list do
                for j=1,#self.handCardChild do
                    if self.handCardChild[j].root.activeSelf and self.handCardChild[j].moveRoot.name ==list[i] then
                        ModuleCache.ComponentUtil.SafeSetActive(self.handCardChild[j].root, false)
                    end
                end
            end
            for i=1,#self.handCardChild do------------出牌后无效牌重置为有效状态
                if self.handCardChild[i].root.activeSelf then
                    ModuleCache.CustomerUtil.SetLocalPos(self.handCardChild[i].moveRoot, 0, 0, 0)
                    self.handCardChild[i].face.color = Color.New(1, 1, 1, 1)
                    self.handCardChild[i].button.interactable=true
                end
            end
        end
        ModuleCache.CustomerUtil.SetLocalPos(self:GetPlayer(index).cardParent,self:GetPlayer(index).sDoMove.x,self:GetPlayer(index).sDoMove.y,self:GetPlayer(index).sDoMove.z)
        self:GetPlayer(index).cardParent.transform:DOLocalMove(self:GetPlayer(index).doMovePos, 0.2)
    else
        self:GetPlayer(index).leftCardsText.text=leftCount
        ModuleCache.CustomerUtil.SetLocalPos(self:GetPlayer(index).cardParent,self:GetPlayer(index).doMovePos.x,self:GetPlayer(index).doMovePos.y,self:GetPlayer(index).doMovePos.z)
    end
end


function PDKTableView:OnBaoJing(index,leftCount)----报警显示
    if leftCount==1 then
        local playerUI=self:GetPlayer(index) 
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.baodanImage.gameObject, true)
        -- local playerUI = self:GetPlayer(index)
        -- local str = ''
        -- str= leftCount==1 and  'baodan' or 'baoshuang'
        -- ModuleCache.ComponentUtil.SafeSetActive(playerUI.baodanImage.gameObject, true)
        -- playerUI.baodanImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(pdkTableAtlasPath, str)
    end
end

function PDKTableView:ShowXianShouSp(index)----先手显示
    for k,v in pairs(self.playerList) do
		if v ~= nil then
			v.xianshouObj:SetActive(false)
		end
	end
    local playerUI = self:GetPlayer(index)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.xianshouObj, true)
end

function PDKTableView:ShowPlayerRound(index,time,subTime)----玩家出牌倒计时显示
    if index ==self.myIndex and time>0.5 then
        self.startAutoJsPlay=true
        self.currTime=0
        self.timeInterval=time-0.2
    else
        self.startAutoJsPlay=false
    end
    for i = 1, #self.playerList do
        ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].djsBg, false)
    end
    --self:NewRoundInit()
    local playerUI = self:GetPlayer(index)
    if playerUI~=nil then
        if time>0 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.djsBg, true)
            if time>5 then
                playerUI.clockAnimator:Play('clock_daiji',0,0)
                playerUI.clockText.font=self.clockFont
            end
            playerUI.AvatarTimeController:startAnim(time - subTime)
        end
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.passObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardParent, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.palyedSp, false)
    end
end

function PDKTableView:PlayCardAction(data)----玩家自动出牌通知 出牌/pass
    local playerUI=self:GetPlayer(data.apc)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.djsBg, false)
    if data.an=='Play'then
        self:SoundPlayCards()
        self:OnCardStatusPlayCards(data.apc,data.aps,data.pt,true,0)
    elseif data.an=='Pass' then
        self:SoundHitDesk()
        self:PlayPassSound(playerUI.playerInfo.sex)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardParent, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.palyedSp, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.passObj, true)
        coroutine.start(function ()
            coroutine.wait(1.5)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.passObj, false)
        end)
    end 
end

function PDKTableView:CardOperation(data)----操作按钮状态通知
    --CardOperation:{"play":false,"suggest":true,"pass":false,"chaodi":false,"show":true,"forbidcards":null,"id":163,"guid":null,"sm":0,"nci":false}
    if data.show then
        --这个情况是还没轮到自己出牌，但是已经把牌点起来了，知道别人肯定要不起的情况下，直接出牌
        if not self.czBtn.activeSelf then
            local cards = self:GetSelectedCards();
            if not stringutil.IsNullOrEmpty(cards) then
                self.module:SendMsgForValidPlayCards(cards)
            end
        end
    end
    ModuleCache.ComponentUtil.SafeSetActive(self.czBtn, data.show)
    self.suggestButton.interactable = data.suggest;
    self.playButton.interactable = data.play;
end

local randomnum = 29
function PDKTableView:AddGoldAni(type,startTrans, num)---添加金币 （炸弹、结算时飞金币）
    if type==1 then
        local childs=TableUtil.get_all_child(self.boomGoldCenter)
        for i=1,#childs do
            ModuleCache.ComponentUtil.SafeSetActive(childs[i], false)
        end
        for i = 1, num do
            local item = nil
            if #self.goldForBombList > 0 then
                item = self.goldForBombList[1]
                table.remove(self.goldForBombList, 1)
                item.transform:SetParent(self.boomGoldCenter.transform)
            else
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.goldanicopy, self.boomGoldCenter)
            end
            local startp=startTrans.localPosition
            item.transform.localPosition = Vector3.New(startp.x + math.random(-randomnum, randomnum), startp.y + math.random(-randomnum, randomnum), 0)
        end
    end
    if type==2 then
        for i = 1, num do
            local item = nil
            if #self.goldAniItemList > 0 then
                item = self.goldAniItemList[1]
                table.remove(self.goldAniItemList, 1)
                item.transform:SetParent(self.goldanicenter.transform)
            else
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.goldanicopy, self.goldanicenter)
            end
            local startp=startTrans.localPosition
            item.transform.localPosition = Vector3.New(startp.x + math.random(-randomnum, randomnum), startp.y + math.random(-randomnum, randomnum), 0)
        end
    end
end

function PDKTableView:BoomPointsChange(index)---打出炸弹时加减分表现
    self:SoundGold()
    local endPos=nil
	for k,v in pairs(self.module.players) do
        if v ~= nil and v.uid~= nil and v.uid ~= "" then
            local playerUI = self:GetPlayer(v.pcode)
            local points=0
            if index==v.pcode then
                endPos= playerUI.bombMoveEndTrans.localPosition
                local lnum=self.leaguetableop.maxnum-1
                points=10*self.leaguetableop.basechip*lnum
            else
                self:AddGoldAni(1,playerUI.bombMoveEndTrans, 10)
                points=-10*self.leaguetableop.basechip
            end
            --红桃十原因暂时不显示金币的具体数值变化
            -- playerUI.pointsChangeText.font = points > 0 and self.addFont or self.delFont
            -- playerUI.pointsChangeText.text=points>0 and '+'..points or points
            -- ModuleCache.ComponentUtil.SafeSetActive(playerUI.pointsChangeText.transform.parent.gameObject,true)
            -- local ani  = ModuleCache.ComponentManager.GetComponent(playerUI.pointsChangeText.gameObject, "UnityEngine.Animator")
            -- ani:Play('TableWin',0,0)
		end
    end
    local childs=TableUtil.get_all_child(self.boomGoldCenter)
    for i=1,#childs do
        local item = childs[i].transform
        ModuleCache.ComponentUtil.SafeSetActive(item.gameObject, true)
        local mImage=ModuleCache.ComponentManager.GetComponentInChildren(item.gameObject,ComponentTypeName.Image)
        mImage.color=UnityEngine.Color(1,1,1,1)
        local sequence = self:create_sequence()
        sequence:Append(item.transform:DOLocalMove(
            Vector3.New(endPos.x + math.random(-randomnum, randomnum), endPos.y + math.random(-randomnum, randomnum), 0),
            math.random(5, 15) / 10.0)
        )
        sequence:Append(mImage:DOFade(0,0.2))
        sequence:OnComplete(
            function() 
            mImage.color=UnityEngine.Color(1,1,1,1)
            item.gameObject:SetActive(false)
            table.insert(self.goldForBombList, item.gameObject)
            item.transform:SetParent(self.goldanicopy.transform.parent)
            end
        )
    end
end

function PDKTableView:ShowPlayerPointsChange(ResultDataItems)--index,points---玩家金币变化

    if self.hidepointsChangecor then
        coroutine.stop(self.hidepointsChangecor)
    end

    self:SoundGold()
    self.WinPlayerList = {}
    self.totoalWinnum = 0
    for i = 1, #ResultDataItems do
        local playerUI = self:GetPlayer(ResultDataItems[i].pcode)
        if playerUI ~= nil then
            local points= ResultDataItems[i].points
            playerUI.pointsChangeText.font = points > 0 and self.addFont or self.delFont
            playerUI.pointsChangeText.text=points>0 and '+'..points or points
            local ishow=true
            if points==0 then
                ishow=false
            end
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.pointsChangeText.transform.parent.gameObject,ishow)
            local ani  = ModuleCache.ComponentManager.GetComponent(playerUI.pointsChangeText.gameObject, "UnityEngine.Animator")
            ani:Play('TableWin',0,0)
            if points < 0 then
                self:AddGoldAni(2,playerUI.bombMoveEndTrans, 20)
            else
                local winplayer = {}
                winplayer.winnum = points
                self.totoalWinnum = self.totoalWinnum +points
                winplayer.pos = playerUI.bombMoveEndTrans.localPosition
                table.insert(self.WinPlayerList, winplayer)
            end
        end
    end
    local goldnum = self.goldanicenter.transform.childCount
    local curindex = 0
    for i = 1, #self.WinPlayerList do
        local num = math.floor(self.WinPlayerList[i].winnum / self.totoalWinnum * goldnum)
        for j = 1, num do
            if curindex < goldnum then
                local item = self.goldanicenter.transform:GetChild(curindex)
                ModuleCache.ComponentUtil.SafeSetActive(item.gameObject, true)
                local mImage=ModuleCache.ComponentManager.GetComponentInChildren(item.gameObject,ComponentTypeName.Image)
                mImage.color=UnityEngine.Color(1,1,1,1)
                local sequence = self:create_sequence()
                sequence:Append(item.transform:DOLocalMove(
                    Vector3.New(self.WinPlayerList[i].pos.x + math.random(-randomnum, randomnum), self.WinPlayerList[i].pos.y + math.random(-randomnum, randomnum), 0),
                    math.random(5, 15) / 10.0)
                )
                sequence:Append(mImage:DOFade(0,0.2))
                sequence:OnComplete(
                    function() 
                        mImage.color=UnityEngine.Color(1,1,1,1)
                        item.gameObject:SetActive(false)
                    end
                )
            end
            curindex = curindex + 1
        end
    end

    if curindex < goldnum then
        for i = 1, goldnum - curindex do
            local item = self.goldanicenter.transform:GetChild(curindex)
            ModuleCache.ComponentUtil.SafeSetActive(item.gameObject, false)
            curindex = curindex + 1
        end
    end
    coroutine.start(
        function()
            coroutine.wait(1.1)
            self:HideGoldAni()
        end
    )


    self.hidepointsChangecor= coroutine.start(
        function()
            coroutine.wait(5)
            for i = 1, #ResultDataItems do
                local playerUI = self:GetPlayer(ResultDataItems[i].pcode)
                if playerUI ~= nil then
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.pointsChangeText.transform.parent.gameObject,false)
                end
            end
        end
    )


    -- local playerUI=self:GetPlayer(index)
    -- playerUI.pointsChangeText.font = points > 0 and self.addFont or self.delFont
    -- playerUI.pointsChangeText.text=points>0 and '+'..points or points
    -- ModuleCache.ComponentUtil.SafeSetActive(playerUI.pointsChangeText.gameObject, true)
    -- local canvas = ModuleCache.ComponentManager.GetComponent(playerUI.pointsChangeText.gameObject, ComponentTypeName.CanvasGroup)
    -- canvas.alpha = 0
    -- local trans = playerUI.pointsChangeText.gameObject.transform
    -- local pos=trans.localPosition
    -- trans.localPosition = Vector3.New( pos.x,pos.y-30, 0)
    -- trans:DOLocalMove(pos, 2)
    -- DoTweenBridge.DOFade(canvas, 1, 0.5)
    -- ModuleCache.ComponentUtil.SafeSetActive(playerUI.baodanImage.gameObject, false)
end

function PDKTableView:HideGoldAni()
    local goldnum = self.goldanicenter.transform.childCount
    for i = 1, goldnum do
        local item = self.goldanicenter.transform:GetChild(0)
        ModuleCache.ComponentUtil.SafeSetActive(item.gameObject, false)
        table.insert(self.goldAniItemList, item.gameObject)
        item.transform:SetParent(self.goldanicopy.transform.parent)
    end
end

function PDKTableView:PlayerPointsRemain(items)--------更新玩家金币
    for i=1,#items do
        local playerUI=self:GetPlayer(items[i].pcode) 
        playerUI.goldText.text = items[i].points
    end
end

function PDKTableView:ShowPlayerLeftCard(index,cardsStr)----打完显示剩余手牌
    if index==self.myIndex then
        ModuleCache.ComponentUtil.SafeSetActive(self.handCards, false)
    end
    local list = string.split(cardsStr, ",")
    ModuleCache.ComponentUtil.SafeSetActive(self:GetPlayer(index).cardParent, true)
    ModuleCache.ComponentUtil.SafeSetActive(self:GetPlayer(index).palyedSp, false)
    local contents = TableUtil.get_all_child(self:GetPlayer(index).cardParent)
    for i=1,#contents do
        ModuleCache.ComponentUtil.SafeSetActive(contents[i], false)
    end
    for i = 1, #list do
        local cardImage = ModuleCache.ComponentManager.GetComponent(contents[i], ComponentTypeName.Image)
        if self.hongtaoshiTag and list[i] == "B10" then
            list[i] = "B10A" 
         end
        cardImage.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, list[i])
        ModuleCache.ComponentUtil.SafeSetActive(contents[i], true)
    end
end

function PDKTableView:ShowPDKBaoDan(index)--------玩家报单通知
    local playerUI=self:GetPlayer(index) 
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.baodanImage.gameObject, true)
    local sex=playerUI.playerInfo.sex
    local path = sex == 2 and "pdk/sound/female/" or "pdk/sound/male/"
    self:PlaySound(path .. 'onlyone', 'onlyone')
    self:SoundBaodanOfRinging()
end

-- function PDKTableView:ShowPDKSummary(data)----------结算
   
-- end
function PDKTableView:ShowPlayerBq(index,bIndex)---玩家表情显示
    local playerUI=self:GetPlayer(index) --self.playerList[1]
    local sps={}
    local list = string.split(PDK_Static_Data.BqConfig[bIndex], ",")
    local count=list[2]
    for i=1,count do
        local spName='desk_bq'..bIndex..'_'..i
        sps[i]=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(bqIconAtlasPath, spName)
    end
    playerUI.AnimationController:PlayAnimation(1,sps,true,true,0.13,2.3,0.4,false)

    local sex = playerUI.playerInfo.sex
    local path = sex == 2 and "public/sound/biaoqing/female/" or "public/sound/biaoqing/male/"
    local randindex = 1
    local soundnum = string.split(PDK_Static_Data.REExpressionConfig[bIndex], ",")[2]
    local randindex = math.random( 1, soundnum)
    local soundName = "biaoqing"..bIndex.."_"..randindex
    path = path..soundName..".bytes"
    ModuleCache.SoundManager.play_sound('public', path, soundName)
end

function PDKTableView:InitYYContent()
    local Str=PDK_Static_Data.KuaiJieYu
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

function PDKTableView:ShowPlayerSaid(index,sIndex)---玩家快捷语显示
    local playerUI=self:GetPlayer(index)
    local sex=playerUI.playerInfo.sex
    local path = ""
    if sex == 2 then
        path="public/sound/biaoqing/female/" 
    else
        path="public/sound/biaoqing/male/" 
    end
    local soundName=tostring(sIndex)
    ModuleCache.SoundManager.play_sound('public', path..soundName .. ".bytes", soundName)
    local sText= ModuleCache.ComponentManager.GetComponentInChildren(playerUI.yyBg,ComponentTypeName.Text)
    sText.text= PDK_Static_Data.KuaiJieYu[sIndex]
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.yyBg, true)
    coroutine.start(function ()
        coroutine.wait(2)
        local canvas = ModuleCache.ComponentManager.GetComponent(playerUI.yyBg, ComponentTypeName.CanvasGroup)
        DoTweenBridge.DOFade(canvas, 0, 0.4):OnComplete(function() 
            playerUI.yyBg:SetActive(false)
            canvas.alpha = 1
        end)
    end)
end

function PDKTableView:ShowMoreTip(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.tip, isShow)
end

function PDKTableView:ShowLeftCardsNum(data)
    local playerUI=self:GetPlayer(data.pcode) 
    if playerUI~=nil then
        playerUI.leftCardsText.text=''..data.lcc
    end
end

function PDKTableView:StartFaPaiAni(curtime)---发牌动画
    local duration=1.2
    ModuleCache.ComponentUtil.SafeSetActive(self.cardsAni, true)
    local playerNum=3
    local eachCardsNum=self.module.roomInfo.pdkt==1 and 16 or 15
    local haveFaNum=0
    local pdChildrens=TableUtil.get_all_child(self.cardsAni_paidui)
    for i=1, #pdChildrens do
        if i>eachCardsNum*playerNum then
            pdChildrens[i]:SetActive(false)
        else
            pdChildrens[i]:SetActive(true)
        end
    end

    for i=1,3 do
        local childrens=TableUtil.get_all_child(self.cardsAni_paiParents[i])
        local startPos= self.cardsAni_paiParents[i].transform.localPosition
        local endPos= self.cardsAni_paiEndPos[i].transform.localPosition
        ----HelpFun.LogMain(i..'--------------endPos.x:'..endPos.x..'--------------endPos.y:'..endPos.y)
        ----HelpFun.LogMain(i..'--------------startPos.x:'..startPos.x..'--------------startPos.y:'..startPos.y)
        local moveLen=0
        if i==1 then
            moveLen=endPos.y-startPos.y --math.abs()
        else
            moveLen=endPos.x-startPos.x
        end
        ----HelpFun.LogMain('——————————————————moveLen—————————————————：'..moveLen)
        for j=1 , #childrens do
            if j>eachCardsNum then
                childrens[j]:SetActive(false)
            else
                childrens[j]:SetActive(true)
                local sp =ModuleCache.ComponentManager.GetComponentInChildren(childrens[j],ComponentTypeName.Image)
                sp.color=UnityEngine.Color(1,1,1,0)
                local pos=childrens[j].transform.localPosition
                local sequence = self:create_sequence()
                if i==1 then
                    sequence:Append(childrens[j].transform:DOLocalMoveY(moveLen, duration))
                else 
                    sequence:Append(childrens[j].transform:DOLocalMoveX(moveLen, duration))
                end
                sequence:Join(sp:DOFade(1, duration)):SetEase(Tween.Ease.InQuad)
                sequence:SetDelay(curtime*j)
                sequence:InsertCallback(curtime*j,function()
                    haveFaNum=haveFaNum+1
                    pdChildrens[haveFaNum]:SetActive(false)
                end)
                sequence:OnComplete(function()
                    childrens[j]:SetActive(false)
                    childrens[j].transform.localPosition=pos
                    self.playerList[i].leftCardsText.text=''..j
                end)
            end
        end
    end 
end

function PDKTableView:ShowBoomAni(playerIndex)---------炸弹动画
    self:SoundBomb()
    --self:BoomPointsChange(playerIndex)
    local playerUI=self:GetPlayer(playerIndex)
    local startPos=playerUI.bombStartAni.transform.parent.parent.localPosition
    playerUI.bombStartAni.transform.parent.gameObject:SetActive(true)
    playerUI.bombStartAni:Play('boob_chuxian',0,0)
    coroutine.start(function ()
        coroutine.wait(1.033)
        playerUI.bombStartAni.transform.parent.gameObject:SetActive(false)
        for i=1 ,2 do
            self.bombMoveAni[i].transform.parent.gameObject:SetActive(false)
            self.bombMoveAni[i].transform.parent.localPosition=startPos
        end
        local indexs={}
        for k,v in pairs(self.allPlayerIndexs) do
            if v ~= nil then
               table.insert(indexs,v)
            end
        end
        for i=1,#indexs do
            if indexs[i]==playerIndex then
                table.remove(indexs,i)
            end
        end
        for i=1,#indexs do
            self.bombMoveAni[i].transform.parent.gameObject:SetActive(true)
            local targetUI= self:GetPlayer(indexs[i])
            local endPos=targetUI.bombMoveEndTrans.localPosition
            local sequence = self:create_sequence()
            sequence:Append(self.bombMoveAni[i].transform.parent:DOLocalMove(endPos, 0.2))
            sequence:OnStart(function()
                self.bombMoveAni[i]:Play('boob_xuanzhuan',0,0)
            end)
            sequence:OnComplete(function ()
                self.bombMoveAni[i].transform.parent.gameObject:SetActive(false)
                targetUI.bombEndAni.transform.parent.gameObject:SetActive(true)
                targetUI.bombEndAni:Play('bomb_zhadanren',0,0)
            end)
        end
    end)
    -------------老的炸弹特效不用了
    -- local aniInfo={
    --     'Ani_BigBoom_,10',
    --     'Ani_KingBoom_,9',
    --     'Ani_SmallBoom_,10',
    -- }
    -- local playerUI=self:GetPlayer(playerIndex)
    -- local index = math.random( 1,#aniInfo)
    -- local sps={}
    -- local list = string.split(aniInfo[index], ",")
    -- local count=list[2]
    -- for i=1,count do
    --     local spName=list[1]..i
    --     sps[i]=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(boomIconAtlasPath, spName)
    -- end
    -- playerUI.boomAnimationController:PlayAnimation(1,sps,false,true,0.1,2,0.5,true)
end

function PDKTableView:PlayFijiAni(index)
    self:SoundFeiji()
    local playerUI=self:GetPlayer(index)
    playerUI.fijiAni.transform.parent.gameObject:SetActive(true)
    playerUI.fijiAni:Play('feiji',0,0)
end

function PDKTableView:ShowBatteryAndTimeInfo()
    self.timeText.text = os.date("%H:%M", os.time())
    --local batteryValue = GameSDKInterface:GetCurBatteryLevel()
    --batteryValue = batteryValue / 100
    --self.batteryImage.fillAmount = batteryValue
end

function PDKTableView:RefreshPowerandXinhao()------------电池电量wifi以及网络信号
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

--播放语音
function PDKTableView:Playvoice(data)
    local playerUI = self:GetPlayer(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, true)
        playerUI.voiceaniAni:Play('yuyin_tanchu',0,0)
    end
end

function PDKTableView:Onvoicestop(data)
    local playerUI = self:GetPlayer(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, false)
    end
end

function PDKTableView:ReceiveJsMessage(data)--收到小局结算消息
    self:ClearUIWhenJs()--结算弹出时不完全清理界面
    local winnersIndexs=data.wpcs
    local playerInfos=data.items
    for i=1,#playerInfos do
        if  not stringutil.IsNullOrEmpty(playerInfos[i].uid)  then
            local isWin = false
            local index = playerInfos[i].pcode
            for k,v in pairs(winnersIndexs) do
                if v ~= nil then
                    if v==index then
                        isWin=true
                        break
                    end
                end
            end
            if not isWin and  playerInfos[i].PDKisChunTian==1 then
                local playerUI = self:GetPlayer(index)
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.qgAni.transform.parent.gameObject, true)
                playerUI.qgAni:Play('quanguan',0,0)
                self:SoundQg()
            end
        end  
    end
end

function PDKTableView:GetSelectedCards()----获取已经选择牌的Str
    local str =''
    local cardStr=''
    local sortcards = {}
    for k,v in pairs(self.module.logic.selectCardList) do
        -- print("GetSelectedCards k="..k.."v="..v.moveRoot.name)
        if v ~= nil then
            table.insert(sortcards, k)
        end
    end

    table.sort(sortcards, function(t1, t2) return t1 < t2 end)
    for k,index in ipairs(sortcards) do
        v = self.module.logic.selectCardList[index]
        -- print("GetSelectedCards k2="..k.."v2="..v.moveRoot.name)
		if v ~= nil then
			str=str..v.moveRoot.name..','
		end
    end

    if stringutil.IsNullOrEmpty(str) then
        cardStr=''
    else
        --local len=string.len(str)
        --cardStr=string.sub(str, 1, len)
        cardStr=string.sub(str, 1, -2)
    end
    return cardStr
end

function PDKTableView:PlaySound(fullpath, soundName)
	-- print("PlaySound----------"..fullpath..soundName)
	ModuleCache.SoundManager.play_sound('pdk', fullpath .. ".bytes", soundName)
end

function PDKTableView:OnPlaySoundAndSp(index,pxId,cardslist)
    ----HelpFun.LogMain('牌型和cardslist————————————————————————————————————————————'..pxId..'——————————————————'..cardslist)
    local list = string.split(cardslist, ",")
    local cardsCounts = #list
    local num = tonumber(string.sub(list[1],2)) 
    local playerUI=self:GetPlayer(index)
    local sex=playerUI.playerInfo.sex
    local path = ""
    if sex == 2 then
        path="pdk/sound/female/"
    else
        path="pdk/sound/male/"
    end
    local soundName=''
    if pxId == 1 then-------单张
        soundName = 'one_'..num
    elseif pxId==2 then-------对子
        soundName = 'double_'..num
    elseif pxId==3 then-------连对
        soundName = 's_2'
    elseif pxId==4 then-------三条
        soundName = 'three'
        if cardsCounts==4 then-------三带一
            soundName='threeandone'
        elseif cardsCounts==5 then-------三带二
            soundName = 'threeandtwo'
        end 
        self:PlayCardPattern(index,pxId,cardsCounts)
    elseif pxId==5 then-------飞机
        soundName = 's_3'
        self:PlayFijiAni(index)
    elseif pxId==6 then-------顺子
        soundName = 'series'
        self:PlayCardPattern(index,pxId,cardsCounts)
    elseif pxId==7 then-------炸弹
        soundName = 'bomb'
        self:ShowBoomAni(index)
    elseif pxId==8 then-------连环炸
        soundName = 'bomb'
        self:ShowBoomAni(index)
    elseif pxId==9 then-------飞机
        soundName = 'plane'
        self:PlayFijiAni(index)
    elseif pxId==10 then-------四带
        if cardsCounts==6 then-------四带二
            soundName='sidaier'
        elseif cardsCounts==7 then-------四带三
            soundName = 'fourandthree'
        elseif cardsCounts==8 then-------三带两对
            soundName = 'sidailiangdui'
        end 
        self:PlayCardPattern(index,pxId,cardsCounts)
    elseif pxId==11 then-------连对
        soundName = 'seriestwo' 
        self:PlayCardPattern(index,pxId,cardsCounts)
    end
    if soundName ~= "" then
		self:PlaySound(path .. soundName, soundName)
    end
end

function PDKTableView:PlayCardPattern(index,pxId,cardsCounts)
    self:SoundOtherPaixing()
    ----HelpFun.LogMain('————————————————————index:'..index..'    ——pxId：'..pxId..'    ——cardsCounts:'..cardsCounts)
    local playerUI=self:GetPlayer(index)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.palyedSp.gameObject, true)
    local spName=''
    if pxId==4 then
        if cardsCounts==3 then-------三条
            spName='santiao'
        elseif cardsCounts==4 then-------三带一
            spName = 'sandaiyi'
        elseif cardsCounts==5 then-------三带二
            spName = 'sandaier'
        end 
    elseif pxId==6 then-------顺子
        spName = 'shunzi'
    elseif pxId==10 then
        if cardsCounts==6 then-------四带二
            spName='sidaier'
        elseif cardsCounts==7 then-------四带三
            spName = 'sidaisan'
        elseif cardsCounts==8 then-------四带两对
            spName = 'sidailiangdui'
        end 
    elseif pxId==11 then-------连对
        spName = 'liandui'
    else
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.palyedSp, false)
    end
    ----HelpFun.LogMain('牌型图片名字————————————————————————————————————————————'..spName)
    playerUI.paixingAniSp[1].sprite= ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(pdkTableAtlasPath, spName)
    playerUI.paixingAniSp[2].sprite= ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(pdkTableAtlasPath, spName)
    playerUI.paixingAniSp[1]:SetNativeSize()
    playerUI.paixingAniSp[2]:SetNativeSize()
    playerUI.paixingAni:Play('paixing',0,0)
end
 
--播放过牌音效
function PDKTableView:PlayPassSound(sex)
    if sex == 2 then
        path="pdk/sound/female/"
    else
        path="pdk/sound/male/"
    end
	local list = {'not_1', 'not_2', 'not_3'}
	local soundName = list[math.random( 1,#list)]
	self:PlaySound(path .. soundName, soundName)
end

------------------------------------------------------------------------------------------------音效

local effectPath='pdk/sound/'

function PDKTableView:SoundFaPai()--发牌
	local soundName = 'fapai'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundChooseCards()--点选牌
	local soundName = 'choosecards'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundPlayCards()--打出牌
	local soundName = 'playcards'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundHitDesk()--过.敲桌子
	local soundName = 'hitdesk'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundBaodanOfRinging ()--报单铃声
	local soundName = 'baodanofringing'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundBeginGame()--开始游戏
	local soundName = 'begingame'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundBomb()--炸弹
	local soundName = 'bomb'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundFeiji()--飞机
	local soundName = 'feiji'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundOtherPaixing()--其他牌型
	local soundName = 'otherpaixing'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundCountdownF()--倒计时
	local soundName = 'countdownf'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundCountdownS()--最后倒计时
	local soundName = 'countdowns'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundGold()--飞金币
	local soundName = 'gold'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTableView:SoundQg()--飞金币
	local soundName = 'pdk_qg'
	self:PlaySound(effectPath .. soundName, soundName)
end

--播放明牌音效
function PDKTableView:playMingPaiSound(male)
	local path = femalePath .. 'action/'
	if(male)then
		path = malePath .. 'action/'
	end
	local soundName = 'share'
	self:PlaySound(path .. soundName, soundName)
end

function PDKTableView:PlayMusic(fullpath, soundName)
	ModuleCache.SoundManager.play_music('pdk', fullpath .. ".bytes", soundName, true)
end

--播放背景音乐
function PDKTableView:PlayBgm()
	local list = {'bg1', 'bg2', 'bg3'}
	local soundName = list[math.random( 1,#list)]
	self:PlayMusic(musicPath .. soundName, soundName)
end

return  PDKTableView