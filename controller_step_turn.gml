//create garbage blocks
if(is_at_fight_zone() and !is_sideroom()){
    if(junk_to_create > 0){
        unit_create("junk block", irandom_range(0, GRID_WIDTH), 0)
        junk_to_create--
    }
}