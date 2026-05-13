






local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
---@class ShareModule
---@field view ShareView
---@field shareView ShareView
local ShareModule = class("BullFight.ShareModule", ModuleBase)



-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local UnityEngine = UnityEngine
local WechatManager = ModuleCache.WechatManager
local Util = Util

function ShareModule:initialize(...)
    ModuleBase.initialize(self, "share_view", nil, ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成  
function ShareModule:on_module_inited()

end

function ShareModule:on_show()
    self.view.objShareImg:SetActive(false)
    self:InitCode()
end

function ShareModule:on_click(obj, arg)
    local _cmd = obj.name
    print(_cmd)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    if obj == self.shareView.btnBG.gameObject then
        ModuleCache.ModuleManager.hide_module("public", "share")
    elseif obj == self.shareView.btnClose.gameObject then
        ModuleCache.ModuleManager.hide_module("public", "share")
    elseif obj == self.view.btnShareChat.gameObject then    --分享到朋友圈
        self.bTimeLine = false
        self.view.objShareChoose:SetActive(true)
    elseif obj == self.view.btnShareFriend.gameObject then
        self.bTimeLine = true
        self.view.objShareChoose:SetActive(true)
    elseif obj.name == "ShareImage" then
        self:SetShareImage(obj)
        self.view.objShareChoose:SetActive(false)
        self:ShareImage()
    end
end

--初始化二维码
function ShareModule:InitCode( )
    self.canInvita = false
    if BasicSettings.ybmod_downloadurl ~= "" then
        local module = ModuleCache.ModuleManager.get_module("public", "hall")
        local LeagueData = module.modelData.leagueManger:GetDefaultLeague()
        if LeagueData ~= nil and  LeagueData.invitationcode ~= nil and LeagueData.invitationcode ~= "" and LeagueData.invitationcode ~= 0 then
            local url = System.String.Format(BasicSettings.ybmod_downloadurl, AppData.Const_App_Type,  LeagueData.invitationcode)
            self.urlCard = url
            local sprite = HelpFun.GetQRCodeForUrl(url, 256, 256)
            self.view.imgShareCode.sprite = sprite
            self.canInvita = true
            --设置分享码
            self.view.txtShareCode.text = LeagueData.invitationcode
        end
    end
end

--设置分享的图片
function ShareModule:SetShareImage(obj)
    local imgCur = obj:GetComponent("Image")
    local imgShare = self.view.objShareImg:GetComponent("Image")
    imgShare.sprite = imgCur.sprite
end

--分享图片
--timeLine 为true则朋友圈
function ShareModule:ShareImage()
    if not self.canInvita then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("没有邀请码，不能分享")
        return
    end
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
    --打开大图
    coroutine.start(function()
        local paomadeng = ModuleCache.ModuleManager.get_module("public", "paomadeng")
        if paomadeng then
            paomadeng:hideorshow(true)
        end
        self.view.objBG:SetActive(false)    --背景有粒子特效关闭
        self.view.objShareImg:SetActive(true)
        --计算大小
        local scale = UnityEngine.Screen.height / UnityEngine.Screen.width
        self.view.objShareImg.transform.localScale = UnityEngine.Vector3(scale, scale, 1)
        coroutine.wait(0)   --等待一帧让图片打开

        --开始分享
        --设置竖屏
        AppData.CaptrueNormalSize = true    --使用普通尺寸截图
        ModuleCache.GameManager.change_portrait_orientation()
        coroutine.wait(1.5) 
        ModuleCache.ShareManager().share_app_result_image(self.bTimeLine, false, false, "Wechat") 
        --设置横屏回来
        coroutine.wait(0)   
        ModuleCache.GameManager.resume_orientation()
        self.view.objBG:SetActive(true) --重新打开界面
        self.view.objShareImg:SetActive(false)
        
        if paomadeng then
            paomadeng:hideorshow(false)
        end
        AppData.CaptrueNormalSize = false   --改回
    end)
    
end

return ShareModule



