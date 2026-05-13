---------------------------------------------------------------------
-- REHallProject (C) CompanyName, All Rights Reserved
-- Created by: AuthorName
-- Date: 2019-09-23 14:52:45
---------------------------------------------------------------------

-- To edit this template in: Data/Config/Template.lua
-- To disable this template, check off menuitem: Options-Enable Template File

---@class Room_Request_Data
local  RedEnvelopes_Static_Data = {}


RedEnvelopes_Static_Data.Message_ID = {
	
	CMS_RECEIVE_ROOMCONNECTED = 2106, --房间连接返回
	CMS_CAST_LISTENREADY = 2100, --广播准备
	CMS_REQUEST_AUTHINFO = 2101,  --开始
	CMS_CAST_PlayerStatus = 2118, -- 玩家状态
	CMS_CAST_ROOMINFO = 1428, --房间信息
	CMS_CAST_PositionCode = 2105, --玩家位置信息
	CMS_CAST_HBPointsRemain = 1415, --玩家货币
	CMS_CAST_HBShowButtons = 1402, --玩家按钮状态
	CMS_CAST_HBCountDown = 1412, --房间状态显示
	CMS_RECEIVE_HBPlayerInfos = 1413, --房间玩家信息返回
	CMS_RUQUEST_HBPlayerInfo = 1414, --房间玩家信息请求
	CMS_CAST_HBSystemText = 1426, --系统消息
	CMS_CAST_HBTextMessage = 1403, --正常消息
	CMS_CAST_HBAlertMessage = 1404, --飘字提示
	CMS_CAST_HBHongBao = 1408, --系统红包
	CMS_CAST_HBTake = 1409, --红包领取信息
	CMS_CAST_CLHongBao = 1425, --玩家红包
	CMS_COMMOM_HBOpen = 1407, --打开红包
	CMS_COMMOM_HBRequestDetail = 1411, --打开红包
	CMS_CAST_HBDetails = 1410, --纸包详情
	CMS_REQUEST_HBBet = 1405, --投注请求
	CMS_COMMOM_HBCheck = 1427, --打开红包请求和返回
	CMS_COMMON_BeforeExit = 2601, --退出房间之前请求和返回
	CMS_REQUEST_CardExit = 2129, --退出房间请求
	CMS_REQUEST_Auction = 1401, --竞庄请求
	CMS_REQUEST_HBLeaveBanker = 1406, --下庄请求
	CMS_REQUEST_CLGetSchema = 1424, --请求发送红包
	CMS_RECEIVE_CLSchemas = 1421, --请求发送红包返回
	CMS_REQUEST_SLSendHongBao = 1430, --发出红包请求
	CMS_REQUEST_SLGetSchema = 1431, --请求发送红包信息(扫雷)
	CMS_RECEIVE_SLSchema = 1432,--返回发送红色信息(扫雪)
	CMS_REQUEST_CLSendHongBao = 1420, --真正发红包请求
	CMS_REQUEST_CLShowResult = 1423, --请求红包结果
	CMS_RECEIVE_CLHongBaoResult = 1422, --返回红包结果


	CMS_CAST_RoundFinish = 2132, --局结束
	CMS_Request_ReloadUserInfo = 2207, --保险箱变动请求
}

RedEnvelopes_Static_Data.ShowMessage_Type = {
	SystemText = 1, --系统消息
	HBTextMessage = 2, --正常消息
	HBTake = 3, --红包信息
	HBHongBao = 4, --系统发红包
	CLHongBao = 5, --玩家红包
}

RedEnvelopes_Static_Data.REExpression = {
	['1'] = "[大笑]",
	['2'] = "[无情]",
	['3'] = "[傻眼]",
	['4'] = "[吃惊]",
	['5'] = "[吹气]",
	['6'] = "[张嘴]",
	['7'] = "[呲牙]",
	['8'] = "[吓尿]",
	['9'] = "[大笑]",
	['10'] = "[难过",
	['11'] = "[吓到]",
	['12'] = "[无眉]",
	['13'] = "[吐气]",
	['14'] = "[刺激]",
	['15'] = "[鸡眼]",
	['16'] = "[翘醉]",
	['17'] = "[失落]",
	['18'] = "[吐舌]",
	['19'] = "[亲亲]",
	['20'] = "[噘嘴]",
	['21'] = "[傲慢]",
	['22'] = "[横线]",
	['23'] = "[汗颜]",
	['24'] = "[无语]",
	['25'] = "[帅气]",
	['26'] = "[痴迷]",
	['27'] = "[馋舌]",
	['28'] = "[微笑]",
	['29'] = "[鬼脸]",
	['30'] = "[天使]",
	['31'] = "[笑抽]",
	['32'] = "[尬笑]",
	['33'] = "[开怀]",
	['34'] = "[开心]",
	['35'] = "[生气]",

}

RedEnvelopes_Static_Data.DataTimeType = {
	[1] = "今天",
	[2] = "昨天",
	[3] = "最近七天"
}

return RedEnvelopes_Static_Data
