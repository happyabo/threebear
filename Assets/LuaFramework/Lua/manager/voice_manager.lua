local ModuleCache = ModuleCache
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
local CSmartTimer = ModuleCache.SmartTimer.instance


return function( ... )
    local VoiceManager = {}

    -- 录音中
    VoiceManager.isRecording = false

    -- 上传录音中
    VoiceManager.isUploading = false

    VoiceManager.DownloadingVoice = false

    VoiceManager.PlayingVoice = false

    VoiceManager.VoiceNum = 0

    VoiceManager.CurCardVoice = {}

    VoiceManager.GetvoiceList = {}

    VoiceManager.CurDownloadVoice = nil

    VoiceManager.PlayVoiceList = {}

    VoiceManager.CurPlayvoice = nil

    VoiceManager.presstimeid = -1 --录音的 定时器ID = 1

    VoiceManager.playerid = -1

    VoiceManager.pcode = -1

    VoiceManager.OnStartRecord = nil

    VoiceManager.OnStopRecord = nil

    VoiceManager.OnUploadingEnd = nil

    VoiceManager.OnStartPlayingVoice = nil

    VoiceManager.OnEndPlayingVoice = nil

    function VoiceManager.Init()
        ModuleCache.CardVoiceMng.UploadCallback = function(objkey)
            VoiceManager.isUploading = false
            if objkey and objkey ~= "" then
                VoiceManager.CurCardVoice.fileid = objkey
                CardMessageManager.CardVoice_Request(VoiceManager.CurCardVoice)
            end
        end

        ModuleCache.CardVoiceMng.DownloadCallback = function(path)
            if path and path ~= "" then
                VoiceManager.CurDownloadVoice.filepath = path
                table.insert(VoiceManager.PlayVoiceList, VoiceManager.CurDownloadVoice)
            end
            VoiceManager.DownloadingVoice = false
        end

        CardMessageManager.CardVoice = function(data)
            VoiceManager.CardVoice_Cast(data)
        end

        ModuleCache.JMsgManager["OnPlayVoiceStoped"] = function(data)
            VoiceManager.PlayingVoice = false
            VoiceManager.VoiceStop(data)
        end

    end

    function VoiceManager.ReSet()
        ModuleCache.CardVoiceMng.UploadCallback = nil
        ModuleCache.CardVoiceMng.DownloadCallback = nil
        CardMessageManager.CardVoice = nil
        ModuleCache.JMsgManager["OnPlayVoiceStoped"] = nil
        VoiceManager.GetvoiceList = {}
        VoiceManager.CurDownloadVoice = nil
        VoiceManager.PlayVoiceList = {}
        VoiceManager.CurPlayvoice = nil

        VoiceManager.OnStartRecord = nil

        VoiceManager.OnStopRecord = nil

        VoiceManager.OnUploadingEnd = nil

        VoiceManager.OnStartPlayingVoice = nil

        VoiceManager.OnEndPlayingVoice = nil

        VoiceManager.isRecording = false

        VoiceManager.isUploading = false

        VoiceManager.DownloadingVoice = false

        VoiceManager.PlayingVoice = false

        VoiceManager.KillTimer()

        VoiceManager.presstimeid = -1 --录音的 定时器ID = 1

        VoiceManager.playerid = -1

        VoiceManager.pcode = -1

    end

    function VoiceManager.StartRecord(_playerid, _pcode)

        VoiceManager.playerid = _playerid
        VoiceManager.pcode = _pcode

        print("CardMessageManager.voicesetting="..tostring(CardMessageManager.voicesetting))
        if CardMessageManager.voicesetting ~= nil and CardMessageManager.voicesetting == 1 then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~该牌桌禁止语音聊天~")
            return
        end

        if ModuleCache.GameManager.isEditor then
            return
        end

        if VoiceManager.isRecording then
            return
        end


        if VoiceManager.isUploading then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("录音上传中请稍后再试")
        else
            ModuleCache.SoundManager.pause_music()
            ModuleCache.SoundManager.close_sound_volume()

            VoiceManager.KillTimer() 
            
            -- 安卓平台
            if ModuleCache.GameManager.platformIsAndroid then
                VoiceManager.isRecording = GameSDKInterface:StartRecord(UnityEngine.Application.persistentDataPath .. "/voice.3gp")
            else -- iPhone平台
                VoiceManager.isRecording = GameSDKInterface:StartRecord(UnityEngine.Application.persistentDataPath .. "/voice.mp3")
            end

            if VoiceManager.isRecording then
                VoiceManager.presstimeid = CSmartTimer:Subscribe(10, false, 1):OnComplete(function(t)
                    --10s后自动关闭录音 kill也会进来
                    VoiceManager.StopRecord(false)
                end).id

                if VoiceManager.OnStartRecord then
                    VoiceManager.OnStartRecord()
                end
            end

        end

    end

    function VoiceManager.KillTimer()
        if VoiceManager.presstimeid >= 0 then
            pcall(CSmartTimer.Kill, CSmartTimer, VoiceManager.presstimeid)
        end
    end

    function VoiceManager.StopRecord(is_on_press_up)

        if CardMessageManager.voicesetting ~= nil and CardMessageManager.voicesetting == 1 then
            return
        end

        if ModuleCache.GameManager.isEditor then
            return 
        end
        
        VoiceManager.KillTimer()
        VoiceManager.presstimeid = -1

        local isRecording_tmp = VoiceManager.isRecording

        if VoiceManager.isRecording then
            --不是抬起事件结束的 就加提示
            if not is_on_press_up then
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("录音时间超过10秒自动发送")
            end

            local size = tonumber(GameSDKInterface:StopRecord())
            if size < 100 then
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("录音时间过短")
                size = 0
            end
            VoiceManager.isRecording = false
            if size > 0 then

                VoiceManager.isUploading = true
                VoiceManager.VoiceNum = VoiceManager.VoiceNum + 1
                VoiceManager.CurCardVoice = {}
                VoiceManager.CurCardVoice.pcode = VoiceManager.pcode
                VoiceManager.CurCardVoice.fileid = ""
                VoiceManager.CurCardVoice.filepath = ""
                VoiceManager.CurCardVoice.duration = size

                ModuleCache.CardVoiceMng:UploadVoice(string.format("%s_%s", VoiceManager.playerid, VoiceManager.VoiceNum))
            end
            ModuleCache.SoundManager.unpause_music()
            ModuleCache.SoundManager.set_sound_volume(ModuleCache.SoundManager.get_sound_volume())

        end

        if VoiceManager.OnStopRecord then
            VoiceManager.OnStopRecord(isRecording_tmp)
        end
    end

    function VoiceManager.CardVoice_Cast(data)
        if ModuleCache.GameManager.isEditor then
            return
        end
        table.insert(VoiceManager.GetvoiceList, data)
    end

    function VoiceManager.on_update()
        if #VoiceManager.GetvoiceList > 0 then
            VoiceManager.Downloadvoice()
        end

        if #VoiceManager.PlayVoiceList > 0 then
            VoiceManager.Playvoice()
        end
    end

    function VoiceManager.Downloadvoice()
        if not VoiceManager.DownloadingVoice then
            if #VoiceManager.GetvoiceList > 0 then
                local item = VoiceManager.GetvoiceList[1]
                VoiceManager.CurDownloadVoice = item
                table.remove(VoiceManager.GetvoiceList, 1)
                VoiceManager.DownloadingVoice = true
                ModuleCache.CardVoiceMng:DownloadVoice(item.fileid)
            end
        end
    end

    function VoiceManager.Playvoice()
        if not VoiceManager.PlayingVoice then
            if #VoiceManager.PlayVoiceList > 0 then
                local item = VoiceManager.PlayVoiceList[1]
                table.remove(VoiceManager.PlayVoiceList, 1)
                ModuleCache.SoundManager.close_sound_volume()
                ModuleCache.SoundManager.pause_music()
                GameSDKInterface:StartPlay(item.filepath, item.duration)
                VoiceManager.CurPlayvoice = item
                VoiceManager.PlayingVoice = true
                if VoiceManager.OnStartPlayingVoice then
                    VoiceManager.OnStartPlayingVoice(item)
                end
            end
        end
    end

    function VoiceManager.VoiceStop()
        ModuleCache.SoundManager.unpause_music()
        ModuleCache.SoundManager.set_sound_volume(ModuleCache.SoundManager.get_sound_volume())
        if VoiceManager.CurPlayvoice == nil then
            return
        end

        if VoiceManager.OnEndPlayingVoice then
            VoiceManager.OnEndPlayingVoice(VoiceManager.CurPlayvoice)
        end
        VoiceManager.CurPlayvoice = nil
    end

    return VoiceManager

end
