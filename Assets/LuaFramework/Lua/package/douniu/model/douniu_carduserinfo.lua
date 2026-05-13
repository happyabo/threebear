local stringutil = require('util.string_util')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
return function(go)
	local douniu_carduserinfo = {}
	douniu_carduserinfo.gameObject = go
	return douniu_carduserinfo
end