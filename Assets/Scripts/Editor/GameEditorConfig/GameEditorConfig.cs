using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using UnityEngine;

[System.Flags]
public enum GameBuildPackageResTag
{
    //请按规则添加packageName
    publictable = 1 << 0,
    sss			= 1 << 1,
    douniu		= 1 << 2,
    goldflower	= 1 << 3,
    update		= 1 << 4,
    pdk			= 1 << 5,
    pj			= 1 << 6,
	bullfight	= 1 << 7,
    fish		= 1 << 8,
    sssbase		= 1 << 9,
	majiang		= 1 << 10,
    sgd			= 1 << 11,
	majiang13	= 1 << 12,
    mpqz        = 1 << 13,
    end
}

public static class GameEditorConfig
{
    public static string ossAccessKeyId = "LTAIPNuEYMC30imR";
    public static string ossAccessKeySecret = "jxkDnZDCUYZ4G0Fz7J1VDp6bOqOuk7";
    //public static string ossHost = "http://down1.ztsjsk.com/res/";		//外网下载地址
	public static string ossHost = "http://192.168.1.134:10903/";		//内网下载地址
	public static string ossCanonicalizedResourcePath = "/sincebest-game-client/";
    //public static string ossBaseUrl = "http://down1.ztsjsk.com/res/";	//外网下载地址
	public static string ossBaseUrl = "http://192.168.1.134:10903/";	//内网下载地址

	public static string resourcesUploadServerHost = "ftp://192.168.0.150";

    public static string testResourcesUploadServerHost = "ftp://192.168.0.150/";			//测试服地址
    public static string productionResourcesUploadServerHost = "还没有正式服";	//正式服地址



    // 客户端打包的前缀名字    
    public static string appBuildName = "JZLM";

    //打包默认包含的package
    public static GameBuildPackageResTag[] buildAppIncludePackageTag =
    {
        GameBuildPackageResTag.publictable,
    };

    //安卓签名
    static Dictionary<string, string[]> mAndroidKeyDic = new Dictionary<string, string[]>();
    public static Dictionary<string, string[]> androidKeyDic()
    {
        if (mAndroidKeyDic.Count == 0)
        {
            mAndroidKeyDic.Add("com.sincebest.jisukwx", new string[] { "jskawuxing.keystore", "jskawuxing", "jskwx", "jskawuxing" });
            mAndroidKeyDic.Add("com.sincebest.dahuanqingmajiang", new string[] { "duomimj.keystore", "hnduomimj", "dahuwangjiang", "dhwjmj" });
            mAndroidKeyDic.Add("common", new string[] { "sincebest.keystore", "sincebest", "sincebest", "sincebest" });
        }
        return mAndroidKeyDic;
    }

    public static string url_dingding = "https://oapi.dingtalk.com/robot/send?access_token=eb886998c9c744ebe4b8f592bfe0378c2e9b0369ba6efa6dc4e64564e435e181";

    //fir token
    public static string firToken = "509014074736bd3326893fc301864579";

    public static string firUrl = "http://api.fir.im/apps";

    public static string qiniuUrl = "http://upload.qiniu.com";

    //info.plist 
    public static string[][] plistKV = new string[][] {
        new string[] { "NSPhotoLibraryUsageDescription", "若不允许，您将无法使用图片上传功能" },
        new string[] { "NSPhotoLibraryAddUsageDescription", "若不允许，您将无法把图片保存到相册以便分享给他人" },
        new string[] { "NSCameraUsageDescription", "若不允许，您将无法使用图片上传功能" },
        new string[] { "NSLocationWhenInUseUsageDescription", "若不允许，您将无法使用位置提示功能" },
        new string[] { "NSMicrophoneUsageDescription", "若不允许，您将无法使用语言消息功能" },
    };
}


