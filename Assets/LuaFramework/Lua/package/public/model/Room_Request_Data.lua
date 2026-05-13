---------------------------------------------------------------------
-- REHallProject (C) CompanyName, All Rights Reserved
-- Created by: AuthorName
-- Date: 2019-09-23 14:52:45
---------------------------------------------------------------------

-- To edit this template in: Data/Config/Template.lua
-- To disable this template, check off menuitem: Options-Enable Template File

---@class Room_Request_Data
Room_Request_Data = {}

Room_Request_Data.GameType = {
	BRNN = 1300, -- 百人牛牛
	SSS = 200, --十三水
	DouNiu = 100, --斗牛
	ZJH = 300, --炸金花
	PDK = 400, --跑得快
	SGD = 1800, --三公斗
	PJ = 1000, --牌9
	SSSMP=2100
}


Room_Request_Data.ChildGameType = {
	SSS_DaQiang2  = 200001,  --十三水打枪2番
	SSS_DaQiang3  = 200002,  --十三水打枪3番
	SSS_DaQiang4  = 200003,  --十三水打枪4番 
	SSS_DaQiang5  = 200004,  --十三水打枪5番
	DOUNIU_NNSZ = 100001, --牛牛上庄
	DOUNIU_GDZJ = 100002, --固定庄家
	DOUNIU_ZYQZ = 100003, --自由抢庄
	DOUNIU_MPQZ = 100004, --明牌抢庄
	DOUNIU_TBNN = 100005, --通比牛牛
	DOUNIU_DCX = 100006, --大吃小
	PDK_LRSWZ  = 400001,  --2人15张
	PDK_SRSWZ = 400002,  ----3人15张
	PDK_LRSLZ  = 400003,  ----2人16张
	PDK_SRSLZ  = 400004,  ----3人16张

}

Room_Request_Data.DaQiangMultiple = {2, 4, 8, 16}

Room_Request_Data.Message_ID = {
	
	CMS_CAST_PaiJiuDiFen = 1003, --牌局底分
	CMS_CAST_BROperation = 1301, --操作
	CMS_CAST_LISTENREADY = 2100, --广播准备
	CMS_REQUEST_AUTHINFO = 2101, -- 准备请求
	CMS_CAST_RoomInfo = 2102, --房间信息
	CMS_CAST_CardPositionStatusList = 2103, --玩家信息
	CMD_RECEIVE_RoomConect = 2106, --房间连接返回
	CMS_RECEIVE_ExitResult = 2128, --解散房间
	CMS_RECEIVE_ExitComfirm = 2126, --退出确定
	CMS_REQUEST_ExitComfirmResult = 2127, --回答解散房间
	CMS_REQUEST_CardExit = 2129, --退出房间请求
	CMS_COMMON_BeforeExit = 2601, --退出房间之前请求和返回
	CMS_CAST_Countdown = 2139, --百人场状态
	CMS_CAST_FangWeiTuiZhus = 1108, --下注金额的变化
	CMS_CAST_PointsRemain = 2124, --玩家金额变化
	CMS_CAST_PJ2TuiZhu = 1101, --玩家下注
	CMS_CAST_SendCard = 2111, --发牌
	CMS_CAST_PaiJiuBankerList = 1009, --庄家例表信息
	CMS_CAST_WinLoseTrend = 1102, --输赢记录
	CMS_CAST_PointsChange = 2119, --金币变化
	CSM_CAST_Finish = 2123, --退出游戏
	CMS_CAST_RoundFinish = 2132, --局结算
	CMS_CAST_PaiJiuShangZhuang = 1008, --申请上庄和下庄
	CMS_CAST_TextMessage = 2151, --信息提示
	CMS_COMMON_BRDouOnlineList = 1309, --在线玩家
	CMS_CAST_CardReady = 2107, --准备
	CMS_CAST_CardSitDown = 2147, --坐下
	CMS_COMMON_XiaZhuang = 2141, --下庄
	CMS_CAST_CardNoice = 2202, --文字聊天
	CMS_CAST_ExpressCardNoice = 2203, --表情聊天
	CMS_REQUEST_CardExitApply = 2125, --退出房间请求
	CMS_CAST_PositionCode = 2105, --本人的位置
	CMS_CAST_ShowButtons = 2144, --按钮状态
	CMS_CAST_PlayerStatus = 2118, -- 玩家状态
	CMS_CAST_CardTotalSummary = 2122, --大结算信息
	CMS_CAST_CloseClientSocket = 2204, --关闭网络连接
	CMS_CAST_WatchSitDown = 2166, --观战玩家坐下
	CMS_CAST_CardVoice = 2201, --语音消息
	CMS_CAST_Error = 2150,	--错误提示
	CMS_CAST_SubGameExitRoom = 2169,	--服务器发送退出房间
	CMS_CAST_CancelDissoveRoom = 2170,	--取消解散房间
}

return Room_Request_Data
