

local class = require("lib.middleclass")
local Model = require('package.public.model.gameBase.game_room_base')
local Poker = require('package.public.model.poker.poker')
local PokerRoom = class('pokerRoom', Model)
local ModuleCache = ModuleCache

function PokerRoom:initialize(userID, roomInfo)
    Model.initialize(self, userID, roomInfo)

    self.diPai = {} --底牌

end

function PokerRoom:InitRule(rule)
    Model.InitRule(self, rule)
    self.difenBeans = rule.difenBeans --底分豆子
end

--设置某个玩家的手牌
function PokerRoom:SetPlayerPoker(playerIndex, shouPai)
    local player = self.playerList[playerIndex]
    if player ~= nil then
        player:InitPokers(shouPai)
    end
end

--删除牌
function PokerRoom:DelPlayerPoker(playerIndex, pais)
    local player = self.playerList[playerIndex]
    if player ~= nil then
        player:DelPokers(pais)
    end
end

--设置某个玩家的上一次出的牌
function PokerRoom:SetPlayerOutPoker(playerIndex, lastPai, paiXing)
    local player = self.playerList[playerIndex]
    if player ~= nil then
        player:SetOutPokers(lastPai, paiXing)
    end
end

--设置玩家剩余的牌数
function PokerRoom:SetPlayerPaiCount(playerIndex, count)
    local player = self.playerList[playerIndex]
    if player ~= nil then
        player:SetPaiCount(count)
    end
end

--设置玩家剩余的牌数
function PokerRoom:ReducePlayerPaiCount(playerIndex, count)
    local player = self.playerList[playerIndex]
    if player ~= nil then
        player:ReducePaiCount(count)
    end
end

--设置房间底牌
function PokerRoom:SetDiPai(diPai)

    self.diPai = {} 
    
    if diPai == nil then
        return
    end
    for i = 1, #diPai do
        local poker = Poker:new(diPai[i].id)
        self.diPai[i] = poker
    end
end

return  PokerRoom