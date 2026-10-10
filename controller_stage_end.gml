//try to prevent adding modifier if youre about to enter a void stage
if (!is_hub()) {
    var prog_dungeons = global.struct_get_safe(global.unlocked_items, "prog dungeons", 0)
    var no_void_stage = (global.server_data.ConnectionInfo.slot_data.ProgressionType != 0 or (!((prog_dungeons + 1) * 3 <= level_index) and prog_dungeons < 2))
    if(global.server_data.ConnectionInfo.slot_data.HatExpiration == 2 and no_void_stage) {
        repeat(array_length(modifiers_to_remove)){
            remove_modifier(array_shift(modifiers_to_remove))
        }
        var hats = min(array_length(active_modifiers), global.server_data.ConnectionInfo.slot_data.MaxHats)
        for(var i = 0; i < hats; i++){
            var modif = array_shift(active_modifiers)
            array_push(modifiers_to_remove, modif)
            add_modifier(modif)
            create_hat_notif(modif)
        }
        save_modifiers(active_modifiers)
    }
}