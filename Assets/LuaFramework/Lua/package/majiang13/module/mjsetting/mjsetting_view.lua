
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================
---@class MJSettingView
local MJSettingView = Class('MJSettingView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local ComponentUtil = ModuleCache.ComponentUtil
local PlayerPrefs = UnityEngine.PlayerPrefs
local curMusicValue = 0
local curSoundValue = 0
local MJ_Config = require("package.majiang13.module.tablebase.mjconfig")

function MJSettingView:initialize(...)
    
    -- 初始View
    View.initialize(self, "majiang/module/setting/mj_setting.prefab", "MJ_Setting", 1)
    
    self.btn_Close = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Button)
    -- 设置音效Slider
    self.sound_Set = GetComponentWithPath(self.root, "setting_FuncGroup/sound_Set", ComponentTypeName.Slider)
    -- 设置音乐Slider
    self.music_Set = GetComponentWithPath(self.root, "setting_FuncGroup/music_Set", ComponentTypeName.Slider)
    -- 设置音效Toggle
    self.toggleSound_OpenOrClose = GetComponentWithPath(self.root, "setting_FuncGroup/toggleSound_OpenOrClose", ComponentTypeName.Toggle)
    -- 设置音乐Toggle
    self.toggleMusic_OpenOrClose = GetComponentWithPath(self.root, "setting_FuncGroup/toggleMusic_OpenOrClose", ComponentTypeName.Toggle)
    self.bgobj=GetComponentWithPath(self.root, "BG/MaskBG", ComponentTypeName.Transform).gameObject

    --麻将的设置
    self.btnDissove = GetComponentWithPath(self.root, "Button/btnDissove", ComponentTypeName.Button)

    self.togCardBack1 = GetComponentWithPath(self.root, "MJSetting/cardtype/Toggle1", ComponentTypeName.Toggle) --牌背1
    self.togCardBack2 = GetComponentWithPath(self.root, "MJSetting/cardtype/Toggle2", ComponentTypeName.Toggle) --牌背2

    self.togBackground1 = GetComponentWithPath(self.root, "MJSetting/bgtype/Toggle1", ComponentTypeName.Toggle) --背景1
    self.togBackground2 = GetComponentWithPath(self.root, "MJSetting/bgtype/Toggle2", ComponentTypeName.Toggle) --背景2

    self.togDoubleClick = GetComponentWithPath(self.root, "MJSetting/outtype/Toggle1", ComponentTypeName.Toggle) --双击出牌
    self.togDragOut = GetComponentWithPath(self.root, "MJSetting/outtype/Toggle2", ComponentTypeName.Toggle) --滑动出牌
    
end

--初始化信息
function MJSettingView:refreshView()
    self:refresh_music_volume()
    self:refresh_sound_volume()
    self:InitCardBack()
    self:InitBackground()
    self:InitOutCard()
end

--初始化牌背
function MJSettingView:InitCardBack()
    local value = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
    self.togCardBack1.isOn = (value == 1)
    self.togCardBack2.isOn = (value == 2)

    --牌背更换
    self.togCardBack1.onValueChanged:RemoveAllListeners()
    self.togCardBack1.onValueChanged:AddListener(function()
        local value = (self.togCardBack1.isOn and 1 or 2)
        ModuleCache.PlayerPrefsManager.SetInt(MJ_Config.KEY_CARD_BACK, value)
        self.module.mjTable.view:SetCardType(value)
    end)
end

--初始化背景
function MJSettingView:InitBackground()
    local value = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_BACKGROUND, 1)
    self.togBackground1.isOn = (value == 1)
    self.togBackground2.isOn = (value == 2)

    --背景更换
    self.togBackground1.onValueChanged:RemoveAllListeners()
    self.togBackground1.onValueChanged:AddListener(function()
        local value = (self.togBackground1.isOn and 1 or 2)
        ModuleCache.PlayerPrefsManager.SetInt(MJ_Config.KEY_BACKGROUND, value)
        self.module.mjTable.view:SetBackground(value)
    end)
end

--出牌方式
function MJSettingView:InitOutCard()
    local value = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_DOUBLE_CLICK_OUT_CARD, 1)
    self.togDoubleClick.isOn = (value == 1 or true) --先不可更改
    value = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_DRAG_OUT_CARD, 1)
    self.togDragOut.isOn = (value == 1)
end

-- 设置音乐音量
function MJSettingView:set_music_volume()
    ModuleCache.SoundManager.set_music_volume(self.music_Set.value)-- 设置音乐音量
    curMusicValue = self.music_Set.value-- 记录音乐音量
    if self.music_Set.value > 0 then
        self.toggleMusic_OpenOrClose.isOn = false
    else
        self.toggleMusic_OpenOrClose.isOn = true
    end
end

-- 设置音效音量
function MJSettingView:set_sound_volume()
    ModuleCache.SoundManager.set_sound_volume(self.sound_Set.value)-- 设置音效音量
    curSoundValue = self.sound_Set.value-- 记录音效音量
    if self.sound_Set.value > 0 then
        self.toggleSound_OpenOrClose.isOn = false
    else
        self.toggleSound_OpenOrClose.isOn = true
    end
end

-- 设置是否静音
function MJSettingView:set_all_music_mute(mute)
    ModuleCache.SoundManager.set_music_mute(mute)
end

-- 设置静音(音效)
function MJSettingView:set_sound_mute()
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
function MJSettingView:set_music_mute()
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

function MJSettingView:refresh_music_volume()
    local music_Value = ModuleCache.SoundManager.get_music_volume()-- 获取音乐音量
    self.music_Set.value = music_Value
    curMusicValue = music_Value
end

function MJSettingView:refresh_sound_volume()
    local sound_Value = ModuleCache.SoundManager.get_sound_volume()-- 获取音效音量
    self.sound_Set.value = sound_Value
    curSoundValue = sound_Value
end

-- 刷新玩家信息
function MJSettingView:refreshPlayerInfo()
    local music_Value = ModuleCache.SoundManager.get_music_volume()-- 获取音乐音量
    local sound_Value = ModuleCache.SoundManager.get_sound_volume()-- 获取音效音量
    -- 重新赋值
    self.sound_Set.value = sound_Value
    self.music_Set.value = music_Value
end

return MJSettingView
