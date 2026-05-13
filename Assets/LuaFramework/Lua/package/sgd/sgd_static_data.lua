---------------------------------------------------------------------
-- REHallProject (C) CompanyName, All Rights Reserved
-- Created by: AuthorName
-- Date: 2019-09-23 14:52:45
---------------------------------------------------------------------

-- To edit this template in: Data/Config/Template.lua
-- To disable this template, check off menuitem: Options-Enable Template File

---@class Room_Request_Data
local  SGD_Static_Data = {}


SGD_Static_Data.Message_ID = {
	CMS_CAST_BankerPlayer = 2137, --庄家位置
	CMS_CAST_ChipInfo = 2510, 
	CMS_CAST_ZJHCardsStatusList = 2304,
	CMD_CAST_ActionReply = 2303,
	CMD_CAST_CardOperation = 2301,
	CMD_CAST_AddChips = 2308,
	CMD_CAST_CardPlayAnimation = 2205,
	CMD_CAST_CardTotalSummary = 2122,
	CMD_CAST_Chips = 2307, --刷新筹码下注
	CMD_CAST_ComparePlayers = 2305,
	CMD_CAST_ReplyOperation = 2302,
	CMD_CAST_Countdown = 2139,
	CMD_CAST_HandlingPlayer = 2000,
	CMD_CAST_CompareResult = 2306,
	CMD_CAST_ZJHResult = 2300,
	CMD_CAST_SenCardAnimstatus = 2310,
	CMD_CAST_SGDJiesuan = 2120,
	CMD_CAST_ZJHRoundEnd = 2312, --到达最大轮数
	CMD_CAST_SendCard= 2217, --三公斗发牌
	CMD_CAST_SGDXiaZhu=2214,--三公斗下注
	CMD_CAST_SGDShowCard=2210,--三公斗亮牌
	CMD_CAST_SGDTanpai=2211,--三公斗摊牌
	--CMD_CAST_SGDTanpaiResult=2210,--三公斗摊牌结果
	CMD_CAST_SGDShowTanpai=2218,--三公斗显示摊牌按钮
	CMD_CAST_SGDCardsStatusList=2215,--三公斗牌状态
	CMD_CAST_SGDRoundStart=2219,--三公斗小局开始

}


SGD_Static_Data.Message_ID_REQUEST = {
	CMS_REQUEST_AddChips = 2308, 
	CMS_REQUEST_ReplyOperation = 2302, 

}

SGD_Static_Data.KuaiJieYu = {
	'快点吧，我等到花儿都谢了',
	'你的牌摆的太好了',
	'运气来了，真是挡也挡不住啊!',
	'快点下注吧，一会就没机会了',
	'看我通杀全场，这些钱全是我的',
	'交个朋友吧，以后一起打牌',
	'底牌亮出来，绝对吓死你',
	'别看牌，我们闷到底',
	'我加注了，你敢不敢跟',
	'我是庄家，谁敢挑战我',
	'不要吵了，专心玩游戏吧',
	'天灵灵地灵灵太上老君快显灵',
	'青山不改，绿水长流，后会有期',
	'再见了，我会想念大家的',
	'哎，输光啦，洗洗睡了',
	'风水轮流转，底裤都输光了',
}

SGD_Static_Data.BqConfig = {--图片前缀,组成动画的张数
	'1,3',
	'2,2',
	'3,2',
	'4,2',
	'5,2',
	'6,2',
	'7,2',
	'8,4',
	'9,2',
	'10,3',
	'11,2',
	'12,2',
}


SGD_Static_Data.REExpression = {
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

SGD_Static_Data.REExpressionConfig = {--表情前缀,表情音效数量
	'1,2',
	'2,2',
	'3,2',
	'4,2',
	'5,2',
	'6,2',
	'7,2',
	'8,2',
	'9,2',
	'10,2',
	'11,2',
	'12,2',
}



SGD_Static_Data.MaxPlayerCount = 10

return SGD_Static_Data
