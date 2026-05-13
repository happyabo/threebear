local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class AccountModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local AccountModule = require('lib.middleclass')('BullFight.AccountModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function AccountModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'account_view', 'account_model', ...)


end

function AccountModule:on_show()
   if self.modelData.userInfo == nil then
        self:CloseUI()
        return
   end

   self.view:on_view_init()
   self.view:ShowUserInfoPanel(self.modelData.userInfo)
   self.view:InitSound()
   self:GetBankInfo()

   if self.modelData.soundFlag.IsPlayBDSJ == false and self.modelData.userInfo.mobile == "" then
     ModuleCache.SoundManager.play_sound("public", "public/sound/bangdingsj.bytes", "bangdingsj")
     self.modelData.soundFlag.IsPlayBDSJ = true
   end

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function AccountModule:on_module_inited()


end

-- 绑定module层的交互事件
function AccountModule:on_module_event_bind()


end

-- 绑定loginModel层事件，模块内交互
function AccountModule:on_model_event_bind()

    self.view.playerInfoToggle.onValueChanged:AddListener(
        function(state)
            ModuleCache.ComponentUtil.SafeSetActive(self.view.playerInfoPart, state)
            ModuleCache.ComponentUtil.SafeSetActive(self.view.soundInfoPart, not state)
    end)

    self.view.musicSlider.onValueChanged:AddListener(
        function(v)
           self.view:SetMusicVolume()
    end)

    self.view.voiceSlider.onValueChanged:AddListener(
        function(v)
           self.view:SetSoundVolume()
    end)


end


function AccountModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton  then --
       self:CloseUI()
    elseif obj == self.view.changeNameButton then
        self.view:ShowChangeNamePanel(true)
    elseif obj == self.view.changeNameCloseButton then
        self.view:ShowChangeNamePanel(false)
    elseif obj == self.view.changeNameSureButton then
        self:SureChangeNameBt_Event(true)
    elseif obj == self.view.changeHeadButton or obj == self.view.headImge.gameObject then
        self.view:ShowChangeHeadPanel(true)
        self.view:InitShowAllHead(self.modelData.userInfo)
    elseif obj == self.view.changeHeadCloseButton then
        self.view:ShowChangeHeadPanel(false)
    elseif obj == self.view.changeHeadSureButton then
        self:SureChangeHeadBt_Event(false)
    elseif obj == self.view.buyGoldButton then
        self:dispatch_package_event("Event_HallEnterRecharge", "")
    elseif obj == self.view.goBoxButton then
        self:CloseUI()
        ModuleCache.ModuleManager.show_module('public', 'box')
    elseif obj == self.view.accountUpButton or obj == self.view.bindPhoneButton then
        self:CloseUI()
        ModuleCache.ModuleManager.show_module('public', 'accountup', 3)
    elseif obj == self.view.changeAccountButton then
       self:ChangeAccontBt_Event()
    end
    

end

function AccountModule:CloseUI(  )
    ModuleCache.ModuleManager.hide_module('public', 'account')
    self:dispatch_package_event("Event_HallState", "")
end


function AccountModule:GetBankInfo(  )
    Util.GetRestResult("bank", nil, "", "", function(ret)
        local bankInfo = ModuleCache.Json.decode(ret)
        if bankInfo.error_info == nil then
            self.view.boxText.text = bankInfo.bank 
        end
       
    end)
end

function AccountModule:SureChangeNameBt_Event(  )

    if self.view.changeNameInputField.text == "" then
        return
    end

    local urlParams = string.format("nickname=%s", self.view.changeNameInputField.text)
    Util.PutRestResult("alteruser", urlParams, function(ret)
        local result = ModuleCache.Json.decode(ret)
        if result.error_info == nil then
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(result.message, nil, nil, nil, "确 定")
            self.view.nameText.text = self.view.changeNameInputField.text
            self.view:ShowChangeNamePanel(false)
            self:dispatch_package_event("Event_UpdatePlayer", "")
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(result.error_info.message, nil, nil, nil, "确 定")
        end
    end)
end

function AccountModule:SureChangeHeadBt_Event(  )
    local index = self.view:GetCurrentToggle()
    local authParams = string.format("faceid=%s", index)
    Util.PostRestResult("user.face", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        if msg.error_info == nil then
            self:dispatch_package_event("Event_UpdatePlayer", "")
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
            HelpFun.DownLoadAndSetImage(self.view.headInfoList[tonumber(index)],  self.view.headImge)
            self.view:ShowChangeHeadPanel(false)
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
        end
    end)
  
end

function AccountModule:ChangeAccontBt_Event(  )

    if self.modelData.userInfo.mobile == "" then
        ModuleCache.ModuleManager.show_module('public', 'changeusertip')
    else
        self:CloseUI()
        ModuleCache.ModuleManager.show_module_only('public', 'login')
    end
end

return AccountModule
