local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')
local LoginModule = require('lib.middleclass')('BullFight.LoginModule', ModuleBase)
TableManager = require('package.public.table_manager')
TableManagerPoker = require('package.public.table_manager_poker')
TableUtil = require('package.public.table_util')
MatchingManager = require('package.public.matching_manager')
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local CardMessageManager = require("manager.cardmessage_manager")
local stringutil = require('util.string_util')
local json = require "cjson"

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local PlayModeUtil = ModuleCache.PlayModeUtil
local GameManager = ModuleCache.GameManager
local HelpFun = HelpFun
local httpLoginRet = nil
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager
local game_player_guide = require('package.public.model.gameBase.game_player_guide')
local GameSDKInterface = ModuleCache.GameSDKInterface

local iPhoneSpeaker

local CMD_RECEIVE_LOGIN = 2 -- 收到服务器登录消息的ID

local CMD_REQUEST_LOGIN = 1 -- 发送登录消息的ID

local function GetBindInfo(clipinfo)
    local bind = json.decode(clipinfo)
    return bind.BindName
end

function LoginModule:initialize(...)
    CardMessageManager.init()
    self._get_app_upgrade_info_count = 0
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'login_view', 'login_model', ...)

    -- 关闭多点触控
    UnityEngine.Input.multiTouchEnabled = false

    local clipinfo = ModuleCache.FunctionManager.GetTextFromClipboard()
    local ok, bindname = pcall(GetBindInfo, clipinfo)
    if ok then
        LoginModule.BindName = bindname
    end

    ModuleCache.WechatManager.init_with_appName()

    print("当前屏幕旋转方向:" .. tostring(UnityEngine.Screen.orientation))
    if not ModuleCache.GameManager.isLandscapeOrientation() then
        print("当前屏幕旋转方向错误,强制更正为横屏")
        ModuleCache.GameManager.force_change_orientation_Landscape(false)
        ModuleCache.GameManager.resume_orientation()
    end

    self:begin_location()
end

function LoginModule:on_show()
    self.modelData.reset()

    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)

    self.view:on_view_init(ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PERFS_KEY_GUESTNAME))

    -- if Const.IsTest then
    --     ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME, "")
    --     ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN, "")
    -- end

    local isShowGuest = PlayerPrefsManager.GetInt("isShowGuest")
    if isShowGuest == nil or isShowGuest == 0 then
        isShowGuest = 0
    end

    self.view:ShowGuestLoginButton(isShowGuest)
    self:ShowButtons()
    self.openUpdate = true

    -- 自动登录
    self:AutoLogin()
end

--显示按钮
function LoginModule:ShowButtons()
    local bAppStore = AppData.isAppStore
    self.view.guestLogin.gameObject:SetActive(bAppStore)            --游戏登录 审核才打开
    self.view.buttonLoginPhone.gameObject:SetActive(true)      --手机登录 一直打开
    self.view.accountButton.gameObject:SetActive(not bAppStore) --测试登录  暂时非审核打开 以后看情况关闭（加正式服判断）
    self.view.btnWechatLogin.gameObject:SetActive(not bAppStore) --微信登录 非审核打开
    self.view.newAccountButton.gameObject:SetActive(bAppStore) --手机注册 审核打开
    if AppData.isAppStore then
        
    end
end

-- 每贞更新
function LoginModule:on_update()
    if self.isHide ~= nil and self.isHide == true then
        return
    end
    -- 检查屏幕旋转
    self.fCalcTime = self.fCalcTime or 0
    self.fCalcTime = self.fCalcTime + UnityEngine.Time.deltaTime
    if self.fCalcTime > 1 then
        self.fCalcTime = 0
        -- print("当前屏幕旋转方向:" .. tostring(UnityEngine.Screen.orientation))
        if not ModuleCache.GameManager.isLandscapeOrientation() then
            -- print("当前屏幕旋转方向错误,强制更正为横屏")
            ModuleCache.GameManager.force_change_orientation_Landscape(false)
            ModuleCache.GameManager.resume_orientation()
        end
    end
end

function LoginModule:AutomaticLogin()
    local username = ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME)
    if username ~= nil and username ~= "" then
        Const.Username = username
        Const.Access_Token = ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN)
        -- ModuleCache.ModuleManager.show_module_only('public', 'hall')
        self:Pb_Connect()
        return true
    end

    return false
end

-- 连接大厅
function LoginModule:Pb_Connect(IsAutoLogin)
    self:GetUserInfoREST(IsAutoLogin)
    -- PB_Message_Manager.ClientConect(false)
end

-- 请求玩家信息
function LoginModule:GetUserInfoREST(IsAutoLogin)
    Util.GetRestResult("logininfo", nil, "", "", function(ret)
        local userInfo = ModuleCache.Json.decode(ret)
        if userInfo.error_info == nil then
            -- print(ret)
            ModuleCache.ServerListManager.LockServer = userInfo.dontlookother == 1
            self.modelData.userInfo = userInfo
            print("self.modelData.userInfo.functionguide=" .. tostring(self.modelData.userInfo.functionguide))
            game_player_guide.guidevalue = self.modelData.userInfo.functionguide

            ModuleCache.LogManager.uid = userInfo.id
            if userInfo.needreportinglog ~= nil and userInfo.needreportinglog == 1 then
                ModuleCache.LogManager.Osstoolupload()
            end
            if userInfo.serverlist ~= nil and userInfo.serverlist ~= "" then
                -- print("save 2 PlayerPrefsManager")
                ModuleCache.PlayerPrefsManager.SetString(AppData.PLAYER_PERFS_KEY_SERVERLIST, userInfo.serverlist)
                ModuleCache.ServerListManager.SetServerListData(userInfo.serverlist)
                ModuleCache.ServerListManager.ChangeSever(function(...)
                    local curserver = ModuleCache.ServerListManager.GetCurServer()
                    if curserver.login~=json.null and curserver.login  and #curserver.login > 0 then
                        local api = curserver.login[math.random(#curserver.login)]

                        local ApiServerinfo=ClientData.ServerInfo()
                        ApiServerinfo.uri=api.uri
                        ApiServerinfo.usesdk=api.usesdk
                        Const.ApiServerinfo=ApiServerinfo

                    end

                    self:RefreshBasicSettings(function()
                        self:RefreshIP()

                        PB_Message_Manager.ClientConect(false)
                    end)
                end)
            else
                self:RefreshIP()
                ModuleCache.PlayerPrefsManager.SetString(AppData.PLAYER_PERFS_KEY_SERVERLIST, "")
                PB_Message_Manager.ClientConect(false)
            end
        else
            if userInfo.error_info.code == "2001" then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                    userInfo.error_info.message, function()
                        ModuleCache.GameManager.logout(true)
                    end, nil, nil, "确 定")
            end
        end
    end,nil,IsAutoLogin and 1 or nil)
end

-- 手机登录
function LoginModule:Phone_Login()

    local phone = self.view.accountInputField.text
    local isPhone = string.match(phone, "[1][3,4,5,7,8]%d%d%d%d%d%d%d%d%d") == phone

    if not isPhone then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请填写正确的手机号")
        return
    end
    if self.view.passwordInputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请填写正确的密码")
        return
    end
    ModuleCache.ModuleManager.show_module("public", "lwaiting")
    local authParams = string.format("mobile=%s&password=%s&ip=%s&deviceid=%s&appid=%s", phone,
                           self.view.passwordInputField.text, "", Const.IdentifierForVendor, Const.AppType)
    Util.PostRestResult("user.login", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        if msg.error_info == nil then
            self:LoginAfter(msg, 3)
        else
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips(
                "登录异常:" .. msg.error_info.message .. "\n 请检查网络重新登录")
            ModuleCache.ModuleManager.hide_module("public", "lwaiting")
            return
        end
    end)
end

-- 开始连接Socket登录
function LoginModule:LoginAfter(msg, loginType)
    self.loginType = loginType
    if msg.error_info == nil then

        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME, msg.username)
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN, msg.access_token)
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_NICKNAME, msg.nickname)
        ModuleCache.PlayerPrefsManager.SetInt(ModuleCache.AppData.PLAYER_PREFS_KEY_SEX, msg.sex)
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_HEADIMGURL, msg.headimgurl)
        ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_OPENID, msg.openid)

        if msg.mobile ~= nil and msg.mobile ~= "" then
            ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_LOGIN_MOBILE, msg.mobile)
        end

        Const.Username = msg.username;
        Const.Access_Token = msg.access_token;

        self:Pb_Connect()
    else
        ModuleCache.ModuleManager.hide_module("public", "lwaiting")
        if msg.error_info.message ~= nil then
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil,
                nil, nil, "确 定")
        end
    end
end

-- 自动登录
function LoginModule:AutoLogin()
    local nType = ModuleCache.PlayerPrefsManager.GetInt(AppData.PLAYER_LOGIN_TYPE, 0)
    if nType == 0 then
        return
    end
    if nType == 2 then
        -- 微信登录一个月重置一次
        if os.time() - ModuleCache.PlayerPrefsManager.GetInt("LastWechatLoginTime", 0) > 2592000 then
            ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCOUNT, "0")
            ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_PASSWORD, "0")
            ModuleCache.PlayerPrefsManager.SetInt(AppData.PLAYER_LOGIN_TYPE, 0)
            ModuleCache.PlayerPrefsManager.SetString(AppData.PLAYER_PERFS_KEY_SERVERLIST, "")
            return
        end
    end
    Const.Username = ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME, "")
    Const.Access_Token = ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN, "")  
    self:Pb_Connect(true)
end

-- 测试账号登录
function LoginModule:AccountTestLogin()
    if self.view.testAccountInputField.text == "" then
        return
    end

    Const.IdentifierForVendor = self.view.testAccountInputField.text
    ModuleCache.ModuleManager.show_module("public", "lwaiting")
    local authParams = string.format("token=%s&openid=%s&deviceid=%s&version=%s", "", "", Const.IdentifierForVendor,
                           Const.Version)
    Util.PostRestResult("logininfo", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        if msg.error_info == nil then
            self:LoginAfter(msg, 1)
        else
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips(
                "登录异常:" .. msg.error_info.message .. "\n 请检查网络重新登录")
            ModuleCache.ModuleManager.hide_module("public", "lwaiting")
            return
        end
    end)
    ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PERFS_KEY_GUESTNAME,
        self.view.testAccountInputField.text)
end

-- 微信登录
function LoginModule:WeChatLogin()
    if not ModuleCache.GameManager.deviceIsMobile then
        return
    end

    ModuleCache.WechatManager.login(function(data)
        print_table(data, "WeChatManager.login")
        self.weXinUserData = data
        local authParams = string.format("token=%s&openid=%s&deviceid=%s&version=%s", data.token, "",
                               Const.IdentifierForVendor, Const.Version)
        print("开始获取微信token params = " .. authParams)
        Util.PostRestResult("logininfo", authParams, 3000, function(ret)
            local msg = ModuleCache.Json.decode(ret)
            if msg.error_info == nil then
                self:LoginAfter(msg, 2)
            else
                ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips(
                    "登录异常:" .. msg.error_info .. "\n 请检查网络重新登录")
                ModuleCache.ModuleManager.hide_module("public", "lwaiting")
                return
            end
        end)
    end, function(error)
        ModuleCache.ModuleManager.hide_public_module("netprompt")
        print_table(error)
    end)
    ModuleCache.PlayerPrefsManager.SetInt("LastWechatLoginTime", os.time())
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function LoginModule:on_module_inited()
    self.loginView.textVersion.text = Const.Version
end

-- 绑定module层的交互事件
function LoginModule:on_module_event_bind()
    PB_Message_Manager.LeagueListS2C = function() -- 登录成功后进入大厅
        print("登录成功后进入大厅")
        ModuleCache.ModuleManager.hide_module("public", "lwaiting")
        ModuleCache.ModuleManager.show_module_only('public', 'hall')
        ModuleCache.ModuleManager.show_module('public', 'paomadeng')
        LoginModule.openUpdate = false

        -- 存储登录方式 用于以后自动登录
        if self.loginType ~= nil then
            ModuleCache.PlayerPrefsManager.SetInt(AppData.PLAYER_LOGIN_TYPE, tonumber(self.loginType))
        end
    end
    -- PB_Message_Manager.LoginS2C = function() --登录成功后进入大厅
    -- 	ModuleCache.ModuleManager.hide_module("public", "lwaiting")
    -- 	ModuleCache.ModuleManager.show_module_only('public', 'hall')
    -- 	ModuleCache.ModuleManager.show_module('public', 'paomadeng')
    -- 	LoginModule.openUpdate = false

    -- 	--存储登录方式 用于以后自动登录
    -- 	if self.loginType ~= nil then
    -- 		ModuleCache.PlayerPrefsManager.SetInt(AppData.PLAYER_LOGIN_TYPE, tonumber(self.loginType))
    -- 	end
    --    end
end

-- 绑定loginModel层事件，模块内交互
function LoginModule:on_model_event_bind()

end

-- 点击事件
function LoginModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if 'GuestLogin' == _cmd then -- 游客登录 
        self:Guest_Login()
    elseif 'ButtonLoginPhone' == _cmd then -- 账号登录
        self.view:ShowAccountPanel(true)
    elseif obj == self.view.accountCloseButton then
        self.view:ShowAccountPanel(false)
    elseif obj == self.view.accountLonginButton then
        self:Phone_Login()
    elseif obj == self.view.newAccountButton then
        ModuleCache.ModuleManager.show_module('public', 'accountup', 1)
    elseif obj == self.view.forgetButton then
        ModuleCache.ModuleManager.show_module('public', 'accountup', 2)
    elseif obj == self.view.testAccountCloseButton then
        self.view:ShowTestAccountPanel(false)
    elseif obj == self.view.accountButton then
        self.view:ShowTestAccountPanel(true)
    elseif obj == self.view.testAccountLoginButton then
        self:AccountTestLogin()
    elseif obj.name == "WeChatLogin" then
        self:WechatLogin()
    elseif obj == self.view.OpenUserDesBtn then
        self.view:ShowUserDesPanelObj(true) 
    elseif obj == self.view.CloseUserDesBtn then
        self.view:ShowUserDesPanelObj(false)   
    end
end

function LoginModule:WechatLogin()
    if not ModuleCache.GameManager.deviceIsMobile then
        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("非移动平台点击无效")
        return
    end

    -- 安卓平台
    if ModuleCache.GameManager.platformIsAndroid then
        if not ModuleCache.GameSDKInterface:IsAppExist("com.tencent.mm") then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请先安装微信客户端")
            return
        end
    else
        if not ModuleCache.GameSDKInterface:IsAppExist("weixin://") then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips(
                "请先安装微信客户端_iPhone")
            return
        end
    end

    print("已安装微信客户端 开始微信登录")
    self:WeChatLogin()
end

function LoginModule:RefreshBasicSettings(finish)
    local urlParams = string.format("m=%s&isiphone=%s&version=%s", "1",
                          ModuleCache.CustomerUtil.platform == "iOS" and 1 or 0, GameManager.appInternalAssetVersion)
    Util.PostRestResult("configsetting", urlParams, 3000, function(ret)
        local base = ModuleCache.Json.decode(ret)
        if base.error_info == nil then
            -- HelpFun.LogMain(ret)
            BasicSettings = base

            if BasicSettings.ip138token ~= nil then
                Const.Ip138Token = BasicSettings.ip138token
            end

            if BasicSettings.voicesetting ~= nil then
                ModuleCache.CardVoiceMng:Init(BasicSettings.voicesetting)

            end
            if BasicSettings.sendgold_mingold ~= nil then
                BasicSettings.sendgold_mingold = tonumber(BasicSettings.sendgold_mingold)
            end
            if BasicSettings.sendgold_restgold ~= nil then
                BasicSettings.sendgold_restgold = tonumber(BasicSettings.sendgold_restgold)
            end

            if finish then
                finish()
            end

        end

    end)

end

function LoginModule:Guest_Login()

    --如果之前有账号登录直接用原来的账号，不用游客账号
   if self:AutomaticLogin() then
        return
   end
   ModuleCache.ModuleManager.show_module("public", "lwaiting")

    local guid =  PlayerPrefsManager.GetString("guid")
    if guid == nil or guid == "" then
        local gameutil = require("util.game_util")
        local str = gameutil.guid()
        PlayerPrefsManager.SetString("guid",str)
        guid = str
   end
   Const.IdentifierForVendor = guid

   
    local authParams = string.format("token=%s&openid=%s&vid=%s&configid=1&gameid=1&version=%s&referrerrecommendcode=", "", "", 
	Const.IdentifierForVendor, Const.Version)
    MessageUtils.PostRestResult("logininfo", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        HelpFun.LogMain("登录 " .. ret)
        self:LoginAfter(msg)
    end)

end

function LoginModule:RefreshIP()

    coroutine.start(function()
        local need138ip = true
        local ip
        if Const.LuagueServerinfo.usesdk then
            ip = GameSDKInterface:GetClientIP()
    
            if ip and ip ~= "" then
                Const.SetClientIpIntener(ip)
                UnityLogBlue("云盾IP：" .. ip)
                need138ip = false
            end
        end
    
        if need138ip then
            ip = SecurityUtils.GetIpAndCarrier()
            UnityLogBlue("138ip=" .. tostring(ip))
            local ipInfos = string.split(ip, '\t')
            UnityLogBlue("table.getn(ipInfos)=" .. table.getn(ipInfos))
            if table.getn(ipInfos) >= 2 then
                Const.SetClientIpIntener(ipInfos[1])
                Const.ClientIpCarriers = ipInfos[2]
            end
        end
    end)

end




return LoginModule
