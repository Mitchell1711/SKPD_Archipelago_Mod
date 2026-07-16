if(prefab_loading){
    prefab_name = "unlocks"
    prefab_shop = true
    prefab_shop_slots = 100
    return
}

prefab_do("unlocks")
var grid = get_grid_master()
grid.floor_sprite = sprite_get("spr_shopFloor_5items")

var price = global.struct_get_safe(global.server_data.ConnectionInfo.slot_data, "CampShopStartingPrice", 10000)
var increase_price = global.struct_get_safe(global.server_data.ConnectionInfo.slot_data, "CampShopPriceModifier", 2000)
var slot = 0

for(var stock = 0; stock <= global.struct_get_safe(global.unlocked_items, "shop restocks", 0); stock++){
    for(var item = 1; item <= 5; item++){
        var loc_name = string_concat("Chester Camp Shop - Stock ", stock+1, " - Item ", item)
        global.ap_shop_item(slot, loc_name, 0 + item, 5, price)
        slot++
    }
    if stock < 10 {
        price += increase_price
    }
}