if is_hub(){
    with(global.ap_playerid){
        var ypos = y - 14
        for(var i = 0; i < min(array_length(other.active_modifiers)); i++){
            var hatdata = get_hat_data(other.active_modifiers[i])
            draw_sprite_ext(hatdata.hat_sprite, 0, x, ypos, image_xscale, image_yscale, image_angle, c_white, image_alpha)
            ypos -= hatdata.hat_height
        }
    }
}