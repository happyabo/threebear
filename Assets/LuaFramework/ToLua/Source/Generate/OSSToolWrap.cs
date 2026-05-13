using System;
using LuaInterface;

public class OSSToolWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(OSSTool), typeof(VoiceClient));
		L.RegFunction("Init", Init);
		L.RegFunction("PutObject", PutObject);
		L.RegFunction("Pull", Pull);
		L.RegFunction("New", _CreateOSSTool);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("OnUploadFinish", get_OnUploadFinish, set_OnUploadFinish);
		L.RegVar("OnUploadError", get_OnUploadError, set_OnUploadError);
		L.RegVar("Instance", get_Instance, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateOSSTool(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				OSSTool obj = new OSSTool();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: OSSTool.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Init(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			OSSTool  obj  = (OSSTool)ToLua.CheckObject<OSSTool>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.Init(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int PutObject(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			OSSTool  obj  = (OSSTool)ToLua.CheckObject<OSSTool>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			obj.PutObject(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Pull(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			OSSTool  obj  = (OSSTool)ToLua.CheckObject<OSSTool>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			obj.Pull(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnUploadFinish(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			OSSTool obj = (OSSTool)o;
			System.Action<string> ret = obj.OnUploadFinish;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index OnUploadFinish on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnUploadError(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			OSSTool obj = (OSSTool)o;
			System.Action<string> ret = obj.OnUploadError;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index OnUploadError on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Instance(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, OSSTool.Instance);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnUploadFinish(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			OSSTool obj = (OSSTool)o;
			System.Action<string> arg0 = (System.Action<string>)ToLua.CheckDelegate<System.Action<string>>(L, 2);
			obj.OnUploadFinish = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index OnUploadFinish on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnUploadError(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			OSSTool obj = (OSSTool)o;
			System.Action<string> arg0 = (System.Action<string>)ToLua.CheckDelegate<System.Action<string>>(L, 2);
			obj.OnUploadError = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index OnUploadError on a nil value");
		}
	}
}

