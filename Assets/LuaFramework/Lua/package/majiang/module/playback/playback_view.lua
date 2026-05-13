local packageHead       = "package.majiang.module."
require(packageHead .. "tablebase.mjconfig")
local ViewBase          = require("core.mvvm.view_base")
local ModuleCache       = ModuleCache
local class             = require("lib.middleclass")
local list              = require("list")
local Manager           = require("package.public.module.function_manager")
local PlaybackView      = class('tableBaseModule', ViewBase)
local Time              = UnityEngine.Time
local TableManager      = TableManager
local GetComponentWithPath = ModuleCache.ComponentUtil.GetComponentWithPath
local ComponentTypeName = ModuleCache.ComponentTypeName
local GameSDKInterface  = ModuleCache.GameSDKInterface
local audioMusic        = ModuleCache.SoundManager.audioMusic
local string            = string
local json              = ModuleCache.Json
local AssetBundleName = "majiang/module/playback/mj_playback.prefab"
local AssetName = "MJ_Playback"

function PlaybackView:initialize(...)
    ViewBase.initialize(self, AssetBundleName, AssetName, 2)
    self:Init()
end

--初始化
function PlaybackView:Init()
    self.btnReback = GetComponentWithPath(self.root, "buttons/bg/reback", ComponentTypeName.Button)
    self.btnSlow = GetComponentWithPath(self.root, "buttons/bg/slow", ComponentTypeName.Button)
    self.btnPause = GetComponentWithPath(self.root, "buttons/bg/pause", ComponentTypeName.Button)
    self.btnContinue = GetComponentWithPath(self.root, "buttons/bg/continue", ComponentTypeName.Button)
    self.btnQucik = GetComponentWithPath(self.root, "buttons/bg/quick", ComponentTypeName.Button)
    self.btnExit = GetComponentWithPath(self.root, "buttons/bg/exit", ComponentTypeName.Button)

    self.txtSpeed = GetComponentWithPath(self.root, "txt/speed", ComponentTypeName.Text)
    self.txtStep = GetComponentWithPath(self.root, "txt/step", ComponentTypeName.Text)

    self.txtSpeed.text = "1x倍速"
    self.txtStep.text = "步骤："

    self.nCurMsgIndex = 0
    self.bPause = false
    self.curTimeScale = 1
    UnityEngine.Time.timeScale = 1
    self:BindEvent()
end

--绑定事件
function PlaybackView:BindEvent()
    ModuleCache.FunctionManager.SetButtonEvent(self.btnReback, handler(self, self.OnClick_Reback))
    ModuleCache.FunctionManager.SetButtonEvent(self.btnSlow, handler(self, self.OnClick_Slow))
    ModuleCache.FunctionManager.SetButtonEvent(self.btnPause, handler(self, self.OnClick_Pause))
    ModuleCache.FunctionManager.SetButtonEvent(self.btnContinue, handler(self, self.OnClick_Continue))
    ModuleCache.FunctionManager.SetButtonEvent(self.btnQucik, handler(self, self.OnClick_Quick))
    ModuleCache.FunctionManager.SetButtonEvent(self.btnExit, handler(self, self.OnClick_Exit))
end

--重新开始事件
function PlaybackView:OnClick_Reback( )
    ModuleCache.FunctionManager.PlayBtnSound()

    --隐藏小结算
    ModuleCache.ModuleManager.hide_module("majiang", "smallsummary")
    ModuleCache.ModuleManager.hide_module("majiang", "smallsummary_yqmj")

    self:StopPlayback()
    self:StartPlayback()
end

--慢放事件
function PlaybackView:OnClick_Slow()
    ModuleCache.FunctionManager.PlayBtnSound()
    if UnityEngine.Time.timeScale > 0.9 then    --最小是0.5倍速
        self:SetTimeScale(UnityEngine.Time.timeScale / 2)
    end
end

--暂停事件
function PlaybackView:OnClick_Pause( )
    ModuleCache.FunctionManager.PlayBtnSound()
    self.bPause = true
    self:SetAniSpeed(0)
    self.btnPause.gameObject:SetActive(false)
    self.btnContinue.gameObject:SetActive(true)
end

--继续事件
function PlaybackView:OnClick_Continue( )
    ModuleCache.FunctionManager.PlayBtnSound()
    self.bPause = false
    self:SetAniSpeed(1)
    UnityEngine.Time.timeScale = self.curTimeScale
    self.btnPause.gameObject:SetActive(true)
    self.btnContinue.gameObject:SetActive(false)
end

--快进事件
function PlaybackView:OnClick_Quick( )
    ModuleCache.FunctionManager.PlayBtnSound()
    if UnityEngine.Time.timeScale < 8.1 then    --最快是16倍速
        self:SetTimeScale(UnityEngine.Time.timeScale * 2)
    end
end

--设置动画的速度
function PlaybackView:SetAniSpeed(value)
    for i=1,4 do
        local ani = self.mjTable.view.objDirect[i]:GetComponent("Animator")
        ani.speed = value
    end
    local ani = self.mjTable.view.objTarArr.transform:Find("MJ_Jt"):GetComponent("Animator")
    ani.speed = value
end

--退出事件
function PlaybackView:OnClick_Exit()
    ModuleCache.FunctionManager.PlayBtnSound()

    ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel("是否确定退出牌局回放？", 
		function()
			ModuleCache.ModuleManager.destroy_package("majiang")
            UnityEngine.Time.timeScale = 1
		end , nil)
    
end

--设置倍速
function PlaybackView:SetTimeScale(times)
    self.curTimeScale = times
    if not self.bPause then
        UnityEngine.Time.timeScale = times
    end
    self.txtSpeed.text = tostring(UnityEngine.Time.timeScale) .. "x倍速"
end

--设置回放数据
function PlaybackView:SetPlaybackData(msg, param)
    self.msgList = msg
    self.param = param
end

--开始回放
function PlaybackView:StartPlayback()
    self.mjTable = ModuleCache.ModuleManager.get_module("majiang", "table")
    self.mjTable.isPlayback = true
    self.mjTable.myPCode = "east"
    self.mjTable.view:ClearTable()
    self.root:SetActive(true)
    self.nCurMsgIndex = 1
    self.nStepCount = #self.msgList
    self.corouPlayback = self:start_lua_coroutine(function()
        while self.msgList[self.nCurMsgIndex] ~= nil do
            self.txtStep.text = string.format("步骤：%d/%d", self.nCurMsgIndex, self.nStepCount)
            local msg = self.msgList[self.nCurMsgIndex]
            if msg ~= nil and msg ~= "" then
                local data = ModuleCache.Json.decode(msg)
                EventSystem.FireEventListener(data.id, msg)
                self:WaitForNext(data)
                while self.bPause do    --暂停时无限等待
                    coroutine.wait(0.2)
                end
                UnityLogBlue("回放派发消息 self.nCurMsgIndex = " .. tostring(self.nCurMsgIndex))
            end
            self.nCurMsgIndex = self.nCurMsgIndex + 1
        end
    end)
end

PlaybackView.WaitTime = {}
PlaybackView.WaitTime[2108] = "ActionFire"
PlaybackView.WaitTime[2114] = "DicesStatus"
PlaybackView.WaitTime[2134] = "WaitingPlayer"
PlaybackView.WaitTime[2135] = "LeqCardsResult"
PlaybackView.WaitTime[2138] = "ActionFire"
PlaybackView.WaitTime[2141] = "DicesStatus"

function PlaybackView:WaitForNext(data)
    if self.WaitTime[data.id] ~= nil then
        local time = self.WaitTime[data.id]
        if time ~= nil then
            time = self.param[time]
            coroutine.wait(tonumber(time) / 1000)
        else
            coroutine.wait(0)
        end
    else
        coroutine.wait(0)
    end
end

--停止
function PlaybackView:StopPlayback( )
    if self.corouPlayback ~= nil then
        self:stop_lua_coroutine(self.corouPlayback)
        self.corouPlayback = nil
    end
end


return PlaybackView