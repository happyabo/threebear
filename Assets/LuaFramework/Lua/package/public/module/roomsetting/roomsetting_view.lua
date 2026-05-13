
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================
---@class RoomSettingView
local RoomSettingView = Class('roomSettingView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local ComponentUtil = ModuleCache.ComponentUtil
local PlayerPrefs = UnityEngine.PlayerPrefs
local curMusicValue = 0
local curSoundValue = 0

function RoomSettingView:initialize(...)
    
    -- 初始View
    View.initialize(self, "public/module/roomsetting/public_windowroomsetting.prefab", "Public_WindowRoomSetting", 1)
    
    self.btn_Close = GetComponentWithPath(self.root, "setting_FuncGroup/ImageBack", ComponentTypeName.Button)
   

    -- 设置音效Slider
    self.sound_Set = GetComponentWithPath(self.root, "setting_FuncGroup/sound_Set", ComponentTypeName.Slider)
    -- 设置音乐Slider
    self.music_Set = GetComponentWithPath(self.root, "setting_FuncGroup/music_Set", ComponentTypeName.Slider)
    
    
    -- 设置音效Toggle
    self.toggleSound_OpenOrClose = GetComponentWithPath(self.root, "setting_FuncGroup/toggleSound_OpenOrClose", ComponentTypeName.Toggle)
    -- 设置音乐Toggle
    self.toggleMusic_OpenOrClose = GetComponentWithPath(self.root, "setting_FuncGroup/toggleMusic_OpenOrClose", ComponentTypeName.Toggle)
    self.bgobj=GetComponentWithPath(self.root, "setting_Background/MaskBG", ComponentTypeName.Transform).gameObject
end


function RoomSettingView:refreshView()
    self:refresh_music_volume()
    self:refresh_sound_volume()
end

-- 设置音乐音量
function RoomSettingView:set_music_volume()
    ModuleCache.SoundManager.set_music_volume(self.music_Set.value)-- 设置音乐音量
    curMusicValue = self.music_Set.value-- 记录音乐音量
    if self.music_Set.value > 0 then
        self.toggleMusic_OpenOrClose.isOn = false
    else
        self.toggleMusic_OpenOrClose.isOn = true
    end
end

-- 设置音效音量
function RoomSettingView:set_sound_volume()
    ModuleCache.SoundManager.set_sound_volume(self.sound_Set.value)-- 设置音效音量
    curSoundValue = self.sound_Set.value-- 记录音效音量
    if self.sound_Set.value > 0 then
        self.toggleSound_OpenOrClose.isOn = false
    else
        self.toggleSound_OpenOrClose.isOn = true
    end
end

-- 设置是否静音
function RoomSettingView:set_all_music_mute(mute)
    ModuleCache.SoundManager.set_music_mute(mute)
end

-- 设置静音(音效)
function RoomSettingView:set_sound_mute()
    if self.toggleSound_OpenOrClose.isOn then
        local curValue = ModuleCache.PlayerPrefsManager.GetFloat("GameSoundVolume", 0.5)
        ModuleCache.PlayerPrefsManager.SetFloat("EffectVolumeBeforMute", curSoundValue)
        ModuleCache.SoundManager.set_sound_volume(0)
        self.sound_Set.value  = 0
    else
        curSoundValue = ModuleCache.PlayerPrefsManager.GetFloat("EffectVolumeBeforMute", 0.5)
        ModuleCache.SoundManager.set_sound_volume(curSoundValue)
        self.sound_Set.value  = curSoundValue
    end
end


-- 设置静音(音乐)
function RoomSettingView:set_music_mute()
    if self.toggleMusic_OpenOrClose.isOn then
        local curValue = ModuleCache.PlayerPrefsManager.GetFloat("GameMusicVolume", 0.5)
        ModuleCache.PlayerPrefsManager.SetFloat("MusicVolumeBeforMute", curValue)
        ModuleCache.SoundManager.set_music_volume(0)
        self.music_Set.value = 0
    else
        curMusicValue =  ModuleCache.PlayerPrefsManager.GetFloat("MusicVolumeBeforMute", 0.5)
        ModuleCache.SoundManager.set_music_volume(curMusicValue)
        self.music_Set.value=curMusicValue
    end
end


function RoomSettingView:refresh_music_volume()
    local music_Value = ModuleCache.SoundManager.get_music_volume()-- 获取音乐音量
    self.music_Set.value = music_Value
    curMusicValue = music_Value
end

function RoomSettingView:refresh_sound_volume()
    local sound_Value = ModuleCache.SoundManager.get_sound_volume()-- 获取音效音量
    self.sound_Set.value = sound_Value
    curSoundValue = sound_Value
end

-- 刷新玩家信息
function RoomSettingView:refreshPlayerInfo()
    local music_Value = ModuleCache.SoundManager.get_music_volume()-- 获取音乐音量
    local sound_Value = ModuleCache.SoundManager.get_sound_volume()-- 获取音效音量
    -- 重新赋值
    self.sound_Set.value = sound_Value
    self.music_Set.value = music_Value
end

return RoomSettingView
