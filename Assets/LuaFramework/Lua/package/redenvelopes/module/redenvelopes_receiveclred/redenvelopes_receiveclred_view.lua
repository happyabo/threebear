




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesReceiveCLRedView = class('RedEnvelopesReceiveCLRedView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesReceiveCLRedView:initialize(...)
    View.initialize(self, "redenvelopes/module/receiveclred/redenvelopes_receiveclred.prefab", "RedEnvelopes_ReceiveCLRed", 1)

    self.closeButon = GetComponentWithPath(self.root, "root/top/btn_back", ComponentTypeName.Transform).gameObject
    self.HBJBText = GetComponentWithPath(self.root, "root/content/hbje/Text", ComponentTypeName.Text)
    self.HBGSText = GetComponentWithPath(self.root, "root/content/hbgs/Label", ComponentTypeName.Text)
    self.HBFAText = GetComponentWithPath(self.root, "root/content/hbfa/Label", ComponentTypeName.Text)
    self.HBInfoText = GetComponentWithPath(self.root, "root/content/info/Text", ComponentTypeName.Text)

    self.itemList = {}
    self.itemParent = GetComponentWithPath(self.root, "root/content/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.itemList[1] =  GetComponentWithPath(self.root, "root/content/ScrollView/Viewport/Content/ItemPrefab", ComponentTypeName.Transform).gameObject
end

function RedEnvelopesReceiveCLRedView:ShowPanel(CLHongBaoResult)

    self:HideItemList()

    self.HBJBText.text = tostring(CLHongBaoResult.p)
    self.HBGSText.text = "" .. CLHongBaoResult.pc
    self.HBFAText.text =  CLHongBaoResult.sd
    self.HBInfoText.text = CLHongBaoResult.rd


    for i = 1, #CLHongBaoResult.items do
        local temp = nil
        if #self.itemList >= i then
            temp = self.itemList[i]
        else
            temp  = ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
            self.itemList[i] = temp
        end
        self:ShowSingel(temp, CLHongBaoResult.items[i])
    end

end


function RedEnvelopesReceiveCLRedView:ShowSingel(obj,  CLHongBaoSinglePackage)
    ModuleCache.ComponentUtil.SafeSetActive(obj, true)
    local priceText = GetComponentWithPath(obj, "Text", ComponentTypeName.Text)
    priceText.text = CLHongBaoSinglePackage.Price

    local leiObj = GetComponentWithPath(obj, "lei", ComponentTypeName.Transform).gameObject
    ModuleCache.ComponentUtil.SafeSetActive(leiObj, CLHongBaoSinglePackage.IsLei)
end

function RedEnvelopesReceiveCLRedView:HideItemList(  )
    for i = 1, #self.itemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.itemList[i], false)
    end
end

return  RedEnvelopesReceiveCLRedView