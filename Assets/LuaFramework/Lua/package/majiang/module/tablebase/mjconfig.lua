local MJ_Config = {}


MJ_Config.MAX_OUTCARD_COUNT = 40	--最多出牌张数
MJ_Config.MAX_FLOWER_COUNT = 16		--最多花牌张数
MJ_Config.MAX_PLAYERNUM = 4         --最大人数

MJ_Config.mammonCardCode = "NO"		--财神牌 默认为NO
MJ_Config.caiTemp1 = nil			--财神牌标记1
MJ_Config.caiTemp2 = nil			--财神牌标记2

MJ_Config.KEY_CARD_BACK = "MJ_CARD_BACK"     --牌背
MJ_Config.KEY_BACKGROUND = "MJ_BACKGROUND"  --背景
MJ_Config.KEY_DOUBLE_CLICK_OUT_CARD = "MJ_DOUBLE_CLICK_OUT_CARD"    --双击出牌
MJ_Config.KEY_DRAG_OUT_CARD = "MJ_DRAG_OUT_CARD"        --滑动出牌

--牌的ID
MJ_Config.Card_ID = {}

--初始化麻将牌的ID(排序的时候 会打乱 这里重置)
function MJ_Config.InitCardID()
	--万子
	MJ_Config.Card_ID["W1"] = 1
	MJ_Config.Card_ID["W2"] = 2
	MJ_Config.Card_ID["W3"] = 3
	MJ_Config.Card_ID["W4"] = 4
	MJ_Config.Card_ID["W5"] = 5
	MJ_Config.Card_ID["W6"] = 6
	MJ_Config.Card_ID["W7"] = 7
	MJ_Config.Card_ID["W8"] = 8
	MJ_Config.Card_ID["W9"] = 9
	--条子
	MJ_Config.Card_ID["T1"] = 11
	MJ_Config.Card_ID["T2"] = 12
	MJ_Config.Card_ID["T3"] = 13
	MJ_Config.Card_ID["T4"] = 14
	MJ_Config.Card_ID["T5"] = 15
	MJ_Config.Card_ID["T6"] = 16
	MJ_Config.Card_ID["T7"] = 17
	MJ_Config.Card_ID["T8"] = 18
	MJ_Config.Card_ID["T9"] = 19
	--筒子
	MJ_Config.Card_ID["B1"] = 21
	MJ_Config.Card_ID["B2"] = 22
	MJ_Config.Card_ID["B3"] = 23
	MJ_Config.Card_ID["B4"] = 24
	MJ_Config.Card_ID["B5"] = 25
	MJ_Config.Card_ID["B6"] = 26
	MJ_Config.Card_ID["B7"] = 27
	MJ_Config.Card_ID["B8"] = 28
	MJ_Config.Card_ID["B9"] = 29
	--东南西北中发白
	MJ_Config.Card_ID["F1"] = 31
	MJ_Config.Card_ID["F2"] = 32
	MJ_Config.Card_ID["F3"] = 33
	MJ_Config.Card_ID["F4"] = 34
	MJ_Config.Card_ID["Z1"] = 41
	MJ_Config.Card_ID["Z2"] = 42
	MJ_Config.Card_ID["Z3"] = 43

	MJ_Config.Card_ID["H1"] = 51
	MJ_Config.Card_ID["H2"] = 52
	MJ_Config.Card_ID["H3"] = 53
	MJ_Config.Card_ID["H4"] = 54
	MJ_Config.Card_ID["H5"] = 55
	MJ_Config.Card_ID["H6"] = 56
	MJ_Config.Card_ID["H7"] = 57
	MJ_Config.Card_ID["H8"] = 58
end


MJ_Config.KuaiJieYu = {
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

MJ_Config.BqConfig = {--图片前缀,组成动画的张数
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

MJ_Config.REExpressionConfig = {--表情前缀,表情音效数量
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

return MJ_Config