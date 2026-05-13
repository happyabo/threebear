local SSS = {}
local Game_Data_RoomScore_SSS = SSS

SSS.RoomBaseChipType={1,10,10}



SSS[SSS_Define.SubGame.Shoot_2]={ 
    -- 2是人数
    [2] = {160, 30},
    [3] = {200, 40},
	[4] = {250, 50},
	[7] = {300, 60}

}

SSS[SSS_Define.SubGame.Shoot_4]={ 
    -- 2是人数
    [2] = {250, 50},
    [3] = {300, 60},
	[4] = {400, 80},
	[7] = {500, 100}
}

SSS[SSS_Define.SubGame.Shoot_8]={ 
    -- 2是人数
    [2] = {500, 100},
    [3] = {600, 120},
	[4] = {800, 160},
	[7] = {1000, 200}
}

SSS[SSS_Define.SubGame.Shoot_16]={ 
    -- 2是人数
    [2] = {1000, 200},
    [3] = {1300, 260},
	[4] = {1600, 330},
	[7] = {2000, 400}
}


SSS[SSS_Define.SubGame.MP]={ 
	[SSS_Define.MP_CardType.Wuwang]={ 
		-- 2是人数
		[2] = {150, 20},
		[4] = {200, 30},
		[6] = {250, 40},
		[8] = {300, 60}
	
	}
	,
	[SSS_Define.MP_CardType.Youwang]={ 
		-- 2是人数
		[2] = {200, 30},
		[4] = {250, 40},
		[6] = {300, 60},
		[8] = {400, 80}
	
	}
	,
	[SSS_Define.MP_CardType.Baibian]={ 
		-- 2是人数
		[2] = {250, 40},
		[4] = {300, 60},
		[6] = {400, 80},
		[8] = {500, 100}
	
	}
}



return Game_Data_RoomScore_SSS