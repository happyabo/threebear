using System;
using LuaInterface;

public class gcloud_voice_GCloudVoiceWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(gcloud_voice.GCloudVoice), typeof(System.Object));
		L.RegFunction("GetEngine", GetEngine);
		L.RegFunction("New", _Creategcloud_voice_GCloudVoice);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _Creategcloud_voice_GCloudVoice(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				gcloud_voice.GCloudVoice obj = new gcloud_voice.GCloudVoice();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: gcloud_voice.GCloudVoice.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetEngine(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			gcloud_voice.IGCloudVoice o = gcloud_voice.GCloudVoice.GetEngine();
			ToLua.PushObject(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

