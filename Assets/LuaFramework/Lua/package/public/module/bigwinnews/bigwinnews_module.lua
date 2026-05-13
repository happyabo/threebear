local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local BigWinNewsModule = class("BigWinNewsModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function BigWinNewsModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "bigwinnews_view", "bigwinnews_model", ...)
    BigWinNewsModule.noticeList= {}
end



-- 模块初始化完成回调，包含了view，Model初始化完成
function BigWinNewsModule:on_module_inited()

end

-- 绑定module层的交互事件
function BigWinNewsModule:on_module_event_bind()
    PB_Message_Manager.BroadcastS2C = function ( data )
        local str = data.msg
        HallBroadcastQueues:enqueue(str)
    end

end

-- 绑定Model层事件，模块内交互
function BigWinNewsModule:on_model_event_bind()
    
end


function BigWinNewsModule:on_show()

    FixedUpdateBeat:Add(self.FixedUpdateBeat, self)
end

function BigWinNewsModule:on_hide()
    FixedUpdateBeat:Remove(self.FixedUpdateBeat, self)
end

function BigWinNewsModule:on_destroy()
    FixedUpdateBeat:Remove(self.FixedUpdateBeat, self)
end

function BigWinNewsModule:FixedUpdateBeat()
    self.view.tipflow:FixedUpdate()
    if HallBroadcastQueues:getSize() > 0 and not self.view.tipflow:IsFlowing()  then
        self.view.tipflow:StartFlow()
    end
end


function BigWinNewsModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

end




return BigWinNewsModule
