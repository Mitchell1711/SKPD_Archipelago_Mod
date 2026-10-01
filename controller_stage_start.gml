with(global.ap_modcontroller){
    repeat(array_length(hat_notif_queue)){
        array_push(notif_queue, array_shift(hat_notif_queue))
    }
}

var prog_dungeons = global.struct_get_safe(global.unlocked_items, "prog dungeons", 0)
if(level_id == "void" or (global.server_data.ConnectionInfo.slot_data.ProgressionType == 0 
and (prog_dungeons + 1) * 3 < level_idx and prog_dungeons < 2)){
    relic_remove_all()
    trigger_grid_death(object_index)
}
if(level_id == "scholars sanctum"){
    repeat(global.struct_get_safe(global.unlocked_items, "key fragments", 0)){
        give_key_fragment()
    }
}