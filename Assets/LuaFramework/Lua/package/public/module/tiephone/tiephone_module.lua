local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")

---@class TiePhoneModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local TiePhoneModule = require("lib.middleclass")("BullFight.TiePhoneModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager
local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")
function TiePhoneModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "tiephone_view", "tiephone_model", ...)

    --关闭多点触控
    UnityEngine.Input.multiTouchEnabled = false
end

--[[
    @desc: 
    author:{author}
    time:2020-03-13 20:54:54
    --@state: 1 注册 2修改 3绑定 
    @return:
]]
function TiePhoneModule:on_show(tag)
    self.tag = tag
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function TiePhoneModule:on_module_inited()
end

-- 绑定module层的交互事件
function TiePhoneModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function TiePhoneModule:on_model_event_bind()
end

function TiePhoneModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    local _cmd = obj.name
    print(_cmd)

    if obj == self.view.closeButon.gameObject then --
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "tiephone")
        end,self.view.bgobj)
        if self.tag == 1 then   --从创建联盟地方进来
            ModuleCache.ModuleManager.show_module("public", "createleague")
        end
    elseif obj == self.view.confirmButon then
        self:ConfirmBt_Event()
    elseif obj == self.view.getCodeButton.gameObject then --
        self:GetCode()
    end
end


function TiePhoneModule:ConfirmBt_Event()
    
    if self.view.phoneInputField.text == "" or
        self.view.codeInputField.text == "" or
        self.view.pass1InputField.text == "" or
        self.view.pass2InputField.text == "" then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~请输入完整的信息!")
            return
    end

    if self.view.pass1InputField.text ~= self.view.pass2InputField.text then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("两次输入的密码不一致!")
        return
    end

    if #self.view.pass1InputField.text < 5 or #self.view.pass1InputField.text > 12 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("密码长度不符合规范!")
        return
    end


    self:Phone_Binding()

    
end


function TiePhoneModule:Phone_Binding()
    local authParams =
        string.format("mobile=%s&validcode=%s&pwd1=%s&pwd2=%s", self.view.phoneInputField.text, self.view.codeInputField.text, self.view.pass1InputField.text, self.view.pass2InputField.text)
    Util.PostRestResult("user.associatemobile",authParams,3000,function(ret)
            local msg = ModuleCache.Json.decode(ret)
            --HelpFun.LogMain("绑定手机 " .. ret)

            if msg.error_info == nil then
                self.modelData.userInfo.mobile = self.view.phoneInputField.text
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.message)
                --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
                self:dispatch_package_event("Event_UpdatePlayer", "")
                PlayerPrefsManager.SetInt("isShowGuest",1)
                ModuleCache.ModuleManager.hide_module("public", "tiephone")
            else
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.error_info.message)
                --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            end
        end
    )
end

function TiePhoneModule:GetCode()

    local phone = self.view.phoneInputField.text 
    local isPhone = string.match(phone,"[1][3,4,5,6,7,8]%d%d%d%d%d%d%d%d%d") == phone
    if phone == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入手机号")
        return
    end
    
    if not isPhone then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入正确的手机号")
        return
    end

    self.view:ShowCodeCDTime()

    local authParams = string.format("mobile=%s&action=FUI", self.view.phoneInputField.text)
    Util.PostRestResult("getsmscode", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("验证码 " .. ret)
        if msg.error_info == nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.message)
            --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('网络异常，请1分钟后重试')
            -- ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.error_info.message)
            --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            -- self.view:ResetTime()
        end

    end, nil, -1)

end



return TiePhoneModule
