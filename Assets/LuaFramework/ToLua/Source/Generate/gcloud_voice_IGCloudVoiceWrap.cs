using System;
using LuaInterface;

public class gcloud_voice_IGCloudVoiceWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(gcloud_voice.IGCloudVoice), typeof(System.Object));
		L.RegFunction("SetAppInfo", SetAppInfo);
		L.RegFunction("SetServerInfo", SetServerInfo);
		L.RegFunction("Init", Init);
		L.RegFunction("SetMode", SetMode);
		L.RegFunction("Poll", Poll);
		L.RegFunction("Pause", Pause);
		L.RegFunction("Resume", Resume);
		L.RegFunction("JoinTeamRoom", JoinTeamRoom);
		L.RegFunction("JoinRangeRoom", JoinRangeRoom);
		L.RegFunction("JoinNationalRoom", JoinNationalRoom);
		L.RegFunction("ChangeRole", ChangeRole);
		L.RegFunction("JoinFMRoom", JoinFMRoom);
		L.RegFunction("QuitRoom", QuitRoom);
		L.RegFunction("OpenMic", OpenMic);
		L.RegFunction("CloseMic", CloseMic);
		L.RegFunction("OpenSpeaker", OpenSpeaker);
		L.RegFunction("CloseSpeaker", CloseSpeaker);
		L.RegFunction("EnableRoomMicrophone", EnableRoomMicrophone);
		L.RegFunction("EnableRoomSpeaker", EnableRoomSpeaker);
		L.RegFunction("EnableMultiRoom", EnableMultiRoom);
		L.RegFunction("UpdateCoordinate", UpdateCoordinate);
		L.RegFunction("ApplyMessageKey", ApplyMessageKey);
		L.RegFunction("SetMaxMessageLength", SetMaxMessageLength);
		L.RegFunction("StartRecording", StartRecording);
		L.RegFunction("StopRecording", StopRecording);
		L.RegFunction("UploadRecordedFile", UploadRecordedFile);
		L.RegFunction("DownloadRecordedFile", DownloadRecordedFile);
		L.RegFunction("PlayRecordedFile", PlayRecordedFile);
		L.RegFunction("StopPlayFile", StopPlayFile);
		L.RegFunction("SpeechToText", SpeechToText);
		L.RegFunction("ForbidMemberVoice", ForbidMemberVoice);
		L.RegFunction("EnableLog", EnableLog);
		L.RegFunction("GetMicLevel", GetMicLevel);
		L.RegFunction("IsSpeaking", IsSpeaking);
		L.RegFunction("GetSpeakerLevel", GetSpeakerLevel);
		L.RegFunction("SetSpeakerVolume", SetSpeakerVolume);
		L.RegFunction("TestMic", TestMic);
		L.RegFunction("GetFileParam", GetFileParam);
		L.RegFunction("invoke", invoke);
		L.RegFunction("GetExtensionPluginContext", GetExtensionPluginContext);
		L.RegFunction("EnableSpeakerOn", EnableSpeakerOn);
		L.RegFunction("SetMicVolume", SetMicVolume);
		L.RegFunction("SetVoiceEffects", SetVoiceEffects);
		L.RegFunction("EnableReverb", EnableReverb);
		L.RegFunction("SetReverbMode", SetReverbMode);
		L.RegFunction("GetVoiceIdentify", GetVoiceIdentify);
		L.RegFunction("SetBGMPath", SetBGMPath);
		L.RegFunction("StartBGMPlay", StartBGMPlay);
		L.RegFunction("StopBGMPlay", StopBGMPlay);
		L.RegFunction("PauseBGMPlay", PauseBGMPlay);
		L.RegFunction("ResumeBGMPlay", ResumeBGMPlay);
		L.RegFunction("SetBGMVol", SetBGMVol);
		L.RegFunction("GetBGMPlayState", GetBGMPlayState);
		L.RegFunction("EnableNativeBGMPlay", EnableNativeBGMPlay);
		L.RegFunction("SetBitRate", SetBitRate);
		L.RegFunction("GetHwState", GetHwState);
		L.RegFunction("SetDataFree", SetDataFree);
		L.RegFunction("getAudioDeviceConnectionState", getAudioDeviceConnectionState);
		L.RegFunction("EnableBluetoothSCO", EnableBluetoothSCO);
		L.RegFunction("CheckDeviceMuteState", CheckDeviceMuteState);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("OnJoinRoomComplete", get_OnJoinRoomComplete, set_OnJoinRoomComplete);
		L.RegVar("OnQuitRoomComplete", get_OnQuitRoomComplete, set_OnQuitRoomComplete);
		L.RegVar("OnMemberVoice", get_OnMemberVoice, set_OnMemberVoice);
		L.RegVar("OnApplyMessageKeyComplete", get_OnApplyMessageKeyComplete, set_OnApplyMessageKeyComplete);
		L.RegVar("OnUploadReccordFileComplete", get_OnUploadReccordFileComplete, set_OnUploadReccordFileComplete);
		L.RegVar("OnDownloadRecordFileComplete", get_OnDownloadRecordFileComplete, set_OnDownloadRecordFileComplete);
		L.RegVar("OnPlayRecordFilComplete", get_OnPlayRecordFilComplete, set_OnPlayRecordFilComplete);
		L.RegVar("OnSpeechToText", get_OnSpeechToText, set_OnSpeechToText);
		L.RegVar("OnStreamSpeechToText", get_OnStreamSpeechToText, set_OnStreamSpeechToText);
		L.RegVar("OnStatusUpdate", get_OnStatusUpdate, set_OnStatusUpdate);
		L.RegVar("OnRoleChangeComplete", get_OnRoleChangeComplete, set_OnRoleChangeComplete);
		L.RegVar("OnRoomMemberVoice", get_OnRoomMemberVoice, set_OnRoomMemberVoice);
		L.RegVar("OnEvent", get_OnEvent, set_OnEvent);
		L.RegVar("OnMuteSwitchState", get_OnMuteSwitchState, set_OnMuteSwitchState);
		L.RegFunction("MuteSwitchResultHandler", gcloud_voice_IGCloudVoice_MuteSwitchResultHandler);
		L.RegFunction("EventUpdateHandler", gcloud_voice_IGCloudVoice_EventUpdateHandler);
		L.RegFunction("RoomMemberVoiceHandler", gcloud_voice_IGCloudVoice_RoomMemberVoiceHandler);
		L.RegFunction("ChangeRoleCompleteHandler", gcloud_voice_IGCloudVoice_ChangeRoleCompleteHandler);
		L.RegFunction("StatusUpdateHandler", gcloud_voice_IGCloudVoice_StatusUpdateHandler);
		L.RegFunction("StreamSpeechToTextHandler", gcloud_voice_IGCloudVoice_StreamSpeechToTextHandler);
		L.RegFunction("SpeechToTextHandler", gcloud_voice_IGCloudVoice_SpeechToTextHandler);
		L.RegFunction("PlayRecordFilCompleteHandler", gcloud_voice_IGCloudVoice_PlayRecordFilCompleteHandler);
		L.RegFunction("DownloadRecordFileCompleteHandler", gcloud_voice_IGCloudVoice_DownloadRecordFileCompleteHandler);
		L.RegFunction("UploadReccordFileCompleteHandler", gcloud_voice_IGCloudVoice_UploadReccordFileCompleteHandler);
		L.RegFunction("ApplyMessageKeyCompleteHandler", gcloud_voice_IGCloudVoice_ApplyMessageKeyCompleteHandler);
		L.RegFunction("MemberVoiceHandler", gcloud_voice_IGCloudVoice_MemberVoiceHandler);
		L.RegFunction("QuitRoomCompleteHandler", gcloud_voice_IGCloudVoice_QuitRoomCompleteHandler);
		L.RegFunction("JoinRoomCompleteHandler", gcloud_voice_IGCloudVoice_JoinRoomCompleteHandler);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetAppInfo(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			string arg1 = ToLua.CheckString(L, 3);
			string arg2 = ToLua.CheckString(L, 4);
			int o = obj.SetAppInfo(arg0, arg1, arg2);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetServerInfo(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int o = obj.SetServerInfo(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Init(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.Init();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetMode(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			gcloud_voice.GCloudVoiceMode arg0 = (gcloud_voice.GCloudVoiceMode)ToLua.CheckObject(L, 2, typeof(gcloud_voice.GCloudVoiceMode));
			int o = obj.SetMode(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Poll(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.Poll();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Pause(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.Pause();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Resume(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.Resume();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int JoinTeamRoom(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 3)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
				int o = obj.JoinTeamRoom(arg0, arg1);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 5)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.CheckString(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				int arg3 = (int)LuaDLL.luaL_checknumber(L, 5);
				int o = obj.JoinTeamRoom(arg0, arg1, arg2, arg3);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.JoinTeamRoom");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int JoinRangeRoom(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			int o = obj.JoinRangeRoom(arg0, arg1);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int JoinNationalRoom(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 4)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				gcloud_voice.GCloudVoiceRole arg1 = (gcloud_voice.GCloudVoiceRole)ToLua.CheckObject(L, 3, typeof(gcloud_voice.GCloudVoiceRole));
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				int o = obj.JoinNationalRoom(arg0, arg1, arg2);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 6)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.CheckString(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				gcloud_voice.GCloudVoiceRole arg3 = (gcloud_voice.GCloudVoiceRole)ToLua.CheckObject(L, 5, typeof(gcloud_voice.GCloudVoiceRole));
				int arg4 = (int)LuaDLL.luaL_checknumber(L, 6);
				int o = obj.JoinNationalRoom(arg0, arg1, arg2, arg3, arg4);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.JoinNationalRoom");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ChangeRole(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 2)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				gcloud_voice.GCloudVoiceRole arg0 = (gcloud_voice.GCloudVoiceRole)ToLua.CheckObject(L, 2, typeof(gcloud_voice.GCloudVoiceRole));
				int o = obj.ChangeRole(arg0);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 3)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				gcloud_voice.GCloudVoiceRole arg0 = (gcloud_voice.GCloudVoiceRole)ToLua.CheckObject(L, 2, typeof(gcloud_voice.GCloudVoiceRole));
				string arg1 = ToLua.CheckString(L, 3);
				int o = obj.ChangeRole(arg0, arg1);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.ChangeRole");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int JoinFMRoom(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			int o = obj.JoinFMRoom(arg0, arg1);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int QuitRoom(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			int o = obj.QuitRoom(arg0, arg1);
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
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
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
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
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
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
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
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.CloseSpeaker();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnableRoomMicrophone(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			bool arg1 = LuaDLL.luaL_checkboolean(L, 3);
			int o = obj.EnableRoomMicrophone(arg0, arg1);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnableRoomSpeaker(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			bool arg1 = LuaDLL.luaL_checkboolean(L, 3);
			int o = obj.EnableRoomSpeaker(arg0, arg1);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnableMultiRoom(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			int o = obj.EnableMultiRoom(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int UpdateCoordinate(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 6);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			long arg1 = LuaDLL.tolua_checkint64(L, 3);
			long arg2 = LuaDLL.tolua_checkint64(L, 4);
			long arg3 = LuaDLL.tolua_checkint64(L, 5);
			long arg4 = LuaDLL.tolua_checkint64(L, 6);
			int o = obj.UpdateCoordinate(arg0, arg1, arg2, arg3, arg4);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ApplyMessageKey(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 2)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
				int o = obj.ApplyMessageKey(arg0);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 4)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				int o = obj.ApplyMessageKey(arg0, arg1, arg2);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.ApplyMessageKey");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetMaxMessageLength(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			int o = obj.SetMaxMessageLength(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartRecording(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 2)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				int o = obj.StartRecording(arg0);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 3)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				bool arg1 = LuaDLL.luaL_checkboolean(L, 3);
				int o = obj.StartRecording(arg0, arg1);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.StartRecording");
			}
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
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.StopRecording();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int UploadRecordedFile(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 3)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
				int o = obj.UploadRecordedFile(arg0, arg1);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 4)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
				bool arg2 = LuaDLL.luaL_checkboolean(L, 4);
				int o = obj.UploadRecordedFile(arg0, arg1, arg2);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.UploadRecordedFile");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DownloadRecordedFile(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 4)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.CheckString(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				int o = obj.DownloadRecordedFile(arg0, arg1, arg2);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 5)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.CheckString(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				bool arg3 = LuaDLL.luaL_checkboolean(L, 5);
				int o = obj.DownloadRecordedFile(arg0, arg1, arg2, arg3);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.DownloadRecordedFile");
			}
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
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int o = obj.PlayRecordedFile(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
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
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.StopPlayFile();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SpeechToText(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 2)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				int o = obj.SpeechToText(arg0);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 3)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
				int o = obj.SpeechToText(arg0, arg1);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 4 && TypeChecker.CheckTypes<string, int>(L, 3))
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.ToString(L, 3);
				int arg2 = (int)LuaDLL.lua_tonumber(L, 4);
				int o = obj.SpeechToText(arg0, arg1, arg2);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 4 && TypeChecker.CheckTypes<int, int>(L, 3))
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				int arg1 = (int)LuaDLL.lua_tonumber(L, 3);
				int arg2 = (int)LuaDLL.lua_tonumber(L, 4);
				int o = obj.SpeechToText(arg0, arg1, arg2);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 5)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.CheckString(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				int arg3 = (int)LuaDLL.luaL_checknumber(L, 5);
				int o = obj.SpeechToText(arg0, arg1, arg2, arg3);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 6)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				string arg1 = ToLua.CheckString(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				int arg3 = (int)LuaDLL.luaL_checknumber(L, 5);
				int arg4 = (int)LuaDLL.luaL_checknumber(L, 6);
				int o = obj.SpeechToText(arg0, arg1, arg2, arg3, arg4);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.SpeechToText");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ForbidMemberVoice(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 3)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
				bool arg1 = LuaDLL.luaL_checkboolean(L, 3);
				int o = obj.ForbidMemberVoice(arg0, arg1);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 4)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
				bool arg1 = LuaDLL.luaL_checkboolean(L, 3);
				string arg2 = ToLua.CheckString(L, 4);
				int o = obj.ForbidMemberVoice(arg0, arg1, arg2);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.ForbidMemberVoice");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnableLog(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			int o = obj.EnableLog(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetMicLevel(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 1)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				int o = obj.GetMicLevel();
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else if (count == 2)
			{
				gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
				bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
				int o = obj.GetMicLevel(arg0);
				LuaDLL.lua_pushinteger(L,o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: gcloud_voice.IGCloudVoice.GetMicLevel");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int IsSpeaking(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.IsSpeaking();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetSpeakerLevel(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.GetSpeakerLevel();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetSpeakerVolume(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			int o = obj.SetSpeakerVolume(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int TestMic(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.TestMic();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetFileParam(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int[] arg1 = ToLua.CheckNumberArray<int>(L, 3);
			float[] arg2 = ToLua.CheckNumberArray<float>(L, 4);
			int o = obj.GetFileParam(arg0, arg1, arg2);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int invoke(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 5);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			uint arg0 = (uint)LuaDLL.luaL_checknumber(L, 2);
			uint arg1 = (uint)LuaDLL.luaL_checknumber(L, 3);
			uint arg2 = (uint)LuaDLL.luaL_checknumber(L, 4);
			uint[] arg3 = ToLua.CheckNumberArray<uint>(L, 5);
			int o = obj.invoke(arg0, arg1, arg2, arg3);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetExtensionPluginContext(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			System.IntPtr o = obj.GetExtensionPluginContext();
			LuaDLL.lua_pushlightuserdata(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnableSpeakerOn(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			int o = obj.EnableSpeakerOn(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetMicVolume(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			int o = obj.SetMicVolume(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetVoiceEffects(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			gcloud_voice.SoundEffects arg0 = (gcloud_voice.SoundEffects)ToLua.CheckObject(L, 2, typeof(gcloud_voice.SoundEffects));
			int o = obj.SetVoiceEffects(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnableReverb(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			int o = obj.EnableReverb(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetReverbMode(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			int o = obj.SetReverbMode(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetVoiceIdentify(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.GetVoiceIdentify();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetBGMPath(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			int o = obj.SetBGMPath(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StartBGMPlay(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.StartBGMPlay();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int StopBGMPlay(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.StopBGMPlay();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int PauseBGMPlay(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.PauseBGMPlay();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ResumeBGMPlay(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.ResumeBGMPlay();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetBGMVol(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			int o = obj.SetBGMVol(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetBGMPlayState(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.GetBGMPlayState();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnableNativeBGMPlay(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			int o = obj.EnableNativeBGMPlay(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetBitRate(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			int o = obj.SetBitRate(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetHwState(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.GetHwState();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetDataFree(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			int o = obj.SetDataFree(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int getAudioDeviceConnectionState(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.getAudioDeviceConnectionState();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EnableBluetoothSCO(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.EnableBluetoothSCO(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CheckDeviceMuteState(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			gcloud_voice.IGCloudVoice  obj  = (gcloud_voice.IGCloudVoice)ToLua.CheckObject<gcloud_voice.IGCloudVoice>(L, 1);
			int o = obj.CheckDeviceMuteState();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnJoinRoomComplete(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.JoinRoomCompleteHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnQuitRoomComplete(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.QuitRoomCompleteHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnMemberVoice(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.MemberVoiceHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnApplyMessageKeyComplete(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.ApplyMessageKeyCompleteHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnUploadReccordFileComplete(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.UploadReccordFileCompleteHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnDownloadRecordFileComplete(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.DownloadRecordFileCompleteHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnPlayRecordFilComplete(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.PlayRecordFilCompleteHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnSpeechToText(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.SpeechToTextHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnStreamSpeechToText(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.StreamSpeechToTextHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnStatusUpdate(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.StatusUpdateHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnRoleChangeComplete(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.ChangeRoleCompleteHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnRoomMemberVoice(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.RoomMemberVoiceHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnEvent(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.EventUpdateHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnMuteSwitchState(IntPtr L)
	{
		ToLua.Push(L, new EventObject(typeof(gcloud_voice.IGCloudVoice.MuteSwitchResultHandler)));
		return 1;
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnJoinRoomComplete(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnJoinRoomComplete' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.JoinRoomCompleteHandler ev = (gcloud_voice.IGCloudVoice.JoinRoomCompleteHandler)arg0.func;
				obj.OnJoinRoomComplete += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.JoinRoomCompleteHandler ev = (gcloud_voice.IGCloudVoice.JoinRoomCompleteHandler)arg0.func;
				obj.OnJoinRoomComplete -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnQuitRoomComplete(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnQuitRoomComplete' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.QuitRoomCompleteHandler ev = (gcloud_voice.IGCloudVoice.QuitRoomCompleteHandler)arg0.func;
				obj.OnQuitRoomComplete += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.QuitRoomCompleteHandler ev = (gcloud_voice.IGCloudVoice.QuitRoomCompleteHandler)arg0.func;
				obj.OnQuitRoomComplete -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnMemberVoice(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnMemberVoice' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.MemberVoiceHandler ev = (gcloud_voice.IGCloudVoice.MemberVoiceHandler)arg0.func;
				obj.OnMemberVoice += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.MemberVoiceHandler ev = (gcloud_voice.IGCloudVoice.MemberVoiceHandler)arg0.func;
				obj.OnMemberVoice -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnApplyMessageKeyComplete(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnApplyMessageKeyComplete' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.ApplyMessageKeyCompleteHandler ev = (gcloud_voice.IGCloudVoice.ApplyMessageKeyCompleteHandler)arg0.func;
				obj.OnApplyMessageKeyComplete += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.ApplyMessageKeyCompleteHandler ev = (gcloud_voice.IGCloudVoice.ApplyMessageKeyCompleteHandler)arg0.func;
				obj.OnApplyMessageKeyComplete -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnUploadReccordFileComplete(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnUploadReccordFileComplete' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.UploadReccordFileCompleteHandler ev = (gcloud_voice.IGCloudVoice.UploadReccordFileCompleteHandler)arg0.func;
				obj.OnUploadReccordFileComplete += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.UploadReccordFileCompleteHandler ev = (gcloud_voice.IGCloudVoice.UploadReccordFileCompleteHandler)arg0.func;
				obj.OnUploadReccordFileComplete -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnDownloadRecordFileComplete(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnDownloadRecordFileComplete' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.DownloadRecordFileCompleteHandler ev = (gcloud_voice.IGCloudVoice.DownloadRecordFileCompleteHandler)arg0.func;
				obj.OnDownloadRecordFileComplete += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.DownloadRecordFileCompleteHandler ev = (gcloud_voice.IGCloudVoice.DownloadRecordFileCompleteHandler)arg0.func;
				obj.OnDownloadRecordFileComplete -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnPlayRecordFilComplete(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnPlayRecordFilComplete' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.PlayRecordFilCompleteHandler ev = (gcloud_voice.IGCloudVoice.PlayRecordFilCompleteHandler)arg0.func;
				obj.OnPlayRecordFilComplete += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.PlayRecordFilCompleteHandler ev = (gcloud_voice.IGCloudVoice.PlayRecordFilCompleteHandler)arg0.func;
				obj.OnPlayRecordFilComplete -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnSpeechToText(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnSpeechToText' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.SpeechToTextHandler ev = (gcloud_voice.IGCloudVoice.SpeechToTextHandler)arg0.func;
				obj.OnSpeechToText += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.SpeechToTextHandler ev = (gcloud_voice.IGCloudVoice.SpeechToTextHandler)arg0.func;
				obj.OnSpeechToText -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnStreamSpeechToText(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnStreamSpeechToText' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.StreamSpeechToTextHandler ev = (gcloud_voice.IGCloudVoice.StreamSpeechToTextHandler)arg0.func;
				obj.OnStreamSpeechToText += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.StreamSpeechToTextHandler ev = (gcloud_voice.IGCloudVoice.StreamSpeechToTextHandler)arg0.func;
				obj.OnStreamSpeechToText -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnStatusUpdate(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnStatusUpdate' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.StatusUpdateHandler ev = (gcloud_voice.IGCloudVoice.StatusUpdateHandler)arg0.func;
				obj.OnStatusUpdate += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.StatusUpdateHandler ev = (gcloud_voice.IGCloudVoice.StatusUpdateHandler)arg0.func;
				obj.OnStatusUpdate -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnRoleChangeComplete(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnRoleChangeComplete' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.ChangeRoleCompleteHandler ev = (gcloud_voice.IGCloudVoice.ChangeRoleCompleteHandler)arg0.func;
				obj.OnRoleChangeComplete += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.ChangeRoleCompleteHandler ev = (gcloud_voice.IGCloudVoice.ChangeRoleCompleteHandler)arg0.func;
				obj.OnRoleChangeComplete -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnRoomMemberVoice(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnRoomMemberVoice' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.RoomMemberVoiceHandler ev = (gcloud_voice.IGCloudVoice.RoomMemberVoiceHandler)arg0.func;
				obj.OnRoomMemberVoice += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.RoomMemberVoiceHandler ev = (gcloud_voice.IGCloudVoice.RoomMemberVoiceHandler)arg0.func;
				obj.OnRoomMemberVoice -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnEvent(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnEvent' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.EventUpdateHandler ev = (gcloud_voice.IGCloudVoice.EventUpdateHandler)arg0.func;
				obj.OnEvent += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.EventUpdateHandler ev = (gcloud_voice.IGCloudVoice.EventUpdateHandler)arg0.func;
				obj.OnEvent -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnMuteSwitchState(IntPtr L)
	{
		try
		{
			gcloud_voice.IGCloudVoice obj = (gcloud_voice.IGCloudVoice)ToLua.CheckObject(L, 1, typeof(gcloud_voice.IGCloudVoice));
			EventObject arg0 = null;
			if (LuaDLL.lua_isuserdata(L, 2) != 0)			{
				arg0 = (EventObject)ToLua.ToObject(L, 2);			}
			else
			{
				return LuaDLL.luaL_throw(L, "The event 'gcloud_voice.IGCloudVoice.OnMuteSwitchState' can only appear on the left hand side of += or -= when used outside of the type 'gcloud_voice.IGCloudVoice'");
			}

			if (arg0.op == EventOp.Add)			{
				gcloud_voice.IGCloudVoice.MuteSwitchResultHandler ev = (gcloud_voice.IGCloudVoice.MuteSwitchResultHandler)arg0.func;
				obj.OnMuteSwitchState += ev;
			}
			else if (arg0.op == EventOp.Sub)			{
				gcloud_voice.IGCloudVoice.MuteSwitchResultHandler ev = (gcloud_voice.IGCloudVoice.MuteSwitchResultHandler)arg0.func;
				obj.OnMuteSwitchState -= ev;
			}

			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_MuteSwitchResultHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.MuteSwitchResultHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.MuteSwitchResultHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_EventUpdateHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.EventUpdateHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.EventUpdateHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_RoomMemberVoiceHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.RoomMemberVoiceHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.RoomMemberVoiceHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_ChangeRoleCompleteHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.ChangeRoleCompleteHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.ChangeRoleCompleteHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_StatusUpdateHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.StatusUpdateHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.StatusUpdateHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_StreamSpeechToTextHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.StreamSpeechToTextHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.StreamSpeechToTextHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_SpeechToTextHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.SpeechToTextHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.SpeechToTextHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_PlayRecordFilCompleteHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.PlayRecordFilCompleteHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.PlayRecordFilCompleteHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_DownloadRecordFileCompleteHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.DownloadRecordFileCompleteHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.DownloadRecordFileCompleteHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_UploadReccordFileCompleteHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.UploadReccordFileCompleteHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.UploadReccordFileCompleteHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_ApplyMessageKeyCompleteHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.ApplyMessageKeyCompleteHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.ApplyMessageKeyCompleteHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_MemberVoiceHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.MemberVoiceHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.MemberVoiceHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_QuitRoomCompleteHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.QuitRoomCompleteHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.QuitRoomCompleteHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int gcloud_voice_IGCloudVoice_JoinRoomCompleteHandler(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.JoinRoomCompleteHandler>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<gcloud_voice.IGCloudVoice.JoinRoomCompleteHandler>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

