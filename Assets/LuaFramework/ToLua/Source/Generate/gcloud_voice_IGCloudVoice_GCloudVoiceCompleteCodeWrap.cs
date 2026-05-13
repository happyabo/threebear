using System;
using LuaInterface;

public class gcloud_voice_IGCloudVoice_GCloudVoiceCompleteCodeWrap
{
	public static void Register(LuaState L)	{
		L.BeginEnum(typeof(gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode));
		L.RegVar("GV_ON_JOINROOM_SUCC", get_GV_ON_JOINROOM_SUCC, null);
		L.RegVar("GV_ON_JOINROOM_TIMEOUT", get_GV_ON_JOINROOM_TIMEOUT, null);
		L.RegVar("GV_ON_JOINROOM_SVR_ERR", get_GV_ON_JOINROOM_SVR_ERR, null);
		L.RegVar("GV_ON_JOINROOM_UNKNOWN", get_GV_ON_JOINROOM_UNKNOWN, null);
		L.RegVar("GV_ON_NET_ERR", get_GV_ON_NET_ERR, null);
		L.RegVar("GV_ON_QUITROOM_SUCC", get_GV_ON_QUITROOM_SUCC, null);
		L.RegVar("GV_ON_MESSAGE_KEY_APPLIED_SUCC", get_GV_ON_MESSAGE_KEY_APPLIED_SUCC, null);
		L.RegVar("GV_ON_MESSAGE_KEY_APPLIED_TIMEOUT", get_GV_ON_MESSAGE_KEY_APPLIED_TIMEOUT, null);
		L.RegVar("GV_ON_MESSAGE_KEY_APPLIED_SVR_ERR", get_GV_ON_MESSAGE_KEY_APPLIED_SVR_ERR, null);
		L.RegVar("GV_ON_MESSAGE_KEY_APPLIED_UNKNOWN", get_GV_ON_MESSAGE_KEY_APPLIED_UNKNOWN, null);
		L.RegVar("GV_ON_UPLOAD_RECORD_DONE", get_GV_ON_UPLOAD_RECORD_DONE, null);
		L.RegVar("GV_ON_UPLOAD_RECORD_ERROR", get_GV_ON_UPLOAD_RECORD_ERROR, null);
		L.RegVar("GV_ON_DOWNLOAD_RECORD_DONE", get_GV_ON_DOWNLOAD_RECORD_DONE, null);
		L.RegVar("GV_ON_DOWNLOAD_RECORD_ERROR", get_GV_ON_DOWNLOAD_RECORD_ERROR, null);
		L.RegVar("GV_ON_STT_SUCC", get_GV_ON_STT_SUCC, null);
		L.RegVar("GV_ON_STT_TIMEOUT", get_GV_ON_STT_TIMEOUT, null);
		L.RegVar("GV_ON_STT_APIERR", get_GV_ON_STT_APIERR, null);
		L.RegVar("GV_ON_RSTT_SUCC", get_GV_ON_RSTT_SUCC, null);
		L.RegVar("GV_ON_RSTT_TIMEOUT", get_GV_ON_RSTT_TIMEOUT, null);
		L.RegVar("GV_ON_RSTT_APIERR", get_GV_ON_RSTT_APIERR, null);
		L.RegVar("GV_ON_PLAYFILE_DONE", get_GV_ON_PLAYFILE_DONE, null);
		L.RegVar("GV_ON_ROOM_OFFLINE", get_GV_ON_ROOM_OFFLINE, null);
		L.RegVar("GV_ON_UNKNOWN", get_GV_ON_UNKNOWN, null);
		L.RegVar("GV_ON_ROLE_SUCC", get_GV_ON_ROLE_SUCC, null);
		L.RegVar("GV_ON_ROLE_TIMEOUT", get_GV_ON_ROLE_TIMEOUT, null);
		L.RegVar("GV_ON_ROLE_MAX_AHCHOR", get_GV_ON_ROLE_MAX_AHCHOR, null);
		L.RegVar("GV_ON_ROLE_NO_CHANGE", get_GV_ON_ROLE_NO_CHANGE, null);
		L.RegVar("GV_ON_ROLE_SVR_ERROR", get_GV_ON_ROLE_SVR_ERROR, null);
		L.RegVar("GV_ON_RSTT_RETRY", get_GV_ON_RSTT_RETRY, null);
		L.RegFunction("IntToEnum", IntToEnum);
		L.EndEnum();
		//dddddd
		TypeTraits<gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode>.Check = CheckType;
		StackTraits<gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode>.Push = Push;
	}

	static void Push(IntPtr L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode arg)
	{
		ToLua.Push(L, arg);	}

	static bool CheckType(IntPtr L, int pos)	{
		return TypeChecker.CheckEnumType(typeof(gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode), L, pos);
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_JOINROOM_SUCC(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_JOINROOM_SUCC);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_JOINROOM_TIMEOUT(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_JOINROOM_TIMEOUT);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_JOINROOM_SVR_ERR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_JOINROOM_SVR_ERR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_JOINROOM_UNKNOWN(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_JOINROOM_UNKNOWN);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_NET_ERR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_NET_ERR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_QUITROOM_SUCC(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_QUITROOM_SUCC);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_MESSAGE_KEY_APPLIED_SUCC(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_MESSAGE_KEY_APPLIED_SUCC);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_MESSAGE_KEY_APPLIED_TIMEOUT(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_MESSAGE_KEY_APPLIED_TIMEOUT);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_MESSAGE_KEY_APPLIED_SVR_ERR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_MESSAGE_KEY_APPLIED_SVR_ERR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_MESSAGE_KEY_APPLIED_UNKNOWN(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_MESSAGE_KEY_APPLIED_UNKNOWN);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_UPLOAD_RECORD_DONE(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_UPLOAD_RECORD_DONE);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_UPLOAD_RECORD_ERROR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_UPLOAD_RECORD_ERROR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_DOWNLOAD_RECORD_DONE(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_DOWNLOAD_RECORD_DONE);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_DOWNLOAD_RECORD_ERROR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_DOWNLOAD_RECORD_ERROR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_STT_SUCC(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_STT_SUCC);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_STT_TIMEOUT(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_STT_TIMEOUT);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_STT_APIERR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_STT_APIERR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_RSTT_SUCC(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_RSTT_SUCC);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_RSTT_TIMEOUT(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_RSTT_TIMEOUT);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_RSTT_APIERR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_RSTT_APIERR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_PLAYFILE_DONE(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_PLAYFILE_DONE);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_ROOM_OFFLINE(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_ROOM_OFFLINE);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_UNKNOWN(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_UNKNOWN);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_ROLE_SUCC(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_ROLE_SUCC);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_ROLE_TIMEOUT(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_ROLE_TIMEOUT);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_ROLE_MAX_AHCHOR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_ROLE_MAX_AHCHOR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_ROLE_NO_CHANGE(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_ROLE_NO_CHANGE);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_ROLE_SVR_ERROR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_ROLE_SVR_ERROR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_GV_ON_RSTT_RETRY(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode.GV_ON_RSTT_RETRY);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int IntToEnum(IntPtr L)	{
		int arg0 = (int)LuaDLL.lua_tonumber(L, 1);		gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode o = (gcloud_voice.IGCloudVoice.GCloudVoiceCompleteCode)arg0;
		ToLua.Push(L, o);		return 1;
	}
}

