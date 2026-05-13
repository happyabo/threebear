using System;
using LuaInterface;

public class ShufflingCardWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(ShufflingCard), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("OnBeginDragCard", OnBeginDragCard);
		L.RegFunction("OnDragCard", OnDragCard);
		L.RegFunction("OnDragCardEnd", OnDragCardEnd);
		L.RegFunction("InitShufflingCard", InitShufflingCard);
		L.RegFunction("InitShufflingSingleCard", InitShufflingSingleCard);
		L.RegFunction("EndShufflingCard", EndShufflingCard);
		L.RegFunction("ClosePanel", ClosePanel);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("SFCards", get_SFCards, set_SFCards);
		L.RegVar("parentBeginPos", get_parentBeginPos, set_parentBeginPos);
		L.RegVar("parentTargetPos", get_parentTargetPos, set_parentTargetPos);
		L.RegVar("m_callback", get_m_callback, set_m_callback);
		L.RegVar("IsFinish", get_IsFinish, set_IsFinish);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnBeginDragCard(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			ShufflingCard  obj  = (ShufflingCard)ToLua.CheckObject<ShufflingCard>(L, 1);
			UnityEngine.GameObject arg0 = (UnityEngine.GameObject)ToLua.CheckObject(L, 2, typeof(UnityEngine.GameObject));
			UnityEngine.EventSystems.PointerEventData arg1 = (UnityEngine.EventSystems.PointerEventData)ToLua.CheckObject<UnityEngine.EventSystems.PointerEventData>(L, 3);
			obj.OnBeginDragCard(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnDragCard(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			ShufflingCard  obj  = (ShufflingCard)ToLua.CheckObject<ShufflingCard>(L, 1);
			UnityEngine.GameObject arg0 = (UnityEngine.GameObject)ToLua.CheckObject(L, 2, typeof(UnityEngine.GameObject));
			UnityEngine.EventSystems.PointerEventData arg1 = (UnityEngine.EventSystems.PointerEventData)ToLua.CheckObject<UnityEngine.EventSystems.PointerEventData>(L, 3);
			obj.OnDragCard(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnDragCardEnd(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			ShufflingCard  obj  = (ShufflingCard)ToLua.CheckObject<ShufflingCard>(L, 1);
			UnityEngine.GameObject arg0 = (UnityEngine.GameObject)ToLua.CheckObject(L, 2, typeof(UnityEngine.GameObject));
			UnityEngine.EventSystems.PointerEventData arg1 = (UnityEngine.EventSystems.PointerEventData)ToLua.CheckObject<UnityEngine.EventSystems.PointerEventData>(L, 3);
			obj.OnDragCardEnd(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int InitShufflingCard(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 2)
			{
				ShufflingCard  obj  = (ShufflingCard)ToLua.CheckObject<ShufflingCard>(L, 1);
				System.Collections.Generic.List<string> arg0 = (System.Collections.Generic.List<string>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<string>));
				obj.InitShufflingCard(arg0);
				return 0;
			}
			else if (count == 3)
			{
				ShufflingCard  obj  = (ShufflingCard)ToLua.CheckObject<ShufflingCard>(L, 1);
				System.Collections.Generic.List<string> arg0 = (System.Collections.Generic.List<string>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<string>));
				UnityEngine.Events.UnityAction arg1 = (UnityEngine.Events.UnityAction)ToLua.CheckDelegate<UnityEngine.Events.UnityAction>(L, 3);
				obj.InitShufflingCard(arg0, arg1);
				return 0;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: ShufflingCard.InitShufflingCard");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int InitShufflingSingleCard(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			ShufflingCard  obj  = (ShufflingCard)ToLua.CheckObject<ShufflingCard>(L, 1);
			string arg0 = ToLua.CheckString(L, 2);
			UnityEngine.Events.UnityAction arg1 = (UnityEngine.Events.UnityAction)ToLua.CheckDelegate<UnityEngine.Events.UnityAction>(L, 3);
			obj.InitShufflingSingleCard(arg0, arg1);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EndShufflingCard(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			ShufflingCard  obj  = (ShufflingCard)ToLua.CheckObject<ShufflingCard>(L, 1);
			obj.EndShufflingCard();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int ClosePanel(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			ShufflingCard  obj  = (ShufflingCard)ToLua.CheckObject<ShufflingCard>(L, 1);
			obj.ClosePanel();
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
	static int get_SFCards(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			System.Collections.Generic.List<UnityEngine.RectTransform> ret = obj.SFCards;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index SFCards on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_parentBeginPos(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			UnityEngine.Vector2 ret = obj.parentBeginPos;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index parentBeginPos on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_parentTargetPos(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			UnityEngine.Vector2 ret = obj.parentTargetPos;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index parentTargetPos on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_callback(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			UnityEngine.Events.UnityAction ret = obj.m_callback;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_callback on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_IsFinish(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			bool ret = obj.IsFinish;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index IsFinish on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_SFCards(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			System.Collections.Generic.List<UnityEngine.RectTransform> arg0 = (System.Collections.Generic.List<UnityEngine.RectTransform>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<UnityEngine.RectTransform>));
			obj.SFCards = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index SFCards on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_parentBeginPos(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			UnityEngine.Vector2 arg0 = ToLua.ToVector2(L, 2);
			obj.parentBeginPos = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index parentBeginPos on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_parentTargetPos(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			UnityEngine.Vector2 arg0 = ToLua.ToVector2(L, 2);
			obj.parentTargetPos = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index parentTargetPos on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_callback(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			UnityEngine.Events.UnityAction arg0 = (UnityEngine.Events.UnityAction)ToLua.CheckDelegate<UnityEngine.Events.UnityAction>(L, 2);
			obj.m_callback = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_callback on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_IsFinish(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ShufflingCard obj = (ShufflingCard)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.IsFinish = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index IsFinish on a nil value");
		}
	}
}

