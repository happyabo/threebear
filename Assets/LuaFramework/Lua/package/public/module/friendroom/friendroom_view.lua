local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Color = UnityEngine.Color

--- @class HallView : View
local FriendRoomView = class("friendRoomView", View)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ComponentTypeName
local ComponentUtil = ModuleCache.ComponentUtil
local ViewUtil = ModuleCache.ViewUtil
local Util = require('util.game_util')
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local atlasPath = 'public/module/friendroom/public_friendroom.atlas'


function FriendRoomView:initialize(...)
    View.initialize(self, "public/module/friendroom/public_windowfriendroom.prefab", "Public_WindowFriendRoom")
    
    -- 添加豆子按钮
    self.btn_AddBean = GetComponentWithPath(self.root, "room_HeaderGroup/Currency/Beans/btn_AddBeans", ComponentTypeName.Button)
    -- 添加钻石按钮
    self.btn_AddDiamond = GetComponentWithPath(self.root, "room_HeaderGroup/Currency/Diamond/btn_AddDiamond", ComponentTypeName.Button)
    
    -- 幸运抽奖按钮
    self.btn_Lottery = GetComponentWithPath(self.root, "room_HeaderGroup/btn_Lottery", ComponentTypeName.Button)
    -- 设置按钮
    self.btn_Setting = GetComponentWithPath(self.root, "room_HeaderGroup/btn_Setting", ComponentTypeName.Button)
    
    
    --[[
    玩家信息
    ]]
    -- 玩家头像
    self.imgPlayerHeadIcon = GetComponentWithPath(self.root, "room_HeaderGroup/User/Head/Img_Head", ComponentTypeName.Image)
    -- 玩家名称
    self.textPlayerName = GetComponentWithPath(self.root, "room_HeaderGroup/User/Name", ComponentTypeName.Text)
    -- 玩家等级
    self.textPlayerLevel = GetComponentWithPath(self.root, "room_HeaderGroup/User/Level", ComponentTypeName.Text)
    -- 玩家等级进度
    self.imgPlayerLevelProgress = GetComponentWithPath(self.root, "room_HeaderGroup/User/Level_Progress/Value", ComponentTypeName.Image)
    
    -- 玩家拥有的Bean数量
    self.textBeanNum = GetComponentWithPath(self.root, "room_HeaderGroup/Currency/Beans/text_Beans", ComponentTypeName.Text)
    -- 玩家拥有的Diamond数量
    self.textDiamondNum = GetComponentWithPath(self.root, "room_HeaderGroup/Currency/Diamond/text_Diamond", ComponentTypeName.Text)
    --公告信息
    self.text_Notice = GetComponentWithPath(self.root, "room_MessageInfo/text_Msg", ComponentTypeName.Text)
    
    --[[
    按钮组件
    ]]
    -- 创建房间
    self.btn_CreateRoom = GetComponentWithPath(self.root, "room_MainMenu/btn_CreateRoom", ComponentTypeName.Button)
    -- 加入房间
    self.btn_JoinRoom = GetComponentWithPath(self.root, "room_MainMenu/btn_JoinRoom", ComponentTypeName.Button)
    -- 幸运抽奖
    self.btn_Lottery = GetComponentWithPath(self.root, "room_HeaderGroup/btn_Lottery", ComponentTypeName.Button)
    -- 设置界面
    self.btn_Setting = GetComponentWithPath(self.root, "room_HeaderGroup/btn_Setting", ComponentTypeName.Button)
    -- 返回按钮
    self.btn_Return = GetComponentWithPath(self.root, "room_HeaderGroup/btn_Return", ComponentTypeName.Button)
    
    --[[
    对战信息
    ]]
    -- 存放Item的容器
    self.item_Content = GetComponentWithPath(self.root, "room_MainMenu/fightInfo/fightInfoList/v/c", ComponentTypeName.Transform)
    -- Item预制体
    self.item_RoomFightInfo = GetComponentWithPath(self.root, "room_MainMenu/fightInfo/fightInfoList/v/c/Item_RoomFightInfo", ComponentTypeName.Transform).gameObject
    
    -- 空对局列表
    self.nullList = GetComponentWithPath(self.root, "room_MainMenu/fightInfo/isNullList", ComponentTypeName.Transform).gameObject
    -- 微信分享按钮
    self.btn_WXShare = GetComponentWithPath(self.root, "room_MainMenu/fightInfo/isNullList/btn_WXShare", ComponentTypeName.Button)

end

function FriendRoomView:refrensh_playerinfo(playerInfo)
    self.textPlayerName.text = self.module.modelData.roleData.nickName
    self.text_Notice.text = self.module.modelData.roleData.notice
    -- self.imgPlayerHeadIcon.sprite = self.modelData.roleData.headIcon
    -- self.textPlayerLevel.text = self.modelData.roleData.level .. '级'
    self:Refrensh_Player_CurrencyInfo(playerInfo)
end


--[[
刷新Player的数据(View层) **********************************
]]
function FriendRoomView:Refrensh_Player_CurrencyInfo(playerInfo)
    
    if self.module.modelData.roleData.bean_Num == nil or self.module.modelData.roleData.diamond_Num == nil then
        return
    end
    
    if playerInfo == nil then
        playerInfo = {}
        playerInfo.coin = self.module.modelData.roleData.bean_Num
        playerInfo.diamond = self.module.modelData.roleData.diamond_Num
    end
    
    -- local result_Bean = 0
    -- local result_Diamond = 0
    -- if (math.floor(playerInfo.coin / 10000) > 0) then
    --     result_Bean = ((math.floor(playerInfo.coin / 10000) >= 1000) and string.format("%.0f", playerInfo.coin / 10000) .. "万" or string.format("%.1f", playerInfo.coin / 10000) .. "万")
    --     else
    --     result_Bean = playerInfo.coin
    -- end
    -- if (math.floor(playerInfo.diamond / 10000) > 0) then
    --     result_Diamond = ((math.floor(playerInfo.diamond / 10000) >= 1000) and string.format("%.0f", playerInfo.diamond / 10000) .. "万" or string.format("%.1f", playerInfo.diamond / 10000) .. "万")
    -- else
    --     result_Diamond = playerInfo.diamond
    -- end
    -- 刷新View数据
    self.textBeanNum.text = Util.format_number(playerInfo.coin)
    self.textDiamondNum.text = Util.format_number(playerInfo.diamond)
end


--[[

// 战绩详情
message BattleInfo{
optional int32 roomId = 1; //房间ID
optional int64 createRoomTime = 2; //对战时间
optional string overDataJson = 3; // 大结算数据
repeated ResultDataInfo resultDataJson = 4; //小结算数据
optional string jsonStr = 5;// 建房json
}

]]
-- 添加对局记录信息 Item
function FriendRoomView:Refrensh_Player_BattleInfo(roomBattleInfo)
    --HelpFun.LogMain("收到服务器查看战绩返回 code : " .. roomBattleInfo.code)
    ComponentUtil.SafeSetActive(self.nullList, (#roomBattleInfo.battleInfo < 1))
    for i = 1, #roomBattleInfo.battleInfo do
        local item_Prefab = nil
        if self.item_Content.childCount > i then
            item_Prefab = self.item_Content:GetChild(i).gameObject
        else
            item_Prefab = ComponentUtil.InstantiateLocal(self.item_RoomFightInfo, self.item_Content.gameObject)-- 生成预制体
        end
        local battleInfo = ModuleCache.Json.decode(roomBattleInfo.battleInfo[i].overDataJson)
        -- 拿到所需组件
        local text_RoomID = GetComponentWithPath(item_Prefab, "text_RoomID", ComponentTypeName.Text)
        local text_Date = GetComponentWithPath(item_Prefab, "text_Date", ComponentTypeName.Text)
        local text_RoomInfo = GetComponentWithPath(item_Prefab, "text_RoomInfo", ComponentTypeName.Text)

        -- 赋值
        text_RoomID.text = '房间号: ' .. roomBattleInfo.battleInfo[i].roomId -- 房间ID
        text_Date.text = os.date("%Y.%m.%d   %H:%M:%S", tonumber(roomBattleInfo.battleInfo[i].createRoomTime) / 1000)-- 对战时间

        -- "{"fapaiMode":1,"chupaiMode":1,"round":"6","playNum":3,"dizhuMode":1,"difenBeans":10,"timesLimit":1,"playTypeName":"HAI_NAN_DOU_DI_ZHU"}"
        local ruleInfo = ModuleCache.Json.decode(roomBattleInfo.battleInfo[i].jsonStr)
        text_RoomInfo.text = ruleInfo.playNum .. "人房 " .. (#roomBattleInfo.battleInfo[i].resultDataJson) .. "/" .. ruleInfo.round .. "局 " ..
        (ruleInfo.playTypeName == Room_Request_Data.GameType.DDZ and "斗地主" or (ruleInfo.playTypeName == Room_Request_Data.GameType.RunFast and "跑得快" or "双扣"))

        -- 判断游戏类型
        -- if ruleInfo.playTypeName == Room_Request_Data.GameType.DDZ then
        --     text_RoomInfo.text = text_RoomInfo.text .. "斗地主"
        -- elseif ruleInfo.playTypeName == Room_Request_Data.GameType.RunFast then
        --     text_RoomInfo.text = text_RoomInfo.text .. "跑得快"
        -- else
        --     text_RoomInfo.text = text_RoomInfo.text .. "双扣"
        -- end

        -- 房间规则
        -- text_RoomInfo.text =   ruleInfo.playNum .. "人房" .. ".".. self.cardNum.. "张牌." ..  (self.fapaiMode == 0 and "随机发牌" or "不洗牌") .. "." ..
        -- (self.firstOutCard%2 == 0 and "每局黑桃3" or (self.firstOutCard == 1 and "首局黑桃3" or "次局赢家")) .. "." ..
        -- (self.cardOutTime == 1 and "超时不出牌" or "超时自动出牌") .. "." ..
        -- (self.outCardType%2 == 0 and ((self.outCardType == 2 and "炸弹可拆" or "炸弹不可拆")) or (self.outCardType == 1 and "四带二" or "不可带"))

        self:Refrensh_RoomPlayerInfo(battleInfo, item_Prefab)-- 刷新对局中玩家的信息
        ComponentUtil.SafeSetActive(item_Prefab, true)-- 显示Item
    end
end


function FriendRoomView:Refrensh_RoomPlayerInfo(battleInfo, playerItem)
    --HelpFun.LogMain('Create Item At RoomFightInfoList =>')
    
    local text_Score = GetComponentWithPath(playerItem, "text_Score", ComponentTypeName.Text)-- 得分Text
    local whether_Victory = GetComponentWithPath(playerItem, "whether_Victory", ComponentTypeName.Image)
    
    for i = 1, 4 do
        local playerInfo = GetComponentWithPath(playerItem, "playerList/" .. i, ComponentTypeName.Transform).gameObject
        if battleInfo[i] ~= nil then
            local playerBattleInfo = ModuleCache.Json.decode(battleInfo[i])-- 解析对局信息
            local playerName = GetComponentWithPath(playerItem, "playerList/" .. i .. "/text_NickName", ComponentTypeName.Text)-- 玩家昵称
            local player_HeadIcon = GetComponentWithPath(playerItem, "playerList/" .. i .. "/img_HeadIcon", ComponentTypeName.Image)-- 玩家头像
            
            if self:JudgeCurrentPlayer(playerBattleInfo.uid) then -- 当前玩家信息
                text_Score.text = (playerBattleInfo.rs >= 0 and ("+" .. Util.format_number(playerBattleInfo.rs)) or (Util.format_number(playerBattleInfo.rs)))-- 得分赋值
                text_Score.color = (playerBattleInfo.rs > 0 and Color(1, 0.58, 0) or Color(0.25, 0.33, 0.45))
                local curVictory = (playerBattleInfo.rs >= 0 and (playerBattleInfo.rs == 0 and "ping" or "ying") or "shu")
                whether_Victory.sprite = ViewUtil.GetSpriteFromeAssetBundle(atlasPath, 'hall_haoyoufang_zi_' .. curVictory)-- 输赢Image赋值
            end
            
            playerName.text = playerBattleInfo.nickName -- 昵称赋值
            ComponentUtil.SafeSetActive(playerInfo, true)
        -- player_HeadIcon.sprite = battleInfo.headimg
        else
            ComponentUtil.SafeSetActive(playerInfo, false)
        end
    end


end

-- 判断是否是当前客户端玩家
function FriendRoomView:JudgeCurrentPlayer(playerUid)
    return playerUid == tonumber(self.modelData.roleData.userID)-- 玩家ID
end


return FriendRoomView
