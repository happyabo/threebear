
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class BankerListView
local BankerListView = Class('BankerListView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function BankerListView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/bankerlist/public_bankerlist.prefab", "Public_BankerList", 2)
  

    self.closeButton = GetComponentWithPath(self.root, "root/btn_close", ComponentTypeName.Transform).gameObject
    self.itemList = {}
    self.itemList[1] =  GetComponentWithPath(self.root, "root/playerList/V/C/1", ComponentTypeName.Transform).gameObject
    self.itemParent = GetComponentWithPath(self.root, "root/playerList/V/C", ComponentTypeName.Transform).gameObject

end


function BankerListView:on_view_init() 
    
end

function BankerListView:ShowPanel( data )
    self:HideBankerList()
    if data.bankerList == nil then
        return
    end

    for i = 1, #data.bankerList do
        local item = nil
        if i > #self.itemList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
            self.itemList[i] = item
        else
            item = self.itemList[i]
        end

        local headImage = GetComponentWithPath(item, "head/head", ComponentTypeName.Image)
        HelpFun.DownLoadAndSetImage(data.bankerList[i].ua, headImage)

        local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
        nameText.text = data.bankerList[i].username

        local pointText = GetComponentWithPath(item, "gold/text", ComponentTypeName.Text)
        pointText.text = data.bankerList[i].point

        local rankText = GetComponentWithPath(item, "rank/number", "TextWrap")
        rankText.text = tostring(i)

        local myObj = GetComponentWithPath(item, "myBack", ComponentTypeName.Transform).gameObject

        ModuleCache.ComponentUtil.SafeSetActive(item, true)
        ModuleCache.ComponentUtil.SafeSetActive(myObj, data.pcode == data.bankerList[i].pcode)
    end
end

function BankerListView:HideBankerList(  )
    for i = 1, #self.itemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.itemList[i] , false)
    end
end

return BankerListView