---------------------------------------------------------------------
-- REHallProject (C) CompanyName, All Rights Reserved
-- Created by: AuthorName
-- Date: 2019-09-23 14:52:45
---------------------------------------------------------------------

-- To edit this template in: Data/Config/Template.lua
-- To disable this template, check off menuitem: Options-Enable Template File

---@class Room_Request_Data
local  BaiRenNiuNiu_Static_Data = {}


BaiRenNiuNiu_Static_Data.Message_ID = {
	
	CMS_RECEIVE_BRDouNiuCardsStatusList = 1307, --当前桌上的牌
	CMS_CAST_BRDouNiuStatusList = 1304, --押注情况
	CMS_CAST_ShowBRDouNiuResult = 1305, --牌型结果
}

BaiRenNiuNiu_Static_Data.ShowMessage_Type = {
	SystemText = 1, --系统消息
	HBTextMessage = 2, --正常消息
	HBTake = 3, --红包信息
	HBHongBao = 4, --系统发红包
	CLHongBao = 5, --玩家红包
}

BaiRenNiuNiu_Static_Data.REExpression = {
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

BaiRenNiuNiu_Static_Data.DataTimeType = {
	[1] = "今天",
	[2] = "昨天",
	[3] = "最近七天"
}

return BaiRenNiuNiu_Static_Data
