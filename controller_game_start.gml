global.struct_get_safe = function(struct, key, def){
    if(variable_struct_exists(struct, key)){
        return variable_struct_get(struct, key)
    }
    return def
}

global.ap_player_name = function(slot){
	var slot_info = global.struct_get_safe(global.server_data.ConnectionInfo.slot_info, slot, 0)
    return global.struct_get_safe(slot_info, "name", "Unknown")
}

global.ap_game_name = function(slot){
	var slot_info = global.struct_get_safe(global.server_data.ConnectionInfo.slot_info, slot, 0)
    return global.struct_get_safe(slot_info, "game", "Unknown")
}

global.array_shuffle = function(input_array) {
    var array = []
    array_copy(array, 0, input_array, 0, array_length(input_array))
	var len = array_length(array), last = 0, i = 0;
	while(len) {
		i = irandom(--len);
		last = array[len];
		array[len] = array[i];
		array[i] = last;
	}
	return array;
}

add_game_sprite = function(game) {
	return sprite_add(game, "sprites/item_icons/"+game+".png", 1, true, false, 20, 20, noone)
}

apsession = savedata_read("ap_session", 0)
if(apsession == 0)
    print("WARNING! Couldn't find the current Archipelago session!")

item_index = savedata_read("item_index", 0)
session_item_index = 0
curr_prefab = ""
hub_knight_timer = 0
packet_timer = 0
curr_boss = undefined
global.ap_shrine_index = 0
message_queue = []
notif_queue = []
hat_notif_queue = []
packets_to_check = []
active_modifiers = json_parse(base64_decode(savedata_read("active_modifiers", "W10=")))
modifiers_to_remove = []
global.ap_playerid = noone
global.ap_modcontroller = object_index
level_index = 0
do_dialogue_proceed = false
ap_dialogues = 0

save_modifiers = function() {
	savedata_save("active_modifiers", base64_encode(json_stringify(active_modifiers)))
}

skill_swap_index = 0
skill_swap_target_index = 0
skill_swap_anim_speed = 0.4
skill_swap_input_buffer = 0

global.client_data_file_path = "data\\client_data.json"
global.server_data_file_path = "data\\server_data.json"
global.client_packets_file_path = "data\\client_packets.json"
global.server_packets_file_path = "data\\server_packets.json"

server_packets = {}
global.client_packets = {}
global.server_data = {}
global.client_data = {}
variable_struct_set(global.client_data, "ap_session", apsession)

//load info from this connection
var connectioninfo = file_text_open("data\\server_ConnectionInfo.json", true)
if(connectioninfo != -1){
	variable_struct_set(global.server_data, "ConnectionInfo", json_parse(file_text_read_string(connectioninfo)))
	file_text_close(connectioninfo)
}
else {
	print("WARNING! Couldn't find ConnectionInfo file, please check if the Archipelago client is running.")
}

var client_data_file = file_text_open(global.client_data_file_path, false)
file_text_write_string(client_data_file, json_stringify(global.client_data))
file_text_close(client_data_file)

var packet_file = file_text_open(global.client_packets_file_path, false)
file_text_write_string(packet_file, json_stringify(global.client_packets))
file_text_close(packet_file)

junk_to_create = 0
junk_sprite = sGarbageSkull
gems_to_give = 0
global.char_data = {}

//sprite skill_swap
sprite_add("spr_apitem_relic", "sprites/spr_apitem_relic.png", 2, true, false, 16, 32, noone)
sprite_add("spr_loc_indicator", "sprites/spr_loc_indicator.png", 3)
sprite_add("spr_shopFloor_5items", "sprites/spr_shopFloor_5items.png", 1, false, false, 32, 32, noone)
global.loc_indicator = sprite_get("spr_loc_indicator")

var skpd_mappings_file = file_text_open("skpd_mappings.json", true)
global.ap_mappings = json_parse(file_text_read_string(skpd_mappings_file))
file_text_close(skpd_mappings_file)

//create buffer to store checked locations
var buff_string = savedata_read("checked_locations", undefined)
var buff_size = ceil(array_length(variable_struct_get_names(global.ap_mappings.location_name_to_id)) / 8)
global.checked_locations = buffer_create(buff_size, buffer_fast, 1)
buffer_seek(global.checked_locations, buffer_seek_start, 0)
//fill buffer with empty data if not yet saved to savefile
if buff_string == undefined {
    repeat(buffer_get_size(global.checked_locations)){
        buffer_write(global.checked_locations, buffer_u8, 0)
    }
}
//otherwise copy data over
else {
    var save_buffer = buffer_base64_decode(buff_string)
    buffer_seek(save_buffer, buffer_seek_start, 0)
    repeat(buffer_get_size(global.checked_locations)){
        var loc_data = buffer_read(save_buffer, buffer_u8)
        buffer_write(global.checked_locations, buffer_u8, loc_data)
    }
}

global.save_location = function(location){
	//the smallest size you can write to a buffer is an 8 bit integer
	//so we do some extra bit shifting on each integer before saving them to the buffer
	var buffer_loc = location - 100
	
	var buffer_offset = floor(buffer_loc / 8)
	var bitshift = buffer_loc % 8
	var buffer_val = buffer_peek(global.checked_locations, buffer_offset, buffer_u8)
	
	buffer_val = buffer_val | (00000001 << bitshift)
	
    buffer_seek(global.checked_locations, buffer_seek_start, buffer_offset)
    buffer_write(global.checked_locations, buffer_u8, buffer_val)
    var buff_string = buffer_base64_encode(global.checked_locations, 0, buffer_get_size(global.checked_locations))
    savedata_save("checked_locations", buff_string)
}

global.read_location = function(location){
	var buffer_loc = location - 100
	
	var buffer_offset = floor(buffer_loc / 8)
	var bitshift = buffer_loc % 8
	var buffer_val = buffer_peek(global.checked_locations, buffer_offset, buffer_u8)
	
    return (buffer_val & (00000001 << bitshift)) != 0
}

get_boss_check = false
global.ap_boss_map = {
    "king boss" : "King Knight",
    "specter boss": "Specter Knight",
    "plague boss": "Plague Knight",
    "treasure boss": "Treasure Knight",
    "tinker mech": "Tinker Knight",
    "mole boss": "Mole Knight",
    "scrap boss": "Scrap Knight",
    "propeller boss": "Propeller Knight",
    "polar boss": "Polar Knight",
    "prism boss": "Prism Knight",
    "puzzle boss": "Puzzle Knight",
    "enchantress boss": "Enchantress",
    "black knight boss": "Black Knight",
    "shovel knight boss": "Shovel Knight",
    "chester boss": "Chester",
    "mr hat boss": "Mr. Hat"
}

global.ap_color_map = {
    "progression": "[#AF99EF]",
    "useful": "[#6D8BE8]",
    "filler": "[#00EEEE]",
    "trap": "[#FA8072]",
    "player": "[#FAFAD2]"
}

get_class_color = function(flag){
    if(flag & 0b001 != 0)
        return global.ap_color_map.progression
    else if(flag & 0b010 != 0)
        return global.ap_color_map.useful
    else if(flag & 0b100 != 0)
        return global.ap_color_map.trap
    else
        return global.ap_color_map.filler
}

global.ap_item_id_range = {
    "relic": [127, 169],
    "character": [104, 124],
    "refract_character": [350, 366],
    "item": [302, 319],
    "hat": [182, 271]
}

global.game_sprites = {
	"mario": add_game_sprite("Mario"),
	
	//every zelda uses a different game name :D:D:D:D
	"zelda": add_game_sprite("Zelda"),
	"links awakening": sprite_get("Zelda"),
	"link to the past": sprite_get("Zelda"),
	"link between worlds": sprite_get("Zelda"),
	"ocarina of time": sprite_get("Zelda"),
	"majora's mask": sprite_get("Zelda"),
	"the wind waker": sprite_get("Zelda"),
	"twilight princess": sprite_get("Zelda"),
	"skyward sword": sprite_get("Zelda"),
	"minish cap": sprite_get("Zelda"),
	"spirit tracks": sprite_get("Zelda"),
	
	"celeste": add_game_sprite("Celeste"),
	"hollow knight": add_game_sprite("Hollow Knight"),
	"sonic": add_game_sprite("Sonic"),
	"pokemon": add_game_sprite("Pokemon"),
	"pokémon": sprite_get("Pokemon"),
	"mega man": add_game_sprite("Mega Man"),
	"megaman": sprite_get("Mega Man"),
	"hat in time": sBlessChronosGlass,
	"blasphemous": add_game_sprite("Blasphemous"),
	"paint": sBlessPuzzlePalette,
	"metroid": add_game_sprite("Metroid"),
	"minecraft": add_game_sprite("Minecraft"),
	"pizza tower": add_game_sprite("Pizza Tower"),
	"mina the hollower": add_game_sprite("Mina the Hollower"),
	"animal well": add_game_sprite("ANIMAL WELL"),
	"bomberman": sBlessBombSeedBag,
	"yoshi's island": add_game_sprite("Yoshi's Island")
}

global.game_sprite_names = variable_struct_get_names(global.game_sprites)

global.name_to_sprite = {
	"Key Fragment": sMasterKeyShard,
	"1000 Gems": sGem3,
	"2500 Gems": sGem4,
	"5000 Gems": sGem5,
	"Garbage": sGarbageSkull
	// "Progressive Dungeon": sprite_add("prog_dungeon", "sprites/spr_prog_dungeon.png", 1, true, false, 20, 20, noone),
	// "Shop Restock": sprite_add("shop_restock", "sprites/spr_shop_restock.png", 1, true, false, 20, 20, noone),
	// "Starting Relic Slot": sprite_add("relic_slot", "sprites/spr_relic_slot.png", 1, true, false, 20, 20, noone)
}

var item_ids = variable_struct_get_names(global.ap_mappings.item_id_to_name)
var item_id = 0
var item_sprite = sprite_get("spr_apitem_relic")

for(var i = 0; i < array_length(item_ids); i++){
	item_id = item_ids[i]
	var item = variable_struct_get(global.ap_mappings.item_id_to_name, item_id)
	
	//characters
	if((item_id >= global.ap_item_id_range.character[0] and item_id <= global.ap_item_id_range.character[1])
    or item_id >= global.ap_item_id_range.refract_character[0] and item_id <= global.ap_item_id_range.refract_character[1]){
		//the beefto exception o_o
		if(item.name == "Beefto"){
		    item_sprite = spr_beefto_tiny
		}
		else{
		    //get the unit name of the normal skill and replace spaces with underscores
		    var unit_name = unit_get_type_string(unit_info(item.internal_name).skill_a)
		    unit_name = string_replace_all(unit_name, " ", "_")
		    //cool exceptions bc the formatting is not consistent raaahhhhh
		    if(unit_name == "mona")
		        unit_name = "mona_knight"
		    else if(unit_name == "guard_knight")
		        unit_name = "guard"
		    else if(unit_name == "polar_spinwulf")
		    	unit_name = "spinwulf"
		    item_sprite = sprite_get("codex_"+unit_name)
		}
    }
    
    //relics
    else if(item_id >= global.ap_item_id_range.relic[0] and item_id <= global.ap_item_id_range.relic[1]){
    	var info = get_relic_data(item.internal_name)
    	item_sprite = info[2]
    }
    
    //hats
    else if(item_id >= global.ap_item_id_range.hat[0] and item_id <= global.ap_item_id_range.hat[1]){
    	var hatinfo = get_hat_data(item.internal_name)
    	if hatinfo != undefined
    		item_sprite = hatinfo.hat_sprite
    }
    else {
    	continue
    }
    variable_struct_set(global.name_to_sprite, item.name, item_sprite)
}

global.get_item_sprite = function(slot, item_name) {
	var game_name = string_lower(global.ap_game_name(slot))
	//sprites Pocket Dungeon, but grabs a matching sprite if the item of another game happens to match up
	var sprite = global.struct_get_safe(global.name_to_sprite, item_name, sprite_get("spr_apitem_relic"))
	if(string_pos("shovel knight pocket dungeon", game_name) != 0 or sprite != sprite_get("spr_apitem_relic")){
		return sprite
	}
	//generic sprites for other games
    else if(game_name != undefined){
    	for(var i = 0; i < array_length(global.game_sprite_names); i++){
    		if(string_pos(global.game_sprite_names[i], game_name) != 0){
    			return variable_struct_get(global.game_sprites, global.game_sprite_names[i])
    		}
    	}
    }
    return sprite_get("spr_apitem_relic")
}

global.ap_relics = []
global.unlocked_items = {}

//ban relics at mod load
//relic indexes start at 127 and end at 169
var items = variable_struct_get(global.ap_mappings, "item_id_to_name")
for(var i = global.ap_item_id_range.relic[0]; i <= global.ap_item_id_range.relic[1]; i++){
    var item = variable_struct_get(items, i)
    ban_relic(item.internal_name)
}

create_hat_notif = function(modifier) {
	var data = get_hat_data(modifier)
	array_push(hat_notif_queue, {
        name: loc(data.hat_display_name),
        text: data.text_description,
        sprite: data.hat_sprite,
        timer: 125
    })
}

global.send_packet = function(packet){
    switch packet.cmd {
        case "LocationChecks":
            var loc_id = int64(variable_struct_get(global.ap_mappings.location_name_to_id, packet.location))
            if(global.read_location(loc_id) == 0){
                if(variable_struct_exists(global.client_data, "LocationChecks"))
                    array_push(global.client_data.LocationChecks, loc_id)
                else
                    variable_struct_set(global.client_data, "LocationChecks", [loc_id])
                global.save_location(loc_id)
            }
            else{
                return
            }
        break
        case "LocationScouts":
            variable_struct_set(global.client_data, "LocationScouts", packet.locations)
        break
        case "StatusUpdate":
            variable_struct_set(global.client_data, "StatusUpdate", packet.status)
        break
        case "LocationSync":
            variable_struct_set(global.client_data, "LocationChecks", packet.locations)
            variable_struct_set(packet, "cmd", "LocationChecks")
        break
    }
    var cli_file = file_text_open(global.client_data_file_path, false)
    file_text_write_string(cli_file, json_stringify(global.client_data))
    file_text_close(cli_file)
    var packet_file = file_text_open(global.client_packets_file_path, false)
    variable_struct_set(global.client_packets, packet.cmd, current_time)
    file_text_write_string(packet_file, json_stringify(global.client_packets))
    file_text_close(packet_file)
}

sync_locations = function(){
    var locnames = variable_struct_get_names(global.ap_mappings.location_name_to_id)
    var checked_locations = []
    for(var i = 0; i < array_length(locnames); i++){
        var loc_id = variable_struct_get(global.ap_mappings.location_name_to_id, locnames[i])
        if(global.read_location(loc_id) == 1){
            array_push(checked_locations, loc_id)
        }
    }
    global.send_packet({
        "cmd": "LocationSync",
        "locations": checked_locations
    })
}

sync_locations()

proceed_dialogue = function(){
    ap_dialogues--
    do_dialogue_proceed = true
    
    with(oDialogue){
        if(text_done){
            dialogue_proceed()
        }
    }
}

process_items = function(itemlist){
    for(var i = session_item_index; i < array_length(itemlist); i++){
        var items = variable_struct_get(global.ap_mappings, "item_id_to_name")
        var item_id = itemlist[i].item
        var item = variable_struct_get(items, item_id)
        //permanent unlocks
        switch item.name {
            case "Shop Restock":
                var curr_restocks = global.struct_get_safe(global.unlocked_items, "shop restocks", 0) + 1
                variable_struct_set(global.unlocked_items, "shop restocks", curr_restocks)
            break
            case "Key Fragment":
                var curr_fragments = global.struct_get_safe(global.unlocked_items, "key fragments", 0) + 1
                variable_struct_set(global.unlocked_items, "key fragments", curr_fragments)
                with(oGrid){
                	if(level_id == "scholars sanctum"){
                		give_key_fragment()
                	}
                }
            break
            case "Progressive Dungeon":
                var curr_dungeons = global.struct_get_safe(global.unlocked_items, "prog dungeons", 0) + 1
                variable_struct_set(global.unlocked_items, "prog dungeons", curr_dungeons)
            break
            case "Starting Relic Slot":
                var relic_slots = global.struct_get_safe(global.unlocked_items, "relic slots", 0) + 1
                variable_struct_set(global.unlocked_items, "relic slots", relic_slots)
            break
            default:
                //characters
                if((item_id >= global.ap_item_id_range.character[0] and item_id <= global.ap_item_id_range.character[1])
                or item_id >= global.ap_item_id_range.refract_character[0] and item_id <= global.ap_item_id_range.refract_character[1]){
                    variable_struct_set(global.unlocked_items, item.internal_name, 1)
                }
                //relics
                else if(item_id >= global.ap_item_id_range.relic[0] and item_id <= global.ap_item_id_range.relic[1]){
                    variable_struct_set(global.unlocked_items, item.internal_name, 1)
                    unlock_relic(item.internal_name)
                    array_push(global.ap_relics, item.internal_name)
            		if(is_at_fight_zone()){
                    	give_relic(item.internal_name, 1, false)
                    }
                }
            break
        }
        //consumable items
        if(item_index <= i){
            switch item.name {
                case "1000 Gems":
                    gems_to_give += 1000
                break
                case "2500 Gems":
                    gems_to_give += 2500
                break
                case "5000 Gems":
                    gems_to_give += 5000
                break
                case "Garbage":
                    junk_to_create += 10
                    junk_sprite = choose(sGarbageSkull, sVersusJunk_Cheese, sVersusJunk_Cloud,
                    sVersusJunk_Clown, sVersusJunk_Evil, sVersusJunk_Fish, sVersusJunk_Golden, 
                    sVersusJunk_Luchador, sVersusJunk_Moai, sVersusJunk_Pirate, sVersusJunk_Present, 
                    sVersusJunk_Troupple)
                break
                default:
                    //hats
                    if(item_id >= global.ap_item_id_range.hat[0] and item_id <= global.ap_item_id_range.hat[1]){
                        array_push(active_modifiers, item.internal_name)
                        //have multiple modifiers
                        if(global.server_data.ConnectionInfo.slot_data.HatExpiration == 0 
                        and array_length(active_modifiers) > global.server_data.ConnectionInfo.slot_data.MaxHats){
                            add_modifier(item.internal_name)
                            remove_modifier(array_shift(active_modifiers))
                        }
                        
                        save_modifiers(active_modifiers)
                    }
                    break
            }
            //don't create popup again if item has already been given before
            //also skip if item is starting item from archipelago
            if(session_item_index == 0 and itemlist[i].player == 0){
            	continue
            }
            var cycle_color = get_class_color(itemlist[i].flags)
            var item_name = item.name
            var player_name = global.ap_player_name(itemlist[i].player)
            array_push(notif_queue, {
                name: string_concat("[/cycle]", cycle_color, item_name),
                text: "From "+player_name,
                sprite: global.struct_get_safe(global.name_to_sprite, item_name, sprite_get("spr_apitem_relic"))
            })
        }
    }
    item_index = array_length(itemlist)
    session_item_index = item_index
    savedata_save("item_index", item_index)
}

set_shop_item_data = function(locationscouts){
    with(oUnit){
        if variable_instance_exists(id, "is_shop_location") {
            if(variable_struct_exists(locationscouts, location) and found == false){
                var loc_info = variable_struct_get(locationscouts, location)
                var item_name = string_replace_all(loc_info.item, "_", " ")
                //progression item
                if(loc_info.flags & 0b001 != 0){
                    chester_desc = string_concat("That's ", global.ap_color_map.player, global.ap_player_name(loc_info.player),"'s[/c] ", 
                    global.ap_color_map.progression, item_name, "[/c]! It seems to be quite important to them!")
                }
                //useful item
                else if(loc_info.flags & 0b010 != 0){
                    chester_desc = string_concat("That's ", global.ap_color_map.player, global.ap_player_name(loc_info.player),"'s[/c] ", 
                    global.ap_color_map.useful, item_name, "[/c]! It seems like it would come in handy!")
                    shop_item_price -= 1000
                }
                //trap item
                else if(loc_info.flags & 0b100 != 0){
                    chester_desc = string_concat("That's ", global.ap_color_map.player, global.ap_player_name(loc_info.player),"'s[/c] ",
                    global.ap_color_map.trap, item_name, "[/c]! I don't think they'd like receiving this...")
                    shop_item_price -= 4000
                }
                //filler item
                else{
                    chester_desc = string_concat("That's ", global.ap_color_map.player, global.ap_player_name(loc_info.player),"'s[/c] ", 
                    global.ap_color_map.filler, item_name, "[/c]! Maybe they could get some use out of it.")
                    shop_item_price -= 2000
                }
                name = item_name
                
                //add custom item sprites
                sprite = global.get_item_sprite(loc_info.player, item_name)
                found = true
            }
        }
    }
}

global.update_char_data = function(){
    var charlist = variable_struct_get_names(global.ap_mappings.characters)
    for(var i = 0; i < array_length(charlist); i++){
        var char_id = unit_get_type_int(charlist[i])
        if !variable_struct_exists(global.char_data, char_id)
            variable_struct_set(global.char_data, char_id, {})
        var char_struct = variable_struct_get(global.char_data, char_id)
        //check if both refract forms are unlocked so you can show the refract swapper
        variable_struct_set(char_struct, "refract", 
        global.struct_get_safe(global.unlocked_items, charlist[i], false) and 
        global.struct_get_safe(global.unlocked_items, charlist[i]+" b", false))
        //fill location tracker array
        var checkarray = []
        var char_name = variable_struct_get(global.ap_mappings.characters, charlist[i])
        for(var lvl = 1; lvl <= 10; lvl++){
        	var checked = 0
        	for(var item = 1; item <= global.server_data.ConnectionInfo.slot_data.DungeonItemAmount; item++){
        		if(lvl == 10){
        			var loc_name = string_concat("Scholar Sanctum Item ", item, " - ", char_name)
        		}
        		else{
        			var loc_name = string_concat("Dungeon ", lvl, " Item ", item, " - ", char_name)
        		}
        		var location = variable_struct_get(global.ap_mappings.location_name_to_id, loc_name)
        		if(global.read_location(location)){
        			checked++
        		}
        	}
        	array_push(checkarray, checked == global.server_data.ConnectionInfo.slot_data.DungeonItemAmount)
        }
        location = variable_struct_get(global.ap_mappings.location_name_to_id, "Run Complete - "+ char_name)
        array_push(checkarray, global.read_location(location))
        var char_struct = variable_struct_get(global.char_data, char_id)
        variable_struct_set(char_struct, "locationchecks", checkarray)
    }
}

global.handle_hub_char = function(char, xpos, ypos){
    if(!global.struct_get_safe(global.unlocked_items, char, false)){
        var knight = grid_get(xpos, ypos)
        var spr = undefined
        var txt = ""
        with(knight)
            spr = sprite_index
            txt = dialogue
        if(global.struct_get_safe(global.unlocked_items, char + " b", false)){
            unit_transform(knight, char + " b")
            if(spr != undefined){
                knight = grid_get(xpos, ypos)
                with(knight)
                    sprite_index = spr
                    dialogue = txt
            }
        }
        else {
            unit_destroy(knight)
            if(char == "tinker knight"){
            	with unit_create("tree", xpos, ypos){
            		sprite_index = sPropTable
            		image_alpha = 0
            	}
            }
        }
    }
    if(char == "mona"){
    	if(!(global.struct_get_safe(global.unlocked_items, "plague knight", false) or 
    	global.struct_get_safe(global.unlocked_items, "plague knight b", false))){
    		with grid_get(xpos, ypos){
    			sprite_index = sMonaKnight
    		}
    	}
    }
}

global.ap_shop_item = function(index, loc_name, xpos, ypos, price){
    var loc_id = int64(variable_struct_get(global.ap_mappings.location_name_to_id, loc_name))
    if(global.read_location(loc_id) != 1){
        var unit = grid_get(xpos, ypos)
        if(!variable_instance_exists(unit, "is_shop_location")){
            unit_destroy(unit)
            
            with (item_create("shop upgrade", xpos, ypos)) {
                is_shop_location = true
                shop_item_number = index;
                var is_dungeon_shop = false
                with oGrid {
                    if specific_prefab_loaded == "chester" {
                        is_dungeon_shop = true
                    }
                }
                if (is_dungeon_shop and global.server_data.ConnectionInfo.slot_data.DungeonShopHints == false)
                    shop_item_price = 0
                else
                    shop_item_price = price
                location = loc_id
                found = false
                shop_purchase_condition = function() {
            		return check_gems() > shop_item_price
            	}
                on_purchase = function() {
            		sfx_play(sfxBlessingBought)
            		remove_gems(shop_item_price, true, is_hub())
            		//custom functions dont work in on_purchase :(
            		//push data for locationchecks
                    if variable_struct_exists(global.client_data, "LocationChecks")
                        array_push(global.client_data.LocationChecks, location)
                    else
                        variable_struct_set(global.client_data, "LocationChecks", [location])
                    cli_file = file_text_open(global.client_data_file_path, false)
                    file_text_write_string(cli_file, json_stringify(global.client_data))
                    file_text_close(cli_file)
                    
                    //let client know a new locationcheck packet has arrived
                    variable_struct_set(global.client_packets, "LocationChecks", current_time)
                    packet_file = file_text_open(global.client_packets_file_path, false)
                    file_text_write_string(packet_file, json_stringify(global.client_packets))
                    file_text_close(packet_file)
                    
                    //update buffer with new checked location
                    var buffer_loc = location - 100

					var buffer_offset = floor(buffer_loc / 8)
					var bitshift = buffer_loc % 8
					var buffer_val = buffer_peek(global.checked_locations, buffer_offset, buffer_u8)
					
					buffer_val = buffer_val | (00000001 << bitshift)
					
				    buffer_seek(global.checked_locations, buffer_seek_start, buffer_offset)
				    buffer_write(global.checked_locations, buffer_u8, buffer_val)
				    var buff_string = buffer_base64_encode(global.checked_locations, 0, buffer_get_size(global.checked_locations))
				    savedata_save("checked_locations", buff_string)
                    
            		save_purchase_info()
            		instance_destroy(id)
            	}
                name = "Archipelago Item"
                desc = "An item from another world"
                if(is_hub())
            	    desc = "Restock "+string(floor(((index / 5) + 1)))
                chester_desc = "Now that's a strange looking item, it might be from another world!"
            	sprite = sprite_get("spr_apitem_relic")
            }
        }
    }
}