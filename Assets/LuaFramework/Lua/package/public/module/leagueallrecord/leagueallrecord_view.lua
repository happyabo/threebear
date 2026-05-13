local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueAllRecordView = Class('LeagueAllRecordView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager
local Manager = require("manager.function_manager")

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leaguememberlist/public_leaguememberlist.atlas"
local stringutil = require('util.string_util')
function LeagueAllRecordView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leagueallrecord/public_leagueallrecord.prefab", "Public_LeagueAllRecord", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.gamesumText = GetComponentWithPath(self.root, "BG/heji_1/jushu", ComponentTypeName.Text)
    self.consumeText = GetComponentWithPath(self.root, "BG/heji_2/jushu", ComponentTypeName.Text)
    self.feeText = GetComponentWithPath(self.root, "BG/heji_3/jushu", ComponentTypeName.Text)
    self.pointText = GetComponentWithPath(self.root, "BG/heji_4/jushu", ComponentTypeName.Text)
    self.feebalanceText = GetComponentWithPath(self.root, "BG/heji_5/jushu", ComponentTypeName.Text)

    self.allrecordList = {}
    self.allrecordItme = GetComponentWithPath(self.root, "BG/Item", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopScrollerController)

    self.AllRcordDayDropdown = GetComponentWithPath(self.root,"BG/Dropdown",ComponentTypeName.Dropdown)
    self.dayText = GetComponentWithPath(self.root,"BG/Dropdown/today",ComponentTypeName.Text)

    self.findInput = GetComponentWithPath(self.root,"BG/bg_find",ComponentTypeName.InputField)
    self.findButton = GetComponentWithPath(self.root, "BG/bg_find/findBtn", ComponentTypeName.Transform).gameObject
    
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject
    self:initDayDropdownData()

    self.iconObj = self.CachedComponents["icon"]
end


function LeagueAllRecordView:ShowAllRecordItemInfo(obj, LeagueAllRecordS2C, index)
    local item = obj
    if item then
        item.name = tostring(index)
        self.allrecordList[index] = item
        self:ShowItemInfo(item, LeagueAllRecordS2C, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LeagueAllRecordView:ShowItemInfo(item, LeagueAllRecordS2C, index)
    
    local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
    nameText.text = LeagueAllRecordS2C.name

    local idText = GetComponentWithPath(item, "id", ComponentTypeName.Text)
    idText.text = "ID:"..LeagueAllRecordS2C.pid
  
    local headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)
    headImage.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/public/public_public.atlas", "defaultUnion")
    local copy= ModuleCache.ComponentUtil.InstantiateLocal(headImage.gameObject, headImage.gameObject.transform.parent.gameObject)
    Manager.DestroyObject(headImage.gameObject)
    copy.name="headSprite"
    headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)

    HelpFun.DownLoadAndSetImage(LeagueAllRecordS2C.head, headImage)

    local winText = GetComponentWithPath(item, "bigwin", ComponentTypeName.Text)
    winText.text = LeagueAllRecordS2C.bigwin.."次"

    local xiaohaoText = GetComponentWithPath(item, "xiaohao", ComponentTypeName.Text)
    xiaohaoText.text =  "+" ..stringutil.thousands2(LeagueAllRecordS2C.consume) .."金币"

    local yongjinext = GetComponentWithPath(item, "yongjin", ComponentTypeName.Text)
    yongjinext.text =  "q" .. tostring(LeagueAllRecordS2C.commission)
    

    local str = ""
    if LeagueAllRecordS2C.role == 0 then
        str = "lmchengyuan_ico_zhishuwanjia"
    else
        str = "lmchengyuan_ico_hehuoren"
    end

    local Tagmark = GetComponentWithPath(item, "tag", ComponentTypeName.Image)
    Tagmark.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, str)
    Tagmark:SetNativeSize()
end


function LeagueAllRecordView:ShowInfo(gamecount,xiaohaogold,fee,ponit)
    self.gamesumText.text = gamecount.."j"

    self.consumeText.text = xiaohaogold
    self.feeText.text = stringutil.change(fee)  
    self.pointText.text = ponit .. "%"
    -- self.feebalanceText.text = stringutil.thousands(fee)
end


function LeagueAllRecordView:GetDay(old_day,step) 
    local y,m,d
    if("0" ~= string.sub(old_day,6,6)) then
           m=string.sub(old_day,6,7)
    else
           m=string.sub(old_day,7,7)
    end
     
    if("0" ~= string.sub(old_day,9,9)) then
          d=string.sub(old_day,9,10)
    else
          d=string.sub(old_day,10,10)
    end
    
    y=string.sub(old_day,0,4)
       
    local old_time=os.time{year=y,month=m,day=d}
    local new_time=old_time+86400*step
    
    local new_day=os.date("*t",new_time)
    local res=""
    
    if(tonumber(new_day.day)<10 and tonumber(new_day.month)<10)then
        res=new_day.year.."-".."0"..new_day.month.."-".."0"..new_day.day
    elseif tonumber(new_day.month)<10 then
        res=new_day.year.."-".."0"..new_day.month.."-"..new_day.day
      
    elseif tonumber(new_day.day)<10 then
          res=new_day.year.."-"..new_day.month.."-".."0"..new_day.day
    else
        res=new_day.year.."-"..new_day.month.."-"..new_day.day
    end
    return res
end

function LeagueAllRecordView:initDayDropdownData()
    self.AllRcordDayDropdown.options:Clear()
    self.dayList = {}
    local day = os.date("%Y-%m-%d")
    for i = 1, 7 do
        self.dayList[i] = self:GetDay(day,-(i-1))
        local optionData = UnityEngine.UI.Dropdown.OptionData(self.dayList[i])
        self.AllRcordDayDropdown.options:Add(optionData)
    end
    
    self.AllRcordDayDropdown.value = 0
    self:SetDay(0)
    self.AllRcordDayDropdown:RefreshShownValue()
end

function LeagueAllRecordView:SetDay(index)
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

function LeagueAllRecordView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end

return LeagueAllRecordView
