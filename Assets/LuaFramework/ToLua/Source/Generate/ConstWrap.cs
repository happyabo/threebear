using System;
using LuaInterface;

public class ConstWrap
{
	public static void Register(LuaState L)	{
		L.BeginStaticLibs("Const");
		L.RegFunction("SetServerInfo", SetServerInfo);
		L.RegFunction("GetServerCount", GetServerCount);
		L.RegFunction("GetWebApiHost", GetWebApiHost);
		L.RegFunction("GetDunWebApiDomain", GetDunWebApiDomain);
		L.RegFunction("SetClientIpIntener", SetClientIpIntener);
		L.RegVar("Version", get_Version, set_Version);
		L.RegVar("AppStroeVersion", get_AppStroeVersion, set_AppStroeVersion);
		L.RegVar("Serverstats", get_Serverstats, set_Serverstats);
		L.RegVar("IdentifierForVendor", get_IdentifierForVendor, set_IdentifierForVendor);
		L.RegVar("IpAddress", get_IpAddress, set_IpAddress);
		L.RegVar("Port", get_Port, set_Port);
		L.RegVar("roomId", get_roomId, set_roomId);
		L.RegVar("roomnumber", get_roomnumber, set_roomnumber);
		L.RegVar("gameType", get_gameType, set_gameType);
		L.RegVar("playercount", get_playercount, set_playercount);
		L.RegVar("Username", get_Username, set_Username);
		L.RegVar("Access_Token", get_Access_Token, set_Access_Token);
		L.RegVar("WXAppID", get_WXAppID, set_WXAppID);
		L.RegVar("GVoiceAppID", get_GVoiceAppID, set_GVoiceAppID);
		L.RegVar("GVoiceAppKey", get_GVoiceAppKey, set_GVoiceAppKey);
		L.RegVar("ShowMicInFastRoom", get_ShowMicInFastRoom, set_ShowMicInFastRoom);
		L.RegVar("IsHomeAdShowed", get_IsHomeAdShowed, set_IsHomeAdShowed);
		L.RegVar("HasClubID", get_HasClubID, set_HasClubID);
		L.RegVar("IsShowTileWall", get_IsShowTileWall, set_IsShowTileWall);
		L.RegVar("IsShowCCHTileWall", get_IsShowCCHTileWall, set_IsShowCCHTileWall);
		L.RegVar("IsNewShowTileWall", get_IsNewShowTileWall, set_IsNewShowTileWall);
		L.RegVar("IsNewShowCCHTileWall", get_IsNewShowCCHTileWall, set_IsNewShowCCHTileWall);
		L.RegVar("IsChiPengGangDirection", get_IsChiPengGangDirection, set_IsChiPengGangDirection);
		L.RegVar("IsTingTip", get_IsTingTip, set_IsTingTip);
		L.RegVar("IsChaPaiAnimation", get_IsChaPaiAnimation, set_IsChaPaiAnimation);
		L.RegVar("IsWuHuaFangYan", get_IsWuHuaFangYan, set_IsWuHuaFangYan);
		L.RegVar("IsInTeaHousePanel", get_IsInTeaHousePanel, set_IsInTeaHousePanel);
		L.RegVar("IsDiuDaoJuShow", get_IsDiuDaoJuShow, set_IsDiuDaoJuShow);
		L.RegVar("IsNewCard", get_IsNewCard, set_IsNewCard);
		L.RegVar("TileColor", get_TileColor, set_TileColor);
		L.RegVar("IsCompletePackage", get_IsCompletePackage, set_IsCompletePackage);
		L.RegVar("AutoPlay", get_AutoPlay, set_AutoPlay);
		L.RegVar("IsDebug", get_IsDebug, set_IsDebug);
		L.RegVar("Server_INFO_List_URL", get_Server_INFO_List_URL, set_Server_INFO_List_URL);
		L.RegVar("serverListInfoList", get_serverListInfoList, set_serverListInfoList);
		L.RegVar("currentServerListInfo", get_currentServerListInfo, set_currentServerListInfo);
		L.RegVar("IsTest", get_IsTest, set_IsTest);
		L.RegVar("bUseTaiji", get_bUseTaiji, set_bUseTaiji);
		L.RegVar("p_SERVER_INFO_PATH", get_p_SERVER_INFO_PATH, set_p_SERVER_INFO_PATH);
		L.RegVar("LoginSocketPort", get_LoginSocketPort, set_LoginSocketPort);
		L.RegVar("ApiServerinfo", get_ApiServerinfo, set_ApiServerinfo);
		L.RegVar("LuagueServerinfo", get_LuagueServerinfo, set_LuagueServerinfo);
		L.RegVar("GameServerinfo", get_GameServerinfo, set_GameServerinfo);
		L.RegVar("WebApiDomain", get_WebApiDomain, set_WebApiDomain);
		L.RegVar("DunWebApiDomain", get_DunWebApiDomain, set_DunWebApiDomain);
		L.RegVar("WebApiReviewLogDomain", get_WebApiReviewLogDomain, set_WebApiReviewLogDomain);
		L.RegVar("LoginSocketDomain", get_LoginSocketDomain, set_LoginSocketDomain);
		L.RegVar("WebApiClientId", get_WebApiClientId, set_WebApiClientId);
		L.RegVar("WebApiAppKey", get_WebApiAppKey, set_WebApiAppKey);
		L.RegVar("WebFullPath", get_WebFullPath, set_WebFullPath);
		L.RegVar("ProxyDomain", get_ProxyDomain, set_ProxyDomain);
		L.RegVar("mConfig", get_mConfig, set_mConfig);
		L.RegVar("ClientIpCarriers", get_ClientIpCarriers, set_ClientIpCarriers);
		L.RegVar("WechatShareUrl", get_WechatShareUrl, set_WechatShareUrl);
		L.RegVar("WechatJoinRoomUrl", get_WechatJoinRoomUrl, set_WechatJoinRoomUrl);
		L.RegVar("TileMapping", get_TileMapping, set_TileMapping);
		L.RegVar("TileNameCodeMapping", get_TileNameCodeMapping, set_TileNameCodeMapping);
		L.RegVar("TileCodeNameMapping", get_TileCodeNameMapping, set_TileCodeNameMapping);
		L.RegVar("ScreenScale", get_ScreenScale, set_ScreenScale);
		L.RegVar("TileCountOfModel", get_TileCountOfModel, set_TileCountOfModel);
		L.RegVar("NET_MAX_PACKAGE", get_NET_MAX_PACKAGE, set_NET_MAX_PACKAGE);
		L.RegVar("Ip138Token", get_Ip138Token, set_Ip138Token);
		L.RegVar("ShareMomentsCallback", get_ShareMomentsCallback, set_ShareMomentsCallback);
		L.RegVar("ShareMomentsCallbackByMatch", get_ShareMomentsCallbackByMatch, set_ShareMomentsCallbackByMatch);
		L.RegVar("IsAutoJoinRoom", get_IsAutoJoinRoom, set_IsAutoJoinRoom);
		L.RegVar("LoginType", get_LoginType, set_LoginType);
		L.RegVar("TeaHouseJoinOperation", get_TeaHouseJoinOperation, set_TeaHouseJoinOperation);
		L.RegVar("persistentDataPath", get_persistentDataPath, set_persistentDataPath);
		L.RegVar("dataPath", get_dataPath, set_dataPath);
		L.RegVar("AppType", get_AppType, set_AppType);
		L.RegVar("HandCardPath", get_HandCardPath, null);
		L.RegVar("SERVER_INFO_PATH", get_SERVER_INFO_PATH, null);
		L.RegVar("SERVER_INFO_PATH_NEXT", get_SERVER_INFO_PATH_NEXT, null);
		L.RegVar("ClientIp", get_ClientIp, set_ClientIp);
		L.RegVar("UrlQuestAddVersin", get_UrlQuestAddVersin, null);
		L.EndStaticLibs();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetServerInfo(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 1);
			string arg1 = ToLua.CheckString(L, 2);
			Const.SetServerInfo(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetServerCount(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			int o = Const.GetServerCount();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetWebApiHost(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			string o = Const.GetWebApiHost();
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetDunWebApiDomain(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			string o = Const.GetDunWebApiDomain();
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetClientIpIntener(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			Const.SetClientIpIntener(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Version(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.Version);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_AppStroeVersion(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.AppStroeVersion);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Serverstats(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.Serverstats);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IdentifierForVendor(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.IdentifierForVendor);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IpAddress(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.IpAddress);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Port(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.Port);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_roomId(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.roomId);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_roomnumber(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.roomnumber);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_gameType(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.gameType);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_playercount(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.playercount);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Username(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.Username);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Access_Token(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.Access_Token);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_WXAppID(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.WXAppID);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GVoiceAppID(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.GVoiceAppID);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GVoiceAppKey(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.GVoiceAppKey);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ShowMicInFastRoom(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.ShowMicInFastRoom);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsHomeAdShowed(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsHomeAdShowed);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_HasClubID(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.HasClubID);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsShowTileWall(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsShowTileWall);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsShowCCHTileWall(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsShowCCHTileWall);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsNewShowTileWall(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsNewShowTileWall);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsNewShowCCHTileWall(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsNewShowCCHTileWall);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsChiPengGangDirection(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsChiPengGangDirection);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsTingTip(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsTingTip);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsChaPaiAnimation(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsChaPaiAnimation);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsWuHuaFangYan(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsWuHuaFangYan);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsInTeaHousePanel(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsInTeaHousePanel);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsDiuDaoJuShow(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsDiuDaoJuShow);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsNewCard(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsNewCard);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TileColor(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.TileColor);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsCompletePackage(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsCompletePackage);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_AutoPlay(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.AutoPlay);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsDebug(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsDebug);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Server_INFO_List_URL(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.Server_INFO_List_URL);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_serverListInfoList(IntPtr L)
	{
		try
		{
			ToLua.Push(L, Const.serverListInfoList);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_currentServerListInfo(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, Const.currentServerListInfo);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsTest(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsTest);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_bUseTaiji(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.bUseTaiji);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_p_SERVER_INFO_PATH(IntPtr L)
	{
		try
		{
			ToLua.Push(L, Const.p_SERVER_INFO_PATH);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_LoginSocketPort(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.LoginSocketPort);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ApiServerinfo(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, Const.ApiServerinfo);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_LuagueServerinfo(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, Const.LuagueServerinfo);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GameServerinfo(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, Const.GameServerinfo);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_WebApiDomain(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.WebApiDomain);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_DunWebApiDomain(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.DunWebApiDomain);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_WebApiReviewLogDomain(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.WebApiReviewLogDomain);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_LoginSocketDomain(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.LoginSocketDomain);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_WebApiClientId(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.WebApiClientId);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_WebApiAppKey(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.WebApiAppKey);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_WebFullPath(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.WebFullPath);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ProxyDomain(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.ProxyDomain);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_mConfig(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.mConfig);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ClientIpCarriers(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.ClientIpCarriers);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_WechatShareUrl(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.WechatShareUrl);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_WechatJoinRoomUrl(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.WechatJoinRoomUrl);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TileMapping(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, Const.TileMapping);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TileNameCodeMapping(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, Const.TileNameCodeMapping);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TileCodeNameMapping(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, Const.TileCodeNameMapping);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ScreenScale(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushnumber(L, Const.ScreenScale);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TileCountOfModel(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.TileCountOfModel);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_NET_MAX_PACKAGE(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.NET_MAX_PACKAGE);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Ip138Token(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.Ip138Token);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ShareMomentsCallback(IntPtr L)
	{
		try
		{
			ToLua.Push(L, Const.ShareMomentsCallback);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ShareMomentsCallbackByMatch(IntPtr L)
	{
		try
		{
			ToLua.Push(L, Const.ShareMomentsCallbackByMatch);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsAutoJoinRoom(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.IsAutoJoinRoom);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_LoginType(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.LoginType);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TeaHouseJoinOperation(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Const.TeaHouseJoinOperation);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_persistentDataPath(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.persistentDataPath);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_dataPath(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.dataPath);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_AppType(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.AppType);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_HandCardPath(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.HandCardPath);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_SERVER_INFO_PATH(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.SERVER_INFO_PATH);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_SERVER_INFO_PATH_NEXT(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.SERVER_INFO_PATH_NEXT);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ClientIp(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, Const.ClientIp);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_UrlQuestAddVersin(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushinteger(L,Const.UrlQuestAddVersin);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_Version(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.Version = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_AppStroeVersion(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.AppStroeVersion = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_Serverstats(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.Serverstats = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IdentifierForVendor(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.IdentifierForVendor = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IpAddress(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.IpAddress = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_Port(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.Port = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_roomId(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.roomId = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_roomnumber(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.roomnumber = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_gameType(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.gameType = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_playercount(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.playercount = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_Username(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.Username = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_Access_Token(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.Access_Token = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_WXAppID(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.WXAppID = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_GVoiceAppID(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.GVoiceAppID = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_GVoiceAppKey(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.GVoiceAppKey = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ShowMicInFastRoom(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.ShowMicInFastRoom = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsHomeAdShowed(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsHomeAdShowed = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_HasClubID(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.HasClubID = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsShowTileWall(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsShowTileWall = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsShowCCHTileWall(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsShowCCHTileWall = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsNewShowTileWall(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsNewShowTileWall = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsNewShowCCHTileWall(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsNewShowCCHTileWall = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsChiPengGangDirection(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsChiPengGangDirection = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsTingTip(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsTingTip = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsChaPaiAnimation(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsChaPaiAnimation = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsWuHuaFangYan(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsWuHuaFangYan = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsInTeaHousePanel(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsInTeaHousePanel = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsDiuDaoJuShow(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsDiuDaoJuShow = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsNewCard(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsNewCard = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_TileColor(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.TileColor = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsCompletePackage(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsCompletePackage = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_AutoPlay(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.AutoPlay = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsDebug(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsDebug = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_Server_INFO_List_URL(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.Server_INFO_List_URL = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_serverListInfoList(IntPtr L)
	{
		try
		{
			ClientData.ServerListInfo[] arg0 = ToLua.CheckObjectArray<ClientData.ServerListInfo>(L, 2);
			Const.serverListInfoList = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_currentServerListInfo(IntPtr L)
	{
		try
		{
			ClientData.ServerListInfo arg0 = (ClientData.ServerListInfo)ToLua.CheckObject<ClientData.ServerListInfo>(L, 2);
			Const.currentServerListInfo = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsTest(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsTest = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_bUseTaiji(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.bUseTaiji = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_p_SERVER_INFO_PATH(IntPtr L)
	{
		try
		{
			string[] arg0 = ToLua.CheckStringArray(L, 2);
			Const.p_SERVER_INFO_PATH = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_LoginSocketPort(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.LoginSocketPort = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ApiServerinfo(IntPtr L)
	{
		try
		{
			ClientData.ServerInfo arg0 = (ClientData.ServerInfo)ToLua.CheckObject<ClientData.ServerInfo>(L, 2);
			Const.ApiServerinfo = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_LuagueServerinfo(IntPtr L)
	{
		try
		{
			ClientData.ServerInfo arg0 = (ClientData.ServerInfo)ToLua.CheckObject<ClientData.ServerInfo>(L, 2);
			Const.LuagueServerinfo = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_GameServerinfo(IntPtr L)
	{
		try
		{
			ClientData.ServerInfo arg0 = (ClientData.ServerInfo)ToLua.CheckObject<ClientData.ServerInfo>(L, 2);
			Const.GameServerinfo = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_WebApiDomain(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.WebApiDomain = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_DunWebApiDomain(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.DunWebApiDomain = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_WebApiReviewLogDomain(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.WebApiReviewLogDomain = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_LoginSocketDomain(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.LoginSocketDomain = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_WebApiClientId(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.WebApiClientId = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_WebApiAppKey(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.WebApiAppKey = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_WebFullPath(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.WebFullPath = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ProxyDomain(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.ProxyDomain = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_mConfig(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.mConfig = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ClientIpCarriers(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.ClientIpCarriers = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_WechatShareUrl(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.WechatShareUrl = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_WechatJoinRoomUrl(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.WechatJoinRoomUrl = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_TileMapping(IntPtr L)
	{
		try
		{
			System.Collections.Generic.SortedList<string,UnityEngine.GameObject> arg0 = (System.Collections.Generic.SortedList<string,UnityEngine.GameObject>)ToLua.CheckObject<System.Collections.Generic.SortedList<string,UnityEngine.GameObject>>(L, 2);
			Const.TileMapping = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_TileNameCodeMapping(IntPtr L)
	{
		try
		{
			System.Collections.Generic.SortedList<string,string> arg0 = (System.Collections.Generic.SortedList<string,string>)ToLua.CheckObject<System.Collections.Generic.SortedList<string,string>>(L, 2);
			Const.TileNameCodeMapping = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_TileCodeNameMapping(IntPtr L)
	{
		try
		{
			System.Collections.Generic.SortedList<string,string> arg0 = (System.Collections.Generic.SortedList<string,string>)ToLua.CheckObject<System.Collections.Generic.SortedList<string,string>>(L, 2);
			Const.TileCodeNameMapping = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ScreenScale(IntPtr L)
	{
		try
		{
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			Const.ScreenScale = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_TileCountOfModel(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.TileCountOfModel = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_NET_MAX_PACKAGE(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.NET_MAX_PACKAGE = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_Ip138Token(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.Ip138Token = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ShareMomentsCallback(IntPtr L)
	{
		try
		{
			System.Action arg0 = (System.Action)ToLua.CheckDelegate<System.Action>(L, 2);
			Const.ShareMomentsCallback = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ShareMomentsCallbackByMatch(IntPtr L)
	{
		try
		{
			System.Action arg0 = (System.Action)ToLua.CheckDelegate<System.Action>(L, 2);
			Const.ShareMomentsCallbackByMatch = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsAutoJoinRoom(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.IsAutoJoinRoom = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_LoginType(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.LoginType = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_TeaHouseJoinOperation(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Const.TeaHouseJoinOperation = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_persistentDataPath(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.persistentDataPath = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_dataPath(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.dataPath = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_AppType(IntPtr L)
	{
		try
		{
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			Const.AppType = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ClientIp(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			Const.ClientIp = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

