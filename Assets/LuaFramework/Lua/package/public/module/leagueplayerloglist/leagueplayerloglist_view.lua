local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeaguePlayerLogListView = Class('LeaguePlayerLogListView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager
local Manager = require("manager.function_manager")



local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/LeaguePartner/Public_LeaguePartner.atlas"

local stringutil = require('util.string_util')


function LeaguePlayerLogListView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leagueplayerloglist/public_leagueplayerloglist.prefab", "Public_LeaguePlayerLogList", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject

    self.bigwinText = GetComponentWithPath(self.root, "BG/heji_1/jushu", ComponentTypeName.Text)
    self.gamenumText = GetComponentWithPath(self.root, "BG/heji_2/jushu", ComponentTypeName.Text)
    self.consumeText = GetComponentWithPath(self.root, "BG/heji_3/jushu", ComponentTypeName.Text)
    self.commissionText = GetComponentWithPath(self.root, "BG/heji_4/jushu", ComponentTypeName.Text)

    self.partnerRecordList = {}
    self.partnerRecordItme = GetComponentWithPath(self.root, "BG/Item", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopScrollerController)

    self.PratnerdayDropdown = GetComponentWithPath(self.root,"BG/Dropdown",ComponentTypeName.Dropdown)
    self.dayText = GetComponentWithPath(self.root,"BG/Dropdown/today",ComponentTypeName.Text)
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        

    self.iconObj = self.CachedComponents["icon"]
end


function LeaguePlayerLogListView:ShowPratnerRecordItemInfo(obj, LeaguePartnerRecordListS2C, index)
    local item = obj
    if item then
        item.name = tostring(index)
        self.partnerRecordList[index] = item
        self:ShowItemInfo(item, LeaguePartnerRecordListS2C, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LeaguePlayerLogListView:ShowItemInfo(item, LeaguePartnerRecordListS2C, index)
    
    local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
    nameText.text = LeaguePartnerRecordListS2C.name

    local idText = GetComponentWithPath(item, "id", ComponentTypeName.Text)
    idText.text = "ID:"..LeaguePartnerRecordListS2C.pid
  
    local headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)
    headImage.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/public/public_public.atlas", "defaultUnion")
    local copy= ModuleCache.ComponentUtil.InstantiateLocal(headImage.gameObject, headImage.gameObject.transform.parent.gameObject)
    Manager.DestroyObject(headImage.gameObject)
    copy.name="headSprite"
    headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)

    HelpFun.DownLoadAndSetImage(LeaguePartnerRecordListS2C.head, headImage)

    local winText = GetComponentWithPath(item, "win", ComponentTypeName.Text)
    winText.text = LeaguePartnerRecordListS2C.bigwin .. "局"

    local gamenumText = GetComponentWithPath(item, "jushu", ComponentTypeName.Text)
    gamenumText.text = LeaguePartnerRecordListS2C.gamenum .. "局"

    local xiaohaoText = GetComponentWithPath(item, "xiaohao", ComponentTypeName.Text)
    xiaohaoText.text = "+" ..stringutil.formatnumberthousands(LeaguePartnerRecordListS2C.consume) .."金币"

    local yongjinext = GetComponentWithPath(item, "yongjin", ComponentTypeName.Text)
    yongjinext.text =  "q".. tostring(LeaguePartnerRecordListS2C.commission)

end

function LeaguePlayerLogListView:ShowInfo(t_bigwin,t_gamenum,t_consume,t_commission)


    self.bigwinText.text = t_bigwin.."j"
    self.gamenumText.text = t_gamenum.."j"

    self.consumeText.text = t_consume

    self.commissionText.text = stringutil.change(t_commission) 
end

function LeaguePlayerLogListView:initDayDropdownData(data,index)
    self.isCut = true
    self.PratnerdayDropdown.options:Clear()
    for i = 1, #data do
        local optionData = UnityEngine.UI.Dropdown.OptionData(data[i])
        self.PratnerdayDropdown.options:Add(optionData)
    end
    
    self.PratnerdayDropdown.value = index
    self:SetDay(index)
    self.PratnerdayDropdown:RefreshShownValue()
    self.isCut = false
end

function LeaguePlayerLogListView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end

function LeaguePlayerLogListView:SetDay(index)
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


return LeaguePlayerLogListView
