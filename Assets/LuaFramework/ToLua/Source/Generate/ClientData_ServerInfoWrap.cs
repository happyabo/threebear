using System;
using LuaInterface;

public class ClientData_ServerInfoWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(ClientData.ServerInfo), typeof(System.Object));
		L.RegFunction("New", _CreateClientData_ServerInfo);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("uri", get_uri, set_uri);
		L.RegVar("ip", get_ip, set_ip);
		L.RegVar("port", get_port, set_port);
		L.RegVar("usesdk", get_usesdk, set_usesdk);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateClientData_ServerInfo(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				ClientData.ServerInfo obj = new ClientData.ServerInfo();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: ClientData.ServerInfo.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_uri(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerInfo obj = (ClientData.ServerInfo)o;
			string ret = obj.uri;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index uri on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ip(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerInfo obj = (ClientData.ServerInfo)o;
			string ret = obj.ip;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ip on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_port(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerInfo obj = (ClientData.ServerInfo)o;
			int ret = obj.port;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index port on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_usesdk(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerInfo obj = (ClientData.ServerInfo)o;
			bool ret = obj.usesdk;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index usesdk on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_uri(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerInfo obj = (ClientData.ServerInfo)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.uri = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index uri on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ip(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerInfo obj = (ClientData.ServerInfo)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.ip = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ip on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_port(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerInfo obj = (ClientData.ServerInfo)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.port = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index port on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_usesdk(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ClientData.ServerInfo obj = (ClientData.ServerInfo)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.usesdk = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index usesdk on a nil value");
		}
	}
}

