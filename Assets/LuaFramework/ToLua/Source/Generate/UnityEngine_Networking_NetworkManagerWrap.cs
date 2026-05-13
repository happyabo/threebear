using System;
using LuaInterface;

public class UnityEngine_Networking_NetworkManagerWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(UnityEngine.Networking.NetworkManager), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("SetupMigrationManager", SetupMigrationManager);
		L.RegFunction("StartServer", StartServer);
		L.RegFunction("UseExternalClient", UseExternalClient);
		L.RegFunction("StartClient", StartClient);
		L.RegFunction("StartHost", StartHost);
		L.RegFunction("StopHost", StopHost);
		L.RegFunction("StopServer", StopServer);
		L.RegFunction("StopClient", StopClient);
		L.RegFunction("ServerChangeScene", ServerChangeScene);
		L.RegFunction("RegisterStartPosition", RegisterStartPosition);
		L.RegFunction("UnRegisterStartPosition", UnRegisterStartPosition);
		L.RegFunction("IsClientConnected", IsClientConnected);
		L.RegFunction("Shutdown", Shutdown);
		L.RegFunction("OnServerConnect", OnServerConnect);
		L.RegFunction("OnServerDisconnect", OnServerDisconnect);
		L.RegFunction("OnServerReady", OnServerReady);
		L.RegFunction("OnServerAddPlayer", OnServerAddPlayer);
		L.RegFunction("GetStartPosition", GetStartPosition);
		L.RegFunction("OnServerRemovePlayer", OnServerRemovePlayer);
		L.RegFunction("OnServerError", OnServerError);
		L.RegFunction("OnServerSceneChanged", OnServerSceneChanged);
		L.RegFunction("OnClientConnect", OnClientConnect);
		L.RegFunction("OnClientDisconnect", OnClientDisconnect);
		L.RegFunction("OnClientError", OnClientError);
		L.RegFunction("OnClientNotReady", OnClientNotReady);
		L.RegFunction("OnClientSceneChanged", OnClientSceneChanged);
		L.RegFunction("StartMatchMaker", StartMatchMaker);
		L.RegFunction("StopMatchMaker", StopMatchMaker);
		L.RegFunction("SetMatchHost", SetMatchHost);
		L.RegFunction("OnStartHost", OnStartHost);
		L.RegFunction("OnStartServer", OnStartServer);
		L.RegFunction("OnStartClient", OnStartClient);
		L.RegFunction("OnStopServer", OnStopServer);
		L.RegFunction("OnStopClient", OnStopClient);
		L.RegFunction("OnStopHost", OnStopHost);
		L.RegFunction("OnMatchCreate", OnMatchCreate);
		L.RegFunction("OnMatchList", OnMatchList);
		L.RegFunction("OnMatchJoined", OnMatchJoined);
		L.RegFunction("OnDestroyMatch", OnDestroyMatch);
		L.RegFunction("OnDropConnection", OnDropConnection);
		L.RegFunction("OnSetMatchAttributes", OnSetMatchAttributes);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("matchName", get_matchName, set_matchName);
		L.RegVar("matchSize", get_matchSize, set_matchSize);
		L.RegVar("networkSceneName", get_networkSceneName, set_networkSceneName);
		L.RegVar("isNetworkActive", get_isNetworkActive, set_isNetworkActive);
		L.RegVar("client", get_client, set_client);
		L.RegVar("matchInfo", get_matchInfo, set_matchInfo);
		L.RegVar("matchMaker", get_matchMaker, set_matchMaker);
		L.RegVar("matches", get_matches, set_matches);
		L.RegVar("singleton", get_singleton, set_singleton);
		L.RegVar("networkPort", get_networkPort, set_networkPort);
		L.RegVar("serverBindToIP", get_serverBindToIP, set_serverBindToIP);
		L.RegVar("serverBindAddress", get_serverBindAddress, set_serverBindAddress);
		L.RegVar("networkAddress", get_networkAddress, set_networkAddress);
		L.RegVar("dontDestroyOnLoad", get_dontDestroyOnLoad, set_dontDestroyOnLoad);
		L.RegVar("runInBackground", get_runInBackground, set_runInBackground);
		L.RegVar("scriptCRCCheck", get_scriptCRCCheck, set_scriptCRCCheck);
		L.RegVar("maxDelay", get_maxDelay, set_maxDelay);
		L.RegVar("logLevel", get_logLevel, set_logLevel);
		L.RegVar("playerPrefab", get_playerPrefab, set_playerPrefab);
		L.RegVar("autoCreatePlayer", get_autoCreatePlayer, set_autoCreatePlayer);
		L.RegVar("playerSpawnMethod", get_playerSpawnMethod, set_playerSpawnMethod);
		L.RegVar("offlineScene", get_offlineScene, set_offlineScene);
		L.RegVar("onlineScene", get_onlineScene, set_onlineScene);
		L.RegVar("spawnPrefabs", get_spawnPrefabs, null);
		L.RegVar("startPositions", get_startPositions, null);
		L.RegVar("customConfig", get_customConfig, set_customConfig);
		L.RegVar("connectionConfig", get_connectionConfig, null);
		L.RegVar("globalConfig", get_globalConfig, null);
		L.RegVar("maxConnections", get_maxConnections, set_maxConnections);
		L.RegVar("channels", get_channels, null);
		L.RegVar("secureTunnelEndpoint", get_secureTunnelEndpoint, set_secureTunnelEndpoint);
		L.RegVar("useWebSockets", get_useWebSockets, set_useWebSockets);
		L.RegVar("useSimulator", get_useSimulator, set_useSimulator);
		L.RegVar("simulatedLatency", get_simulatedLatency, set_simulatedLatency);
		L.RegVar("packetLossPercentage", get_packetLossPercentage, set_packetLossPercentage);
		L.RegVar("matchHost", get_matchHost, set_matchHost);
		L.RegVar("matchPort", get_matchPort, set_matchPort);
		L.RegVar("clientLoadedScene", get_clientLoadedScene, set_clientLoadedScene);
		L.RegVar("migrationManager", get_migrationManager, null);
		L.RegVar("numPlayers", get_numPlayers, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetupMigrationManager(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkMigrationManager arg0 = (UnityEngine.Networking.NetworkMigrationManager)ToLua.CheckObject<UnityEngine.Networking.NetworkMigrationManager>(L, 2);
			obj.SetupMigrationManager(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartServer(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 1)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				bool o = obj.StartServer();
				LuaDLL.lua_pushboolean(L, o);
				return 1;
			}
			else if (count == 2)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.Match.MatchInfo arg0 = (UnityEngine.Networking.Match.MatchInfo)ToLua.CheckObject<UnityEngine.Networking.Match.MatchInfo>(L, 2);
				bool o = obj.StartServer(arg0);
				LuaDLL.lua_pushboolean(L, o);
				return 1;
			}
			else if (count == 3)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.ConnectionConfig arg0 = (UnityEngine.Networking.ConnectionConfig)ToLua.CheckObject<UnityEngine.Networking.ConnectionConfig>(L, 2);
				int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
				bool o = obj.StartServer(arg0, arg1);
				LuaDLL.lua_pushboolean(L, o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: UnityEngine.Networking.NetworkManager.StartServer");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int UseExternalClient(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkClient arg0 = (UnityEngine.Networking.NetworkClient)ToLua.CheckObject<UnityEngine.Networking.NetworkClient>(L, 2);
			obj.UseExternalClient(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartClient(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 1)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.NetworkClient o = obj.StartClient();
				ToLua.PushObject(L, o);
				return 1;
			}
			else if (count == 2)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.Match.MatchInfo arg0 = (UnityEngine.Networking.Match.MatchInfo)ToLua.CheckObject<UnityEngine.Networking.Match.MatchInfo>(L, 2);
				UnityEngine.Networking.NetworkClient o = obj.StartClient(arg0);
				ToLua.PushObject(L, o);
				return 1;
			}
			else if (count == 3)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.Match.MatchInfo arg0 = (UnityEngine.Networking.Match.MatchInfo)ToLua.CheckObject<UnityEngine.Networking.Match.MatchInfo>(L, 2);
				UnityEngine.Networking.ConnectionConfig arg1 = (UnityEngine.Networking.ConnectionConfig)ToLua.CheckObject<UnityEngine.Networking.ConnectionConfig>(L, 3);
				UnityEngine.Networking.NetworkClient o = obj.StartClient(arg0, arg1);
				ToLua.PushObject(L, o);
				return 1;
			}
			else if (count == 4)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.Match.MatchInfo arg0 = (UnityEngine.Networking.Match.MatchInfo)ToLua.CheckObject<UnityEngine.Networking.Match.MatchInfo>(L, 2);
				UnityEngine.Networking.ConnectionConfig arg1 = (UnityEngine.Networking.ConnectionConfig)ToLua.CheckObject<UnityEngine.Networking.ConnectionConfig>(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				UnityEngine.Networking.NetworkClient o = obj.StartClient(arg0, arg1, arg2);
				ToLua.PushObject(L, o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: UnityEngine.Networking.NetworkManager.StartClient");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartHost(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 1)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.NetworkClient o = obj.StartHost();
				ToLua.PushObject(L, o);
				return 1;
			}
			else if (count == 2)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.Match.MatchInfo arg0 = (UnityEngine.Networking.Match.MatchInfo)ToLua.CheckObject<UnityEngine.Networking.Match.MatchInfo>(L, 2);
				UnityEngine.Networking.NetworkClient o = obj.StartHost(arg0);
				ToLua.PushObject(L, o);
				return 1;
			}
			else if (count == 3)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.ConnectionConfig arg0 = (UnityEngine.Networking.ConnectionConfig)ToLua.CheckObject<UnityEngine.Networking.ConnectionConfig>(L, 2);
				int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
				UnityEngine.Networking.NetworkClient o = obj.StartHost(arg0, arg1);
				ToLua.PushObject(L, o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: UnityEngine.Networking.NetworkManager.StartHost");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopHost(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.StopHost();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopServer(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.StopServer();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopClient(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.StopClient();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ServerChangeScene(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.ServerChangeScene(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int RegisterStartPosition(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Transform arg0 = (UnityEngine.Transform)ToLua.CheckObject<UnityEngine.Transform>(L, 1);
			UnityEngine.Networking.NetworkManager.RegisterStartPosition(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int UnRegisterStartPosition(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Transform arg0 = (UnityEngine.Transform)ToLua.CheckObject<UnityEngine.Transform>(L, 1);
			UnityEngine.Networking.NetworkManager.UnRegisterStartPosition(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int IsClientConnected(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			bool o = obj.IsClientConnected();
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Shutdown(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			UnityEngine.Networking.NetworkManager.Shutdown();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnServerConnect(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			obj.OnServerConnect(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnServerDisconnect(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			obj.OnServerDisconnect(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnServerReady(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			obj.OnServerReady(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnServerAddPlayer(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 3)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
				short arg1 = (short)LuaDLL.luaL_checknumber(L, 3);
				obj.OnServerAddPlayer(arg0, arg1);
				return 0;
			}
			else if (count == 4)
			{
				UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
				UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
				short arg1 = (short)LuaDLL.luaL_checknumber(L, 3);
				UnityEngine.Networking.NetworkReader arg2 = (UnityEngine.Networking.NetworkReader)ToLua.CheckObject<UnityEngine.Networking.NetworkReader>(L, 4);
				obj.OnServerAddPlayer(arg0, arg1, arg2);
				return 0;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: UnityEngine.Networking.NetworkManager.OnServerAddPlayer");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetStartPosition(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Transform o = obj.GetStartPosition();
			ToLua.Push(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnServerRemovePlayer(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			UnityEngine.Networking.PlayerController arg1 = (UnityEngine.Networking.PlayerController)ToLua.CheckObject<UnityEngine.Networking.PlayerController>(L, 3);
			obj.OnServerRemovePlayer(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnServerError(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			obj.OnServerError(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnServerSceneChanged(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.OnServerSceneChanged(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnClientConnect(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			obj.OnClientConnect(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnClientDisconnect(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			obj.OnClientDisconnect(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnClientError(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			obj.OnClientError(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnClientNotReady(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			obj.OnClientNotReady(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnClientSceneChanged(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkConnection arg0 = (UnityEngine.Networking.NetworkConnection)ToLua.CheckObject<UnityEngine.Networking.NetworkConnection>(L, 2);
			obj.OnClientSceneChanged(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartMatchMaker(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.StartMatchMaker();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopMatchMaker(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.StopMatchMaker();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetMatchHost(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			bool arg2 = LuaDLL.luaL_checkboolean(L, 4);
			obj.SetMatchHost(arg0, arg1, arg2);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnStartHost(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.OnStartHost();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnStartServer(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.OnStartServer();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnStartClient(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			UnityEngine.Networking.NetworkClient arg0 = (UnityEngine.Networking.NetworkClient)ToLua.CheckObject<UnityEngine.Networking.NetworkClient>(L, 2);
			obj.OnStartClient(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnStopServer(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.OnStopServer();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnStopClient(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.OnStopClient();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnStopHost(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			obj.OnStopHost();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnMatchCreate(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			UnityEngine.Networking.Match.MatchInfo arg2 = (UnityEngine.Networking.Match.MatchInfo)ToLua.CheckObject<UnityEngine.Networking.Match.MatchInfo>(L, 4);
			obj.OnMatchCreate(arg0, arg1, arg2);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnMatchList(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			System.Collections.Generic.List<UnityEngine.Networking.Match.MatchInfoSnapshot> arg2 = (System.Collections.Generic.List<UnityEngine.Networking.Match.MatchInfoSnapshot>)ToLua.CheckObject(L, 4, typeof(System.Collections.Generic.List<UnityEngine.Networking.Match.MatchInfoSnapshot>));
			obj.OnMatchList(arg0, arg1, arg2);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnMatchJoined(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			UnityEngine.Networking.Match.MatchInfo arg2 = (UnityEngine.Networking.Match.MatchInfo)ToLua.CheckObject<UnityEngine.Networking.Match.MatchInfo>(L, 4);
			obj.OnMatchJoined(arg0, arg1, arg2);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnDestroyMatch(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			obj.OnDestroyMatch(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnDropConnection(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			obj.OnDropConnection(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnSetMatchAttributes(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			UnityEngine.Networking.NetworkManager  obj  = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			obj.OnSetMatchAttributes(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int op_Equality(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Object arg0 = (UnityEngine.Object)ToLua.ToObject(L, 1);
			UnityEngine.Object arg1 = (UnityEngine.Object)ToLua.ToObject(L, 2);
			bool o = arg0 == arg1;
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_matchName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string ret = obj.matchName;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_matchSize(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			uint ret = obj.matchSize;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchSize on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_networkSceneName(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, UnityEngine.Networking.NetworkManager.networkSceneName);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_isNetworkActive(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.isNetworkActive;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index isNetworkActive on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_client(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.NetworkClient ret = obj.client;
			ToLua.PushObject(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index client on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_matchInfo(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.Match.MatchInfo ret = obj.matchInfo;
			ToLua.PushObject(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchInfo on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_matchMaker(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.Match.NetworkMatch ret = obj.matchMaker;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchMaker on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_matches(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			System.Collections.Generic.List<UnityEngine.Networking.Match.MatchInfoSnapshot> ret = obj.matches;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matches on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_singleton(IntPtr L)
	{
		try
		{
			ToLua.Push(L, UnityEngine.Networking.NetworkManager.singleton);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_networkPort(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int ret = obj.networkPort;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index networkPort on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_serverBindToIP(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.serverBindToIP;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index serverBindToIP on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_serverBindAddress(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string ret = obj.serverBindAddress;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index serverBindAddress on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_networkAddress(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string ret = obj.networkAddress;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index networkAddress on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_dontDestroyOnLoad(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.dontDestroyOnLoad;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index dontDestroyOnLoad on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_runInBackground(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.runInBackground;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index runInBackground on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_scriptCRCCheck(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.scriptCRCCheck;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index scriptCRCCheck on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_maxDelay(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			float ret = obj.maxDelay;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index maxDelay on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_logLevel(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.LogFilter.FilterLevel ret = obj.logLevel;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index logLevel on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_playerPrefab(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.GameObject ret = obj.playerPrefab;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index playerPrefab on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_autoCreatePlayer(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.autoCreatePlayer;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index autoCreatePlayer on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_playerSpawnMethod(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.PlayerSpawnMethod ret = obj.playerSpawnMethod;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index playerSpawnMethod on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_offlineScene(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string ret = obj.offlineScene;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index offlineScene on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onlineScene(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string ret = obj.onlineScene;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onlineScene on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_spawnPrefabs(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			System.Collections.Generic.List<UnityEngine.GameObject> ret = obj.spawnPrefabs;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index spawnPrefabs on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_startPositions(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			System.Collections.Generic.List<UnityEngine.Transform> ret = obj.startPositions;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index startPositions on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_customConfig(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.customConfig;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index customConfig on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_connectionConfig(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.ConnectionConfig ret = obj.connectionConfig;
			ToLua.PushObject(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index connectionConfig on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_globalConfig(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.GlobalConfig ret = obj.globalConfig;
			ToLua.PushObject(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index globalConfig on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_maxConnections(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int ret = obj.maxConnections;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index maxConnections on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_channels(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			System.Collections.Generic.List<UnityEngine.Networking.QosType> ret = obj.channels;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index channels on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_secureTunnelEndpoint(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			System.Net.EndPoint ret = obj.secureTunnelEndpoint;
			ToLua.PushObject(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index secureTunnelEndpoint on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_useWebSockets(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.useWebSockets;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index useWebSockets on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_useSimulator(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.useSimulator;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index useSimulator on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_simulatedLatency(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int ret = obj.simulatedLatency;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index simulatedLatency on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_packetLossPercentage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			float ret = obj.packetLossPercentage;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index packetLossPercentage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_matchHost(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string ret = obj.matchHost;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchHost on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_matchPort(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int ret = obj.matchPort;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchPort on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_clientLoadedScene(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool ret = obj.clientLoadedScene;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index clientLoadedScene on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_migrationManager(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.NetworkMigrationManager ret = obj.migrationManager;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index migrationManager on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_numPlayers(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int ret = obj.numPlayers;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index numPlayers on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_matchName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.matchName = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_matchSize(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			uint arg0 = (uint)LuaDLL.luaL_checknumber(L, 2);
			obj.matchSize = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchSize on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_networkSceneName(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			UnityEngine.Networking.NetworkManager.networkSceneName = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_isNetworkActive(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.isNetworkActive = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index isNetworkActive on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_client(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.NetworkClient arg0 = (UnityEngine.Networking.NetworkClient)ToLua.CheckObject<UnityEngine.Networking.NetworkClient>(L, 2);
			obj.client = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index client on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_matchInfo(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.Match.MatchInfo arg0 = (UnityEngine.Networking.Match.MatchInfo)ToLua.CheckObject<UnityEngine.Networking.Match.MatchInfo>(L, 2);
			obj.matchInfo = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchInfo on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_matchMaker(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.Match.NetworkMatch arg0 = (UnityEngine.Networking.Match.NetworkMatch)ToLua.CheckObject<UnityEngine.Networking.Match.NetworkMatch>(L, 2);
			obj.matchMaker = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchMaker on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_matches(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			System.Collections.Generic.List<UnityEngine.Networking.Match.MatchInfoSnapshot> arg0 = (System.Collections.Generic.List<UnityEngine.Networking.Match.MatchInfoSnapshot>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<UnityEngine.Networking.Match.MatchInfoSnapshot>));
			obj.matches = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matches on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_singleton(IntPtr L)
	{
		try
		{
			UnityEngine.Networking.NetworkManager arg0 = (UnityEngine.Networking.NetworkManager)ToLua.CheckObject<UnityEngine.Networking.NetworkManager>(L, 2);
			UnityEngine.Networking.NetworkManager.singleton = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_networkPort(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.networkPort = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index networkPort on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_serverBindToIP(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.serverBindToIP = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index serverBindToIP on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_serverBindAddress(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.serverBindAddress = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index serverBindAddress on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_networkAddress(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.networkAddress = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index networkAddress on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_dontDestroyOnLoad(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.dontDestroyOnLoad = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index dontDestroyOnLoad on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_runInBackground(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.runInBackground = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index runInBackground on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_scriptCRCCheck(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.scriptCRCCheck = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index scriptCRCCheck on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_maxDelay(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.maxDelay = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index maxDelay on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_logLevel(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.LogFilter.FilterLevel arg0 = (UnityEngine.Networking.LogFilter.FilterLevel)ToLua.CheckObject(L, 2, typeof(UnityEngine.Networking.LogFilter.FilterLevel));
			obj.logLevel = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index logLevel on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_playerPrefab(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.GameObject arg0 = (UnityEngine.GameObject)ToLua.CheckObject(L, 2, typeof(UnityEngine.GameObject));
			obj.playerPrefab = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index playerPrefab on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_autoCreatePlayer(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.autoCreatePlayer = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index autoCreatePlayer on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_playerSpawnMethod(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			UnityEngine.Networking.PlayerSpawnMethod arg0 = (UnityEngine.Networking.PlayerSpawnMethod)ToLua.CheckObject(L, 2, typeof(UnityEngine.Networking.PlayerSpawnMethod));
			obj.playerSpawnMethod = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index playerSpawnMethod on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_offlineScene(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.offlineScene = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index offlineScene on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onlineScene(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.onlineScene = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onlineScene on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_customConfig(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.customConfig = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index customConfig on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_maxConnections(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.maxConnections = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index maxConnections on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_secureTunnelEndpoint(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			System.Net.EndPoint arg0 = (System.Net.EndPoint)ToLua.CheckObject<System.Net.EndPoint>(L, 2);
			obj.secureTunnelEndpoint = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index secureTunnelEndpoint on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_useWebSockets(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.useWebSockets = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index useWebSockets on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_useSimulator(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.useSimulator = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index useSimulator on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_simulatedLatency(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.simulatedLatency = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index simulatedLatency on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_packetLossPercentage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.packetLossPercentage = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index packetLossPercentage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_matchHost(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.matchHost = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchHost on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_matchPort(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.matchPort = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index matchPort on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_clientLoadedScene(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.NetworkManager obj = (UnityEngine.Networking.NetworkManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.clientLoadedScene = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index clientLoadedScene on a nil value");
		}
	}
}

