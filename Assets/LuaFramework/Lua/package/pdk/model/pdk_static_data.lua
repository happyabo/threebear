
local  PDK_Static_Data = {}


PDK_Static_Data.Message_ID = {
	CMS_CAST_HandlingPlayer = 2000,--出牌倒计时通知
	CMS_CAST_CardOperation = 2104,--具体操作状态通知
	CMS_ready = 2107,
	CMS_CAST_PointsChange = 2119,----玩家分数变化
	CMS_CAST_ShuangKouBriefSummary = 2120,----玩家结算
	CMS_CAST_Finish = 2123,----Finish
	CMS_CAST_PointsRemain = 2124,----玩家金额变化
	CMS_CAST_LeftCards = 2146,---玩家剩余牌通知
	CMS_CardClientOperationReply = 2152,--出牌请求
	CMS_CAST_CardActionFire = 2154,--自动出牌通知
	CMS_CardClientValidPlayCards = 2155,--能否出牌请求
	CMS_PDKValidPatterns = 2156, --有效无效牌型通知
	CMS_CAST_PointResult = 2165, --牌局分数变化
	CMS_CAST_PDKStatusList = 2801, --桌面卡牌状态广播
	CMS_CAST_PlaySpadeThree = 2802,--先手
	CMS_CAST_ShowLeftCard = 2808,---展示剩余手牌
	CMS_RECEIVE_ShowPlayCards = 2810, --建议出牌返回
	CMS_CAST_PDKBaoDan = 2804,--报单通知
	CMS_CAST_PDKBoomCalcPoints = 2167,--炸弹即时结算
}

PDK_Static_Data.PaiXing = {
	DanZhang = 1, --单张
	DuiZi = 2, --对子
	LianDui = 3, --连对
	ShuiZi = 4, --顺子
	ShangZhang = 5, --三张
	SiZhang = 6, --四张
	ZhaDan = 7, --炸弹
	FeiJi2 = 8, --2飞机
	FeiJi3 = 9, --3飞机
	FeiJi4 = 10, --4飞机
	FeiJi5 = 11, --5飞机
	FeiJi6 = 12, --6飞机
	ChongZha = 13, --重炸
	LianZha = 14, --连炸
}

PDK_Static_Data.KuaiJieYu = {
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

PDK_Static_Data.BqConfig = {--图片前缀,组成动画的张数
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

PDK_Static_Data.REExpression = {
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

PDK_Static_Data.REExpressionConfig = {--表情前缀,表情音效数量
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

return PDK_Static_Data
