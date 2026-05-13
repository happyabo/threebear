using System;
using LuaInterface;

public class Tastybits_EmojiAssist_TextWithEmojiSupportWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(Tastybits.EmojiAssist.TextWithEmojiSupport), typeof(UnityEngine.UI.Text));
		L.RegFunction("CountNumberOfEmojiAvail", CountNumberOfEmojiAvail);
		L.RegFunction("GetCharCnt", GetCharCnt);
		L.RegFunction("GetCharCntVis", GetCharCntVis);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("InputIsAppending", get_InputIsAppending, set_InputIsAppending);
		L.RegVar("_verbose", get__verbose, set__verbose);
		L.RegVar("ImageScale", get_ImageScale, set_ImageScale);
		L.RegVar("shortCodesEnabled", get_shortCodesEnabled, set_shortCodesEnabled);
		L.RegVar("TextEmojified", get_TextEmojified, null);
		L.RegVar("TextUnemojified", get_TextUnemojified, null);
		L.RegVar("TextWithEmojisAsReplacementChars", get_TextWithEmojisAsReplacementChars, null);
		L.RegVar("TextAsStringWithOutEmojisInIT", get_TextAsStringWithOutEmojisInIT, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CountNumberOfEmojiAvail(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			Tastybits.EmojiAssist.TextWithEmojiSupport  obj  = (Tastybits.EmojiAssist.TextWithEmojiSupport)ToLua.CheckObject<Tastybits.EmojiAssist.TextWithEmojiSupport>(L, 1);
			int arg0;
			int o = obj.CountNumberOfEmojiAvail(out arg0);
			LuaDLL.lua_pushinteger(L,o);
			LuaDLL.lua_pushinteger(L,arg0);
			return 2;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetCharCnt(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			Tastybits.EmojiAssist.TextWithEmojiSupport  obj  = (Tastybits.EmojiAssist.TextWithEmojiSupport)ToLua.CheckObject<Tastybits.EmojiAssist.TextWithEmojiSupport>(L, 1);
			int o = obj.GetCharCnt();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetCharCntVis(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			Tastybits.EmojiAssist.TextWithEmojiSupport  obj  = (Tastybits.EmojiAssist.TextWithEmojiSupport)ToLua.CheckObject<Tastybits.EmojiAssist.TextWithEmojiSupport>(L, 1);
			int o = obj.GetCharCntVis();
			LuaDLL.lua_pushinteger(L,o);
			return 1;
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
	static int get_InputIsAppending(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Tastybits.EmojiAssist.TextWithEmojiSupport.InputIsAppending);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get__verbose(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushboolean(L, Tastybits.EmojiAssist.TextWithEmojiSupport._verbose);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ImageScale(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			Tastybits.EmojiAssist.TextWithEmojiSupport obj = (Tastybits.EmojiAssist.TextWithEmojiSupport)o;
			float ret = obj.ImageScale;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ImageScale on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_shortCodesEnabled(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			Tastybits.EmojiAssist.TextWithEmojiSupport obj = (Tastybits.EmojiAssist.TextWithEmojiSupport)o;
			bool ret = obj.shortCodesEnabled;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index shortCodesEnabled on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TextEmojified(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			Tastybits.EmojiAssist.TextWithEmojiSupport obj = (Tastybits.EmojiAssist.TextWithEmojiSupport)o;
			string ret = obj.TextEmojified;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index TextEmojified on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TextUnemojified(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			Tastybits.EmojiAssist.TextWithEmojiSupport obj = (Tastybits.EmojiAssist.TextWithEmojiSupport)o;
			string ret = obj.TextUnemojified;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index TextUnemojified on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TextWithEmojisAsReplacementChars(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			Tastybits.EmojiAssist.TextWithEmojiSupport obj = (Tastybits.EmojiAssist.TextWithEmojiSupport)o;
			string ret = obj.TextWithEmojisAsReplacementChars;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index TextWithEmojisAsReplacementChars on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_TextAsStringWithOutEmojisInIT(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			Tastybits.EmojiAssist.TextWithEmojiSupport obj = (Tastybits.EmojiAssist.TextWithEmojiSupport)o;
			string ret = obj.TextAsStringWithOutEmojisInIT;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index TextAsStringWithOutEmojisInIT on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_InputIsAppending(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Tastybits.EmojiAssist.TextWithEmojiSupport.InputIsAppending = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set__verbose(IntPtr L)
	{
		try
		{
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			Tastybits.EmojiAssist.TextWithEmojiSupport._verbose = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ImageScale(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			Tastybits.EmojiAssist.TextWithEmojiSupport obj = (Tastybits.EmojiAssist.TextWithEmojiSupport)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.ImageScale = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ImageScale on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_shortCodesEnabled(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			Tastybits.EmojiAssist.TextWithEmojiSupport obj = (Tastybits.EmojiAssist.TextWithEmojiSupport)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.shortCodesEnabled = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index shortCodesEnabled on a nil value");
		}
	}
}

