// 与 oSpike_Draw_0 同理，把 draw_sprite_data({...}) 展开成 draw_sprite_ext。
// 原版只在「破坏过的秘密墙被复原」那一瞬间使用，但一次就是 4 次高开销调用。
if (wasBreak && !isBreak)
{
    gpu_set_fog(true, #0B091E, 0, 1);
    draw_sprite_ext(sprite_index, image_index, x + 1, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha);
    draw_sprite_ext(sprite_index, image_index, x - 1, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha);
    draw_sprite_ext(sprite_index, image_index, x, y + 1, image_xscale, image_yscale, image_angle, image_blend, image_alpha);
    draw_sprite_ext(sprite_index, image_index, x, y - 1, image_xscale, image_yscale, image_angle, image_blend, image_alpha);
    gpu_set_fog(false, c_white, 0, 0);
    draw_self();
}
