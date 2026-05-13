




local class = require("lib.middleclass")
local View = require('package.public.module.table_video_player.base_table_video_player_view')
local DouDiZhuTableVideoPlayerView = class('douDiZhuTableVideoPlayerView', View)

function DouDiZhuTableVideoPlayerView:initialize(...)
    View.initialize(self, "doudizhu/module/table/doudizhu_table_video_player.prefab", "DouDiZhu_Table_Video_Player", 2)
end

return  DouDiZhuTableVideoPlayerView