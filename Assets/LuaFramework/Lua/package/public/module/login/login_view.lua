
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class LoginView
local LoginView = Class('loginView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

function LoginView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/login/public_windowlogin.prefab", "Public_WindowLogin", 1)
  
    self.textVersion = GetComponentWithPath(self.root, "version/TextVersion", ComponentTypeName.Text)
    self.textAssetVersion = GetComponentWithPath(self.root, "version/TextAssetVersion", ComponentTypeName.Text)

    self.goLogin = ModuleCache.ComponentManager.Find(self.root, "Login")
    self.guestLogin = GetComponentWithPath(self.root, "Login/buttons/GuestLogin", ComponentTypeName.Button)
    self.buttonLoginPhone = GetComponentWithPath(self.root, "Login/buttons/ButtonLoginPhone", ComponentTypeName.Button)
    self.accountButton = GetComponentWithPath(self.root, "Login/buttons/accountLogin", ComponentTypeName.Transform).gameObject
    self.btnWechatLogin = GetComponentWithPath(self.root, "Login/buttons/WeChatLogin", ComponentTypeName.Transform).gameObject

    self.accountPanel = GetComponentWithPath(self.root, "account_panel", ComponentTypeName.Transform).gameObject
    self.accountCloseButton = GetComponentWithPath(self.root, "account_panel/bg/btn_close", ComponentTypeName.Transform).gameObject
    self.accountInputField = GetComponentWithPath(self.root, "account_panel/bg/InputField_account", ComponentTypeName.InputField)
    self.passwordInputField = GetComponentWithPath(self.root, "account_panel/bg/InputField_password", ComponentTypeName.InputField)
    self.newAccountButton =  GetComponentWithPath(self.root, "account_panel/bg/btn_new", ComponentTypeName.Transform).gameObject
    self.accountLonginButton =  GetComponentWithPath(self.root, "account_panel/bg/btn_login", ComponentTypeName.Transform).gameObject
    self.forgetButton =  GetComponentWithPath(self.root, "account_panel/bg/btn_forget", ComponentTypeName.Transform).gameObject

    --账号登录界面
    self.testAccountPanel = GetComponentWithPath(self.root, "TestAccount_panel", ComponentTypeName.Transform).gameObject
    self.testAccountCloseButton = GetComponentWithPath(self.root, "TestAccount_panel/bg/btn_close", ComponentTypeName.Transform).gameObject
    self.testAccountInputField = GetComponentWithPath(self.root, "TestAccount_panel/bg/InputField_account", ComponentTypeName.InputField)
    self.testAccountLoginButton = GetComponentWithPath(self.root, "TestAccount_panel/bg/btn_login", ComponentTypeName.Transform).gameObject

    self.UserDesPanelObj=self.CachedComponents["UserDesPanelObj"]
    self.CloseUserDesBtn=self.CachedComponents["CloseUserDesBtn"]
    self.OpenUserDesBtn=self.CachedComponents["OpenUserDesBtn"]


    local mobile=ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_LOGIN_MOBILE,"")
    if mobile~="" then
        self.accountInputField.text=mobile
    end

end


function LoginView:ShowAccountPanel(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.accountPanel, isShow)
end

function LoginView:ShowTestAccountPanel(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.testAccountPanel, isShow)
end

function LoginView:on_view_init(guestName) 
    self:ShowAccountPanel(false)
    self:ShowTestAccountPanel(false)
    ModuleCache.ComponentUtil.SafeSetActive(self.accountButton, Const.IsTest)
    if guestName ~= nil and guestName ~= "" then
        self.testAccountInputField.text = guestName
    end

    
end

function LoginView:ShowGuestLoginButton(isShow)
    self.textVersion.text =ModuleCache.GameSDKInterface:ReadFileFromeAssets(ModuleCache.FileUtility.EncryptFilePath(ModuleCache.CustomerUtil.platform .. "/AssetDataBytes/version.txt"))
    if ModuleCache.GameManager.appAssetVersion ~= nil then
        self.textAssetVersion.text = ModuleCache.GameManager.appAssetVersion
    end
    if isShow == 0 then
        ModuleCache.ComponentUtil.SafeSetActive(self.guestLogin.gameObject, true)
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.guestLogin.gameObject, false)
    end
    
end


function LoginView:ShowUserDesPanelObj(show)
    ModuleCache.ComponentUtil.SafeSetActive(self.UserDesPanelObj, show)  
end



return LoginView