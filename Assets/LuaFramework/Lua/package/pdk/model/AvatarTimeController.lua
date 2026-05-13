local ModuleCache = ModuleCache

local Class = require("lib.middleclass")


AvatarTimeController = Class("AvatarTimeController")
local Time = Time
local Font =  ModuleCache.ViewUtil.GetFontFromAssetBundle("public/module/public/font/naozhong_2/naozhong_2.fontsettings", "naozhong_2")


function AvatarTimeController:initialize(objroot, timeInterval, maskImage, particle,
	tvText, autoExit, width,clockAni, isSelf)
    self.objroot = objroot
    self.timeInterval = timeInterval
    self.maskImage = maskImage
    self.particle = particle
	self.tvText = tvText
	self.autoExit= autoExit
    self.width = width
    self.height = width
    self.currTime = 0
	self.atan = 45
	self.clockAni=clockAni
	self.isSelf=isSelf
end



function AvatarTimeController:startAnim(time)  
	self.timeInterval=time
	self.currTime = 0 
	self.havePlayClockKs=false
	self.lastUpdateBeatTime=0
end

function AvatarTimeController:stopAnim() self.currTime = 0 end

function AvatarTimeController:Update()

	if(not self.objroot.activeSelf) then
		return
	end
    self.currTime = self.currTime + Time.deltaTime;
    if self.currTime > self.timeInterval then
        if self.autoExit then
            ModuleCache.ComponentUtil.SafeSetActive(self.objroot, false)
        end
        self.currTime = self.currTime - self.timeInterval
		self.maskImage.fillClockwise = not self.maskImage.fillClockwise
		self.tvText.text="0"
	end
	local timenum=self.timeInterval-self.currTime
	timenum=math.ceil(timenum)
	-- if timenum<10 then
	-- 	self.tvText.text="0"..timenum
	-- else 
	-- 	self.tvText.text=""..timenum
	-- end
	self.tvText.text=""..timenum
	if timenum<=5 then
        if not self.havePlayClockKs then
			self.havePlayClockKs=true
			self.tvText.font= Font
            self.clockAni:Play('clock_kuaisu',0,0)
		end
	end
	self.lastUpdateBeatTime = self.lastUpdateBeatTime + Time.deltaTime
    if self.lastUpdateBeatTime >= 1 then
        self.lastUpdateBeatTime = 0
        if self.isSelf then
			if timenum > 5 then
				ModuleCache.SoundManager.play_sound('pdk', 'pdk/sound/countdownf.bytes', 'countdownf')
			else
				ModuleCache.SoundManager.play_sound('pdk', 'pdk/sound/countdowns.bytes', 'countdowns')
			end
		end
    end
	-- local f=self.currTime/self.timeInterval
	-- if self.maskImage.fillClockwise then
	-- 	self.maskImage.fillAmount=f
	-- else
	-- 	self.maskImage.fillAmount=1-f	
	-- end
	-- local angle=360*f
	-- if angle>0 and angle<=self.atan then
	-- 	local degree = angle * math.pi / 180
	-- 	local x = math.tan (degree) * self.width
	-- 	self.particle.anchoredPosition = Vector2.New(0 - x, 0 - self.height)
	-- elseif angle > self.atan and angle <= 90	then
	-- 	angle = 90 - angle
	-- 	local degree = angle * math.pi / 180;
	-- 	local x = math.tan (degree) *self.height;
	-- 	self.particle.anchoredPosition = Vector2.New (0 - self.width, 0 - x)
	-- elseif angle > 90 and angle <= 90 + self.atan	then
	-- 	angle = angle - 90;
	-- 	local degree = angle * math.pi / 180;
	-- 	local x = math.tan (degree) * self.width;
	-- 	self.particle.anchoredPosition = Vector2.New (0 - self.width, x)
	-- elseif angle > 90 + self.atan and angle <= 180 then
	-- 	angle = 180 - angle;
	-- 	local degree = angle * math.pi / 180;
	-- 	local x = math.tan (degree) *self.height;
	-- 	self.particle.anchoredPosition = Vector2.New (0 - x, self.height)
	-- elseif (angle > 180 and angle <= 180 + self.atan) then
	-- 	angle = angle - 180;
	-- 	local degree = angle * math.pi / 180;
	-- 	local x = math.tan (degree) * self.width;
	-- 	self.particle.anchoredPosition = Vector2.New (x, self.height)
	-- elseif angle > 180 + self.atan and angle <= 270 then
	-- 	angle = 270 - angle;
	-- 	local degree = angle * math.pi / 180;
	-- 	local x = math.tan (degree) * self.height;
	-- 	self.particle.anchoredPosition = Vector2.New (self.width, 0 + x)
	-- elseif angle > 270 and angle <= 270 + self.atan then
	-- 	angle = angle - 270;
	-- 	local degree = angle * math.pi / 180;
	-- 	local x = math.tan (degree) * self.width;
	-- 	self.particle.anchoredPosition = Vector2.New (self.width, 0 - x)
	-- else
	-- 	angle = 360 - angle;
	-- 	local degree = angle * math.pi / 180;
	-- 	local x = math.tan (degree) * self.height
	-- 	self.particle.anchoredPosition = Vector2.New (x, 0 - self.height)
	-- end
end

return AvatarTimeController
