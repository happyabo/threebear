using System;
using LuaInterface;

public class ServerListManagerWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(ServerListManager), typeof(System.Object));
		L.RegFunction("ChangeDomain", ChangeDomain);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("OnChangeServerList", get_OnChangeServerList, set_OnChangeServerList);
		L.RegVar("Instance", get_Instance, null);
		L.RegVar("ServerListRet", get_ServerListRet, set_ServerListRet);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ChangeDomain(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			ServerListManager  obj  = (ServerListManager)ToLua.CheckObject<ServerListManager>(L, 1);
			bool o = obj.ChangeDomain();
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnChangeServerList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ServerListManager obj = (ServerListManager)o;
			System.Action ret = obj.OnChangeServerList;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index OnChangeServerList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Instance(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, ServerListManager.Instance);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ServerListRet(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ServerListManager obj = (ServerListManager)o;
			string ret = obj.ServerListRet;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ServerListRet on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnChangeServerList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ServerListManager obj = (ServerListManager)o;
			System.Action arg0 = (System.Action)ToLua.CheckDelegate<System.Action>(L, 2);
			obj.OnChangeServerList = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index OnChangeServerList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ServerListRet(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ServerListManager obj = (ServerListManager)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.ServerListRet = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ServerListRet on a nil value");
		}
	}
}

