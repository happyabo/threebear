
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class AccountView
local AccountView = Class('AccountView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function AccountView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/account/public_account.prefab", "Public_Account", 1)

    self.closeButton =  GetComponentWithPath(self.root, "main/maskbg", ComponentTypeName.Transform).gameObject
    self.playerInfoToggle = GetComponentWithPath(self.root, "main/bg/panel/Tabs/userinfo", ComponentTypeName.Toggle)
    self.soundInfoToggle = GetComponentWithPath(self.root, "main/bg/panel/Tabs/soundinfo", ComponentTypeName.Toggle)

    --玩家信息部分
    self.playerInfoPart = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo", ComponentTypeName.Transform).gameObject
    self.headImge = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/avatar_bg/mask/avatar", ComponentTypeName.Image)
    self.changeHeadButton = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/avatar_bg/changeava", ComponentTypeName.Transform).gameObject
    self.nameText = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/name_t/name", ComponentTypeName.Text)
    self.changeNameButton = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/name_t/changename", ComponentTypeName.Transform).gameObject
    self.IDText = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/ID_t/ID", ComponentTypeName.Text)
    self.copyIDButton = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/ID_t/copyid", ComponentTypeName.Transform).gameObject
    self.phoneText = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/phone_t/phone", ComponentTypeName.Text)
    self.bindPhoneButton = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/phone_t/band", ComponentTypeName.Transform).gameObject
    self.goldText = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/coin_t/text", ComponentTypeName.Text)
    self.buyGoldButton = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/coin_t/buy", ComponentTypeName.Transform).gameObject
    self.boxText = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/safebox_t/text", ComponentTypeName.Text)
    self.goBoxButton = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/safebox_t/enter", ComponentTypeName.Transform).gameObject
    self.changeAccountButton = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/btn/changeaccount", ComponentTypeName.Transform).gameObject
    self.accountUpButton = GetComponentWithPath(self.root, "main/bg/panel/Content/userinfo/btn/accountup", ComponentTypeName.Transform).gameObject

    --声音设置部分
    self.soundInfoPart = GetComponentWithPath(self.root, "main/bg/panel/Content/soundinfo", ComponentTypeName.Transform).gameObject
    self.voiceSlider = GetComponentWithPath(self.root, "main/bg/panel/Content/soundinfo/VoiceSlider", ComponentTypeName.Slider)
    self.musicSlider = GetComponentWithPath(self.root, "main/bg/panel/Content/soundinfo/MusicSlider", ComponentTypeName.Slider)


    --修改名字部分
    self.changeNamePart =  GetComponentWithPath(self.root, "main/bg/modifyname", ComponentTypeName.Transform).gameObject
    self.changeNameCloseButton = GetComponentWithPath(self.root, "main/bg/modifyname/bg/bt_close", ComponentTypeName.Transform).gameObject
    self.changeNameInputField = GetComponentWithPath(self.root, "main/bg/modifyname/bg/InputField", ComponentTypeName.InputField)
    self.changeNameSureButton = GetComponentWithPath(self.root, "main/bg/modifyname/bg/confirm", ComponentTypeName.Transform).gameObject

    --修改头像部分
    self.changeHeadPart = GetComponentWithPath(self.root, "main/bg/modifyavatar", ComponentTypeName.Transform).gameObject
    self.changeHeadSureButton = GetComponentWithPath(self.root, "main/bg/modifyavatar/bg/confirm", ComponentTypeName.Transform).gameObject
    self.changeHeadCloseButton = GetComponentWithPath(self.root, "main/bg/modifyavatar/bg/bt_close", ComponentTypeName.Transform).gameObject
    self.headList = {}
    self.headList[1] = GetComponentWithPath(self.root, "main/bg/modifyavatar/bg/ScrollView/Viewport/Content/1", ComponentTypeName.Transform).gameObject
    self.headItemParent = GetComponentWithPath(self.root, "main/bg/modifyavatar/bg/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.headToggleGroup = GetComponentWithPath(self.root, "main/bg/modifyavatar/bg/ToggleGroup", ComponentTypeName.ToggleGroup)
end


function AccountView:on_view_init() 
    self.playerInfoToggle.isOn = true
    self.soundInfoToggle.isOn = false
    
    ModuleCache.ComponentUtil.SafeSetActive(self.playerInfoPart, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.soundInfoPart, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.changeNamePart, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.changeHeadPart, false)
end

function AccountView:ShowUserInfoPanel(userInfo)
    self.IDText.text = userInfo.name
    self.nameText.text = userInfo.nickname
    if userInfo.mobile == "" then
        self.phoneText.text = "未绑定手机"
        ModuleCache.ComponentUtil.SafeSetActive(self.bindPhoneButton, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.accountUpButton, true)
    else
        self.phoneText.text = userInfo.mobile 
        ModuleCache.ComponentUtil.SafeSetActive(self.bindPhoneButton, false)
        ModuleCache.ComponentUtil.SafeSetActive(self.accountUpButton, false)
    end

    self.goldText.text = userInfo.goldyb
    HelpFun.DownLoadAndSetImage(userInfo.customface, self.headImge)
end

function AccountView:InitSound( )
    local music_Value = ModuleCache.SoundManager.get_music_volume()-- 获取音乐音量
    self.musicSlider.value = music_Value

    local sound_Value = ModuleCache.SoundManager.get_sound_volume()-- 获取音效音量
    self.voiceSlider.value = sound_Value
end

-- 设置音乐音量
function AccountView:SetMusicVolume()
    ModuleCache.SoundManager.set_music_volume(self.musicSlider.value)-- 设置音乐音量
end

-- 设置音效音量
function AccountView:SetSoundVolume()
    ModuleCache.SoundManager.set_sound_volume(self.voiceSlider.value)-- 设置音效音量
end

--显示修改名字界面
function AccountView:ShowChangeNamePanel( isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.changeNamePart, isShow)
end

--显示头像界面
function AccountView:ShowChangeHeadPanel(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.changeHeadPart, isShow)
end

--初始化头像
function AccountView:InitShowAllHead(userInfo)

    self:HideAllHead()
    self.headInfoList = {}
    self.headToggleList = {}
    for i = 1, BasicSettings.userFace_max do
        local item = nil
        if i > #self.headList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.headList[1], self.headItemParent)
            item.name = tostring(i)
        else
            item = self.headList[i]
        end

        ModuleCache.ComponentUtil.SafeSetActive(item, true)
        local headUrl = string.gsub(BasicSettings.userFaceUrl, "{n}" , tostring(i))
        self.headInfoList[i] = headUrl
        local headImage = GetComponentWithPath(item, "Background", ComponentTypeName.Image)

        HelpFun.DownLoadAndSetImage(headUrl, headImage)

        local headToggle = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Toggle)
        self.headToggleList[i] = headToggle
        if headUrl == userInfo.customface then
            headToggle.isOn = true
        else
            headToggle.isOn = false
        end
    end
end

function AccountView:HideAllHead(  )
    for i = 1, #self.headList do
        ModuleCache.ComponentUtil.SafeSetActive(self.headList[i], false)
    end
end


function AccountView:GetCurrentToggle()
    for i = 1, #self.headToggleList do
       if self.headToggleList[i].isOn then
            return self.headToggleList[i].gameObject.name 
       end
    end
    return "1"
end

return AccountView