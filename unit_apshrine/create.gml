sprite_offsetx = 12
sprite_offsety = 18

state = 0

alpha_siner = 0
item_siner = 0
item_spr = sprite_get("spr_apitem_relic")

location = ""
on_hit = function(){}

spawn_items = [
    "zap wand",
    "smoke bomb",
    "war horn",
    "wildcard",
    "chronos coin",
    "spear",
    "ice axe",
    "fire axe",
    "shield",
    "wood blade",
    "steel blade",
    "hero blade",
    "glitzemizer",
    "anchor",
    "copycard",
    "magic wand",
    "super spear",
    "poison dagger",
    "flipwand",
    "exploder X",
    "exploder T"
    ]
create_random_relic = function(shuffled_array, x_pos, y_pos){
    if(array_length(shuffled_array) != 0){
        var item = array_pop(shuffled_array)
        while has_relic(get_relic_data(item)) {
            item = array_pop(shuffled_array)
            if array_length(shuffled_array) == 0
                return
        }
        with item_create("shop relic", x_pos, y_pos){
            var relicdata = array_create(9)
            array_copy(relicdata, 0, get_relic_data(item), 0, 9)
            relicdata[4] = 0
            it = get_relic_data(item)
            shop_item_number = 0
            shop_item_price = 0
        }
    }
}

switch global.ap_shrine_index {
    case 0:
    case 2:
        if global.ap_shrine_index == 0 
            location = "First Shrine"
        else
            location = "Third Shrine"
        on_hit = function(){
            var shuffled_array = global.array_shuffle(global.ap_relics)
            create_random_relic(shuffled_array, 1, 4)
            create_random_relic(shuffled_array, 6, 4)
        }
    break
    case 1:
        location = "Second Shrine"
        on_hit = function(){
            unit_create("growth gem", 2, 3).growth_gem_value = 20
            unit_create("growth gem", 2, 2).growth_gem_value = 20
            unit_create("growth gem", 3, 2).growth_gem_value = 20
            unit_create("growth gem", 4, 2).growth_gem_value = 20
            unit_create("growth gem", 5, 2).growth_gem_value = 20
            unit_create("growth gem", 5, 3).growth_gem_value = 20
        }
    break
    case 3:
        location = "Fourth Shrine"
        on_hit = function(){
            unit_create(spawn_items[irandom_range(0, array_length(spawn_items) - 1)], 1, 4)
            unit_create(spawn_items[irandom_range(0, array_length(spawn_items) - 1)], 6, 4)
        }
    break
}

// sprite_add("spr_shrine_base", "sprites/spr_shrine_base.png", 2, false, false, 28, 106, noone)
// spr_shrine_base = sprite_get("spr_shrine_base")

//prefab_decor_ext(spr_shrine_base, 3, 3, 0, 1, 1, 1)