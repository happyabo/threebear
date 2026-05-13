local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class BaiRenNiuNiu_WinOrLoseModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local BaiRenNiuNiu_WinOrLoseModule = require('lib.middleclass')('BaiRenNiuNiu_WinOrLoseModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function BaiRenNiuNiu_WinOrLoseModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'bairenniuniu_winorlose_view', 'bairenniuniu_winorlose_model', ...)


end

function BaiRenNiuNiu_WinOrLoseModule:on_show(data)
    self.view:ShowPanel(data)
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function BaiRenNiuNiu_WinOrLoseModule:on_module_inited()


end

-- 绑定module层的交互事件
function BaiRenNiuNiu_WinOrLoseModule:on_module_event_bind()

    

end

-- 绑定loginModel层事件，模块内交互
function BaiRenNiuNiu_WinOrLoseModule:on_model_event_bind()

end


function BaiRenNiuNiu_WinOrLoseModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton then --
        ModuleCache.ModuleManager.hide_module("bairenniuniu", "bairenniuniu_winorlose")
    end
end


return BaiRenNiuNiu_WinOrLoseModule
