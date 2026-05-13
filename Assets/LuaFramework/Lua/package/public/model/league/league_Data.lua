local class = require("lib.middleclass")
local LeagueData = class('LeagueData')
local ModuleCache = ModuleCache
local json = require("cjson")

function LeagueData:initialize(LeagueS2C)
    self:SetLeagueBaseInfo(LeagueS2C)
    self.childGameSelectList = {}
end

function LeagueData:SetLeagueBaseInfo(LeagueS2C)
    self.leagueid = LeagueS2C.leagueid
    self.name = LeagueS2C.name
    self.onlinenum = LeagueS2C.onlinenum
    self.maxnum = LeagueS2C.maxnum
    self.isdefault = LeagueS2C.isdefault
    self.role = LeagueS2C.role
    self.ismanage = LeagueS2C.ismanage
    self.invitationcode = LeagueS2C.invitationcode
    self.icon = LeagueS2C.icon
    self.privilege = json.decode(LeagueS2C.privilege)
    self.maxteafee = LeagueS2C.maxteafee
    self.minteafee = LeagueS2C.minteafee
    self.point = LeagueS2C.point
    self.iaddmember = LeagueS2C.iaddmember
end

function LeagueData:GetChildSelect(gameType)
    local temp = self.childGameSelectList[gameType]
    if temp then
        return temp
    end
    return 1
end

function LeagueData:SetChildSelect( gameType, childIndex)
    self.childGameSelectList[gameType] = childIndex
end

return  LeagueData