var alpha = sin(alpha_siner)
alpha = (alpha + 1.5) * 0.5

var item_y = sin(item_siner)
item_y *= 4

if(state == 0){
    draw_sprite(sShrineC, 1, x - sprite_offsetx, y - sprite_offsety)
    draw_sprite(sShrineC, 3, x - sprite_offsetx, y - sprite_offsety)
    draw_sprite_ext(sShrineC, 4, x - sprite_offsetx, y - sprite_offsety, 1, 1, 1, c_white, alpha)
    draw_sprite_ext(sShrineC, 5, x - sprite_offsetx, y - sprite_offsety, 1, 1, 1, c_white, alpha)
    
    draw_sprite(item_spr, 1, (x + 10), (y - 30) + item_y)
}
else if(state == 1){
    draw_sprite(sShrineC, 0, x - sprite_offsetx, y - sprite_offsety)
    draw_sprite(sShrineC, 2, x - sprite_offsetx, y - sprite_offsety)
}

alpha_siner += 0.03
item_siner += 0.05