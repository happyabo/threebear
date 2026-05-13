
local Room_Type_Data = {}

Room_Type_Data.pdkTypeData = {
	playrNum = 2,    --人数：2/3
	type=1,          --1:经典玩法 / 2:十五张玩法
	souJu=1,         --1：黑桃三  /  2:随机
	boomChoose=1,    --1：炸弹可拆 / 2:不可拆
	fourForCards=1,  --1：四个带牌  /  2:不能带
	gamePlayOne=1,   --1：显示剩余手牌开启 /0:关闭 
	gamePlayTow=1,   --1：红桃10鸟开启 / 0:关闭
}
return Room_Type_Data
