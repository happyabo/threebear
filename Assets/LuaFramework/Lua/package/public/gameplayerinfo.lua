GamePlayerInfo = {}
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local PlayerInfoPrePath = "publictable/module/gameplayerinfo/playerinfo.prefab"
local stringutil = require('util.string_util')

function GamePlayerInfo.loadPlayerInfoPre( setname, parent )
    local pi = {}
    local playerInfoitem = ModuleCache.ViewUtil.InitGameObject(PlayerInfoPrePath, "playerInfo", parent)
    playerInfoitem.name = setname
    playerInfoitem.transform.localPosition = Vector3.New(0, 0, 0)
    ModuleCache.ComponentUtil.SafeSetActive(playerInfoitem, true)

    pi.Avatar = GetComponentWithPath(playerInfoitem, "avatar",ComponentTypeName.Image)
    pi.Name = GetComponentWithPath(playerInfoitem, "nickname",ComponentTypeName.Text)
    pi.Ip = GetComponentWithPath(playerInfoitem, "ipText",ComponentTypeName.Text)
    pi.Gold= GetComponentWithPath(playerInfoitem, "goldText",ComponentTypeName.Text)
    pi.Location = GetComponentWithPath(playerInfoitem, "locationText",ComponentTypeName.Text)
    pi.ID = GetComponentWithPath(playerInfoitem, "id",ComponentTypeName.Text)
    
    return pi   
end

function GamePlayerInfo.InitPlayerInfo(obj)
    local pi = {}
    local playerInfoitem = obj
    playerInfoitem.name = setname
    playerInfoitem.transform.localPosition = Vector3.New(0, 0, 0)
    ModuleCache.ComponentUtil.SafeSetActive(playerInfoitem, true)

    pi.Avatar = GetComponentWithPath(playerInfoitem, "avatar",ComponentTypeName.Image)
    pi.Name = GetComponentWithPath(playerInfoitem, "nickname",ComponentTypeName.Text)
    pi.Ip = GetComponentWithPath(playerInfoitem, "ipText",ComponentTypeName.Text)
    pi.Gold= GetComponentWithPath(playerInfoitem, "goldText",ComponentTypeName.Text)
    pi.Location = GetComponentWithPath(playerInfoitem, "locationText",ComponentTypeName.Text)
    pi.ID = GetComponentWithPath(playerInfoitem, "id",ComponentTypeName.Text)
    
    return pi   
end

function GamePlayerInfo.setPlayerInfoCsharp( pi, player )
    ----详细信息面板
    pi.Name.text = player.username
    pi.Gold.text = player.pointsRemain
    pi.Ip.text = 'IP:'..player.clientip
    if not stringutil.IsNullOrEmpty(player.address) then
        pi.Location.text = player.address
    else
        pi.Location.text = '位置暂未获取...'
    end
    pi.ID.text = 'ID:'..player.uid
    HelpFun.DownLoadAndSetImage(player.useravatar, pi.Avatar) 
end

function GamePlayerInfo.setPlayerInfo( pi, player )
    ----详细信息面板
    pi.Name.text = player.un
    pi.Gold.text = player.pr
    pi.Ip.text = 'IP:'..player.cip
    if not stringutil.IsNullOrEmpty(player.addr) then
        pi.Location.text = player.addr
    else
        pi.Location.text = '位置暂未获取...'
    end
    pi.ID.text = 'ID:'..player.uid
    HelpFun.DownLoadAndSetImage(player.ua, pi.Avatar) 
end


return  GamePlayerInfo