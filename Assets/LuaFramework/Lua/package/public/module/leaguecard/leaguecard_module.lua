local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueCardModule = class("LeagueCardModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeagueCardModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguecard_view", "leaguecard_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueCardModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueCardModule:on_module_event_bind()
  

end

-- 绑定Model层事件，模块内交互
function LeagueCardModule:on_model_event_bind()
    
end


function LeagueCardModule:on_show(leagueData)
    self.leagueData = leagueData
    self:InitQrCode()
    self.view:InitUiInfo(self.leagueData,self.modelData.userInfo)

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)

end


function LeagueCardModule:on_click(obj, arg)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguecard")
          end,self.view.bgobj)
    elseif obj == self.view.copyButton or obj == self.view.copyButtonBg then
        local str = self.view.invitationcodeText.text
        ModuleCache.GameSDKInterface:CopyToClipboard(str)
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('邀请码复制成功')
    elseif obj == self.view.saveButton then
        coroutine.start(function ()
            ModuleCache.ShareManager().capture_and_save_to_gallery("jiuzhou", "MyCard", false, true)
        end)
    elseif obj == self.view.sharelinkButton then    --分享链接
        self:ShareLink()
    elseif obj == self.view.shareButton then    --分享名片(二维码)
        --安卓平台
        if ModuleCache.GameManager.platformIsAndroid then
            if not ModuleCache.GameSDKInterface:IsAppExist("com.tencent.mm") then
                ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请先安装微信客户端")
                return
            end
        else
            if not ModuleCache.GameSDKInterface:IsAppExist("weixin://") then
                ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请先安装微信客户端_iPhone")
                return
            end
        end
        coroutine.start(function ()
            ModuleCache.ShareManager().share_app_result_image(false, false, false, "Wechat")
        end)
    end
end

--初始化二维码
function LeagueCardModule:InitQrCode( )

    if BasicSettings.ybmod_downloadurl ~= "" then
        local url = nil
        if self.modelData.userInfo.mobile == "" and false then
            local arr = string.split(BasicSettings.ybmod_downloadurl, '?')
            url = arr[1]
            url = System.String.Format(url, AppData.Const_App_Type)
        else
            url = System.String.Format(BasicSettings.ybmod_downloadurl, AppData.Const_App_Type,  self.leagueData.invitationcode)
        end
        self.urlCard = url
        local sprite = HelpFun.GetQRCodeForUrl(url, 256, 256)
        self.view.erweImage.sprite = sprite
    end
end

--分享链接
function LeagueCardModule:ShareLink()
    --安卓平台
    if ModuleCache.GameManager.platformIsAndroid then
        if not ModuleCache.GameSDKInterface:IsAppExist("com.tencent.mm") then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请先安装微信客户端")
            return
        end
    else
        if not ModuleCache.GameSDKInterface:IsAppExist("weixin://") then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请先安装微信客户端_iPhone")
            return
        end
    end
    ModuleCache.WechatManager.share_text(0, "",  self.urlCard)
end

return LeagueCardModule
