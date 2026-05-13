
local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local JoinRoomModule = class("BullFight.JoinRoomModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")
local DOTweenTool = require("package.public.model.DOTweenTool")



function JoinRoomModule:initialize(...)
	-- 开始初始化                view        loginModel           模块数据
	ModuleBase.initialize(self, "joinRoom_view", "joinRoom_model", ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function JoinRoomModule:on_module_inited()

end

--data不为空表示大联盟加入私密房
function JoinRoomModule:on_show( data)
	self.data = data
	self.view:RomoveRoomID()
	self.view:ShowRoomId()
	DOTweenTool.UIOpenShake(self.view.root.transform,function()
	end,self.view.bgobj)
end

-- 绑定Model层事件，模块内交互
function JoinRoomModule:on_model_event_bind()
	

end



function JoinRoomModule:on_click(obj, arg)	
	--print_debug(obj.name)
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	
	if 	obj.name =='ImageBack' then
		DOTweenTool.UICloseShake(self.view.root.transform,function()
			ModuleCache.ModuleManager.hide_module("public", "joinroom")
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
			if self.data then
				self:LeagueJoinRoom(roomID)
			else
				ModuleCache.FastJoinRoomManager.GetRoomInfoREST(roomID)
			end
			
		end
	end
end

--大联盟加入房间
function JoinRoomModule:LeagueJoinRoom(roomID )
	local opration = {}
	opration.type = 0
	opration.param = roomID
	PB_Message_Manager.LeagueTableJoinS2C_Request(self.data.leagueid, self.data.tableid, ModuleCache.Json.encode(opration))
end

return JoinRoomModule



