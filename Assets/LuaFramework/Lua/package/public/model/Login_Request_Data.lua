local login_Request_Data = {}


login_Request_Data = {
        
        CMD_RECEIVE_LOGIN = 2, --收到服务器登录消息的ID
        
        CMD_REQUEST_LOGIN = 1, --发送登录消息的ID
        
        CMD_RECEIVE_PLAYERCAST = 6, -- 个人推送信息
        
        CMD_REQUEST_BATTLE = 5001, -- 请求查看战绩
        
        CMD_RECEIVE_BATTLE = 5002, -- 收到服务器返回查看战绩
		
}

return login_Request_Data
