

local class = require("lib.middleclass")
local Model = require('package.public.model.poker.poker_room')
local DouDiZhuRoom = class('douDiZhuRoom', Model)
local Player = require('package.doudizhu.model.doudizhu_player')
local ModuleCache = ModuleCache
local Game_Base_Data = require('package.public.model.gameBase.game_base_data')
local DouDiZhu_Static_Data = require('package.doudizhu.model.doudizhu_static_data')

function DouDiZhuRoom:initialize(userID, roomInfo)
    Model.initialize(self, userID, roomInfo)
    self.beiShu = 1 --当局倍数
    self.diZhuIndex = 0 --地主的位置
end

function DouDiZhuRoom:InitRule(rule)
    Model.InitRule(self, rule)
    self.fapaiMode = rule.fapaiMode -- 发牌模式
    self.dizhuMode = rule.dizhuMode --叫地主模式
    self.chupaiMode = rule.chupaiMode --出牌模式
    self.timesLimit = rule.timesLimit --封顶倍数
end

--实例化玩家
function DouDiZhuRoom:AddPlayer(userInfo)
    local player = Player:new(userInfo) --初始化本人
    self.playerList[userInfo.seatIndex] = player
end

--设置倍数
function DouDiZhuRoom:SetBeiShu(beiShu)
    if beiShu ~= nil then
        self.beiShu = beiShu
    end
end

--设置地主 该玩家是地主其它玩家是农民
function DouDiZhuRoom:SetPlayerDiZhu(playerIndex)
    self.diZhuIndex = playerIndex
    for i = 1, #self.playerList do
        if self.playerList[i].seatIndex == playerIndex then
            self.playerList[i]:SetDiZhuFlag(true)
            self.playerList[i]:SetPaiCount(DouDiZhu_Static_Data.PlayerCardCount + 3)
        else
            self.playerList[i]:SetDiZhuFlag(false)
            self.playerList[i]:SetPaiCount(DouDiZhu_Static_Data.PlayerCardCount)
        end
    end
end

--断线重连数据
function DouDiZhuRoom:RoomConnectPlayerInfo(userInfo)
    for i = 1, #userInfo do
        local player = self.playerList[userInfo[i].seatId]
        if player ~= nil then
            player:SetScore(userInfo[i].totalJiFen)
            

            if self.roomState == Game_Base_Data.Room_State.Already_Start then --牌局中
               player:SetPaiCount(userInfo[i].paiCnt)
               player:SetOutPokers(userInfo[i].lastPai, userInfo[i].paiXing)
               player:SetDiZhuFlag(userInfo[i].isDiZhu)
               
            end
        end
      
    end
end

--规则描述
function DouDiZhuRoom:RuleInfo()
    local des = Model.GetGameName(self) .. "." .. self.playNum .. "人房." .. (self.fapaiMode == 1 and "随机发牌" or "不洗牌") .. "." 
    .. (self.dizhuMode == 1 and "首局随机" or "每局随机") .. "."
    .. (self.chupaiMode == 1 and "超时不出牌" or "超时自动出牌") .. ".封顶倍数" .. self.timesLimit
    return des
end

--打完一小局重置一些信息
function DouDiZhuRoom:ResetLast()
    self.beiShu = 1
end

return  DouDiZhuRoom