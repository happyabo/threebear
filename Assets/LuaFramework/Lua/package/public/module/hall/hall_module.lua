local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")

--- @class HallModule : Module
--- @field view HallView
--- @field hallView HallView
--- @field hallModel HallModel
--- @field model HallModel
local HallModule = class("hallModule", Module)

---@type JumpManager
local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance
local onAppFocusCallback
local PlayerPrefs = UnityEngine.PlayerPrefs
local audioMusic = ModuleCache.SoundManager.audioMusic
local bgMusic1 = "bgmhall"
local PlayModeUtil = ModuleCache.PlayModeUtil
local CardMessageManager = require("manager.cardmessage_manager")
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local stringutil = require('util.string_util')
local game_player_guide = require('package.public.model.gameBase.game_player_guide')

function HallModule:initialize(...)
    -- 开始初始化
    Module.initialize(self, "hall_view", "hall_model", ...)

    -- CardMessageManager.init()
end

-- 点击事件 因为效率的问题不能用C#中绑定Button的方式，
function HallModule:on_click(obj, arg)
    local _cmd = obj.name
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    if obj.transform.parent.parent == self.view.gameListParent then
        -- 没有联盟
        if self.modelData.leagueManger == nil or #self.modelData.leagueManger.leagueList == 0 then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                "您还没有联盟,请先加入联盟!")
            return
        end

        local gameType = tonumber(obj.transform.parent.name)
        if gameType ~= nil then

            if self.view.gameStateList[gameType] == 0 then
                local packagename = ""
                if Game_Data.GamePackageName[gameType] ~= nil then
                    packagename = Game_Data.GamePackageName[gameType]
                end

                local updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info(packagename)
                print("updateinfo size =" .. tostring(#updateinfo))
                if updateinfo ~= nil and #updateinfo > 0 then
                    print("new_update_package_version packagename=" .. tostring(packagename))
                    ModuleCache.PackageManager.new_update_package_version(packagename, function()
                        local data = {}
                        data.leagueData = self.modelData.leagueManger:GetDefaultLeague()
                        data.gameType = gameType
                        if data.leagueData ~= nil then
                            ModuleCache.ModuleManager.show_module("public", "leaguemain", data)
                            ModuleCache.ModuleManager.hide_module("public", "hall")
                        end
                    end)
                    return
                end

                local data = {}
                data.leagueData = self.modelData.leagueManger:GetDefaultLeague()
                data.gameType = gameType
                if data.leagueData ~= nil then
                    ModuleCache.ModuleManager.show_module("public", "leaguemain", data)
                    ModuleCache.ModuleManager.hide_module("public", "hall")
                end
                -- 牌九特殊处理
                -- elseif gameType == 1000 then
                -- ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips( "点击了牌九")
                -- ModuleCache.ModuleManager.show_module('public', 'pjcreateroom')
            else
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("游戏即将开放！")
            end
        end
    elseif obj == self.view.setButton then
        -- ModuleCache.ModuleManager.show_module('public', 'joinroom')
        ModuleCache.ModuleManager.show_module("public", "roomsetting")
    elseif obj == self.view.ruleButton then
        ModuleCache.ModuleManager.show_module("public", "lrule")
    elseif obj == self.view.noticeButton then
        ModuleCache.ModuleManager.show_module("public", "lnotice")
    elseif obj == self.view.createLeagueBtn then
        -- print("cancreatelg="..tostring(self.userInfo.cancreatelg))
        -- print("BasicSettings.notcreatelgtip="..tostring(BasicSettings.notcreatelgtip))
        -- if self.userInfo.cancreatelg == 0 then
        --     ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
        --                 BasicSettings.notcreatelgtip,
        --                 nil,
        --                 nil,
        --                 nil,
        --                 "确 定"
        --             )
        --     return
        -- end
        ModuleCache.ModuleManager.show_module("public", "createleague")
    elseif obj == self.view.joinLeagueBtn then
        ModuleCache.ModuleManager.show_module("public", "joinleague")
    elseif obj.transform.parent.gameObject == self.view.leagueItemParent then -- 进入联盟
        local index = tonumber(obj.name)
        if index ~= nil then

            if self.getedgamelist then
            else
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    "亲~等待游戏列表刷新完成~")
                return
            end

            local data = {}
            data.leagueData = self.modelData.leagueManger.leagueList[index]
            data.gameType = 0 -- 0代表全部
            if self.modelData.gameList then -- 游戏列表没有返回的时候不能打开大联盟
                ModuleCache.ModuleManager.show_module("public", "leaguemain", data)
                ModuleCache.ModuleManager.hide_module("public", "hall")
            end
        end
    elseif obj.transform.parent.parent.gameObject == self.view.leagueItemParent then
        if obj.name == "defaultBtn" then -- 设置默认联盟
            local index = tonumber(obj.transform.parent.name)
            local LeagueData = self.modelData.leagueManger.leagueList[index]
            if LeagueData ~= nil and LeagueData.isdefault == 0 then -- 当前不是默认
                PB_Message_Manager.SetDefaultC2S_Request(LeagueData.leagueid)
            end
        end
    elseif obj == self.view.leagueEnterBnt then
        local LeagueData = self.modelData.leagueManger.leagueList[1]
        if LeagueData ~= nil then
            local data = {}
            data.leagueData = LeagueData
            data.gameType = 0 -- 0代表全部
            ModuleCache.ModuleManager.show_module("public", "leaguemain", data)
            ModuleCache.ModuleManager.hide_module("public", "hall")
        end
    elseif obj == self.view.feedbackButton then
        ModuleCache.ModuleManager.show_module("public", "suggest")
    elseif obj == self.view.mailButton then
        self.view:EmailNoticeState(false)
        ModuleCache.ModuleManager.show_module("public", "mail")
    elseif obj == self.view.playerInfoButton then
        ModuleCache.ModuleManager.show_module("public", "lplayerinfo")
    elseif obj == self.view.tiePhoneButton then
        ModuleCache.ModuleManager.show_module("public", "tiephone")
    elseif obj == self.view.recordButton then
        ModuleCache.ModuleManager.show_module("public", "record")
    elseif obj == self.view.shopButton then
        ModuleCache.ModuleManager.show_module("public", "lstore")
    elseif obj == self.view.goldPanelButton then
        ModuleCache.ModuleManager.show_module("public", "lgoldlog")
    elseif obj == self.view.singleLeagueBG then
        local LeagueData = self.modelData.leagueManger.leagueList[1]
        if LeagueData ~= nil then
            local data = {}
            data.leagueData = LeagueData
            data.gameType = 0 -- 0代表全部
            ModuleCache.ModuleManager.show_module("public", "leaguemain", data)
            ModuleCache.ModuleManager.hide_module("public", "hall")
        end
    elseif obj == self.view.btnService then
        self:ShowCustomerService()
    elseif obj == self.view.btnShare then
        ModuleCache.ModuleManager.show_module("public", "share")
    elseif obj == self.view.goldrecordBtn then

        local chooselmlist = {}

        local LeagueList = self.modelData.leagueManger.leagueList

        local default = 1

        for i = 1, #LeagueList do
            if LeagueList[i].role == 1 or LeagueList[i].role == 2 then
                chooselmlist[default] = LeagueList[i]
                default = default + 1
            end
        end

        ModuleCache.ModuleManager.show_module("public", "goldrecord", chooselmlist)
    end
end

-- 显示
function HallModule:on_show(data)
    if AppData.ShowBigWinNews then
        ModuleCache.ModuleManager.show_module("public", "bigwinnews")
    end
    self.roomID = ModuleCache.PlayerPrefsManager.GetString(AppData.PLAYER_PERFS_KEY_ROOMID, "")
    if self.roomID ~= "" then

    end
    if self.modelData.userInfo == nil then
        self:GetUserInfoREST()
    else
        self:SetUserView()
    end

    self.getedgamelist = false

    self:GetGamelist()

    if not self.modelData.leagueManger then
        if PB_Message_Manager.LeagueListS2C_Data ~= nil then
            print("进入 大厅后 设置联盟列表")
            PB_Message_Manager.LeagueListC2S_Response(PB_Message_Manager.LeagueListS2C_Data)
        else
            print("进入 大厅后 请求联盟列表")
            PB_Message_Manager.LeagueListC2S_Request()
        end
    end

    if data ~= nil and data.justShow then
        return
    end

    if self.modelData.leagueManger then
        if self.isLeagueBack == nil or not self.isLeagueBack then
            self.modelData.leagueManger:JoinLeagueMainUi()
        end
        self.isLeagueBack = nil
    end
end

function HallModule:SetUserView(...)
    self.userInfo = self.modelData.userInfo
    self.view:ShowPlayerInfo(self.userInfo)
    self.view:TiePhoneState(self.modelData.userInfo.mobile)
    self:dispatch_package_event("Event_UpdateUsersInfo", self.userInfo)
end

-- 请求玩家信息
function HallModule:GetUserInfoREST()
    Util.GetRestResult("logininfo", nil, "", "", function(ret)
        local userInfo = ModuleCache.Json.decode(ret)
        -- print(stringutil.vardump(userInfo))
        self.userInfo = userInfo
        if userInfo.error_info == nil then
            self.modelData.userInfo = userInfo
            self:SetUserView()
        else
            if userInfo.error_info.code == "2001" then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                    userInfo.error_info.message, function()
                        self:GoToLogin()
                    end, nil, nil, "确 定")
            end
        end
    end)
end

-- 重新到登录界面
function HallModule:GoToLogin()
    ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_USERNAME, "")
    ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN, "")
    ModuleCache.PlayerPrefsManager.SetString(ModuleCache.AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN, "")
    ModuleCache.PlayerPrefsManager.SetString(AppData.PLAYER_PERFS_KEY_SERVERLIST, "")
    ModuleCache.PlayerPrefsManager.SetInt(AppData.PLAYER_LOGIN_TYPE, 0)

    ModuleCache.ModuleManager.show_module_only("public", "login")
end

-- 请求游戏类型
function HallModule:GetGamelist()
    Util.GetRestResult("gamelist", nil, "", "", function(ret)
        local gamelist = ModuleCache.Json.decode(ret)
        if gamelist.error_info == nil then
            self.modelData.gameList = gamelist
            local gamecount = #gamelist.game
            local gamepagecount = math.ceil(gamecount / 5)
            self.modelData.GameScoreConfig = {}
            for i = 1, gamepagecount do
                local authParams = string.format("pageindex=%s&pagesize=5", i)

                Util.GetRestResult("gamelist/gameinfo", nil, authParams, "", function(ret)
                    local gameinfo = ModuleCache.Json.decode(ret)
                    if gameinfo.error_info == nil then
                        self.modelData.SetGameScoreConfig(gameinfo)
                    else
                        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                            "亲~请重新刷新游戏列表", function()
                                self:GetGamelist()
                            end, nil, nil, "确 定")
                    end
                end)

            end

            self.view:HideGameList()
            self.view:ShowGameList(gamelist.game)
            self.getedgamelist = true
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                "亲~请重新刷新游戏列表", function()
                    self:GetGamelist()
                end, nil, nil, "确 定")
        end
    end, false)
end

--[[
    绑定模块间的消息传递(个人推送)
]]
function HallModule:on_model_event_bind()

    local fun = function(state)
        if state then
            self:begin_location()
        end
    end
    ApplicationEvent.subscibe_app_focus_event(fun)
    ApplicationEvent.unsubscibe_app_focus_event(fun)

end

function HallModule:on_module_event_bind()
    self:subscibe_package_event("Event_UpdatePlayer", function(eventHead, eventData) -- 刷新玩家信息
        self:GetUserInfoREST()
        self.view:TiePhoneState(self.modelData.userInfo.mobile)
    end)

    PB_Message_Manager.LeagueListS2C = function(data)
        self:LeagueListS2C_Response(data)
    end

    PB_Message_Manager.SetDefaultC2S = function(data)
        self:SetDefaultC2S_Response(data)
    end

    PB_Message_Manager.LeagueRefresh = function(data)
        self:LeagueRefresh_Cast(data)
    end

    PB_Message_Manager.LeagueKickout = function(data)
        self:LeagueKickout_Cast(data)
    end

    PB_Message_Manager.GoldRefresh = function(data)
        self:GoldRefresh_Cast(data)
    end

    PB_Message_Manager.RedMessage = function(data)
        self:EmailNotice_Cast(data)
    end

end

-- 点击广告
function HallModule:AdBt_Event(number)
    if self.view.adUrlList[number] ~= nil and self.view.adUrlList[number] ~= "" then
        UnityEngine.Application.OpenURL(self.view.adUrlList[number])
    end
end

-- 联盟列表返回
function HallModule:LeagueListS2C_Response(LeagueListS2C)
    print("联盟列表返回")
    if self.modelData.leagueManger == nil then
        print("LeagueListS2C_Response=====")
        self.modelData.leagueManger = (require("package/public/model/league/league_manger")):new()
    end

    self.modelData.leagueManger:InitLeagueList(LeagueListS2C.item)
    self:ShowLeagueList()

    if game_player_guide.CheckHasGuide(game_player_guide.guide_functionenum.league_join) then
        game_player_guide.SetHasGuide(game_player_guide.guide_functionenum.league_join)
        self.modelData.isShowLeagueNewer = true
        local login = ModuleCache.ModuleManager.get_module("public", "login")
        if login.BindName ~= nil and login.BindName ~= "" then
            PB_Message_Manager.JoinLeagueC2S_Request(tonumber(login.BindName))
            ModuleCache.GameSDKInterface:CopyToClipboard(" ") -- 清空剪切板 防止重复发送
        else
            if LeagueListS2C.item == nil or #LeagueListS2C.item == 0 then
                ModuleCache.ModuleManager.show_module("public", "leaguenewer")
            end
        end
    end
end

-- 显示联盟
function HallModule:ShowLeagueList()
    -- 没有联盟
    if #self.modelData.leagueManger.leagueList == 0 then
        self.view:ShowNoLeaguePart()
    elseif #self.modelData.leagueManger.leagueList == 1 then
        self.view:ShowSingleLeaguePart(self.modelData.leagueManger.leagueList[1])
    else
        self.view:ShowLeagueList(self.modelData.leagueManger.leagueList)
    end

    self.view:ShowGoldRecordBtn(self.modelData.leagueManger.leagueList)
end

-- 单个联盟刷新
function HallModule:LeagueRefresh_Cast(data)
    self.modelData.leagueManger:UpdateLeague(data)
    self:ShowLeagueList()
end

-- 设置联盟
function HallModule:SetDefaultC2S_Response(leagueID)
    self.modelData.leagueManger:SetDefaultLeague(leagueID)

    -- 刷新界面
    self.view:ShowLeagueList(self.modelData.leagueManger.leagueList)
end

function HallModule:on_update(obj, arg)
    self.view:on_update(obj, arg)
end

function HallModule:LeagueKickout_Cast(data)
    -- HelpFun.LogMain("被踢出联盟 =  ".. stringutil.vardump(data))
    if data.id1 == 0 then
        local desLeague = self.modelData.leagueManger:GetLeagueNode(data.id2)
        local str = string.format("您已被踢出<%s>联盟", desLeague.name)
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(str, nil, nil, nil, "确 定")
        PB_Message_Manager.LeagueListC2S_Request()
        if ModuleCache.ModuleManager.module_is_active("public", "leaguemain") then
            ModuleCache.ModuleManager.hide_module("public", "leaguemain")
            ModuleCache.ModuleManager.show_module("public", "hall")
        end
    end

end

function HallModule:GoldRefresh_Cast(data)
    -- HelpFun.LogMain("刷新金币 =  ".. stringutil.vardump(data))
    self.modelData.userInfo.goldyb = data.msg
    self.view:RefreshGold(self.modelData.userInfo)
    self:dispatch_package_event("Event_UpdateGold", "")
end

function HallModule:EmailNotice_Cast(data)
    -- HelpFun.LogMain( "邮件红点打开吗?  " .. stringutil.vardump(data))
    for i = 1, #data.item do
        if data.item[i].type == 1 then
            if data.item[i].rednum == 0 then
                self.view:EmailNoticeState(false)
            else
                self.view:EmailNoticeState(true)
            end
        elseif data.item[i].type == 2 then
            local info = {}
            info.rednum = data.item[i].rednum
            info.para = data.item[i].para
            self:dispatch_package_event("Event_ApplyNotice", info)
        end
    end
end

-- 显示客服链接
function HallModule:ShowCustomerService(kfcode)
    if kfcode == nil then
        kfcode = BasicSettings.kf_hall_id
    end
    local param = string.format('f=%s&uid=%s&name=%s&avatar=%s', kfcode, self.userInfo.id,
                      stringutil.encodeURI(self.userInfo.id .. "(" .. self.userInfo.nickname .. ")"),
                      stringutil.encodeURI(self.userInfo.customface))
    UnityEngine.Application.OpenURL(BasicSettings.kf_url_head .. "&" .. param)
end

return HallModule
