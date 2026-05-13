local require= require
local LuaBridge = LuaBridge
local UnityEngine = UnityEngine

--调试日志
 if UnityEngine.Application.isEditor and luaIdeDebugTag == nil then
    luaIdeDebugTag = true
     local breakSocketHandle,debugXpCall = require("LuaDebugjit")("localhost", 7003)
     local timer = Timer.New(function()
         breakSocketHandle() end, 1, -1, false)
     timer:Start();
 end

-- -- LuaPerfect调试代码
-- local _, LuaDebuggee = pcall(require, 'LuaDebuggee')
-- if LuaDebuggee and LuaDebuggee.StartDebug then
-- 	if LuaDebuggee.StartDebug('127.0.0.1', 9826) then
-- 		print('LuaPerfect: Successfully connected to debugger!')
-- 	else
-- 		print('LuaPerfect: Failed to connect debugger!')
-- 	end
-- else
-- 	print('LuaPerfect: Check documents at: https://luaperfect.net')
-- end

require("util.log")
local GameConfigProject = LuaBridge.GameConfigProject.instance
local ComponentUtil = LuaBridge.ComponentUtil
local GameObject = UnityEngine.GameObject
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
AssetBundleManager:Initialize()

--游戏入口
local gameRoot = GameObject.Find("GameRoot")
if not gameRoot then
    local asset = AssetBundleManager:LoadAssetBundle("public/ui/init/gameroot.bytes"):GetAsset("GameRoot", false)
    gameRoot = ComponentUtil.InstantiateLocal(asset)
    gameRoot.name = "GameRoot"
end

-- 需要严格控制加载顺序
require("core.unity3d")
require("core.net.event_system")
require("core.net.pb_event_system")
require("core.structure")
require("core.application_event")
require("core.ui_event_handle")
require("const.app_data")
require("const.game_data")
require("const.module_cache")

local objLog = UnityEngine.GameObject.Find("Log")
if objLog ~= nil then
    local objReport = objLog.transform:Find("Reporter")
    if objReport ~= nil then
        if AppData.OpenReport then
            objReport.gameObject:SetActive(true)
        else
            UnityEngine.GameObject.DestroyImmediate(objLog)
        end        
    end
end


local ModuleCache = ModuleCache
ModuleCache.load_init_module()
ModuleCache.load_net_module()
ModuleCache.ModuleManager.init(ModuleCache)
ModuleCache.GameManager.gameRoot = gameRoot
local ComponentTypeName = ComponentTypeName
ModuleCache.AppData.init()
ModuleCache.ComponentCache.init()
ModuleCache.LogManager.OpenSaveLog()
ModuleCache.LogManager.SetLogShow(ModuleCache.AppData.ShowLog)

--屏幕自适应(包括全面屏)
local canvasScaler = ModuleCache.ComponentManager.GetComponentWithPath(gameRoot, "Game/UIRoot/UIWindowParent/Canvas/CanvasScaler", ComponentTypeName.RectTransform)
ModuleCache.GameManager.canvasScalerSize = canvasScaler.sizeDelta
if UnityEngine.Screen.width * 1.0 / UnityEngine.Screen.height > 1.8 then
    local canvas = ModuleCache.ComponentManager.GetComponentWithPath(gameRoot, "Game/UIRoot/UIWindowParent/Canvas", ComponentTypeName.RectTransform)
    local camera = ModuleCache.ComponentManager.GetComponentWithPath(gameRoot, "Game/UIRoot/UICamera", ComponentTypeName.Camera)
    if ModuleCache.AppData.isFullScreen then
		local objiPhoneXBlcok = UnityEngine.GameObject.Find("GameRoot/Game/UIRoot/UIWindowParent/Canvas/iPhoneBlock")
		if objiPhoneXBlcok and ModuleCache.GameManager.isEditor then
			objiPhoneXBlcok:SetActive(true)
        end
		canvas.sizeDelta = canvasScaler.sizeDelta
    else
        canvas.sizeDelta = canvasScaler.sizeDelta
    end
    canvas.localScale = canvasScaler.localScale
end
canvasScaler.gameObject:SetActive(false)

ModuleCache.LogManager.register()

require("util.ScreenAdaptat")
ScreenAdaptat.Init()


local osprint = print
print = 
function ( ... ) 
    osprint(os.time(),...)
end

-- --非调试模式下关闭log
-- if not GameConfigProject.developmentMode then
--     GameConfigProject.netTransferDataShow = false
--     ModuleCache.GameManager.close_print()
--     if(ModuleCache.GameManager.isEditor)then
--         ModuleCache.GameManager.open_print()
--     end
--     ModuleCache.GameManager.print_toggle_data.print = print
--     print = function ( ... ) end
-- else
--     --require("mobdebug").start()
-- end

UnityEngine.Screen.sleepTimeout = -1
---------------------------------------------------------------------------------

local accountID = UnityEngine.PlayerPrefs.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCOUNT, "0")
if accountID ~= "0" then
    ModuleCache.GameSDKInterface:BuglySetUserId(accountID)
end

ModuleCache.ModuleManager.show_module("public", "splash")