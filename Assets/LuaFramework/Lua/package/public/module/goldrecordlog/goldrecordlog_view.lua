local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local goldrecordlog_view = class("goldrecordlog_view", View)
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local PB_Static_Data = require('package.public.model.pb_static_data')
local Room_Request_Data = require("package.public.model.Room_Request_Data")

function goldrecordlog_view:initialize(...)
    View.initialize(self, "public/module/goldrecordlog/public_goldrecordlog.prefab", "Public_GoldRecordLog", 0)

    self.closeBtn = self.CachedComponents["closeBtn"]
    self.bgobj = self.CachedComponents["bgobj"]
    self.LeagueDropdown = self.CachedComponents["LeagueDropdown"]
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopScrollerController)
    self.playercopy = self.CachedComponents["playercopy"]
    self.playerroot = self.CachedComponents["playerroot"]
    self.zongjushutxt = self.CachedComponents["zongjushu"]
    self.zongjushutitletxt = self.CachedComponents["zongjushutitle"]
    self.zongxiaohaotxt = self.CachedComponents["zongxiaohao"]
    self.zongyongjintxt = self.CachedComponents["zongyj"]
    self.dianshutxt = self.CachedComponents["dianshu"]
    self.nullobj = self.CachedComponents["nullobj"]
    self.dyjnumtxt = self.CachedComponents["dyjnum"]
    self.dyjtitletxt = self.CachedComponents["dyjtitle"]
    self.zongjushutitletxt = self.CachedComponents["zongjushutitle"]
    self.zongxiaohaotitletxt = self.CachedComponents["zongxiaohaotitle"]
    self.zongyjtitletxt = self.CachedComponents["zongyjtitle"]
    self.lmname = self.CachedComponents["lm"]
    self.nametxt = self.CachedComponents["name"]
    self.idtxt = self.CachedComponents["id"]
    self.headimg = self.CachedComponents["headimg"]
end

function goldrecordlog_view:ShowLogList(obj, index)

    local data = self.LogList[index + 1]

    if data then

        --local item= GetComponentWithPath(self.playerroot, tostring(index + 1), ComponentTypeName.Transform)

        -- if item==nil then
        --     item = ModuleCache.ComponentUtil.InstantiateLocal(self.playercopy, self.playerroot)        
        -- else
        --     item=item.gameObject
        -- end

        local item = obj.gameObject

        if item then
            item.name = tostring(index + 1)

            -- print("room:"..data.roomnum.."  consume:"..data.consume.." commission:"..data.commission.." gametype:"..data.gametype.." time:"..data.time)
            local indextxt = GetComponentWithPath(item, "num", ComponentTypeName.Text)
            indextxt.text = item.name

            local roomtxt = GetComponentWithPath(item, "room", ComponentTypeName.Text)
            roomtxt.text = data.roomnum

            local xiaohaoText = GetComponentWithPath(item, "xiaohao", ComponentTypeName.Text)
            xiaohaoText.text = "+" .. data.consume .. "金币"

            local yongjintxt = GetComponentWithPath(item, "yongjin", ComponentTypeName.Text)
            yongjintxt.text = "q" .. tostring(data.commission)

            local gamePackageName = Game_Data.GamePackageName[data.gametype]
            local gamename = tostring(data.gametype)
            if Game_Data.GamePackageName_CN[gamePackageName] then
                gamename = Game_Data.GamePackageName_CN[gamePackageName]
            end
            
            local gametxt = GetComponentWithPath(item, "game", ComponentTypeName.Text)
            gametxt.text = gamename

            local timetxt = GetComponentWithPath(item, "time", ComponentTypeName.Text)
            local daytxt = GetComponentWithPath(item, "day", ComponentTypeName.Text)

            local timestr = string.split(data.time, " ")
            if #timestr == 2 then
                timetxt.text = timestr[2]
                daytxt.text = timestr[1]
            end

            ModuleCache.ComponentManager.SafeSetActive(item, true)
            ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
        end
    else
        return nil

    end

end

function goldrecordlog_view:LeagueUserCommissionListS2C_Get(data)

    if data then
        self.zongjushutxt.text = data.TotalGameNum .. "j"
        self.zongxiaohaotxt.text =stringutil.change(data.TotalConsume) 
        self.zongyongjintxt.text = stringutil.change(data.TotalCommision)
        self.dyjnumtxt.text = data.TotalBigWin

        self.nametxt.text = self.wnddata.playerdata.name
        self.idtxt.text = "ID:" .. self.wnddata.playerdata.pid

        HelpFun.DownLoadAndSetImage(self.wnddata.playerdata.head, self.headimg)

        local rolestr = ""

        if self.wnddata.playerdata.role == 1 then
            rolestr = "合伙人"
            self.dyjtitletxt.text = "直属玩家总大赢家"
            self.zongjushutitletxt.text = "直属玩家总局数"
            self.zongxiaohaotitletxt.text = "直属玩家总茶水费"
            self.zongyjtitletxt.text = "直属玩家总佣金"
        else
            rolestr = "成员"
            self.dyjtitletxt.text = "总大赢家"
            self.zongjushutitletxt.text = "总局数"
            self.zongxiaohaotitletxt.text = "总茶水费"
            self.zongyjtitletxt.text = "总佣金"
        end

        self.lmname.text = "所属联盟:" .. self.wnddata.lmname .. "(" .. rolestr .. ")"

    end
    for i = 1, #data.item do
        self.LogList[((data.start - 1) * PB_Static_Data.LeagueTotalCommissionLogPageMaxCount + 1) + i - 1] =
            data.item[i]

        --print("item!!!!!!!!!!!!!!" .. i .. tostring(data.item[i].roomnum))
    end
    --self.LoopVerticalScrollRect.totalCount = #self.LogList
    self.LoopVerticalScrollRect:SetDataCount(#self.LogList)
end

return goldrecordlog_view
