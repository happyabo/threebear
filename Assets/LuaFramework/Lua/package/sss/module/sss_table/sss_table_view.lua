local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local SSSTableView = class("SSSTableView", View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "sssbase/module/table/sssbase_tablecard.atlas"

local sssTableAtlasPath = "sssbase/module/table/sssbase_table.atlas"


local SSS_Static_Data = require("package.sssbase.model.sss_static_data")
local AnimationController = require("package.public.model.TheAnimationController")
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
local publicAtlasPath = "public/module/public/public_public.atlas"

local GameSDKInterface = ModuleCache.GameSDKInterface
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local json = require("cjson")

local string = string

function SSSTableView:initialize(...)
    View.initialize(self, "sss/module/table/sss_table.prefab", "SSS_Table", 1)
    
end


return SSSTableView
