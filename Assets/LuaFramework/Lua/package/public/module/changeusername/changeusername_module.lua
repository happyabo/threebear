local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local ChangeUserName = class("ChangeUserNameModule", ModuleBase)
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")
local stringutil = require('util.string_util')
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function ChangeUserName:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "changeusername_view", "changeusername_model", ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function ChangeUserName:on_module_inited()
end

-- 绑定module层的交互事件
function ChangeUserName:on_module_event_bind()
end

-- 绑定Model层事件，模块内交互
function ChangeUserName:on_model_event_bind()
end

function ChangeUserName:on_show()
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end

function ChangeUserName:on_click(obj)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "changeusername")
          end,self.view.bgobj)
    elseif obj == self.view.changeButton then
        self:ChangeNickname()
    end
end

function ChangeUserName:ChangeNickname()
    local str  = self.view.nicknameInput.text
    local strnum = Util.SubStringGetTotalIndex(str)
    --HelpFun.LogMain(strnum)
    if strnum < 2 then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请填写正确的昵称", nil, nil, nil, "确 定")
        return
    end
    

    local urlParams = string.format("nickname=%s", str)
    Util.PutRestResult("alteruser",urlParams,function(ret)
    local nickname = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("修改昵称的返回" .. stringutil.table2string(nickname))
        if nickname.error_info == nil then
            self.modelData.userInfo.nickname = str
            self:dispatch_package_event("Event_UpdatePlayer", "")
            self.view.nicknameInput.text = ""
            ModuleCache.ModuleManager.hide_module("public", "changeusername")
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("昵称修改完成")
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(nickname.error_info.message, nil, nil, nil, "确 定")
        end
    end)

    
end

return ChangeUserName
