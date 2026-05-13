





local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
---@class roomSettingModule : ModuleBase
---@field roomSettingView RoomSettingView
local RoomSettingModule = class("RoomSettingModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local UnityEngine = UnityEngine
local PlayerPrefs = UnityEngine.PlayerPrefs
local ComponentUtil = ModuleCache.ComponentUtil
local DOTweenTool = require("package.public.model.DOTweenTool")


function RoomSettingModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "roomsetting_view", nil, ...)
    self.roleData = {}
    self:register_toggle_slider_event()
end


function RoomSettingModule:on_show()
    self.roomSettingView:refreshView()
	-- self.roomSettingView:refreshPlayerInfo()
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end

function RoomSettingModule:register_toggle_slider_event()

    -- 设置音乐是否静音
    self.roomSettingView.toggleMusic_OpenOrClose.onValueChanged:AddListener(function()
        self.roomSettingView:set_music_mute()
    end)
    -- 设置音乐音量
    self.roomSettingView.music_Set.onValueChanged:AddListener(function()
        self.roomSettingView.toggleMusic_OpenOrClose.onValueChanged:RemoveAllListeners()

        self.roomSettingView:set_music_volume()

        self.roomSettingView.toggleMusic_OpenOrClose.onValueChanged:AddListener(function()
            self.roomSettingView:set_music_mute()
        end)
    end)
    
    -- 设置音效是否静音
    self.roomSettingView.toggleSound_OpenOrClose.onValueChanged:AddListener(function()
        self.roomSettingView:set_sound_mute()
	end)
    


    -- 设置音效音量
	self.roomSettingView.sound_Set.onValueChanged:AddListener(function()
        self.roomSettingView.toggleSound_OpenOrClose.onValueChanged:RemoveAllListeners()
        
		self.roomSettingView:set_sound_volume()

        self.roomSettingView.toggleSound_OpenOrClose.onValueChanged:AddListener(function()
            self.roomSettingView:set_sound_mute()
        end)
	end)

end


function RoomSettingModule:on_click(obj, arg)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    
    if obj == self.roomSettingView.btn_Close.gameObject then --关闭设置界面
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "roomsetting")
        end,self.view.bgobj)        
    end

end




return RoomSettingModule
