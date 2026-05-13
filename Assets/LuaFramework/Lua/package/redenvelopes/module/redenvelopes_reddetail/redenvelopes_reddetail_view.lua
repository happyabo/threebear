




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesRedDetailView = class('RedEnvelopesRedDetailView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesRedDetailView:initialize(...)
    View.initialize(self, "redenvelopes/module/reddetail/redenvelopes_reddetail.prefab", "RedEnvelopes_RedDetail", 1)

    self.closeButon = GetComponentWithPath(self.root, "top/btn_close", ComponentTypeName.Transform).gameObject
    self.scoreText = GetComponentWithPath(self.root, "top/score", ComponentTypeName.Text)
    self.nameText = GetComponentWithPath(self.root, "top/nickname", ComponentTypeName.Text)
    self.desText = GetComponentWithPath(self.root, "bottom/detail", ComponentTypeName.Text)

    self.itemParent = GetComponentWithPath(self.root, "bottom/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.itemList = {}
    local item = GetComponentWithPath(self.itemParent, "item", ComponentTypeName.Transform).gameObject
    self.itemList[1] = item

end

function RedEnvelopesRedDetailView:ShowPanel(HBDetails)
    if HBDetails.isfirst == 1 then
        self:HideItemList()
        self.nameText.text = HBDetails.title
        if type(HBDetails.price) ~= "userdata" then
            self.scoreText.text = HBDetails.price
        else
            self.scoreText.text = ""
        end
        self.desText.text = HBDetails.desc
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

function RedEnvelopesRedDetailView:ShowSingleItme(obj, HBDetail)
    ModuleCache.ComponentUtil.SafeSetActive(obj, true)

    local headImage = GetComponentWithPath(obj, "head", ComponentTypeName.Image)
    HelpFun.DownLoadAndSetImage(HBDetail.a, headImage)

    local nameText = GetComponentWithPath(obj, "nickname", ComponentTypeName.Text)
    nameText.text = HBDetail.un

    local timeText = GetComponentWithPath(obj, "time", ComponentTypeName.Text)
    if  type(HBDetail.tt) ~= "userdata" then
        timeText.text = HBDetail.tt
    else
        timeText.text = ""
    end

    
    local scoreText = GetComponentWithPath(obj, "score", ComponentTypeName.Text)
    if HBDetail.zl == 1 then
        scoreText.text = ":bomb:(中雷)  " .. HBDetail.pp
    else
        scoreText.text = HBDetail.pp
    end
    
    
end

function RedEnvelopesRedDetailView:HideItemList()
    for i = 1, #self.itemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.itemList[i], false)
    end
end

return  RedEnvelopesRedDetailView