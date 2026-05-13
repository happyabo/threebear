local json = require("cjson")

local ModelData = { }

ModelData.isShowLeagueNewer = false
ModelData.GameScoreConfig={}

function ModelData.reset()
    ModelData.leagueManger = nil --联盟管理
    ModelData.gameList = nil  --游戏列表
    ModelData.userInfo = nil
end

--得到游戏子类型
function ModelData.GetChildList(gametype)
    if ModelData.gameList then
        for i = 1, #ModelData.gameList.game do
            if ModelData.gameList.game[i].gameid == gametype then
                return ModelData.gameList.game[i].subgame
            end
        end
    end
    return nil
end

--得到子游戏类弄的名字
function ModelData.GetChildGameName(childGameType)
    if ModelData.gameList then
        for i = 1, #ModelData.gameList.game do
            for j = 1, #ModelData.gameList.game[i].subgame do
                if ModelData.gameList.game[i].subgame[j].subgameid == childGameType then
                    return ModelData.gameList.game[i].subgame[j].name
                end
            end
        end
    end
    return ""
end

--得到游戏类弄的名字
function ModelData.GetGameName(GameType)
    if ModelData.gameList then
        for i = 1, #ModelData.gameList.game do
            if ModelData.gameList.game[i].gameid == GameType then
                return ModelData.gameList.game[i].name
            end
        end
    end
    return ""
end

--得到游戏类弄的id
function ModelData.GetGameId(GameName)
    if ModelData.gameList then
        for i = 1, #ModelData.gameList.game do
            if ModelData.gameList.game[i].name == GameName then
                return ModelData.gameList.game[i].gameid
            end
        end
    end
    return ""
end

function ModelData.GetGameIndex(gametype)
    if ModelData.gameList then
        for i = 1, #ModelData.gameList.game do
            if ModelData.gameList.game[i].gameid == gametype then
                return i
            end
        end
    end
    return nil
end



function ModelData.SetGameScoreConfig(gamelist)

    if gamelist then
        for i = 1, #gamelist.game do
            if gamelist.game[i].scoreconfig  and gamelist.game[i].scoreconfig~="" then
                ModelData.GameScoreConfig[gamelist.game[i].gameid]=json.decode(gamelist.game[i].scoreconfig)            
            end
        end
    end
end



return ModelData