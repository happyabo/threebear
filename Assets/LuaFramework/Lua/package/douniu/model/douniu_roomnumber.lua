local stringutil = require('util.string_util')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local ViewUtil = ModuleCache.ViewUtil

return function( _obj )
	local douniu_roomnumber = {}
	douniu_roomnumber.gameObject = _obj
	douniu_roomnumber.txtNum = ""
	douniu_roomnumber.vScale = _obj.transform.localScale
	douniu_roomnumber.bInit = false
	douniu_roomnumber.bReadyInit = false
	_obj.transform.localScale = Vector3.New(0, 0, 0)

	
	return douniu_roomnumber
end