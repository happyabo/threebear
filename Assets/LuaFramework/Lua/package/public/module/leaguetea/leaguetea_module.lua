
local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local leaguetea_module = class("leaguetea_module", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")
local DOTweenTool = require("package.public.model.DOTweenTool")



function leaguetea_module:initialize(...)
	-- 开始初始化                view        loginModel           模块数据
	ModuleBase.initialize(self, "leaguetea_view", "leaguetea_model", ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function leaguetea_module:on_module_inited()

end

--data不为空表示大联盟加入私密房
function leaguetea_module:on_show( data)
	DOTweenTool.UIOpenShake(self.view.root.transform,function()
	end,self.view.bgobj)
	self.view:on_view_init(data)
	self.firstaction = true --
end

-- 绑定Model层事件，模块内交互
function leaguetea_module:on_model_event_bind()
	

end



function leaguetea_module:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	if 	obj ==self.view.closebtn then
		DOTweenTool.UICloseShake(self.view.root.transform,function()
			ModuleCache.ModuleManager.hide_module("public", "leaguetea")
		  end,self.view.bgobj)
	elseif obj == self.view.deletebtn then  --删除
		self.view:Delete()
	elseif obj == self.view.removebtn then  --重输
		self.view:Remove()
	elseif obj == self.view.confirmbtn then  --重输
		self.view:Confirm()
	elseif obj.transform.parent==self.view.keybtnparent then
		if self.firstaction then
			self.view:Remove()
		end
		self.view:ClickNumKeyBtn(obj)
	end
	self.firstaction = false
end


return leaguetea_module



