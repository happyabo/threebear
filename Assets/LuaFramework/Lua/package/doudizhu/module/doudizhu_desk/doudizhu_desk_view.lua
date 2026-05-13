




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require('package.public.module.game_base.game_base_view')
local DouDiZhuDeskView = class('DouDiZhuDeskView', View)
local Manager = require("manager.function_manager")
local pokerAtlasPath = "publictable/module/pokertable/publictable_pokertablepoker.atlas"
local smallPokerAtlasPath = "publictable/module/pokertable/publictable_pokertablepokersmall.atlas"
local DouDiZhu_Static_Data = require('package.doudizhu.model.doudizhu_static_data')
function DouDiZhuDeskView:initialize(...)
    View.initialize(self, "doudizhu/module/table/doudizhu_table.prefab", "DouDiZhu_Table", 0)
 
    --剩余三张牌和倍数
    self.goDeskTopCardRoot = GetComponentWithPath(self.root, "Top/DeskTopCards", ComponentTypeName.Transform).gameObject
    self.deskTopCardsArray = {}
    for i = 1,3  do
        local pokerHolder = {}
        pokerHolder.root = GetComponentWithPath(self.goDeskTopCardRoot, "Poker"..i, ComponentTypeName.Transform).gameObject
        pokerHolder.face = GetComponentWithPath(pokerHolder.root, "face", ComponentTypeName.Image);
        pokerHolder.back = GetComponentWithPath(pokerHolder.root, "back", ComponentTypeName.Image);
        self.deskTopCardsArray[i] = pokerHolder
    end
    self.multipleText = GetComponentWithPath(self.root, "Top/DeskTopCards/multiple/multipleText", "TextWrap")

    --出牌按钮和叫地主，抢地方
    self.outTileButtons = GetComponentWithPath(self.root, "Buttons/OutTileButton", ComponentTypeName.Transform).gameObject
    self.buChuButton =  GetComponentWithPath(self.root, "Buttons/OutTileButton/ButtonBuChu", ComponentTypeName.Transform).gameObject

    self.qianDiZhuButtons = GetComponentWithPath(self.root, "Buttons/QianDiZhuButton", ComponentTypeName.Transform).gameObject
    self.jiaoDiZhuButtons = GetComponentWithPath(self.root, "Buttons/JiaoDiZhuButton", ComponentTypeName.Transform).gameObject

    --倒计时
    self.clockObj = GetComponentWithPath(self.root, "Other/Clock", ComponentTypeName.Transform).gameObject
    self.clockText = GetComponentWithPath(self.root, "Other/Clock/Text", "TextWrap")

    self:ShowJiaoDiZhuButton(false)
    self:ShowOutTileButton(false)
    self:ShowQianDiZhuButton(false)
    self:ShowClockObj(false)
    self:ShowTopCards(false)
	
	-- local size = ViewBaseData.GameScreenAdaptParam
    -- self:fixed_tran_size(Manager.FindObject(self.root, "Buttons"), size)
	-- self:fixed_tran_size(Manager.FindObject(self.root, "Top"), size)
	-- self:fixed_tran_size(Manager.FindObject(self.root, "PublicButtons"), size)
	-- self:fixed_tran_size(Manager.FindObject(self.root, "DispatchCardsEffect"), size)
	-- self:fixed_tran_size(Manager.FindObject(self.root, "AllPlayer"), size)
end


--初始化玩家UI
function DouDiZhuDeskView:InitAllPlayer()
    View.InitAllPlayer(self)

    for i = 1, #self.allPlayerUI do
        self.allPlayerUI[i].diZhuFlagObj = GetComponentWithPath(self.allPlayerUI[i].root, "dizhuflag", ComponentTypeName.Transform).gameObject
        self.allPlayerUI[i].nonMingFlagObj = GetComponentWithPath(self.allPlayerUI[i].root, "nonming", ComponentTypeName.Transform).gameObject
        self.allPlayerUI[i].surplusTileObj = GetComponentWithPath(self.allPlayerUI[i].root, "SurplusTile", ComponentTypeName.Transform).gameObject
        self.allPlayerUI[i].surplusText = GetComponentWithPath(self.allPlayerUI[i].root, "SurplusTile/count", "TextWrap")
        self.allPlayerUI[i].handCards = {}
        self.allPlayerUI[i].handCardRoot =  GetComponentWithPath(self.allPlayerUI[i].root, "handCards", ComponentTypeName.Transform).gameObject
        local card = {}
        card.root = GetComponentWithPath(self.allPlayerUI[i].root, "handCards/1", ComponentTypeName.Transform).gameObject
        card.moveRoot = GetComponentWithPath(card.root, "moveRoot", ComponentTypeName.Transform)
        card.face = GetComponentWithPath(card.root, "moveRoot/face", ComponentTypeName.Image)
        self.allPlayerUI[i].handCards[1] = card
        ModuleCache.ComponentUtil.SafeSetActive(self.allPlayerUI[i].handCards[1].root, false)  
       
        self.allPlayerUI[i].outCards = {}
        self.allPlayerUI[i].outCardRoot =  GetComponentWithPath(self.allPlayerUI[i].root, "outCards", ComponentTypeName.Transform).gameObject
        local outCard = {}
        outCard.root =  GetComponentWithPath(self.allPlayerUI[i].root, "outCards/1", ComponentTypeName.Transform).gameObject
        outCard.face = GetComponentWithPath(self.allPlayerUI[i].root, "outCards/1/face", ComponentTypeName.Image)
        self.allPlayerUI[i].outCards[1] = outCard
        ModuleCache.ComponentUtil.SafeSetActive(self.allPlayerUI[i].handCards[1].root, false)  
        self:HideHandTile(self.allPlayerUI[i])
        self:HideOutTile(i)
        self:ShowPlayerDiZhu(self.allPlayerUI[i], false)
        self:ShowPlayerNonMing(self.allPlayerUI[i], false)
        self:ShowPlayerSurplus(i)
    end
end

--显示出牌按钮 1每轮开始出牌 2压牌 3要不起
function DouDiZhuDeskView:ShowOutTileButton(show, type)
    ModuleCache.ComponentUtil.SafeSetActive(self.outTileButtons, show)
    if type ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(self.buChuButton, type ~= 1)
        if type == 1 then
            
        elseif type == 2 then
            
        elseif type == 3 then
           
        end  
    end
end

--显示抢地主按钮
function DouDiZhuDeskView:ShowQianDiZhuButton(show)
    ModuleCache.ComponentUtil.SafeSetActive(self.qianDiZhuButtons, show)  
end

--显示叫地主按钮
function DouDiZhuDeskView:ShowJiaoDiZhuButton(show)
    ModuleCache.ComponentUtil.SafeSetActive(self.jiaoDiZhuButtons, show)  
end

--显示时钟按钮
function DouDiZhuDeskView:ShowClockObj(show, localIndex, showTime, isCenter)
    ModuleCache.ComponentUtil.SafeSetActive(self.clockObj, show)
    if localIndex ~= nil then
        if localIndex == 1 then
            if isCenter == true then
                self.clockObj.transform.localPosition = Vector3.New(0, -3, 0)
            else
                self.clockObj.transform.localPosition = Vector3.New(-121, -3, 0)
            end
            
        elseif localIndex == 2 then
            self.clockObj.transform.localPosition = Vector3.New(445, 120, 0)
        elseif localIndex == 3 then
            self.clockObj.transform.localPosition = Vector3.New(-445, 120, 0)
        end  
    end

    if showTime ~= nil then
        self:ShowClockVale(showTime)
    end
end

--显示时钟数值
function DouDiZhuDeskView:ShowClockVale(second)
    if self.clockEventID ~= nil then
        CSmartTimer:Kill(self.clockEventID)
    end

   self.clockTime = second
   self.clockText.text = tostring(second)
   local timeEvent = self:subscibe_time_event(second, false, 0):SetIntervalTime(1, function(t)
         if( self.clockTime > 0)then
             self.clockTime = self.clockTime - 1
         end
         self.clockText.text = tostring(self.clockTime)
    end):OnComplete(function(t)			
       print("倒计时结束")
    end)

    self.clockEventID = timeEvent.id
end

--显示地主
function DouDiZhuDeskView:ShowPlayerDiZhu(playerUI, show)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.diZhuFlagObj, show)  
end

--显示农民
function DouDiZhuDeskView:ShowPlayerNonMing(playerUI, show)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.nonMingFlagObj, show)  
end

--显示倍数
function DouDiZhuDeskView:ShowMultiple(multiple)
    self.multipleText.text =  tostring(multiple)
end  

--显示三张牌
function DouDiZhuDeskView:ShowTopCards(show)
    ModuleCache.ComponentUtil.SafeSetActive(self.goDeskTopCardRoot, show)  
end

--隐藏玩家手牌
function DouDiZhuDeskView:HideHandTile(playerUI)

    for i = 1, #playerUI.handCards do
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.handCards[i].root, false)  
    end
end

--隐藏玩家出的牌
function DouDiZhuDeskView:HideOutTile(localIndex)
    local playerUI = self.allPlayerUI[localIndex]
    if localIndex ~= nil then
        for i = 1, #playerUI.outCards do
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.outCards[i].root, false)  
        end
    end
    
end

--显示玩家剩余牌数
function DouDiZhuDeskView:ShowPlayerSurplus(localIndex, surplusCount)
    local playerUI = self.allPlayerUI[localIndex]
    if playerUI ~= nil then
        if surplusCount == nil then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.surplusTileObj, false)  
        else
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.surplusTileObj, true)
            playerUI.surplusText.text = tostring(surplusCount)
        end
       
    end
end

--显示玩家的手牌
function DouDiZhuDeskView:ShowPlayerHandPoker(userInfo, localIndex)
    local playerUI = self.allPlayerUI[localIndex]
    if playerUI == nil then
        return
    end

    local pokerLen = #userInfo.handPokerList
    for i = 1, pokerLen do
        if #playerUI.handCards < i then
            --创建牌
            local temp = ModuleCache.ComponentUtil.InstantiateLocal(playerUI.handCards[1].root, playerUI.handCardRoot)
            local card = {}
            card.root = temp
            card.moveRoot = GetComponentWithPath(card.root, "moveRoot", ComponentTypeName.Transform)
            card.face = GetComponentWithPath(card.root, "moveRoot/face", ComponentTypeName.Image)
            playerUI.handCards[i] = card
            temp.name = tostring(i)
        end
        self:ShowSinglePoker(playerUI.handCards[i], userInfo.handPokerList[i])
    end

    for i = pokerLen + 1, #playerUI.handCards do
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.handCards[i].root, false)  
    end

end

--显示一张牌
function DouDiZhuDeskView:ShowSinglePoker(cardUI, Poker)
    ModuleCache.ComponentUtil.SafeSetActive(cardUI.root, true)
    if Poker == nil then
        cardUI.face.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(pokerAtlasPath, DouDiZhu_Static_Data.PaiBackSpriteName)
    else
        cardUI.face.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(pokerAtlasPath, Poker:GetSpriteName())
    end
    
end

--显示玩家出的牌
function DouDiZhuDeskView:ShowPlayerOutPoker(userInfo, localIndex)
    local playerUI = self.allPlayerUI[localIndex]
    if playerUI == nil then
        return
    end

    local pokerLen = #userInfo.outPaiList
    for i = 1, pokerLen do
        if #playerUI.outCards < i then
            --创建牌
            local temp = ModuleCache.ComponentUtil.InstantiateLocal(playerUI.outCards[1].root, playerUI.outCardRoot)
            local card = {}
            card.root = temp
            --card.moveRoot = GetComponentWithPath(card.root, "moveRoot", ComponentTypeName.Transform)
            card.face = GetComponentWithPath(card.root, "face", ComponentTypeName.Image)
            playerUI.outCards[i] = card
            temp.name = tostring(i)
        end
        self:ShowSinglePoker(playerUI.outCards[i], userInfo.outPaiList[i])
    end

    for i = pokerLen + 1, #playerUI.outCards do
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.outCards[i].root, false)  
    end

end


--显示底牌和倍数
function DouDiZhuDeskView:ShowDiPai(diPai, beiShu)
    ModuleCache.ComponentUtil.SafeSetActive(self.goDeskTopCardRoot, true)  
    
    for i = 1, #self.deskTopCardsArray do
        if diPai == nil then
            self:ShowSingleSamllPoker(self.deskTopCardsArray[i], nil)
        else
            self:ShowSingleSamllPoker(self.deskTopCardsArray[i], diPai[i])
        end
    end
    self:ShowBeiShu(beiShu)
end

--显示倍数
function DouDiZhuDeskView:ShowBeiShu(beiShu)
    self.multipleText.text = tostring(beiShu)
end

--显示一张牌(小牌)
function DouDiZhuDeskView:ShowSingleSamllPoker(cardUI, Poker)
    ModuleCache.ComponentUtil.SafeSetActive(cardUI.root, true)
    if Poker == nil then
        cardUI.face.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(smallPokerAtlasPath, DouDiZhu_Static_Data.PaiBackSpriteName)
    else
        cardUI.face.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(smallPokerAtlasPath, Poker:GetSpriteName())
    end
end

--显示玩家地主
function DouDiZhuDeskView:ShowPlayerDiZhuOrNoneMeng(localIndex, isShow, isDiZhu)
    local playerUI = self.allPlayerUI[localIndex]
    if playerUI ~= nil then
        self:ShowPlayerDiZhu(playerUI, isDiZhu and isShow)
        self:ShowPlayerNonMing(playerUI, (not isDiZhu) and isShow)
    end
end


--把上局的UI清除
function DouDiZhuDeskView:ResetLastUI()
    self:ShowClockObj(false)
    for i = 1, #self.allPlayerUI do
        self:HideHandTile(self.allPlayerUI[i])
        self:HideOutTile(i)
        self:ShowPlayerDiZhu(self.allPlayerUI[i], false)
        self:ShowPlayerNonMing(self.allPlayerUI[i], false)
        self:ShowPlayerSurplus(i)
    end
end

return  DouDiZhuDeskView