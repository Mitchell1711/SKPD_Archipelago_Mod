if(state == 1)
    exit

grid_master.floor_index = 2

sfx_play(sfxShrineUse)
var img_angle = 0
with vfx_play_at(sTransitionTileWhite, 3, 3) {
    image_xscale = 15
    image_yscale = 15
}
repeat(4){
    with vfx_play_at(sArc2, 3, 3) {
        x += other.sprite_offsetx
        y += other.sprite_offsety
        image_angle = img_angle
    }
    img_angle += 90
}

add_gems(250 * floor(grid_master.chain_meter / 144))
sfx_play(sfxGem3)

with(unit_create("sideroom portal", 1, 7)){
    goto = "game"
    instance_destroy(id)
}

on_hit()

if(location != ""){
    global.send_packet({
        "cmd": "LocationChecks",
        "location": location
    })
}

if global.ap_shrine_index < 3
    global.ap_shrine_index++
state = 1