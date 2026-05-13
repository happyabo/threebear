local Class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================

---@class updatewnd_view
local updatewnd_view = Class("updatewnd_view", View)
local stringutil = require("util.string_util")
local ModuleCache = ModuleCache
local Manager = require("manager.function_manager")
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

local GameObject = UnityEngine.GameObject
function updatewnd_view:initialize(...)
    -- 初始View
    View.initialize(self, "update/module/updatewnd/updatewnd.prefab", "UpdateWnd", 2)

    self.ProTxt = GetComponentWithPath(self.root, "main/Center/Slider/TextInfo", ComponentTypeName.Text)
    self.updateroot = GetComponentWithPath(self.root, "main/Center", ComponentTypeName.Transform).gameObject
    self.UpdatenumTxt = GetComponentWithPath(self.root, "main/Center/updatenum", ComponentTypeName.Text)
    self.FillImg=GetComponentWithPath(self.root, "main/Center/Slider/FillArea/Fill", ComponentTypeName.Image)
    self.Background = GetComponentWithPath(self.root, "Background", ComponentTypeName.Transform).gameObject

    ModuleCache.PackageManager.assetBundleDownloadProgress["updatewnd_view"] = function(intentData)
        self:OnAssetBundleDownloadProgress(intentData)
    end
    ModuleCache.PackageManager.assetBundleDecompressProgress["updatewnd_view"] = function(intentData)
        self:OnAssetBundleDecompressProgress(intentData)
    end
    ModuleCache.PackageManager.loadingAssetBundleFinish["updatewnd_view"] = function(intentData)
        self:OnLoadingAssetBundleFinish(intentData)
    end
    ModuleCache.ComponentUtil.SafeSetActive(self.updateroot, false)

    --大版本更新的内容
    self.objAppUpdate = GetComponentWithPath(self.root, "main/AppUpdate", ComponentTypeName.Transform).gameObject
    self.btnAppDownload = GetComponentWithPath(self.root, "main/AppUpdate/Btns/ButtonConfirm", ComponentTypeName.Transform).gameObject
    self.btnAppDownloadCancel = GetComponentWithPath(self.root, "main/AppUpdate/Btns/ButtonCancel", ComponentTypeName.Transform).gameObject
    self.txtAppUpdate = GetComponentWithPath(self.root, "main/AppUpdate/Background/Image/ScrollView/Content", ComponentTypeName.Text)
    self.updateednum = 1
    self.needupdatenum = 1
end


function updatewnd_view:on_show(data)

    if self.needupdatenum>0 then
        ModuleCache.ComponentUtil.SafeSetActive(self.Background, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.updateroot, true)
        self.UpdatenumTxt.text=self.updateednum.."/".. self.needupdatenum
        self.FillImg.fillAmount=0
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.Background, false)
        ModuleCache.ComponentUtil.SafeSetActive(self.updateroot, false)
    end


end


function updatewnd_view:OnAssetBundleDownloadProgress(intentData)
    if intentData then
        local p=math.floor(intentData.downloadProgress* 50)
        self.ProTxt.text ="资源下载".. tostring(p) .. "%"
        self.FillImg.fillAmount=p/100
    end
end

function updatewnd_view:OnAssetBundleDecompressProgress(intentData)
    if intentData then
        local p=50 + math.floor(intentData.downloadProgress * 50)
        self.ProTxt.text = "资源下载".. tostring(50 + math.floor(intentData.downloadProgress * 50)) .. "%"
        self.FillImg.fillAmount=p/100

    end
end

function updatewnd_view:OnLoadingAssetBundleFinish(intentData)
    if intentData then
        self.updateednum=self.updateednum+1
        self.UpdatenumTxt.text=self.updateednum.."/".. self.needupdatenum
    end
end








return updatewnd_view
