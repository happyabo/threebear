--pbData = require("package.public.model.net.protol.MessageStruct_pb")

ClientSeverTestMng = {}


local PlayerPrefs = UnityEngine.PlayerPrefs
local json = require("cjson")
ModuleCache = ModuleCache


function ClientSeverTestMng.GetClientSeverTestDate()
    local data = PlayerPrefs.GetString("ClientSeverTestData")
    if data and data ~= "" then
        return json.decode(data)
    else
        return nil
    end
end

function ClientSeverTestMng.SaveClientSeverTestDateItem(dataItem)
    local str = PlayerPrefs.GetString("ClientSeverTestData")
    local dat
    if str and str ~= "" then
        dat = json.decode(str)
    else
        dat = {}
        dat.item = {}
    end
    local have = false
    for i = 1, #dat.item do
    if dat.item[i].PBID==dataItem.PBID then
        dat.item[i]=dataItem
        have=true
    end
    end
    if not have then
        dat.item[#dat.item+1]=dataItem
    end
    str=json.encode(dat)
    PlayerPrefs.SetString("ClientSeverTestData",str)
end


function ClientSeverTestMng.SendPBData(pbid)
    local str = PlayerPrefs.GetString("ClientSeverTestData")
    local dat
    if str and str ~= "" then
        dat = json.decode(str)
        local have = false
        for i = 1, #dat.item do
        if dat.item[i].PBID==pbid then
            local getdata=assert(loadstring(dat.item[i].Des)())
            --getdata:SerializeToString()
            PBEventSystem.FireEventListener(dat.item[i].GetPBID, getdata)
            return true
        end
        end
    else
    end

    return false
end




function ClientSeverTestMng.CleanAllDate()
    PlayerPrefs.SetString("ClientSeverTestData","")
end

--参照方法体内语句保存为字符串
function ClientSeverTestMng.DesDemo()
    local pbData  = require('package.public.model.net.protol.MessageStruct_pb')
    local LoginS2C = pbData.LoginS2C()
    LoginS2C.userid = 195083
    LoginS2C.username = "1195083"
    LoginS2C.token = "C431ADB6DD433E406A7F2893B5A01BFA"
    return LoginS2C:SerializeToString()
end

