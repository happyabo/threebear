local ModuleCache = ModuleCache
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local stringutil = require('util.string_util')

local UnityServerListMng = LuaBridge.ServerListManager.Instance

local GameSDKInterface = ModuleCache.GameSDKInterface
local json = require("cjson")

---@class SoundManager
local ServerListManager = {}

local RSAKey =
    "AwEAAeQm38Y4xSCc3W01pUYKVczCNB8VsYj1DthrK2ljyGpoxDbzrlgdmLzlDd4iJXspG5DEzNGywbPguBOB6+v0xLy5V3gLb7KcmzuPGHLeZ3ZR8UpP7T/Cdk1mR3IKHYHaq3YJRJdGSBUIj0OmtjnrCcouv/jUQfJDl0jbXYlsY+XV"

local ServerListRsaData = ""

local SeverListData = {}

local UpdateServerUrlList = {}

local SeverList = {}

local CurServer = nil

local YundunAccessKey = "1601914ba768aaee68debbf12bb03260"
local YundunUUID =
    "s60pRCKirpYyx4ZFdsj/k5QfIh8JdLLPfVBcyRIV+C7mKo/rJBeiYwktGsmVen96YRvjZKIh9zo0s/DIpKpnaDYqzLHlSHp961vaEn3KrtSxEM3fRHBzlTpjT1t6EogomWjM"

-- 是否为锁定状态
ServerListManager.LockServer = false

-- 加载服务器列表配置
function ServerListManager.LoadServerListData(callback)

    local ret = GameSDKInterface:AppVestInit(YundunAccessKey, YundunUUID)

    UnityLogBlue("云盾初始化" .. tostring(ret))

    local ret = nil
    local sname = 'slist'
    local sassert = "update/serverlist/slist.bytes"

    if AppData.IsLocalServer then
        sname = 'localslist'
        sassert = "update/serverlist/localslist.bytes"
    elseif ModuleCache.GameManager.isEditor then
        sname = 'editlist'
        sassert = "update/serverlist/editlist.bytes"
    elseif AppData.isAppStore then
        sname = 'shslist'
        sassert = "update/serverlist/shslist.bytes"
    else
        sname = 'slist'
        sassert = "update/serverlist/slist.bytes"
    end
    local localret = ModuleCache.ViewUtil.GetTextFromeAssetBundle(sassert, sname)

    localret = localret.text

    local sl_prefs = ModuleCache.PlayerPrefsManager.GetString(ModuleCache.AppData.PLAYER_PERFS_KEY_SERVERLIST, "")
    if sl_prefs ~= nil and sl_prefs ~= "" then
        -- print("load from PlayerPrefsManager sl_prefs:"..sl_prefs)

        -- 暂时去掉不读
        -- localret = sl_prefs
    end
    ServerListRsaData = localret
    local localstr = ModuleCache.SecurityUtil.DecryptString(localret, RSAKey)

    localret = ModuleCache.Json.decode(localstr)

    local num = 0

    -- 每个数据连续检测2次 重构数组
    local doubleupdatelist = ServerListManager.GetDoubleUpdateList(localret.update)

    ServerListManager.GetUpdateList(doubleupdatelist, function(ret)
        if ret ~= nil then
            ServerListManager.SetServerListData(ret)
        else
            SeverListData = localret
            UnityServerListMng.ServerListRet = localstr
            UpdateServerUrlList = {}
            SeverList = {}
            for _, v in pairs(SeverListData.serverlist) do
                table.insert(SeverList, v)
            end
        end
        if callback ~= nil then
            callback()
        end
    end)

end

function ServerListManager.SetServerListData(ret)
    if ret ~= nil then
        ServerListRsaData = ret
        -- UnityLogError("解码前:"..ret)

        ret = ModuleCache.SecurityUtil.DecryptString(ret, RSAKey)

        -- UnityLogError("SetServerListData=============:"..ret)

        local localret = ModuleCache.Json.decode(ret)
        SeverListData = localret
        UnityServerListMng.ServerListRet = ret
        UpdateServerUrlList = {}
        SeverList = {}
        for _, v in pairs(SeverListData.serverlist) do
            table.insert(SeverList, v)
        end
    end
end

function ServerListManager.GetDoubleUpdateList(updatelist)
    local doubleupdatelist = {}
    local maxi = #updatelist
    for i = 1, maxi do
        table.insert(doubleupdatelist, {})
        local maxj = #updatelist[i]
        for j = 1, maxj do
            table.insert(doubleupdatelist[i], updatelist[i][j])
            table.insert(doubleupdatelist[i], updatelist[i][j]) -- 每个数据连续检测2次
        end
    end
    return doubleupdatelist
end

function ServerListManager.GetUpdateList(updatelist, callback, i, j)
    if i == nil then
        i = 1
    end
    if j == nil then
        j = 1
    end

    HelpFun.GetHttpTxt(updatelist[i][j] .. "?" .. os.time(), function(issuccess, ret)
        -- ("GetHttpTxt::"..updatelist[i][j])

        -- print("i="..tostring(i)..",j="..tostring(j))
        -- print("issuccess="..tostring(issuccess)..",ret="..tostring(ret))
        if stringutil.IsNullOrEmpty(issuccess) or issuccess == "false" or stringutil.IsNullOrEmpty(ret) then
            -- 没拿到数据
            local maxi = #updatelist
            local maxj = #updatelist[i]

            if j < maxj then
                j = j + 1
                ServerListManager.GetUpdateList(updatelist, callback, i, j)
            else
                if i < maxi then
                    i = i + 1
                    j = 1 -- j从头来
                    ServerListManager.GetUpdateList(updatelist, callback, i, j)
                else
                    -- 什么数据都没拿到
                    callback()
                end
            end
        else
            -- 拿到ret了
            callback(ret)
        end
    end)
end

function ServerListManager.InsertUpdateServerUrlList()
    if SeverListData then
        UpdateServerUrlList = {}
        local num = #SeverListData.update
        for i = 1, num do
            local index = #SeverListData.update[i]
            for j = 1, index do
                -- 这里要改成随机的
                table.insert(UpdateServerUrlList, SeverListData.update[i][j])
                table.insert(UpdateServerUrlList, SeverListData.update[i][j]) -- 2次是為了連續檢測一次
            end
        end
    end
end

--[[
一維數組  并且 檢測之後 不合格的會remove掉
]]
function ServerListManager.GetUpdateListOneArrayWithRemove(updatelist, callback)

    if ServerListManager.LockServer then
        print("当前为锁定状态！")
        callback(ServerListRsaData)
    end

    if updatelist == nil or #updatelist < 1 then
        print("UpdateServerUrlList全部轮询完毕")
        -- 全拿完了
        callback(ServerListRsaData)
    else
        HelpFun.GetHttpTxt(updatelist[1] .. "?" .. os.time(), function(issuccess, ret)
            -- print("issuccess="..tostring(issuccess)..",ret="..tostring(ret))
            -- UnityLogError("GetHttpTxt::"..updatelist[1])
            if stringutil.IsNullOrEmpty(issuccess) or issuccess == "false" or stringutil.IsNullOrEmpty(ret) then

                table.remove(updatelist, 1)
                ServerListManager.GetUpdateListOneArrayWithRemove(updatelist, callback)
            else
                -- 拿到ret了
                callback(ret)
            end
        end)
    end
end

function ServerListManager.InsertSeverList(callback)
    if #UpdateServerUrlList < 1 then
        ServerListManager.InsertUpdateServerUrlList()
    end

    -- print("UpdateServerUrlList="..#UpdateServerUrlList)
    ServerListManager.GetUpdateListOneArrayWithRemove(UpdateServerUrlList, function(ret)
        if ret ~= nil and ret ~= "" then
            ServerListManager.SetServerListData(ret)
        end
        callback()
    end)

end

function ServerListManager.GetOneSever(callback)

    if #SeverList > 0 then
        local server = SeverList[1]
        table.remove(SeverList, 1)
        callback(server)
    else
        ServerListManager.InsertSeverList(function(...)
            if #SeverList > 0 then
                local server = SeverList[1]
                table.remove(SeverList, 1)
                callback(server)
            else
                callback(nil)
            end
        end)
    end

end

function ServerListManager.ChangeSever(callback)

    ServerListManager.GetOneSever(function(curServer)
        CurServer = curServer
        -- UnityLogError("CurServer:"..stringutil.table2string(curServer))
        -- UnityLogError("当前==@@@@@@@@@@@@@@@@@@@@@@@@@@@:"..CurServer.socketinfo.uri)
        local LuagueServerinfo = ClientData.ServerInfo()
        LuagueServerinfo.uri = CurServer.socketinfo.uri
        LuagueServerinfo.usesdk = CurServer.socketinfo.usesdk
        local info = string.split(LuagueServerinfo.uri, ':')
        LuagueServerinfo.ip = info[1]
        LuagueServerinfo.port = tonumber(info[2])
        Const.LuagueServerinfo = LuagueServerinfo

        if CurServer.pk_proxy ~= json.null and CurServer.pk_proxy and CurServer.pk_proxy ~= "" then
            local GameServerinfo = ClientData.ServerInfo()
            GameServerinfo.uri = CurServer.pk_proxy.uri
            GameServerinfo.usesdk = CurServer.pk_proxy.usesdk
            local info = string.split(GameServerinfo.uri, ':')
            GameServerinfo.ip = info[1]
            GameServerinfo.port = tonumber(info[2])
            Const.GameServerinfo = GameServerinfo
        end

        if callback ~= nil then
            callback()
        end
    end)

end

function ServerListManager.GetServerList()
    if SeverListData then
        return SeverListData.serverlist
    else
        return nil
    end

end

function ServerListManager.GetCurServer()

    return CurServer

end

function ServerListManager.DecryptString(str)

    return ModuleCache.SecurityUtil.DecryptString(str, RSAKey)

end

UnityServerListMng.OnChangeServerList = function()
    ServerListManager.InsertSeverList(function()
    end)
end

function ServerListManager.Test()

    UnityServerListMng:ChangeDomain()

end

return ServerListManager
