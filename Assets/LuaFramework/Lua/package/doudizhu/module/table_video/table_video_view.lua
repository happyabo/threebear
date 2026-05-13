





local class = require("lib.middleclass")
local View = require('package.doudizhu.module.doudizhu_table.doudizhu_base_table_view')
local DouDiZhuTableVideoView = class('DouDiZhuTableVideoView', View)

function DouDiZhuTableVideoView:initialize(...)
    View.initialize(self, 'doudizhu/module/table/doudizhu_table_video.prefab', 'DouDiZhu_Table_Video', 1)
    ModuleCache.ComponentUtil.SafeSetActive(self.buttonMic.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.buttonSetting.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.buttonChat.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.buttonLocation.gameObject, false)
	ModuleCache.ComponentUtil.SafeSetActive(self.textPingValue.transform.parent.gameObject, false)
	
	local size = ViewBaseData.GameScreenAdaptParam
	local Manager = require("manager.function_manager")
	self:fixed_tran_size(Manager.FindObject(self.root, "Center"), size)
	self:fixed_tran_size(Manager.FindObject(self.root, "Buttons"), size)
	self:fixed_tran_size(Manager.FindObject(self.root, "Top"), size)
	self:fixed_tran_size(Manager.FindObject(self.root, "PublicButtons"), size)
	self:fixed_tran_size(Manager.FindObject(self.root, "DispatchCardsEffect"), size)
	self:fixed_tran_size(Manager.FindObject(self.root, "Seats"), size)
	self:fixed_tran_size(Manager.FindObject(self.root, "Center"), size)
end

return  DouDiZhuTableVideoView