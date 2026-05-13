local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local totalsummary_module = class("totalsummary_module", ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
local cuocard = require("package.public.model.poker.cuocard")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')
local Time = Time

function totalsummary_module:initialize(...)
    ModuleBase.initialize(self, "totalsummary_view", "totalsummary_model", ...)
end

function totalsummary_module:on_show(data)
    self.mdata = data
    self.view:refresh_view(data.TotalSummary, data.roomInfo)
    self.lastpressbtntime = 0
    cuocard:hide()
end

function totalsummary_module:on_model_event_bind()
end

function totalsummary_module:on_module_event_bind()
end

------------------------------------------

------------------------------------------------------

function totalsummary_module:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    --HelpFun.LogMain(obj.name)

    if obj == self.view.exitButton then
        CardMessageManager.DestroyAllTable()
        PB_Message_Manager.GameType = nil
        local leagueModule = ModuleCache.ModuleManager.get_module("public", "leaguemain")
        if leagueModule ~= nil and leagueModule.data ~= nil then
            leagueModule.data.gameType = leagueModule.gameType
            leagueModule.data.childGameType = leagueModule.childGameType
            leagueModule:show(leagueModule.data)
        else    --联盟没打开就显示大厅
            local data = {}
            data.justShow = true
            ModuleCache.ModuleManager.show_module("public", "hall", data)
        end
        ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
    elseif obj == self.view.againButton.gameObject then
        local timestamp = os.time()
        if timestamp - self.lastpressbtntime >= 1  then
            self.lastpressbtntime = Time:GetTimestamp()
            self.view:AgainGame(self.mdata)
        else
            ModuleCache.ModuleManager.show_public_module_textprompt()
                :show_center_tips("操作太快了")
        end
    elseif obj == self.view.closemoreinfobtn then
		self.view:Closemoreinfo()
	elseif obj.name == "btn_more" then
		self.view:ClickMoreinfobtn(obj)
    end
end

local isPress = false
local presstime = 0
local hideview = false
local pressObj = nil

function totalsummary_module:on_press(obj, arg)
    pressObj = obj
end

function totalsummary_module:on_press_up(obj, arg)
end

function totalsummary_module:on_update(obj, arg)
    if UnityEngine.Input.GetMouseButtonDown(0) then
        isPress = true
        presstime = Time.realtimeSinceStartup
    elseif UnityEngine.Input.GetMouseButton(0) then
        if pressObj == self.view.backbtn and Time.realtimeSinceStartup - presstime > 0.5 and not hideview then
            self.view:HideWnd()
            hideview = true
        end
    elseif UnityEngine.Input.GetMouseButtonUp(0) then
        isPress = false
        if hideview then
            hideview = false
            self.view:ShowWnd()
        end
    end
end

return totalsummary_module
