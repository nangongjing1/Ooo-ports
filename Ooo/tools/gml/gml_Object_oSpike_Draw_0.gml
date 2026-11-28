// 原版用 draw_sprite_data({...}) 画描边，
// 那个辅助函数每次要做 9 次 variable_get_hash + struct_get_from_hash，
// 外加一次 struct 字面量分配和一次函数调用，最后才是一次 draw_sprite_ext。
// 设备上一次这样的调用光开销就接近一次绘制本身，而尖刺每帧要画 5 次。
// 这里展开成等价的 draw_sprite_ext（未指定的字段就是实例自身的那几个变量）。
if (!visible)
{
    exit;
}
var originX = x + offsetX;
var originY = y + offsetY;
var c = 1968395;
draw_sprite_ext(sprite_index, image_index, originX + 1, originY, image_xscale, image_yscale, image_angle, c, image_alpha);
draw_sprite_ext(sprite_index, image_index, originX - 1, originY, image_xscale, image_yscale, image_angle, c, image_alpha);
draw_sprite_ext(sprite_index, image_index, originX, originY + 1, image_xscale, image_yscale, image_angle, c, image_alpha);
draw_sprite_ext(sprite_index, image_index, originX, originY - 1, image_xscale, image_yscale, image_angle, c, image_alpha);
draw_sprite_ext(sprite_index, image_index, originX, originY, image_xscale, image_yscale, image_angle, image_blend, image_alpha);
