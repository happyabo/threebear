local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class QRCodeModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local QRCodeModule = require('lib.middleclass')('BullFight.QRCodeModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function QRCodeModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'qrcode_view', 'qrcode_model', ...)


end

function QRCodeModule:on_show()
    self:InitQrCode()

    if self.modelData.soundFlag.IsPlayDL == false then
        ModuleCache.SoundManager.play_sound("public", "public/sound/yuerubaiwan_enter.bytes", "yuerubaiwan_enter")
        self.modelData.soundFlag.IsPlayDL = true
    end

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function QRCodeModule:on_module_inited()


end

-- 绑定module层的交互事件
function QRCodeModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function QRCodeModule:on_model_event_bind()

end


function QRCodeModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj.name == "bg"  then --
        ModuleCache.ModuleManager.hide_module('public', 'qrcode')
        self:dispatch_package_event("Event_HallState", "")
    elseif obj.name == "Button_ht" then
        self:DaiLiBt_Event()
    elseif obj.name == "Button_tip" then
        ModuleCache.ModuleManager.show_module('public', 'proxytip')
    end
end


function QRCodeModule:DaiLiBt_Event(  )
    Util.GetRestResult("yb.proxyurl", nil, "", "", function(ret)
        local GetDynamicPassword = ModuleCache.Json.decode(ret)

        if GetDynamicPassword.error_info == nil then
            UnityEngine.Application.OpenURL(GetDynamicPassword.url)
        end
       
    end)
end

function QRCodeModule:InitQrCode( )

    if BasicSettings.ybmod_downloadurl ~= "" then
        local url = nil
        if self.modelData.userInfo.mobile == "" then
            local arr = string.split(BasicSettings.ybmod_downloadurl, '?')
            url = arr[1]
        else
            url = System.String.Format(BasicSettings.ybmod_downloadurl, 1,  self.modelData.userInfo.name)
        end
        local sprite = HelpFun.GetQRCodeForUrl(url, 256, 256)
        self.view.qrCodeImage.sprite = sprite
    end

   
end

return QRCodeModule
