local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueDeskInfoModule = class("LeagueDeskInfoModule", ModuleBase)
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local Room_Request_Data = require("package.public.model.Room_Request_Data")

local HelpFun = HelpFun

local stringutil = require("util.string_util")
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeagueDeskInfoModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguedeskinfo_view", "leaguedeskinfo_model", ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueDeskInfoModule:on_module_inited()
end

-- 绑定module层的交互事件
function LeagueDeskInfoModule:on_module_event_bind()

    PB_Message_Manager.LeagueTableOprationS2C = function(LeagueTableOprationS2C)
        if LeagueTableOprationS2C.code == 502 or LeagueTableOprationS2C.code == 503 then
            PB_Message_Manager.NeedSitDown = true
            self:ToObGame()
        end
    end

end

-- 绑定Model层事件，模块内交互
function LeagueDeskInfoModule:on_model_event_bind()
end

function LeagueDeskInfoModule:on_show(data)
    -- data.LeagueTableS2C = deskdata
    -- data.leagueData = self.leagueData
    PB_Message_Manager.NeedSitDown = false
    self.deskInfo = {}
    self.deskInfo.gameid = data.LeagueTableS2C.gameid
    self.deskInfo.tableid = data.LeagueTableS2C.tableid
    self.leagueData = data.leagueData

    self.view:ShowPanel_Simple(data, self.modelData)

    self.view.desText.text = data.LeagueTableS2C.desc

    self.view.joinButtonImg.sprite = data.LeagueTableS2C.gameid == Game_Data.GameID.ZJH and
                                         ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(
                                             "public/module/leaguedeskinfo/public_leaguedeskinfo.atlas",
                                             "pubic_btn_suijijinru") or
                                         ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(
                                             "public/module/leaguedeskinfo/public_leaguedeskinfo.atlas",
                                             "halldesk_btn_jinrupaizhuo")

    DOTweenTool.UIOpenShake(self.view.root.transform, function()
    end, self.view.bgobj)
end

function LeagueDeskInfoModule:freshinfo(data)
    if not self.view.root.activeSelf then
        return
    end
    self.leagueData = data.leagueData
    self.deskInfo = data.deskInfo
    self.view:ShowPanel(data, self.modelData)

    if self.deskInfo.gameid == Room_Request_Data.GameType.SSS then
        self.view.desText.text = self:GetSSSDes()
    elseif self.deskInfo.gameid == Room_Request_Data.GameType.DouNiu then
        self.view.desText.text = self:GetDouNiuDes()
    elseif self.deskInfo.gameid == Room_Request_Data.GameType.ZJH then
        self.view.desText.text = self:GetZJHDes(json.decode(self.deskInfo.op))
    elseif self.deskInfo.gameid == Room_Request_Data.GameType.PDK then
        self.view.desText.text = self:GetPDKDes()
    elseif self.deskInfo.gameid == Game_Data.GameID.DGN then
        self.view.desText.text = self:GetBullDes()
    elseif self.deskInfo.gameid == Game_Data.GameID.SSSMP then
        self.view.desText.text = self:GetSSSMPDes()
    elseif self.deskInfo.gameid == Game_Data.GameID.SGD then
        self.view.desText.text = self:GetSGDDes()
    elseif self.deskInfo.gameid == Game_Data.GameID.WZMJ then
        local majiang = require("package.public.module.leagueroom.leagueroom_wzmj")
        local rule = ModuleCache.Json.decode(data.deskInfo.op)
        self.view.desText.text = majiang.ChangeRuleDesc(rule)
    elseif self.deskInfo.gameid == Game_Data.GameID.YQMJ then
        self.view.desText.text = self:GetYQMJDes(data.deskInfo.op)
    elseif self.deskInfo.gameid == Game_Data.GameID.MPQZ then
        self.view.desText.text = self:GetMPQZDes()
    else
        self.view.desText.text = ""
    end

    -- DOTweenTool.UIOpenShake(self.view.root.transform,function()
    -- end,self.view.bgobj)
end

function LeagueDeskInfoModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform, function()
            ModuleCache.ModuleManager.hide_module("public", "leaguedeskinfo")
        end, self.view.bgobj)
    elseif obj == self.view.joinButton then
        self:JoinTable()
    elseif obj == self.view.jiesanBtn then
        self.view:ShowPromptUI(true)
    elseif obj == self.view.promptDeleteBtn then -- 删除
        local opration = {}
        opration.type = 2
        PB_Message_Manager.LeagueTableDeleteS2C_Request(self.leagueData.leagueid, self.deskInfo.tableid,
            ModuleCache.Json.encode(opration))
    elseif obj == self.view.promptClearBtn then -- 解散
        local opration = {}
        opration.type = 1
        PB_Message_Manager.LeagueTableClearS2C_Request(self.leagueData.leagueid, self.deskInfo.tableid,
            ModuleCache.Json.encode(opration))
    elseif obj == self.view.promptCloseBtn then
        self.view:ShowPromptUI(false)
    elseif obj == self.view.observeButton then
        self:ToObGame()
    end
end

function LeagueDeskInfoModule:JoinTable()
    local opration = {}
    opration.type = 0
    if ModuleCache.GameManager.isEditor and ModuleCache.GameConfigProject.assetLoadType == 0 and AppData.EditorTestMode then
        PB_Message_Manager.LeagueTableJoinS2C_Request(self.leagueData.leagueid, self.deskInfo.tableid,
            ModuleCache.Json.encode(opration))
        return
    end

    -- 判断是否正在下载
    local gamePackage = Game_Data.GamePackageName[self.deskInfo.gameid]
    if ModuleCache.PackageManager.loadingAssetBundleData[gamePackage] ~= nil then
        local szTips = Game_Data.GamePackageName_CN[gamePackage] .. "正在下载中，请等待下载完成再试~"
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(szTips)
        return
    end

    -- 判断是否在下载队列
    if ModuleCache.PackageManager.DownLoadList[gamePackage] ~= nil then
        local szTips = Game_Data.GamePackageName_CN[gamePackage] ..
                           "已在下载队列中，请等待下载完成再试~"
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(szTips)
        return
    end

    -- 判断该游戏是否是最新版本 不是则加入下载队列
    -- local versionInfo = ModuleCache.PackageManager.packageAssetData[gamePackage]
    -- if versionInfo and ModuleCache.FunctionManager.GetTableLen(ModuleCache.PackageManager.loadingAssetBundleData) > 0 then
    --     if versionInfo.curClientVersion < versionInfo.topVersion then
    --         ModuleCache.PackageManager.new_update_package_version(gamePackage)
    --         local szTips = Game_Data.GamePackageName_CN[gamePackage] .. "已加入下载队列，请等待下载完成再试~"
    --         ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(szTips)
    --         return
    --     end
    -- end

    ModuleCache.ModuleManager.show_module("public", "lwaiting")
    coroutine.start(function()
        while ModuleCache.PackageManager.loadingAssetBundleData[gamePackage] ~= nil do
            coroutine.wait(0.1)
        end
        -- 进房间 需要下载完成
        local updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info(gamePackage)
        if updateinfo ~= nil and #updateinfo > 0 then
            local szTips = Game_Data.GamePackageName_CN[gamePackage] .. "已加入下载队列，请等待下载完成"
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(szTips)

            local leaguemain = ModuleCache.ModuleManager.get_module("public", "leaguemain")
            if leaguemain then
                leaguemain:UpShowGametype(self.deskInfo.gameid)
            end
            ModuleCache.PackageManager.new_update_package_version(gamePackage, function()
                ModuleCache.ModuleManager.hide_module("public", "lwaiting")
                PB_Message_Manager.LeagueTableJoinS2C_Request(self.leagueData.leagueid, self.deskInfo.tableid,
                    ModuleCache.Json.encode(opration))
            end)
        else
            ModuleCache.ModuleManager.hide_module("public", "lwaiting")
            PB_Message_Manager.LeagueTableJoinS2C_Request(self.leagueData.leagueid, self.deskInfo.tableid,
                ModuleCache.Json.encode(opration))
        end
    end)

end

function LeagueDeskInfoModule:GetSSSDes()

    if self.deskInfo.subgameid == SSS_Define.SubGame.MP then
        return self:GetSSSMPDes()
    end

    local op = json.decode(self.deskInfo.op)
    local str = ""
    str = str .. "玩法: " .. self.modelData.GetChildGameName(self.deskInfo.subgameid) .. "       "
    str = str .. "局数: " .. op.maxinning .. "局   \n"

    if #op.playingmethod >= 4 then
        str = str .. "坐庄规则: "
        local ZhuangType = string.sub(op.playingmethod, 4, 4)
        if ZhuangType == "0" then
            str = str .. "无庄家        "
        elseif ZhuangType == "1" then
            str = str .. "轮流做庄       "
        elseif ZhuangType == "2" then
            str = str .. "随机做庄       "
        end

        local maiDai = string.sub(op.playingmethod, 3, 3)
        str = str .. "猫代选项: "
        if maiDai == "1" then
            str = str .. "两猫\n"
        elseif maiDai == "2" then
            str = str .. "四猫\n"
        elseif maiDai == "0" then
            str = str .. "无猫\n"
        end

        str = str .. "选牌时间: "
        local xuanpaishijian = string.sub(op.playingmethod, 5, 5)
        if xuanpaishijian == "0" then
            str = str .. "30秒  "
        elseif xuanpaishijian == "1" then
            str = str .. "1分钟  "
        elseif xuanpaishijian == "2" then
            str = str .. "2分钟  "
        end

        local special = string.sub(op.playingmethod, 2, 2)
        if special == "1" then
            str = str .. "玩法选择: 特殊牌型  "
        else
            str = str .. "玩法选择: 无特殊牌型  "
        end
    end
    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "
    return str
end

function LeagueDeskInfoModule:GetPDKDes()
    local op = json.decode(self.deskInfo.op)
    local str = ""
    local tp = string.sub(op.playingmethod, 1, 1)
    if tp == '1' then
        str = str .. "玩法: " .. '16张玩法\n'
    else
        str = str .. "玩法: " .. '15张玩法\n'
    end
    str = str .. "局数: " .. op.maxinning .. "局   \n"
    local ct = string.sub(op.playingmethod, 2, 2)
    if ct == '1' then
        str = str .. "出头设定: " .. '黑桃三必出\n'
    else
        str = str .. "出头设定: " .. '可出任意牌\n'
    end
    local zd = string.sub(op.playingmethod, 3, 3)
    if zd == '1' then
        str = str .. "炸弹可拆     "
    else
        str = str .. "炸弹不可拆     "
    end
    local dp = string.sub(op.playingmethod, 4, 4)
    if dp == '1' then
        str = str .. "四个不能带\n"
    else
        str = str .. "四个能带牌\n"
    end
    local tswf = string.sub(op.playingmethod, 5, 5)
    if tonumber(tswf) == 1 then
        str = str .. '红桃十扎鸟  '
    elseif tonumber(tswf) == 2 then
        str = str .. '显示剩余手牌  '
    elseif tonumber(tswf) == 3 then
        str = str .. '显示剩余手牌     红桃十扎鸟  '
    end
    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "
    return str
end

function LeagueDeskInfoModule:GetDouNiuDes()
    local op = json.decode(self.deskInfo.op)
    local str = ""

    str = str .. "玩法: " .. self.modelData.GetChildGameName(self.deskInfo.subgameid) .. "       "
    str = str .. "局数: " .. op.maxinning .. "局   \n"
    str = str .. "牌副数量: "
    local Paifushuliang = string.sub(op.playingmethod, 4, 4)
    if Paifushuliang == "1" then
        str = str .. "1副牌\n"
    elseif Paifushuliang == "2" then
        str = str .. "2副牌\n"
    end

    if self.deskInfo.subgameid == 100004 then
        str = str .. "最大抢庄: "
        local Qiangzhuangbeishu = string.sub(op.playingmethod, 3, 3)
        if Qiangzhuangbeishu == "1" then
            str = str .. "1倍\n"
        elseif Qiangzhuangbeishu == "2" then
            str = str .. "2倍\n"
        elseif Qiangzhuangbeishu == "3" then
            str = str .. "3倍\n"
        elseif Qiangzhuangbeishu == "4" then
            str = str .. "4倍\n"
        end

        str = str .. "癞子设定: "
        local Laizi = string.sub(op.playingmethod, 5, 5)
        if Laizi == "1" then
            str = str .. "无王 "
        elseif Laizi == "2" then
            str = str .. "有王 "
        end
        Laizi = string.sub(op.playingmethod, 6, 6)
        if Laizi == "1" then
            str = str .. "无癞子 "
        elseif Laizi == "2" then
            str = str .. "有癞子 "
        end

    end

    if self.deskInfo.subgameid == 100006 then

        str = str .. "最低下注: " .. op.betchip .. "  "
        str = str .. "下注封顶: " .. op.potchip .. "\n"

        str = str .. "癞子设定: "
        local Laizi = string.sub(op.playingmethod, 5, 5)
        if Laizi == "1" then
            str = str .. "无王 "
        elseif Laizi == "2" then
            str = str .. "有王 "
        end
        Laizi = string.sub(op.playingmethod, 6, 6)
        if Laizi == "1" then
            str = str .. "无癞子 "
        elseif Laizi == "2" then
            str = str .. "有癞子 "
        end

        str = str .. "发牌设定: "
        local Anpai = string.sub(op.playingmethod, 7, 7)
        if Anpai == "1" then
            str = str .. "暗一张 "
        elseif Anpai == "2" then
            str = str .. "全暗 "
        end

    end

    str = str .. "翻倍规则: "
    local Fanbeiguize = string.sub(op.playingmethod, 2, 2)
    if Fanbeiguize == "1" then
        str = str .. "牛七牛八x2/牛九x3/牛牛x4\n"
    elseif Fanbeiguize == "2" then
        str = str .. "牛八,牛九x2/牛牛x3\n"
    elseif Fanbeiguize == "3" then
        str = str .. "点子牛（是牛几就翻几倍）\n"
    elseif Fanbeiguize == "4" then
        str = str .. "无翻倍\n"
    end

    if Fanbeiguize ~= "4" then
        str = str .. "特殊牌型: "
        for i = 2, 12 do
            local paixing = string.sub(op.ext, i, i)
            if paixing == "1" then
                if Fanbeiguize == "3" then
                    str = str .. DouNiu_Define.NiuFanbeiDes[2][i-1] .. "  "
                else
                    str = str .. DouNiu_Define.NiuFanbeiDes[1][i-1] .. "  "
                end
            end
        end
    end

    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "
    return str
end

function LeagueDeskInfoModule:GetBullDes()
    local op = json.decode(self.deskInfo.op)
    local str = ""
    str = str .. "玩法: " .. self.modelData.GetChildGameName(self.deskInfo.subgameid) .. "     "

    local autoStartPlayer = op.autostartplayer
    if autoStartPlayer == 2 then
        str = str .. "满2人开桌  "
    elseif autoStartPlayer == 3 then
        str = str .. "满3人开桌  "
    end
    str = str .. "锅底分数: " .. op.potchip .. "分     "
    str = str .. "最低下注: " .. op.betchip .. "分     "
    str = str .. "射门分数: " .. op.shotpoint .. "%     "
    str = str .. "下庄分数: " .. op.potlowestchip .. "分\n"
    str = str .. "牌副数量: "
    local Paifushuliang = string.sub(op.playingmethod, 3, 3)
    if Paifushuliang == "1" then
        str = str .. "1副牌"
    elseif Paifushuliang == "2" then
        str = str .. "2副牌"
    end

    str = str .. "  续庄翻倍: "
    local XuzhuangFanbei = string.sub(op.playingmethod, 6, 6)
    if XuzhuangFanbei == "1" then
        str = str .. "2倍，3倍\n"
    elseif XuzhuangFanbei == "2" then
        str = str .. "2倍，4倍\n"
    end

    str = str .. "翻倍规则: "
    local Fanbeiguize = string.sub(op.playingmethod, 1, 1)
    if Fanbeiguize == "1" then
        str = str .. "牛七牛八x2/牛九x3/牛牛x4"
    elseif Fanbeiguize == "2" then
        str = str .. "牛八,牛九x2/牛牛x3"
    elseif Fanbeiguize == "3" then
        str = str .. "点子牛（是牛几就翻几倍）"
    end

    str = str .. "  押注选择: "
    local yazhuxuanze = string.sub(op.playingmethod, 5, 5)
    if yazhuxuanze == "1" then
        str = str .. "明牌押注\n"
    elseif yazhuxuanze == "2" then
        str = str .. "暗牌押注\n"
    end

    str = str .. "特殊牌型: "
    local Teshupaixing = string.sub(op.playingmethod, 2, 2)
    Teshupaixing = stringutil.ToString(tonumber(Teshupaixing), 2)
    local len = string.len(Teshupaixing)
    if len <= 3 then
        if len == 2 then
            Teshupaixing = "0" .. Teshupaixing
        elseif len == 1 then
            Teshupaixing = "00" .. Teshupaixing
        end
    end
    local paixing = string.sub(Teshupaixing, 1, 1)
    if paixing == "1" then
        if Fanbeiguize == "3" then
            str = str .. "五花牛(12倍)  "
        else
            str = str .. "五花牛(5倍)  "
        end
    end
    paixing = string.sub(Teshupaixing, 2, 2)
    if paixing == "1" then
        if Fanbeiguize == "3" then
            str = str .. "炸弹牛(14倍)  "
        else
            str = str .. "炸弹牛(6倍)  "
        end
    end
    paixing = string.sub(Teshupaixing, 3, 3)
    if paixing == "1" then
        if Fanbeiguize == "3" then
            str = str .. "五小牛(16倍)  "
        else
            str = str .. "五小牛(8倍)  "
        end
    end

    Teshupaixing = op.ext
    Teshupaixing = stringutil.ToString(stringutil.ToInt32(Teshupaixing, 16), 2)
    len = string.len(Teshupaixing)
    if len <= 4 then
        if len == 2 then
            Teshupaixing = "0" .. Teshupaixing
        elseif len == 1 then
            Teshupaixing = "00" .. Teshupaixing
        elseif len == 3 then
            Teshupaixing = "000" .. Teshupaixing
        end
    end
    paixing = string.sub(Teshupaixing, 1, 1)
    if paixing == "1" then
        if Fanbeiguize == "3" then
            str = str .. "顺子牛(12倍)  "
        else
            str = str .. "顺子牛(5倍)  "
        end
    end
    paixing = string.sub(Teshupaixing, 2, 2)
    if paixing == "1" then
        if Fanbeiguize == "3" then
            str = str .. "同花牛(12倍)  "
        else
            str = str .. "同花牛(6倍)  "
        end
    end
    paixing = string.sub(Teshupaixing, 3, 3)
    if paixing == "1" then
        if Fanbeiguize == "3" then
            str = str .. "葫芦牛(12倍)  "
        else
            str = str .. "葫芦牛(6倍)  "
        end
    end
    paixing = string.sub(Teshupaixing, 4, 4)
    if paixing == "1" then
        if Fanbeiguize == "3" then
            str = str .. "同花顺(16倍)  "
        else
            str = str .. "同花顺(10倍)  "
        end
    end

    str = str .. "无限局 自动轮庄 庄家三局可下庄 闲家三局可离房 手动下庄 超时不续庄  "
    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "
    return str
end

function LeagueDeskInfoModule:GetZJHDes(op)
    local str = ""
    str = str .. "玩法: " .. self.modelData.GetChildGameName(self.deskInfo.subgameid) .. "       "
    str = str .. "局数: " .. op.maxinning .. "局  "

    str = str .. "跟注次数: "
    local genzhucishu = string.sub(op.playingmethod, 6, 6)
    if genzhucishu == "1" then
        str = str .. "10次\n"
    elseif genzhucishu == "2" then
        str = str .. "15次\n"
    else
        str = str .. "20次\n"
    end

    str = str .. "玩法选择:"
    local wanfaxuanze = string.sub(op.playingmethod, 3, 3)
    if wanfaxuanze == "1" then
        str = str .. "同花顺奖励5倍底分 "
    end

    wanfaxuanze = string.sub(op.playingmethod, 4, 4)
    if wanfaxuanze == "1" then
        str = str .. "豹子奖励10倍底分 "
    end

    wanfaxuanze = string.sub(op.playingmethod, 5, 5)
    if wanfaxuanze == "1" then
        str = str .. "散牌235大于AAA "
    elseif wanfaxuanze == "2" then
        str = str .. "散牌235大于所有豹子 "
    end

    wanfaxuanze = string.sub(op.playingmethod, 7, 7)
    if wanfaxuanze == "1" then
        str = str .. "双倍比牌分数"
    elseif wanfaxuanze == "0" then
        str = str .. "正常比牌分数"
    end

    str = str .. "\n押注设定: "
    local yazhu = string.sub(op.playingmethod, 1, 1)
    if yazhu == "1" then
        str = str .. "压满=押注X剩余轮数\n"
    elseif yazhu == "2" then
        str = str .. "压满=押注X所有轮数\n"
    else
        str = str .. "压满=双方玩家剩余金币数(较低一方)\n"
    end

    str = str .. "隐私选项: "
    local yinsi = op.forbidip
    if yinsi == 1 then
        str = str .. "禁止同IP玩家同桌   "
    else
        str = str .. "允许同IP玩家同桌   "
    end

    if op.hidehead == 1 then
        str = str .. "隐藏玩家头像"
    else
        str = str .. "显示玩家头像"
    end

    str = str .. "\n高级选项: "
    str = str .. "20秒自动弃牌 "
    str = str .. "随机加入同底分牌桌 "
    str = str .. "禁止中途加入 "
    str = str .. "禁止玩家旁观 "
    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "

    return str
end

function LeagueDeskInfoModule:GetSSSMPDes()
    local op = json.decode(self.deskInfo.op)

    local str = ""
    str = str .. "玩法: " .. self.modelData.GetChildGameName(self.deskInfo.subgameid) .. "       "
    str = str .. "局数: " .. op.maxinning .. "局   \n"
    str = str .. "马牌选择: "
    local MapaiType = string.sub(op.playingmethod, 5, 5)
    if MapaiType == "0" then
        str = str .. "红桃5  "
    elseif MapaiType == "1" then
        str = str .. "红桃10  "
    elseif MapaiType == "2" then
        str = str .. "红桃K  "
    end
    str = str .. "玩法选择: "

    local baibian = string.sub(op.playingmethod, 2, 2)
    if baibian == "0" then
        str = str .. "无王  "
    elseif baibian == "1" then
        str = str .. "有王  "
    elseif baibian == "2" then
        str = str .. "百变  "
    end

    local Duoyise = string.sub(op.playingmethod, 4, 4)
    if Duoyise == "0" then
        str = str .. "无多色  "
    elseif Duoyise == "1" then
        str = str .. "多一色  "
    end

    str = str .. "\n选牌时间: "
    local xuanpaishijian = string.sub(op.playingmethod, 3, 3)
    if xuanpaishijian == "0" then
        str = str .. "30秒  "
    elseif xuanpaishijian == "1" then
        str = str .. "1分钟  "
    elseif xuanpaishijian == "2" then
        str = str .. "2分钟  "
    end

    str = str .. "\n高级选项: 特殊牌型自行展示 "

    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "

    return str
end

function LeagueDeskInfoModule:GetSGDDes()
    local op = json.decode(self.deskInfo.op)

    local str = ""
    str = str .. "玩法: " .. self.modelData.GetChildGameName(self.deskInfo.subgameid) .. "       "
    str = str .. "局数: " .. op.maxinning .. "局   \n"
    str = str .. "最低下注: " .. op.betchip .. "  "
    str = str .. "下注封顶: " .. op.potchip .. "\n"
    local fapai = string.sub(op.playingmethod, 1, 1)

    str = str .. (fapai == "1" and "发牌暗一张  " or "发牌全暗  ")

    -- local xifen = string.sub(op.playingmethod, 2, 2)

    -- str = str..(xifen=="1" and "豹子喜分  " or "豹子无喜分  ")

    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "

    return str
end

function LeagueDeskInfoModule:GetYQMJDes(op)
    local majiang = require("package.public.module.leagueroom.leagueroom_yqmj")
    local rule = ModuleCache.Json.decode(op)
    return majiang.ChangeRuleDesc(rule)
end


function LeagueDeskInfoModule:GetMPQZDes()
    local op = json.decode(self.deskInfo.op)
    local str = ""

    str = str .. "玩法: " .. self.modelData.GetChildGameName(self.deskInfo.subgameid) .. "       "
    str = str .. "牌副数量: "
    local Paifushuliang = string.sub(op.playingmethod, 4, 4)
    if Paifushuliang == "1" then
        str = str .. "1副牌\n"
    elseif Paifushuliang == "2" then
        str = str .. "2副牌\n"
    end

    str = str .. "最大抢庄: "
    local Qiangzhuangbeishu = string.sub(op.playingmethod, 3, 3)
    if Qiangzhuangbeishu == "1" then
        str = str .. "1倍\n"
    elseif Qiangzhuangbeishu == "2" then
        str = str .. "2倍\n"
    elseif Qiangzhuangbeishu == "3" then
        str = str .. "3倍\n"
    elseif Qiangzhuangbeishu == "4" then
        str = str .. "4倍\n"
    end

    str = str .. "癞子设定: "
    local Laizi = string.sub(op.playingmethod, 5, 5)
    if Laizi == "1" then
        str = str .. "无王 "
    elseif Laizi == "2" then
        str = str .. "有王 "
    end
    Laizi = string.sub(op.playingmethod, 6, 6)
    if Laizi == "1" then
        str = str .. "无癞子 "
    elseif Laizi == "2" then
        str = str .. "有癞子 "
    end


    str = str .. "翻倍规则: "
    local Fanbeiguize = string.sub(op.playingmethod, 2, 2)
    if Fanbeiguize == "1" then
        str = str .. "牛七牛八x2/牛九x3/牛牛x4\n"
    elseif Fanbeiguize == "2" then
        str = str .. "牛八,牛九x2/牛牛x3\n"
    elseif Fanbeiguize == "3" then
        str = str .. "点子牛（是牛几就翻几倍）\n"
    elseif Fanbeiguize == "4" then
        str = str .. "无翻倍\n"
    end

    if Fanbeiguize ~= "4" then
        str = str .. "特殊牌型: "
        for i = 2, 12 do
            local paixing = string.sub(op.ext, i, i)
            if paixing == "1" then
                if Fanbeiguize == "3" then
                    str = str .. DouNiu_Define.NiuFanbeiDes[2][i-1] .. "  "
                else
                    str = str .. DouNiu_Define.NiuFanbeiDes[1][i-1] .. "  "
                end
            end
        end
    end

    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "
    return str
end


-- 观战
function LeagueDeskInfoModule:ToObGame()
    local gameType = tonumber(self.deskInfo.gameid)
    local packagename = ""
    if gameType == Room_Request_Data.GameType.DouNiu then
        packagename = ModuleCache.PackageManager.PackageName.DouNiu
    elseif gameType == Room_Request_Data.GameType.ZJH then
        packagename = ModuleCache.PackageManager.PackageName.ZJH
    elseif gameType == Room_Request_Data.GameType.PDK then
        packagename = ModuleCache.PackageManager.PackageName.PDK
    elseif gameType == Room_Request_Data.GameType.SSS then
        packagename = ModuleCache.PackageManager.PackageName.SSS
    end
    local opration = {}
    opration.type = 3

    local gamePackage = Game_Data.GamePackageName[self.deskInfo.gameid]
    ModuleCache.ModuleManager.show_module("public", "lwaiting")

    coroutine.start(function()
        while ModuleCache.PackageManager.loadingAssetBundleData[gamePackage] ~= nil do
            coroutine.wait(0.1)
        end
        -- 进房间 需要下载完成
        local updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info(gamePackage)
        if updateinfo ~= nil and #updateinfo > 0 then
            local szTips = Game_Data.GamePackageName_CN[gamePackage] .. "已加入下载队列，请等待下载完成"
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(szTips)
            ModuleCache.PackageManager.new_update_package_version(gamePackage, function()
                ModuleCache.ModuleManager.hide_module("public", "lwaiting")
                PB_Message_Manager.LeagueTableJoinS2C_Request(self.leagueData.leagueid, self.deskInfo.tableid,
                    ModuleCache.Json.encode(opration))
            end)
        else
            ModuleCache.ModuleManager.hide_module("public", "lwaiting")
            PB_Message_Manager.LeagueTableJoinS2C_Request(self.leagueData.leagueid, self.deskInfo.tableid,
                ModuleCache.Json.encode(opration))
        end
    end)

end

return LeagueDeskInfoModule
