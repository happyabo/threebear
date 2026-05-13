
GameParameters = { }
---@class GameParameters
local GameParameters = GameParameters

GameParameters.GameName = "九州联盟游戏"
GameParameters.ShareProductName = "九州联盟"
GameParameters.PackageName = "jzlmn.jzapp.com"
-- 微信ID，Android，ios在游戏中调用
GameParameters.WECHAT_APPID = "wx1a34bb02c80f9e25"

GameParameters.WECHAT_APPSECRET = ""

-- App的urlScheme现在拥有和H5的SDK交互
GameParameters.urlScheme = "dhqpyx"

GameParameters.appDownurl = "http://www.sincebest.com/app/dhqpyx"
GameParameters.apkNewVersionDownurl = "https://game.oss.sincebest.com/Apps/DHQPYX_v1.7.6_2019-0222-1057.apk"


--gvoice，用于实时语音
GameParameters.GVoiceCloudID = "1009944782"
GameParameters.GVoiceCloudKey = "774efff9a827a9ed851bce91b8c4c876"


--oss
GameParameters.OssAccessKeyId = "LTAIPNuEYMC30imR"
GameParameters.OssAccessKeySecret = "jxkDnZDCUYZ4G0Fz7J1VDp6bOqOuk7"
GameParameters.OssHost = "game.oss.sincebest.com"
GameParameters.OssCanonicalizedResourcePath = "/sincebest-game-client/"


--bugly
GameParameters.Andoird_BUGLY_APPID = "f6c30bc4da"
GameParameters.Ios_BUGLY_APPID = "b84a162675"


--高德
GameParameters.AndroidAmapApiKey = "d5afa40de84806b954b4ab850895fb06"
GameParameters.IosAmapApiKey = "2b4d62660b5ff69fe013ba73e990268c"

--talkingdata
GameParameters.TalkingData_APPID = "CA0E977CC1564F44A3B5F762EE471D3F"

--channel
GameParameters.AndroidChannel = "official"
GameParameters.IosChannel = "ios_none"

--jpush
GameParameters.JPUSH_APPKEY = "1480dd0d2e49fb7330971888"

--openinstall
GameParameters.OpeninstallKey = "kpjrze"



GameParameters.Android_MW_APPID = "SWOA0XPZJ08TU8AC8A3OPDSBIO9DQ2D5"
GameParameters.Ios_MW_APPID = "CSCGRV553M3AQQ5EZM4FT7UVCFMINVDC"
GameParameters.Android_MW_CHANNEL = "app"

--httpdns
GameParameters.HTTPDNS_AccountID = "181184"
GameParameters.HTTPDNS_PreResolveHosts = "api.dhahqp.sincebest.com, vip.dhahqp.sincebest.com, api.dhgdqp.sincebest.com, vip.dhgdqp.sincebest.com,api.dhjsqp.sincebest.com,vip.dhjsqp.sincebest.com"

--GameParameters.HttpServerPath = "http://192.168.1.102:20100/Login/serverconfig.json"
GameParameters.HttpServerPath = "http://182.61.18.168:20100/Login/serverconfig.json"
