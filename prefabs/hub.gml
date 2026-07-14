if(prefab_loading){
    prefab_name = "hub"
    return
}
prefab_do("hub")

global.handle_hub_char("puzzle knight", 3, 3)
global.handle_hub_char("mole knight", 1, 5)

//game crash :(
//global.handle_hub_char("shovel knight", 4, 5)