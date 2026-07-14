if(prefab_loading){
    prefab_name = "hub4"
    return
}

prefab_do("hub4")
//castle quandary is OFF LIMITS, NO FUN ALLOWED
with unit_create("tree", 4, 2){
    sprite_index = spr_junk_knight
}
//unit_destroy(grid_get(4, 4))