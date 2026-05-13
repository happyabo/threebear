local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/recordpart/public_recordpart.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local class = require('lib.middleclass')
local recodepart_douniu = class("recodepart_douniu")
local json = require("cjson")

-- 创建item 并初始化
function recodepart_douniu:initialize(list, index)
    self.baibiancolor = Color.New(1, 218 / 255, 218 / 255, 1)
    self.info = list
    self.index = index
    self.root = ModuleCache.FunctionManager.InitGameObject("public/module/recordpart/playeritem_douniu.prefab",
                    "playerItem_DouNiu", self.view.gamerecordParent)
    self.view:InitItemNormal(self.root, list, index)
    self:InitDetail()
    self.root.name = tostring(index)
end

-- 初始化具体的
function recodepart_douniu:InitDetail()
    self.btnDetail = GetComponentWithPath(self.root, "btnDetail", ComponentTypeName.Button)
    self.btnNormal = GetComponentWithPath(self.root, "btnNormal", ComponentTypeName.Button)
    self.objNormal = GetComponentWithPath(self.root, "normal", ComponentTypeName.Transform).gameObject
    self.objDetail = GetComponentWithPath(self.root, "detail", ComponentTypeName.Transform).gameObject

    -- 详细按钮
    self.btnDetail.onClick:RemoveAllListeners()
    self.btnDetail.onClick:AddListener(function()
        ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
        self:OnClickBtnDetail()
    end)

    -- 收回详细按钮
    self.btnNormal.onClick:RemoveAllListeners()
    self.btnNormal.onClick:AddListener(function()
        ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
        self:OnClickBtnNormal()
    end)
end

-- 点击详细按钮事件
function recodepart_douniu:OnClickBtnDetail()
    -- Http请求获取详细信息
    local param = string.format("roomid=%s&roundnum=%d", self.view.module.roomid, self.index)

    if self.isloadingdata then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("数据加载中，请稍后再试")
        return
    end

    if self.bInitDetailOK then
        self:ShowDetailPanel()
        return
    end
    self.isloadingdata = true
    Util.GetRestResult("combatgains/detail", nil, param, "", function(ret)
        self.isloadingdata = false
        if ret == nil or ret == "" then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请求过快，请稍后再试")
            return
        end
        local data = ModuleCache.Json.decode(ret)
        if data.error_info ~= nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(data.error_info.message)
        else
            self:ShowDetailPanel(data)
        end
    end)
end

-- 详细面板
function recodepart_douniu:ShowDetailPanel(data)
    self.btnDetail.gameObject:SetActive(false)
    self.btnNormal.gameObject:SetActive(true)
    self.objNormal.gameObject:SetActive(false)
    self.objDetail.gameObject:SetActive(true)

    -- 设置背景图尺寸 并重置列表
    local nPlayerCount = #self.info.plist
    local bgrec = GetComponentWithPath(self.root, "detail/bg", ComponentTypeName.RectTransform)
    bgrec.sizeDelta = Vector2.New(bgrec.sizeDelta.x, 230 * (math.ceil(nPlayerCount / 5)))
    local size = 230 * (math.ceil(nPlayerCount / 5)) + 85
    self:SetSize(size)

    -- 如果已经生成 则退出
    if self.bInitDetailOK then
        return
    end

    local playerItem = GetComponentWithPath(self.root, "detail/temp", ComponentTypeName.Transform).gameObject
    playerItem:SetActive(false)
    local ItemParent = GetComponentWithPath(self.root, "detail/PlayerList", ComponentTypeName.Transform).gameObject

    for i = 1, #data.items do
        local plitem = ModuleCache.ComponentUtil.InstantiateLocal(playerItem, ItemParent)
        if plitem then
            plitem.name = tostring(i)
            local headImage = GetComponentWithPath(plitem, "head/icon/icon", ComponentTypeName.Image)
            HelpFun.DownLoadAndSetImage(data.items[i].userhead, headImage)
            local nameText = GetComponentWithPath(plitem, "head/name", ComponentTypeName.Text)
            nameText.text = data.items[i].usernick
            -- print("data.items[i].userid="..tostring(data.items[i].userid))
            -- print("self.modelData.userInfo.id="..tostring(self.modelData.userInfo.id))
            -- print("isself="..tostring(tonumber(data.items[i].userid) == self.modelData.userInfo.id))
            if tonumber(data.items[i].userid) == self.modelData.userInfo.id then
                nameText.text = string.format('<color=#DA0909FF>%s</color>', nameText.text)
            else
                nameText.text = string.format('<color=#004E7FFF>%s</color>', nameText.text)
            end

            local goldText = GetComponentWithPath(plitem, "head/point", ComponentTypeName.Text)
            local gold = tonumber(data.items[i].point)
            local str = ""
            if gold >= 0 then
                str = string.format('<color=#DA0909FF>+%s</color>', gold)
            else
                str = string.format('<color=#1B5803FF>%s</color>', gold)
            end
            goldText.text = str
            ModuleCache.ComponentManager.SafeSetActive(plitem.gameObject, true)

            -- 设置牌
            local arrCards = string.split(data.items[i].Cards, ",")
            for n = 1, #arrCards do
                local objCard = GetComponentWithPath(plitem, "cards/card" .. n, ComponentTypeName.Transform).gameObject
                local img = GetComponentWithPath(objCard, "", ComponentTypeName.Image)
                img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(
                                 "publictable/module/poker/publictable_poker.atlas", "card_" .. arrCards[n])
                objCard:SetActive(true)
                local jiao = GetComponentWithPath(img.gameObject, "jiao", ComponentTypeName.Transform).gameObject
                jiao:SetActive(false)
                if data.baibianCard ~= nil and data.baibianCard ~= json.null and data.baibianCard ~= "" then
                    local baibianstr = string.sub(data.baibianCard, 2, 3)
                    if string.find(arrCards[n], baibianstr, 1) ~= nil then
                        jiao:SetActive(true)
                        local imgs = ModuleCache.ComponentUtil.GetComponentsInChildren(objCard, ComponentTypeName.Image)
                        local len = imgs.Length
                        for j = 1, len do
                            imgs[j - 1].color = self.baibiancolor
                        end

                    end
                end
            end

            -- 设置庄与下注倍数
            local objBanker = GetComponentWithPath(plitem, "head/banker", ComponentTypeName.Transform).gameObject
            local objBankerTimes =
                GetComponentWithPath(plitem, "cards/times", ComponentTypeName.Transform).gameObject -- 庄家倍数
                
            local objScoreTimes =
                GetComponentWithPath(plitem, "cards/chip", ComponentTypeName.Transform).gameObject -- 闲家押注分数
                
            local txtTimes = GetComponentWithPath(plitem, "cards/Text", ComponentTypeName.Text)
            local bBanker = (data.items[i].nBanker == 1)
            objBanker:SetActive(bBanker)
            objBankerTimes:SetActive(bBanker)
            objScoreTimes:SetActive(not bBanker)
            if data.items[i].nBanker == 1 then -- 庄家
                txtTimes.text = "x" .. tostring(data.items[i].nBankerTimes)
            else
                txtTimes.text = "x" .. tostring(data.items[i].nAddScore)
            end

            -- 设置解散与破产标记
            if data.items[i].isBankRuptPlayer and data.items[i].isBankRuptPlayer ~= 0 then
                local obj = GetComponentWithPath(plitem, "head/pochan", ComponentTypeName.Transform).gameObject
                obj:SetActive(true)
            end

            -- 设置牛点数
            local picName = ""
            if data.items[i].SpecialNiuType == 0 then -- 普通牛
                if data.items[i].NiuPoint < 0 then
                    picName = "0"
                elseif data.items[i].NiuPoint < 10 then
                    picName = tostring(data.items[i].NiuPoint)
                else
                    picName = "10"
                end
            else
                local specialPic = {"n1", "n2", "n3", "n4", "n5", "n6", "n7", "n8", "n9", "n10", "n11"}
                picName = specialPic[data.items[i].SpecialNiuType]
            end
            local imgPoint = GetComponentWithPath(plitem, "cards/Point", ComponentTypeName.Image)
            imgPoint.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(
                                  "publictable/module/douniu/font/niupoint/" .. picName .. ".atlas", picName)
        end
        plitem:SetActive(true)
    end

    self.bInitDetailOK = true
end

-- 收回详细按钮事件
function recodepart_douniu:OnClickBtnNormal()
    self.btnDetail.gameObject:SetActive(true)
    self.btnNormal.gameObject:SetActive(false)
    self.objNormal.gameObject:SetActive(true)
    self.objDetail.gameObject:SetActive(false)

    -- 设置背景图尺寸 并重置列表
    self:SetSize(190)
end

-- 设置item尺寸
function recodepart_douniu:SetSize(value)

    local rTran = GetComponentWithPath(self.root, "", ComponentTypeName.RectTransform)
    v2 = rTran.sizeDelta
    rTran.sizeDelta = UnityEngine.Vector2(v2.x, value)

    self.root.transform.parent.gameObject:SetActive(false)
    self.root.transform.parent.gameObject:SetActive(true)

end

function recodepart_douniu:GetRuleDec(jsonOp, subgameid)
    local op = ModuleCache.Json.decode(jsonOp)
    local str = ""
    str = str .. "玩法: " .. self.modelData.GetChildGameName(subgameid) .. " "
    str = str .. "局数: " .. op.maxinning .. "局 "
    str = str .. "牌副数量: "
    local Paifushuliang = string.sub(op.playingmethod, 4, 4)
    if Paifushuliang == "1" then
        str = str .. "1副牌 "
    elseif Paifushuliang == "2" then
        str = str .. "2副牌 "
    end

    if subgameid == 100004 then
        str = str .. "最大抢庄: "
        local Qiangzhuangbeishu = string.sub(op.playingmethod, 3, 3)
        if Qiangzhuangbeishu == "1" then
            str = str .. "1倍 "
        elseif Qiangzhuangbeishu == "2" then
            str = str .. "2倍 "
        elseif Qiangzhuangbeishu == "3" then
            str = str .. "3倍 "
        elseif Qiangzhuangbeishu == "4" then
            str = str .. "4倍 "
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

    if subgameid == 100006 then

        str = str .. "最低下注: " .. op.betchip .. "  "
        str = str .. "下注封顶: " .. op.potchip .. " "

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
        str = str .. "牛七牛八x2/牛九x3/牛牛x4 "
    elseif Fanbeiguize == "2" then
        str = str .. "牛八,牛九x2/牛牛x3 "
    elseif Fanbeiguize == "3" then
        str = str .. "点子牛（是牛几就翻几倍） "
    elseif Fanbeiguize == "4" then
        str = str .. "无翻倍 "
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

return recodepart_douniu
