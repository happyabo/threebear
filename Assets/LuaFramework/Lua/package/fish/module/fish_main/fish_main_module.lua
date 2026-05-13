local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local fish_main_module = class('fish_main_module', ModuleBase)

function fish_main_module:initialize(...)
    ModuleBase.initialize(self, "fish_main_view", "fish_main_model", ...)
end

function fish_main_module:on_show()
	ModuleCache.SoundManager.play_music("fish", "fish/sound/bgm.bytes", "bgm", true)
end

function fish_main_module:on_model_event_bind()

end

function fish_main_module:on_module_event_bind()

end

function fish_main_module:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound("fish", "fish/sound/btn.bytes", "btn")

    if obj == self.view.settingbtn then
        self.view:ShowSettingObj()
	elseif obj == self.view.settingclosebtn then
		self.view:HideSettingObj()
	elseif obj == self.view.rulebtn then
		self.view:ShowRuleObj()
	elseif obj == self.view.ruleclosebtn then
		self.view:HideRuleObj()
	elseif obj == self.view.startbtn then
		self.view:ToGameWnd()
	elseif obj == self.view.backbtn then
		self.view:ToLoginWnd()
	elseif obj.transform.parent.gameObject == self.view.ItemGridRect.gameObject then
		self.view:ClickItem(obj)
    end

end

return fish_main_module
