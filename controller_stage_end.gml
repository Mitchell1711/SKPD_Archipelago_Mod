// with(oGrid){
//     switch specific_prefab_loaded {
//         case "boss1":
//         var boss = boss_get_for_level()
//         if (level_idx == 10) {
//             boss = "puzzle boss"
//         }
//         if(boss != undefined){
//             boss = unit_get_type_string(boss)
//             global.send_packet({
//                 "cmd": "LocationChecks",
//                 "location": string(variable_struct_get(global.ap_boss_map, boss) + " Defeated")
//             })
//         }
//         break
//         case "tinker mech":
//             global.send_packet({
//                 "cmd": "LocationChecks",
//                 "location": "Tinker Knight Defeated"
//             })
//         break
//         case "megaboss":
//             global.send_packet({
//                 "cmd": "LocationChecks",
//                 "location": "Enchantress Defeated"
//             })
//         break
//     }
// }