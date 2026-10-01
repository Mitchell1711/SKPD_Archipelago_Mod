if !is_hub() {
    if(global.server_data.ConnectionInfo.slot_data.HatExpiration == 2) {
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