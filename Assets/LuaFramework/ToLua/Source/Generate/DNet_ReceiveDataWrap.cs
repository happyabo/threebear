using System;
using LuaInterface;

public class DNet_ReceiveDataWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(DNet.ReceiveData), typeof(System.Object));
		L.RegFunction("SetData", SetData);
		L.RegFunction("ToString", ToString);
		L.RegFunction("New", _CreateDNet_ReceiveData);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("nMsgID", get_nMsgID, set_nMsgID);
		L.RegVar("messageName", get_messageName, set_messageName);
		L.RegVar("dataBuffer", get_dataBuffer, set_dataBuffer);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateDNet_ReceiveData(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				DNet.ReceiveData obj = new DNet.ReceiveData();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: DNet.ReceiveData.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetData(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			DNet.ReceiveData  obj  = (DNet.ReceiveData)ToLua.CheckObject<DNet.ReceiveData>(L, 1);
			byte[] arg0 = ToLua.CheckByteBuffer(L, 2);
			obj.SetData(arg0);
			return 0;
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
			DNet.ReceiveData  obj  = (DNet.ReceiveData)ToLua.CheckObject<DNet.ReceiveData>(L, 1);
			string o = obj.ToString();
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_nMsgID(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ReceiveData obj = (DNet.ReceiveData)o;
			short ret = obj.nMsgID;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index nMsgID on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_messageName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ReceiveData obj = (DNet.ReceiveData)o;
			string ret = obj.messageName;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index messageName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_dataBuffer(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ReceiveData obj = (DNet.ReceiveData)o;
			byte[] ret = obj.dataBuffer;
			LuaDLL.tolua_pushlstring(L, ret, ret.Length);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index dataBuffer on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_nMsgID(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ReceiveData obj = (DNet.ReceiveData)o;
			short arg0 = (short)LuaDLL.luaL_checknumber(L, 2);
			obj.nMsgID = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index nMsgID on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_messageName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ReceiveData obj = (DNet.ReceiveData)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.messageName = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index messageName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_dataBuffer(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ReceiveData obj = (DNet.ReceiveData)o;
			byte[] arg0 = ToLua.CheckByteBuffer(L, 2);
			obj.dataBuffer = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index dataBuffer on a nil value");
		}
	}
}

