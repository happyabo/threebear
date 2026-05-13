-- 存放本游戏的数据
Game_Data = {}

-- 游戏ID
Game_Data.GameID = {
    DouNiu  = 100,      -- 斗牛
    MPQZ    =101,       --名牌抢庄（无限） 
    SSS     = 200,      -- 十三水
    ZJH     = 300,      -- 炸金花
    PDK     = 400,      -- 跑得快
    PJ      = 1000,     -- 牌9
    BRNN    = 1300,     -- 百人牛牛
    SGD     = 600, 		-- 三公斗
    DGN     = 500, 		-- 斗公牛
    SSSMP   = 2100,		--十三水马牌 
    WZMJ    = 1,     	--温州麻将
    YQMJ    = 2,     	--乐清麻将
    SCMJ    = 4,     	--四川麻将
}

Game_Data.GamePackageName = {}
Game_Data.GamePackageName[Game_Data.GameID.BRNN]    = "douniu_br"
Game_Data.GamePackageName[Game_Data.GameID.DouNiu]  = "douniu"
Game_Data.GamePackageName[Game_Data.GameID.SSS]     = "sss"
Game_Data.GamePackageName[Game_Data.GameID.ZJH]     = "goldflower"
Game_Data.GamePackageName[Game_Data.GameID.PDK]     = "pdk"
Game_Data.GamePackageName[Game_Data.GameID.SGD]     = "sgd"
Game_Data.GamePackageName[Game_Data.GameID.PJ]      = "pj"
Game_Data.GamePackageName[Game_Data.GameID.DGN]     = "bullfight"
Game_Data.GamePackageName[Game_Data.GameID.SSSMP]   = "sssmp"
Game_Data.GamePackageName[Game_Data.GameID.WZMJ]    = "majiang"
Game_Data.GamePackageName[Game_Data.GameID.YQMJ]    = "majiang"
Game_Data.GamePackageName[Game_Data.GameID.SCMJ]    = "majiang13"
Game_Data.GamePackageName[Game_Data.GameID.MPQZ]    = "mpqz"

Game_Data.GamePackageName_CN = {}
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.BRNN]]      = "百人牛牛"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.DouNiu]]    = "斗牛"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.SSS]]       = "十三水"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.ZJH]]       = "炸金花"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.PDK]]       = "跑得快"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.SGD]]       = "三公斗"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.PJ]]        = "牌九"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.DGN]]       = "斗公牛"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.SSSMP]]     = "福建马牌"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.WZMJ]]      = "温州麻将"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.YQMJ]]      = "乐清麻将"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.SCMJ]]      = "四川麻将"
Game_Data.GamePackageName_CN[Game_Data.GamePackageName[Game_Data.GameID.MPQZ]]      = "明牌抢庄"


Game_Data.RoomBaseChipType = {
    One = 1, -- 10分以下可定任意分值 10分以上只能为10的整数倍	
    Two = 2, --只能为10的整数倍
    Three=3, --最低1000 只能是1000的整数倍
    Four=4, --最低2000 只能是1000的整数倍
    Five=5,--最低100 只能100的倍数
    Six=6,--最低20 只能20的倍数
}

Game_Data.RoomScore = {}
for _, v in pairs(Game_Data.GameID) do
    local ok = pcall(require, "const.gamedefine.game_define_" .. v)
    -- 游戏入场/出场分限制
    local ok, data = pcall(require, "const.roomscore.roomscore_" .. v)
    if ok then
        Game_Data.RoomScore[v] = data
        --local json = require("cjson")
        --local op = json.encode(data)
        --UnityLogError(v.."============="..op)
    end
end


Game_Data.RechargeType = {
    UnionPay = 1, --银行卡
    AliPay = 2, --支付宝
    VIP = 3, --VIP
}


--银行绑定
Game_Data.BindBank=nil

--支付宝绑定
Game_Data.BindAli=nil

--本地时间与服务器时间差(毫秒)
Game_Data.ServerTimeGap=0