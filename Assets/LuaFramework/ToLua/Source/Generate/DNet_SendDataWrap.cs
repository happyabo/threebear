using System;
using LuaInterface;

public class DNet_SendDataWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(DNet.SendData), typeof(System.Object));
		L.RegFunction("New", _CreateDNet_SendData);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("data", get_data, set_data);
		L.RegVar("uMsgId", get_uMsgId, set_uMsgId);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateDNet_SendData(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				DNet.SendData obj = new DNet.SendData();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: DNet.SendData.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_data(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.SendData obj = (DNet.SendData)o;
			byte[] ret = obj.data;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index data on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_uMsgId(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.SendData obj = (DNet.SendData)o;
			ulong ret = obj.uMsgId;
			LuaDLL.tolua_pushuint64(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index uMsgId on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_data(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.SendData obj = (DNet.SendData)o;
			byte[] arg0 = ToLua.CheckByteBuffer(L, 2);
			obj.data = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index data on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_uMsgId(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.SendData obj = (DNet.SendData)o;
			ulong arg0 = LuaDLL.tolua_checkuint64(L, 2);
			obj.uMsgId = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index uMsgId on a nil value");
		}
	}
}

