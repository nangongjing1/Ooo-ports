// Post-Draw 里记录帧计时标记（仅当 saves/perf_on 存在时生效，其余时间零开销）
if (global.ooPerfOn)
{
    global.ooPerfT2 = get_timer();
}
if (!surface_exists(applicationSurface2))
{
    applicationSurface2 = surface_create(320, 240);
}
if (!surface_exists(applicationSurface3))
{
    applicationSurface3 = surface_create(320, 240);
}
if (alarm[1])
{
    draw_clear_alpha(#0B091E, 1);
    exit;
}
var gapX = 0;
var gapY = 0;
if (instance_exists(oCamera))
{
    var shake = oCamera.GetShake();
    gapX = shake.x;
    gapY = shake.y;
}

// 两个 shader 通道在「中性」时是直通的：镜头不抖时 shFillGap 只是拷贝，
// 冲击波静止（spread/amount/width 全 0）时 shShockWave 也只是拷贝。
// 这种情况下直接跳过两次离屏渲染与两次 FBO 切换，画面完全一致。
var shockIdle = (shockWave.spread == 0) && (shockWave.amount == 0) && (shockWave.width == 0);
var gapIdle = (gapX == 0) && (gapY == 0);
var compositeSrc = application_surface;
if (!(shockIdle && gapIdle))
{
    surface_set_target(applicationSurface2);
    shader_set(shFillGap);
    shader_set_uniform_f(uGap, gapX / 320, gapY / 240);
    shader_set_uniform_f(uResolution, 320, 240);
    draw_surface(application_surface, 0, 0);
    shader_reset();
    surface_reset_target();
    surface_set_target(applicationSurface3);
    shockWave.SetShader(320, 240);
    draw_surface(applicationSurface2, 0, 0);
    shockWave.ResetShader();
    surface_reset_target();
    compositeSrc = applicationSurface3;
}
// 输出缩放：按「实际输出区域」取能放下的最大整数倍，而不是按窗口缩放档位 windowScale。
// 掌机上 windowScale 恒为 3，若显示器只有 640x480，旧逻辑会白白多算两倍多的像素
var outW = display_get_width();
var outH = display_get_height();
if (!window_get_fullscreen())
{
    outW = window_get_width();
    outH = window_get_height();
}
var scale = min(outW div 320, outH div 240);
if (scale < 1)
{
    scale = 1;
}
var xx = (outW div 2) - ((320 * scale) div 2);
var yy = (outH div 2) - ((240 * scale) div 2);
var width = 320 * scale;
var height = 240 * scale;
// 画面完全填满输出区域时，下面这块平铺背景会被游戏画面 100% 覆盖
var covered = (xx <= 0) && (yy <= 0) && ((xx + width) >= outW) && ((yy + height) >= outH);
if (!covered)
{
    draw_sprite_tiled_ext(sFullscreenBackground, backgroundImageIndex, 0, 0, scale, scale, c_white, 1);
}
draw_sprite_ext(sFullscreenFrame, 0, xx - (3 * scale), yy - (3 * scale), scale, scale, 0, c_white, 1);
if (isFilter)
{
    loopHeroCRT.SetShader(width, height);
}
draw_surface_ext(compositeSrc, xx, yy, scale, scale, 0, c_white, 1);
if (isFilter)
{
    loopHeroCRT.ResetShader();
}

if (global.ooPerfOn)
{
    global.ooPerfT3 = get_timer();
    global.ooPerfDrawF = global.ooPerfFrame;
}
