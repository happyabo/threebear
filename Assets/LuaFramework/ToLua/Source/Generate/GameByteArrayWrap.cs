using System;
using LuaInterface;

public class GameByteArrayWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(GameByteArray), typeof(System.Object));
		L.RegFunction("ToString", ToString);
		L.RegFunction("New", _CreateGameByteArray);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("dataBuffer", get_dataBuffer, set_dataBuffer);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateGameByteArray(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				GameByteArray obj = new GameByteArray();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: GameByteArray.New");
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
			GameByteArray  obj  = (GameByteArray)ToLua.CheckObject<GameByteArray>(L, 1);
			string o = obj.ToString();
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_dataBuffer(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameByteArray obj = (GameByteArray)o;
			byte[] ret = obj.dataBuffer;
			LuaDLL.tolua_pushlstring(L, ret, ret.Length);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index dataBuffer on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_dataBuffer(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameByteArray obj = (GameByteArray)o;
			byte[] arg0 = ToLua.CheckByteBuffer(L, 2);
			obj.dataBuffer = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index dataBuffer on a nil value");
		}
	}
}

