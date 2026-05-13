

local class = require("lib.middleclass")
local GameBaseRoom = class('gameBaseRoom')
local ModuleCache = ModuleCache
local Room_Request_Data = require('package.public.model.Room_Request_Data')

function GameBaseRoom:initialize(userID, roomInfo)
    self.roomId = roomInfo.roomId --房间ID
    self.masterUid = roomInfo.masterUid --房主ID
    self.chatRoomId = roomInfo.chatRoomId --聊天室ID
    self.playTypeJson = roomInfo.playType.playTypeJson  --玩法信息 Json格式 
    self.roomState = roomInfo.roomState --房间状态  0.未开始 1.等待准备 2.已准备 3.已开始 4.结算中 5.已结算
    self.startState = roomInfo.startState --游戏开始之后的状态    0.不用管  1.打牌中 2.票分 3.换三张
    self.guildId = roomInfo.guildId --俱乐部ID
    self.guildName = roomInfo.guildName --俱乐部名字
    self.roundInfo = roomInfo.roundInfo  --局信息
    self.isJuLeBuRoom = roomInfo.isJuLeBuRoom -- 是否俱乐部房间
    self.createTime = roomInfo.createTime --创建时间
    self.selfSeatIndex = 0
    self.currRound = 0 --当前局数
    self.selfUserID = userID

    local rule = ModuleCache.Json.decode(self.playTypeJson)
    self:InitRule(rule)
    
    self.playerList = {}

    --初始化玩家
    for i = 1, #roomInfo.userInfo do
        self:AddPlayer(roomInfo.userInfo[i])
        if roomInfo.userInfo[i].uid == userID then
            self.selfSeatIndex = roomInfo.userInfo[i].seatIndex
        end
    end
end

--字类去实现
function GameBaseRoom:AddPlayer()

end

function GameBaseRoom:RemovePlayer(playerIndex)
    self.playerList[playerIndex] = nil
end

--设置玩家状态
function GameBaseRoom:SetPlayerState(playerIndex, state)
    local player = self.playerList[playerIndex]
    if player ~= nil then
        player:SetState(state)
    end
end

--设置玩家分数
function GameBaseRoom:SetPlayerScore(playerIndex, score)
    local player = self.playerList[playerIndex]
    if player ~= nil then
        player:SetScore(score)
    end
end

--设置房间状态
function GameBaseRoom:SetRoomState(state)
    self.roomState = state
end

--设置局数
function GameBaseRoom:SetCurrRound(round)
    if round == nil then
        return
    end
    self.currRound = round
end

function GameBaseRoom:InitRule(rule)
    self.round = rule.round -- 总局数
    self.playNum = rule.playNum --玩家人数
    self.playTypeName = rule.playTypeName --玩法名字
end

function GameBaseRoom:GetGameName()
    if self.playTypeName == Room_Request_Data.GameType.DDZ then
        return "斗地主"
    elseif  self.playTypeName == Room_Request_Data.GameType.RunFast then
        return "跑得快"
    elseif  self.playTypeName == Room_Request_Data.GameType.ShuangKou then
        return "双扣"
    end
end

function GameBaseRoom:RuleInfo()
    return ""
end

return  GameBaseRoom