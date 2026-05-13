local MPQZ = {}



local JindianNiu = DouNiu_Define.NNMulty_TYPE.JindianNiu -- 经典牛

local DianziNiu = DouNiu_Define.NNMulty_TYPE.DianziNiu -- 点子牛


MPQZ.RoomBaseChipType = {1,10,10}

MPQZ[JindianNiu] = {{600, 60,800,80}, {900, 90,1200,120}, {1000, 100,1300,130}}

MPQZ[DianziNiu] = {{1500, 150,1800,180}, {2200, 220,2600,260}, {2500, 250,3000,300}}


return MPQZ
