local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local stringutil = require("util.string_util")

---@class updatewnd_module:ModuleBase
---@field model goldflower_createroom_model
---@field view goldflower_createroom_view
local updatewnd_module = class("updatewnd_module", ModuleBase)
-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun

function updatewnd_module:initialize(...)
    -- 开始初始化
    ModuleBase.initialize(self, "updatewnd_view", "updatewnd_model", ...)
    self._get_app_upgrade_info_count = 0

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function updatewnd_module:on_module_inited()

    if ModuleCache.GameManager.isEditor then
        if AppData.EditorTestMode then
            return
        end
    end
    ModuleCache.PackageManager.init()
    self:process_app_version_update() -- app更新检测
end

function updatewnd_module:on_show(data)
    if (ModuleCache.GameManager.isEditor) or ModuleCache.GameManager.isReboot == true then
        if AppData.EditorTestMode then
            self:Exit()
        end
    end
end

function updatewnd_module:DownloadPackage()
    if self.needupdatenum > 0 then
        --needupdatepackage里面的顺序是 先是依赖包 再是自己 下载的时候是倒序下载会导致先下自己
        --为了不改变其他逻辑 所以这里把顺序倒序 改成显示自己 再是依赖包

        local daoxu = {}
        for _,v in ipairs(self.view.needupdatepackage) do
            table.insert(daoxu, 1, v)
        end
        self.view.needupdatepackage = daoxu

        ModuleCache.PackageManager.new_update_package_version(
            self.view.needupdatepackage[self.needupdatenum].packageName, 
            function()
                self.needupdatenum = self.needupdatenum - 1
                self:DownloadPackage()
            end)
    else
        self:Exit()
    end
end

function updatewnd_module:Exit()
    if ModuleCache.PackageManager.needRoot then
        ModuleCache.GameManager.reboot()
    else
        --if BasicSettings.audit_status and BasicSettings.audit_status=="1" then
        --    ModuleCache.ModuleManager.hide_module("update", "updatewnd")
        --    ModuleCache.ModuleManager.show_module("fish", "fish_main")
        --else
            ModuleCache.ModuleManager.hide_module("update", "updatewnd")
            ModuleCache.ModuleManager.show_module("public", "login")
        --end
    end
end

function updatewnd_module:_get_app_upgrade_info()
    self._get_app_upgrade_info_count = self._get_app_upgrade_info_count + 1
    self._last_get_app_upgrade_info_time = os.time()
    ModuleCache.GameManager.get_app_upgrade_info(function(data)
        self._get_app_upgrade_info_callback_state = true
        if data.success == true then
            if self.isDestroy then -- 要注意缓存回调时有可能view已经销毁了
                return
            end
            self:_on_app_upgrade_info(data)
        else
            -- 整包特殊处理
            if Const.IsCompletePackage and not AppData.IS_MUST_HOTUPDATE then
                UnityLogError("进入整包特殊处理地方")
                self:Exit()
                return
            end
            if self._get_app_upgrade_info_count > 3 then
                self._get_app_upgrade_info_count = 0
                self:_on_get_app_upgrade_info_error(data.resultCode)
            else
                self:_get_app_upgrade_info()
            end
        end
    end, function(wwwErrorString)
        -- 整包特殊处理
        if Const.IsCompletePackage and not AppData.IS_MUST_HOTUPDATE then
            UnityLogError("进入整包特殊处理地方")
            self:Exit()
            return
        end
        -- 不连续请求，需要延时请求
        self._get_app_upgrade_info_callback_state = true
        if self._get_app_upgrade_info_count > 3 then
            self._get_app_upgrade_info_count = 0
            self:_on_get_app_upgrade_info_error(wwwErrorString)
        else
            local diffTime = os.time() - self._last_get_app_upgrade_info_time
            if diffTime < 1 then
                self:subscibe_time_event_on(1, function()
                    self:_get_app_upgrade_info()
                end)
            else
                self:_get_app_upgrade_info()
            end
        end
    end, true)
end

function updatewnd_module:_on_get_app_upgrade_info_error(errorInfo)
    local title = "连接服务器失败，请检查您的网络设置"
    if errorInfo and (string.find(errorInfo, "No Internet Connection")) then
        errorInfo =
            "\n请检查设备的Wi-Fi和蜂窝移动数据是否已开启，并且在\"设置\"中已为此应用打开蜂窝移动数据。"
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(
            string.format("<size=50>%s</size>", title), function()
                self:_get_app_upgrade_info()
            end, function()
                ModuleCache.SDKInterface().open_ios_setting()
            end, nil, nil, "重 试", "设 置", true)
        return
    end

    ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
        string.format("<size=50>%s</size>", title), function()
            self:_get_app_upgrade_info()
        end, nil, nil, "重 试")
end

function updatewnd_module:_on_app_upgrade_info(data)
    ModuleCache.GameManager.iosAppStoreIsCheck = false -- 这里确定审核版本

    if ModuleCache.GameManager.needCheckVersionData then

        self.view.needupdatepackage = {}

        --if BasicSettings.audit_status and BasicSettings.audit_status=="1" then
        --    local updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info("fish")
        --    if updateinfo ~= nil and updateinfo ~= "notfind" then
        --      table.insert(self.view.needupdatepackage, updateinfo)
        --   end
        --else
            local updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info("update")
            if updateinfo ~= nil and #updateinfo > 0 then
                for _,v in pairs(updateinfo) do
                    table.insert(self.view.needupdatepackage, v)
                end
            end
            updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info("public")
            if updateinfo ~= nil and #updateinfo > 0 then
                for _,v in pairs(updateinfo) do
                    table.insert(self.view.needupdatepackage, v)
                end
            end
            updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info("publictable")
            if updateinfo ~= nil and #updateinfo > 0 then
                for _,v in pairs(updateinfo) do
                    table.insert(self.view.needupdatepackage, v)
                end
            end
        --end

        self.needupdatenum = #self.view.needupdatepackage
        self.view.needupdatenum = self.needupdatenum
        self.view.updateednum = 0
        self.view:on_show(data)
        self:DownloadPackage()
    end
end

function updatewnd_module:on_click(obj)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.btnAppDownloadCancel then
        self.view.objAppUpdate:SetActive(false) -- 关闭 检测小版本更新
        self:_get_app_upgrade_info() -- 没有大版本更新 检测小版本更新
    elseif obj == self.view.btnAppDownload then
        self:start_app_download(self.appUpdateData)
    end
end

-- 处理App大版本的更新
function updatewnd_module:process_app_version_update()
    -- 是否有App新版本
    local url = AppData.Url_AppUpgrade
    ModuleCache.GameManager.get_http_info(url, function(ret)
        local data = ModuleCache.Json.decode(ret)
        self.appUpdateData = data
        local ret = 0 -- 0不用理会此次更新 1为强更  2为可选择是否更新
        local baseVersion = ModuleCache.PackageManager.packageAssetData.baseVersion
        if ModuleCache.GameManager.platformIsAndroid then
            if data.AndroidVersions ~= nil and data.AndroidVersions[baseVersion] ~= nil then
                ret = tonumber(data.AndroidVersions[baseVersion])
            end
        elseif ModuleCache.GameManager.platformIsIphone then
            if data.iOSVersions ~= nil and data.iOSVersions[baseVersion] ~= nil then
                ret = tonumber(data.iOSVersions[baseVersion])
            end
        end

        if ret == nil then -- 没有则不用管
            ret = 0
        end

        if ret == 1 then -- 强更
            self:ShowUpdate(true)
        elseif ret == 2 then -- 可选择更新
            self:ShowUpdate(false)
        else
            self:_get_app_upgrade_info() -- 没有大版本更新 检测小版本更新
        end
    end, function(errorInfo)
        -- 整包特殊处理
        if Const.IsCompletePackage and not AppData.IS_MUST_HOTUPDATE then
            UnityLogError("进入整包特殊处理地方")
            self:Exit()
            return
        end
        local title = "连接服务器失败，请检查您的网络设置"
        if errorInfo and (string.find(errorInfo, "No Internet Connection")) then
            errorInfo =
                "\n请检查设备的Wi-Fi和蜂窝移动数据是否已开启，并且在\"设置\"中已为此应用打开蜂窝移动数据。"
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(
                string.format("<size=50>%s</size>", title), function()
                    self:process_app_version_update()
                end, function()
                    ModuleCache.SDKInterface().open_ios_setting()
                end, nil, nil, "重 试", "设 置", true)
            return
        end

        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
            string.format("<size=50>%s</size>", title), function()
                self:process_app_version_update()
            end, nil, nil, "重 试")
    end)
end

-- 显示更新app界面
function updatewnd_module:ShowUpdate(bForcibly)
    self.view.objAppUpdate:SetActive(true)
    self.view.btnAppDownloadCancel:SetActive(not bForcibly)

    ModuleCache.GameManager.get_http_info(AppData.Url_AppUpgradeContent, function(ret)
        self.view.txtAppUpdate.text = tostring(ret)
    end)
end

-- 下载app过程(目前是打开url)
function updatewnd_module:start_app_download(data)
    if ModuleCache.GameManager.platformIsAndroid then
        UnityEngine.Application.OpenURL(data.AndroidDownloadPath)
    else
        UnityEngine.Application.OpenURL(data.iOSDownloadPath)
    end
end

return updatewnd_module
