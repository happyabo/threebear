local class = require("lib.middleclass")
local LeagueManger = class('LeagueManger')
local ModuleCache = ModuleCache
local LeagueData = require('package.public.model.league.league_Data')

function LeagueManger:initialize()
   self.isRequest = false
   self.OnLeagueBroadCast = nil
end

function LeagueManger:InitLeagueList(itmes)
    self.leagueList = {}
    if itmes and #itmes > 0 then
        for i = 1, #itmes do
            self:AddLeague(itmes[i], i)
        end
    end
end

--创建单个联盟
function LeagueManger:AddLeague(LeagueS2C, key)
    if self.leagueList[key] then
        self.leagueList[key]:SetLeagueBaseInfo(LeagueS2C)
    else
        self.leagueList[key] = LeagueData:new(LeagueS2C)
    end
   
end

--设置默认联盟
function LeagueManger:SetDefaultLeague(leagueID)
    for i = 1, # self.leagueList do
        if self.leagueList[i].leagueid == leagueID then
            self.leagueList[i].isdefault = 1
        else
            self.leagueList[i].isdefault = 0
        end
    end

    self:SorLeagueList()
end

--排序
function LeagueManger:SorLeagueList()
    table.sort( self.leagueList, function ( a, b)
        return a.isdefault > b.isdefault
    end )
end

--得到默认联盟
function LeagueManger:GetDefaultLeague()
    for i = 1, # self.leagueList do
       if self.leagueList[i].isdefault == 1 then
            return self.leagueList[i]
       end
    end
    return self.leagueList[1]
end

--得到某个联盟
function LeagueManger:GetLeagueNode( id)
    for i = 1, # self.leagueList do
        if self.leagueList[i].leagueid == id then
             return self.leagueList[i]
        end
     end
     return nil
end

--刷新联盟
function LeagueManger:UpdateLeague( data)
    local node = self:GetLeagueNode(data.leagueid)
    if node ~= nil then
        node:SetLeagueBaseInfo(data)
    else
        self.leagueList[#self.leagueList + 1] = LeagueData:new(data)
    end
    if self.OnLeagueBroadCast then
        self:OnLeagueBroadCast(data)
    end
end

--设置进入房间的联盟ID和游戏类型
function LeagueManger:SetLeagueIDAndGame(id, gameType)
    self.joinRoomLeagueID = id
    self.joinRoomGame = gameType
end

--进入上次游戏界面的大联盟
function LeagueManger:JoinLeagueMainUi( )
    if self.joinRoomLeagueID and self.joinRoomLeagueID > 0 then
        local data = {}
        data.leagueData = self:GetLeagueNode(self.joinRoomLeagueID)
        data.gameType = self.joinRoomGame 
        if data.leagueData ~= nil then
            ModuleCache.ModuleManager.show_module('public', 'leaguemain', data)
        end
        self.joinRoomLeagueID = nil
    end
   
end

return  LeagueManger