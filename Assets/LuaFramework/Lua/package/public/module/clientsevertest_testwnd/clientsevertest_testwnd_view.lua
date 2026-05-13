local Class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================

---@class clientsevertest_testwnd_view
local clientsevertest_testwnd_view = Class("clientsevertest_testwnd_view", View)
local stringutil = require("util.string_util")
local ModuleCache = ModuleCache
local Manager = require("manager.function_manager")
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local GameObject = UnityEngine.GameObject
require("package.public.ClientSeverTestMng")
function clientsevertest_testwnd_view:initialize(...)
    print("初始化！！！！！！！clientsevertest_testwnd_view")
    -- 初始View
    View.initialize(self, "public/module/clientsevertestwnd/clientsevertest_testwnd.prefab", "ClientSeverTest_TestWnd", 0)
    self.closeBtn = GetComponentWithPath(self.root, "content/btn_close", ComponentTypeName.Transform).gameObject
    self.cleanAllBtn = GetComponentWithPath(self.root, "content/ContentParent/clean", ComponentTypeName.Transform).gameObject
    self.addBtn = GetComponentWithPath(self.root, "content/ContentParent/add", ComponentTypeName.Transform).gameObject
    self.startWnd = GetComponentWithPath(self.root, "content/ContentParent", ComponentTypeName.Transform).gameObject
    self.txtWnd = GetComponentWithPath(self.root, "content/txtWnd", ComponentTypeName.Transform).gameObject
    self.addWnd = GetComponentWithPath(self.root, "content/addWnd", ComponentTypeName.Transform).gameObject
    self.backBtn = GetComponentWithPath(self.root, "content/txtWnd/back", ComponentTypeName.Transform).gameObject
    self.saveBtn = GetComponentWithPath(self.root, "content/txtWnd/save", ComponentTypeName.Transform).gameObject
    self.confirmBtn = GetComponentWithPath(self.root, "content/addWnd/Yazhu/confirm", ComponentTypeName.Transform).gameObject
    self.dataitemCopy = GetComponentWithPath(self.root, "content/ContentParent/dataitemCopy", ComponentTypeName.Transform).gameObject
    self.dataitemRoot = GetComponentWithPath(self.root, "content/ContentParent/Root", ComponentTypeName.Transform)
    self.pbidInput = GetComponentWithPath(self.root, "content/addWnd/Yazhu/idInput", ComponentTypeName.InputField)
    self.getpbidInput = GetComponentWithPath(self.root, "content/addWnd/Yazhu/nameInput", ComponentTypeName.InputField)
    self.desInput = GetComponentWithPath(self.root, "content/txtWnd/Viewport/desInput", ComponentTypeName.InputField)

    self.wndtype = 1
    self.curItemData = {}
    self.itemCopyList = {}
end

function clientsevertest_testwnd_view:on_view_show()
end

function clientsevertest_testwnd_view:RefreshWnd()
    if self.wndtype == 1 then
        for i = 1, #self.itemCopyList do
            GameObject.Destroy(self.itemCopyList[i].obj)
        end
        self.itemCopyList = {}
        local dat = ClientSeverTestMng.GetClientSeverTestDate()
        if dat and dat ~= "" then
            for i = 1, #dat.item do
                local item = {}
                item.obj = GameObject.Instantiate(self.dataitemCopy, self.dataitemRoot.transform)
                item.info = dat.item[i]
                GetComponentWithPath(item.obj, "id", ComponentTypeName.Text).text = dat.item[i].PBID
                GetComponentWithPath(item.obj, "name", ComponentTypeName.Text).text = dat.item[i].GetPBID
                ModuleCache.ComponentUtil.SafeSetActive(item.obj, true)
                self.itemCopyList[i]=item
            end
        end
    elseif self.wndtype == 2 then
        self.desInput.text=""
        if self.curItemData.Des then
            self.desInput.text=self.curItemData.Des
        end

    elseif self.wndtype == 3 then
        self.pbidInput.text=""
        self.getpbidInput.text=""
        self.curItemData.PBID = ""
        self.curItemData.GetPBID = ""
    end
    self:RefreshWndShow()
end

function clientsevertest_testwnd_view:RefreshDataitem()
end

function clientsevertest_testwnd_view:ToAddWnd()
    self.wndtype = 3
    self:RefreshWnd()
end

function clientsevertest_testwnd_view:ClickConfirmBtn()
    if self.pbidInput.text == "" or self.getpbidInput.text == "" then
    else
        self.curItemData.PBID = tonumber(self.pbidInput.text) 
        self.curItemData.GetPBID = tonumber(self.getpbidInput.text)
        self.curItemData.Des=""
        self:ToTxtWnd()
    end
end

function clientsevertest_testwnd_view:ClickSaveBtn()
    if self.desInput.text == "" then
    else
        self.curItemData.Des = self.desInput.text
        ClientSeverTestMng.SaveClientSeverTestDateItem(self.curItemData)
        self:ToStartWnd()
    end
end

function clientsevertest_testwnd_view:ClickBackBtn()
    self:ToStartWnd()
end

function clientsevertest_testwnd_view:ClickCleanAllBtn()
    ClientSeverTestMng.CleanAllDate()
    self:ToStartWnd()
end


function clientsevertest_testwnd_view:ClickDataitem(obj)
    for i=1,#self.itemCopyList do
        if obj==self.itemCopyList[i].obj then
            self.curItemData= self.itemCopyList[i].info
            self:ToTxtWnd()
            break
        end
        
    end


end






function clientsevertest_testwnd_view:ToTxtWnd()
    self.wndtype = 2
    self:RefreshWnd()
end

function clientsevertest_testwnd_view:ToStartWnd()
    self.wndtype = 1
    self:RefreshWnd()
end

function clientsevertest_testwnd_view:RefreshWndShow()
    ModuleCache.ComponentUtil.SafeSetActive(self.startWnd, self.wndtype == 1)
    ModuleCache.ComponentUtil.SafeSetActive(self.txtWnd, self.wndtype == 2)
    ModuleCache.ComponentUtil.SafeSetActive(self.addWnd, self.wndtype == 3)
end

return clientsevertest_testwnd_view
