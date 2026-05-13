using System;
using LuaInterface;

public class DNet_NetworkClientWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(DNet.NetworkClient), typeof(System.Object));
		L.RegFunction("Connect", Connect);
		L.RegFunction("CorouConnectCallBack", CorouConnectCallBack);
		L.RegFunction("SetTerminateFlag", SetTerminateFlag);
		L.RegFunction("WaitTermination", WaitTermination);
		L.RegFunction("Disconnect", Disconnect);
		L.RegFunction("SendPkg", SendPkg);
		L.RegFunction("CheckConnection", CheckConnection);
		L.RegFunction("Update", Update);
		L.RegFunction("New", _CreateDNet_NetworkClient);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("MSG_ENCODE_MAP", get_MSG_ENCODE_MAP, null);
		L.RegVar("MSG_DECODE_MAP", get_MSG_DECODE_MAP, null);
		L.RegVar("onEventChangeFn", get_onEventChangeFn, set_onEventChangeFn);
		L.RegVar("onReceiveMessageFn", get_onReceiveMessageFn, set_onReceiveMessageFn);
		L.RegVar("onReceiveTextMessageFn", get_onReceiveTextMessageFn, set_onReceiveTextMessageFn);
		L.RegVar("clientName", get_clientName, set_clientName);
		L.RegConstant("HEAD_MSG_LENGTH", 8);
		L.RegVar("connectDone", get_connectDone, set_connectDone);
		L.RegVar("isconnecting", get_isconnecting, set_isconnecting);
		L.RegVar("lockobj", get_lockobj, set_lockobj);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateDNet_NetworkClient(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 1)
			{
				string arg0 = ToLua.CheckString(L, 1);
				DNet.NetworkClient obj = new DNet.NetworkClient(arg0);
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: DNet.NetworkClient.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Connect(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			DNet.NetworkClient  obj  = (DNet.NetworkClient)ToLua.CheckObject<DNet.NetworkClient>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			bool o = obj.Connect(arg0, arg1);
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CorouConnectCallBack(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			DNet.NetworkClient  obj  = (DNet.NetworkClient)ToLua.CheckObject<DNet.NetworkClient>(L, 1);
			System.IAsyncResult arg0 = (System.IAsyncResult)ToLua.CheckObject<System.IAsyncResult>(L, 2);
			System.Collections.IEnumerator o = obj.CorouConnectCallBack(arg0);
			ToLua.Push(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetTerminateFlag(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.NetworkClient  obj  = (DNet.NetworkClient)ToLua.CheckObject<DNet.NetworkClient>(L, 1);
			obj.SetTerminateFlag();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int WaitTermination(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.NetworkClient  obj  = (DNet.NetworkClient)ToLua.CheckObject<DNet.NetworkClient>(L, 1);
			obj.WaitTermination();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Disconnect(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.NetworkClient  obj  = (DNet.NetworkClient)ToLua.CheckObject<DNet.NetworkClient>(L, 1);
			obj.Disconnect();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SendPkg(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			DNet.NetworkClient  obj  = (DNet.NetworkClient)ToLua.CheckObject<DNet.NetworkClient>(L, 1);
			byte[] arg0 = ToLua.CheckByteBuffer(L, 2);
			ulong arg1 = LuaDLL.tolua_checkuint64(L, 3);
			obj.SendPkg(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CheckConnection(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.NetworkClient  obj  = (DNet.NetworkClient)ToLua.CheckObject<DNet.NetworkClient>(L, 1);
			bool o = obj.CheckConnection();
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Update(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.NetworkClient  obj  = (DNet.NetworkClient)ToLua.CheckObject<DNet.NetworkClient>(L, 1);
			obj.Update();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_MSG_ENCODE_MAP(IntPtr L)
	{
		try
		{
			ToLua.Push(L, DNet.NetworkClient.MSG_ENCODE_MAP);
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
			ToLua.Push(L, DNet.NetworkClient.MSG_DECODE_MAP);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onEventChangeFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			LuaInterface.LuaFunction ret = obj.onEventChangeFn;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onEventChangeFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onReceiveMessageFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			LuaInterface.LuaFunction ret = obj.onReceiveMessageFn;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceiveMessageFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onReceiveTextMessageFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			LuaInterface.LuaFunction ret = obj.onReceiveTextMessageFn;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceiveTextMessageFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_clientName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			string ret = obj.clientName;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index clientName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_connectDone(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			System.Threading.ManualResetEvent ret = obj.connectDone;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index connectDone on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_isconnecting(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			bool ret = obj.isconnecting;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index isconnecting on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_lockobj(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			object ret = obj.lockobj;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index lockobj on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onEventChangeFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onEventChangeFn = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onEventChangeFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onReceiveMessageFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onReceiveMessageFn = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceiveMessageFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onReceiveTextMessageFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onReceiveTextMessageFn = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceiveTextMessageFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_clientName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.clientName = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index clientName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_connectDone(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			System.Threading.ManualResetEvent arg0 = (System.Threading.ManualResetEvent)ToLua.CheckObject(L, 2, typeof(System.Threading.ManualResetEvent));
			obj.connectDone = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index connectDone on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_isconnecting(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.isconnecting = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index isconnecting on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_lockobj(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.NetworkClient obj = (DNet.NetworkClient)o;
			object arg0 = ToLua.ToVarObject(L, 2);
			obj.lockobj = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index lockobj on a nil value");
		}
	}
}

