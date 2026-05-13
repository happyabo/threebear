
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class ServerSelectView
local ServerSelectView = Class('ServerSelectView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GameSDKInterface = ModuleCache.GameSDKInterface

function ServerSelectView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/serverselect/public_serverselect.prefab", "Public_ServerSelect", 0)

    self.itemParent = GetComponentWithPath(self.root, "List", ComponentTypeName.Transform).gameObject
    self.itemList = {}
    self.itemList[1] = GetComponentWithPath(self.root, "List/1", ComponentTypeName.Transform).gameObject
    
    self.currentSelectObj = GetComponentWithPath(self.root, "select", ComponentTypeName.Transform).gameObject

end

function ServerSelectView:ShowSingItem( data, pos)
    local item = nil
    if pos > #self.itemList then
        item =  ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
        self.itemList[pos] = item
        item.name = tostring(pos)
    else
        item = self.itemList[pos]
    end

    local desText = GetComponentWithPath(item, "text", ComponentTypeName.Text)
    desText.text = "名字: " .. data.name  .. "  茶楼: " .. data.socketinfo .. "  麻将: " .. data.mj_proxy .. "  纸牌: " .. data.pk_proxy

    
    item.transform.localPosition = Vector3.New(self.itemList[1].transform.localPosition.x, self.itemList[1].transform.localPosition.y - 90* (pos -1), 0)
end


function ServerSelectView:ShowCurrenSelset(pos)   
    local item = self.itemList[pos]
    if item ~= nil then
        self.currentSelectObj.transform:SetParent(item.transform)
        local textObj = GetComponentWithPath(item, "text", ComponentTypeName.Transform).gameObject
        textObj.transform:SetSiblingIndex(self.currentSelectObj.transform:GetSiblingIndex() + 1)
        self.currentSelectObj.transform.localPosition = Vector3.New(0,0,0)
    end
end

function ServerSelectView:Test()
    
end

return ServerSelectView