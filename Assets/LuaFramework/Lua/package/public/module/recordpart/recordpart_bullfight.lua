local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/recordpart/public_recordpart.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local class = require('lib.middleclass')
local recodepart_douniu = class("recodepart_douniu")

--创建item 并初始化
function recodepart_douniu:initialize(list, index)
    self.info = list
    self.index = index
    self.root = ModuleCache.FunctionManager.InitGameObject("public/module/recordpart/playeritem_bullfight.prefab", "playerItem_Bullfight", self.view.gamerecordParent)
    self.view:InitItemNormal(self.root, list, index)
    self:InitDetail()
    self.root.name = tostring(index)
end



--初始化具体的
function recodepart_douniu:InitDetail()
    self.btnDetail = GetComponentWithPath(self.root, "btnDetail", ComponentTypeName.Button)
    self.btnNormal = GetComponentWithPath(self.root, "btnNormal", ComponentTypeName.Button)
    self.objNormal = GetComponentWithPath(self.root, "normal", ComponentTypeName.Transform).gameObject
    self.objDetail = GetComponentWithPath(self.root, "detail", ComponentTypeName.Transform).gameObject

    --详细按钮
    self.btnDetail.onClick:RemoveAllListeners()
    self.btnDetail.onClick:AddListener(function()
        ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
        self:OnClickBtnDetail()
    end)

    --收回详细按钮
    self.btnNormal.onClick:RemoveAllListeners()
    self.btnNormal.onClick:AddListener(function()
        ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
        self:OnClickBtnNormal()
    end)
end

--点击详细按钮事件
function recodepart_douniu:OnClickBtnDetail( )
    --Http请求获取详细信息
    local index = self.view.module.data.roundnumber
    local param = string.format("roomid=%s&roundnum=%d",self.view.module.roomid, index)

    if self.isloadingdata then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("数据加载中，请稍后再试")
        return
    end

    if self.bInitDetailOK then
        self:ShowDetailPanel()
        return
    end
    self.isloadingdata=true

    Util.GetRestResult("combatgains/detail", nil, param,"",function(ret)
        self.isloadingdata=false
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

--详细面板
function recodepart_douniu:ShowDetailPanel(data)
    self.btnDetail.gameObject:SetActive(false)
    self.btnNormal.gameObject:SetActive(true)
    self.objNormal.gameObject:SetActive(false)
    self.objDetail.gameObject:SetActive(true)

    --设置背景图尺寸 并重置列表
    self:SetSize(300)       --2人

    --如果已经生成 则退出
    if self.bInitDetailOK then
        return
    end

    local playerItem = GetComponentWithPath(self.root, "detail/temp", ComponentTypeName.Transform).gameObject
    playerItem:SetActive(false)
    local ItemParent =  GetComponentWithPath(self.root, "detail/PlayerList", ComponentTypeName.Transform).gameObject

    for i=1,#data.items do
        local plitem = ModuleCache.ComponentUtil.InstantiateLocal(playerItem, ItemParent)
        if plitem then
            plitem.name = tostring(i)
            local headImage = GetComponentWithPath(plitem, "head/icon/icon", ComponentTypeName.Image)
            HelpFun.DownLoadAndSetImage(data.items[i].userhead, headImage)
            local nameText = GetComponentWithPath(plitem, "head/name", ComponentTypeName.Text)
            nameText.text = data.items[i].usernick
            if tonumber(data.items[i].userid) == self.modelData.userInfo.id then
                nameText.text = string.format('<color=#DA0909FF>%s</color>', nameText.text)
            else
                nameText.text = string.format('<color=#004E7FFF>%s</color>', nameText.text)
            end
            
            local goldText = GetComponentWithPath(plitem, "head/point", ComponentTypeName.Text) 
            local gold = tonumber(data.items[i].point)
            local str = ""
            if gold >= 0  then
                str = string.format('<color=#DA0909FF>+%s</color>',gold )
            else
                str = string.format('<color=#1B5803FF>%s</color>',gold )
            end
            goldText.text = str
            ModuleCache.ComponentManager.SafeSetActive(plitem.gameObject, true) 

            --设置牌
            local arrCards = string.split(data.items[i].Cards, ",")
            for n=1, #arrCards do
                local objCard = GetComponentWithPath(plitem, "cards/card" .. n, ComponentTypeName.Transform).gameObject
                local img = GetComponentWithPath(objCard, "", ComponentTypeName.Image)
                img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("publictable/module/poker/publictable_poker.atlas", "card_" .. arrCards[n])
                objCard:SetActive(true)
            end

            --设置庄与下注倍数
            local objBanker = GetComponentWithPath(plitem, "head/banker", ComponentTypeName.Transform).gameObject
            local objBankerTimes = GetComponentWithPath(plitem, "cards/times", ComponentTypeName.Transform).gameObject  --庄家倍数
            local objScoreTimes = GetComponentWithPath(plitem, "cards/chip", ComponentTypeName.Transform).gameObject   --闲家押注分数
            local txtTimes = GetComponentWithPath(plitem, "cards/Text", ComponentTypeName.Text)
            local bBanker = (data.items[i].nBanker == 1)
            objBanker:SetActive(bBanker)
            objBankerTimes:SetActive(bBanker)
            objScoreTimes:SetActive(not bBanker)
            if data.items[i].nBanker == 1 then  --庄家
                txtTimes.text = "x" .. tostring(data.items[i].nBankerTimes)
            else
                txtTimes.text =  tostring(data.items[i].nAddScore)
            end

            --设置牛点数
            local picName = ""
            if data.items[i].SpecialNiuType == 0 then   --普通牛
                if data.items[i].NiuPoint < 0 then
                    picName = "0"
                elseif data.items[i].NiuPoint < 10 then
                    picName = tostring(data.items[i].NiuPoint)
                else
                    picName = "10"
                end
            else
                local specialPic = {"n1", "n2", "n3", "n4", "n5", "n6" , "n7", "n8", "n9", "n10", "n11"}
                picName = specialPic[data.items[i].SpecialNiuType]
            end
            local imgPoint = GetComponentWithPath(plitem, "cards/Point", ComponentTypeName.Image)
            imgPoint.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("publictable/module/douniu/font/niupoint/".. picName .. ".atlas", picName)

            --设置解散与破产标记
            local ispochan = false
            if data.items[i].isBankRuptPlayer and data.items[i].isBankRuptPlayer ~= 0 then
                local obj = GetComponentWithPath(plitem, "head/pochan", ComponentTypeName.Transform).gameObject
                obj:SetActive(true)
                ispochan = true
            end

            print("ispochan="..tostring(ispochan)..",isMostWinFlag="..tostring(data.items[i].isMostWinFlag))
            --破产和下面这些标记冲突
            if not ispochan and data.items[i].isMostWinFlag then
                local objwintop = GetComponentWithPath(plitem, "head/wintop", ComponentTypeName.Transform).gameObject
                local objdrink = GetComponentWithPath(plitem, "head/drink", ComponentTypeName.Transform).gameObject               
                local objguodi0 = GetComponentWithPath(plitem, "head/guodi0", ComponentTypeName.Transform).gameObject
                
                if data.items[i].isMostWinFlag == 1 then
                    --封顶
                    objwintop:SetActive(true)
                    objdrink:SetActive(false)
                    objguodi0:SetActive(false)
                elseif data.items[i].isMostWinFlag == 2 then
                    --喝水
                    objwintop:SetActive(false)
                    objdrink:SetActive(true)
                    objguodi0:SetActive(false)
                elseif data.items[i].isMostWinFlag == 3 then
                    --锅底清零
                    objwintop:SetActive(false)
                    objdrink:SetActive(false)
                    objguodi0:SetActive(true)
                else
                    objwintop:SetActive(false)
                    objdrink:SetActive(false)
                    objguodi0:SetActive(false)
                end
            end
        end
        plitem:SetActive(true)
    end

    self.bInitDetailOK = true
end

--收回详细按钮事件
function recodepart_douniu:OnClickBtnNormal( )
    self.btnDetail.gameObject:SetActive(true)
    self.btnNormal.gameObject:SetActive(false)
    self.objNormal.gameObject:SetActive(true)
    self.objDetail.gameObject:SetActive(false)

    --设置背景图尺寸 并重置列表
    self:SetSize(190)
end

--设置item尺寸
function recodepart_douniu:SetSize(value)
    

    local rTran = GetComponentWithPath(self.root, "", ComponentTypeName.RectTransform)
    v2 = rTran.sizeDelta
    rTran.sizeDelta = UnityEngine.Vector2(v2.x, value)

    self.root.transform.parent.gameObject:SetActive(false)
    self.root.transform.parent.gameObject:SetActive(true)

end

function recodepart_douniu:GetRuleDec(jsonOp)
    local op = ModuleCache.Json.decode(jsonOp)
    local str = ""
    str = str .. "玩法: " .. "无限斗  "
    local autoStartPlayer = op.autostartplayer
     if autoStartPlayer == 2 then
          str = str .. "满2人开桌  "
     elseif autoStartPlayer == 3 then
          str = str .. "满2人开桌  "
     end
    str = str .. "锅底分数: " .. op.potchip .. "分 "
    str = str .. "最低下注: " .. op.betchip .. "分 "
    str = str .. "射门分数: " .. op.shotpoint .. "%     "
    str = str .. "下庄分数: " .. op.potlowestchip .. "分 "
    str = str .. "牌副数量: "
    local Paifushuliang = string.sub(op.playingmethod, 3, 3)
    if Paifushuliang == "1" then
        str = str .. "1副牌 "
    elseif Paifushuliang == "2" then
        str = str .. "2副牌 "
    end

    str = str .. "翻倍规则: "
    local Fanbeiguize = string.sub(op.playingmethod, 1, 1)
    if Fanbeiguize == "1" then
        str = str .. "牛七牛八x2/牛九x3/牛牛x4 "
    elseif Fanbeiguize == "2" then
        str = str .. "牛八,牛九x2/牛牛x3 "
    elseif Fanbeiguize == "3" then
        str = str .. "点子牛（是牛几就翻几倍） "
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
    str =op.voicesetting==0 and  str .. "  允许语音聊天  " or str .. "  禁止语音聊天  "
    return str
end

return recodepart_douniu