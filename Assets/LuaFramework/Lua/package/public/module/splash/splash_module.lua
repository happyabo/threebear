local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

require("const.BasicSettings")

local SplashModule = require('lib.middleclass')('BullFight.SplashModule', ModuleBase)
TableManager = require('package.public.table_manager')
TableManagerPoker = require('package.public.table_manager_poker')
TableUtil = require('package.public.table_util')
MatchingManager = require('package.public.matching_manager')
local NetClientManager = ModuleCache.net.NetClientManager
local Manager = require("package.public.module.function_manager")
local json = require("cjson")



-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local PlayModeUtil = ModuleCache.PlayModeUtil
local GameManager = ModuleCache.GameManager
local HelpFun = HelpFun
local CSmartTimer = ModuleCache.SmartTimer.instance
local stringutil = require("util.string_util")

function SplashModule:initialize(...)
    ModuleBase.initialize(self, 'splash_view', 'splash_model', ...)
    -- 开始适配屏幕
    print("当前屏幕旋转方向:" .. tostring(UnityEngine.Screen.orientation))
    if not ModuleCache.GameManager.isLandscapeOrientation() then
        print("当前屏幕旋转方向错误,强制更正为横屏")
        ModuleCache.GameManager.force_change_orientation_Landscape(false)
        ModuleCache.GameManager.resume_orientation()
    end
end

function SplashModule:on_show()
    self:CheckStart()

end

function SplashModule:UpdateBeat()
    -- HelpFun.LogMain("111111")

end

function SplashModule:CheckStart()
    local username = ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME)
    if username ~= nil and username ~= "" then
        Const.Username = username
        Const.Access_Token = ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN)
    end
    if UnityEngine.Application.internetReachability:ToString() == "NotReachable" then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("未找到可用的网络",
            function()
                UnityEngine.Application.Quit()
            end)
    else
        -- if Const.IsTest then
        -- ModuleCache.ModuleManager.show_module("public", "serverselect")
        -- else
        self:GetServerMsg()
        -- end

    end
end

function SplashModule:GetServerMsg()
    -- local ret = HelpFun.GetTxtMessage(Const.SERVER_INFO_PATH .. "?vesion=" .. Const.UrlQuestAddVersin, nil, 2)
    -- if ret == nil then 
    --    ret = HelpFun.GetTxtMessage(Const.SERVER_INFO_PATH .. "?vesion=" .. Const.UrlQuestAddVersin, nil, 2)
    --    if ret == nil then
    --        for i = 1, Const.GetServerCount() do
    --            ret = HelpFun.GetTxtMessage(Const.SERVER_INFO_PATH_NEXT .. "?vesion=" .. Const.UrlQuestAddVersin, nil, 2)
    --            if ret ~= nil then
    --                break
    --            end
    --        end
    --    end
    -- end
    -- HelpFun.LogMain("GetServerMsg ret = " .. ret);
    -- local info = ModuleCache.Json.decode(ret)

    -- 登录地址
    -- if info.login ~= null and #info.login > 0 then
    --    Const.WebApiDomain = info.login[math.random(#info.login)]
    --    Const.bUseTaiji = (info.tjd == 1)
    -- end
    ModuleCache.ServerListManager.LoadServerListData(function(...)
        ModuleCache.ServerListManager.ChangeSever(function(...)
            local curserver = ModuleCache.ServerListManager.GetCurServer()

            if curserver.login ~= json.null and curserver.login and #curserver.login > 0 then
                local api = curserver.login[math.random(#curserver.login)]

                local ApiServerinfo = ClientData.ServerInfo()
                ApiServerinfo.uri = api.uri
                ApiServerinfo.usesdk = api.usesdk
                Const.ApiServerinfo = ApiServerinfo

            end
            -- Const.WebApiDomain = "http://192.168.1.102:8116/"
            if UnityEngine.Application.isEditor or Const.Serverstats then
                Const.bUseTaiji = false;
            end
            self:StartCheckServer();
        end)
    end)
end

function SplashModule:StartCheckServer()
    local urlParams = string.format("m=%s&isiphone=%s&version=%s", "1",
                          ModuleCache.CustomerUtil.platform == "iOS" and 1 or 0, GameManager.appInternalAssetVersion)
    local result_basicSettings = Util.PostRestResult("configsetting", urlParams, 3000, function(ret)
        local base = ModuleCache.Json.decode(ret)
        if base.error_info == nil then

            if base.systime then
                Game_Data.ServerTimeGap = base.systime - os.time() * 1000
            end

            -- HelpFun.LogMain(ret)
            BasicSettings = base

            if BasicSettings.ip138token ~= nil then
                Const.Ip138Token = BasicSettings.ip138token
            end

            if BasicSettings.voicesetting ~= nil then
                ModuleCache.CardVoiceMng:Init(BasicSettings.voicesetting)

            end
            if BasicSettings.sendgold_mingold ~= nil then
                BasicSettings.sendgold_mingold = tonumber(BasicSettings.sendgold_mingold)
            end
            if BasicSettings.sendgold_restgold ~= nil then
                BasicSettings.sendgold_restgold = tonumber(BasicSettings.sendgold_restgold)
            end

            if BasicSettings.audit_status and BasicSettings.audit_status == "1" then
                ModuleCache.ModuleManager.hide_module("public", "splash")
                ModuleCache.ModuleManager.show_module("fish", "fish_main")
            else
                ModuleCache.ModuleManager.show_module("update", "updatewnd")
            end

            if BasicSettings.clientlogsetting ~= nil then
                ModuleCache.OSSTool:Init(BasicSettings.clientlogsetting)
            end
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("网络超时请重试",
                function()
                    self:StartCheckServer()
                end, nil, nil, "确 定")

        end

    end, false)
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function SplashModule:on_module_inited()

end

function SplashModule:on_module_event_bind()

    self:subscibe_package_event("Event_SelectFinish", function(eventHead, eventData) -- 进入登录界面
        self:GetServerMsg()
    end)

end

function SplashModule:on_click(obj, arg)

end

return SplashModule
