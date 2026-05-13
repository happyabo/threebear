local Game_Base_Data = {}

Game_Base_Data.Room_State = {
        
    No_Start = 0, --未开始
    
    Wait_Ready = 1, -- 等待准备

    Already_Ready = 2, --已经准备

    Already_Start = 3, --已经开始

    Settlement = 4,  --结算中

    Already_Settlement = 5, --已经结算
    
}


Game_Base_Data.Player_State = {
        
        No_Ready = 0, --未准备
        
        Already_Ready = 1, --已经准备
        
        Piao_Feng = 2, -- 票分中
        
        Game_Ing = 3, --牌局中

        Game_Over = 4, -- 牌局已结束
		
}

Game_Base_Data.ChatType = {
	Face = 1, -- 表情
	FixedChat = 2, -- 固定的文字
	CutomWord = 3, --自定义内容
	Voice = 4,--声音
}

return Game_Base_Data
