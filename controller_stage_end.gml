if(global.server_data.ConnectionInfo.slot_data.HatExpiration == 2) {
    for(var i = 0; i < min(array_length(active_modifiers), global.server_data.ConnectionInfo.slot_data.MaxHats); i++){
        remove_modifier(array_shift(active_modifiers[i]))
        add_modifier(active_modifiers[i])
    }
}