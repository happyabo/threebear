

local class = require("lib.middleclass")
local Poker = class('poker')

function Poker:initialize(id)
    self.id = id
    self:InitPokerse()
end

function Poker:InitPokerse()
    -- 花色 1方 2梅 3红 4黑 5癞
    -- 大小 14:A牌   15:2牌
    self.color = math.floor( self.id / 100 ) 
    self.num = math.fmod(self.id, 100)
end

--图片名字
function Poker:GetSpriteName()
    return "poker_".. self.color .."_" .. self.num
end

return  Poker