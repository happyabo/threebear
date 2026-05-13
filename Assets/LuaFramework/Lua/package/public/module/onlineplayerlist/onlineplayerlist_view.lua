
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class OnLinePlayerListView
local OnLinePlayerListView = Class('OnLinePlayerListView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function OnLinePlayerListView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/onlineplayerlist/public_onlineplayerlist.prefab", "Public_OnLinePlayerList", 2)
  

    self.closeButton = GetComponentWithPath(self.root, "root/btn_close", ComponentTypeName.Transform).gameObject
    self.itemList = {}
    self.itemList[1] =  GetComponentWithPath(self.root, "root/playerList/V/C/1", ComponentTypeName.Transform).gameObject
    self.itemParent = GetComponentWithPath(self.root, "root/playerList/V/C", ComponentTypeName.Transform).gameObject

end


function OnLinePlayerListView:on_view_init() 
    
end

function OnLinePlayerListView:ShowPanel( data )
    self:HideItems()
    if data.items == nil then
        return
    end

    for i = 1, #data.items do
        local item = nil
        if i > #self.itemList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
            self.itemList[i] = item
        else
            item = self.itemList[i]
        end

        local headImage = GetComponentWithPath(item, "head/head", ComponentTypeName.Image)
        HelpFun.DownLoadAndSetImage(data.items[i].ua, headImage)

        local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
        nameText.text = data.items[i].un

        local pointText = GetComponentWithPath(item, "gold/text", ComponentTypeName.Text)
        pointText.text = data.items[i].pr

        local winCountText = GetComponentWithPath(item, "winCount/text", ComponentTypeName.Text)
        winCountText.text = data.items[i].wc

        local gainCountText = GetComponentWithPath(item, "gainCount/text", ComponentTypeName.Text)
        gainCountText.text = data.items[i].ic

        local rankText = GetComponentWithPath(item, "rank/number", "TextWrap")
        if data.items[i].no == 1 then
            rankText.text = ""
        else
            rankText.text = tostring(data.items[i].no - 1)
        end
        
        local myObj = GetComponentWithPath(item, "myBack", ComponentTypeName.Transform).gameObject

        local tag1 = GetComponentWithPath(item, "rank/tag1", ComponentTypeName.Transform).gameObject
        local tag2 = GetComponentWithPath(item, "rank/tag2", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(tag2, data.items[i].no == 1)
        ModuleCache.ComponentUtil.SafeSetActive(tag1, data.items[i].no > 1 and data.items[i].no < 5)

        ModuleCache.ComponentUtil.SafeSetActive(item, true)
        ModuleCache.ComponentUtil.SafeSetActive(myObj, data.pcode == data.items[i].pcode)
    end
end

function OnLinePlayerListView:HideItems(  )
    for i = 1, #self.itemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.itemList[i] , false)
    end
end

return OnLinePlayerListView