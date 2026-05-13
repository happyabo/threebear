

local class = require("lib.middleclass")
local Model = require('package.public.model.poker.poker_player')
local DouDiZhuPlayer = class('douDiZhuPlayer', Model)

function DouDiZhuPlayer:initialize(userInfo)
    Model.initialize(self, userInfo)
    self.isDiZhu = false
end

--设置是否是地主
function DouDiZhuPlayer:SetDiZhuFlag(isDiZhu)
    if isDiZhu == nil then
        self.isDiZhu = false
    else
        self.isDiZhu = isDiZhu
    end
  
end

return  DouDiZhuPlayer