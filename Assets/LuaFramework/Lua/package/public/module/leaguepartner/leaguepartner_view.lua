local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')
local Manager = require("manager.function_manager")


local LeaguePartnerView = Class('LeaguePartnerView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/LeaguePartner/Public_LeaguePartner.atlas"
local stringutil = require('util.string_util')

function LeaguePartnerView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguepartner/public_leaguepartner.prefab", "Public_LeaguePartner", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.gamesumText = GetComponentWithPath(self.root, "BG/heji_1/jushu", ComponentTypeName.Text)
    self.consumeText = GetComponentWithPath(self.root, "BG/heji_2/xiaohao", ComponentTypeName.Text)
    self.feeText = GetComponentWithPath(self.root, "BG/heji_3/yongjin", ComponentTypeName.Text)

    self.partnerList = {}
    self.partnerItme = GetComponentWithPath(self.root, "BG/Item", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopScrollerController)
    ModuleCache.ComponentManager.SafeSetActive(self.partnerItme,false)
    self.PratnerdayDropdown = GetComponentWithPath(self.root,"BG/Dropdown",ComponentTypeName.Dropdown)
    self.dayText = GetComponentWithPath(self.root,"BG/Dropdown/today",ComponentTypeName.Text)
    self.findInput = GetComponentWithPath(self.root,"BG/bg_find",ComponentTypeName.InputField)
    self.findButton = GetComponentWithPath(self.root, "BG/bg_find/findBtn", ComponentTypeName.Transform).gameObject
    self.btnBack = GetComponentWithPath(self.root, "BG/fanhui", ComponentTypeName.Transform).gameObject

    self.myplayerButton = GetComponentWithPath(self.root, "BG/myplayerBtn", ComponentTypeName.Transform).gameObject

    self.addpartnerButton = GetComponentWithPath(self.root, "BG/addpartnerBtn", ComponentTypeName.Transform).gameObject
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        
    self.iconObj = self.CachedComponents["icon"]

    self.topFlag_moreObj = self.CachedComponents["topFlag_more"]
    self.topFlagObj = self.CachedComponents["topFlag"]

    self.playerText = self.CachedComponents["player"]
    self.playerlevelText = self.CachedComponents["playerlevel"]

    self.pointText = self.CachedComponents["point"]

end

function LeaguePartnerView:ChangeBackStatus()
    --返回按钮是否显示
    self.btnBack.gameObject:SetActive(#self.module.lastSendID > 0)
end

function LeaguePartnerView:ShowPratnerItemInfo(obj, LeaguePartnerS2C, index, id)
    
    local item = obj
    if item then
        item.name = tostring(index)
        self.partnerList[index] = item
        self:ShowItemInfo(item, LeaguePartnerS2C, index, id)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    
    return nil
end

function LeaguePartnerView:ShowItemInfo(item, LeaguePartnerS2C, index, id)
    
    local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
    nameText.text = LeaguePartnerS2C.name

    local idText = GetComponentWithPath(item, "id", ComponentTypeName.Text)
    idText.text = "ID:"..LeaguePartnerS2C.pid
  
    local headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)
    headImage.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/public/public_public.atlas", "defaultUnion")
    local copy= ModuleCache.ComponentUtil.InstantiateLocal(headImage.gameObject, headImage.gameObject.transform.parent.gameObject)
    Manager.DestroyObject(headImage.gameObject)
    copy.name="headSprite"
    headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)


    HelpFun.DownLoadAndSetImage(LeaguePartnerS2C.head, headImage)

    local winText = GetComponentWithPath(item, "win", ComponentTypeName.Text)
    winText.text = LeaguePartnerS2C.bigwin.."局"

    local jushuText = GetComponentWithPath(item, "jushu", ComponentTypeName.Text)
    jushuText.text = LeaguePartnerS2C.gamenum.."局"


    local xiaohaoText = GetComponentWithPath(item, "xiaohao", ComponentTypeName.Text)
    xiaohaoText.text = "+" ..stringutil.thousands(LeaguePartnerS2C.consume) .."金币"


    local yongjinext = GetComponentWithPath(item, "yongjin", ComponentTypeName.Text)
    yongjinext.text =  "q".. tostring(LeaguePartnerS2C.commission) 

end


function LeaguePartnerView:ShowInfo(t_gamenum,t_consume,t_commission,ponit)
    self.gamesumText.text = t_gamenum.."j"
    self.consumeText.text = t_consume
    self.feeText.text = stringutil.change(t_commission)
    self.pointText.text = ponit .. "%"

end

function LeaguePartnerView:initDayDropdownData(data)
    self.PratnerdayDropdown.options:Clear()
    self.isCut = true
    for i = 1, #data do
        local optionData = UnityEngine.UI.Dropdown.OptionData(data[i])
        self.PratnerdayDropdown.options:Add(optionData)
    end
    
    self.PratnerdayDropdown.value = 0
    self:SetDay(0)
    self.PratnerdayDropdown:RefreshShownValue()
    self.isCut = false
end

function LeaguePartnerView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end

function LeaguePartnerView:SetDay(index)
    local str = ""
    if index == 0 then
        str ="今天"
    elseif index == 1 then
        str ="昨天"
    elseif index == 2 then
        str ="前天"
    elseif index == 3 then
        str ="大前天"
    elseif index == 4 then
        str ="四日前"
    elseif index == 5 then
        str ="五日前"
    elseif index == 6 then
        str ="六日前"
    elseif index == 7 then
        str ="七日前"
    else
        str ="数日前"
    end
    self.dayText.text= str    
end

return LeaguePartnerView
