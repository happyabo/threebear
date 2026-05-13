

local class = require("lib.middleclass")
local Model = require('package.public.model.gameBase.game_player_base')
local Poker = require('package.public.model.poker.poker')
local PokerPlayer = class('pokerPlayer', Model)

function PokerPlayer:initialize(userInfo)
    Model.initialize(self, userInfo)
    self.handPokerList = {} --玩家手牌
    self.paiCnt = 0 --玩家剩余牌数
    self.outPaiList = {} --玩家打的牌
    self.paiXing = 0 --牌型
end

--初始化手牌
function PokerPlayer:InitPokers(shouPai)
    if shouPai == nil then
        return
    end

    self.handPokerList = {}
    for i = 1, #shouPai do
        local poker = Poker:new(shouPai[i].id)
        self.handPokerList[i] = poker
    end
    self:SorPoker(self.handPokerList)
end

--增加牌
function PokerPlayer:AddPokers(pais)
    local len = #self.handPokerList
    for i = 1, #pais do
        local poker = Poker:new(pais[i].id)
        self.handPokerList[len + i] = poker
    end
    self:SorPoker(self.handPokerList)
end

--排序
function PokerPlayer:SorPoker(sortTabel)
    table.sort( sortTabel, function ( a, b)

        if a.num == b.num then
            return a.color > b.color
        end

        return a.num > b.num
    end )
end

--设置剩余牌数
function PokerPlayer:SetPaiCount(count)
    if count == nil then
        return
    end
    self.paiCnt = count
end

--设置剩余牌数
function PokerPlayer:ReducePaiCount(count)
    self.paiCnt  = self.paiCnt - count
end

--打出的牌
function PokerPlayer:SetOutPokers(outPais, paiXing)
    if outPais == nil then
        return
    end

    self.paiXing = paiXing
    self.outPaiList = {}
    for i = 1, #outPais do
        local poker = Poker:new(outPais[i].id)
        self.outPaiList[i] = poker
    end

    self:SorPoker(self.outPaiList)
end

--删除牌
function PokerPlayer:DelPokers(pais)
    if pais == nil then
        return 
    end

    for i = 1, #pais do
        self:DelPoker(pais[i])
    end
end

--删除单个牌
function PokerPlayer:DelPoker(pai)
    if pai == nil then
        return 
    end

    for i = 1, #self.handPokerList do
        if self.handPokerList[i].id == pai then
            table.remove( self.handPokerList, i)
            return
        end
    end
end

--得到提示的牌
function PokerPlayer:GetPromptPoker(pais)
    local paidsIndexList = {}
    for i = 1, #pais do
       for j = 1, #self.handPokerList do
            if pais[i].id == self.handPokerList[j].id then
                local isHave = false
                --之前包含过
                for k,v in pairs(paidsIndexList) do
                    if v == j then
                        isHave = true
                        break
                    end
                end

                if isHave == false then
                    table.insert(paidsIndexList, j)
                    break
                end
               
            end
       end
    end
    return paidsIndexList
end

return  PokerPlayer