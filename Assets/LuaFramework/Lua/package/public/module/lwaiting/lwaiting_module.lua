local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class Lwaiting:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local Lwaiting = require('lib.middleclass')('Lwaiting', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function Lwaiting:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'lwaiting_view', nil, ...)


end

function Lwaiting:on_show(data)
    if self.co ~= nil then
        self:stop_lua_coroutine(self.co)
    end
   if data ~= nil and data.time ~= nil then
       self.co = self:start_lua_coroutine(function()
           coroutine.wait(data.time)
           self:hide()
       end)
   end
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function Lwaiting:on_module_inited()


end

-- 绑定module层的交互事件
function Lwaiting:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function Lwaiting:on_model_event_bind()

end

function Lwaiting:on_hide(  )
    if self.co ~= nil then
        self:stop_lua_coroutine(self.co)
    end
end


function Lwaiting:on_click(obj, arg)
    
end



return Lwaiting
