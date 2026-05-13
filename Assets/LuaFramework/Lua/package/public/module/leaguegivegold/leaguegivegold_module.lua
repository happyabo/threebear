local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local leaguegivegold_module = class('leaguegivegold_module', ModuleBase)
local stringutil = require("util.string_util")


function leaguegivegold_module:initialize(...)
	ModuleBase.initialize(self, "leaguegivegold_view", "leaguegivegold_model", ...)
end

function leaguegivegold_module:on_show(data)
    self.wnddata=data   
    
    
    self.bagGold = data.bagGold - BasicSettings.sendgold_restgold

    self.view.havemoney.text=""..data.bagGold
    self.view.bankmoney.text=""..data.bankGold

	if self.bagGold <= 0 then
		self.bagGold = 1
    end
    self.view.sendgold.text="0"
	ModuleCache.ComponentUtil.SafeSetActive(self.view.CachedComponents["zsbg"], false)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function leaguegivegold_module:on_module_inited()
	self.view.Slider.onValueChanged:AddListener(
        function(value)
            self:OnSliderChange(value)
        end
    )
    self.view.sendgold.onValueChanged:AddListener(
        function(str)
            self:OnInputFieldChange(str)
        end
    )
end


function leaguegivegold_module:on_model_event_bind()

	
end

function leaguegivegold_module:on_module_event_bind()

end



function leaguegivegold_module:on_click(obj, arg)	
	-- print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.zsBtn.gameObject then
    	-- local sendgoldtxt = self.view.CachedComponents["sendgold"].text
        -- local data = {}
        -- data.sendgold = stringutil.tonumberorzero(self.view.CachedComponents["sendgold"])
        -- data.sendid = self.view.CachedComponents["senduserid"].text
        self:ShowTips()
    elseif obj == self.view.sureBtn.gameObject then
    	self:ZSRequest()
    elseif obj == self.view.back.gameObject then
    	ModuleCache.ModuleManager.hide_module("public", "leaguegivegold")
    end
end

function leaguegivegold_module:ZSRequest()

	local authParams = string.format(
					"gold=%s&tid=%s&passwd=%s&apptype=%s", 
					self.view.sendgold.text,
					self.view.senduserid.text,
					self.view.passwd.text,
					Const.AppType
			)
    self.view.passwd.text = ""
    local sendgold = tonumber(self.view.sendgold.text)
	Util.PostRestResult(
        "usersendgold",authParams,3000,
        function(ret)
            --HelpFun.LogMain("赠送返回信息" .. ret)
            local retInfo = ModuleCache.Json.decode(ret)
            if retInfo.error_info == nil then
            	ModuleCache.ComponentUtil.SafeSetActive(self.view.CachedComponents["zsbg"], false)
                self.view.senduserid.text = ""
                self.view.passwd.text = ""
                self.view.sendgold.text = "0"
                self.view.Slider.value = 0
                self.bagGold = self.bagGold - sendgold
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("赠送成功")
                --刷新列表
                self:dispatch_package_event("Event_FreshZSList", "")
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(retInfo.error_info.message, nil, nil, nil, "确 定")
                
                if tonumber(retInfo.error_info.code) == 1101 then
                    ModuleCache.ComponentUtil.SafeSetActive(self.view.CachedComponents["zsbg"], false)
                end
            end
        end
    )
end

function leaguegivegold_module:ShowTips()
	if self.view.senduserid.text == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请先填写赠送玩家ID")
		return
	end

	local sendgold = stringutil.tonumberorzero(self.view.sendgold.text)
	if sendgold < BasicSettings.sendgold_mingold then
		ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("赠送金额必须大于"..BasicSettings.sendgold_mingold)
		return
	end

	ModuleCache.ComponentUtil.SafeSetActive(self.view.CachedComponents["zsbg"], true)

    self.view.sendtips.text = "确定赠送给ID"..self.view.senduserid.text.."的玩家吗？"

end

function leaguegivegold_module:OnSliderChange(value)
    local showValue = nil

    -- --HelpFun.LogMain("value="..tostring(value)..",self.bagGold="..tostring(self.bagGold))

    showValue = value * self.bagGold

    showValue = math.floor(showValue)

    self.view.sendgold.onValueChanged:RemoveAllListeners()
    self.view.sendgold.text = tostring(showValue)

    local yunum=self.wnddata.bagGold-showValue
    yunum=yunum-yunum%0.01
    self.view.havemoney.text=tostring(yunum)
    self.view.sendgold.onValueChanged:AddListener(
        function(str)
            self:OnInputFieldChange(str)
        end
    )
    
end

function leaguegivegold_module:OnInputFieldChange(str)
    local number = tonumber(str)
    
    local currentValue = nil
    local p = nil
    if number == nil then
    	number = 0
    end
    if number > self.bagGold then
        currentValue =math.floor(self.bagGold)
        self.view.sendgold.text = tostring(currentValue)
        return
    else
        currentValue = number
    end
    p = currentValue / self.bagGold

    local yunum=self.wnddata.bagGold-currentValue
    yunum=yunum-yunum%0.01

    self.view.havemoney.text=tostring(yunum)
    self.view.Slider.onValueChanged:RemoveAllListeners()
    self.view.Slider.value = p
    self.view.Slider.onValueChanged:AddListener(
        function(value)
            self:OnSliderChange(value)
        end
    )
end


return leaguegivegold_module 