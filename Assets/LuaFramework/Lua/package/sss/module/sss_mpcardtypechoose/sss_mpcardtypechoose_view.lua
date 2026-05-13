




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local SSSMPCardTypeChooseView = class('SSSMPCardTypeChooseView', View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "sssbase/module/table/sssbase_tablecard.atlas"
local cardtypechooseAtlasPaht = "sssbase/module/cardtypechoose/sssbase_cardtypechoose.atlas"
local json = require("cjson")
local SSS_MP_Static_Data = require('package.sss.module.sss_mp_static_data')

local string = string

function SSSMPCardTypeChooseView:initialize(...)
    View.initialize(self, "sss/module/cardtypechoose/sssmp_cardtypechoose.prefab", "SSSMP_CardTypeChoose", 1)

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

    self.SpecialCardBtn=self.CachedComponents["SpecialCardBtn"]
    self.mapaiobj=self.CachedComponents["mapaiobj"]
    self.wangpaiobj=self.CachedComponents["wangpaiobj"]
    self.mapaiimg=self.CachedComponents["mapaiimg"]
    self.wangpaiimg=self.CachedComponents["wangpaiimg"]

	self.mapaicolor=SSS_MP_Static_Data.mapaicolor
	self.baibiancolor=SSS_MP_Static_Data.baibiancolor
end

function SSSMPCardTypeChooseView:InitUI()
    
    self:HideDaoCardList()

    

    for i = 1, #self.daoIconList do
        ModuleCache.ComponentUtil.SafeSetActive(self.daoIconList[i].gameObject, false)
    end

    for i = 1, #self.daoCloseList do
        ModuleCache.ComponentUtil.SafeSetActive(self.daoCloseList[i], false)
    end


   
end

function SSSMPCardTypeChooseView:HideDaoCardList()
    for i = 1, #self.daoCardList do
        ModuleCache.ComponentUtil.SafeSetActive(self.daoCardList[i].gameObject, false)
    end
end

function SSSMPCardTypeChooseView:ShowDaoCard(startPos, cards)
    if string.tostring(cards) == "" then
        return
    end

    local list = string.split(cards, ",")
    for i = 1, #list do
        local image = self.daoCardList[i + startPos]
        if image ~= nil then
            ModuleCache.ComponentUtil.SafeSetActive(image.gameObject, true)
            image.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, list[i])
            local mapaijiao =  GetComponentWithPath(image.gameObject, "ma", ComponentTypeName.Image)
            local wangjiao =  GetComponentWithPath(image.gameObject, "wang", ComponentTypeName.Image)
            ModuleCache.ComponentUtil.SafeSetActive(mapaijiao.gameObject, false)
            ModuleCache.ComponentUtil.SafeSetActive(wangjiao.gameObject, false)
            image.color=Color.white
            if self.module.wnddata.mapai==list[i] then
                ModuleCache.ComponentUtil.SafeSetActive(mapaijiao.gameObject, true)
                image.color=self.mapaicolor
            elseif self.module.wnddata.baibian~=nil and self.module.wnddata.baibian~="" and self.module.wnddata.baibian~=json.null then
                local baibianstr = string.sub(self.module.wnddata.baibian, 2, 3)
                if string.find(list[i],baibianstr,1) ~=nil then
                ModuleCache.ComponentUtil.SafeSetActive(wangjiao.gameObject, true)
                image.color=self.baibiancolor
                end
            end
        end
    end
end

function SSSMPCardTypeChooseView:ShowDaoCardType(index, cardType)
    
    local image = self.daoIconList[index]
    
    ModuleCache.ComponentUtil.SafeSetActive(image.gameObject, cardType > 0)
    ModuleCache.ComponentUtil.SafeSetActive(self.daoCloseList[index], cardType > 0)

    if cardType > 0 then
        image.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("sss/module/cardtypechoose/sss_cardtypechoose.atlas", "ct_" .. cardType)
        image:SetNativeSize()
    end
end

function SSSMPCardTypeChooseView:ShowHandCard(singleChoices)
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
        local mapaijiao =  GetComponentWithPath(item, "image/ma", ComponentTypeName.Image)
        local wangjiao =  GetComponentWithPath(item, "image/wang", ComponentTypeName.Image)
        cardImage.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, self.cards[i])
        ModuleCache.ComponentUtil.SafeSetActive(mapaijiao.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(wangjiao.gameObject, false)
        cardImage.color=Color.white

        if self.module.wnddata.mapai==self.cards[i] then
            ModuleCache.ComponentUtil.SafeSetActive(mapaijiao.gameObject, true)
            cardImage.color=self.mapaicolor

        elseif self.module.wnddata.baibian~=nil and self.module.wnddata.baibian~="" and self.module.wnddata.baibian~=json.null then
            local baibianstr = string.sub(self.module.wnddata.baibian, 2, 3)
            if string.find(self.cards[i],baibianstr,1) ~=nil then
            ModuleCache.ComponentUtil.SafeSetActive(wangjiao.gameObject, true)
            cardImage.color=self.baibiancolor

            end
        end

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

function SSSMPCardTypeChooseView:HideCardTypeBtn( )
    for i = 1, 15 do
        if self.cardTypeList[i] ~= nil then
            self.cardTypeList[i].interactable = false
        end
    end
end

function SSSMPCardTypeChooseView:HideHandCardList( )
    for i = 1, #self.handCardList do
        ModuleCache.ComponentUtil.SafeSetActive(self.handCardList[i], false)
    end
end

function SSSMPCardTypeChooseView:ShowCountDOwnTime(cd )
    if string.tostring(cd) == "" then
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, false)
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, true)
        self.countdownText.text = cd
    end
end

return  SSSMPCardTypeChooseView