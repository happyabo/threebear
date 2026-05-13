using System;
using LuaInterface;

public class RequestToolWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(RequestTool), typeof(System.Object));
		L.RegFunction("Get", Get);
		L.RegFunction("Delete", Delete);
		L.RegFunction("Post", Post);
		L.RegFunction("Put", Put);
		L.RegFunction("GetEncodeString", GetEncodeString);
		L.RegFunction("GetDecodeString", GetDecodeString);
		L.RegFunction("New", _CreateRequestTool);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("MSG_ENCODE_MAP", get_MSG_ENCODE_MAP, set_MSG_ENCODE_MAP);
		L.RegVar("MSG_DECODE_MAP", get_MSG_DECODE_MAP, set_MSG_DECODE_MAP);
		L.RegVar("acceptstring", get_acceptstring, set_acceptstring);
		L.RegVar("appkey", get_appkey, set_appkey);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateRequestTool(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				RequestTool obj = new RequestTool();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: RequestTool.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Get(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			string arg0 = ToLua.CheckString(L, 1);
			string arg1 = ToLua.CheckString(L, 2);
			string arg2 = ToLua.CheckString(L, 3);
			string o = RequestTool.Get(arg0, arg1, arg2);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Delete(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			string arg0 = ToLua.CheckString(L, 1);
			string arg1 = ToLua.CheckString(L, 2);
			string arg2 = ToLua.CheckString(L, 3);
			string o = RequestTool.Delete(arg0, arg1, arg2);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Post(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 4)
			{
				string arg0 = ToLua.CheckString(L, 1);
				string arg1 = ToLua.CheckString(L, 2);
				System.Collections.Generic.Dictionary<string,System.IO.Stream> arg2 = (System.Collections.Generic.Dictionary<string,System.IO.Stream>)ToLua.CheckObject(L, 3, typeof(System.Collections.Generic.Dictionary<string,System.IO.Stream>));
				string arg3 = ToLua.CheckString(L, 4);
				string o = RequestTool.Post(arg0, arg1, arg2, arg3);
				LuaDLL.lua_pushstring(L, o);
				return 1;
			}
			else if (count == 5)
			{
				string arg0 = ToLua.CheckString(L, 1);
				string arg1 = ToLua.CheckString(L, 2);
				System.Collections.Generic.Dictionary<string,System.IO.Stream> arg2 = (System.Collections.Generic.Dictionary<string,System.IO.Stream>)ToLua.CheckObject(L, 3, typeof(System.Collections.Generic.Dictionary<string,System.IO.Stream>));
				string arg3 = ToLua.CheckString(L, 4);
				int arg4 = (int)LuaDLL.luaL_checknumber(L, 5);
				string o = RequestTool.Post(arg0, arg1, arg2, arg3, arg4);
				LuaDLL.lua_pushstring(L, o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: RequestTool.Post");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Put(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			string arg0 = ToLua.CheckString(L, 1);
			string arg1 = ToLua.CheckString(L, 2);
			System.Collections.Generic.Dictionary<string,System.IO.Stream> arg2 = (System.Collections.Generic.Dictionary<string,System.IO.Stream>)ToLua.CheckObject(L, 3, typeof(System.Collections.Generic.Dictionary<string,System.IO.Stream>));
			string arg3 = ToLua.CheckString(L, 4);
			string o = RequestTool.Put(arg0, arg1, arg2, arg3);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetEncodeString(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			string o = RequestTool.GetEncodeString(arg0);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetDecodeString(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			string o = RequestTool.GetDecodeString(arg0);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_MSG_ENCODE_MAP(IntPtr L)
	{
		try
		{
			ToLua.Push(L, RequestTool.MSG_ENCODE_MAP);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_MSG_DECODE_MAP(IntPtr L)
	{
		try
		{
			ToLua.Push(L, RequestTool.MSG_DECODE_MAP);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_acceptstring(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, RequestTool.acceptstring);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_appkey(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, RequestTool.appkey);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_MSG_ENCODE_MAP(IntPtr L)
	{
		try
		{
			byte[] arg0 = ToLua.CheckByteBuffer(L, 2);
			RequestTool.MSG_ENCODE_MAP = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_MSG_DECODE_MAP(IntPtr L)
	{
		try
		{
			byte[] arg0 = ToLua.CheckByteBuffer(L, 2);
			RequestTool.MSG_DECODE_MAP = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_acceptstring(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			RequestTool.acceptstring = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_appkey(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			RequestTool.appkey = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

