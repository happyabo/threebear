local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueBankCodeModule = class("LeagueBankCodeModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")


function LeagueBankCodeModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguebankcode_view", "leaguebankcode_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueBankCodeModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueBankCodeModule:on_module_event_bind()
    -- PB_Message_Manager.IdWithStrS2C = function( data )
    --     self:LeagueSetS2C_Response(data)
    -- end
    

end

-- 绑定Model层事件，模块内交互
function LeagueBankCodeModule:on_model_event_bind()
    
end


function LeagueBankCodeModule:on_show(data)
    self.index = data.index
    self.view:ButtnState(self.modelData.userInfo.mobile)
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end


function LeagueBankCodeModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        self.view:Clear()
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguebankcode")
          end,self.view.bgobj)
    elseif obj == self.view.sureButton then   
        self:SendPass()
    elseif obj == self.view.fcodeButton then
        ModuleCache.ModuleManager.show_module('public', 'leaguebankrepassd')
    end
end

function LeagueBankCodeModule:SendPass()
    local pass = self.view.passInput.text
    if #pass >=4 then
        local authParams = string.format("pwd=%s", pass)
        Util.PutRestResult("bank/verifypwd",authParams,function(ret)
                local msg = ModuleCache.Json.decode(ret)
                --HelpFun.LogMain("发送密码 " .. ret)
                if msg.error_info == nil then
                    local data = {}
                    data.index = self.index
                    data.pass = pass
                    ModuleCache.ModuleManager.show_module("public", "leaguesafebox", data)
                    self.view:Clear()
                    ModuleCache.ModuleManager.hide_module("public", "leaguebankcode")
                    
                else
                    self.view:Clear()
                    ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.error_info.message)
                end
        end)
    else
        self.view:Clear()
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("密码格式错误!")
    end
end



return LeagueBankCodeModule
