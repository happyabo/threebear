using System;
using LuaInterface;

public class CardVoiceMngWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(CardVoiceMng), typeof(System.Object));
		L.RegFunction("Init", Init);
		L.RegFunction("DownloadVoice", DownloadVoice);
		L.RegFunction("UploadVoice", UploadVoice);
		L.RegFunction("New", _CreateCardVoiceMng);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("DownloadCallback", get_DownloadCallback, set_DownloadCallback);
		L.RegVar("UploadCallback", get_UploadCallback, set_UploadCallback);
		L.RegVar("instance", get_instance, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateCardVoiceMng(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				CardVoiceMng obj = new CardVoiceMng();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: CardVoiceMng.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Init(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			CardVoiceMng  obj  = (CardVoiceMng)ToLua.CheckObject<CardVoiceMng>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.Init(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DownloadVoice(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			CardVoiceMng  obj  = (CardVoiceMng)ToLua.CheckObject<CardVoiceMng>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.DownloadVoice(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int UploadVoice(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			CardVoiceMng  obj  = (CardVoiceMng)ToLua.CheckObject<CardVoiceMng>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.UploadVoice(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_DownloadCallback(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CardVoiceMng obj = (CardVoiceMng)o;
			LuaInterface.LuaFunction ret = obj.DownloadCallback;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index DownloadCallback on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_UploadCallback(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CardVoiceMng obj = (CardVoiceMng)o;
			LuaInterface.LuaFunction ret = obj.UploadCallback;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index UploadCallback on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_instance(IntPtr L)
	{
		try
		{
			ToLua.PushObject(L, CardVoiceMng.instance);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_DownloadCallback(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CardVoiceMng obj = (CardVoiceMng)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.DownloadCallback = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index DownloadCallback on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_UploadCallback(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CardVoiceMng obj = (CardVoiceMng)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.UploadCallback = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index UploadCallback on a nil value");
		}
	}
}

