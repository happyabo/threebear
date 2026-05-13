using System;
using LuaInterface;

public class LogMngWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(LogMng), typeof(System.Object));
		L.RegFunction("StartSaveLog", StartSaveLog);
		L.RegFunction("StopSaveLog", StopSaveLog);
		L.RegFunction("SetLogShow", SetLogShow);
		L.RegFunction("New", _CreateLogMng);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("ToLuaSaveLog", get_ToLuaSaveLog, set_ToLuaSaveLog);
		L.RegVar("Instance", get_Instance, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateLogMng(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				LogMng obj = new LogMng();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: LogMng.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartSaveLog(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			LogMng  obj  = (LogMng)ToLua.CheckObject<LogMng>(L, 1);
			obj.StartSaveLog();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopSaveLog(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			LogMng  obj  = (LogMng)ToLua.CheckObject<LogMng>(L, 1);
			obj.StopSaveLog();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetLogShow(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			LogMng  obj  = (LogMng)ToLua.CheckObject<LogMng>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.SetLogShow(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ToLuaSaveLog(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			LogMng obj = (LogMng)o;
			System.Action<string> ret = obj.ToLuaSaveLog;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ToLuaSaveLog on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_Instance(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, LogMng.Instance);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ToLuaSaveLog(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			LogMng obj = (LogMng)o;
			System.Action<string> arg0 = (System.Action<string>)ToLua.CheckDelegate<System.Action<string>>(L, 2);
			obj.ToLuaSaveLog = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ToLuaSaveLog on a nil value");
		}
	}
}

