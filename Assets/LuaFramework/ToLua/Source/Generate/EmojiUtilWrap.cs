using System;
using LuaInterface;

public class EmojiUtilWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(EmojiUtil), typeof(System.Object));
		L.RegFunction("isEmojiCharacter", isEmojiCharacter);
		L.RegFunction("getEmojiList", getEmojiList);
		L.RegFunction("toUnicode", toUnicode);
		L.RegFunction("CopyTextValueToEmojiText", CopyTextValueToEmojiText);
		L.RegFunction("ReplaceComponentText", ReplaceComponentText);
		L.RegFunction("containsEmoji", containsEmoji);
		L.RegFunction("getLength", getLength);
		L.RegFunction("New", _CreateEmojiUtil);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("emojiTextConfigPath", get_emojiTextConfigPath, set_emojiTextConfigPath);
		L.RegVar("emojiMaterialPath", get_emojiMaterialPath, set_emojiMaterialPath);
		L.RegVar("replaceStr", get_replaceStr, set_replaceStr);
		L.RegVar("emojiMaterial", get_emojiMaterial, set_emojiMaterial);
		L.RegVar("EmojiIndex", get_EmojiIndex, null);
		L.RegVar("EmojiMaterial", get_EmojiMaterial, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateEmojiUtil(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				EmojiUtil obj = new EmojiUtil();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: EmojiUtil.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int isEmojiCharacter(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 1);
			bool o = EmojiUtil.isEmojiCharacter(arg0);
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int getEmojiList(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			string arg0 = ToLua.CheckString(L, 1);
			string arg1 = null;
			System.Collections.Generic.List<EmojiElement> o = EmojiUtil.getEmojiList(arg0, out arg1);
			ToLua.PushSealed(L, o);
			LuaDLL.lua_pushstring(L, arg1);
			return 2;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int toUnicode(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			string o = EmojiUtil.toUnicode(arg0);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CopyTextValueToEmojiText(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.UI.Text arg0 = (UnityEngine.UI.Text)ToLua.CheckObject<UnityEngine.UI.Text>(L, 1);
			EmojiText arg1 = (EmojiText)ToLua.CheckObject<EmojiText>(L, 2);
			EmojiUtil.CopyTextValueToEmojiText(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ReplaceComponentText(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.UI.Text arg0 = (UnityEngine.UI.Text)ToLua.CheckObject<UnityEngine.UI.Text>(L, 1);
			string arg1 = ToLua.CheckString(L, 2);
			EmojiText o = EmojiUtil.ReplaceComponentText(arg0, arg1);
			ToLua.Push(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int containsEmoji(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			bool o = EmojiUtil.containsEmoji(arg0);
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int getLength(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			int o = EmojiUtil.getLength(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_emojiTextConfigPath(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, EmojiUtil.emojiTextConfigPath);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_emojiMaterialPath(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, EmojiUtil.emojiMaterialPath);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_replaceStr(IntPtr L)
	{
		try
		{
			LuaDLL.lua_pushstring(L, EmojiUtil.replaceStr);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_emojiMaterial(IntPtr L)
	{
		try
		{
			ToLua.Push(L, EmojiUtil.emojiMaterial);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EmojiIndex(IntPtr L)
	{
		try
		{
			ToLua.PushSealed(L, EmojiUtil.EmojiIndex);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_EmojiMaterial(IntPtr L)
	{
		try
		{
			ToLua.Push(L, EmojiUtil.EmojiMaterial);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_emojiTextConfigPath(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			EmojiUtil.emojiTextConfigPath = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_emojiMaterialPath(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			EmojiUtil.emojiMaterialPath = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_replaceStr(IntPtr L)
	{
		try
		{
			string arg0 = ToLua.CheckString(L, 2);
			EmojiUtil.replaceStr = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_emojiMaterial(IntPtr L)
	{
		try
		{
			UnityEngine.Material arg0 = (UnityEngine.Material)ToLua.CheckObject<UnityEngine.Material>(L, 2);
			EmojiUtil.emojiMaterial = arg0;
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

