
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local PDKTotalSummaryModule = class('PDKTotalSummaryModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local CardMessageManager = require("manager.cardmessage_manager")
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")

function PDKTotalSummaryModule:initialize(...)
	ModuleBase.initialize(self, "pdk_totalsummary_view", "pdk_totalsummary_model", ...)
end

function PDKTotalSummaryModule:on_show(data)
	----HelpFun.LogMain('--------------PDKTotalSummaryModule:on_show(data)------'..stringutil.table2string (data))
	self.view:refresh_view(data.myInfo ,data.roomInfo, data.totalSummary)
	self.data=data
	DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgMask)
end

function PDKTotalSummaryModule:on_model_event_bind()
		
end

function PDKTotalSummaryModule:on_module_event_bind()
	self:subscibe_package_event("Event_UpdateTotalSummaryCountDownTime", function(eventHead, eventData)--刷新时间
		self.view:ShowCountDownTime(eventData.cd)
	 end)
end

function PDKTotalSummaryModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	if obj == self.view.againButton.gameObject then
		ModuleCache.ModuleManager.hide_module("pdk", "pdk_totalsummary")
		if self.data.roomInfo.rdn~=self.data.roomInfo.rdl then
			self.data.OnClickNextBtn()
		end
	end
end






local isPress = false
local presstime = 0
local hideview = false
local pressObj = nil

function PDKTotalSummaryModule:on_press(obj, arg)
    pressObj = obj
end

function PDKTotalSummaryModule:on_press_up(obj, arg)
end

function PDKTotalSummaryModule:on_update(obj, arg)
    if UnityEngine.Input.GetMouseButtonDown(0) then
        isPress = true
        presstime = Time.realtimeSinceStartup
    elseif UnityEngine.Input.GetMouseButton(0) then
        if pressObj == self.view.backbtn and Time.realtimeSinceStartup - presstime > 0.5 and not hideview then
            self.view:HideWnd()
            hideview = true
        end
    elseif UnityEngine.Input.GetMouseButtonUp(0) then
        isPress = false
        if hideview then
            hideview = false
            self.view:ShowWnd()
        end
    end
end





function PDKTotalSummaryModule:on_hide()
	if self.data then
		if self.data.on_hidewnd then
			self.data.on_hidewnd()
		end

	end

end




return PDKTotalSummaryModule 