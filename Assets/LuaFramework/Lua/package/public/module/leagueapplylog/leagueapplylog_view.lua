local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueApplyLogView = Class('LeagueApplyLogView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leagueapplylog/public_leagueapplylog.atlas"

function LeagueApplyLogView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leagueapplylog/public_leagueapplylog.prefab", "Public_LeagueApplyLog", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/Botton/ImageBack", ComponentTypeName.Transform).gameObject
    self.clearBtn = GetComponentWithPath(self.root, "BG/Botton/qingkongBtn", ComponentTypeName.Transform).gameObject
    self.allAgreenBtn = GetComponentWithPath(self.root, "BG/Botton/tongyiBtn", ComponentTypeName.Transform).gameObject
   
    
    self.applyLogList = {}
    self.applyLogItem = GetComponentWithPath(self.root, "BG/item", ComponentTypeName.Transform).gameObject
    self.applyLogListParent =  GetComponentWithPath(self.root, "BG/List", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopScrollerController)
   
    ModuleCache.ComponentManager.SafeSetActive(self.applyLogItem, false)

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject

    self.iconObj = self.CachedComponents["icon"]

end

function LeagueApplyLogView:ShowMemberInfo(obj,LeagueApplyS2C, index)
    local item = obj
    if item then
        item.name = tostring(index)
        self.applyLogList[index] = item
        self:ShowInfo(item, LeagueApplyS2C, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LeagueApplyLogView:UpdateMemeberInfo(LeagueApplyS2C, index)
    local item = self.applyLogList[index]
    if not HelpFun.GameObjectIsNull(item) then
        if LeagueApplyS2C then
            self:ShowInfo(item, LeagueApplyS2C, index)
        else
            UnityEngine.GameObject.Destroy(item)
        end
        
    end
end

function LeagueApplyLogView:ShowInfo(item, LeagueApplyS2C, index)
    local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
    nameText.text = LeagueApplyS2C.name

    local idText = GetComponentWithPath(item, "id", ComponentTypeName.Text)
    idText.text = LeagueApplyS2C.userid 

    local timeText = GetComponentWithPath(item, "time", ComponentTypeName.Text)
    timeText.text = LeagueApplyS2C.time

    local headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)
    HelpFun.DownLoadAndSetImage(LeagueApplyS2C.playerimg, headImage)


    --显示标志
    local flagImage = GetComponentWithPath(item, "flag", ComponentTypeName.Image)
    local deleteBtn =  GetComponentWithPath(item, "shanchuBtn", ComponentTypeName.Transform).gameObject
    local agreenBtn =  GetComponentWithPath(item, "tongyiBtn", ComponentTypeName.Transform).gameObject
    local refuseBtn =  GetComponentWithPath(item, "jujueBtn", ComponentTypeName.Transform).gameObject

    local isOperation = LeagueApplyS2C.status ~= 0
    ModuleCache.ComponentManager.SafeSetActive(flagImage.gameObject, isOperation)
    ModuleCache.ComponentManager.SafeSetActive(deleteBtn, isOperation)
    ModuleCache.ComponentManager.SafeSetActive(agreenBtn, not isOperation)
    ModuleCache.ComponentManager.SafeSetActive(refuseBtn, not isOperation)

    if isOperation  then
        if LeagueApplyS2C.status == 1 then
            flagImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "LeagueApplyLog_zi_yitongyi")
        elseif LeagueApplyS2C.status == 2 then
            flagImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "LeagueApplyLog_zi_yijujue")
        end
        flagImage:SetNativeSize()
    end
      
end

function LeagueApplyLogView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end




return LeagueApplyLogView
