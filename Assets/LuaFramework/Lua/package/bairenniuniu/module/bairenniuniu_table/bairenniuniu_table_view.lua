




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local BaiRenNiuNiuTableView = class('BaiRenNiuNiuTableView', View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "publictable/module/poker/publictable_poker.atlas"
local baiRenAtlasPaht = "publictable/module/bairentable/publictable_bairentable.atlas"
local baiRenNiuNiuAtlasPaht = "bairenniuniu/module/table/bairenniuniu_table.atlas"

local string = string

function BaiRenNiuNiuTableView:initialize(...)
    View.initialize(self, "bairenniuniu/module/table/bairenniuniu_table.prefab", "BaiRenNiuNiu_Table", 0)

    self.roomInfoText = GetComponentWithPath(self.root, "top_left/RoomInfo/info", ComponentTypeName.Text)
    self.exitButton = GetComponentWithPath(self.root, "top_right/exitBtn", ComponentTypeName.Transform).gameObject
    self.shangZhuangButton = GetComponentWithPath(self.root, "top_Banker/shangZhuangBtn", ComponentTypeName.Transform).gameObject
    self.xiaZhuangButton = GetComponentWithPath(self.root, "top_Banker/xiaZhuangBtn", ComponentTypeName.Transform).gameObject
    self.zhuangListButton = GetComponentWithPath(self.root, "top_Banker/ZhuangListBtn", ComponentTypeName.Transform).gameObject
    self.onLinePlayerButton = GetComponentWithPath(self.root, "down_left/onLineBtn", ComponentTypeName.Transform).gameObject
    self.probabilityButton = GetComponentWithPath(self.root, "down_left/probabilityBtn", ComponentTypeName.Transform).gameObject
    
    --神算子 富豪 3 - 6 自己 庄家
    self.playerList = {} 
    for i = 1, 7 do
        local obj = GetComponentWithPath(self.root, "Players/player" .. i, ComponentTypeName.Transform).gameObject
        local player = {}
        self:InitPlayer(player, obj)
        self.playerList[i] = player
    end

    local bankObj = GetComponentWithPath(self.root, "top_Banker/bank", ComponentTypeName.Transform).gameObject
    local bankPlayer = {}
    self:InitPlayer(bankPlayer, bankObj)
    self.playerList[8] = bankPlayer


    --筹码
    self.betList = {}
    self.betParent = GetComponentWithPath(self.root, "betSelect/list", ComponentTypeName.Transform).gameObject
    self.betList[1] =  GetComponentWithPath(self.root, "betSelect/list/1", ComponentTypeName.Button)
    self.selectBetObj = GetComponentWithPath(self.root, "betSelect/select", ComponentTypeName.Transform).gameObject

    --黑红梅方
    self.BetAreaList = {}
    for i = 1, 4 do
        local betArea = {}
        betArea.root = GetComponentWithPath(self.root, "BetArea/Img_" .. i, ComponentTypeName.Transform).gameObject
        betArea.historyResultRoot = GetComponentWithPath(betArea.root, "historyresult", ComponentTypeName.Transform).gameObject
        betArea.historyResultItemList  = {} 
        betArea.historyResultItemList[1] = GetComponentWithPath(betArea.root, "historyresult/1", ComponentTypeName.Transform).gameObject
        betArea.betRoot = GetComponentWithPath(betArea.root, "bet", ComponentTypeName.Transform).gameObject
        betArea.betList = {}
        betArea.betList[1] = GetComponentWithPath(betArea.root, "bet/1", ComponentTypeName.Transform).gameObject
        betArea.resultTypeRoot = GetComponentWithPath(betArea.root, "result", ComponentTypeName.Transform).gameObject
        betArea.resultTypeImage =  GetComponentWithPath(betArea.root, "result/type", ComponentTypeName.Image)
        betArea.cardRoot = GetComponentWithPath(betArea.root, "card", ComponentTypeName.Transform).gameObject
        betArea.cardList = {}
        betArea.cardList[1] = GetComponentWithPath(betArea.root, "card/1", ComponentTypeName.Transform).gameObject
        betArea.allBetText = GetComponentWithPath(betArea.root, "allBet", ComponentTypeName.Text)
        betArea.myBetText = GetComponentWithPath(betArea.root, "myBet", ComponentTypeName.Text)
        self.BetAreaList[i] = betArea
    end

    --庄家
    self.bankArea = {}
    self.bankArea.root = GetComponentWithPath(self.root, "top_Banker/bank", ComponentTypeName.Transform).gameObject
    self.bankArea.betRoot = GetComponentWithPath(self.bankArea.root, "bet", ComponentTypeName.Transform).gameObject
    self.bankArea.resultTypeRoot = GetComponentWithPath( self.bankArea.root, "result", ComponentTypeName.Transform).gameObject
    self.bankArea.resultTypeImage =  GetComponentWithPath( self.bankArea.root, "result/type", ComponentTypeName.Image)
    self.bankArea.cardRoot = GetComponentWithPath( self.bankArea.root, "card", ComponentTypeName.Transform).gameObject
    self.bankArea.cardList = {}
    self.bankArea.cardList[1] = GetComponentWithPath( self.bankArea.root, "card/1", ComponentTypeName.Transform).gameObject
    

    --游戏状态
    self.startXiaZhuObj = GetComponentWithPath(self.root, "gameState/startXiaZhu", ComponentTypeName.Transform).gameObject
    self.stopXiaZhuObj = GetComponentWithPath(self.root, "gameState/stopXiaZhu", ComponentTypeName.Transform).gameObject
    self.waitNextObj = GetComponentWithPath(self.root, "gameState/wait", ComponentTypeName.Transform).gameObject
    self.clockObj = GetComponentWithPath(self.root, "gameState/clock", ComponentTypeName.Transform).gameObject
    self.clockTimeText = GetComponentWithPath(self.root, "gameState/clock/time", "TextWrap")


    self:ClearDesk()

end

function BaiRenNiuNiuTableView:InitPlayer(player, obj)
    player.root = obj
    player.headImage = GetComponentWithPath(obj, "head", ComponentTypeName.Image)
    player.nameText = GetComponentWithPath(obj, "name", ComponentTypeName.Text)
    player.goldText = GetComponentWithPath(obj, "goldValue", ComponentTypeName.Text)
    player.pointRoot = GetComponentWithPath(obj, "point", ComponentTypeName.Transform).gameObject
    player.pointText = GetComponentWithPath(obj, "point/text", ComponentTypeName.Text)
end

function BaiRenNiuNiuTableView:InitEvent()
    
end


function BaiRenNiuNiuTableView:ShowRoomInfo(roomInfo)
    self.roomInfoText.text = roomInfo.srt .. "\n" .. roomInfo.rd
end

--显示玩家
function BaiRenNiuNiuTableView:ShowPlayer(player, pos)
    local playerUI = self.playerList[pos]
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, player ~= nil)
        if player ~= nil then
            playerUI.nameText.text = player.un
            playerUI.goldText.text = player.pr
            HelpFun.DownLoadAndSetImage(player.ua, playerUI.headImage)
        end   
    end
end

--显示筹码
function BaiRenNiuNiuTableView:ShowBet(pos, difen, isShow)
    local button = nil
    if pos > #self.betList then
        local obj = ModuleCache.ComponentUtil.InstantiateLocal(self.betList[1].gameObject, self.betParent)
        button = ModuleCache.ComponentManager.GetComponent(obj, ComponentTypeName.Button)
        self.betList[pos] = button
        obj.name = tostring(pos)
    else
        button = self.betList[pos]
    end

    local valueText = GetComponentWithPath(button.gameObject, "text", ComponentTypeName.Text)
    valueText.text = difen


    local iconImage = ModuleCache.ComponentManager.GetComponent(button.gameObject, ComponentTypeName.Image)

    local v = tonumber(difen)
    iconImage.sprite = self:GetBetSprite(v)    
    button.interactable = isShow

    ModuleCache.ComponentUtil.SafeSetActive(button.gameObject, true)
end

function BaiRenNiuNiuTableView:SetCurrentSelectBet(pos)
    ModuleCache.ComponentUtil.SafeSetActive(self.selectBetObj, true)
    self.selectBetObj.transform:SetParent(self.betList[pos].transform)
    self.selectBetObj.transform.localPosition = Vector3.New(0, 5, 0)
end

function BaiRenNiuNiuTableView:GetBetSprite(v)
    if v <= 1 then
        return  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenAtlasPaht, "public_chouma_1w")
    elseif v < 10 then
        return   ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenAtlasPaht, "public_chouma_10w")
    elseif v < 50 then
        return  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenAtlasPaht, "public_chouma_100w")
    elseif v < 100 then
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenAtlasPaht, "public_chouma_500w")
    else
        return  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenAtlasPaht, "public_chouma_1000w")
    end
end

--显示筹码的状态
function BaiRenNiuNiuTableView:ShowBetState(pos, isShow)
    local button = self.betList[pos]
    if button ~= nil then
        button.interactable = isShow
    end
end

function BaiRenNiuNiuTableView:OnLineShowPlayerCards(BRDouNiuCardStatus)
    local cards = string.split(BRDouNiuCardStatus.nr.cs, ",")
    local playerUI = self:GetPlayerForCode(BRDouNiuCardStatus.fwc)
    if playerUI ~= nil then
        self:HidePlayerCard(playerUI)
        self:ShowPlayerCards(playerUI, cards)
        self:ShowCardResult(playerUI, BRDouNiuCardStatus.nr)

    end
end

function BaiRenNiuNiuTableView:ShowPlayerCards(playerUI, cards)
    for i = 1, #cards do
        local item = nil
        if i > #playerUI.cardList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(playerUI.cardList[1], playerUI.cardRoot)
            playerUI.cardList[i] = item
            item.name = tostring(i)
            item.transform.localPosition = Vector3.New(playerUI.cardList[1].transform.localPosition.x + (i - 1) * 25, playerUI.cardList[1].transform.localPosition.y,
            playerUI.cardList[1].transform.localPosition.z) 
        else
            item = playerUI.cardList[i]
        end
        local cardImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
        cardImage.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, "card_" .. cards[i])
        ModuleCache.ComponentUtil.SafeSetActive(item, true)
    end
end

function BaiRenNiuNiuTableView:NorShowPlayerCards(SendCard)
    local cards = string.split(SendCard.cards, ",")
    local playerUI = self:GetPlayerForCode(SendCard.fwc)
    if playerUI ~= nil then
        self:HidePlayerCard(playerUI)
        self:ShowPlayerCards(playerUI, cards)
    end
end

function BaiRenNiuNiuTableView:NorShowCardResult(ShowBRDouNiuResult)
    local playerUI = self:GetPlayerForCode(ShowBRDouNiuResult.fwc)
    if playerUI ~= nil then
        self:ShowCardResult(playerUI, ShowBRDouNiuResult.nr)
    end
end

function BaiRenNiuNiuTableView:ShowCardResult(playerUI, NiuResult)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.resultTypeRoot, true)
    if NiuResult.snt == 0 then
        if NiuResult.np == -1 then
            playerUI.resultTypeImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenNiuNiuAtlasPaht, "nn_bg_paixing_niu0")
        else
            playerUI.resultTypeImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenNiuNiuAtlasPaht, "nn_bg_paixing_niu" .. NiuResult.np)
        end
    else
        playerUI.resultTypeImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenNiuNiuAtlasPaht, "nn_bg_paixing_niu" .. (10 + NiuResult.snt))
    end
end


function BaiRenNiuNiuTableView:GetPlayerForCode( code)
    if code == 0 then
        return self.bankArea
    elseif code == 1 then
        return self.BetAreaList[2]
    elseif code == 2 then
        return self.BetAreaList[1]
    elseif code == 3 then
        return self.BetAreaList[3]
    elseif code == 4 then
        return self.BetAreaList[4]
    end
    return nil
end

function BaiRenNiuNiuTableView:ClearDesk()
    for i = 1, #self.BetAreaList do
        self:HidePlayerCard(self.BetAreaList[i])
        self:HidePlayerCardResult(self.BetAreaList[i])
    end

    self:HidePlayerCard(self.bankArea)
    self:HidePlayerCardResult(self.bankArea)
    self:HideBetList()
    self:HidePoint()
end

function BaiRenNiuNiuTableView:HidePlayerCard(playerUI)
    for i = 1, #playerUI.cardList do
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardList[i], false)
    end
end

function BaiRenNiuNiuTableView:HidePlayerCardResult(playerUI)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.resultTypeRoot, false)
end

function BaiRenNiuNiuTableView:HideClock(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.clockObj, isShow)
end

function BaiRenNiuNiuTableView:ShowStartXiaZhu(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.startXiaZhuObj, isShow)
    if isShow then
        CSmartTimer:Subscribe(0.5, false, 0):OnComplete(function(t)			
            ModuleCache.ComponentUtil.SafeSetActive(self.startXiaZhuObj, false)
        end)
    end
end

function BaiRenNiuNiuTableView:ShowStopXiaZhu(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.stopXiaZhuObj, isShow)
    if isShow then
        CSmartTimer:Subscribe(0.5, false, 0):OnComplete(function(t)			
            ModuleCache.ComponentUtil.SafeSetActive(self.stopXiaZhuObj, false)
        end)
    end
end

function BaiRenNiuNiuTableView:ShowWaitNext(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.waitNextObj, isShow)
end

function BaiRenNiuNiuTableView:HideBetList()
    for i = 1, #self.BetAreaList do
        for j = 1, #self.BetAreaList[i].betList do
            ModuleCache.ComponentUtil.SafeSetActive(self.BetAreaList[i].betList[j], false)
        end
        self.BetAreaList[i].allBetText.text = ""
        self.BetAreaList[i].myBetText.text = ""
    end
end

function BaiRenNiuNiuTableView:HidePoint( )
    for i = 1, #self.playerList do
        ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].pointRoot, false)
    end
   
end

function BaiRenNiuNiuTableView:FlayItem(PJ2TuiZhu, count, tarPos)
    local playerUI = self:GetPlayerForCode(PJ2TuiZhu.fangwei) 
    if playerUI ~= nil then
        local item = playerUI.betList[count]
        if item ~= nil then
            self:subscibe_time_event_on(0.4, function (t)
                local tart = self:GetPlayerPos(tarPos) 		
                item.transform:DOMove(tart, 0.3)

                self:subscibe_time_event_on(0.4, function(t)
                    ModuleCache.ComponentUtil.SafeSetActive(item, false)
                end)
            end)
        end
    end
end


function BaiRenNiuNiuTableView:ShowBetItem(PJ2TuiZhu, count, myCode, startPos)
    local playerUI = self:GetPlayerForCode(PJ2TuiZhu.fangwei) 
    if playerUI ~= nil then
        local item = nil
        if count > #playerUI.betList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(playerUI.betList[1], playerUI.betRoot)
            playerUI.betList[count] = item
        else
            item = playerUI.betList[count]
        end

        local valueText = GetComponentWithPath(item, "text", ComponentTypeName.Text)
        valueText.text = PJ2TuiZhu.difen
    
    
        local iconImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
    
        local v = tonumber(PJ2TuiZhu.difen)
        iconImage.sprite = self:GetBetSprite(v)    

        --自己
        if myCode == PJ2TuiZhu.pcode then
            playerUI.myBetText.text = tostring(PJ2TuiZhu.pd)
        end
        
        item.transform.position = self:GetPlayerPos(startPos)

        local tartPos = self:GetRandomPos(Vector3.New(0,0,0))

        ModuleCache.ComponentUtil.SafeSetActive(item, true)
        item.transform:DOLocalMove(tartPos, 0.4)
    end
end


function BaiRenNiuNiuTableView:GetRandomPos(pos)
    return Vector3.New(pos.x + math.random(-60, 60 ),  pos.y + math.random(-40, 50), pos.z)
end

function BaiRenNiuNiuTableView:GetPlayerPos(pos )
    local item = self.playerList[pos]
    if item ~= nil then
        return self.playerList[pos].root.transform.position
    else
        return self.onLinePlayerButton.transform.position
    end
end


function BaiRenNiuNiuTableView:ShowTotalXiaZhuCount(FangWeiTuiZhus)
    local playerUI = self:GetPlayerForCode(FangWeiTuiZhus.fangwei) 
    if playerUI ~= nil then
       playerUI.allBetText.text = tostring(FangWeiTuiZhus.fd)
    end
end

--显示上庄按钮和下庄按钮
function BaiRenNiuNiuTableView:ShowZhangButtonState( state)
    ModuleCache.ComponentUtil.SafeSetActive(self.shangZhuangButton, state == 0)
    ModuleCache.ComponentUtil.SafeSetActive(self.xiaZhuangButton, state == 1)
end

--显示黑红梅方的输赢结果
function BaiRenNiuNiuTableView:ShowHistoryResult(index, pos, result)
    local playerUI = self.BetAreaList[pos]
    if playerUI ~= nil then
        local item = nil
        if index > #playerUI.historyResultItemList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(playerUI.historyResultItemList[1], playerUI.historyResultRoot)
            playerUI.historyResultItemList[index] = item
            item.transform.localPosition = Vector3.New(playerUI.historyResultItemList[1].transform.localPosition.x + (index - 1) * 17, playerUI.historyResultItemList[1].transform.localPosition.y,
            playerUI.historyResultItemList[1].transform.localPosition.z) 
            item.name = tostring(index)
        else
            item = playerUI.historyResultItemList[index]
           
        end

        local iconImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
        
        if result == "1" then
            iconImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenNiuNiuAtlasPaht, "nn_ico_biaoji_ying")
        else
            iconImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenNiuNiuAtlasPaht, "nn_ico_biaoji_shu")
        end

    end
end

function BaiRenNiuNiuTableView:ShowPoint(point, pos)
    local player = self.playerList[pos]
    if player ~= nil then
        self:subscibe_time_event_on(0.5, function(t)
            ModuleCache.ComponentUtil.SafeSetActive(player.pointRoot, true)
            player.pointText.text = point > 0 and "+" .. tostring(point) or tostring(point)
            player.pointRoot.transform.localPosition = Vector3.New(0, 0, 0)
            player.pointRoot.transform:DOLocalMove(Vector3.New(0, 30, 0), 0.4)
        end)
    end
end

return  BaiRenNiuNiuTableView