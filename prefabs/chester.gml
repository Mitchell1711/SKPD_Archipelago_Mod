if(prefab_loading){
    prefab_name = "chester"
    prefab_music = musChester
    prefab_music_is_side = true
    return
}

prefab_do("chester")

var level_index = 0
var lvl_id = ""
var char = ""
with(oGrid){
    level_index = level_idx
    lvl_id = level_id
    char = unit_get_type_string(player.skill_a)
}

char = variable_struct_get(global.ap_mappings.characters, char)

var price = 6000 * (1 + level_index / 10)

if(level_index < 10)
    global.ap_shop_item(3, string_concat("Dungeon ", level_index, " Shop - ", char), 3, 5, price)
else if(lvl_id == "scholars sanctum")
    global.ap_shop_item(3, "Scholar Sanctum Shop - "+ char, 3, 5, price)