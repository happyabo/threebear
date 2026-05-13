using System;
using LuaInterface;

public class MultipleLinkButtonWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(MultipleLinkButton), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("Start", Start);
		L.RegFunction("Update", Update);
		L.RegFunction("GetUnderlinePropertys", GetUnderlinePropertys);
		L.RegFunction("GetWidth", GetWidth);
		L.RegFunction("GetTextAnchorPivot", GetTextAnchorPivot);
		L.RegFunction("CreateUnderLines", CreateUnderLines);
		L.RegFunction("OnPointerDown", OnPointerDown);
		L.RegFunction("OnPointerUp", OnPointerUp);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("ClickEvent", get_ClickEvent, set_ClickEvent);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Start(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			MultipleLinkButton  obj  = (MultipleLinkButton)ToLua.CheckObject<MultipleLinkButton>(L, 1);
			obj.Start();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Update(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			MultipleLinkButton  obj  = (MultipleLinkButton)ToLua.CheckObject<MultipleLinkButton>(L, 1);
			obj.Update();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetUnderlinePropertys(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			MultipleLinkButton  obj  = (MultipleLinkButton)ToLua.CheckObject<MultipleLinkButton>(L, 1);
			System.Collections.Generic.List<UnderlineProperty> o = obj.GetUnderlinePropertys();
			ToLua.PushSealed(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetWidth(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			MultipleLinkButton  obj  = (MultipleLinkButton)ToLua.CheckObject<MultipleLinkButton>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			System.Collections.Generic.IList<UnityEngine.UICharInfo> arg1 = (System.Collections.Generic.IList<UnityEngine.UICharInfo>)ToLua.CheckObject<System.Collections.Generic.IList<UnityEngine.UICharInfo>>(L, 3);
			float o = obj.GetWidth(arg0, arg1);
			LuaDLL.lua_pushnumber(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetTextAnchorPivot(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			MultipleLinkButton  obj  = (MultipleLinkButton)ToLua.CheckObject<MultipleLinkButton>(L, 1);
			UnityEngine.TextAnchor arg0 = (UnityEngine.TextAnchor)ToLua.CheckObject(L, 2, typeof(UnityEngine.TextAnchor));
			UnityEngine.Vector2 o = obj.GetTextAnchorPivot(arg0);
			ToLua.Push(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CreateUnderLines(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			MultipleLinkButton  obj  = (MultipleLinkButton)ToLua.CheckObject<MultipleLinkButton>(L, 1);
			System.Collections.Generic.List<UnderlineProperty> arg0 = (System.Collections.Generic.List<UnderlineProperty>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<UnderlineProperty>));
			obj.CreateUnderLines(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnPointerDown(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			MultipleLinkButton  obj  = (MultipleLinkButton)ToLua.CheckObject<MultipleLinkButton>(L, 1);
			UnityEngine.EventSystems.PointerEventData arg0 = (UnityEngine.EventSystems.PointerEventData)ToLua.CheckObject<UnityEngine.EventSystems.PointerEventData>(L, 2);
			obj.OnPointerDown(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnPointerUp(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			MultipleLinkButton  obj  = (MultipleLinkButton)ToLua.CheckObject<MultipleLinkButton>(L, 1);
			UnityEngine.EventSystems.PointerEventData arg0 = (UnityEngine.EventSystems.PointerEventData)ToLua.CheckObject<UnityEngine.EventSystems.PointerEventData>(L, 2);
			obj.OnPointerUp(arg0);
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
	static int get_ClickEvent(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			MultipleLinkButton obj = (MultipleLinkButton)o;
			System.Action ret = obj.ClickEvent;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ClickEvent on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ClickEvent(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			MultipleLinkButton obj = (MultipleLinkButton)o;
			System.Action arg0 = (System.Action)ToLua.CheckDelegate<System.Action>(L, 2);
			obj.ClickEvent = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ClickEvent on a nil value");
		}
	}
}

