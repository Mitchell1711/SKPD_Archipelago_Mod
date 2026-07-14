if(prefab_loading){
    prefab_name = "hub3"
    return
}

prefab_do("hub3")

global.handle_hub_char("specter knight", 3, 1)
global.handle_hub_char("black knight", 2, 2)
global.handle_hub_char("enchantress", 2, 4)
global.handle_hub_char("mona", 3, 5)
global.handle_hub_char("plague knight", 4, 5)
global.handle_hub_char("polar knight", 2, 8)
global.handle_hub_char("polar spinwulf", 3, 8)

if(grid_get(4, 5) == 0){
    with grid_get(3, 5) {
        sprite_index = sMonaKnight
    }
}