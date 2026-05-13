






local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local DissolverRoomModule = class("BullFight.DissolverRoomModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local UnityEngine = UnityEngine



function DissolverRoomModule:initialize(...)
	ModuleBase.initialize(self, "dissolveroom_view", nil, ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function DissolverRoomModule:on_module_inited()		
	
end



-- 绑定module层的交互事件
function DissolverRoomModule:on_module_event_bind()
	
end

-- 绑定loginModel层事件，模块内交互
function DissolverRoomModule:on_model_event_bind()

end

function DissolverRoomModule:on_show(data)
	self.view:refresh_view(data)
	--UpdateBeat:Add(self.update_beat, self)
end


function DissolverRoomModule:on_click(obj, arg)	

	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	if obj == self.view.closeButton then
		ModuleCache.ModuleManager.hide_module("public", "dissolveroom")
	end	
end


--function DissolverRoomModule:on_hide()
--	--UpdateBeat:Remove(self.update_beat, self)
--end
--
--function DissolverRoomModule:on_destroy()
--	--UpdateBeat:Remove(self.update_beat, self)
--end


return DissolverRoomModule



