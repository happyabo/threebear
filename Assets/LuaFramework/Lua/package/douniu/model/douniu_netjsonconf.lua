local Room_Request_Data = require('package.public.model.Room_Request_Data')
local douniu_static_data = require('package.douniu.model.douniu_static_data')
local douniu_cast = douniu_static_data.Message_ID.CAST

DouNiu_NetJsonConf = {} --json字段和C#字段名字的对应配置

DouNiu_NetJsonConf["base"] =
{
	sm = "sleepInMilliSec",
	nci = "needCutIn",
	id = "id",
	guid = "guid",
}

DouNiu_NetJsonConf[Room_Request_Data.Message_ID.CMS_CAST_RoomInfo] = 
{
	gt = "gametype",
	rn = "roomnum",
	rt = "roomtype",
	rdn = "roundnum",
	rdl = "roundlimit",
	mpc = "maxplayercount",
	pt = "paytype",
	rd = "roomdesc",
	srt = "shareroomtitle",
	srd = "shareroomdesc",
	rdd = "roomdescdetail",
	skt = "skPlayType",
	pdkt = "pdkPlayType",
	il = "infolist",
	df = "difeng",
	bt = "bankertype",
	canShuff = "canShuff",
	tt = "limitTime",
	crd = "copyroomdesc",
	rate = "rate",
	scc = "showCardCaculator",
}

DouNiu_NetJsonConf[Room_Request_Data.Message_ID.CMS_CAST_Countdown] = 
{
	pcode = "pcode",
	cd = "CdDesc",
	cp = "cdtype",
}

DouNiu_NetJsonConf[Room_Request_Data.Message_ID.CMS_CAST_CardPositionStatusList] = 
{
	items = "items",
	tableconf_items = {
		uid = "uid",
		un = "username",
		ua = "useravatar",
		sex = "sex",
		pr = "pointsRemain",
		ap = "autoPlay",
		pn = "positionName",
		cip = "clientip",
		lo = "longitude",
		la = "latitude",
		addr = "address",
		pcode = "pcode",
		ir = "isrich",
		im = "ismathematician",
		ib = "isbanker",
		ire = "isrealplayer",
	}
}

DouNiu_NetJsonConf[Room_Request_Data.Message_ID.CMS_CAST_PlayerStatus] = 
{
	pc = "pcode",
	ol = "online",
	bz = "busy",
	rd = "ready",
	readystatus = "readystatus",
	rp = "roundPlaying",
	watchstatus="watchstatus",
}

DouNiu_NetJsonConf[Room_Request_Data.Message_ID.CMS_CAST_ShowButtons] = 
{
	ss = "showStart",
	ssf = "showShareFriend",
	scc = "showCutCards",
}

DouNiu_NetJsonConf[Room_Request_Data.Message_ID.CMS_COMMON_BeforeExit] = 
{
	exittype = "exittype",
}

DouNiu_NetJsonConf[Room_Request_Data.Message_ID.CMS_CAST_PointsChange] = 
{
	pcode = "pcode",
	pt = "points",
	pc = "pcodelist",
	wl = "wllist",
	tableconf_wl = {
		wf = "wlflag",
		fw = "fangwei",
	}
}

DouNiu_NetJsonConf[douniu_cast.CMS_CAST_QiangZhuang.id] = 
{
	qs = "qzlist",
	bp = "banktype",
	pcode = "pcode",
	st = "status"
}


DouNiu_NetJsonConf[douniu_cast.CMS_CAST_BankerPlayer.id] = 
{
	pl = "pcodelist",
	as = "animstatus",
	pcode = "pcode",
}

DouNiu_NetJsonConf[douniu_cast.CMS_CAST_CardsStatusList.id] = 
{
	items = "items",
	tableconf_items= {
		pcode = "pcode",
		hc = "handCards",
		hcc = "handCardsCount",
		icp = "isCardPrepare",
		nr = "niuResult",
		df = "difen",
		rp = "RoundPlaying",
		tableconf_nr = {
			cs = "Cards",
			lc = "LastCard",
			np = "NiuPoint",
			nm = "NiuMultiple",
			snt = "SpecialNiuType",
		}
	}
}

--DouNiu_NetJsonConf[douniu_cast.CMS_CAST_TotalSummary.id] = 
--{
--	lcd = "leftConnerDesc",
--	rcd = "rightConnerDesc",
--	items = "items",
--	dn = "displayNow",
--	tableconf_items = {
--		pcode = "pcode",
--		uid = "uid",
--		nn = "nickname",
--		a = "avatar",
--		wt = "winTimes",
--		et = "equalTimes",
--		lt = "loseTimes",
--		s = "socre",
--		irc = "isRoomCreator",
--		ibw = "isBigWinner",
--		idsc = "itemDesc"
--	}
--}

DouNiu_NetJsonConf[Room_Request_Data.Message_ID.CMS_CAST_SendCard] = 
{
	pcode = "pcode",
	fwc = "fangweicode",
	cardsCount = "cardsCount",
	cards = "cards",
	bt = "bankerType",
	st = "status",
}

DouNiu_NetJsonConf[douniu_cast.CMS_CAST_ShowNiuResult.id] = 
{
	pcode = "pcode",
	nr = "niuResult",
	tableconf_nr = {
			cs = "Cards",
			lc = "LastCard",
			np = "NiuPoint",
			nm = "NiuMultiple",
			snt = "SpecialNiuType",
		}
}

DouNiu_NetJsonConf[douniu_cast.CMS_CAST_NiuResult.id] = 
{
	cs = "Cards",
	lc = "LastCard",
	np = "NiuPoint",
	nm = "NiuMultiple",
	snt = "SpecialNiuType",
}