using System;
using LuaInterface;

public class DNet_ClientSocketWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(DNet.ClientSocket), typeof(System.Object));
		L.RegFunction("EncodeStr", EncodeStr);
		L.RegFunction("DecodeStr", DecodeStr);
		L.RegFunction("GetInstance", GetInstance);
		L.RegFunction("ConnectDo", ConnectDo);
		L.RegFunction("InitClientSocket", InitClientSocket);
		L.RegFunction("Enqueue", Enqueue);
		L.RegFunction("SetMessageFlag", SetMessageFlag);
		L.RegFunction("EnqueueEvent", EnqueueEvent);
		L.RegFunction("Update", Update);
		L.RegFunction("ClearMesage", ClearMesage);
		L.RegFunction("SendMessageForLua", SendMessageForLua);
		L.RegFunction("SendHeartBeat", SendHeartBeat);
		L.RegFunction("SendMessage", SendMessage);
		L.RegFunction("IsSocketExist", IsSocketExist);
		L.RegFunction("GetTimeStamp", GetTimeStamp);
		L.RegFunction("CloseSocket", CloseSocket);
		L.RegFunction("StartHeartBeat", StartHeartBeat);
		L.RegFunction("StopHeartBeat", StopHeartBeat);
		L.RegFunction("New", _CreateDNet_ClientSocket);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("HeartBeatFrequency", get_HeartBeatFrequency, set_HeartBeatFrequency);
		L.RegVar("onReceiveMessageFn", get_onReceiveMessageFn, set_onReceiveMessageFn);
		L.RegVar("onEventChangeFn", get_onEventChangeFn, set_onEventChangeFn);
		L.RegVar("MessageList", get_MessageList, set_MessageList);
		L.RegVar("NetEventQueue", get_NetEventQueue, set_NetEventQueue);
		L.RegVar("lastMessageTime", get_lastMessageTime, set_lastMessageTime);
		L.RegVar("lastTempMessage", get_lastTempMessage, set_lastTempMessage);
		L.RegVar("luaclientID", get_luaclientID, set_luaclientID);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateDNet_ClientSocket(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				DNet.ClientSocket obj = new DNet.ClientSocket();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: DNet.ClientSocket.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EncodeStr(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			byte[] o = DNet.ClientSocket.EncodeStr(arg0);
			ToLua.Push(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DecodeStr(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			byte[] arg0 = ToLua.CheckByteBuffer(L, 1);
			string o = DNet.ClientSocket.DecodeStr(arg0);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetInstance(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			DNet.ClientSocket o = DNet.ClientSocket.GetInstance();
			ToLua.PushObject(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ConnectDo(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 1);
			LuaFunction arg1 = ToLua.CheckLuaFunction(L, 2);
			string arg2 = ToLua.CheckString(L, 3);
			DNet.ClientSocket o = DNet.ClientSocket.ConnectDo(arg0, arg1, arg2);
			ToLua.PushObject(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int InitClientSocket(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			obj.InitClientSocket();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Enqueue(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			DNet.ClientSocket.ReceiveMsg arg0 = (DNet.ClientSocket.ReceiveMsg)ToLua.CheckObject<DNet.ClientSocket.ReceiveMsg>(L, 2);
			obj.Enqueue(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetMessageFlag(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			obj.SetMessageFlag();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnqueueEvent(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			string arg2 = ToLua.CheckString(L, 4);
			obj.EnqueueEvent(arg0, arg1, arg2);
			return 0;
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
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			obj.Update();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ClearMesage(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			obj.ClearMesage();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SendMessageForLua(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			short arg0 = (short)LuaDLL.luaL_checknumber(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			obj.SendMessageForLua(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SendHeartBeat(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			bool o = obj.SendHeartBeat();
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SendMessage(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.SendMessage(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int IsSocketExist(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			bool o = DNet.ClientSocket.IsSocketExist();
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetTimeStamp(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			string o = DNet.ClientSocket.GetTimeStamp();
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CloseSocket(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				DNet.ClientSocket.CloseSocket();
				return 0;
			}
			else if (count == 1)
			{
				bool arg0 = LuaDLL.luaL_checkboolean(L, 1);
				DNet.ClientSocket.CloseSocket(arg0);
				return 0;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: DNet.ClientSocket.CloseSocket");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartHeartBeat(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			obj.StartHeartBeat();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopHeartBeat(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			DNet.ClientSocket  obj  = (DNet.ClientSocket)ToLua.CheckObject<DNet.ClientSocket>(L, 1);
			obj.StopHeartBeat();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_HeartBeatFrequency(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			int ret = obj.HeartBeatFrequency;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index HeartBeatFrequency on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onReceiveMessageFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			LuaInterface.LuaFunction ret = obj.onReceiveMessageFn;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceiveMessageFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onEventChangeFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			LuaInterface.LuaFunction ret = obj.onEventChangeFn;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onEventChangeFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_MessageList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			System.Collections.Generic.List<DNet.ClientSocket.ReceiveMsg> ret = obj.MessageList;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index MessageList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_NetEventQueue(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			System.Collections.Generic.Queue<string[]> ret = obj.NetEventQueue;
			ToLua.PushObject(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index NetEventQueue on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_lastMessageTime(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			float ret = obj.lastMessageTime;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index lastMessageTime on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_lastTempMessage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			DNet.ClientSocket.CardMessageBase ret = obj.lastTempMessage;
			ToLua.PushObject(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index lastTempMessage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_luaclientID(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			string ret = obj.luaclientID;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index luaclientID on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_HeartBeatFrequency(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.HeartBeatFrequency = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index HeartBeatFrequency on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onReceiveMessageFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onReceiveMessageFn = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceiveMessageFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onEventChangeFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onEventChangeFn = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onEventChangeFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_MessageList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			System.Collections.Generic.List<DNet.ClientSocket.ReceiveMsg> arg0 = (System.Collections.Generic.List<DNet.ClientSocket.ReceiveMsg>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<DNet.ClientSocket.ReceiveMsg>));
			obj.MessageList = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index MessageList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_NetEventQueue(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			System.Collections.Generic.Queue<string[]> arg0 = (System.Collections.Generic.Queue<string[]>)ToLua.CheckObject<System.Collections.Generic.Queue<string[]>>(L, 2);
			obj.NetEventQueue = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index NetEventQueue on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_lastMessageTime(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.lastMessageTime = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index lastMessageTime on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_lastTempMessage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			DNet.ClientSocket.CardMessageBase arg0 = (DNet.ClientSocket.CardMessageBase)ToLua.CheckObject<DNet.ClientSocket.CardMessageBase>(L, 2);
			obj.lastTempMessage = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index lastTempMessage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_luaclientID(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			DNet.ClientSocket obj = (DNet.ClientSocket)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.luaclientID = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index luaclientID on a nil value");
		}
	}
}

