local AppData = AppData

AppData.allPackageConfig = {
    ['public'] = {
        package_name = 'public',
        table_module_name = 'table',
        is_skynet_framework = false,
        short_game_name = '',
        game_name = '',
        get_full_game_name = function(t)
            return AppData.App_Name .. t.short_game_name
        end
    },
    ['doudizhu'] = {
        package_name = 'doudizhu',
        table_module_name = 'doudizhu_table',
        is_skynet_framework = true,
        short_game_name = '_DOUDIZHU_DOUDIZHU',
        game_name = 'DOUDIZHU',
        get_full_game_name = function(t) return AppData.App_Name .. t.short_game_name end
    },
    ['runfast'] = {
        package_name = 'runfast',
        table_module_name = 'tablerunfast',
        is_skynet_framework = true,
        short_game_name = '_RUNFAST_RUNFAST',
        game_name = 'RUNFAST',
        get_full_game_name = function(t) return AppData.App_Name .. t.short_game_name end
	},
}