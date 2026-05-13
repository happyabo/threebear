local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueFindPlayerModule = class("LeagueFindPlayerModule", ModuleBase)
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeagueFindPlayerModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguefindplayer_view", "leaguefindplayer_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueFindPlayerModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueFindPlayerModule:on_module_event_bind()
    PB_Message_Manager.FindPlayerForPhoneNumber = function( data )
        self:FindPlayerForPhoneNumber_Response(data)
    end
end

-- 绑定Model层事件，模块内交互
function LeagueFindPlayerModule:on_model_event_bind()
    
end


function LeagueFindPlayerModule:on_show(data)
    self.data = data
    self.view.idInputField.text = ""
    self.view:ShowMemberInfo(data)

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end


function LeagueFindPlayerModule:on_click(obj, arg)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguefindplayer")
          end,self.view.bgobj)
    elseif obj == self.view.lookButton.gameObject then
        self:LookBt_Event()
    elseif obj == self.view.cancelButton then 
        self.data.memberInfo = nil
        self.view:ShowMemberInfo(self.data)
    elseif obj == self.view.addPlayerButton then 
        local msg = {}
        if self.view.setParnterToggle.isOn then
            msg.role = self.view.setParnterToggle.isOn 
        end
       
        if self.view.setManageToggle.isOn and self.data.leagueData.role == 2 then
            msg.ismanager = 1
        end
        
        PB_Message_Manager.LeagueAddMember_Request(self.data.leagueData.leagueid, self.data.memberInfo.uid, json.encode(msg))
    elseif obj == self.view.copyButton then
        local str = tostring(self.data.leagueData.invitationcode)
        ModuleCache.GameSDKInterface:CopyToClipboard(str)
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('邀请码复制成功')
    elseif obj == self.view.btnAddInvate then
        if not AppData.isAppStore then
            ModuleCache.ModuleManager.show_module("public", "share")
        else
            ModuleCache.ModuleManager.show_module("public", "leaguecard")
        end
    end
end

function LeagueFindPlayerModule:SetPower(ismanager, role)
    local operation  = {}
    operation.ismanager = ismanager
    operation.role = role
    PB_Message_Manager.SetLeagueMemberPower_Request(self.leagueData.leagueid, self.memberInfo.uid, json.encode(operation))
end


function LeagueFindPlayerModule:FindPlayerForPhoneNumber_Response(LeagueMemberS2C)
    self.data.memberInfo = LeagueMemberS2C
    self.view:ShowMemberInfo(self.data)
end

function LeagueFindPlayerModule:LookBt_Event( )
    if self.view.idInputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请输入玩家手机号", nil, nil, nil, "确定")
        return
    end

    local phone = self.view.idInputField.text 
    local isPhone = string.match(phone,"[1][3,4,5,7,8]%d%d%d%d%d%d%d%d%d") == phone

    if isPhone then
        PB_Message_Manager.FindPlayerForPhoneNumber_Request(self.data.leagueData.leagueid, self.view.idInputField.text)
    else
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请输入正确玩家手机号", nil, nil, nil, "确定")

    end

end

return LeagueFindPlayerModule
