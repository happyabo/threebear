





local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
---@class SettingModule : ModuleBase
---@field settingView SettingView
local SettingModule = class("BullFight.SettingModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local UnityEngine = UnityEngine
local PlayerPrefs = UnityEngine.PlayerPrefs
local ComponentUtil = ModuleCache.ComponentUtil



function SettingModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "setting_view", nil, ...)
    self.roleData = {}
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function SettingModule:on_module_inited()

end



-- 绑定module层的交互事件
function SettingModule:on_module_event_bind()

end

-- 绑定loginModel层事件，模块内交互
function SettingModule:on_model_event_bind()

end

function SettingModule:on_show()
    self.settingView:refreshView()
	self:get_user_info()
	self.settingView:refreshPlayerInfo()
    
    self:register_toggle_slider_event()

end

function SettingModule:register_toggle_slider_event()
    -- local toggles = ComponentUtil.GetComponentsInChildren(self.storeView.store_OptionToggleGroup.gameObject, typeof(UnityEngine.UI.Toggle))
    -- for i = 0, toggles.Length - 1 do
    --     toggles[i].onValueChanged:AddListener(function()
    --         if self.storeView.toggle_Bean.isOn then
    --             self.storeView:refrensh_store_bean_itemlist()
    --         elseif self.storeView.toggle_Diamond.isOn then
    --             self.storeView:refrensh_store_diamond_itemlist()
    --         elseif self.storeView.toggle_Prop.isOn then
    --             self.storeView:refrensh_store_prop_itemlist()
    --         end
    --     end)
    -- end
    local toggle_IntroGroup = ComponentUtil.GetComponentsInChildren(self.settingView.toggle_IntroGroup.gameObject, typeof(UnityEngine.UI.Toggle))
    for i = 0, toggle_IntroGroup.Length - 1 do
        toggle_IntroGroup[i].onValueChanged:AddListener(function()
            self.settingView:refrensh_content_option();
        end)
    end
    
    local setting_OptionGroup = ComponentUtil.GetComponentsInChildren(self.settingView.setting_OptionGroup.gameObject, typeof(UnityEngine.UI.Toggle))
    for i = 0, setting_OptionGroup.Length - 1 do
        setting_OptionGroup[i].onValueChanged:AddListener(function()
            self.settingView:refrensh_option()
        end)
    end
    
    -- 设置音乐是否静音
    self.settingView.toggleMusic_OpenOrClose.onValueChanged:AddListener(function()
        self.settingView:set_music_mute()
    end)
    
    -- 设置音效是否静音
    self.settingView.toggleSound_OpenOrClose.onValueChanged:AddListener(function()
        self.settingView:set_sound_mute()
	end)
	
	self.settingView.music_Set.onValueChanged:AddListener(function()
		self.settingView:set_music_volume()
	end)

	self.settingView.sound_Set.onValueChanged:AddListener(function()
		self.settingView:set_sound_volume()
	end)

end

function SettingModule:get_user_info()
-- self:get_general_data(self.modelData.roleData.userID, function (userdata)
-- 	self.settingView:refreshPlayerInfo(userdata)
-- end)
--local requestData = {
--    baseUrl = ModuleCache.GameManager.netAdress.httpCurApiUrl .. "user/info?",
--    params = {
--        uid = self.modelData.roleData.userID,
--    },
--	cacheDataKey = "user/info?uid=" .. self.modelData.roleData.userID,
--	cacheDataImmediatelyCallback = true,
--}
--
--self:http_get(requestData, function(wwwOperation)
--    local www = wwwOperation.www;
--    local retData = ModuleCache.Json.decode(www.text)
--    if retData.ret and retData.ret == 0 then    --OK
--		self.settingView:refreshPlayerInfo(retData.data)
--    else
--
--    end
--end, function(error)
--    print(error.error)
--
--end, function(cacheDataText)
--	if self.isDestroy then  -- 要注意缓存回调时有可能view已经销毁了
--        return
--    end
--    local retData = ModuleCache.Json.decode(cacheDataText)
--    if retData.ret and retData.ret == 0 then    --OK
--		self.settingView:refreshPlayerInfo(retData.data)
--    else
--
--    end
--end)
end



function SettingModule:on_click(obj, arg)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    
    if obj == self.settingView.btn_Close.gameObject then --关闭设置界面
        ModuleCache.ModuleManager.hide_module("public", "setting")
    
    elseif obj == self.settingView.btn_Logout.gameObject then -- 注销
    elseif obj == self.settingView.btn_SetName.gameObject then -- 设置昵称
    elseif obj == self.settingView.btn_BindPhone.gameObject then -- 绑定手机
    elseif obj == self.settingView.btn_BindMW.gameObject then -- 绑定默往
    elseif obj == self.settingView.btn_BindWX.gameObject then -- -- 绑定微信
                
    end
end




return SettingModule
