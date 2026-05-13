





local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
---@class MJSettingModule : ModuleBase
---@field roomSettingView RoomSettingView
local MJSettingModule = class("MJSettingModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local UnityEngine = UnityEngine
local PlayerPrefs = UnityEngine.PlayerPrefs
local ComponentUtil = ModuleCache.ComponentUtil
local DOTweenTool = require("package.public.model.DOTweenTool")
local MJ_Config = require("package.majiang13.module.tablebase.mjconfig")


function MJSettingModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "mjsetting_view", nil, ...)
    self.roleData = {}
    self:register_toggle_slider_event()
end


function MJSettingModule:on_show()
    self.mjTable = ModuleCache.ModuleManager.get_module("majiang", "table")
    self.view.btnDissove.gameObject:SetActive(self.mjTable.gameStarted == true)
    self.view:refreshView()
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)

end

function MJSettingModule:register_toggle_slider_event()
    -- 设置音乐是否静音
    self.view.toggleMusic_OpenOrClose.onValueChanged:AddListener(function()
        self.view:set_music_mute()
    end)
    -- 设置音乐音量
    self.view.music_Set.onValueChanged:AddListener(function()
        self.view.toggleMusic_OpenOrClose.onValueChanged:RemoveAllListeners()

        self.view:set_music_volume()

        self.view.toggleMusic_OpenOrClose.onValueChanged:AddListener(function()
            self.view:set_music_mute()
        end)
    end)
    
    -- 设置音效是否静音
    self.view.toggleSound_OpenOrClose.onValueChanged:AddListener(function()
        self.view:set_sound_mute()
	end)

    -- 设置音效音量
	self.view.sound_Set.onValueChanged:AddListener(function()
        self.view.toggleSound_OpenOrClose.onValueChanged:RemoveAllListeners()
        
		self.view:set_sound_volume()

        self.view.toggleSound_OpenOrClose.onValueChanged:AddListener(function()
            self.view:set_sound_mute()
        end)
    end)
    
    

    

    --双击出牌
    self.view.togDoubleClick.onValueChanged:AddListener(function()
        local value = (self.view.togDoubleClick.isOn and 1 or 0)
        ModuleCache.PlayerPrefsManager.SetInt(MJ_Config.KEY_DOUBLE_CLICK_OUT_CARD, value)
    end)

    --滑动出牌
    self.view.togDragOut.onValueChanged:AddListener(function()
        local value = (self.view.togDragOut.isOn and 1 or 0)
        ModuleCache.PlayerPrefsManager.SetInt(MJ_Config.KEY_DRAG_OUT_CARD, value)
    end)
end


function MJSettingModule:on_click(obj, arg)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    
    if obj == self.view.btn_Close.gameObject then --关闭设置界面
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("majiang", "mjsetting")
        end,self.view.bgobj)        
    elseif obj.name == "btnBack" then --返回桌面
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("majiang", "mjsetting")
        end,self.view.bgobj)        
    elseif obj.name == "btnExit" then --退出房间
        self.mjTable:Request_Exit()
    elseif obj.name == "btnDissove" then --申请解散
        self.mjTable:Request_DissoveRoom()
    elseif obj.name == "blockToSelect" then --双击出牌屏蔽
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~次选项为固定选项,不可更改~")
    end

end




return MJSettingModule
