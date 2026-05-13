
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class RecordView
local RecordView = Class('RecordView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/record/public_record.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')

function RecordView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/record/public_record.prefab", "Public_Record", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.modelData = {}
    self.ToggleItemList = {}
    self.GameItem = GetComponentWithPath(self.root, "BG/GameItem", ComponentTypeName.Toggle)
    self.ToggleItemParent =  GetComponentWithPath(self.root, "BG/GameList/V/C", ComponentTypeName.Transform).gameObject
    self.ToggleItemScrollRect = GetComponentWithPath(self.root, "BG/GameList", ComponentTypeName.LoopVerticalScrollRect)
    ModuleCache.ComponentUtil.SafeSetActive(self.GameItem.gameObject, false)

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject


    self.gamerecordList = {}
    self.gamerecordItme = GetComponentWithPath(self.root, "BG/Item", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopScrollerController)
    ModuleCache.ComponentUtil.SafeSetActive(self.gamerecordItme, false)

    self.iconObj = self.CachedComponents["icon"]

    --下拉框
    self.ddData = GetComponentWithPath(self.root, "BG/DropdownData", ComponentTypeName.Dropdown)
    self.ddLeague = GetComponentWithPath(self.root, "BG/DropdownLeague", ComponentTypeName.Dropdown)
    self:InitDropDown()
end


function RecordView:ShowGameItemInfo(data, index)
    local item = ModuleCache.ComponentUtil.InstantiateLocal(self.GameItem.gameObject, self.ToggleItemParent)
    if item then
        item.name = tostring(index)
        self.ToggleItemList[index] =  ModuleCache.ComponentManager.GetComponent(item,ComponentTypeName.Toggle)
        self:ItemInfo(item, data, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        if index == 1 then
            self.ToggleItemList[index].isOn = true
        else
            self.ToggleItemList[index].isOn = false
        end

        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function RecordView:ItemInfo(item, data, index)
    
    local Background = GetComponentWithPath(item, "Background", ComponentTypeName.Image)
    Background.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(roomatlasPath, "gameIcon".. data.."_1")
    local Checkmark = GetComponentWithPath(item, "Background/Checkmark", ComponentTypeName.Image)
    Checkmark.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(roomatlasPath, "gameIcon".. data.."_2")

end


function RecordView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end

function RecordView:ShowRecordItemInfo(obj, List,index)
    local item = obj
    if item then
        item.name = tostring(index)
        self.gamerecordList[index] = item
        self:ShowItemInfo(item, List, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function RecordView:ShowItemInfo(item, list, index)
    -- --HelpFun.LogMain(" 战绩 UI显示 数据 =  "..stringutil.vardump(list))
    local xuhaoText = GetComponentWithPath(item, "NO/Text", ComponentTypeName.Text)
    xuhaoText.text = index

     
    local gamenameText = GetComponentWithPath(item, "GameName/Text", ComponentTypeName.Text)
    local str = ""
    if list ~= nil and list.gametype ~= nil then
        for i=1,#self.modelData.gameList.game do
            if tonumber(self.modelData.gameList.game[i].gameid)  == tonumber(list.gametype)  then
                str = self.modelData.gameList.game[i].name
            end
        end
        gamenameText.text = str
    end
    

    local winImage = GetComponentWithPath(item, "GameName/ico", ComponentTypeName.Image)
    

    local leaguenameText = GetComponentWithPath(item, "LeagueName/Text", ComponentTypeName.Text)
    leaguenameText.text = list.leaguename
     
    local roomidText = GetComponentWithPath(item, "RoomNO/Text", ComponentTypeName.Text)
    roomidText.text = "房间号:"..list.roomnumber
    local roomrealidText = GetComponentWithPath(item, "RoomNO/Text_id", ComponentTypeName.Text)
    roomrealidText.text = list.roomid

    local timeText = GetComponentWithPath(item, "Time", ComponentTypeName.Text)
    timeText.text = list.timestamp

    local playerItem = GetComponentWithPath(item, "playerItem", ComponentTypeName.Transform).gameObject
    local ItemParent =  GetComponentWithPath(item, "List/S/Content", ComponentTypeName.Transform).gameObject
    local ItemScrollRect = GetComponentWithPath(item, "List", ComponentTypeName.ScrollRect)

    ModuleCache.FunctionManager.DestroyChildren(ItemParent)
    for i=1,#list.plist do
        local plitem = ModuleCache.ComponentUtil.InstantiateLocal(playerItem, ItemParent)
        if plitem then
            plitem.name = tostring(i)

            local headImage = GetComponentWithPath(plitem, "head/icon", ComponentTypeName.Image)
            HelpFun.DownLoadAndSetImage(list.plist[i].avatar, headImage)
            
            local nameText = GetComponentWithPath(plitem, "name", ComponentTypeName.Text)
            nameText.text = list.plist[i].nickname
            if list.plist[i].userid == self.modelData.userInfo.id then
                nameText.text = string.format('<color=#DA0909FF>%s</color>', nameText.text)
            else
                nameText.text = string.format('<color=#004E7FFF>%s</color>', nameText.text)
            end


            local goldText = GetComponentWithPath(plitem, "point", ComponentTypeName.Text) 
            local gold = tonumber(list.plist[i].point)
            local str = ""
            if gold >= 0  then
                str = string.format('<color=#DA0909FF>+%s</color>',gold )
                
            else
                str = string.format('<color=#1B5803FF>%s</color>',gold )
            end
            goldText.text = str

            if list.plist[i].userid == self.modelData.userInfo.id then
                if tonumber(list.plist[i].point) >= 0  then
                    winImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "Record_ico_win")
                else
                    winImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "Record_ico_lose")
                end
            end

            if i == #list.plist then
                local lineImage = GetComponentWithPath(plitem, "line", ComponentTypeName.Transform).gameObject
                ModuleCache.ComponentManager.SafeSetActive(lineImage, false)
            end

            local obj = GetComponentWithPath(plitem, "head/disband", ComponentTypeName.Transform).gameObject
            obj:SetActive(list.plist[i].isexitapply ~= 0)

            ModuleCache.ComponentManager.SafeSetActive(plitem.gameObject, true)
        end
    end
end

function RecordView:InitDropDown()

    --日期
    self.ddData.options:Clear()
    self.dayList = {}
    for i = 1, 3 do
        self.dayList[i] = self:GetDay(-(i-1))
        local optionData = UnityEngine.UI.Dropdown.OptionData(self.dayList[i])
        self.ddData.options:Add(optionData)
    end
    
    self.ddData.value = 0
    self.selectData = self.dayList[1]
    self.ddData:RefreshShownValue()

    --联盟
    local hall = ModuleCache.ModuleManager.get_module("public", "hall")
    self.LeagueList = hall.modelData.leagueManger.leagueList
    self.ddLeague.options:Clear()
    local optionData = UnityEngine.UI.Dropdown.OptionData("全部")
    self.ddLeague.options:Add(optionData)
    for i = 1, #self.LeagueList do
        optionData = UnityEngine.UI.Dropdown.OptionData(self.LeagueList[i].name)
        self.ddLeague.options:Add(optionData)
    end

    self.ddLeague.value = 0
    self.selectLeagueID = 0
    self.ddLeague:RefreshShownValue()

    self.ddData.onValueChanged:AddListener(function(idx)
        self.module.requestFlag = true
        self.selectData = self.dayList[idx + 1]
        self.module.page = 0
        self.module.recordList = {}
        self.LoopVerticalScrollRect:SetDataCount(0)
        self.module:GetGameRecord()
    end)
    
    self.ddLeague.onValueChanged:AddListener(function(idx)
        self.module.requestFlag = true
        self.module.page = 0
        self.module.recordList = {}
        self.LoopVerticalScrollRect:SetDataCount(0)
        if idx == 0 then
            self.selectLeagueID = 0
        else
            self.selectLeagueID = self.LeagueList[idx].leagueid
        end
        self.module:GetGameRecord()
	end)
end

function RecordView:GetDay(step) 
    local ret = os.date("%Y-%m-%d",os.time() + 86400 * step ) --1个时区的差别
    return ret
end



return RecordView