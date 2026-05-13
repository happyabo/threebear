using System;
using LuaInterface;

public class DNet_ClientSocket_ReceiveMsgWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(DNet.ClientSocket.ReceiveMsg), typeof(System.Object));
		L.RegFunction("SetData", SetData);
		L.RegFunction("New", _CreateDNet_ClientSocket_ReceiveMsg);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("nMsgID", get_nMsgID, set_nMsgID);
		L.RegVar("msg", get_msg, set_msg);
		L.RegVar("bFlag", get_bFlag, set_bFlag);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateDNet_ClientSocket_ReceiveMsg(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				DNet.ClientSocket.ReceiveMsg obj = new DNet.ClientSocket.ReceiveMsg();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: DNet.ClientSocket.ReceiveMsg.New");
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
			ToLua.CheckArgsCount(L, 4);
			DNet.ClientSocket.ReceiveMsg  obj  = (DNet.ClientSocket.ReceiveMsg)ToLua.CheckObject<DNet.ClientSocket.ReceiveMsg>(L, 1);
			short arg0 = (short)LuaDLL.luaL_checknumber(L, 2);
			byte[] arg1 = ToLua.CheckByteBuffer(L, 3);
			int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
			obj.SetData(arg0, arg1, arg2);
			return 0;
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
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket.ReceiveMsg obj = (DNet.ClientSocket.ReceiveMsg)o;
			short ret = obj.nMsgID;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index nMsgID on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_msg(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket.ReceiveMsg obj = (DNet.ClientSocket.ReceiveMsg)o;
			string ret = obj.msg;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index msg on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_bFlag(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket.ReceiveMsg obj = (DNet.ClientSocket.ReceiveMsg)o;
			bool ret = obj.bFlag;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index bFlag on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_nMsgID(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket.ReceiveMsg obj = (DNet.ClientSocket.ReceiveMsg)o;
			short arg0 = (short)LuaDLL.luaL_checknumber(L, 2);
			obj.nMsgID = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index nMsgID on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_msg(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket.ReceiveMsg obj = (DNet.ClientSocket.ReceiveMsg)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.msg = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index msg on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_bFlag(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket.ReceiveMsg obj = (DNet.ClientSocket.ReceiveMsg)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.bFlag = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index bFlag on a nil value");
		}
	}
}

