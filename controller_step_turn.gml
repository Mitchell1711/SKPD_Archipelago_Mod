//create garbage blocks
if(is_at_fight_zone() and !is_sideroom()){
    if(junk_to_create > 0){
        var junk = unit_create("junk block", irandom_range(0, GRID_WIDTH - 1), 0)
        if(junk != noone){
            junk_to_create--
            junk.sprite_index = junk_sprite
        }
    }
}



with(oGrid){
    if(char_name != undefined && level_idx < 11){
        var progress_percent = progress / progress_required
        var required_progress = apitem_index / (global.server_data.ConnectionInfo.slot_data.DungeonItemAmount + 1)
        if(required_progress < 1 && progress_percent > required_progress){
            var loc_name = string_concat(dungeon_name, " Item ", apitem_index, " - ", char_name)
            var loc_id = int64(variable_struct_get(global.ap_mappings.location_name_to_id, loc_name))
            if(global.read_location(loc_id) != 1){
                var rand_location = irandom_range(0, GRID_WIDTH - 1)
                var ap_check = unit_create("ap_check", rand_location, 0)
                if(ap_check != noone){
                    apitem_index++
                }
                else{
                    var unit_to_replace = grid_get(rand_location, 0)
                    if ((unit_to_replace.is_enemy || unit_to_replace.is_heal) && !(unit_to_replace.is_grapps)){
                        unit_destroy(unit_to_replace)
                        ap_check = unit_create("ap_check", rand_location, 0)
                        apitem_index++
                    }
                }
                ap_check.location_name = loc_name
            }
            else{
                apitem_index++
            }
        }
    }
}