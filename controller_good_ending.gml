var char_name = variable_struct_get(global.ap_mappings.characters, unit_get_type_string(global.ap_playerid.skill_a))
global.send_packet({
    "cmd": "LocationChecks",
    "location": "Run Complete - "+char_name
})
global.send_packet({
    "cmd": "StatusUpdate",
    "status": 30
})