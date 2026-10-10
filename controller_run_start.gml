var add_mod = function(){
    repeat(array_length(modifiers_to_remove)){
        remove_modifier(array_shift(modifiers_to_remove))
    }
    var hats = min(array_length(active_modifiers), global.server_data.ConnectionInfo.slot_data.MaxHats)
    for(var i = 0; i < hats; i++){
        if(global.server_data.ConnectionInfo.slot_data.HatExpiration == 0){
            add_modifier(active_modifiers[i])
            create_hat_notif(active_modifiers[i])
        }
        else if(global.server_data.ConnectionInfo.slot_data.HatExpiration == 1){
            var modif = array_shift(active_modifiers)
            add_modifier(modif)
            create_hat_notif(modif)
        }
        else if(global.server_data.ConnectionInfo.slot_data.HatExpiration == 2) {
            var modif = array_shift(active_modifiers)
            array_push(modifiers_to_remove, modif)
            add_modifier(modif)
            create_hat_notif(modif)
        }
    }
    save_modifiers(active_modifiers)
}

var create_void_stages = function(){
    if(global.server_data.ConnectionInfo.slot_data.ProgressionType == 0){
        var dungeons_to_set = 6
        dungeons_to_set -=  global.struct_get_safe(global.unlocked_items, "prog dungeons", 0) * 3
        var curr_dungeon = 8
        repeat(dungeons_to_set){
            level_set(curr_dungeon, "void")
            curr_dungeon--
        }
    }
}

var add_starting_relics = function(){
    var shuffled_relics = global.array_shuffle(global.ap_relics)
    repeat(min(array_length(shuffled_relics), global.struct_get_safe(global.unlocked_items, "relic slots", 0))){
        give_relic(array_pop(shuffled_relics), 1, false)
    }
}

global.ap_shrine_index = 0

call_later(0.1, add_mod)

call_later(0.1, create_void_stages)

call_later(0.1, add_starting_relics)