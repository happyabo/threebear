local DGN = {}
local Game_Data_RoomScore_DGN = DGN


DGN[DGN_Define.NiuType.JingdianNiu] = {
	0.1, --锅底最低 
	1.2, --准入分
	0.2, --踢出分
	0.1, --最低下注
	0.33,--射门
}
DGN[DGN_Define.NiuType.JingdianNiu].RoomBaseChipType={2,200,100}



DGN[DGN_Define.NiuType.DianziNiu] = {
	0.2, --锅底最低 
	1.5, --准入分
	0.25, --踢出分
	0.03, --最低下注
	0.1,--射门
}

DGN[DGN_Define.NiuType.DianziNiu].RoomBaseChipType={2,400,100}

return Game_Data_RoomScore_DGN
