local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeaguePartnerPowerView = Class('LeaguePartnerPowerView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function LeaguePartnerPowerView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguepartnerpower/public_leaguepartnerpower.prefab", "Public_LeaguePartnerPower", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/back/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.memberList = {}
    self.memberItme = GetComponentWithPath(self.root, "BG/Item", ComponentTypeName.Transform).gameObject
    self.memberListParent =  GetComponentWithPath(self.root, "BG/List/S/Content", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopVerticalScrollRect)
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject    
    
    
    self.iconObj = self.CachedComponents["icon"]
end

function LeaguePartnerPowerView:UpdatePratnerInfo(iaddmember, index)
    local item = self.memberList[index]
    if not HelpFun.GameObjectIsNull(item) then
        self:UpdatePartnerInfo(item, iaddmember)
    end
end

function LeaguePartnerPowerView:ShowMemberInfo(LeagueMemberS2C, index)
    local item = ModuleCache.ComponentUtil.InstantiateLocal(self.memberItme, self.memberListParent)
    if item then
        item.name = tostring(index)
        self.memberList[index] = item
        self:ShowInfo(item, LeagueMemberS2C, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LeaguePartnerPowerView:ShowInfo(item, LeagueMemberS2C, index)
    local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
    nameText.text = LeagueMemberS2C.name

    local idText = GetComponentWithPath(item, "id", ComponentTypeName.Text)
    idText.text = "ID: " .. LeagueMemberS2C.uid

    local bkImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
    
    local headImage = GetComponentWithPath(item, "head/icon", ComponentTypeName.Image)
    HelpFun.DownLoadAndSetImage(LeagueMemberS2C.playerimg, headImage)

    local closeImage = GetComponentWithPath(item, "kaiguan/guanbi", ComponentTypeName.Image)
    local openImage  = GetComponentWithPath(item, "kaiguan/kaiqi", ComponentTypeName.Image)

    if LeagueMemberS2C.iaddmember == 0 then
        ModuleCache.ComponentManager.SafeSetActive(closeImage.gameObject, false)
        ModuleCache.ComponentManager.SafeSetActive(openImage.gameObject, true)
    else
        ModuleCache.ComponentManager.SafeSetActive(closeImage.gameObject, true)
        ModuleCache.ComponentManager.SafeSetActive(openImage.gameObject, false)
    end


end

function LeaguePartnerPowerView:UpdatePartnerInfo(item, iaddmember)
  
    local closeImage = GetComponentWithPath(item, "kaiguan/guanbi", ComponentTypeName.Image)
    local openImage  = GetComponentWithPath(item, "kaiguan/kaiqi", ComponentTypeName.Image)
    if iaddmember == 0 then
        ModuleCache.ComponentManager.SafeSetActive(closeImage.gameObject, false)
        ModuleCache.ComponentManager.SafeSetActive(openImage.gameObject, true)
    else
        ModuleCache.ComponentManager.SafeSetActive(closeImage.gameObject, true)
        ModuleCache.ComponentManager.SafeSetActive(openImage.gameObject, false)
    end


end

function LeaguePartnerPowerView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end


return LeaguePartnerPowerView
