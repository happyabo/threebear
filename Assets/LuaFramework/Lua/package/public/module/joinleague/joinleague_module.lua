
local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local JoinLeagueModule = class("BullFight.JoinLeagueModule", ModuleBase)
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local DOTweenTool = require("package.public.model.DOTweenTool")

function JoinLeagueModule:initialize(...)
	-- 开始初始化                view        loginModel           模块数据
	ModuleBase.initialize(self, "joinleague_view", "joinleague_model", ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function JoinLeagueModule:on_module_inited()

end


function JoinLeagueModule:on_show( )
	self.view:RomoveRoomID()
	self.view:ShowRoomId()
	DOTweenTool.UIOpenShake(self.view.root.transform,function()
	end,self.view.bgobj)
end

-- 绑定Model层事件，模块内交互
function JoinLeagueModule:on_model_event_bind()
	

end

function JoinLeagueModule:on_click(obj, arg)	
	print_debug(obj.name)
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	
	if 	obj.name =='ImageBack' then
		DOTweenTool.UICloseShake(self.view.root.transform,function()
			ModuleCache.ModuleManager.hide_module("public", "joinleague")
		  end,self.view.bgobj)
	elseif obj.name == "delete" then  --删除
		self.view:DelRoomID()
		self.view:ShowRoomId()
	elseif obj.name == "remove" then  --重输
		self.view:RomoveRoomID()
		self.view:ShowRoomId()
	else   --数字
		local roomID = self.view:AddRoomID(obj.name)
		self.view:ShowRoomId()

		if roomID then
			PB_Message_Manager.JoinLeagueC2S_Request(tonumber(roomID))
		end
	end
end


return JoinLeagueModule



