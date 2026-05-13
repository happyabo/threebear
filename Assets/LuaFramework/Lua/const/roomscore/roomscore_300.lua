local ZJH = {}
local Game_Data_RoomScore_ZJH = ZJH

ZJH.RoomBaseChipType={2,10,10}
ZJH.TonghuashunXifen=5
ZJH.BaoziXifen=10



ZJH[ZJH_Define.Men_TYPE.Men_0]={ 
    -- 2是人数
    [2] = {60, 20},
    [4] = {70, 25},
	[6] = {80, 30},

}

ZJH[ZJH_Define.Men_TYPE.Men_1]={ 
    -- 2是人数
    [2] = {80, 20},
    [4] = {90, 30},
	[6] = {100, 40},
}

ZJH[ZJH_Define.Men_TYPE.Men_2]={ 
    -- 2是人数
    [2] = {100, 25},
    [4] = {110, 30},
	[6] = {120, 40},
}

ZJH[ZJH_Define.Men_TYPE.Men_3]={ 
    -- 2是人数
    [2] = {120, 30},
    [4] = {120, 40},
	[6] = {150, 50},
}

return Game_Data_RoomScore_ZJH