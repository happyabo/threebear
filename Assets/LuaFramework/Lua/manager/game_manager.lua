local ModuleCache = ModuleCache
--local print = print
local UnityEngine = UnityEngine
local GameObject = UnityEngine.GameObject
---@type AppData
local AppData = AppData
---@type GameUtil
local Util = Util
local table = table
local string = string
local modelData = require("package.public.model.model_data")
local stringutil = require('util.string_util')


---@class GameManager
local GameManager = {}

GameManager.developmentMode = false

--是否是测试人员
GameManager.tester = false
-- 初始化地址
GameManager.Server_Host = nil
GameManager.Server_Host_Gold = nil

-- 大众玩法的地址
GameManager.Public_Server_Host = nil

GameManager.appVersion = UnityEngine.Application.version
GameManager.appAssetVersion = 0
GameManager.appLocalAssetVersion = 0
GameManager.curPackageVersion = 0

-- 渠道
GameManager.channel = "Official"

GameManager.netAdress = {}
GameManager.netAdress.httpCurApiUrl = nil
-- 当前的服务器ip
GameManager.netAdress.curServerHostIp = nil

GameManager.netAdress._httpApiUrlList = nil

--Android=1 iOS=2 用于版本升级、审核
GameManager.customOsType = nil
--Android 或者 IPhonePlayer  用于更新资源、地址分配
GameManager.customPlatformName = nil
-- 是否为手机设备
GameManager.deviceIsMobile = nil

-- ios版本是否在审核
GameManager.iosAppStoreIsCheck = false

-- 是否需要热更新资源
GameManager.needCheckVersionData = true

-- 在进入大厅时是否需要自动显示活动界面
GameManager.isNeedShowActivity = true

-- 当前选择的省份
GameManager.curProvince = 0
-- 是否第一次进游戏
GameManager.isFirstInGame = false

-- 当前选择的玩法的gameid 我数字
GameManager.curGameId = 0
-- 当前选择的玩法所在地区
GameManager.curLocation = 1

GameManager.isEditor = false

-- 是否开启服务器灰度测试
GameManager.openGameServerGradationTest = false

-- 是否为测试者
GameManager.isTestUser = false


GameManager.print_toggle_data = {}

GameManager.gameRoot = nil

function GameManager.init()
    GameManager.modeData = require("package.public.model.model_data")

    UnityEngine.Application.targetFrameRate = 30
    GameManager.set_client_asset_version()
    GameManager.developmentMode = ModuleCache.GameConfigProject.developmentMode
    if ModuleCache.GameConfigProject.channel ~= "" then
        GameManager.channel = ModuleCache.GameConfigProject.channel
    end
    GameManager.customPlatformName = ModuleCache.CustomerUtil.platform
    GameManager.gameConfigProjectHttpApiUrl = ModuleCache.GameConfigProject.httpApiUrl

    if GameManager.developmentMode or ModuleCache.PlayerPrefsManager.GetInt(ModuleCache.AppData.PLAYER_PREFS_KEY_OpenDevelopmentMode, 0) == 1 then
        GameManager.tester = true
    end

    if GameManager.customPlatformName == "iOS" then
        GameManager.customOsType = 2
        GameManager.customPlatformName = "IPhonePlayer"
        GameManager.deviceIsMobile = true
        GameManager.platformIsIphone = true
    elseif GameManager.customPlatformName == "Windows" then
        GameManager.customOsType = 3
        --GameManager.developmentMode = true
    elseif GameManager.customPlatformName == "OSX" then
        GameManager.customOsType = 4
        --GameManager.developmentMode = true
    else
        GameManager.platformIsAndroid = true
        GameManager.customOsType = 1
        GameManager.deviceIsMobile = true
    end

    local t = typeof('UnityEngine.SystemInfo')
    local property = tolua.getproperty(t, 'deviceModel')
    GameManager.deviceModel = property:Get(nil, nil)

    property = tolua.getproperty(t, 'operatingSystem')
    GameManager.operatingSystem = property:Get(nil, nil)

    GameManager.needCheckVersionData = true
    local runtimePlatform = tostring(UnityEngine.Application.platform)
    GameManager.runtimePlatform = runtimePlatform

    GameManager.isEditor = false
    if runtimePlatform == "OSXEditor" or runtimePlatform == "WindowsEditor" then
        GameManager.isEditor = true
        if ModuleCache.GameConfigProject.assetLoadType == 0 then
            --GameManager.needCheckVersionData = false
            GameManager.deviceIsMobile = false
        end
    end

    GameManager.set_upgrade_net_adres()

    local user = ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCOUNT, "noUser")
    GameManager.isFirstInGame = ModuleCache.PlayerPrefsManager.GetInt(AppData.PLAYER_PREFS_KEY_PLAY_MODE_SET.."_"..user, 0) == 0


    if not GameManager.isFirstInGame then
        if GameManager.curGameId ~= 0 and GameManager.curProvince ~= 0 then
            ModuleCache.PlayerPrefsManager.SetInt(AppData.PLAYER_PREFS_KEY_PLAY_MODE_SET.."_"..user, 1)
            GameManager.isFirstInGame = false
        end
    end
end

-- 设置GameManager中的Server_Host，这是游戏中真正用于请求的ip
function GameManager.set_server_host()
    if not AppData.ServerHostData then
        return
    end
    --测试环境 目前先用测试地址 --正式服改地址
    if GameManager.deviceIsMobile and ModuleCache.PlayerPrefsManager.GetInt(ModuleCache.AppData.USE_TEST_DEVELOP_MOD, 0) > 0 then
        ModuleCache.GameConfigProject.developmentMode = true
        GameManager.developmentMode = true
        GameManager.isTestUser = true
        if ModuleCache.PlayerPrefsManager.GetInt(ModuleCache.AppData.USE_TEST_DEVELOP_MOD, 0) == 2 and AppData.ServerHostData.test2 then
            GameManager.Server_Host = AppData.ServerHostData.test2
            GameManager.Server_Host_Gold = AppData.Server_Host_Datas.dhamqp.test2
        else
            GameManager.Server_Host = AppData.ServerHostData.test
            GameManager.Server_Host_Gold = AppData.Server_Host_Datas.dhamqp.test
        end
    else
        if ModuleCache.GameConfigProject.developmentMode then
            if ModuleCache.PlayerPrefsManager.GetInt(ModuleCache.AppData.USE_TEST_DEVELOP_MOD, 0) == 2 and AppData.ServerHostData.test2 then
                GameManager.Server_Host = AppData.ServerHostData.test2
                GameManager.Server_Host_Gold = AppData.Server_Host_Datas.dhamqp.test2
            else
                GameManager.Server_Host = AppData.ServerHostData.test
                GameManager.Server_Host_Gold = AppData.Server_Host_Datas.dhamqp.test
            end
            GameManager.isTestUser = true
        end
    end
end

--- 获取Upgrade升级的专用地址
function GameManager.set_upgrade_net_adres(forceUserTestUrl)
    local url = nil
    local readJson
    local file, error = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. "package.txt")
    if file then
        readJson = file:read("*a")
        file:close()
    else
        readJson = ModuleCache.GameSDKInterface:ReadFileFromeAssets(ModuleCache.FileUtility.EncryptFilePath(ModuleCache.CustomerUtil.platform .. "/AssetDataBytes/package.txt"))
    end
    local updateTable = ModuleCache.Json.decode(readJson)
        
    --移动平台
    if GameManager.deviceIsMobile then
        url = "http://192.168.1.101:8081/"
    else
        --开发者模式(editor)
        if ModuleCache.GameConfigProject.developmentMode then
            url = "http://192.168.1.101:8081/"
        else --非开发者模式(windows || mac os)
            url = "http://192.168.1.101:8081/"
        end
    end

    AppData.Url_Upgrade = updateTable.baseUrl .. updateTable.baseVersion .. "/package.txt"
    AppData.Url_AppUpgrade = updateTable.baseUrl .. "VersionManager.txt"
    AppData.Url_AppUpgradeContent = updateTable.baseUrl .. "UpdateContent.txt"
end


--- 获取基准分辨率， 返回width,height
function GameManager.get_basis_screen_resolution()
    if not GameManager.basis_screen_resolution then
        GameManager.basis_screen_resolution = {}
        --        LuaHelper.GetComponentWithPath(view.gameObject, "Player/DefaultHead", IMAGE)
        local canvasSizeDelta = ModuleCache.ComponentManager.GetComponentWithPath(UnityEngine.GameObject.Find("GameRoot"), "Lobby/UIRoot/UIWindowParent/Canvas", ComponentTypeName.RectTransform).sizeDelta
        local math = math
        GameManager.basis_screen_resolution.width = math.ceil(canvasSizeDelta.x)
        GameManager.basis_screen_resolution.height = math.ceil(canvasSizeDelta.y)
    end
    return GameManager.basis_screen_resolution
end

function GameManager.set_client_asset_version()
    local platform = ModuleCache.CustomerUtil.platform
    local appAssetVersion
    local appInternalAssetVersion = 0
    local text = ModuleCache.GameSDKInterface:ReadFileFromeAssets(ModuleCache.FileUtility.EncryptFilePath(platform .. "/AssetDataBytes/version.txt"))
    print("app内置资源版本号", text)
    appInternalAssetVersion = tonumber(text)
    appAssetVersion = appInternalAssetVersion or 0
    GameManager.appInternalAssetVersion = appAssetVersion
    local file, error = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. "version.txt")
    if file then
        local persistentAssetVersion = file:read("*n")
        file:close()
        if persistentAssetVersion >= appInternalAssetVersion then
            appAssetVersion = persistentAssetVersion
        else
            print("app包中的资源比磁盘中的资源要新，需要把磁盘中的资源删除掉", appInternalAssetVersion)
            ModuleCache.PackageManager.clear_all_package_download_data()
        end
        print("本地资源版本号", persistentAssetVersion)
    else
        print("磁盘中不存在version.txt：", error)
    end

    --如果是覆盖安装的版本 package的baseversion 和内置版本号不一样  此时删除旧资源
    local file2, error2 = io.open(ModuleCache.AppData.ASSETS_DATA_ROOT .. "package.txt")
    if file2 then
        local jsonData = file2:read("*all")
        file2:close()
        if jsonData ~= nil and jsonData ~= "" then
            local isok,data = Util.JsonDecode_pcall(jsonData)
            if not isok then
                --解析文件失败删了热更的资源
                UnityLogBlue("解析文件失败 删除热更资源", appInternalAssetVersion)
                ModuleCache.PackageManager.clear_all_package_download_data()
            else
                if data.baseVersion ~= nil and data.baseVersion ~= "" then
                    local assetBaseVersion = string.split(data.baseVersion, "_")
                    if assetBaseVersion ~= nil and #assetBaseVersion >= 2 then
                        assetBaseVersion = assetBaseVersion[2]
                        if tonumber(assetBaseVersion) ~= appInternalAssetVersion then   --app大版本不一样   删除旧资源
                            UnityLogBlue("app内置版本 与 热更资源基础版本 不一致, 删除热更资源", appInternalAssetVersion)
                            ModuleCache.PackageManager.clear_all_package_download_data()
                        else
                            UnityLogBlue("app内置版本 与 热更资源基础版本 相同 , 走正常流程", appInternalAssetVersion)
                        end
                    end
                end
            end
        end
    end

    GameManager.appAssetVersion = appAssetVersion
end


-- 账号注销
function GameManager.logout(clearCacheAccount)
    if clearCacheAccount then
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCOUNT, "0")
    end
    GameManager.isLogout = true
    ModuleCache.PlayerPrefsManager.SetInt(AppData.PLAYER_LOGIN_TYPE, 0)
    -- 暂时先屏蔽掉
    ModuleCache.JMsgManager.clean()
    PB_Message_Manager.GameType=nil
    PB_Message_Manager.StopHeart()
    ModuleCache.net.NetClientManager.disconnect_all_client()
    LuaBridge.ClientSocket.CloseSocket(false)
    -- for k,v in pairs(AppData.allPackageConfig) do
    --     if v.package_name ~= "public" then
    --         ModuleCache.ModuleManager.destroy_package(v.package_name)
    --     end
    -- end
    ModuleCache.ModuleManager.destroy_all_package()
    ModuleCache.PackageManager.assetBundleDownloadProgress = {}
    ModuleCache.PackageManager.assetBundleDecompressProgress = {}
    ModuleCache.PackageManager.loadingAssetBundleFinish = {}

    PB_Message_Manager.ReSet()
    modelData.reset()
    ModuleCache.ModuleManager.show_module("public", "login")
end

-- 重启游戏
GameManager.isReboot = false
function GameManager.reboot(clearAllDownloadAsset)
    if ModuleCache.GameManager.platformIsAndroid then
        ModuleCache.GameSDKInterface:RestartApplication()
        return
    end

    GameManager.resume_orientation()

    ModuleCache.Log.print("游戏内部重启")
    --return
    local uiCamera = ModuleCache.ComponentUtil.Find(GameObject.Find("GameRoot"), "Game/UIRoot/UICamera")
    if not uiCamera then
        uiCamera = ModuleCache.ComponentUtil.Find(GameObject.Find("GameRoot"), "Public/UIRoot/UICamera")
    end
    uiCamera:SetActive(false)
    GameObject.Find("GameRoot"):SetActive(false)
    ModuleCache.AssetBundleManager:Reset(true)  --清空所有的值
    ModuleCache.AssetBundleManager:Initialize() -- 必须要初始化才能再次使用
    ModuleCache.CustomerUtil.ReloadCurScene()
    
end

function GameManager.removeRequiredByName(luaPackage)
    for key, _ in pairs(package.loaded) do
        if string.find(tostring(key), luaPackage) == 1 then
            package.loaded[key] = nil
        end
    end
end

function GameManager.repair()
    local OpenDevelopmentMode = ModuleCache.PlayerPrefsManager.GetInt(ModuleCache.AppData.PLAYER_PREFS_KEY_OpenDevelopmentMode, 0)
    ModuleCache.PlayerPrefsManager.DeleteAll()
    ModuleCache.PlayerPrefsManager.SetInt(ModuleCache.AppData.PLAYER_PREFS_KEY_OpenDevelopmentMode, OpenDevelopmentMode)
    ModuleCache.PackageManager.clear_all_package_download_data(true)
    ModuleCache.PackageManager.clear_persistent_data()
    ModuleCache.GameManager.reboot()
end

-- 选择游戏玩法
function GameManager.select_game_id(gameID)
    print("设置玩法id",gameID)

end

-- 选择游戏玩法
function GameManager.select_game_id_not_record(gameID)

end

function GameManager.get_cur_package_version()
    local packageName = ModuleCache.PlayModeUtil.getInfoByGameId(GameManager.curGameId)
    if packageName then
        packageName = packageName.package
    end

    if packageName then
        return ModuleCache.PackageManager.get_cur_package_version(packageName)
    end

    return nil
end



--==============================--  
--desc:获取版本升级数据
--time:2017-04-26 11:34:34
--@wwwData:
--@wwwDataError:
--return
--==============================--
function GameManager.get_app_upgrade_info(sucessCallback, errorCallback, showNetprompt)
    HelpFun.GetHttpTxt(AppData.Url_Upgrade, function(issuccess, strRet)
        local isok = false
        if stringutil.IsNullOrEmpty(issuccess) or issuccess == "false" or stringutil.IsNullOrEmpty(strRet) then
            isok = false
        else
            if string.find(strRet, "error") or string.find(strRet, "Error") or string.find(strRet, "Exception") then
                isok = false
            else
                isok = true
            end
        end

        if not isok then
            if errorCallback then
                errorCallback(strRet)
            end
            return
        elseif sucessCallback then
            local isjiexiok,jsonData = Util.JsonDecode_pcall(strRet)
            if not isjiexiok then
                if errorCallback then
                    errorCallback("解析失败")
                end
                return
            else
                ModuleCache.FileUtility.SaveFile(ModuleCache.AppData.ASSETS_DATA_ROOT.."package.txt",strRet)
                ModuleCache.PackageManager.set_package_asset_data(strRet)
                
                jsonData.success = true
                sucessCallback(jsonData)
            end
        end
    end)
end

function GameManager.get_http_info(url, sucessCallback, errorCallback)
    HelpFun.GetHttpTxt(url, function(issuccess, strRet)
        local isok = false
        if stringutil.IsNullOrEmpty(issuccess) or issuccess == "false" or stringutil.IsNullOrEmpty(strRet) then
            isok = false
        else
            if string.find(strRet, "error") or string.find(strRet, "Error") or string.find(strRet, "Exception") then
                isok = false
            else
                isok = true
            end
        end

        if not isok then
            if errorCallback then
                errorCallback(strRet)
            else
                UnityLogError(strRet)
            end
        elseif sucessCallback then
            sucessCallback(strRet)
        end
    end)
end


-- 设置版本更新信息
function GameManager.check_apk_update(data)
    --apk强更检测
    -- if not ModuleCache.CustomerUtil.VersionCompare(GameManager.appVersion, data.version) then

    -- end
end

---获取魔窗数据
---@param text table
function GameManager.get_mw_data()
    local text = ModuleCache.GameSDKCallback.instance.mwEnterRoomID
    if (not text or text == "0") then
        return GameManager.get_mw_data_by_Clipboard()
    end
    local mwData
    -- 或报这种错误 Expected value but found unexpected end of string at character 70 stack traceback:
    ModuleCache.try {
        function()
            if string.lower(string.sub(text, 1, 1) ) == "{" then
                mwData = Util.json_decode_to_table(text)
                if mwData.appGameName then
                    local strs = string.split(mwData.appGameName, "_")
                    mwData.appName = strs[1]
                    mwData.gameName = strs[2]
                end
            else
                mwData = {}
                mwData.roomId = tonumber(text)
            end
        end,
        ModuleCache.catch {
            function(errors)
                if(errors)then
                    coroutine.start(function ()
                        --print('catch errors:' .. errors)
                        --coroutine.wait(0)
                        --assert(not errors, 'catch errors:' .. errors)
                    end)
                end
            end
        }
    }


    if not mwData then
        return
    end


    if string.find(text, "GPS检测") then
        mwData.NeedOpenGPS = true
    end

    if string.find(text, "相同IP检测") then
        mwData.CheckIPAddress = true
    end

    print_table(mwData, "get_mw_data")
    return mwData
end

-- 通过剪切版转换数据
function GameManager.get_mw_data_by_Clipboard()
    local text = ModuleCache.GameSDKInterface:GetTextFromClipboard()
    if (not text or text == "") then
        return nil
    end

    local needProcess = false
    if string.find(text, ModuleCache.ShareManager().get_table_share_text_app_name()) then
        needProcess = true
    end

    if not needProcess and ModuleCache.GameParameters.ShareProductName and string.find(text, ModuleCache.GameParameters.ShareProductName) then
        needProcess = true
    end

    if needProcess then
        text = string.split(text, "#")
        if #text == 3 then
            local mwData = {}
            local tmpContent = string.split(ModuleCache.GameUtil.decodeBase64(text[2]), "_")
            mwData.appName = tmpContent[1]
            mwData.gameName = tmpContent[2]

            if string.find(text[1], "GPS检测") then
                mwData.NeedOpenGPS = true
            end

            if string.find(text[1], "相同IP检测") then
                mwData.CheckIPAddress = true
            end

            mwData.roomId = tonumber(string.match(text[1], '%d%d%d%d%d%d'))
            print_table(mwData, "get_mw_data_by_Clipboard")
            return mwData
        end
    end
end



function GameManager.close_print()
    GameManager.print_toggle_data.print = print
    GameManager.print_toggle_data.print_table = print_table
    GameManager.print_toggle_data.print_debug = print_debug
    GameManager.print_toggle_data.print_traceback = print_traceback
    GameManager.print_toggle_data.print_pbc_table = print_pbc_table
    print = function( ... )
    end
    print_table = function( ... )
    end
    print_debug = function( ... )
    end
    print_traceback = function( ... )
    end
    print_pbc_table = function( ... )
    end
end

function GameManager.open_print()
    if not GameManager.print_toggle_data.print then
        return
    end
    ModuleCache.GameConfigProject.netTransferDataShow = true
    print = GameManager.print_toggle_data.print
    print_table = GameManager.print_toggle_data.print_table
    print_debug = GameManager.print_toggle_data.print_debug
    print_traceback = GameManager.print_toggle_data.print_traceback
    print_pbc_table = GameManager.print_toggle_data.print_pbc_table
end


function GameManager.player_switch_majiang3D()
    local GameID = AppData.get_app_and_game_name()
    local Is3D = Config.get_mj3dSetting(GameID).Is3D
    if 1 == Is3D then
        return true
    end
    return false
end


function GameManager.change_portrait_orientation()
    GameManager.change_orientation(UnityEngine.ScreenOrientation.Portrait)
end

function GameManager.force_change_orientation_Landscape(isLandscapeRight)
    local orientation = UnityEngine.ScreenOrientation.LandscapeLeft
    if(isLandscapeRight)then
        orientation = UnityEngine.ScreenOrientation.LandscapeRight
    end
    UnityEngine.Screen.orientation = orientation
end

function GameManager.isLandscapeOrientation()
    return UnityEngine.Screen.orientation == UnityEngine.ScreenOrientation.LandscapeRight or UnityEngine.Screen.orientation == UnityEngine.ScreenOrientation.LandscapeLeft
end

function GameManager.change_orientation(portrait)
    if portrait == UnityEngine.ScreenOrientation.Portrait then
        if(UnityEngine.Screen.orientation == UnityEngine.ScreenOrientation.LandscapeRight or UnityEngine.Screen.orientation == UnityEngine.ScreenOrientation.LandscapeLeft)then
            GameManager._screenOrientation = UnityEngine.Screen.orientation
        end
    end
    if portrait then
        --UnityEngine.Screen.orientation = UnityEngine.ScreenOrientation.LandscapeRight
        --UnityEngine.Screen.orientation = UnityEngine.ScreenOrientation.LandscapeLeft
        UnityEngine.Screen.orientation = UnityEngine.ScreenOrientation.Portrait
    end
end

function GameManager.resume_orientation()
    if GameManager._screenOrientation then
        UnityEngine.Screen.orientation = GameManager._screenOrientation
        UnityEngine.Screen.autorotateToLandscapeLeft = true
        UnityEngine.Screen.autorotateToLandscapeRight = true
        UnityEngine.Screen.autorotateToPortrait = false
        UnityEngine.Screen.autorotateToPortraitUpsideDown = false
        UnityEngine.Screen.orientation = UnityEngine.ScreenOrientation.AutoRotation
    end
end


-- 设置帧率
function GameManager.set_application_target_frame_rate(target)
    UnityEngine.Application.targetFrameRate = target
end

--更新Android版本
function GameManager.update_apk(data, updateFailureCallback)
    if(data)then
        local saveDirPath = UnityEngine.Application.persistentDataPath .. "/apk"
        local intentData = {
            appData = {
                saveFilePath =  saveDirPath .. "/" .. AppData.App_Name .. "-" .. data.serverAppVersion .. ".apk",
                url = data.url,
                fileSize = 1024 * 1024 * 20,
            },
            updateFailureCallback = updateFailureCallback,
            display = not data.hideUpdateView,
        }
        ModuleCache.ModuleManager.show_module("public", "update", intentData)
    end
end

GameManager.init()
return GameManager