// 摄像机外的对象不跑 Step：这些逻辑都是交互与动画
if (!visible)
{
    exit;
}
if (state == 2)
{
    eatStartAlarm.Update();
    var x1 = centerX;
    var y1 = centerY;
    var x2 = key.x;
    var y2 = key.y;
    endX = x2;
    endY = y2;
    var maxLength = point_distance(x1, y1, x2, y2);
    length = lerp(0, maxLength, ease_out("Ease", eatStartAlarm.GetRate()));
    if (eatStartAlarm.IsEnd())
    {
        state = 3;
        eatEndAlarm.Play();
        if (keyIndex != -1)
        {
            oPlayer.bodyManager.DeleteFollow(keyIndex);
        }
        key.state = 3;
    }
}
if (state == 3)
{
    eatEndAlarm.Update();
    var x1 = centerX;
    var y1 = centerY;
    var x2 = endX;
    var y2 = endY;
    var maxLength = point_distance(x1, y1, x2, y2);
    length = lerp(0, maxLength, 1 - ease_out("Ease", eatEndAlarm.GetRate()));
    if (eatEndAlarm.IsEnd())
    {
        repeat (4)
        {
            instance_create_depth(centerX + irandom_range(-4, 4), centerY + irandom_range(-4, 4), depth, oKeyFetherDrop);
        }
        state = 4;
        sprite_index = sKeyDoorInHouseStart;
        depth = 62;
        with (key)
        {
            Open();
        }
        wall.sprite_index = -1;
        later(self, 4, function()
        {
            oSEManager.PlayData(
            {
                soundId: seFrogGoHome
            });
        });
    }
}
if (state == 7)
{
    eatStartAlarm.Update();
    var x1 = centerX;
    var y1 = centerY;
    var x2 = oPlayer.x;
    var y2 = oPlayer.y;
    endX = x2;
    endY = y2;
    var maxLength = point_distance(x1, y1, x2, y2);
    length = lerp(0, maxLength, ease_out("Ease", eatStartAlarm.GetRate()));
    if (eatStartAlarm.IsEnd())
    {
        state = 8;
        eatEndAlarm.Play();
        with (oPlayer)
        {
            canMove = false;
        }
    }
}
if (state == 8)
{
    eatEndAlarm.Update();
    var x1 = centerX;
    var y1 = centerY;
    var x2 = endX;
    var y2 = endY;
    var maxLength = point_distance(x1, y1, x2, y2);
    length = lerp(0, maxLength, 1 - ease_out("Ease", eatEndAlarm.GetRate()));
    if (eatEndAlarm.IsEnd())
    {
        state = 0;
        sprite_index = sKeyDoorIdle;
        image_index = o8FrameAnimator.image_index;
        with (oPlayer)
        {
            canMove = true;
            Dead();
        }
    }
}
