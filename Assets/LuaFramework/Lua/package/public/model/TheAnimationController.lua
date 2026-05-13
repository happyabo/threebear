local ModuleCache = ModuleCache
local Class = require("lib.middleclass")
local Sequence = DG.Tweening.DOTween.Sequence

TheAnimationController = Class("TheAnimationController")
local Time = Time

function TheAnimationController:initialize(mImageShowe)
	self.autoPlay=true
	self.loop=true
	self.sprites={}--要播放的图片
	self.frameTime=0.18--图片切换间隔时间
	self.mDelta=0--播放一次总计时
	self.mImageShowe=mImageShowe--动画播放的节点图片
	self.mCurFrame=1--正在播放的图片index
	self.playing=false
	self.duration=3-----播放的时间
	self.aDelta=0----总持续时间计时
	self.hideTime=1.5
	self.isNativeSize=false
end

function TheAnimationController:PlayAnimation(startIndex,sprites,isLoop,isAutoPlay,frameTime,duration,hideTime,isNativeSize) ---播放动画  startIndex:动画起始图片  sprites：要播放的图片 
	self.mImageShowe.gameObject:SetActive(true)
	self.mImageShowe.color=UnityEngine.Color(1,1,1,1)
	self.mDelta=0
	self.aDelta=0
	self.playing = true
	self.sprites=sprites
	self.duration=duration
	self.isNativeSize=isNativeSize
	self.mCurFrame=startIndex<=#self.sprites and startIndex or #self.sprites
	self.mImageShowe.sprite = self.sprites[self.mCurFrame]
	if self.isNativeSize then
		self.mImageShowe:SetNativeSize()
	end
	self.loop=isLoop
	self.autoPlay=isAutoPlay
	self.frameTime=frameTime
	self.hideTime=hideTime
	if self.autoPlay then
		self:Play(self.mCurFrame); 
	end
end


function TheAnimationController:HideAni() ---淡出动画
	DoTweenBridge.DOFade(self.mImageShowe, 0, self.hideTime):OnComplete(
		function()
			self:Stop(self.mCurFrame)
			self.mImageShowe.transform.gameObject:SetActive(false)
			self.mImageShowe.color=UnityEngine.Color(1,1,1,1)
		end
   )
end

function TheAnimationController:OnceDuration() ---播放一次动画所需时间
	return #self.sprites * self.frameTime;
end

function TheAnimationController:Play(index) ---播放动画
	self.playing = true
	self.mImageShowe.sprite = self.sprites[index]
	if self.isNativeSize then
		self.mImageShowe:SetNativeSize()
	end
end

function TheAnimationController:Stop(index) ---停止播放
	self.playing = false
	self.mImageShowe.sprite = self.sprites[index]
	if self.isNativeSize then
		self.mImageShowe:SetNativeSize()
	end
end

function TheAnimationController:Update()
	if not self.playing then
		return
	end
	self.mDelta=self.mDelta+Time.deltaTime
	self.aDelta=self.aDelta+Time.deltaTime
	if self.mDelta>self.frameTime then
		self.mDelta=0
		self.mCurFrame=self.mCurFrame+1
		self:Play(self.mCurFrame)
		if self.mCurFrame>= #self.sprites then
			self.mCurFrame=0
			if not self.loop then
				self:Stop(#self.sprites)
			end
		end
	end
	if self.loop then
		if self.aDelta>self.duration then
			self:HideAni()
		end
	else
		if self.aDelta>self:OnceDuration() then
			self:HideAni()
		end
	end
	
end

return TheAnimationController
