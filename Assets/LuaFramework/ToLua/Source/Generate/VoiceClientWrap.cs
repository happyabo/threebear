using System;
using LuaInterface;

public class VoiceClientWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(VoiceClient), typeof(System.Object));
		L.RegFunction("PutObject", PutObject);
		L.RegFunction("Pull", Pull);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int PutObject(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			VoiceClient  obj  = (VoiceClient)ToLua.CheckObject<VoiceClient>(L, 1);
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
			VoiceClient  obj  = (VoiceClient)ToLua.CheckObject<VoiceClient>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			obj.Pull(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

