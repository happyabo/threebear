local ModuleCache = ModuleCache
local tonumber = tonumber
local io = io
local string = string

---@class PackageManager
local PackageManager = {}

PackageManager.unloadLoadedAssetBundleData = {}

PackageManager._chcheAllPackageJson = nil

PackageManager.DownLoadList = {}

PackageManager.DependsTag = {}

PackageManager.loadingAssetBundleData = {}

PackageManager.loadingAssetBundleFinish = {}

PackageManager.assetBundleDecompress7ZipError = {}

PackageManager.assetBundleDecompressProgress = {}

PackageManager.assetBundleDownloadProgress = {}

PackageManager.failedDownload = {}

PackageManager.downcallbacktable = {}

PackageManager.PackageName = {
    SSS = "sss", --十三水
    DouNiu = "douniu", --斗牛
    ZJH = "goldflower", --炸金花
    PDK = "pdk", --跑得快
    Public = "public",
    PublicTable = "publictable",
    DGN = "bullfight"
}

function PackageManager.init()
    local readJson
    local file, error = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. "package.txt", "r")
    if file then
        readJson = file:read("*a")
        file:close()
    else
        readJson = ModuleCache.GameSDKInterface:ReadFileFromeAssets(ModuleCache.FileUtility.EncryptFilePath(ModuleCache.CustomerUtil.platform .. "/AssetDataBytes/package.txt"))
    end
    PackageManager.set_package_asset_data(readJson)
    PackageManager.asset_bundle_manifest_version = PackageManager._get_asset_bundle_manifest_version()
    ModuleCache.Log.print(PackageManager.asset_bundle_manifest_version)
end

function PackageManager.set_package_asset_data(packageJson)
    ModuleCache.Log.print(packageJson)
    if packageJson ~= nil and packageJson ~= "" and packageJson ~= PackageManager._chcheAllPackageJson then
        PackageManager._chcheAllPackageJson = packageJson
        local updateTable = ModuleCache.Json.decode(packageJson)
        PackageManager.packageAssetData = {}
        if updateTable.baseUrl then
            PackageManager.packageAssetData.baseUrl = updateTable.baseUrl
            PackageManager.packageAssetData.baseVersion = updateTable.baseVersion
            PackageManager.packageAssetData.serverVersion = tonumber(updateTable.curVersion)
            ModuleCache.GameManager.appAssetVersion = PackageManager.packageAssetData.serverVersion

            for i = 1, #updateTable.packages do
                updateTable.packages[i].topVersion = tonumber(updateTable.packages[i].topVersion)
                updateTable.packages[i].lastVersion = tonumber(updateTable.packages[i].lastVersion)
                updateTable.packages[i].wholeFileSize = tonumber(updateTable.packages[i].wholeFileSize)
                updateTable.packages[i].incrementalFileSize = tonumber(updateTable.packages[i].incrementalFileSize)
                updateTable.packages[i].curClientVersion = PackageManager._get_package_version(updateTable.packages[i].package)
                PackageManager.packageAssetData[updateTable.packages[i].package] = updateTable.packages[i]
            end
        end
    end
end

function PackageManager.set_single_package_asset_data(packageName)
    local packageVersion = PackageManager._get_package_version(packageName)
    PackageManager.packageAssetData[packageName].curClientVersion = packageVersion
    if packageName == "public" or packageName == "publictable" or packageName == "update" then
        -- 如果有Public更新那么需要重新加载AssetBundleManifest
        ModuleCache.GameManager.appAssetVersion = packageVersion
        PackageManager._assetBundleManifestNeedReload = true
        PackageManager.asset_bundle_manifest_version = packageVersion
    end

    if (packageName == "public" or packageName == "publictable" or packageName == "update") and packageVersion > PackageManager.asset_bundle_manifest_version then
        local state = ModuleCache.GameUtil.file_copy(ModuleCache.AppData.ASSETS_DATA_ROOT .. packageName .. "/asset_bundle_manifest", ModuleCache.AppData.ASSETS_DATA_ROOT .. "asset_bundle_manifest")
        if state then
            print("更新asset_bundle_manifest：" .. packageName .. " -- " .. packageVersion .. " -- " .. PackageManager.asset_bundle_manifest_version)
            state = PackageManager._save_asset_bundle_manifest_version(packageVersion)
            PackageManager._assetBundleManifestNeedReload = true
            PackageManager.asset_bundle_manifest_version = packageVersion
        else
        end
    end
end

function PackageManager.get_cur_package_version(packageName)
    if not PackageManager.packageAssetData then
        return 0
    end

    local packageData = PackageManager.packageAssetData[packageName]
    if packageData then
        return packageData.curClientVersion
    end
    return 0
end

-- 重新加载AssetBundleManifest
function PackageManager._reload_asset_bundle_manifest()
    local manifest = ModuleCache.AssetBundleManager:LoadAssetBundle("asset_bundle_manifest")
    if manifest ~= nil then
        manifest.referencedCount = 0
        ModuleCache.AssetBundleManager:UnLoadLoadedAssetBundle(manifest, false)
        ModuleCache.AssetBundleManager:Initialize()
    end
end

function PackageManager._get_asset_bundle_manifest_version()
    local version = 0
    local file, error = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. "asset_bundle_manifest_version.txt")
    if file then
        version = file:read("*n")
        file:close()
    else
        local file, error = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. "version.txt")
        if file then
            version = file:read("*n")
            file:close()
        end
    end
    return version
end

function PackageManager._save_asset_bundle_manifest_version(version)
    return ModuleCache.GameUtil.file_save(ModuleCache.AppData.ASSETS_DATA_ROOT .. "asset_bundle_manifest_version.txt", version)
end

-- 获取package_version
function PackageManager._get_package_version(package)
    local version = 0

    if package == "public" then
        local file, error = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. "version.txt")
        if file then
            version = file:read("*n")
            file:close()
        else
            version = ModuleCache.GameManager.appInternalAssetVersion
        end
    else
        local file, error = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. package .. "/version.txt")
        if file then
            version = file:read("*n")
            file:close()
        end
    end
    return version or 0
end

---get_app_package_update_info 根据packageName获取更新数据
---@param packageName string
function PackageManager.get_app_package_update_info(packageName)
    if ModuleCache.GameManager.isEditor and ModuleCache.GameConfigProject.assetLoadType == 0 then
        if AppData.EditorTestMode then
            return nil
        end
    end

    if not PackageManager.packageAssetData then
        return nil
    end

    local getDownloadFileData = function(targetPackageUpdateData)
        -- 需要判断是否加载依赖包
        if targetPackageUpdateData.curClientVersion >= targetPackageUpdateData.topVersion then
            return nil
        end
        local downloadFileData = {}
        downloadFileData.isForceUpdate = true
        downloadFileData.packageName = packageName
        if targetPackageUpdateData.lastVersion ~= 0 and targetPackageUpdateData.curClientVersion == targetPackageUpdateData.lastVersion then
            downloadFileData.fileName = packageName .. "_incremental.pkg"
            downloadFileData.filePath =
                PackageManager.packageAssetData.baseUrl .. PackageManager.packageAssetData.baseVersion .. "/" .. targetPackageUpdateData.topVersion .. "/" .. downloadFileData.fileName
            downloadFileData.fileSize = targetPackageUpdateData.fileSizeIncremental
        else
            downloadFileData.fileName = packageName .. "_whole.pkg"
            downloadFileData.filePath =
                PackageManager.packageAssetData.baseUrl .. PackageManager.packageAssetData.baseVersion .. "/" .. targetPackageUpdateData.topVersion .. "/" .. downloadFileData.fileName
            downloadFileData.fileSize = targetPackageUpdateData.fileSizeWhole
        end
        return downloadFileData
    end

    local targetPackageUpdateData = PackageManager.packageAssetData[packageName]

    --先获取依赖的package
    if targetPackageUpdateData then
        return getDownloadFileData(targetPackageUpdateData)
    else
        print_table(PackageManager.packageAssetData, "没找到对应的package数据：" .. packageName)
    end
    return nil
end

--- 获取依赖package的更新数据
function PackageManager._get_app_depend_package_update_info(packageName)
    if (not PackageManager.packageAssetData) or (not PackageManager.packageAssetData[packageName]) then
        return {}
    end

    local dependPackagesName = PackageManager.packageAssetData[packageName].dependPackages
    if dependPackagesName and dependPackagesName ~= "" then
        dependPackagesName = string.split(dependPackagesName, "|")
        local ret = {}
        for i=1, #dependPackagesName do
            local packageVersion = PackageManager.get_cur_package_version(dependPackagesName[i])
            if tonumber(packageVersion) ~= tonumber(PackageManager.packageAssetData[dependPackagesName[i]].topVersion) then
                table.insert(ret, dependPackagesName[i])
            end
        end
        return ret
    else
        return {}
    end
end

---判断是否需要重启
function PackageManager._get_update_finish_need_root(packageName)
    local packageNamePath = packageName .. "/"
    if packageName == "public" then
        packageNamePath = ""
    end
    local file, error = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. packageNamePath .. "single_package_update_data.txt")
    if file then
        local json = file:read("*a")
        file:close()
        local single_package_update_data = ModuleCache.Json.decode(json)
        local updateFiles
        if single_package_update_data.isIncrementalUpdate then
            updateFiles = single_package_update_data.incrementalFiles
        else
            updateFiles = single_package_update_data.wholeFiles
        end
        local assetBundleIsLoaded = false
        --print_table(updateFiles)
        --local soundPath = packageName .. "/sound/"
        for i = 1, #updateFiles do
            --print(updateFiles[i])
            assetBundleIsLoaded = ModuleCache.AssetBundleManager:AssetBundleIsLoadedOnly(updateFiles[i])
            if assetBundleIsLoaded then
                print("当前package更新需要重启：" .. packageName .. " : " .. updateFiles[i])
                return true
            elseif string.find(updateFiles[i], "lua_") then
                assetBundleIsLoaded = ModuleCache.AssetBundleManager:LuaAssetBundleIsLoaded(updateFiles[i])
                if assetBundleIsLoaded then
                    print("当前package更新需要重启：" .. packageName .. " : " .. updateFiles[i])
                    return true
                end
            elseif string.find(updateFiles[i], "/sound/") then
                ModuleCache.SoundManager.unload_audio_clip_cache(updateFiles[i])
            end
        end
        print("当前package更新不需要重启：" .. packageName)
        return false
    end
    print("当前package更新需要重启，没有找到single_package_update_data：" .. packageName)
    return true
end

function PackageManager.unloadLoadedAssetBundle(loadedAssetBundle, unloadAllLoadedObjects)
    PackageManager.unloadLoadedAssetBundleData[loadedAssetBundle.assetBundleName] = true
    ModuleCache.AssetBundleManager:UnLoadLoadedAssetBundle(loadedAssetBundle, unloadAllLoadedObjects)
end

function PackageManager.get_directories(path)
    if (not PackageManager.getDirectoriesFun) then
        local type_lzip = typeof("System.IO.Directory")
        PackageManager.getDirectoriesFun = tolua.getmethod(type_lzip, "GetDirectories", typeof("System.String"))
    end
    return PackageManager.getDirectoriesFun:Call(path)
end

--清空所有下载的数据
function PackageManager.clear_all_package_download_data(onlyClearVersion)
    if not ModuleCache.FileUtility.DirectoryExists(ModuleCache.UnityEngine.Application.persistentDataPath .. "/assetsdata/") then
        return
    end

    if ModuleCache.FileUtility.Exists(ModuleCache.AppData.ASSETS_DATA_ROOT .. "version.txt") then
        ModuleCache.FileUtility.Delete(ModuleCache.AppData.ASSETS_DATA_ROOT .. "version.txt")
    end

    if ModuleCache.FileUtility.Exists(ModuleCache.AppData.ASSETS_DATA_ROOT .. "package.txt") then
        ModuleCache.FileUtility.Delete(ModuleCache.AppData.ASSETS_DATA_ROOT .. "package.txt")
    end

    local paths = PackageManager.get_directories(ModuleCache.AppData.ASSETS_DATA_ROOT)
    if paths then
        for i = 0, paths.Length - 1 do
            if ModuleCache.FileUtility.Exists(paths[i] .. "/version.txt") then
                ModuleCache.FileUtility.Delete(paths[i] .. "/version.txt")
            end
        end
    end
    if onlyClearVersion then
        return true
    end

    local result = ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/assetsdata", true)
    if not ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/image", true) then
        result = false
    end
    if not ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/temp", true) then
        result = false
    end
    if not ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/voice", true) then
        result = false
    end
    return result
end

--清空本地的缓存数据，保留log
function PackageManager.clear_persistent_data()
    ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/assetsdata", true)
    ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/voice", true)
    ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/image", true)
    ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/temp", true)
    ModuleCache.FileUtility.DeleteDirectory(ModuleCache.UnityEngine.Application.persistentDataPath .. "/apk", true)
end

--清理本地的package_file
function PackageManager.clear_package_file(packageName)
    if not ModuleCache.GameManager.platformIsAndroid then
        return
    end

    if PackageManager.has_clear_package_file then
        return
    end

    if ModuleCache.PlayerPrefsManager.GetString("clear_package_file_app_version", "") == ModuleCache.GameManager.appVersion then
        PackageManager.has_clear_package_file = true
        return
    end

    local path
    if packageName == "public" then
        path = ModuleCache.AppData.ASSETS_DATA_ROOT .. "single_package_update_data.txt"
    else
        path = ModuleCache.AppData.ASSETS_DATA_ROOT .. packageName .. "/single_package_update_data.txt"
    end

    local updateFiles
    local file, error = io.open(path)
    if file then
        local json = file:read("*a")
        file:close()
        local single_package_update_data = ModuleCache.Json.decode(json)
        if single_package_update_data and single_package_update_data.wholeFiles then
            updateFiles = single_package_update_data.wholeFiles
            table.insert(updateFiles, "asset_bundle_manifest")
            table.insert(updateFiles, "single_package_update_data.txt")
            table.insert(updateFiles, "version.txt")
            ModuleCache.LogManager.custom_Log(ModuleCache.Log.print_table(updateFiles, "updateFiles"))
        end
    end

    if packageName ~= "public" then
        ModuleCache.PlayerPrefsManager.SetString("clear_package_file_app_version", tostring(ModuleCache.GameManager.appVersion))
    end

    if not updateFiles then
        return
    end

    local needDeleteFiles = {}
    local fileList = ModuleCache.FileUtility.GetDirectoryFiles(ModuleCache.UnityEngine.Application.persistentDataPath .. "/assetsdata/" .. packageName, nil)
    if fileList then
        local size = fileList.Count
        local inUpdateFiles = false
        local shortFilePath
        local fullFile
        --print(size)
        for i = 1, size do
            inUpdateFiles = false
            fullFile = fileList[i - 1]
            shortFilePath = string.gsub(fullFile, ModuleCache.UnityEngine.Application.persistentDataPath .. "/assetsdata/", "")
            for j = 1, #updateFiles do
                if not inUpdateFiles and string.find(shortFilePath, updateFiles[j]) then
                    inUpdateFiles = true
                end
            end
            if not inUpdateFiles then
                local result = ModuleCache.FileUtility.Delete(fullFile)
                table.insert(needDeleteFiles, tostring(result) .. "_" .. fullFile)
            end
        end
    end
    if #needDeleteFiles > 0 then
        ModuleCache.TalkingDataMgr().setEventWithUID("clear_package_file_" .. packageName)
        ModuleCache.LogManager.custom_Log(ModuleCache.Log.print_table(needDeleteFiles, "needDeleteFiles"))
        ModuleCache.GameManager.reboot()
    else
    end
end

---update_package_version 更新Package，同时也会更新依赖的资源包
---@param package string
function PackageManager.new_update_package_version(curPackageName, updateFinishCallback, bDepend, bShowProgress)
    if bShowProgress == nil then
        bShowProgress = true
    end

    local updateFinishCallback_all = function( ... )
        if updateFinishCallback  then
            updateFinishCallback()
        end
        local otherfinish = PackageManager.downcallbacktable[curPackageName]
        PackageManager.downcallbacktable[curPackageName] = nil
        if otherfinish ~= nil then
            for _,v in pairs(otherfinish) do
                if v ~= nil then
                    v()
                end
            end
        end
    end

    if ModuleCache.GameManager.isEditor and ModuleCache.GameConfigProject.assetLoadType == 0 and AppData.EditorTestMode then
        if updateFinishCallback_all  then
            updateFinishCallback_all()
        end
        return
    end

    PackageManager.DependsTag[curPackageName] = bDepend

    print("update_package_version：" .. curPackageName)

    --如果正在队列中 则返回
    if PackageManager.IsInDownloadList(curPackageName) and bDepend == nil then
        callbacktable = PackageManager.downcallbacktable[curPackageName]
        if callbacktable == nil then
            callbacktable = {}
            table.insert(callbacktable, updateFinishCallback)
        end  
        PackageManager.downcallbacktable[curPackageName] = callbacktable
         
        return
    end

    if PackageManager.loadingAssetBundleData[curPackageName] then   --正在加载中的等待加载完成
        print("PackageManager.loadingAssetBundleData")
        callbacktable = PackageManager.downcallbacktable[curPackageName]
        if callbacktable == nil then
            callbacktable = {}
            table.insert(callbacktable, updateFinishCallback)
        end  
        PackageManager.downcallbacktable[curPackageName] = callbacktable
        return
    end

    local updateFinishCallback_local = function(updateIntentData, notUpdateModuleCallback)
        if not notUpdateModuleCallback then
            ---TODO 需要判断是否需要复制asset_bundle_manifest到主目录，并且重置AssetBundleManifest
            PackageManager.set_single_package_asset_data(updateIntentData.updatePackageName)
            if updateIntentData and not PackageManager.needRoot then
                PackageManager.needRoot = PackageManager._get_update_finish_need_root(updateIntentData.updatePackageName)
            end
        end
        
        if PackageManager._assetBundleManifestNeedReload == false then
            PackageManager._reload_asset_bundle_manifest()
        end
        PackageManager._assetBundleManifestNeedReload = false
        PackageManager.loadingAssetBundleData[curPackageName] = nil

        for k, v in pairs(PackageManager.loadingAssetBundleFinish) do
            local temp = PackageManager.loadingAssetBundleFinish[k]
            if temp then
                temp(updateIntentData)
            end
        end
        if updateFinishCallback_all then
            updateFinishCallback_all()
        end

        if Game_Data.GamePackageName_CN[curPackageName] and PackageManager.DependsTag[curPackageName] == nil then
            local szTips = Game_Data.GamePackageName_CN[curPackageName] .. "已下载完成"
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(szTips)
        end
        if PackageManager.DependsTag[curPackageName] == nil then
            PackageManager.DownloadNextPackage()    --检测下载下一个
        end
    end

    --如果当前已是最新版本 直接下一步
    local curPackageIsNew = false --当前要更新的主包是不是最新版本
    local versionInfo = ModuleCache.PackageManager.packageAssetData[curPackageName]
    if versionInfo then
        if versionInfo.curClientVersion >= versionInfo.topVersion then
            curPackageIsNew = true
            --检测 依赖包是不是也是最新
            local dependneedupdate = false
            local dependPackage = PackageManager._get_app_depend_package_update_info(curPackageName)
            if #dependPackage > 0 then
                for _,v in pairs(dependPackage) do
                    local dep_v = ModuleCache.PackageManager.packageAssetData[v]
                    if dep_v then
                       if dep_v.curClientVersion < dep_v.topVersion then
                            --不需要更新
                            dependneedupdate = true
                       end
                    else
                        dependneedupdate = true
                    end
                end
            end

            if not dependneedupdate then
                local updatePackageAssetData = PackageManager.get_app_package_update_info(curPackageName)
                local intentData = {
                    updatePackageName = curPackageName,
                    assetVersion = updatePackageAssetData,
                    canCancelUpdate = false,
                    updateFinishCallback = updateFinishCallback_local,
                    --是否静默更新
                    silentlyUpdate = false
                }
                updateFinishCallback_local(intentData)

                return
            end
        end
    end

    

    if ModuleCache.FunctionManager.GetTableLen(PackageManager.loadingAssetBundleData) > 0 then  --如果当前有正在下载的列表 则加入队列中
        local bExist = false
        for k,v in ipairs(PackageManager.DownLoadList) do
            if v == curPackageName then
                bExist = true
            end
        end
        if not bExist then
            table.insert(PackageManager.DownLoadList, curPackageName)
            if Game_Data.GamePackageName_CN[curPackageName] ~= nil then
                local szTips = Game_Data.GamePackageName_CN[curPackageName] .. "已加入下载队列"
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(szTips)
            end
            --显示等待中
            local waitParam = {}
            waitParam.updatePackageName = curPackageName
            waitParam.downloadProgress = -1
            for k, v in pairs(PackageManager.assetBundleDownloadProgress) do
                local temp = PackageManager.assetBundleDownloadProgress[k]
                if temp then
                    temp(waitParam)
                end
            end
        end
        return
    end

    

    if ModuleCache.GameManager.iosAppStoreIsCheck then
        return
    end

    --获取依赖包 先下载依赖包
    local dependPackage = PackageManager._get_app_depend_package_update_info(curPackageName)
    if PackageManager.DependsTag[curPackageName] == nil then
        PackageManager.maxDownload = 1
    end
    if PackageManager.DependsTag[curPackageName] == nil and #dependPackage > 0 then
        local dependIndex = 1
        PackageManager.curDownloadIndex = dependIndex
        PackageManager.maxDownload = #dependPackage + 1
        -- if curPackageIsNew then
        --     --只需要更新依赖包的情况
        --     PackageManager.maxDownload = #dependPackage
        -- end
        PackageManager.curMulityPackageName = curPackageName

        local function downloadNextDependPackage()
                if dependPackage[dependIndex] ~= nil then
                    PackageManager.new_update_package_version(dependPackage[dependIndex], 
                        function()
                            dependIndex = dependIndex + 1
                            PackageManager.curDownloadIndex = PackageManager.curDownloadIndex + 1
                            downloadNextDependPackage()
                        end, 
                        true,
                        true
                    )
                else
                    PackageManager.new_update_package_version(curPackageName, 
                        updateFinishCallback,
                        nil,
                        true
                    )
                    return
                end
             end
        downloadNextDependPackage()
        return
    end

    
    PackageManager.needRoot = false

    local updatePackageAssetData = PackageManager.get_app_package_update_info(curPackageName)
    local intentData = {
        updatePackageName = curPackageName,
        assetVersion = updatePackageAssetData,
        canCancelUpdate = false,
        updateFinishCallback = nil,
        --是否静默更新
        silentlyUpdate = false
    }
    PackageManager.loadingAssetBundleData[curPackageName] = intentData

    intentData.updateFailureCallback = function(ret) -- 更新失败需要再次走更新逻辑
        --整包特殊处理
        if Const.IsCompletePackage and not AppData.IS_MUST_HOTUPDATE then
            UnityLogError("进入整包特殊处理地方")
            for k, v in pairs(PackageManager.loadingAssetBundleFinish) do
                local temp = PackageManager.loadingAssetBundleFinish[k]
                if temp then
                    temp(intentData)
                end
            end
            ModuleCache.PackageManager.failedDownload[curPackageName] = true
            ModuleCache.PackageManager.loadingAssetBundleData[curPackageName] = nil
            if updateFinishCallback_all then
                updateFinishCallback_all()
            end

            local otherfinish = PackageManager.downcallbacktable[curPackageName]
            PackageManager.downcallbacktable[curPackageName] = nil
            if otherfinish ~= nil then
                for _,v in pairs(otherfinish) do
                    if v ~= nil then
                        v()
                    end
                end
            end

            return
        end
        local errorInfo = "资源下载失败，请检查网络后重试"
        PackageManager.loadingAssetBundleData[curPackageName] = nil
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
            errorInfo,
            function()
                PackageManager.new_update_package_version(curPackageName,updateFinishCallback)
            end
        )
    end

    -- 有主包更新的情况 更新完主包后判断下是否有分包下载
    intentData.updateFinishCallback = updateFinishCallback_local

    if updatePackageAssetData then
        PackageManager.downFiles(intentData, curPackageName, updateFinishCallback_all, bShowProgress)
    else
        intentData.updateFinishCallback(intentData, true)
    end
end

function PackageManager.downFiles(intentData, curPackageName, updateFinishCallback, bShowProgress)
    local assetVersionData = intentData.assetVersion
    local assetsDownloadFilePath = ModuleCache.AppData.ASSETS_DOWNLOAD_ROOT .. assetVersionData.fileName
    ModuleCache.FileUtility.DownloadFile(
        assetVersionData.filePath,
        assetsDownloadFilePath,
        function(result)
            ModuleCache.Log.print(result, assetVersionData.filePath)
            if result == "download sucess" then
                -- self.view.textSliderInfo.text = ""
                ModuleCache.FileUtility.Decompress7ZipAsync(
                    assetsDownloadFilePath,
                    ModuleCache.AppData.ASSETS_DATA_ROOT,
                    false,
                    true,
                    function(result)
                        if result == 1 then
                        else
                            print("解压资源失败：" .. result)
                            ModuleCache.Log.report_exception("解压资源失败", result .. " | " .. assetVersionData.fileName)
                            ModuleCache.PackageManager.clear_all_package_download_data()

                            for k, v in pairs(PackageManager.assetBundleDecompress7ZipError) do
                                local temp = PackageManager.assetBundleDecompress7ZipError[k]
                                if temp then
                                    temp(result)
                                end
                            end
                            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                                ("解压资源失败：" .. result),
                                function()
                                    ModuleCache.GameManager.reboot()
                                end
                            )
                            return
                        end

                        if (intentData.updateFinishCallback) then
                            intentData.updateFinishCallback(intentData)
                        else
                        end
                    end,
                    function(decompressProgress)
                        intentData.decompressProgress = decompressProgress
                        for k, v in pairs(PackageManager.assetBundleDecompressProgress) do
                            local temp = PackageManager.assetBundleDecompressProgress[k]
                            if temp then
                                temp(intentData)
                            end
                        end
                    end
                )
            elseif result == "save file error" then
                local errorInfo = string.format("保存文件失败，请检查您设备的磁盘是否足够\n<size=20>%s\n稍后请重新启动应用</size>", assetVersionData.fileName)
                ModuleCache.ModuleManager.show_public_module("alertdialog"):show_center_button(
                    errorInfo,
                    function()
                        UnityEngine.Application.Quit()
                    end,
                    nil
                )
            else
                print("下载失败需要重试：" .. result)
                --整包特殊处理
                if Const.IsCompletePackage and not AppData.IS_MUST_HOTUPDATE then
                    UnityLogError("进入整包特殊处理地方")
                    for k, v in pairs(PackageManager.loadingAssetBundleFinish) do
                        local temp = PackageManager.loadingAssetBundleFinish[k]
                        if temp then
                            temp(intentData)
                        end
                    end
                    --清空包 防止再下载
                    ModuleCache.PackageManager.failedDownload[curPackageName] = true
                    ModuleCache.PackageManager.loadingAssetBundleData[curPackageName] = nil
                    --设置当前包 为最新包
                    PackageManager.packageAssetData[curPackageName].curClientVersion = PackageManager.packageAssetData[curPackageName].topVersion
                    if updateFinishCallback then
                        updateFinishCallback()
                    end
                    return
                end
                if intentData.updateFailureCallback then
                    intentData.updateFailureCallback(result)
                end
            end
        end,
        function(downloadProgress)
            if PackageManager.maxDownload > 1 then
                downloadProgress = (PackageManager.curDownloadIndex-1) / PackageManager.maxDownload + (downloadProgress / PackageManager.maxDownload)
            end
            intentData.downloadProgress = downloadProgress

            local progress = {}
            progress.downloadProgress = downloadProgress
            if PackageManager.maxDownload > 1 then
                progress.updatePackageName = PackageManager.curMulityPackageName
            else
                progress.updatePackageName = intentData.updatePackageName
            end

            -- progress.updatePackageName = PackageManager.downpackagename
            
            for k, v in pairs(PackageManager.assetBundleDownloadProgress) do
                local temp = PackageManager.assetBundleDownloadProgress[k]
                if temp then
                    if bShowProgress then
                        temp(progress)
                    end
                end
            end
        end
    )
end

--开始下载下一个资源包
function PackageManager.DownloadNextPackage()
    UnityLogError("DownloadNextPackage 下载下一个检测")
    if #PackageManager.DownLoadList > 0 then
        local curPackageName = PackageManager.DownLoadList[1]
        table.remove(PackageManager.DownLoadList, 1)
        UnityLogError("DownloadNextPackage 开始下载下一个: " .. curPackageName)
        PackageManager.new_update_package_version(curPackageName, nil, nil, true)
    end
end

--是否在队列中
function PackageManager.IsInDownloadList(packageName)
    for i,v in ipairs(PackageManager.DownLoadList) do
        if PackageManager.DownLoadList[i] == packageName then
            return true
        end
    end
    return false
end

function PackageManager.new_get_app_package_update_info(packageName, bDepend)
    local downloadFileData_all = {}

    if ModuleCache.GameManager.isEditor and ModuleCache.GameConfigProject.assetLoadType == 0 then
        if AppData.EditorTestMode then
            return downloadFileData_all
        end
    end

    if not PackageManager.packageAssetData then
        return downloadFileData_all
    end

    --整包更新如果设置有失败标记 则不更新
    if Const.IsCompletePackage and not AppData.IS_MUST_HOTUPDATE then
        if ModuleCache.PackageManager.failedDownload[packageName] then
            return downloadFileData_all
        end
    end

    local getDownloadFileData = function(targetPackageUpdateData)
        local downloadFileData_all_temp = {}
        --检测依赖资源是否需要下载  不支持 链式依赖
        if bDepend == nil then
            --当前不是依赖资源
            local dependPackage = PackageManager._get_app_depend_package_update_info(packageName)
            if #dependPackage > 0 then
                for _,v in pairs(dependPackage) do
                    print("check update package= "..tostring(v))
                    local downloadFileDatadep = PackageManager.new_get_app_package_update_info(v, true)
                    print("downloadFileDatadep len = "..tostring(#downloadFileDatadep))
                    if downloadFileDatadep ~= nil and #downloadFileDatadep > 0 then
                        for _,v2 in pairs(downloadFileDatadep) do
                            print("downloadFileDatadep add v2= "..tostring(v2.packageName))
                            table.insert(downloadFileData_all_temp, v2)
                         end 
                    end
                end
            end
        end

        if targetPackageUpdateData.curClientVersion >= targetPackageUpdateData.topVersion then
            print("check not update package= "..tostring(packageName)
                ..",curClientVersion="..tostring(targetPackageUpdateData.curClientVersion)
                ..",topVersion="..tostring(targetPackageUpdateData.topVersion)
                )
            return downloadFileData_all_temp
        end

        local downloadFileData = {}
        downloadFileData.isForceUpdate = true
        downloadFileData.packageName = packageName
        if targetPackageUpdateData.lastVersion ~= 0 and targetPackageUpdateData.curClientVersion == targetPackageUpdateData.lastVersion then
            downloadFileData.fileName = packageName .. "_incremental.pkg"
            downloadFileData.filePath =
                PackageManager.packageAssetData.baseUrl .. PackageManager.packageAssetData.baseVersion .. "/" .. targetPackageUpdateData.topVersion .. "/" .. downloadFileData.fileName
            downloadFileData.fileSize = targetPackageUpdateData.fileSizeIncremental
        else
            downloadFileData.fileName = packageName .. "_whole.pkg"
            downloadFileData.filePath =
                PackageManager.packageAssetData.baseUrl .. PackageManager.packageAssetData.baseVersion .. "/" .. targetPackageUpdateData.topVersion .. "/" .. downloadFileData.fileName
            downloadFileData.fileSize = targetPackageUpdateData.fileSizeWhole
        end
        print("downloadFileDatadep add downloadFileData= "..tostring(downloadFileData.packageName))
        table.insert(downloadFileData_all_temp, downloadFileData)
        return downloadFileData_all_temp
    end

    local targetPackageUpdateData = PackageManager.packageAssetData[packageName]

    --先获取依赖的package
    if targetPackageUpdateData then
        return getDownloadFileData(targetPackageUpdateData)
    else
        -- print_table(PackageManager.packageAssetData, "没找到对应的package数据：" .. packageName)
    end
    return downloadFileData_all
end

return PackageManager
