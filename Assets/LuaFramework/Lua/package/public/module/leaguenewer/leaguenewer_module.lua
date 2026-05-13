local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueNewerModule = class("LeagueNewerModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun


function LeagueNewerModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguenewer_view", "leaguenewer_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueNewerModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueNewerModule:on_module_event_bind()

end

-- 绑定Model层事件，模块内交互
function LeagueNewerModule:on_model_event_bind()
    
end


function LeagueNewerModule:on_show()

end


function LeagueNewerModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        ModuleCache.ModuleManager.hide_module("public", "leaguenewer")
    end
end

return LeagueNewerModule
