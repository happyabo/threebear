local DouNiu = {}
local Game_Data_RoomScore_DouNiu = DouNiu
local NNBanker = DouNiu_Define.NNBanker_TYPE.NNBanker -- 牛牛上庄

local ConstBanker = DouNiu_Define.NNBanker_TYPE.ConstBanker -- 固定庄家

local FreeBanker = DouNiu_Define.NNBanker_TYPE.FreeBanker -- 自由抢庄

local ShowCardBanker = DouNiu_Define.NNBanker_TYPE.ShowCardBanker -- 明牌抢庄

local NoBanker = DouNiu_Define.NNBanker_TYPE.NoBanker -- 通比牛牛


local JindianNiu = DouNiu_Define.NNMulty_TYPE.JindianNiu -- 经典牛

local DianziNiu = DouNiu_Define.NNMulty_TYPE.DianziNiu -- 点子牛


DouNiu.RoomBaseChipType = {1,10,10}

DouNiu[ShowCardBanker] = {}
DouNiu[ShowCardBanker][JindianNiu] = {{600, 60,800,80}, {900, 90,1200,120}, {1000, 100,1300,130}}

DouNiu[ShowCardBanker][DianziNiu] = {{1500, 150,1800,180}, {2200, 220,2600,260}, {2500, 250,3000,300}}

DouNiu[NNBanker] = {}
DouNiu[NNBanker][JindianNiu] = {{200, 20}, {280, 28}, {300, 30}}

DouNiu[NNBanker][DianziNiu] = {{400, 40}, {550, 55}, {600, 60}}
DouNiu[ConstBanker] = DouNiu[NNBanker]
DouNiu[FreeBanker] = DouNiu[NNBanker]

DouNiu[NoBanker] = {}
DouNiu[NoBanker][JindianNiu] = {{30, 4}, {30, 4}, {30, 4}}

DouNiu[NoBanker][DianziNiu] = {{80, 10}, {80, 10}, {80, 10}}

DouNiu[DouNiu_Define.NNBanker_TYPE.DCX] = {}
DouNiu[DouNiu_Define.NNBanker_TYPE.DCX][JindianNiu] = {5, 10, 2}
DouNiu[DouNiu_Define.NNBanker_TYPE.DCX][JindianNiu].RoomBaseChipType = {2,10,10}

DouNiu[DouNiu_Define.NNBanker_TYPE.DCX][DianziNiu] = {3, 10, 2}
DouNiu[DouNiu_Define.NNBanker_TYPE.DCX][DianziNiu].RoomBaseChipType = {2,20,20}

return Game_Data_RoomScore_DouNiu
