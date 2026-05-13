AppData = { }
local AppData = AppData
local string = string
require 'tolua.reflection'
tolua.loadassembly('Assembly-CSharp')
require('const.server_host')
require('const.asset_config')

AppData.ShowLog             =   true        --日志开关 控制是否打印日志
AppData.IS_MUST_HOTUPDATE   =   true       --整包开关 是否需要强制更新 为true则整包效果取消
AppData.IsLocalServer       =   true        --内网 外网切换开关, true为内网, false为外网
AppData.OpenReport          =   true        --ReportLog开关
AppData.isAppStore          =   false          --ios的审核开关   可再增加平台判断

if not UnityEngine.Application.isEditor then
    require("const.app_setting")
end

if tostring(UnityEngine.Application.platform) ~= "IPhonePlayer" then    --如果不是苹果平台 强制设置为false
    AppData.isAppStore = false
end


AppData.EditorTestMode = true   --编辑器模式测试热更的开关
AppData.Const_App_Type = 1  --二维码相关

--通用玩法的AppName
AppData.Const_Universal_App_Name = "DHAMQP"
AppData.Const_App_Name = "TLLM"

-- 用于检测是否有升级信息
AppData.Url_Upgrade = "http://192.168.0.193/download/hotUpdate"

AppData.Url_CustomerService = "http://kf.csghdp.com/kefu/5c6cbcb7d55ca"

AppData.ServerHostData = nil
AppData.Common_Net_Url_Root_Directory = "dhahqp/bullfight"
AppData.App_Name = AppData.Const_App_Name
AppData.App_Name_Temp = AppData.Const_App_Name  --TODO XLQ 亲友圈使用
-- 游戏名
AppData.Game_Name = nil
AppData.Game_Name_Temp = nil    ----TODO XLQ 亲友圈使用

AppData.channelData = {
    Official = 0,
}

AppData.Biji_GameName = AppData.App_Name .. "_BIJI_BJ"
AppData.Runfast_GameName = AppData.App_Name .. "_RUNFAST_RUNFAST"
AppData.ZhaJinHua_GameName = AppData.App_Name .. "_ZHAJINHUA_ZHAJINHUA"
AppData.CowBoy_GameName = AppData.App_Name .. "_BULLFIGHT_BF"
AppData.GuanDan_GameName = AppData.App_Name .. "_GUANDAN_GD"
AppData.DouDiZhu_GameName = AppData.App_Name .. "_DOUDIZHU_DOUDIZHU"


--是否为独立App，与合集App区分
AppData.Is_Independent_App = false

-- 是否由客户端获取UNIONID
AppData.OPEN_CLIENT_GET_UNIONID = false

AppData.MuseumName = "亲友圈"

AppData.tableTargetFrameRate = 45

AppData.isiPhoneXs = false
AppData.AndroidAdaptScreen = false	--安卓开启全面屏适配

AppData.CaptrueNormalSize = false

-- ===========================不常改变数据
AppData.DESKey = "15880288"
AppData.SALT_A = "SbtATxjoo989000x*29lyp"
AppData.SALT_B = "SbtB009XVVWDVLXX89#S)X"

--存储的key值
AppData.PLAYER_PREFS_KEY_USERNAME = "PlayerPrefs_UserName"
AppData.PLAYER_PREFS_KEY_NICKNAME = "PlayerPrefs_NickName"
AppData.PLAYER_PREFS_KEY_SEX = "PlayerPrefs_Sex"
AppData.PLAYER_PREFS_KEY_HEADIMGURL = "PlayerPrefs_HeadImgUrl"
AppData.PLAYER_PREFS_KEY_OPENID = "PlayerPrefs_OpenID"
AppData.PLAYER_PREFS_KEY_ACCESS_TOKEN = "PlayerPrefs_Access_Token"
AppData.PLAYER_PERFS_KEY_GUESTNAME = "PlayerPrefs_GuestName"
AppData.PLAYER_PERFS_KEY_ROOMID = "PlayerPrefs_RoomID"
AppData.PLAYER_PERFS_KEY_SERVERLIST = "PlayerPrefs_sl"
AppData.PLAYER_IS_LEAGUE_CRATEDESK = "League_CreateDesk"
AppData.PLAYER_PREFS_KEY_OpenDevelopmentMode = "PlayerPrefs_OpenDevelopmentMode"
AppData.PLAYER_PREFS_KEY_ACCOUNT = "PlayerPrefs_Login_AccountName"
AppData.PLAYER_PREFS_KEY_PASSWORD = "PlayerPrefs_Login_Password"
AppData.PLAYER_PREFS_KEY_USERID = "PlayerPrefs_Login_USERID"
AppData.PLAYER_PREFS_KEY_PLAY_MODE = "PlayerPrefs_Play_Mode"
AppData.PLAYER_PREFS_KEY_PLAY_MODE_LAST = "PlayerPrefs_Play_Mode_Last"
AppData.PLAYER_PREFS_KEY_PROVINCE = "PlayerPrefs_Province"
AppData.PLAYER_PREFS_KEY_PLAY_MODE_SET = "PlayerPrefs_Play_Mode_set"
AppData.PLAYER_PREFS_KEY_TOGGLE_USE_ACCOUNT = "PlayerPrefs_Login_ToggleUseACCOUNT"
AppData.PLAYER_PREFS_KEY_USED_PLAYMODE = "PlayerPrefs_Used_Play_Mode"
AppData.PLAYER_PREFS_KEY_LOCK_ASSET = "PlayerPrefs_GameManager_Lock_Asset"
AppData.PLAYER_PREFS_KEY_LastJoinGVoiceTeamName = "LastJoinGVoiceTeamName"
AppData.PLAYER_PREFS_KEY_GVoiceTeamNameSpeakerOpenState = "GVoiceTeamNameSpeakerOpenState"
AppData.PLAYER_LOGIN_TYPE = "PlayerLoginType"  --登录类型
AppData.PLAYER_PREFS_KEY_LOGIN_MOBILE="PlayerPrefs_Login_Mobile"


-- 是否使用测试模式
AppData.USE_TEST_DEVELOP_MOD = "USE_TEST_DEVELOP_MOD"
AppData.PLAYER_PREFS_KEY_LAST_HALL_OPEN_MODULE = "PLAYER_PREFS_KEY_LAST_HALL_OPEN_MODULE"
AppData.PLAYER_PREFS_KEY_LAST_PROVINCE_GAME = "PLAYER_PREFS_KEY_LAST_PROVINCE_GAME"

AppData.ASSETS_DOWNLOAD_ROOT = UnityEngine.Application.persistentDataPath .. "/temp/"
AppData.ASSETS_DATA_ROOT = UnityEngine.Application.persistentDataPath .. "/assetsdata/"

-- 掼蛋分支名
AppData.BranchGuanDanName = "guandan"
AppData.BranchDouDiZhuName = "doudizhu"

--是否显示大胜消息
AppData.ShowBigWinNews = false


function AppData.isPokerRule(rule)
    if not rule then
        return false
    end

    for k,v in pairs(AppData.allPackageConfig) do
        if(v.short_game_name and v.short_game_name ~= '' and string.find(rule, v.short_game_name))then
            print_table(v)
            return v.is_skynet_framework or false, v
        end
    end
    return false
end


function AppData.isPokerGameByPackageName(packageName)
    for k,v in pairs(AppData.allPackageConfig) do
        if(v.package_name == packageName)then
            return v.is_skynet_framework or false, v
        end
    end
    return false
end

function AppData.isPokerGame(gameName)
    gameName = gameName or AppData.Game_Name
    for k,v in pairs(AppData.allPackageConfig) do
        if(v.game_name == gameName)then
            return v.is_skynet_framework or false, v
        end
    end
    return false
end


function AppData.get_url_game_name()
    return AppData.get_app_and_game_name()
end


function AppData.getDefautMatchGameName()
    return "DHAMQP_RUNFAST"
end

--特殊处理
function AppData.get_app_and_game_name()
    return AppData.App_Name .. "_" .. AppData.Game_Name
end

--为了兼容独立App的接口
function AppData.get_real_app_and_game_name()
    return AppData.App_Name .. "_" .. AppData.Game_Name
end

function AppData.get_real_app_and_game_name()
    return AppData.App_Name .. "_" .. AppData.Game_Name
end

-- 要适配六安、安庆、皖北和大胡棋牌游戏的通打，好爽
function AppData.get_app_name()
    return AppData.App_Name
end


--是都是通用玩法（全部指向澳门）
--appGameName 如DHHUBEIQP_RUNFAST
--也支持WanfaName DHHUBEIQP_RUNFAST_RUNFAST
function AppData.is_universal_app_game(appGameName)
    return false
end

--转换成统一的app和game_name
function AppData.init()
	AppData.check_full_screen()
    local ModuleCache = ModuleCache
    if not ModuleCache.GameManager.platformIsIphone then
        return
    end

    local UnityEngine = UnityEngine
    if UnityEngine.Screen.width * 1.0 / UnityEngine.Screen.height > 1.8 then
        local deviceModel = ModuleCache.GameManager.deviceModel
        --因为获取不到iphone11的字段，所以只能通过排除发，iphone的宽屏手机不是iphoneX就是iphoneXS
        if deviceModel == "iPhone10,3" or deviceModel == "iPhone10,6" then
        else
            AppData.isiPhoneXs = true
        end
    end
end

--检查全面屏
function AppData.check_full_screen()
	if ModuleCache.GameManager.platformIsAndroid and not ModuleCache.GameManager.isEditor and not AppData.AndroidAdaptScreen then
		return
	end
	
	local UnityEngine = UnityEngine
	if UnityEngine.Screen.width * 1.0 / UnityEngine.Screen.height >= 2 then
		AppData.isFullScreen = true
	end
end

function AppData.getWebGameUserId(userId)
    local preNameMap = {

    }
    local preName
    if not AppData.Is_Independent_App then
        preName = '10'
    else
        local const_app_name = AppData.Const_App_Name
        preName = preNameMap[const_app_name]
        assert(preName, string.format('%s不存在WebGameUserId的前缀映射', const_app_name))
    end
    return preName .. userId
end


