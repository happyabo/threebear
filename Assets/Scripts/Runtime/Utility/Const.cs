//#define TESTAPP   //打开则是打测试包


using ClientData;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using UnityEngine;


public static class Const
{
    static Const()
    {
    }

    public static string Version = "1.1.9";
    public static bool AppStroeVersion = true;
    public static bool Serverstats = false; 
    public static string IdentifierForVendor = "";
    public static string IpAddress = "192.168.1.23";
    public static int Port = 12298;
    public static int roomId = -1;
    public static int roomnumber = -1;
    public static int gameType = 0;
    public static int playercount = 0;
    public static string Username = "";
    public static string Access_Token = "97338D4112B278A66B3ED8E7944DA74B";
    public static string WXAppID = "wxc2eb55d23504ce1a";
    public static string GVoiceAppID = "";//"1780104078";
    public static string GVoiceAppKey = "";//"8c5a2e637562d7e46b117cb292ca354e";
    public static bool ShowMicInFastRoom = false;
    public static bool IsHomeAdShowed = false;
	public static string HasClubID = "";
    public static bool IsShowTileWall = false;
    public static bool IsShowCCHTileWall = false;
    public static bool IsNewShowTileWall = true;
    public static bool IsNewShowCCHTileWall = true;
	public static bool IsChiPengGangDirection = false;
	public static bool IsTingTip = false;
	public static bool IsChaPaiAnimation = false;
    public static bool IsWuHuaFangYan = true;
    public static bool IsInTeaHousePanel = false;
    public static bool IsDiuDaoJuShow = false;
	public static bool IsNewCard = false;
	public static int TileColor = 0;
    public static bool IsCompletePackage = true;       //是否是打的整包

	public static string HandCardPath
	{
		get
		{
			return Const.IsNewCard ? "2DTilesNew" : "2DTiles";
		}
	}
	public static bool AutoPlay = false;
    public static bool IsDebug = false;
    //public static bool IsTest = false;
   // public static int LoginSocketPort = 20104;

    public static string Server_INFO_List_URL = "http://download.788.mx/res/serverlist/sl/f_sl.json";
    //public static string Server_INFO_List_URL = "http://106.13.219.237:15979/test/serverlist/zsf_sl.json";
    public static ServerListInfo[] serverListInfoList = null; //总的
    public static ServerListInfo currentServerListInfo = null; //当前的

//#if UNITY_EDITOR || UNITY_STANDALONE
#if true
    public static bool IsTest = true;
    public static bool bUseTaiji = false;
    public static string[] p_SERVER_INFO_PATH =
    {
        "http://download.788.mx/res/serverlist/sl/f_sl.json",
        "http://download.788.mx/res/serverlist/sl/f_sl.json",
        "http://download.788.mx/res/serverlist/sl/f_sl.json"
    };

    public static int LoginSocketPort = 21014;
#else
	public static bool bUseTaiji = true;

    #if !TESTAPP
            public static bool IsTest = false;
            #if UNITY_IPHONE
                    public static string[] p_SERVER_INFO_PATH = 
                    {
                         "http://download.788.mx/res/serverlist/sl/serverconfig_" + Version + "_iPhone.json",//自建http服务器
                         "http://download.788.mx/res/serverlist/sl/serverconfig_" + Version + "_iPhone.json",//cdn服务器
                         "http://download.788.mx/res/serverlist/sl/serverconfig_" + Version + "_iPhone.json",//高防http服务器
                    };
#else
                    public static string[] p_SERVER_INFO_PATH = 
                    {
                         "http://download.788.mx/res/serverlist/sl/serverconfig_" + Version + "_Android.json",//自建http服务器
                         "http://download.788.mx/res/serverlist/sl/serverconfig_" + Version + "_Android.json",//cdn服务器
                         "http://download.788.mx/res/serverlist/sl/serverconfig_" + Version + "_Android.json",//高防http服务器
                    };
#endif
		     public static int LoginSocketPort = 20914;
#else
                public static bool IsTest = true;
		        public static int LoginSocketPort = 8081;
                    public static string[] p_SERVER_INFO_PATH =
                {
                    "http://download.788.mx/res/serverlist/sl/serverconfig.json_notjd_real",
                    "http://download.788.mx/res/serverlist/sl/serverconfig.json_notjd_real",
                    "http://download.788.mx/res/serverlist/sl/serverconfig.json_notjd_real"
                };
#endif
#endif

    private static int serverinfopath_choose = -1;
    public static string SERVER_INFO_PATH
    {
        get
        {
            serverinfopath_choose = 0;
            return p_SERVER_INFO_PATH[serverinfopath_choose];
        }
    }

    /// <summary>
    /// 获取下一个可用地址
    /// </summary>
    public static string SERVER_INFO_PATH_NEXT
    {
        get
        {
            serverinfopath_choose = serverinfopath_choose + 1;
            if (serverinfopath_choose >= p_SERVER_INFO_PATH.Length)
            {
                serverinfopath_choose = 0;
            }
            return p_SERVER_INFO_PATH[serverinfopath_choose];
        }
    }

    //设置地址
    public static void SetServerInfo(int pos, string info)
    {
        p_SERVER_INFO_PATH[pos] = info;
    }

      //设置地址
    public static int GetServerCount()
    {
       return p_SERVER_INFO_PATH.Length;
    }

    /// <summary>
    /// API服务器配置
    /// </summary>
    public static ServerInfo ApiServerinfo;

    /// <summary>
    /// 联盟服务器配置
    /// </summary>
    public static ServerInfo LuagueServerinfo;


    /// <summary>
    /// 游戏内
    /// </summary>
    public static ServerInfo GameServerinfo;









    //正式服
    public static string WebApiDomain = "http://mjapi.688.mx";

    public static string GetWebApiHost()
    {
        string[] ss = WebApiDomain.Replace("http://", "").Split(':');
        if (ss.Length > 1)
        {
            string ip = "";
            for (int i = 0; i < ss.Length - 1; i++)
            {
                ip = ip + ss[i];
            }
            return ip;

        }

        return "";
    }



    //盾
    public static string DunWebApiDomain = "";


    public static string GetDunWebApiDomain()
    {

        if (!ApiServerinfo.usesdk)
        {
            return ApiServerinfo.uri;
        }

        string[] ss = ApiServerinfo.uri.Replace("http://","").Split(':');
        if (ss.Length > 1)
        {
            string ip = "";
            for (int i = 0; i < ss.Length-1; i++)
            {
                ip = ip + ss[i];
            }
            int id = int.Parse(ss[ss.Length-1]);
            Debug.Log("API获取盾请求:" + ip+":"+id);

            string ret = GameSDKInterface.instance.GetServerIPAndPort(ip, id);
            Debug.Log("API获取盾返回:" + ret);

            IPAndPort ipandport = JsonUtility.FromJson<IPAndPort>(ret);
            if (ipandport != null)
            {
                return "http://" + ipandport.ip + ":" + ipandport.port;
            }

        }

        return ApiServerinfo.uri;
    }



    public static string WebApiReviewLogDomain = "http://log.688.mx:8081/log/";
    public static string LoginSocketDomain = "mjlogin.688.mx";
	public static string WebApiClientId = "G68Q354ACA35486QTD351BFSV654AF84";
    public static string WebApiAppKey = "921Q124QWD12QEFFOQE1395104DQDQ51";
    public static string WebFullPath = "http://api.788.mx";
    public static string ProxyDomain = "proxy.788.mx:20104";
    public static string mConfig = "1";
    private static string _clientIp = "";
    
    public static string ClientIp
    {
        get { return _clientIp; }
        set
        {
            if (_clientIp != value)
            {
                //获取运营商
                try
                {
                    string ip = SecurityUtils.GetIpAndCarrier(value);
                    string[] ipInfos = ip.Split(new char[] { '\t' }, StringSplitOptions.RemoveEmptyEntries);
                    if (ipInfos.Length > 1)
                        Const.ClientIpCarriers = ipInfos[1];
                        //Const.ClientIpCarriers = new Carrier(ipInfos[1]);
                }
                catch { }
            }
            _clientIp = value;
        }
    }

    public static void SetClientIpIntener(string ip)
    {
        _clientIp = ip;
    }

    public static string ClientIpCarriers = "";

    public static string WechatShareUrl = "http://download.688.mx/mj/mjm.html";
    public static string WechatJoinRoomUrl = "http://download.688.mx/mj/launcher.html?roomnumber=";

    public static SortedList<string, GameObject> TileMapping = new SortedList<string, GameObject>();

    public static SortedList<string, string> TileNameCodeMapping = new SortedList<string, string>();

    public static SortedList<string, string> TileCodeNameMapping = new SortedList<string, string>();

    public static float ScreenScale = 1.0f;
    public static int TileCountOfModel = 136;

    public static int NET_MAX_PACKAGE = 10240 * 5;

	public static string Ip138Token = "bc40d9b6fc2e8ce9008844fc11c54d60";

    public static Action ShareMomentsCallback = null;
    public static Action ShareMomentsCallbackByMatch = null;
    public static bool IsAutoJoinRoom = false;
    public static int LoginType = 0; //登陆方式,0:微信登陆,1:手机号码登陆

    public static bool TeaHouseJoinOperation = false;

	public static string persistentDataPath = "";
	public static string dataPath = "";

    public static int AppType = 1;//渠道ID

    public static int UrlQuestAddVersin   //http请求链接尾部加个参数
    {
        get
        {
            int version = PlayerPrefs.GetInt("UrlQuestAddVersin", 0);
            version += 1;
            PlayerPrefs.SetInt("UrlQuestAddVersin", version);
            return version;
        }
    }


}
