local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class AccountUpModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local AccountUpModule = require('lib.middleclass')('BullFight.AccountUpModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager


function AccountUpModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'accountup_view', 'accountup_model', ...)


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
function AccountUpModule:on_show(state)
    self.state = state

    print("state="..tostring(state))
    if state == 2 then
        if self.modelData.userInfo ~= nil and 
            self.modelData.userInfo.mobile ~= nil and 
            self.modelData.userInfo.mobile ~= "" then
                print("self.modelData.userInfo.mobile="..self.modelData.userInfo.mobile)
                self.view.phoneInputField.text = self.modelData.userInfo.mobile
                self.view.phoneInputField.interactable = false
        end
    end

    self.view:on_view_init(state)
end


function AccountUpModule:GetCode()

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

    local authParams = string.format("mobile=%s&action=FUI", phone)
    Util.PostRestResult("getsmscode", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("验证码 " .. ret)
        if msg.error_info == nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.message)
            --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('网络异常，请1分钟后重试')
            --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            -- self.view:ResetTime()
        end

    end, nil, -1)

end



function AccountUpModule:LoginAfter(msg)
 

    if msg.error_info == nil then
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME, msg.username)
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_NICKNAME, msg.nickname)
        ModuleCache.PlayerPrefsManager.SetInt(ModuleCache.AppData.PLAYER_PREFS_KEY_SEX, msg.sex)
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_HEADIMGURL, msg.headimgurl)
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_OPENID, msg.openid)
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN, msg.access_token)
    
        Const.Username = msg.username;
        Const.Access_Token = msg.access_token;
    
        ModuleCache.ModuleManager.show_module_only('public', 'hall')
    else
        if msg.error_info.message ~= nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.error_info.message)
            --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.error_info.message, nil, nil, nil, "确 定")
        end     
    end

end


-- 模块初始化完成回调，包含了view，loginModel初始化完成
function AccountUpModule:on_module_inited()


end

-- 绑定module层的交互事件
function AccountUpModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function AccountUpModule:on_model_event_bind()

end


function AccountUpModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.getCodeButton.gameObject then --
        self:GetCode()
    elseif obj == self.view.closeButon.gameObject then --
        ModuleCache.ModuleManager.hide_module('public', 'accountup')
    elseif obj == self.view.confirmButon then
        self:ConfirmBt_Event()
    end
end

function AccountUpModule:ConfirmBt_Event()
    
    if self.view.phoneInputField.text == "" or
        self.view.codeInputField.text == "" or
        self.view.pass1InputField.text == "" or
        self.view.pass2InputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入完整的信息")
            --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请输入完整的信息", nil, nil, nil, "确 定")
        return
    end

    if self.view.pass1InputField.text ~= self.view.pass2InputField.text then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("两次输入的密码不一致")
        --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("两次输入的密码不一致", nil, nil, nil, "确 定")
        return
    end

    if #self.view.pass1InputField.text < 5 or #self.view.pass1InputField.text > 12 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("密码长度不符合规范")
        --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("密码长度不符合规范", nil, nil, nil, "确 定")
        return
    end

    if self.state == 1 then
        self:Phone_Register()
    elseif self.state == 2 then
        self:Phone_ChangePwd()
    end
    
end

--[[function AccountUpModule:RequestRealAccount()
 
    local authParams = string.format("mobile=%s&validcode=%s&pwd1=%s&pwd2=%s", self.view.phoneInputField.text, 
    self.view.codeInputField.text, self.view.pass1InputField.text, self.view.pass2InputField.text)


    if self.state == 1 then
        Util.PostRestResult("user.reg", authParams, 3000, function(ret)
            local msg = ModuleCache.Json.decode(ret)
            --HelpFun.LogMain("注册 " .. ret)
    
            if msg.error_info == nil then
    
                ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME, msg.username)
                ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_NICKNAME, msg.nickname)
                ModuleCache.PlayerPrefsManager.SetInt(ModuleCache.AppData.PLAYER_PREFS_KEY_SEX, msg.sex)
                ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_HEADIMGURL, msg.headimgurl)
                ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_OPENID, msg.openid)
                ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN, msg.access_token)
            
                Const.Username = msg.username;
                Const.Access_Token = msg.access_token;
            
                ModuleCache.ModuleManager.show_module_only('public', 'hall')
            else
                if msg.error_info.message ~= nil then
                    ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.error_info.message, nil, nil, nil, "确 定")
                end
            end
            
        end)
    elseif self.state == 2 then
        Util.PutRestResult("user.reg", authParams, function(ret)
            local msg = ModuleCache.Json.decode(ret)
            --HelpFun.LogMain("修改密码 " .. ret)
    
            if msg.error_info == nil then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.message, nil, nil, nil, "确 定")
                ModuleCache.ModuleManager.hide_module('public', 'accountup')
            else
               ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.error_info.message, nil, nil, nil, "确 定")
              
            end
            
        end)
    elseif self.state == 3 then
        Util.PostRestResult("user.mobilebind", authParams, 3000, function(ret)
            local msg = ModuleCache.Json.decode(ret)
            --HelpFun.LogMain("绑定 " .. ret)
    
            if msg.error_info == nil then
    
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.message, nil, nil, nil, "确 定")
                ModuleCache.ModuleManager.hide_module('public', 'accountup')
                self:dispatch_package_event("Event_UpdatePlayer", "")

            else
                if msg.error_info.message ~= nil then
                    ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.error_info.message, nil, nil, nil, "确 定")
                end
            end
            
        end)
    end

end--]]


function AccountUpModule:Phone_Register()
 
    local authParams = string.format("mobile=%s&validcode=%s&pwd1=%s&pwd2=%s&ip=%s&vid=%s&referrerrecommendcode=%s&apptype=%s", self.view.phoneInputField.text, 
    self.view.codeInputField.text, self.view.pass1InputField.text, self.view.pass2InputField.text, Const.ClientIp, 
    Const.IdentifierForVendor,  "",  AppData.Const_App_Type)
    Util.PostRestResult("registerbymobile", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("注册 " .. ret)

        if msg.error_info == nil then

            ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME, msg.username)
            ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_NICKNAME, msg.nickname)
            ModuleCache.PlayerPrefsManager.SetInt(ModuleCache.AppData.PLAYER_PREFS_KEY_SEX, msg.sex)
            ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_HEADIMGURL, msg.headimgurl)
            ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_OPENID, msg.openid)
            ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN, msg.access_token)
        
            Const.Username = msg.username;
            Const.Access_Token = msg.access_token;
            PlayerPrefsManager.SetInt("isShowGuest",1)
            ModuleCache.ModuleManager.show_module_only('public', 'hall')
        else
            if msg.error_info.message ~= nil then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.error_info.message, nil, nil, nil, "确 定")
            end
          
        end
        
    end)

end

function AccountUpModule:Phone_ChangePwd()
 
    local authParams = string.format("mobile=%s&validcode=%s&pwd1=%s&pwd2=%s", self.view.phoneInputField.text, 
    self.view.codeInputField.text, self.view.pass1InputField.text, self.view.pass2InputField.text)
    Util.PutRestResult("user.associatemobile", authParams, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("修改密码 " .. ret)

        if msg.error_info == nil then

            if self.state == 2 then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.message, nil, nil, nil, "确 定")
            else
                self:dispatch_package_event("Event_UpdatePlayer", "")
            end
            
            ModuleCache.ModuleManager.hide_module('public', 'accountup')
        else
           ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( msg.error_info.message, nil, nil, nil, "确 定")
          
        end
        
    end, nil, -1)

end



return AccountUpModule
