using System;
using LuaInterface;

public class GVoiceManagerWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(GVoiceManager), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("Init", Init);
		L.RegFunction("SetEventListener", SetEventListener);
		L.RegFunction("ClearEventListener", ClearEventListener);
		L.RegFunction("StartRecording", StartRecording);
		L.RegFunction("StopRecording", StopRecording);
		L.RegFunction("UploadRecordedFile", UploadRecordedFile);
		L.RegFunction("DownloadRecordedFile", DownloadRecordedFile);
		L.RegFunction("PlayRecordedFile", PlayRecordedFile);
		L.RegFunction("StopPlayFile", StopPlayFile);
		L.RegFunction("PauseVoice", PauseVoice);
		L.RegFunction("ResumeVoice", ResumeVoice);
		L.RegFunction("InitTeam", InitTeam);
		L.RegFunction("JoinTeamRoom", JoinTeamRoom);
		L.RegFunction("QuitTeamRoom", QuitTeamRoom);
		L.RegFunction("OpenMic", OpenMic);
		L.RegFunction("CloseMic", CloseMic);
		L.RegFunction("OpenSpeaker", OpenSpeaker);
		L.RegFunction("CloseSpeaker", CloseSpeaker);
		L.RegFunction("SetTeamEventListener", SetTeamEventListener);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("mVoiceengine", get_mVoiceengine, set_mVoiceengine);
		L.RegVar("onAction", get_onAction, set_onAction);
		L.RegVar("PauseStatus", get_PauseStatus, set_PauseStatus);
		L.RegVar("instance", get_instance, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Init(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 5);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			string arg2 = ToLua.CheckString(L, 4);
			int arg3 = (int)LuaDLL.luaL_checknumber(L, 5);
			obj.Init(arg0, arg1, arg2, arg3);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetEventListener(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 4)
			{
				GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
				System.Action<string> arg0 = (System.Action<string>)ToLua.CheckDelegate<System.Action<string>>(L, 2);
				System.Action<string,string> arg1 = (System.Action<string,string>)ToLua.CheckDelegate<System.Action<string,string>>(L, 3);
				System.Action<string> arg2 = (System.Action<string>)ToLua.CheckDelegate<System.Action<string>>(L, 4);
				obj.SetEventListener(arg0, arg1, arg2);
				return 0;
			}
			else if (count == 5)
			{
				GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
				System.Action<string> arg0 = (System.Action<string>)ToLua.CheckDelegate<System.Action<string>>(L, 2);
				System.Action<string,string> arg1 = (System.Action<string,string>)ToLua.CheckDelegate<System.Action<string,string>>(L, 3);
				System.Action<string> arg2 = (System.Action<string>)ToLua.CheckDelegate<System.Action<string>>(L, 4);
				System.Action<string> arg3 = (System.Action<string>)ToLua.CheckDelegate<System.Action<string>>(L, 5);
				obj.SetEventListener(arg0, arg1, arg2, arg3);
				return 0;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: GVoiceManager.SetEventListener");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ClearEventListener(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			obj.ClearEventListener();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartRecording(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.StartRecording(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopRecording(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			obj.StopRecording();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int UploadRecordedFile(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			obj.UploadRecordedFile(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DownloadRecordedFile(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
			obj.DownloadRecordedFile(arg0, arg1, arg2);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int PlayRecordedFile(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			obj.PlayRecordedFile(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopPlayFile(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			obj.StopPlayFile();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int PauseVoice(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			obj.PauseVoice();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ResumeVoice(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			obj.ResumeVoice();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int InitTeam(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 5)
			{
				GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.CheckString(L, 3);
				string arg2 = ToLua.CheckString(L, 4);
				int arg3 = (int)LuaDLL.luaL_checknumber(L, 5);
				int o = obj.InitTeam(arg0, arg1, arg2, arg3);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 6)
			{
				GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.CheckString(L, 3);
				string arg2 = ToLua.CheckString(L, 4);
				int arg3 = (int)LuaDLL.luaL_checknumber(L, 5);
				int arg4 = (int)LuaDLL.luaL_checknumber(L, 6);
				int o = obj.InitTeam(arg0, arg1, arg2, arg3, arg4);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: GVoiceManager.InitTeam");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int JoinTeamRoom(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			System.Action<int,string,int> arg2 = (System.Action<int,string,int>)ToLua.CheckDelegate<System.Action<int,string,int>>(L, 4);
			int o = obj.JoinTeamRoom(arg0, arg1, arg2);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int QuitTeamRoom(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			System.Action<int,string,int> arg2 = (System.Action<int,string,int>)ToLua.CheckDelegate<System.Action<int,string,int>>(L, 4);
			int o = obj.QuitTeamRoom(arg0, arg1, arg2);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OpenMic(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			int o = obj.OpenMic();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CloseMic(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			int o = obj.CloseMic();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OpenSpeaker(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			int o = obj.OpenSpeaker();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CloseSpeaker(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			int o = obj.CloseSpeaker();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetTeamEventListener(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			GVoiceManager  obj  = (GVoiceManager)ToLua.CheckObject<GVoiceManager>(L, 1);
			System.Action<int,string,int> arg0 = (System.Action<int,string,int>)ToLua.CheckDelegate<System.Action<int,string,int>>(L, 2);
			System.Action<int,string,int> arg1 = (System.Action<int,string,int>)ToLua.CheckDelegate<System.Action<int,string,int>>(L, 3);
			obj.SetTeamEventListener(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int op_Equality(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Object arg0 = (UnityEngine.Object)ToLua.ToObject(L, 1);
			UnityEngine.Object arg1 = (UnityEngine.Object)ToLua.ToObject(L, 2);
			bool o = arg0 == arg1;
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_mVoiceengine(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GVoiceManager obj = (GVoiceManager)o;
			gcloud_voice.IGCloudVoice ret = obj.mVoiceengine;
			ToLua.PushObject(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index mVoiceengine on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onAction(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GVoiceManager obj = (GVoiceManager)o;
			LuaInterface.LuaFunction ret = obj.onAction;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onAction on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_PauseStatus(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GVoiceManager obj = (GVoiceManager)o;
			bool ret = obj.PauseStatus;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index PauseStatus on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_instance(IntPtr L)
	{
		try
		{
			ToLua.Push(L, GVoiceManager.instance);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_mVoiceengine(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GVoiceManager obj = (GVoiceManager)o;
			gcloud_voice.IGCloudVoice arg0 = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 2);
			obj.mVoiceengine = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index mVoiceengine on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onAction(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GVoiceManager obj = (GVoiceManager)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onAction = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onAction on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_PauseStatus(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GVoiceManager obj = (GVoiceManager)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.PauseStatus = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index PauseStatus on a nil value");
		}
	}
}

