local SSSMP = {}
local Game_Data_RoomScore_SSSMP = SSSMP

SSSMP.RoomBaseChipType = {1,10,10}

for i = 1, SSSMP_Define.CardType.Baibian do
	SSSMP[i] = {}
	SSSMP[i][2]={}
	SSSMP[i][4]={}
	SSSMP[i][6]={}
	SSSMP[i][8]={}
end


SSSMP[SSSMP_Define.CardType.Wuwang]={ 
    -- 2是人数
    [2] = {150, 20},
    [4] = {200, 30},
	[6] = {250, 40},
	[8] = {300, 60}

}


SSSMP[SSSMP_Define.CardType.Youwang]={ 
    -- 2是人数
    [2] = {200, 30},
    [4] = {250, 40},
	[6] = {300, 60},
	[8] = {400, 80}

}


SSSMP[SSSMP_Define.CardType.Baibian]={ 
    -- 2是人数
    [2] = {250, 40},
    [4] = {300, 60},
	[6] = {400, 80},
	[8] = {500, 100}

}



return Game_Data_RoomScore_SSSMP
