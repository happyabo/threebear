
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class LGoldLogView
local LGoldLogView = Class('LGoldLogView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local atlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local stringutil = require('util.string_util')
local Manager = require("manager.function_manager")


function LGoldLogView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/lgoldlog/public_lgoldlog.prefab", "Public_LGoldLog", 1)
    
    self.closeButton = GetComponentWithPath(self.root, "bg/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        


    self.haedImage = GetComponentWithPath(self.root,"bg_self/head/headSprite",ComponentTypeName.Image)
    self.nameText = GetComponentWithPath(self.root,"bg_self/name",ComponentTypeName.Text)
    self.idText = GetComponentWithPath(self.root,"bg_self/id",ComponentTypeName.Text)

    self.AllRcordDayDropdown = GetComponentWithPath(self.root,"bg/Dropdown",ComponentTypeName.Dropdown)
    self.dayText = GetComponentWithPath(self.root,"bg/Dropdown/today",ComponentTypeName.Text)


    self.goldrecordList = {}
    self.goldrecordItme = GetComponentWithPath(self.root, "Item", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "List", ComponentTypeName.LoopScrollerController)
    ModuleCache.ComponentUtil.SafeSetActive(self.goldrecordItme, false)

    self.iconObj = self.CachedComponents["icon"]

end


function LGoldLogView:SetPlayerInfo(playerInfo)
    HelpFun.DownLoadAndSetImage(playerInfo.customface, self.haedImage)
    self.nameText.text = playerInfo.nickname
    self.idText.text = "ID: " .. playerInfo.id
    
end


function LGoldLogView:initDayDropdownData(data)
    self.AllRcordDayDropdown.options:Clear()
    for i=1,#data do
        local optionData = UnityEngine.UI.Dropdown.OptionData(data[i])
        self.AllRcordDayDropdown.options:Add(optionData)
    end
    
    self.AllRcordDayDropdown.value = 0
    self:SetDay(0)
    self.AllRcordDayDropdown:RefreshShownValue()
end


function LGoldLogView:SetDay(index)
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

function LGoldLogView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end


function LGoldLogView:ShowGoldItemInfo(obj, List,index)
    local item = obj
    if item then
        item.name = tostring(index)
        self.goldrecordList[index] = item
        self:ShowItemInfo(item, List, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LGoldLogView:ShowItemInfo(item, list, index)
    
    local xuhaoText = GetComponentWithPath(item, "xuhao", ComponentTypeName.Text)
    xuhaoText.text = index

    local timeText = GetComponentWithPath(item, "time", ComponentTypeName.Text)
    timeText.text = list.changetime

    local typeText = GetComponentWithPath(item, "type", ComponentTypeName.Text)
    local str = ""
    local  color = ""
     -- DA0909FF 红
     -- 1B5803FF 绿
    if tonumber(list.changetype)  ==  0 then
        if tonumber(list.changescore) > 0 then
            str = "游戏胜利"
            --color= "1B5803FF"
        elseif tonumber(list.changescore) == 0 then
            str = "游戏平局"
           -- color= "1B5803FF"
        else
            str = "游戏失败"
           -- color = "DA0909FF"
        end
    elseif  tonumber(list.changetype) ==  1 then
        if tonumber(list.changescore) > 0 then
            str = "银行取现"
         --   color = "DA0909FF"
        else
            str = "银行存现"
          --  color= "1B5803FF"
        end
    elseif  tonumber(list.changetype) ==  2 then
        str = "系统赠送"
       -- color= "1B5803FF"
    elseif  tonumber(list.changetype) ==  3 then
        str = "充值"
        --color= "1B5803FF"
    elseif  tonumber(list.changetype) ==  4 then
        str = "提现"
        --color = "DA0909FF"
    elseif  tonumber(list.changetype) ==  5 then
        if tonumber(list.changescore) > 0 then
            str = "获赠"
           -- color = "DA0909FF"
        else
            str = "赠送"
           -- color= "1B5803FF"
        end
    elseif  tonumber(list.changetype) ==  6 then
        if tonumber(list.changescore) > 0 then
            str = "佣金兑换"
            --color = "1B5803FF"
        else
            str = "佣金兑换"
            --color= "DA0909FF"
        end
    end

    color=tonumber(list.changescore) > 0 and "DA0909FF" or "1B5803FF"


    typeText.text = string.format('<color=#%s>%s</color>',color,str )
    local caozuoText = GetComponentWithPath(item, "gold1", ComponentTypeName.Text)
    
    caozuoText.text = string.format('<color=#%s>￥%s金币</color>', color,stringutil.formatnumberthousands(list.changescore))
    
    local shengyuText = GetComponentWithPath(item, "gold2", ComponentTypeName.Text)
    shengyuText.text = stringutil.formatnumberthousands(list.remainscore)  .. "金币"
end





return LGoldLogView