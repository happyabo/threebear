local ModuleCache = ModuleCache

local Class = require("lib.middleclass")


AvatarTimeController = Class("AvatarTimeController")
local Time = Time



function AvatarTimeController:initialize(objroot, timeInterval, maskImage, particle,
	tvText, autoExit, width,height, currTime)
    self.objroot = objroot
    self.timeInterval = timeInterval
    self.maskImage = maskImage
    self.particle = particle
    self.tvText = tvText
    self.width = width
    self.height = height
    self.currTime = currTime
	self.atan = math.atan(width/height)*180/math.pi
	self.autoExit=autoExit

end



function AvatarTimeController:startAnim()  end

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
	end
	local timenum=self.timeInterval-self.currTime
	timenum=math.ceil(timenum)
	if timenum<10 then
		self.tvText.text="0"..timenum
	else 
		self.tvText.text=""..timenum
	end
	local f=self.currTime/self.timeInterval
	if self.maskImage.fillClockwise then
		self.maskImage.fillAmount=f
	else
		self.maskImage.fillAmount=1-f	
	end
	
	local angle=360*f
	if angle>0 and angle<=45 then

		angle=angle*self.atan/45

		local degree = angle * math.pi / 180
		local x = math.tan (degree) * self.height
		self.particle.anchoredPosition = Vector2.New(0 - x, 0 - self.height)
	elseif angle > 45 and angle <= 90	then
		angle = (90 - angle)*(90-self.atan)/45
		local degree = angle * math.pi / 180
		local x = math.tan (degree) *self.width;
		self.particle.anchoredPosition = Vector2.New (0 - self.width, 0 - x)
	elseif angle > 90 and angle <= 135	then
		angle = (angle - 90)*(90-self.atan)/45
		local degree = angle * math.pi / 180
		local x = math.tan (degree) * self.width;
		self.particle.anchoredPosition = Vector2.New (0 - self.width, x)
	elseif angle > 135 and angle <= 180 then
		angle = (180 - angle)*self.atan/45
		local degree = angle * math.pi / 180;
		local x = math.tan (degree) *self.height;
		self.particle.anchoredPosition = Vector2.New (0 - x, self.height)
	elseif (angle > 180 and angle <= 225) then
		angle = (angle - 180)*self.atan/45
		local degree = angle * math.pi / 180;
		local x = math.tan (degree) * self.height;
		self.particle.anchoredPosition = Vector2.New (x, self.height)
	elseif angle > 225 and angle <= 270 then
		angle = (270 - angle)*(90-self.atan)/45
		local degree = angle * math.pi / 180;
		local x = math.tan (degree) * self.width;
		self.particle.anchoredPosition = Vector2.New (self.width, 0 + x)
	elseif angle > 270 and angle <= 315 then
		angle = (angle - 270)*(90-self.atan)/45
		local degree = angle * math.pi / 180;
		local x = math.tan (degree) * self.width;
		self.particle.anchoredPosition = Vector2.New (self.width, 0 - x)
	else
		angle = (360 - angle)*self.atan/45
		local degree = angle * math.pi / 180;
		local x = math.tan (degree) * self.height
		self.particle.anchoredPosition = Vector2.New (x, 0 - self.height)
	end




end

return AvatarTimeController
