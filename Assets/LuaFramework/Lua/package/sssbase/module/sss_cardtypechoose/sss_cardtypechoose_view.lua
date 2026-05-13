




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local SSSCardTypeChooseView = class('SSSCardTypeChooseView', View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "sssbase/module/table/sssbase_tablecard.atlas"
local cardtypechooseAtlasPaht = "sssbase/module/cardtypechoose/sssbase_cardtypechoose.atlas"

local string = string

function SSSCardTypeChooseView:initialize(...)
    View.initialize(self, "sssbase/module/cardtypechoose/sss_cardtypechoose.prefab", "SSS_CardTypeChoose", 1)

    self.daoSelectParent = GetComponentWithPath(self.root, "root/daoSelect", ComponentTypeName.Transform).gameObject

    self.handCardList = {}
    self.handParent = GetComponentWithPath(self.root, "root/CardsParent", ComponentTypeName.Transform).gameObject
    self.handCardList[1] = GetComponentWithPath(self.root, "root/CardsParent/1", ComponentTypeName.Transform).gameObject
    self.handImageCardList = {}
   

    self.cardTypeList = {}
    self.cardTypeBtnParent = GetComponentWithPath(self.root, "root/btnParent/", ComponentTypeName.Transform).gameObject
    for i = 1, 15 do
        local button = GetComponentWithPath(self.root, "root/btnParent/" .. i, ComponentTypeName.Button)
        self.cardTypeList[i] = button
    end

    self.daoCardList = {}
    for i = 1, 13 do
        local Image = GetComponentWithPath(self.root, "root/DaoCards/card_" .. i, ComponentTypeName.Image)
        self.daoCardList[i] = Image
    end

    self.daoIconList = {}
    for i = 1, 3 do
        local image = GetComponentWithPath(self.root, "root/dao_icon_" .. i, ComponentTypeName.Image)
        self.daoIconList[i] = image
    end

    self.daoCloseList =  {}
    self.daoCloseParent = GetComponentWithPath(self.root, "root/btn_cancel", ComponentTypeName.Transform).gameObject
    for i = 1, 3 do
        local obj = GetComponentWithPath(self.root, "root/btn_cancel/" .. i, ComponentTypeName.Transform).gameObject
        self.daoCloseList[i] = obj
    end

    --self.countDownText = GetComponentWithPath(self.root, "root/CountdownPanel/Text", ComponentTypeName.Text)
    self.confirmBntParent = GetComponentWithPath(self.root, "root/btn_confirm_cancel_bg", ComponentTypeName.Transform).gameObject
    self.confirmBtn = GetComponentWithPath(self.root, "root/btn_confirm_cancel_bg/btn_confirm", ComponentTypeName.Transform).gameObject
    self.cancelBtn = GetComponentWithPath(self.root, "root/btn_confirm_cancel_bg/btn_cancel", ComponentTypeName.Transform).gameObject

    self.countdownPanel = self.CachedComponents["Public_Clock"]
    self.countdownText =   self.CachedComponents["clocktxt"]

    self.cancelcardbtn =   self.CachedComponents["cancelcardbtn"]

end

function SSSCardTypeChooseView:InitUI()
    
    self:HideDaoCardList()

    

    for i = 1, #self.daoIconList do
        ModuleCache.ComponentUtil.SafeSetActive(self.daoIconList[i].gameObject, false)
    end

    for i = 1, #self.daoCloseList do
        ModuleCache.ComponentUtil.SafeSetActive(self.daoCloseList[i], false)
    end


   
end

function SSSCardTypeChooseView:HideDaoCardList()
    for i = 1, #self.daoCardList do
        ModuleCache.ComponentUtil.SafeSetActive(self.daoCardList[i].gameObject, false)
    end
end

function SSSCardTypeChooseView:ShowDaoCard(startPos, cards)
    if string.tostring(cards) == "" then
        return
    end

    local list = string.split(cards, ",")
    for i = 1, #list do
        local image = self.daoCardList[i + startPos]
        if image ~= nil then
            ModuleCache.ComponentUtil.SafeSetActive(image.gameObject, true)
            image.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, list[i])
        end
    end
end

function SSSCardTypeChooseView:ShowDaoCardType(index, cardType)
    
    local image = self.daoIconList[index]
    
    ModuleCache.ComponentUtil.SafeSetActive(image.gameObject, cardType > 0)
    ModuleCache.ComponentUtil.SafeSetActive(self.daoCloseList[index], cardType > 0)

    if cardType > 0 then
        image.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardtypechooseAtlasPaht, "ct_" .. cardType)
        image:SetNativeSize()
    end
end

function SSSCardTypeChooseView:ShowHandCard(singleChoices)
    self:HideHandCardList()
    if string.tostring(singleChoices.lcs) == "" then
        ModuleCache.ComponentUtil.SafeSetActive(self.confirmBntParent, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.cardTypeBtnParent, false)
        return
    end

    ModuleCache.ComponentUtil.SafeSetActive(self.confirmBntParent, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.cardTypeBtnParent, true)
    self.cards = string.split(singleChoices.lcs, ',')
    for i = 1, #self.cards do
        local item = nil
        if i > #self.handCardList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.handCardList[1], self.handParent)
            self.handCardList[i] = item
            item.name = tostring(i)
        else
            item = self.handCardList[i]
        end
       
        local cardImage =  GetComponentWithPath(item, "image", ComponentTypeName.Image)
        cardImage.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, self.cards[i])
        ModuleCache.ComponentUtil.SafeSetActive(item, true)

        self.handImageCardList[i] = cardImage.gameObject
    end

    self:HideCardTypeBtn()

    for i = 1, #singleChoices.items do 
        local button = self.cardTypeList[singleChoices.items[i].roadType]
        if button ~= nil then
            button.interactable = true
        end
    end

end

function SSSCardTypeChooseView:HideCardTypeBtn( )
    for i = 1, 15 do
        if self.cardTypeList[i] ~= nil then
            self.cardTypeList[i].interactable = false
        end
    end
end

function SSSCardTypeChooseView:HideHandCardList( )
    for i = 1, #self.handCardList do
        ModuleCache.ComponentUtil.SafeSetActive(self.handCardList[i], false)
    end
end

function SSSCardTypeChooseView:ShowCountDOwnTime(cd )
    if string.tostring(cd) == "" then
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, false)
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, true)
        self.countdownText.text = cd
    end
end

return  SSSCardTypeChooseView