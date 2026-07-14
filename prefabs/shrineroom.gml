if(prefab_loading){
    prefab_name = "shrineroom"
    return
}

prefab_do("shrineroom")

unit_destroy(grid_get(3, 3))
unit_create("apshrine", 3, 3)