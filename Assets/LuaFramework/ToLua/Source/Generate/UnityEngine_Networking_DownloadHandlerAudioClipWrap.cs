using System;
using LuaInterface;

public class UnityEngine_Networking_DownloadHandlerAudioClipWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(UnityEngine.Networking.DownloadHandlerAudioClip), typeof(UnityEngine.Networking.DownloadHandler));
		L.RegFunction("GetContent", GetContent);
		L.RegFunction("New", _CreateUnityEngine_Networking_DownloadHandlerAudioClip);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("audioClip", get_audioClip, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateUnityEngine_Networking_DownloadHandlerAudioClip(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 2)
			{
				string arg0 = ToLua.CheckString(L, 1);
				UnityEngine.AudioType arg1 = (UnityEngine.AudioType)ToLua.CheckObject(L, 2, typeof(UnityEngine.AudioType));
				UnityEngine.Networking.DownloadHandlerAudioClip obj = new UnityEngine.Networking.DownloadHandlerAudioClip(arg0, arg1);
				ToLua.PushSealed(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: UnityEngine.Networking.DownloadHandlerAudioClip.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetContent(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			UnityEngine.Networking.UnityWebRequest arg0 = (UnityEngine.Networking.UnityWebRequest)ToLua.CheckObject<UnityEngine.Networking.UnityWebRequest>(L, 1);
			UnityEngine.AudioClip o = UnityEngine.Networking.DownloadHandlerAudioClip.GetContent(arg0);
			ToLua.PushSealed(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_audioClip(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnityEngine.Networking.DownloadHandlerAudioClip obj = (UnityEngine.Networking.DownloadHandlerAudioClip)o;
			UnityEngine.AudioClip ret = obj.audioClip;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index audioClip on a nil value");
		}
	}
}

