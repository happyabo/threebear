local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeaguePlayerLogView = Class('LeaguePlayerLogView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/LeaguePartner/Public_LeaguePartner.atlas"

local stringutil = require('util.string_util')


function LeaguePlayerLogView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leagueplayerlog/public_leagueplayerlog.prefab", "Public_LeaguePlayerLog", 1)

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
    self.findInput = GetComponentWithPath(self.root,"BG/bg_find",ComponentTypeName.InputField)
    self.findButton = GetComponentWithPath(self.root, "BG/bg_find/findBtn", ComponentTypeName.Transform).gameObject

    self.headImaga = GetComponentWithPath(self.root,"BG/bg_self/head/headSprite",ComponentTypeName.Image)
    self.nameText = GetComponentWithPath(self.root, "BG/bg_self/name", ComponentTypeName.Text)
    self.idText = GetComponentWithPath(self.root, "BG/bg_self/id", ComponentTypeName.Text)
    self.nameText.text  = ""
    self.idText.text = ""

    self.PratnerGameDropdown = GetComponentWithPath(self.root,"BG/bg_self/GameDropdown",ComponentTypeName.Dropdown)

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        


    self.iconObj = self.CachedComponents["icon"]

    self.gamelist ={}
end


function LeaguePlayerLogView:ShowPratnerRecordItemInfo(obj, LeaguePartnerRecordListS2C, index, id)
    local item = obj
    if item then
        item.name = tostring(index)
        self.partnerRecordList[index] = item
        self:ShowItemInfo(item, LeaguePartnerRecordListS2C, index, id)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LeaguePlayerLogView:ShowItemInfo(item, LeaguePartnerRecordListS2C, index, id)
    
    local xuhaoText = GetComponentWithPath(item, "xuhao", ComponentTypeName.Text)
    xuhaoText.text = index

    local timeText = GetComponentWithPath(item, "time", ComponentTypeName.Text)
    timeText.text = LeaguePartnerRecordListS2C.time
    
    local gamename = ""
    for i=1,#self.gamelist do
        if tonumber(LeaguePartnerRecordListS2C.gametype)  == tonumber(self.gamelist[i].gameid) then
            gamename = self.gamelist[i].name
            break
        end
    end

    local gametypeText = GetComponentWithPath(item, "game", ComponentTypeName.Text)
    gametypeText.text = gamename

    local roomText = GetComponentWithPath(item, "room", ComponentTypeName.Text)
    roomText.text = LeaguePartnerRecordListS2C.roomnum

    local xiaohaoText = GetComponentWithPath(item, "xiaohao", ComponentTypeName.Text)
    xiaohaoText.text = "+" .. stringutil.formatnumberthousands(LeaguePartnerRecordListS2C.consume ).."金币"
    local yongjinext = GetComponentWithPath(item, "yongjin", ComponentTypeName.Text)
    yongjinext.text =  "q".. tostring(LeaguePartnerRecordListS2C.commission)

end

function LeaguePlayerLogView:ShowInfo(userInfo,t_bigwin,t_gamenum,t_consume,t_commission)

    HelpFun.DownLoadAndSetImage(userInfo.playerimg, self.headImaga)
    self.nameText.text  = userInfo.name
    self.idText.text = userInfo.uid

    self.bigwinText.text = t_bigwin.."j"
    self.gamenumText.text = t_gamenum.."j"

    self.consumeText.text = t_consume

    self.commissionText.text = stringutil.change(t_commission)
end

function LeaguePlayerLogView:initDayDropdownData(data,index)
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

function LeaguePlayerLogView:initGameDropdownData(data,index,gamelist)
    self.isgameCut = true
    self.PratnerGameDropdown.options:Clear()
    self.gamelist = gamelist
    for i = 1, #data do
        local optionData = UnityEngine.UI.Dropdown.OptionData(data[i])
        self.PratnerGameDropdown.options:Add(optionData)
    end
    
    if index ==  -1 then
        self.PratnerGameDropdown.value = 0
    else
        self.PratnerGameDropdown.value = index
    end
     
    self.PratnerGameDropdown:RefreshShownValue()
    self.isgameCut = false
end

function LeaguePlayerLogView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end

function LeaguePlayerLogView:SetDay(index)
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


return LeaguePlayerLogView
