--此代码用于刘海屏幕适配

ScreenAdaptat = {}

ScreenAdaptat.OpenTag = false  --屏幕适配开关 true为开启 false 为关闭 默认关闭

emShiftType = 
{
	Right = 1,	--向右偏移
	Left  = 2,	--向左偏移
}

--这里初始化
function ScreenAdaptat.Init()
	ScreenAdaptat.CheckOpenTag()
end

--检查开关 按需开启
function ScreenAdaptat.CheckOpenTag()
	local UnityEngine = UnityEngine
	
	--先简单判断 后面需增加设备型号判断 特定全面屏设备有刘海屏
    if UnityEngine.Screen.width * 1.0 / UnityEngine.Screen.height > 2.0 then
		ScreenAdaptat.OpenTag = true
		
		--准备摄像机参数
		local canvas = UnityEngine.GameObject.Find("GameRoot/Game/UIRoot/UIWindowParent/Canvas").transform
		local rTran = canvas:GetComponent("RectTransform")
		ScreenAdaptat.CanvasScaleX = canvas.sizeDelta.x
		ScreenAdaptat.CanvasScaleY = canvas.sizeDelta.y
	end

	local androidVersion = ModuleCache.GameSDKInterface:GetAndroidVersion()
	--安卓8.0以上不开启
	if ScreenAdaptat.OpenTag then
		if ModuleCache.GameManager.platformIsAndroid and not ModuleCache.GameManager.isEditor then
			local androidVersion = ModuleCache.GameSDKInterface:GetAndroidVersion()
			print("当前AndroidVersion = " .. tostring(androidVersion))
			if  androidVersion >= 26 then
				ScreenAdaptat.OpenTag = false
			end
		end
		
	end
end

--坐标偏移
--目前需要适配的范围 是左右刘海屏适配 游戏带有自动旋转 需要判断当前旋转 找到对应的偏移方向
--参数 tran:节点, shiftType:emShiftType类型,偏移类型 nPixel:偏移像素
function ScreenAdaptat.ShiftTran(tran, shiftType, nPixel)
	if ScreenAdaptat.OpenTag ~= true then	--防止nil漏判断
		return
	end
	--获取屏幕当前旋转的方向
	local screenRotaDirect = UnityEngine.Input.deviceOrientation

	local point = nPixel
	if screenRotaDirect == UnityEngine.DeviceOrientation.LandscapeRight then --右转的旋转 则更改偏移类型
		if shiftType == emShiftType.Right  then
			shiftType = emShiftType.Left
		elseif shiftType == emShiftType.Left  then
			shiftType = emShiftType.Right
		end
	end
	
	if shiftType == emShiftType.Right then
		ScreenAdaptat.RightShiftTran(tran, point)
	elseif shiftType == emShiftType.Left then
		ScreenAdaptat.LeftShiftTran(tran, point)
	end
end

--右偏移坐标节点适配
--参数 tran:节点   nPixel:偏移像素量
function ScreenAdaptat.RightShiftTran(tran, nPixel)
	if ScreenAdaptat.OpenTag ~= true then
		return
	end
	if tran == nil or tran.transform == nil then
		UnityLogError("ScreenAdaptat:RightShiftTran 错误的节点参数")
		return
	end

	--设置nPixed的默认参数
	if nPixel == nil then
		nPixel = 100
	end

	--基于UGUI 使用RectTransform
	local rTran = tran:GetComponent("RectTransform")
	local pos = rTran.anchoredPosition
	pos.x = pos.x + nPixel
	rTran.anchoredPosition = pos
end

--左偏移坐标节点适配
--参数 tran:节点   nPixel:偏移像素量
function ScreenAdaptat.LeftShiftTran(tran, nPixel)
	if ScreenAdaptat.OpenTag ~= true then
		return
	end
	if tran == nil or tran.transform == nil then
		UnityLogError("ScreenAdaptat:RightShiftTran 错误的节点参数")
		return
	end

	--设置nPixed的默认参数
	if nPixel == nil then
		nPixel = 100
	end
	
	--基于UGUI 使用RectTransform
	local rTran = tran:GetComponent("RectTransform")
	local pos = rTran.anchoredPosition
	pos.x = pos.x - nPixel
	rTran.anchoredPosition = pos
end

--设置锚点X轴比例
--参数 tran:节点   nPixel:偏移像素量
function ScreenAdaptat.SetTranXScale(tran, point)
	if ScreenAdaptat.OpenTag ~= true then
		return
	end
	if tran == nil or tran.transform == nil then
		UnityLogError("ScreenAdaptat:RightShiftTran 错误的节点参数")
		return
	end

	--设置nPixed的默认参数
	if point == nil then
		point = 0.94
	end

	--基于UGUI 使用RectTransform
	local rTran = tran.transform:GetComponent("RectTransform")
	rTran.anchorMax = UnityEngine.Vector2(0.5, 0.5)	--设置中心锚点
	rTran.anchorMin = UnityEngine.Vector2(0.5, 0.5)		
	rTran.sizeDelta = UnityEngine.Vector2(ScreenAdaptat.CanvasScaleX * point, ScreenAdaptat.CanvasScaleY)
end
