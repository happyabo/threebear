using System;
using LuaInterface;

public class UnderlinePropertyWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(UnderlineProperty), typeof(System.Object));
		L.RegFunction("New", _CreateUnderlineProperty);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("_color", get__color, set__color);
		L.RegVar("_position", get__position, set__position);
		L.RegVar("_width", get__width, set__width);
		L.RegVar("_height", get__height, set__height);
		L.RegVar("_privot", get__privot, set__privot);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateUnderlineProperty(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				UnderlineProperty obj = new UnderlineProperty();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: UnderlineProperty.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get__color(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			UnityEngine.Color ret = obj._color;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _color on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get__position(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			UnityEngine.Vector3 ret = obj._position;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _position on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get__width(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			float ret = obj._width;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _width on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get__height(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			float ret = obj._height;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _height on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get__privot(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			UnityEngine.Vector2 ret = obj._privot;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _privot on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set__color(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			UnityEngine.Color arg0 = ToLua.ToColor(L, 2);
			obj._color = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _color on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set__position(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			UnityEngine.Vector3 arg0 = ToLua.ToVector3(L, 2);
			obj._position = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _position on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set__width(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj._width = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _width on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set__height(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj._height = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _height on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set__privot(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UnderlineProperty obj = (UnderlineProperty)o;
			UnityEngine.Vector2 arg0 = ToLua.ToVector2(L, 2);
			obj._privot = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index _privot on a nil value");
		}
	}
}

