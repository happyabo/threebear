
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================
---@class SettingView
local SettingView = Class('settingView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local ComponentUtil = ModuleCache.ComponentUtil
local PlayerPrefs = UnityEngine.PlayerPrefs
local curMusicValue = 0
local curSoundValue = 0

function SettingView:initialize(...)
    
    -- 初始View
    View.initialize(self, "public/module/setting/public_windowsetting.prefab", "Public_WindowSetting", 1)
    --[[
    设置模块组件
    ]]
    self.btn_Close = GetComponentWithPath(self.root, "setting_Background/btn_CloseSetting", ComponentTypeName.Button)
    self.textAppVersion = GetComponentWithPath(self.root, "setting_Background/text_AppVersion", ComponentTypeName.Text)

    self.setting_GameIntro =  GetComponentWithPath(self.root, "setting_GameIntro", ComponentTypeName.Transform)
    self.setting_FuncGroup =  GetComponentWithPath(self.root, "setting_FuncGroup", ComponentTypeName.Transform)

    
    self.setting_OptionGroup = GetComponentWithPath(self.root, "setting_OptionGroup", ComponentTypeName.ToggleGroup)
    self.toggle_BasicSet = GetComponentWithPath(self.root, "setting_OptionGroup/toggle_BasicSet", ComponentTypeName.Toggle)
    self.toggle_GameRule = GetComponentWithPath(self.root, "setting_OptionGroup/toggle_GameRule", ComponentTypeName.Toggle)
    
    -- 切换展示游戏规则Toggle
    self.toggle_IntroGroup = GetComponentWithPath(self.root, "setting_GameIntro/toggle_IntroGroup", ComponentTypeName.ToggleGroup)

    self.toggle_DDZ = GetComponentWithPath(self.root, "setting_GameIntro/toggle_IntroGroup/toggle_DDZ", ComponentTypeName.Toggle)
    self.toggle_RunFast = GetComponentWithPath(self.root, "setting_GameIntro/toggle_IntroGroup/toggle_RunFast", ComponentTypeName.Toggle)
    self.toggle_DoubleClick = GetComponentWithPath(self.root, "setting_GameIntro/toggle_IntroGroup/toggle_DoubleClick", ComponentTypeName.Toggle)

    self.text_IntroContent = GetComponentWithPath(self.root, "setting_GameIntro/toggle_IntroGroup/text_IntroContent", ComponentTypeName.Text)
    
    -- 设置音效Slider
    self.sound_Set = GetComponentWithPath(self.root, "setting_FuncGroup/sound_Set", ComponentTypeName.Slider)
    -- 设置音乐Slider
    self.music_Set = GetComponentWithPath(self.root, "setting_FuncGroup/music_Set", ComponentTypeName.Slider)
    -- 玩家头像
    self.img_HeadIcon = GetComponentWithPath(self.root, "setting_FuncGroup/img_HeadIcon", ComponentTypeName.Image)
    -- 玩家昵称
    self.text_NickName = GetComponentWithPath(self.root, "setting_FuncGroup/text_NickName", ComponentTypeName.Text)
    -- 玩家ID
    self.text_UserID = GetComponentWithPath(self.root, "setting_FuncGroup/text_UserID", ComponentTypeName.Text)
    -- 设置玩家昵称按钮
    self.btn_SetName = GetComponentWithPath(self.root, "setting_FuncGroup/btn_SetName", ComponentTypeName.Button)
    
    -- 绑定手机, 默往, 微信按钮
    self.btn_BindPhone = GetComponentWithPath(self.root, "setting_FuncGroup/btn_BindPhone", ComponentTypeName.Button)
    self.btn_BindMW = GetComponentWithPath(self.root, "setting_FuncGroup/btn_BindMW", ComponentTypeName.Button)
    self.btn_BindWX = GetComponentWithPath(self.root, "setting_FuncGroup/btn_BindWX", ComponentTypeName.Button)
    
    -- 注销账号
    self.btn_Logout = GetComponentWithPath(self.root, "setting_FuncGroup/btn_Logout", ComponentTypeName.Button)
    
    -- 设置音效Toggle
    self.toggleSound_OpenOrClose = GetComponentWithPath(self.root, "setting_FuncGroup/toggleSound_OpenOrClose", ComponentTypeName.Toggle)
    -- 设置音乐Toggle
    self.toggleMusic_OpenOrClose = GetComponentWithPath(self.root, "setting_FuncGroup/toggleMusic_OpenOrClose", ComponentTypeName.Toggle)


end

function SettingView:refreshPlayMode()

end

function SettingView:refreshView()
    self:refresh_music_volume()
    self:refresh_sound_volume()
    
    -- self:refresh_YuYin()
    -- self:refresh_ZhenDong()
    self:refreshAppdata()
end

-- 设置音乐音量
function SettingView:set_music_volume()
    ModuleCache.SoundManager.set_music_volume(self.music_Set.value)-- 设置音乐音量
    curMusicValue = self.music_Set.value-- 记录音乐音量
end

-- 设置音效音量
function SettingView:set_sound_volume()
    ModuleCache.SoundManager.set_sound_volume(self.sound_Set.value)-- 设置音效音量
    curSoundValue = self.sound_Set.value-- 记录音效音量
end

-- 设置是否静音
function SettingView:set_all_music_mute(mute)
    ModuleCache.SoundManager.set_music_mute(mute)
end

-- 设置静音(音效)
function SettingView:set_sound_mute()
    if self.toggleSound_OpenOrClose.isOn then
        ModuleCache.SoundManager.set_sound_volume(0)
    else
        ModuleCache.SoundManager.set_sound_volume(curSoundValue)
    end
end

-- 设置静音(音乐)
function SettingView:set_music_mute()
    if self.toggleMusic_OpenOrClose.isOn then
        ModuleCache.SoundManager.set_music_volume(0)
    else
        ModuleCache.SoundManager.set_music_volume(curMusicValue)
    end
end

function SettingView:refrensh_option()
    if self.toggle_BasicSet.isOn then
        ComponentUtil.SafeSetActive(self.setting_FuncGroup.gameObject, true)
        ComponentUtil.SafeSetActive(self.setting_GameIntro.gameObject, false)
    else
        ComponentUtil.SafeSetActive(self.setting_FuncGroup.gameObject, false)
        ComponentUtil.SafeSetActive(self.setting_GameIntro.gameObject, true)
    end
end

function SettingView:refrensh_content_option()
    if self.toggle_DDZ.isOn then
        self.text_IntroContent.text = "1"
    elseif self.toggle_RunFast.isOn then
        self.text_IntroContent.text = "2"
    elseif self.toggle_DoubleClick.isOn then
        self.text_IntroContent.text = "3"
    end
end


function SettingView:refresh_music_volume()
    local music_Value = ModuleCache.SoundManager.get_music_volume()-- 获取音乐音量
    self.music_Set.value = music_Value
    curMusicValue = music_Value

end

function SettingView:refresh_sound_volume()
    local sound_Value = ModuleCache.SoundManager.get_sound_volume()-- 获取音效音量
    self.sound_Set.value = sound_Value
    curSoundValue = sound_Value

end



-- 刷新玩家信息
function SettingView:refreshPlayerInfo()
    self.text_NickName.text = self.modelData.roleData.nickName-- 设置昵称
    self.text_UserID.text = self.modelData.roleData.userID -- 设置用户ID
    
    local music_Value = ModuleCache.SoundManager.get_music_volume()-- 获取音乐音量
    local sound_Value = ModuleCache.SoundManager.get_sound_volume()-- 获取音效音量
    
    -- 重新赋值
    self.sound_Set.value = sound_Value
    self.music_Set.value = music_Value


end


function SettingView:refreshAppdata()
    self.textAppVersion.text = ""
end


return SettingView
