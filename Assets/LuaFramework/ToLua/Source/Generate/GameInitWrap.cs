using System;
using LuaInterface;

public class GameInitWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(GameInit), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("Destroy", Destroy);
		L.RegFunction("ReloadCurScene", ReloadCurScene);
		L.RegFunction("Restart", Restart);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("startLuaName", get_startLuaName, set_startLuaName);
		L.RegVar("encryptFilePathHeadStr", get_encryptFilePathHeadStr, set_encryptFilePathHeadStr);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Destroy(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GameInit  obj  = (GameInit)ToLua.CheckObject<GameInit>(L, 1);
			obj.Destroy();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ReloadCurScene(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GameInit  obj  = (GameInit)ToLua.CheckObject<GameInit>(L, 1);
			obj.ReloadCurScene();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Restart(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GameInit  obj  = (GameInit)ToLua.CheckObject<GameInit>(L, 1);
			obj.Restart();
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
	static int get_startLuaName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameInit obj = (GameInit)o;
			string ret = obj.startLuaName;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index startLuaName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_encryptFilePathHeadStr(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, GameInit.encryptFilePathHeadStr);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_startLuaName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameInit obj = (GameInit)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.startLuaName = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index startLuaName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_encryptFilePathHeadStr(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			GameInit.encryptFilePathHeadStr = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

