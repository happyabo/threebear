local douniu_static_data = {}
douniu_static_data.Message_ID = {

	DouNiuStartround=2134, --小局开始

	DouNiuDifen=2138, --押注 或者 倍数

	DouNiuJiesuan=2120, --小局结算


}
douniu_static_data.Message_ID.REQUEST = {
	CMS_REQUEST_ShowCard = {
		id = 2135,
	}, --摊牌
	CMS_REQUEST_ValidNiu = {
		id = 2109,
	}, --算牛
}

douniu_static_data.Message_ID.CAST = {
	
	CMS_CAST_QiangZhuang = {
		id = 2140,
		funname = "QiangZhuang_Receive"
	}, --抢庄
	CMS_CAST_BankerPlayer = {
		id = 2137,
		funname = "BankerPlayer_Receive"
	}, --庄家
	--CMS_CAST_DiFen = {
	--	id = 2138,
	--	funname = "DiFen_Receive"
	--}, --加倍
	CMS_CAST_CardsStatusList  = {
		id = 2133,
		funname = "CardsStatusList_Receive"
	}, --牌
	CMS_CAST_ShowNiuResult = {
		id = 2136,
		funname = "ShowNiuResult_Receive"
	}, --显示牛
	CMS_CAST_NiuResult = {
		id = 2110,
		funname = "NiuResult_Receive"
	}, --牛X
}


douniu_static_data.Event = {
	NORMAL = {
		id = 100000,--普通消息(model往module的事件通知)
		funname = "Event_NORMAL"
	}, --普通消息(model往module的事件通知)
	COROUTINE = {
		id = 100001,--携程事件
		funname = "Event_COROUTINE"
	}, --携程

}

douniu_static_data.KuaiJieYu = {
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

douniu_static_data.BqConfig = {--图片前缀,组成动画的张数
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

douniu_static_data.REExpressionConfig = {--表情前缀,表情音效数量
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

--最大人数
douniu_static_data.MAX_PLAYERNUM = 10

return douniu_static_data