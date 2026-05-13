using System;

namespace ClientData
{
    public class ServerListInfo
    {
        public string name { get; set; }   //名字
        public string serverpath { get; set; } //大厅
        public string socketinfo { get; set; }   //茶楼
        public string mj_proxy { get; set; } //麻将
        public string pk_proxy { get; set; } //纸牌
        public bool usesdk { get; set; }


        public ServerListInfo()
        {
           
        }

        public override string ToString()
        {
            return  "名字: " + name + "  大厅: " + serverpath + "  茶楼: " + socketinfo + "  麻将: " + mj_proxy + "  纸牌: " + pk_proxy;
        }

    }


    [Serializable]
    public class ServerInfo
    {
        public string uri;
        public string ip;
        public int port;
        public bool usesdk = false;

        public ServerInfo()
        {
        }

    }



    [Serializable]
    public class XLShareInfo
    {
        public int shareType; //分享类型 1图片 2 文字 3链接类型
        public string imgBase64; //图片
        public string title; //标题
        public string text; //文字
        public string shareUrl; //分享链接

        public XLShareInfo()
        {
            imgBase64 = "";
            title = "";
            text = "";
            shareUrl = "";
        }

        public override string ToString()
        {
            return "分享类型: " + shareType + "  图片: " + imgBase64 + "  文字: " + text + "  标题: " + title + "  分享链接: " + shareUrl;
        }

    }
}
