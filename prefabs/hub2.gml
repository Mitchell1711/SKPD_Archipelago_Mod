if(prefab_loading){
    prefab_name = "hub2"
    return
}

prefab_do("hub2")

global.handle_hub_char("king knight", 1, 2)
global.handle_hub_char("prism knight", 3, 3)
global.handle_hub_char("tinker knight", 2, 4)
global.handle_hub_char("treasure knight", 0, 6)
global.handle_hub_char("propeller knight", 3, 6)
global.handle_hub_char("scrap knight", 1, 8)
global.handle_hub_char("shuffle knight", 6, 3)
global.handle_hub_char("random knight", 7, 3)
global.handle_hub_char("shield knight", 6, 5)

if(grid_get(2, 4) == 0){
    with unit_create("tree", 2, 4){
        sprite_index = sPropTable
        image_alpha = 0
    }
}