




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesRecordModule = class('RedEnvelopesRecordModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesRecordModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_record_view", "redenvelopes_record_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_record"
	
end

function RedEnvelopesRecordModule:on_show()
	self.page = 0
	self.msgList = {}
	self:GetRecordInfoREST()
end


function RedEnvelopesRecordModule:on_model_event_bind()
	self:InitGameDropdown()
	self:InitTimeDropdown()

end

function RedEnvelopesRecordModule:on_module_event_bind()

end

function RedEnvelopesRecordModule:GetRecordInfoREST()
    local urlParams = string.format("gametype=%s&time=%s&pageindex=%s&pagesize=%s", self:GetGameType(), self:GetTimeType(), self.page, 10)
    Util.GetRestResult("hb.record", "", urlParams, "", function(ret)
        local HBGetBoxRecode = ModuleCache.Json.decode(ret)
        if HBGetBoxRecode.error_info == nil then
			self.msgList[self.page] = HBGetBoxRecode
			self.view:ShowPageInfo(HBGetBoxRecode, self.page)
        end
		self.getMsging = false
    end)
end


function RedEnvelopesRecordModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon then
		self:Clear()
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_record")
	elseif obj == self.view.backButton then
		if self.page ~= 0 and self.getMsging == false then
			self.page = self.page - 1
			if self.msgList[self.page] ~= nil then
				self.view:ShowPageInfo(self.msgList[self.page], self.page)
			else
				self.getMsging = true
				self:GetRecordInfoREST()
			end
		end
	elseif obj == self.view.nextButton then
		if self.msgList[self.page].hnext ~= 0 and self.getMsging == false then
			self.page = self.page + 1
			if self.msgList[self.page] ~= nil then
				self.view:ShowPageInfo(self.msgList[self.page], self.page)
			else
				self.getMsging = true
				self:GetRecordInfoREST()
			end
		end
	end
	
end


function RedEnvelopesRecordModule:InitGameDropdown()
	self.view.gameTypeDropdown.options:Clear()
	local default = 0
    if self.modelData.gameList ~= nil then
        self.gameList = self.modelData.gameList.game
        for i = 1, #self.gameList do
            local optionData = UnityEngine.UI.Dropdown.OptionData(self.gameList[i].title)
			self.view.gameTypeDropdown.options:Add(optionData)
			if Const.gameType == self.gameList[i].gametype then
				default = i - 1
			end
        end
    end

     self.view.gameTypeDropdown.value = default
     self.view.gameTypeDropdown.captionText.text = self.gameList[default + 1].title
     self.currentGameTypeChoose = default
     self.view.gameTypeDropdown.onValueChanged:AddListener(function(index)
        self:OnGameTypeValueChange(index)
     end)

end

function RedEnvelopesRecordModule:OnGameTypeValueChange(index)
    if self.currentGameTypeChoose ~= index then
		self.currentGameTypeChoose = index
		self:Clear()
		self:GetRecordInfoREST()
    end
end


function RedEnvelopesRecordModule:InitTimeDropdown()
    self.view.timeDropdown.options:Clear()
    for i = 1, #RedEnvelopes_Static_Data.DataTimeType do
        local optionData = UnityEngine.UI.Dropdown.OptionData(RedEnvelopes_Static_Data.DataTimeType[i])
        self.view.timeDropdown.options:Add(optionData)
    end

     self.view.timeDropdown.value = 0
     self.view.timeDropdown.captionText.text = RedEnvelopes_Static_Data.DataTimeType[1]
     self.currentTimeChoose = 0
     self.view.timeDropdown.onValueChanged:AddListener(function(index)
        self:OnTimeTypeValueChange(index)
     end)

end

function RedEnvelopesRecordModule:OnTimeTypeValueChange(index)
    if self.currentTimeChoose ~= index then
		self.currentTimeChoose = index
		self:Clear()
		self:GetRecordInfoREST()
    end
end

function RedEnvelopesRecordModule:GetGameType( )
    return self.gameList[self.currentGameTypeChoose + 1].gametype
end

function RedEnvelopesRecordModule:GetTimeType( )
    return self.currentTimeChoose 
end


function RedEnvelopesRecordModule:Clear(  )
	self.page = 0
	self.msgList = {}
end

return RedEnvelopesRecordModule 