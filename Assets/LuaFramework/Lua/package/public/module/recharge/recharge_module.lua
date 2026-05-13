local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class RechargeModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local RechargeModule = require('lib.middleclass')('BullFight.RechargeModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function RechargeModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'recharge_view', 'recharge_model', ...)


end

function RechargeModule:on_show()
    self.view:InitUI(self.modelData.userInfo)

    if self.modelData.soundFlag.IsPlayCZ == false then
        ModuleCache.SoundManager.play_sound("public", "public/sound/chongzhi_enter.bytes", "chongzhi_enter")
        self.modelData.soundFlag.IsPlayCZ = true
    end

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function RechargeModule:on_module_inited()

    self.view.alipayToggle.onValueChanged:AddListener(
        function(state)
            if state then
                self.view.currentMode = 1
                self.view:OnModeChange()
            end
    end)

    self.view.bankToggle.onValueChanged:AddListener(
        function(state)
            if state then
                self.view.currentMode = 2
                self.view:OnModeChange()
            end
    end)

    self.view.VIPToggle.onValueChanged:AddListener(
        function(state)
            if state then
                self.view.currentMode = 3
                self.view:OnModeChange()
            end
    end)

    self.view.WXToggle.onValueChanged:AddListener(
        function(state)
            if state then
                self.view.currentMode = 4
                self.view:OnModeChange()
            end
    end)

    self.view.keFuToggle.onValueChanged:AddListener(
        function(state)
            if state then
                self.view.currentMode = 5
                self.view:OnModeChange()
            end
    end)
      

end

-- 绑定module层的交互事件
function RechargeModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function RechargeModule:on_model_event_bind()

end


function RechargeModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton1 or obj == self.view.closeButton2 then --
        ModuleCache.ModuleManager.hide_module('public', 'recharge')
        self:dispatch_package_event("Event_HallState", "")
    elseif obj.transform.parent.gameObject == self.view.noralItemParent then
        local number = tonumber(obj.name)
        if number ~= nil then
            self:ClickNorBt_Event(number)
        end
    elseif obj.transform.parent.gameObject == self.view.VIPItemParent then
        local number = tonumber(obj.name)
        if number ~= nil then
            self:ClickVIPBt_Event(number)
        end
    elseif obj == self.view.submitButton then
        self:SubmitBt_Event()
    elseif obj == self.view.ProxyInfoCloseButton1 or obj == self.view.ProxyInfoCloseButton2 then
        self.view:HideProxyPanel()
    end
end


function RechargeModule:ClickNorBt_Event(pos )
   self:RequestCharge(self.view.noralInfoList[pos])

end

function RechargeModule:ClickVIPBt_Event(pos)
   self.view:ShowProxyPanel(self.view.VIPInfoList[pos])
end

function RechargeModule:SubmitBt_Event( )
    local numuber = tonumber(self.view.moneyInputField.text)
    if numuber ~= nil and numuber > 0 then
        self:RequestCharge(self.view.moneyInputField.text, 0)
    end
end

function RechargeModule:RequestCharge(money, card)
    local url = BasicSettings.ybmod_pay_url .. string.format("?u=%s&v=%s&cn=%s&t=1", self.modelData.userInfo.name, money, "")
    --HelpFun.LogMain(url)
end

return RechargeModule
