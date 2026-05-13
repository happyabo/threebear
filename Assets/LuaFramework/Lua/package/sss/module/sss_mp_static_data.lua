---------------------------------------------------------------------
-- REHallProject (C) CompanyName, All Rights Reserved
-- Created by: AuthorName
-- Date: 2019-09-23 14:52:45
---------------------------------------------------------------------

-- To edit this template in: Data/Config/Template.lua
-- To disable this template, check off menuitem: Options-Enable Template File

---@class Room_Request_Data
local  SSS_MP_Static_Data = {}


SSS_MP_Static_Data.Message_ID = {
	
	CMS_MapaiStartround = 2185,--百变




	CMS_RECEIVE_CardsStatusList = 2195, --当前桌上的牌
	CMS_CAST_ThirteenSingleRoadChoices = 2186, --选牌
	CMS_COMMON_ThirteenSingleChoice = 2187, --选牌请求和返回
	CMS_CAST_RoadsPrepare = 2116, --选牌完成
	CMS_CAST_RoadPoints = 2190, --分数显示
	CMS_CAST_BigAnimation = 2130, --特殊牌型的动画
	CMS_CAST_ThirteenSpecialChoice = 2194, --特殊牌型
	CMS_CAST_BankerPlayer = 2137, --庄家位置
	CMS_CAST_Shot = 2189, --打枪
	CMS_CAST_ShowRoad = 2188, --显示牌
	CMS_CAST_PointResult = 2191, --牌局分数结果
	CMS_CAST_ChooseSpecialCard=2193 --选择特殊牌型
}
--
SSS_MP_Static_Data.KuaiJieYu = {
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

SSS_MP_Static_Data.BqConfig = {--图片前缀,组成动画的张数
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

SSS_MP_Static_Data.REExpression = {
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

SSS_MP_Static_Data.REExpressionConfig = {--表情前缀,表情音效数量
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

SSS_MP_Static_Data.MaxPlayerCount = 8


SSS_MP_Static_Data.mapaicolor=Color.New(184/255,255/255,196/255,1)
SSS_MP_Static_Data.baibiancolor=Color.New(255/255,210/255,210/255,1)


return SSS_MP_Static_Data
