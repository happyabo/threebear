




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesRecordView = class('RedEnvelopesRecordView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesRecordView:initialize(...)
    View.initialize(self, "redenvelopes/module/record/redenvelopes_record.prefab", "RedEnvelopes_Record", 1)

    self.closeButon = GetComponentWithPath(self.root, "root/top/btn_back", ComponentTypeName.Transform).gameObject
    self.backButton = GetComponentWithPath(self.root, "root/back_page", ComponentTypeName.Transform).gameObject
    self.nextButton = GetComponentWithPath(self.root, "root/next_page", ComponentTypeName.Transform).gameObject
    self.backButtonImage = GetComponentWithPath(self.root, "root/back_page", ComponentTypeName.Image)
    self.nextButtonImage = GetComponentWithPath(self.root, "root/next_page", ComponentTypeName.Image)
    self.gameTypeDropdown = GetComponentWithPath(self.root, "root/condition/downType/downType", ComponentTypeName.Dropdown)
    self.timeDropdown = GetComponentWithPath(self.root, "root/condition/downTime/downTime", ComponentTypeName.Dropdown)

    
    self.itemList = {}
    self.itemParent = GetComponentWithPath(self.root, "root/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.itemList[1] =  GetComponentWithPath(self.root, "root/ScrollView/Viewport/Content/item", ComponentTypeName.Transform).gameObject

    self:HideItems()
end



function RedEnvelopesRecordView:ShowPageInfo(HBGetBoxRecode, page)
    self:HideItems()
    for i = 1, #HBGetBoxRecode.logs do
        local temp = nil
        if i > #self.itemList then
            temp = ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
            self.itemList[i] = temp
        else
            temp = self.itemList[i]
        end
        self:ShowSingel(temp, HBGetBoxRecode.logs[i])
    end

    if page == 0 then
        self.backButtonImage.color = Color.New(150/255, 150/255, 150/255, 1)
    else
        self.backButtonImage.color = Color.New(1, 1, 1, 1)
    end

    if HBGetBoxRecode.hnext == 0 then
        self.nextButtonImage.color = Color.New(150/255, 150/255, 150/255, 1)
    else
        self.nextButtonImage.color = Color.New(1, 1, 1, 1)
    end
end


function RedEnvelopesRecordView:ShowSingel(obj,  GetBoxRecodeItem)
    ModuleCache.ComponentUtil.SafeSetActive(obj, true)
    local descText = GetComponentWithPath(obj, "desc", ComponentTypeName.Text)
    descText.text = GetBoxRecodeItem.desc

    local scoreText = GetComponentWithPath(obj, "score", ComponentTypeName.Text)
    scoreText.text = GetBoxRecodeItem.score

    local timeText = GetComponentWithPath(obj, "time", ComponentTypeName.Text)
    timeText.text = GetBoxRecodeItem.time
end

function RedEnvelopesRecordView:HideItems( )
    for i = 1, #self.itemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.itemList[i], false)
    end
end

return  RedEnvelopesRecordView