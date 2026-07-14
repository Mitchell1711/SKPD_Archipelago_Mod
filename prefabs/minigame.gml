if(prefab_loading){
    prefab_name = "minigame"
    return
}

prefab_do("minigame")

unit_create("beefto", 3, 7)
unit_create("guard knight", 2, 3)

global.handle_hub_char("chester knight", 5, 3)
global.handle_hub_char("schmutz", 6, 7)
global.handle_hub_char("beefto", 3, 7)
global.handle_hub_char("guard knight", 2, 3)