var packet_file = file_text_open(global.server_packets_file_path, true)

if packet_file != -1 {
    //grab packet file to check if new packets have arrived
    //there's json parse errors sometimes due to the external client still writing so just wrap it in a try
    var packet_str = file_text_read_string(packet_file)
    file_text_close(packet_file)
    try{
        var new_packets = json_parse(packet_str)
        var structnames = variable_instance_get_names(new_packets)
        for(var i = 0; i < array_length(structnames); i++){
            if(!variable_struct_exists(server_packets, structnames[i]) or 
            variable_struct_get(new_packets, structnames[i]) != variable_struct_get(server_packets, structnames[i])){
                array_push(packets_to_check, structnames[i])
            }
        }
        server_packets = new_packets
    }
    catch(_exception){}
}

repeat(array_length(packets_to_check)){
    var packet = packets_to_check[0]
    var server_data_file = file_text_open(string_concat("data\\server_", packet, ".json"), true)
    try{
        var json_str = file_text_read_string(server_data_file)
        file_text_close(server_data_file)
        variable_struct_set(global.server_data, packet, json_parse(json_str))
        
        switch packet{
            case "ReceivedItems":
                process_items(global.server_data.ReceivedItems)
                break
            case "LocationInfo":
                set_shop_item_data(global.server_data.LocationInfo)
                break
            case "PrintJSON":
                if !variable_struct_exists(global.server_data.PrintJSON, "type")
                    break
                if global.server_data.PrintJSON.type == "ItemSend" {
                    var class_color = get_class_color(global.server_data.PrintJSON.flags)
                    var player_name = global.ap_player_name(global.server_data.PrintJSON.player)
                    array_push(notif_queue, {
                        name: string_concat("[/cycle]", class_color, global.server_data.PrintJSON.item),
                        text: "To "+player_name,
                        sprite: global.get_item_sprite(global.server_data.PrintJSON.player, global.server_data.PrintJSON.item)
                    })
                }
                else if global.server_data.PrintJSON.type == "Chat" {
                    array_push(message_queue, global.server_data.PrintJSON)
                }
                break
            case "CheckedLocations":
                for(var i = 0; i < array_length(global.server_data.CheckedLocations); i++){
                    global.save_location(global.server_data.CheckedLocations[i])
                }
                break
            case "LocationSync":
                sync_locations()
                break
        }
        //remove first packet
        array_shift(packets_to_check)
    }
    catch(_exception){
        //try again if reading json fails
        break
    }
}

if (!is_title() and !game_is_paused()) and gems_to_give > 0 {
    add_gems(gems_to_give, is_hub())
    gems_to_give = 0
    sfx_play(sfxGem3)
    with(oGrid){
        with(player){
            with(vfx_play(sGem5, id)){
                vspeed = -3
            }
        }
    }
}

var grid_filled = false
with(oGrid){
    grid_filled = full
}

//handle archipelago notifications
if(array_length(notif_queue) > 0 and !is_title() and !game_is_paused() and !instance_exists(oDescriptionPopup) and instance_exists(oGrid)){
    with instance_create(x, y, oDescriptionPopup) {
        var info = array_shift(other.notif_queue)
        name = string_replace_all(info.name, "_", " ")
        text = info.text
        sprite_index = info.sprite
        player_index = 1
        timer = global.struct_get_safe(info, "timer", 175)
    }
}

//handle archipelago dialogue
if(array_length(message_queue) > 0 and !game_is_paused() and !is_title() and !grid_filled){
    //dialogue_define_start();
    //special handling for ceiling crusher which prevents units from being created
    var ceil_y = 0
    with(oGrid){
        with(ceiling_crusher){
            ceil_y = gridy + 1
        }
    }
    var unit = unit_create("ap_announcer", 0, ceil_y)
    if(unit != noone){
        with oDialogue {
            repeat(array_length(other.message_queue)){
                var message = array_shift(other.message_queue)
                var queue = ds_queue_from_id(text_queue)
                unit.name_override = message.source
                ds_queue_enqueue(queue, [unit.id, 1, string_concat(message.source, ": ", message.text), undefined, false])
                other.ap_dialogues++
                other.do_dialogue_proceed = true
            }
            dialogue_play(false);
        }
    }
}
var txt_done = false
with(oDialogue){
    txt_done = text_done
}

if(txt_done and do_dialogue_proceed and ap_dialogues > 0){
    do_dialogue_proceed = false
    call_later(4, proceed_dialogue)
}

//handle bosses
if(get_boss_check){
    var boss_unit = undefined
    if(instance_exists(oBossDeath)){
        with(oBossDeath){
            boss_unit = unit_get_type_string(boss_unit_type)
        }
    }
    if(boss_unit != undefined){
        var loc_name = variable_struct_get(global.ap_boss_map, boss_unit)
        if(loc_name != undefined){
            get_boss_check = false
            global.send_packet({
                "cmd": "LocationChecks",
                "location": string(loc_name+" Defeated")
            })
        }
    }
}

if(is_title()){
    curr_prefab = "title"
}

//on prefab load
with(oGrid){
    global.ap_playerid = player
    if other.curr_prefab != specific_prefab_loaded {
        print(specific_prefab_loaded)
        other.curr_prefab = specific_prefab_loaded
        
        switch specific_prefab_loaded {
            case "hub":
                other.get_boss_check = false
                global.update_char_data()
            case "hub2":
            case "hub3":
            case "hub4":
            case "minigame":
            case "test hub":
                other.hub_knight_timer = 2
            break
            case "unlocks":
                var loc_info = {}
                if(variable_struct_exists(global.server_data, "LocationInfo"))
                    loc_info = global.server_data.LocationInfo
                var locationscouts = []
                with(oUnit){
                    if variable_instance_exists(id, "is_shop_location") {
                        if(!variable_struct_exists(loc_info, location)){
                            array_push(locationscouts, location)
                        }
                    }
                }
                if(array_length(locationscouts) != 0){
                    global.send_packet({
                        "cmd": "LocationScouts",
                        "locations": locationscouts
                    })
                }
                other.set_shop_item_data(loc_info)
            break
            case "boss1":
            case "tinker mech":
                //HP balancing for randomized bosses
                var target_hp = (floor(level_idx / 3) * 10) + 10
                with(oUnit){
                    if is_boss {
                        //puzzle knight/enchantress don't need adjustments
                        if unit_id == "puzzle boss" or unit_id == "enchantress boss"
                            continue
                        //tinker knight hp is lower cuz 2 phases
                        if unit_id == "tinker boss"
                            target_hp -= 10
                        hp = target_hp
                    }
                }
                other.get_boss_check = true
            break
        }
    }
}

//stagger removing the knight units by a couple of frames
if(hub_knight_timer > 0){
    hub_knight_timer--
    if(hub_knight_timer == 0){
        with(oUnit){
            if(is_knight){
                var knight_id = unit_get_type_string(skill_a)
                if(skill_a != grid_master.player.skill_a){
                    global.handle_hub_char(knight_id, gridx, gridy)
                }
            }
        }
    }
}