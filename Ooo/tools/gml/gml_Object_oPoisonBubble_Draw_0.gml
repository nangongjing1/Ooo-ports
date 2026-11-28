// 原版这里每个气泡要调 5~10 次 draw_sprite_data({...})，
// 每次调用都带 9 次 variable_get_hash + 一次 struct 字面量分配 + 一次函数调用，
// 而它只是一次「深色描边 ×4 + 本体」的绘制。这里展开成等价的 draw_sprite_ext。
switch (appearTable[appearTableIndex])
{
    case 0:
        break;
    case 1:
        var pos = bubblePoses[bubblePosIndex];
        draw_sprite_ext(sprite_index, image_index, pos.x + 1, pos.y, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x - 1, pos.y, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y + 1, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y - 1, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y, image_xscale, image_yscale, image_angle, #17E261, image_alpha);
        break;
    case 2:
        var pos = bubblePoses[bubblePosIndex];
        draw_sprite_ext(sprite_index, image_index, pos.x + 1, pos.y, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x - 1, pos.y, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y + 1, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y - 1, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y, image_xscale, image_yscale, image_angle, #17E261, image_alpha);
        pos = bubblePoses[bubblePosSubIndex];
        draw_sprite_ext(sprite_index, image_index, pos.x + 1, pos.y, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x - 1, pos.y, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y + 1, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y - 1, image_xscale, image_yscale, image_angle, #0B091E, image_alpha);
        draw_sprite_ext(sprite_index, image_index, pos.x, pos.y, image_xscale, image_yscale, image_angle, #17E261, image_alpha);
        break;
}
