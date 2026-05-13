using System;
using LuaInterface;

public class gcloud_voice_GCloudVoiceEventWrap
{
	public static void Register(LuaState L)	{
		L.BeginEnum(typeof(gcloud_voice.GCloudVoiceEvent));
		L.RegVar("EVENT_NO_DEVICE_CONNECTED", get_EVENT_NO_DEVICE_CONNECTED, null);
		L.RegVar("EVENT_HEADSET_DISCONNECTED", get_EVENT_HEADSET_DISCONNECTED, null);
		L.RegVar("EVENT_HEADSET_CONNECTED", get_EVENT_HEADSET_CONNECTED, null);
		L.RegVar("EVENT_BLUETOOTH_HEADSET_DISCONNECTED", get_EVENT_BLUETOOTH_HEADSET_DISCONNECTED, null);
		L.RegVar("EVENT_BLUETOOTH_HEADSET_CONNECTED", get_EVENT_BLUETOOTH_HEADSET_CONNECTED, null);
		L.RegVar("EVENT_MIC_STATE_OPEN_SUCC", get_EVENT_MIC_STATE_OPEN_SUCC, null);
		L.RegVar("EVENT_MIC_STATE_OPEN_ERR", get_EVENT_MIC_STATE_OPEN_ERR, null);
		L.RegVar("EVENT_MIC_STATE_NO_OPEN", get_EVENT_MIC_STATE_NO_OPEN, null);
		L.RegVar("EVENT_MIC_STATE_OCCUPANCY", get_EVENT_MIC_STATE_OCCUPANCY, null);
		L.RegVar("EVENT_SPEAKER_STATE_OPEN_SUCC", get_EVENT_SPEAKER_STATE_OPEN_SUCC, null);
		L.RegVar("EVENT_SPEAKER_STATE_OPEN_ERR", get_EVENT_SPEAKER_STATE_OPEN_ERR, null);
		L.RegVar("EVENT_SPEAKER_STATE_NO_OPEN", get_EVENT_SPEAKER_STATE_NO_OPEN, null);
		L.RegVar("EVENT_AUDIO_INTERRUPT_BEGIN", get_EVENT_AUDIO_INTERRUPT_BEGIN, null);
		L.RegVar("EVENT_AUDIO_INTERRUPT_END", get_EVENT_AUDIO_INTERRUPT_END, null);
		L.RegFunction("IntToEnum", IntToEnum);
		L.EndEnum();
		//dddddd
		TypeTraits<gcloud_voice.GCloudVoiceEvent>.Check = CheckType;
		StackTraits<gcloud_voice.GCloudVoiceEvent>.Push = Push;
	}

	static void Push(IntPtr L, gcloud_voice.GCloudVoiceEvent arg)
	{
		ToLua.Push(L, arg);	}

	static bool CheckType(IntPtr L, int pos)	{
		return TypeChecker.CheckEnumType(typeof(gcloud_voice.GCloudVoiceEvent), L, pos);
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_NO_DEVICE_CONNECTED(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_NO_DEVICE_CONNECTED);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_HEADSET_DISCONNECTED(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_HEADSET_DISCONNECTED);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_HEADSET_CONNECTED(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_HEADSET_CONNECTED);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_BLUETOOTH_HEADSET_DISCONNECTED(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_BLUETOOTH_HEADSET_DISCONNECTED);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_BLUETOOTH_HEADSET_CONNECTED(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_BLUETOOTH_HEADSET_CONNECTED);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_MIC_STATE_OPEN_SUCC(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_MIC_STATE_OPEN_SUCC);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_MIC_STATE_OPEN_ERR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_MIC_STATE_OPEN_ERR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_MIC_STATE_NO_OPEN(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_MIC_STATE_NO_OPEN);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_MIC_STATE_OCCUPANCY(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_MIC_STATE_OCCUPANCY);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_SPEAKER_STATE_OPEN_SUCC(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_SPEAKER_STATE_OPEN_SUCC);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_SPEAKER_STATE_OPEN_ERR(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_SPEAKER_STATE_OPEN_ERR);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_SPEAKER_STATE_NO_OPEN(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_SPEAKER_STATE_NO_OPEN);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_AUDIO_INTERRUPT_BEGIN(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_AUDIO_INTERRUPT_BEGIN);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EVENT_AUDIO_INTERRUPT_END(IntPtr L)
	{
		ToLua.Push(L, gcloud_voice.GCloudVoiceEvent.EVENT_AUDIO_INTERRUPT_END);
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int IntToEnum(IntPtr L)	{
		int arg0 = (int)LuaDLL.lua_tonumber(L, 1);		gcloud_voice.GCloudVoiceEvent o = (gcloud_voice.GCloudVoiceEvent)arg0;
		ToLua.Push(L, o);		return 1;
	}
}

