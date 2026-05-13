local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")

--- @class LeagueRoomModule : Module
--- @field view HallView
--- @field hallView HallView
--- @field hallModel HallModel
--- @field model HallModel
local LeagueRoomModule = class("LeagueRoomModule", Module)
local json = require("cjson")

---@type JumpManager
local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance

local Room_Request_Data = require("package.public.model.Room_Request_Data")
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")

local DOTweenTool = require("package.public.model.DOTweenTool")
local stringutil = require("util.string_util")

function LeagueRoomModule:initialize(...)
    -- 开始初始化
    Module.initialize(self, "leagueroom_view", "leagueroom_model", ...)
end

-- 点击事件 因为效率的问题不能用C#中绑定Button的方式，
function LeagueRoomModule:on_click(obj, arg)
    local _cmd = obj.name
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    if obj.transform.parent.gameObject == self.view.gameListParent then --大游戏选择
        local gameType = tonumber(obj.name)
        if gameType then
            self.gameType = gameType
            self.view:ShowSelectIcon(gameType)
            self.view:ShowGameType(gameType)
        end
    elseif obj == self.view.closeButton then
        DOTweenTool.UICloseShake(
            self.view.root.transform,
            function()
                ModuleCache.ModuleManager.hide_module("public", "leagueroom")
            end,
            self.view.bgobj
        )
    elseif obj.transform.parent == self.view.SSSChildGameTypeParent then --十三水的子游戏选择
        local index = tonumber(obj.name)
        if index then
            self.view:ShowSSSChildGameIcon(index)
        end
    elseif obj.transform.parent == self.view.DouNiuChildGameTypeParent then --斗牛的子游戏选择
        local index = tonumber(obj.name)
        if index then
            self.view:ShowNouNiuChildGameIcon(index)
        end
    elseif obj.transform.parent == self.view.ZJHChildGameTypeParent then --炸金花的子游戏选择
        local index = tonumber(obj.name)
        if index then
            self.view:ShowZJHChildGameIcon(index)
        end
    elseif obj.transform.parent == self.view.PDKChildGameTypeParent then --跑得快的子游戏选择
        local index = tonumber(obj.name)
        if index then
            self.view:ShowPDKChildGameIcon(index)
        end  
    elseif obj == self.view.CreateRoomBtn then
        self:CreateLeagueRoom(0)
    elseif obj == self.view.CreateSRoomBtn then
        self:CreateLeagueRoom(1)
    elseif obj == self.view.setteaBtn then
        local msg={}
        msg.onfinish=function (  )
            self.view.chaShuiTxt.text=ModuleCache.PlayerPrefsManager.GetString("TeaNum", "5")
        end
        msg.minteafee =self.leagueData.minteafee
        msg.maxteafee =self.leagueData.maxteafee
        ModuleCache.ModuleManager.show_module("public", "leaguetea",msg) 
    elseif obj.transform.parent  and  obj.transform.parent.parent and obj.transform.parent.parent.gameObject==self.view.ZJHGaojiToggleRoot then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~此选项不可更改~')
    end
end

--显示
function LeagueRoomModule:on_show(data)
    self.leagueData = data.leagueData
    self.gameType = data.gameType
    if self.gameType == nil or self.gameType == 0 then
        self.gameType = Room_Request_Data.GameType.SSS
    end
    self.view:InitChildGame(self.modelData)
    self.view:HideGameList()
    self.view:ShowGameList(self.modelData.gameList.game)
    self.view:ShowSelectIcon(self.gameType)
    self.view:ShowGameType(self.gameType)
    self:UpShowGametype(self.gameType)

    self.view.chaShuiPrompt.text = "茶水费需设定在" .. self.leagueData.minteafee .. "%~" .. self.leagueData.maxteafee .. "%之间"
    self.view.chaShuiTxt.text=ModuleCache.PlayerPrefsManager.GetString("TeaNum", "5")
    DOTweenTool.UIOpenShake(
        self.view.root.transform,
        function()
        end,
        self.view.bgobj
    )
end

function LeagueRoomModule:UpShowGametype(gameType)

    local index=self.modelData.GetGameIndex(gameType)
    if index then
        self.view.gameListParentRec.anchoredPosition3D=Vector3.New(0,(index-1)*108,0) 
    else
        self.view.gameListParentRec.anchoredPosition3D=Vector3.New(0,0,0) 
    end
end




--[[
    绑定模块间的消息传递(个人推送)
]]
function LeagueRoomModule:on_model_event_bind()
end

function LeagueRoomModule:on_module_event_bind()
end

--创建桌子
function LeagueRoomModule:CreateLeagueRoom(ispri)
    local msg = {}
    msg.leagueid = self.leagueData.leagueid
    msg.num = self.view:GetDeskNum(self.gameType)
    msg.gameid = self.gameType
    msg.subgameid = self.view:GetChildGameType(self.gameType)
    msg.ispri = ispri
    local op = self.view:GetGameRule(self.gameType)
    if op.outchip>op.inchip/2 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~踢出分不能高于准入分的50%哦~")
        return
    end

    msg.op = json.encode(op)
    msg.desc = self.view:GetDeskDes(self.gameType)

    PB_Message_Manager.CreateTableC2S_Request(msg)
end



function LeagueRoomModule:on_hide()
self.view:on_hide()
end


return LeagueRoomModule
