// 玩家和玩家放下的炸弹都是「主角」，不能跳过。
var _moverNear = false;
if (instance_exists(oPlayer))
{
    _moverNear = point_distance(x, y, oPlayer.x, oPlayer.y) <= 600;
}
if (!_moverNear)
{
    var _bomb = instance_nearest(x, y, oBomb);
    if (_bomb != noone)
    {
        _moverNear = point_distance(x, y, _bomb.x, _bomb.y) <= 600;
    }
}
if (!_moverNear)
{
    visible = false;
    exit;
}
visible = collision_circle(x, y, 480, oBaseMover, false, false);
if (oHitStopper.IsHitStop())
{
    exit;
}
spring.Update(1);
switch (state)
{
    case 0:
        break;
    case 4:
        hsp = approach(hsp, 0, 0.2);
        vsp = approach(vsp, 0, 0.2);
        x += hsp;
        y += vsp;
        respawnAlarm.Update();
        if (visible)
        {
            var checkPoint = instance_place(x, y, oCheckPoint);
            with (checkPoint)
            {
                if (state == 2 || state == 3 || state == 1)
                {
                    break;
                }
                state = 1;
                key = other.id;
                keyIndex = -1;
                other.isEaten = true;
                sprite_index = sCheckPointEatOpen;
                image_index = 0;
            }
        }
        break;
    case 6:
        y += vsp;
        vsp += -0.5;
        break;
}
var isPlaying = respawnAlarm.IsPlaying();
if (isPlaying)
{
    var rate = respawnAlarm.GetRate();
    var isPlay = false;
    if (rate >= 0.666)
    {
        if ((oTime.time % 3) == 0)
        {
            isPlay = true;
        }
    }
    else if (rate >= 0.333)
    {
        if ((oTime.time % 6) == 0)
        {
            isPlay = true;
        }
    }
    else if ((oTime.time % 9) == 0)
    {
        isPlay = true;
    }
    if (isPlay)
    {
        oSEManager.PlayData(
        {
            soundId: seFlyDisappear,
            isFallOff: true,
            fallOffX: x,
            fallOffY: y
        });
    }
}
isFlash = isPlaying && (oTime.time % 3) == 0;
