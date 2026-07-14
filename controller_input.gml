if is_hub(){
    if(instance_exists(global.ap_playerid)){
        var char = variable_struct_get(global.char_data, global.ap_playerid.skill_a)
        if(char != undefined and global.struct_get_safe(char, "refract", false)
        and input_check_pressed("item") and skill_swap_input_buffer <= 0){
            skill_swap_input_buffer = 50
            with(global.ap_playerid){
                var info = unit_info(unit_type)
                if(unit_type == skill_a){
                    other.skill_swap_target_index = 6
                    player_transform(id, skill_b)
                }
                else if(unit_type == skill_b){
                    other.skill_swap_target_index = 0
                    player_transform(id, skill_a)
                }
                sfx_play(sfxIntroBrandish)
                unit_animate(info.sprite_emote)
            }
        }
        if(skill_swap_input_buffer > 0)
            skill_swap_input_buffer--
    }
}