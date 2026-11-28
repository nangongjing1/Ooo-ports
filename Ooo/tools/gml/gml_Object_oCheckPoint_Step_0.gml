// 摄像机外的对象不跑 Step：这些逻辑都是交互与动画
if (!visible)
{
    exit;
}
switch (state)
{
    case 0:
        break;
    case 2:
        var x1 = centerX;
        var y1 = centerY;
        var x2 = key.x + 8;
        var y2 = key.y + 8;
        endX = x2;
        endY = y2;
        var maxLength = point_distance(x1, y1, x2, y2);
        length = lerp(0, maxLength, ease_out("Ease", eatStartAlarm.GetRate()));
        eatStartAlarm.Update();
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
        break;
    case 3:
        var x1 = centerX;
        var y1 = centerY;
        var x2 = endX;
        var y2 = endY;
        var maxLength = point_distance(x1, y1, x2, y2);
        length = lerp(0, maxLength, 1 - ease_out("Ease", eatEndAlarm.GetRate()));
        eatEndAlarm.Update();
        if (eatEndAlarm.IsEnd())
        {
            repeat (4)
            {
                instance_create_depth(centerX + irandom_range(-4, 4), centerY + irandom_range(-4, 4), depth, oKeyFetherDrop);
            }
            state = 0;
            if (isActive)
            {
                sprite_index = sCheckPointEatCloseActive;
            }
            else
            {
                sprite_index = sCheckPointEatCloseInactive;
            }
            image_index = 0;
            with (key)
            {
                Dead();
            }
            effect_create_check_point_juice(x, y - 4);
        }
        break;
}
