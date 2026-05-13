using System;
using LuaInterface;

public class ClientData_ServerListInfoWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(ClientData.ServerListInfo), typeof(System.Object));
		L.RegFunction("ToString", ToString);
		L.RegFunction("New", _CreateClientData_ServerListInfo);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("name", get_name, set_name);
		L.RegVar("serverpath", get_serverpath, set_serverpath);
		L.RegVar("socketinfo", get_socketinfo, set_socketinfo);
		L.RegVar("mj_proxy", get_mj_proxy, set_mj_proxy);
		L.RegVar("pk_proxy", get_pk_proxy, set_pk_proxy);
		L.RegVar("usesdk", get_usesdk, set_usesdk);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateClientData_ServerListInfo(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				ClientData.ServerListInfo obj = new ClientData.ServerListInfo();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: ClientData.ServerListInfo.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ToString(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			ClientData.ServerListInfo  obj  = (ClientData.ServerListInfo)ToLua.CheckObject<ClientData.ServerListInfo>(L, 1);
			string o = obj.ToString();
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_name(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string ret = obj.name;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index name on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_serverpath(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string ret = obj.serverpath;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index serverpath on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_socketinfo(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string ret = obj.socketinfo;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index socketinfo on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_mj_proxy(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string ret = obj.mj_proxy;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index mj_proxy on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_pk_proxy(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string ret = obj.pk_proxy;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index pk_proxy on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_usesdk(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			bool ret = obj.usesdk;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index usesdk on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_name(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.name = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index name on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_serverpath(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.serverpath = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index serverpath on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_socketinfo(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.socketinfo = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index socketinfo on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_mj_proxy(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.mj_proxy = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index mj_proxy on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_pk_proxy(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.pk_proxy = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index pk_proxy on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_usesdk(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerListInfo obj = (ClientData.ServerListInfo)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.usesdk = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index usesdk on a nil value");
		}
	}
}

