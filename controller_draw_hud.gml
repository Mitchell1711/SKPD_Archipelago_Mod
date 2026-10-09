// if is_hub(){
//     var last_bumped = noone
//     with(global.ap_playerid)
//         last_bumped = last_hit_unit_type
//     with(oUnit){
//         if(unit_type == last_bumped){
//             var bumped_unit_info = variable_struct_get(global.char_data, skill_a)
//             if(bumped_unit_info != undefined){
//                 var data = variable_struct_get(bumped_unit_info, "shophints")
//                 var xoffset = x - 20
//                 var yoffset = y + 20
//                 if(yoffset > 270)
//                     yoffset -= 60
//                 var xdraw = xoffset
//                 var ydraw = yoffset
//                 for(var j = 0; j < array_length(data); j++){
//                     draw_sprite(global.loc_indicator, 0, xdraw, ydraw)
//                     if(data[j] != 0)
//                         draw_sprite(global.loc_indicator, data[j], xdraw, ydraw)
//                     xdraw += sprite_get_width(global.loc_indicator)
//                     if(j == 4){
//                         ydraw += sprite_get_height(global.loc_indicator)
//                         xdraw = xoffset
//                     }
//                 }
//             }
//         }
//     }
//     if(instance_exists(global.ap_playerid)){
//         var char = variable_struct_get(global.char_data, global.ap_playerid.skill_a)
//         if(char != undefined and global.struct_get_safe(char, "refract", false)){
//             if(skill_swap_index < skill_swap_target_index)
//                 skill_swap_index += skill_swap_anim_speed
//             if(skill_swap_index > skill_swap_target_index)
//                 skill_swap_index -= skill_swap_anim_speed
//             draw_sprite(skill_swap, skill_swap_index, 130, 190)
//             draw_key(135, 195, "item")
//         }
//     }
// }