---------------------------------------------------------------------
-- REHallProject (C) CompanyName, All Rights Reserved
-- Created by: AuthorName
-- Date: 2019-09-23 14:52:45
---------------------------------------------------------------------

-- To edit this template in: Data/Config/Template.lua
-- To disable this template, check off menuitem: Options-Enable Template File

---@class Room_Request_Data
local DouDiZhu_Static_Data = {}

DouDiZhu_Static_Data.OperType = {
	BuQiangDiZhu = -2, --不抢地主
	BuJiaoDiZhu =  -1, --不叫地主
	WaitForOther = 0, --等待别人操作
	JiaoDiZhu = 4, --叫地主
	QiangDiZhu = 5, --抢地主
	OutCard = 6, --出牌
	YaoBuQi = 7, --要不起
	IsPassed = 8, --已过牌
	IsOver = 9, --出完牌
	DiPai = 10, --底牌
}

--牌型
DouDiZhu_Static_Data.PaiXing = {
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

DouDiZhu_Static_Data.Message_ID = {
	
	CMD_CAST_Begin = 2301, --广播开始
	CMD_CAST_FaiPa = 2302, --广播发牌
	CMD_CAST_WhoOperate = 2303, --广播谁操作
	CMD_CAST_WhoOperateOver = 2304, --广播谁操作完成
	CMD_REQUEST_QiangDiZhu = 2305, --抢地主请求
	CMD_RECEIVE_QiangDiZhu = 2306, --抢地主接返回
	CMD_CAST_DiZhu = 2307, --地主和底牌
	CMS_REQUEST_OutCard = 2308, --出牌请求
	CMS_RECEIVE_OutCard = 2309, --出牌返回
	CMS_REQUEST_Pass = 2310, --过牌请求
	CMS_RECEIVE_Pass = 2311, --过牌返回
	CMS_REQUEST_Prompt = 2312, --提示请求
	CMS_RECEIVE_Prompt = 2313, --提示请求
	CMD_CAST_JieSuan = 2314, --结算广播
}

DouDiZhu_Static_Data.PlayerCardCount = 17 --斗地主农民的牌
DouDiZhu_Static_Data.PaiBackSpriteName = "poker_0_0" --牌背的图片名字

return DouDiZhu_Static_Data
