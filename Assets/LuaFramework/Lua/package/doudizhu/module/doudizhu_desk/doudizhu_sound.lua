
local DouDiZhu_Static_Data = require('package.doudizhu.model.doudizhu_static_data')
local DouDiZhuSound = {}

local packageName = 'doudizhu'
local malePath = 'doudizhu/sound/man/'
local femalePath = 'doudizhu/sound/woman/'
local effectPath = 'doudizhu/sound/effect/'
local musicPath = 'doudizhu/sound/music/'

local do_not_use_sound = true

--播放牌型音效
function DouDiZhuSound:PlayPokerTypeSound(man, PaiXing, pais)
	local path = femalePath
	if man == true then
		path = malePath
	end
	local soundName = ""
	if(PaiXing == DouDiZhu_Static_Data.PaiXing.DanZhang)then
		soundName = "single_" .. pais[1].num
	elseif PaiXing == DouDiZhu_Static_Data.PaiXing.DuiZi then	
		soundName = "dui" .. pais[1].num
	elseif PaiXing == DouDiZhu_Static_Data.PaiXing.LianDui then	
		soundName = "liandui"
	elseif PaiXing == DouDiZhu_Static_Data.PaiXing.ShuiZi	then
		soundName = "shunzi"
	elseif PaiXing == DouDiZhu_Static_Data.PaiXing.ShangZhang then	
		if #pais == 3 then		--3张
			soundName = "tuple" .. pais[1].num
		elseif #pais == 4 then			--3带1
			soundName = "sandaiyi"
		elseif #pais == 5 then		--3带2
			soundName = "sandaiyidui"
		end
	elseif PaiXing == DouDiZhu_Static_Data.PaiXing.FeiJi2 or
		   PaiXing == DouDiZhu_Static_Data.PaiXing.FeiJi3 or 
		   PaiXing == DouDiZhu_Static_Data.PaiXing.FeiJi4 or 
		   PaiXing == DouDiZhu_Static_Data.PaiXing.FeiJi5 or 
		   PaiXing == DouDiZhu_Static_Data.PaiXing.FeiJi6 then		--飞机
		 soundName = "feiji"
	elseif PaiXing == DouDiZhu_Static_Data.PaiXing.ZhaDan or
		   PaiXing == DouDiZhu_Static_Data.PaiXing.ChongZha or
		   PaiXing == DouDiZhu_Static_Data.PaiXing.LianZha then		
		 soundName = "zhadan"
		 if #pais == 2 then
			soundName = "wangzha"
		 end
	elseif PaiXing == DouDiZhu_Static_Data.PaiXing.ZhaDan then		--4带2 
		local soundName = "sidaier"
		if #pais > 6 then		--4带4
			soundName = 'sidailiangdui'
		end
	end

	if soundName ~= "" then
		self:PlaySound(path .. soundName, soundName)
	end

end

--播放牌型特效音
function DouDiZhuSound:playPokerTypeEffectSound(pattern)
	local type = pattern.type
	local disp_type = pattern.disp_type
	if(type == cardCommon.type_unknown)then

	elseif(type == cardCommon.shunzi)then	--顺子
		self:playShunZiEffectSound()
		return
	elseif(type == cardCommon.liandui)then		--三连对
		self:playCommonEffectSound()
		return
	elseif(type == cardCommon.feiji)then		--飞机
		self:playFeiJiEffectSound()
		return
	elseif(type == cardCommon.zhadan)then		
		self:playZhaDanEffectSound()
		return
	elseif(type == cardCommon.huojian)then		
		self:playHuoJianEffectSound()
		return
	else
		self:playPiaEffectSound()
	end
end

--播放‘pia’
function DouDiZhuSound:playPiaEffectSound()
	local soundName = 'special_give'
	self:PlaySound(effectPath .. soundName, soundName)
end

--播放过牌音效
function DouDiZhuSound:PlayPassSound(male)
	local path = femalePath .. 'action/'
	if(male)then
		path = malePath .. 'action/'
	end
	local list = {'buyao1', 'buyao2', 'buyao3', 'buyao4'}
	local soundName = list[math.random( 1,#list)]
	self:PlaySound(path .. soundName, soundName)
end

function DouDiZhuSound:PlayDaNiSound(male)
	local path = femalePath .. 'action/'
	if(male)then
		path = malePath .. 'action/'
	end
	local list = {'dani1', 'dani2', 'dani3'}
	local soundName = list[math.random( 1,#list)]
	self:PlaySound(path .. soundName, soundName)
end

function DouDiZhuSound:playFaPaiSound()
	local soundName = 'fapai'
	self:PlaySound(effectPath .. soundName, soundName)
end


--播放警告音效
function DouDiZhuSound:PlayWarningSound(male, single)
	local path = femalePath .. 'action/'
	if(male)then
		path = malePath .. 'action/'
	end
	local soundName = 'baojing1'
	if(single == false)then
		soundName = 'baojing2'
	end
	self:PlaySound(path .. soundName, soundName)
end

--播放明牌音效
function DouDiZhuSound:playMingPaiSound(male)
	local path = femalePath .. 'action/'
	if(male)then
		path = malePath .. 'action/'
	end
	local soundName = 'share'
	self:PlaySound(path .. soundName, soundName)
end

--播放抢地主音效
function DouDiZhuSound:playGrabLordSound(male, score)
	local path = femalePath .. 'action/'
	if(male)then
		path = malePath .. 'action/'
	end
	local soundName = 'score_order_'
	if(score == 0)then
		soundName = 'score_no_order'
	else
		soundName = soundName .. score
	end
	self:PlaySound(path .. soundName, soundName)
end

--播放定地主特效音
function DouDiZhuSound:playSetLordEffectSound()
	local soundName = 'querendizhu'
	self:PlaySound(effectPath .. soundName, soundName)
end

--时间快到的提示音
function DouDiZhuSound:playRemind()
	local soundName = 'remind'
	self:PlaySound(effectPath .. soundName, soundName)
end

--播放飞机特效音
function DouDiZhuSound:playFeiJiEffectSound()
	local soundName = 'feiji'
	self:PlaySound(effectPath .. soundName, soundName)
end

--播放顺子特效音
function DouDiZhuSound:playShunZiEffectSound()
	self:playCommonEffectSound()
end

--播放炸弹特效音
function DouDiZhuSound:playZhaDanEffectSound()
	local soundName = 'bomb'
	self:PlaySound(effectPath .. soundName, soundName)
end

--播放火箭特效音
function DouDiZhuSound:playHuoJianEffectSound()
	local soundName = 'bomb_new'
	self:PlaySound(effectPath .. soundName, soundName)
end

function DouDiZhuSound:playCommonEffectSound()
	local soundName = 'common'
	self:PlaySound(effectPath .. soundName, soundName)
end

function DouDiZhuSound:PlayGameLoseSound()
	local soundName = 'gamelose'
	self:PlaySound(effectPath .. soundName, soundName)
end

function DouDiZhuSound:PlayGameWinSound()
	local soundName = 'gamewin'
	self:PlaySound(effectPath .. soundName, soundName)
end

function DouDiZhuSound:playMathWinSound()
	local soundName = 'gamewin'
	self:PlaySound(effectPath .. soundName, soundName)
end

function DouDiZhuSound:PlaySound(fullpath, soundName)
	print(fullpath, soundName)
	ModuleCache.SoundManager.play_sound(packageName, fullpath .. ".bytes", soundName)
end

function DouDiZhuSound:PlayMusic(fullpath, soundName)
	ModuleCache.SoundManager.play_music(packageName, fullpath .. ".bytes", soundName, true)
end

--播放背景音乐
function DouDiZhuSound:PlayBgm()
	local list = {'bg1', 'bg2', 'bg3'}
	local soundName = list[math.random( 1,#list)]
	self:PlayMusic(musicPath .. soundName, soundName)
end

return DouDiZhuSound
