

local class = require("lib.middleclass")
local GameBasePlayer = class('gameBasePlayer')


function GameBasePlayer:initialize(userInfo)
    self.uid = userInfo.uid --玩家ID
    self.isOnline = userInfo.isOnline --玩家状态
    self.headimg = userInfo.headimg --头像
    self.nickname = userInfo.nickname  --玩家昵称
    self.sex = userInfo.sex --普通用户性别，1为男性，2为女性
    self.stariptState = userInfo.ip --玩家IP
    self.seatIndex = userInfo.seatIndex --座位
    self.state = userInfo.state --0 :未准备  1:已准备，2.票分中 3:牌局中 4: 牌局已结束
    self.score = 0 --积分
end

function GameBasePlayer:SetState(state)
    self.state = state
end

function GameBasePlayer:SetScore(score)
    self.score = score
end

return  GameBasePlayer
