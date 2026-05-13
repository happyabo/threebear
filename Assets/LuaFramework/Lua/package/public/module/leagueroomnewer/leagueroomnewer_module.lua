local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueRoomNewerModule = class("LeagueRoomNewerModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun


function LeagueRoomNewerModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leagueroomnewer_view", "leagueroomnewer_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueRoomNewerModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueRoomNewerModule:on_module_event_bind()

end

-- 绑定Model层事件，模块内交互
function LeagueRoomNewerModule:on_model_event_bind()
    
end


function LeagueRoomNewerModule:on_show(callBack)
    self.callBack = callBack
end


function LeagueRoomNewerModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        if self.callBack then
            self.callBack()
        end
        ModuleCache.ModuleManager.hide_module("public", "leagueroomnewer")
    end
end

return LeagueRoomNewerModule
