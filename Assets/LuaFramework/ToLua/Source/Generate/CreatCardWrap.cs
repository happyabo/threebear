using System;
using LuaInterface;

public class CreatCardWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(CreatCard), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("CheckFanpai", CheckFanpai);
		L.RegFunction("Init", Init);
		L.RegFunction("isReachMax", isReachMax);
		L.RegFunction("FanPai", FanPai);
		L.RegFunction("Jump", Jump);
		L.RegFunction("Begin", Begin);
		L.RegFunction("InitValue", InitValue);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("t", get_t, set_t);
		L.RegVar("t2", get_t2, set_t2);
		L.RegVar("sizeX", get_sizeX, set_sizeX);
		L.RegVar("sizeY", get_sizeY, set_sizeY);
		L.RegVar("radius", get_radius, set_radius);
		L.RegVar("height", get_height, set_height);
		L.RegVar("m_Material", get_m_Material, set_m_Material);
		L.RegVar("m_MaxX", get_m_MaxX, set_m_MaxX);
		L.RegVar("m_MaxZ", get_m_MaxZ, set_m_MaxZ);
		L.RegVar("m_MouseStartMove", get_m_MouseStartMove, set_m_MouseStartMove);
		L.RegVar("m_InitMousePos", get_m_InitMousePos, set_m_InitMousePos);
		L.RegVar("m_End", get_m_End, set_m_End);
		L.RegVar("maxpos", get_maxpos, set_maxpos);
		L.RegVar("indensity", get_indensity, set_indensity);
		L.RegVar("isinit", get_isinit, set_isinit);
		L.RegVar("isautojump", get_isautojump, set_isautojump);
		L.RegVar("fanpai_fangxiang", get_fanpai_fangxiang, set_fanpai_fangxiang);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int CheckFanpai(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			CreatCard  obj  = (CreatCard)ToLua.CheckObject<CreatCard>(L, 1);
			Fanpai_Fangxiang arg0 = (Fanpai_Fangxiang)ToLua.CheckObject(L, 2, typeof(Fanpai_Fangxiang));
			bool o = obj.CheckFanpai(arg0);
			LuaDLL.lua_pushboolean(L, o);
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
			CreatCard  obj  = (CreatCard)ToLua.CheckObject<CreatCard>(L, 1);
			obj.Init();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int isReachMax(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			CreatCard  obj  = (CreatCard)ToLua.CheckObject<CreatCard>(L, 1);
			bool o = obj.isReachMax();
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int FanPai(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			CreatCard  obj  = (CreatCard)ToLua.CheckObject<CreatCard>(L, 1);
			obj.FanPai();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Jump(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			CreatCard  obj  = (CreatCard)ToLua.CheckObject<CreatCard>(L, 1);
			obj.Jump();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Begin(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 4 && TypeChecker.CheckTypes<UnityEngine.Texture2D, LuaInterface.LuaFunction, bool>(L, 2))
			{
				CreatCard  obj  = (CreatCard)ToLua.CheckObject<CreatCard>(L, 1);
				UnityEngine.Texture2D arg0 = (UnityEngine.Texture2D)ToLua.ToObject(L, 2);
				LuaFunction arg1 = ToLua.ToLuaFunction(L, 3);
				bool arg2 = LuaDLL.lua_toboolean(L, 4);
				obj.Begin(arg0, arg1, arg2);
				return 0;
			}
			else if (count == 4 && TypeChecker.CheckTypes<UnityEngine.Sprite, LuaInterface.LuaFunction, bool>(L, 2))
			{
				CreatCard  obj  = (CreatCard)ToLua.CheckObject<CreatCard>(L, 1);
				UnityEngine.Sprite arg0 = (UnityEngine.Sprite)ToLua.ToObject(L, 2);
				LuaFunction arg1 = ToLua.ToLuaFunction(L, 3);
				bool arg2 = LuaDLL.lua_toboolean(L, 4);
				obj.Begin(arg0, arg1, arg2);
				return 0;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: CreatCard.Begin");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int InitValue(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			CreatCard  obj  = (CreatCard)ToLua.CheckObject<CreatCard>(L, 1);
			obj.InitValue();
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
	static int get_t(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			UnityEngine.Texture2D ret = obj.t;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index t on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_t2(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			UnityEngine.Texture2D ret = obj.t2;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index t2 on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_sizeX(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			int ret = obj.sizeX;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index sizeX on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_sizeY(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			int ret = obj.sizeY;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index sizeY on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_radius(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float ret = obj.radius;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index radius on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_height(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float ret = obj.height;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index height on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_Material(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			UnityEngine.Material ret = obj.m_Material;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_Material on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_MaxX(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float ret = obj.m_MaxX;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_MaxX on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_MaxZ(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float ret = obj.m_MaxZ;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_MaxZ on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_MouseStartMove(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			bool ret = obj.m_MouseStartMove;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_MouseStartMove on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_InitMousePos(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			UnityEngine.Vector3 ret = obj.m_InitMousePos;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_InitMousePos on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_End(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			bool ret = obj.m_End;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_End on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_maxpos(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float ret = obj.maxpos;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index maxpos on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_indensity(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float ret = obj.indensity;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index indensity on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_isinit(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			bool ret = obj.isinit;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index isinit on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_isautojump(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			bool ret = obj.isautojump;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index isautojump on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_fanpai_fangxiang(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			int ret = obj.fanpai_fangxiang;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index fanpai_fangxiang on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_t(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			UnityEngine.Texture2D arg0 = (UnityEngine.Texture2D)ToLua.CheckObject(L, 2, typeof(UnityEngine.Texture2D));
			obj.t = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index t on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_t2(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			UnityEngine.Texture2D arg0 = (UnityEngine.Texture2D)ToLua.CheckObject(L, 2, typeof(UnityEngine.Texture2D));
			obj.t2 = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index t2 on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_sizeX(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.sizeX = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index sizeX on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_sizeY(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.sizeY = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index sizeY on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_radius(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.radius = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index radius on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_height(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.height = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index height on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_Material(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			UnityEngine.Material arg0 = (UnityEngine.Material)ToLua.CheckObject<UnityEngine.Material>(L, 2);
			obj.m_Material = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_Material on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_MaxX(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.m_MaxX = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_MaxX on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_MaxZ(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.m_MaxZ = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_MaxZ on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_MouseStartMove(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.m_MouseStartMove = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_MouseStartMove on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_InitMousePos(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			UnityEngine.Vector3 arg0 = ToLua.ToVector3(L, 2);
			obj.m_InitMousePos = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_InitMousePos on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_End(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.m_End = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_End on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_maxpos(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.maxpos = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index maxpos on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_indensity(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.indensity = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index indensity on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_isinit(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.isinit = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index isinit on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_isautojump(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.isautojump = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index isautojump on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_fanpai_fangxiang(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			CreatCard obj = (CreatCard)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.fanpai_fangxiang = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index fanpai_fangxiang on a nil value");
		}
	}
}

