local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueBankRePassdModule = class("LeagueBankRePassdModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")


function LeagueBankRePassdModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguebankrepassd_view", "leaguebankrepassd_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueBankRePassdModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueBankRePassdModule:on_module_event_bind()
    -- PB_Message_Manager.IdWithStrS2C = function( data )
    --     self:LeagueSetS2C_Response(data)
    -- end
    

end

-- 绑定Model层事件，模块内交互
function LeagueBankRePassdModule:on_model_event_bind()
    
end


function LeagueBankRePassdModule:on_show()
    self.view.phoneInputField.text = self.modelData.userInfo.mobile
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end


function LeagueBankRePassdModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            self.view:Clear()
            ModuleCache.ModuleManager.hide_module("public", "leaguebankrepassd")
          end,self.view.bgobj)
    elseif obj == self.view.getCodeButton.gameObject then --
        self:GetCode()
    elseif obj == self.view.confirmButon then
        self:SendPassd()
    end
end

function LeagueBankRePassdModule:GetCode()

    if self.view.phoneInputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入手机号")
        return
    end

    self.view:ShowCodeCDTime()

    local authParams = string.format("mobile=%s&action=bankreset", self.view.phoneInputField.text)
    Util.PostRestResult("getsmscode", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("验证码 " .. ret)
        if msg.error_info == nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.message)
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('网络异常，请1分钟后重试')
            -- ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.error_info.message)
            -- self.view:ResetTime()
        end

    end, nil, -1)

end



function LeagueBankRePassdModule:SendPassd()

    local phone =  self.view.phoneInputField.text
    local code = self.view.codeInputField.text
    local newpwd = self.view.pass1InputField.text
    local newpwd2 = self.view.pass2InputField.text

    if phone == "" or code == "" or newpwd == "" or newpwd2 == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入完整的信息")
        return
    end

    if newpwd ~= newpwd2 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("两次输入的密码不一致")
        return
    end

    if #newpwd < 5 or #newpwd > 12 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("密码长度不符合规范")
        return
    end
    
    if newpwd ~= "" or newpwd2 ~= "" then
        local authParams = string.format("newpwd=%s&newpwd2=%s&validcode=%s", newpwd, newpwd2,code)
        Util.PostRestResult("resetpasswords", authParams, 3000, function(ret)
            local msg = ModuleCache.Json.decode(ret)
            --HelpFun.LogMain("bank忘记密码 " .. ret)
            if msg.error_info == nil then
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.message)
                DOTweenTool.UICloseShake(self.view.root.transform,function()
                    self.view:Clear()
                    ModuleCache.ModuleManager.hide_module("public", "leaguebankrepassd")
                  end,self.view.bgobj)
            else
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.error_info.message)  
            end

        end)
    else
        self.view:Clear()
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请将信息填写完整!")
    end
end



return LeagueBankRePassdModule
