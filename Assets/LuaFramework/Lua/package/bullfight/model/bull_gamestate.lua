local stringutil = require('util.string_util')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local ViewUtil = ModuleCache.ViewUtil
local DOTween = DG.Tweening.DOTween
local gameutil = require('util.game_util')
local GetComponent = ModuleCache.ComponentManager.GetComponent
local class = require("lib.middleclass")
local bull_gamestate = class("bull_gamestate")

function bull_gamestate:initialize(_obj)
  self.gameObject = _obj
  self.myroomInfo=nil
  self:local_init()
end

function bull_gamestate:local_init( )
    self.GO_Win = GetComponentWithPath(self.gameObject, "qznn_win_eff_Prefab2", ComponentTypeName.Transform).gameObject
    self.GO_Lose = GetComponentWithPath(self.gameObject, "qznn_lose_eff_Prefab2", ComponentTypeName.Transform).gameObject
    self.GO_Start = GetComponentWithPath(self.gameObject, "QZNNStart_Prefab2", ComponentTypeName.Transform).gameObject
    self.startAni = GetComponentWithPath(self.gameObject, "startContent/startAni", 'UnityEngine.Animator')     
end

function bull_gamestate:OnCountDown( eventData )
  local douniuModule = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
  local cdtype = eventData.cdtype
  local desc = eventData.CdDesc
  if cdtype == 0 then
      --self.GO_Wait:SetActive(false)
  elseif cdtype == 5 then
      --self.GO_Wait:SetActive(true)
  elseif cdtype == 6 then
        self.GO_Win.gameObject:SetActive(false)
        self.GO_Lose.gameObject:SetActive(false)
        local module = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
        module.view.txtMixScore.text = ""

        local menu = douniuModule.douniu_gamecontroller.MenuObject
        --通比牛牛用特殊音效
        local kaishisound = 'kaishiyouxi'
        if menu.mRoomInfo.bankertype == menu.BankerType.NoBanker then
          kaishisound = 'game_start'
        end
        --ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/'..kaishisound..'.bytes', kaishisound)
  end
end

function bull_gamestate:OnShowAnime( _type )
  local seq
  if _type == 1 then
    seq = DOTween.Sequence()
    seq:InsertCallback(0, 
      function( ... )
        self.GO_Win.gameObject:SetActive(true)
      end
    )
    seq:InsertCallback(2, 
      function( ... )
        self.GO_Win.gameObject:SetActive(false)
      end
    )
    ModuleCache.SoundManager.play_sound(
          'douniu', 
          'douniu/sound/other/game_win.bytes', 
          'game_win'
        )
  elseif _type == 2 then
    seq = DOTween.Sequence()
    seq:InsertCallback(0, 
      function( ... )
        self.GO_Lose.gameObject:SetActive(true)
      end
    )
    seq:InsertCallback(2, 
      function( ... )
        self.GO_Lose.gameObject:SetActive(false)
      end
    )
    ModuleCache.SoundManager.play_sound(
          'douniu', 
          'douniu/sound/other/game_over.bytes', 
          'game_over'
        )
  end
end

return bull_gamestate