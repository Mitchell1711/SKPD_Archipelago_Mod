if(prefab_loading){
    prefab_name = "minigame"
    return
}

prefab_do("minigame")

unit_create("beefto", 3, 7)
unit_create("guard knight", 2, 3)