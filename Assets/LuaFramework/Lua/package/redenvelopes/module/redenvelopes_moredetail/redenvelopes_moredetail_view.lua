




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesMoreDetailView = class('RedEnvelopesMoreDetailView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesMoreDetailView:initialize(...)
    View.initialize(self, "redenvelopes/module/moredetail/redenvelopes_moredetail.prefab", "RedEnvelopes_MoreDetail", 1)

    self.closeButon = GetComponentWithPath(self.root, "main/queding", ComponentTypeName.Transform).gameObject
    
    self.itemParent = GetComponentWithPath(self.root, "main/content/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.itemList = {}
    local item = GetComponentWithPath(self.itemParent, "item", ComponentTypeName.Transform).gameObject
    self.itemList[1] = item

end

function RedEnvelopesMoreDetailView:ShowPanel(HBDetails)
    if HBDetails.isfirst == 1 then
        self:HideItemList()
        self.currentCount = 1
    else

        for i = 1, #HBDetails.items do
            local temp = nil
            if self.currentCount > #self.itemList then
                temp = ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
                self.itemList[self.currentCount] = temp
            else
                temp = self.itemList[self.currentCount]
            end
            self.currentCount = self.currentCount + 1
            self:ShowSingleItme(temp, HBDetails.items[i])
        end

    end
end

function RedEnvelopesMoreDetailView:ShowSingleItme(obj, HBDetail)
    ModuleCache.ComponentUtil.SafeSetActive(obj, true)


    local nameText = GetComponentWithPath(obj, "nickname", ComponentTypeName.Text)
    nameText.text = HBDetail.un

    local desText = GetComponentWithPath(obj, "des", ComponentTypeName.Text)
    desText.text = HBDetail.pd

    
    local scoreText = GetComponentWithPath(obj, "score", ComponentTypeName.Text)
    scoreText.text = HBDetail.pp
    
    local ybinfoText = GetComponentWithPath(obj, "ybinfo", ComponentTypeName.Text)
    ybinfoText.text = HBDetail.cd
    
end

function RedEnvelopesMoreDetailView:HideItemList()
    for i = 1, #self.itemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.itemList[i], false)
    end
end

return  RedEnvelopesMoreDetailView