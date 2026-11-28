// 摄像机外的对象不跑 Step：这些逻辑都是交互与动画
if (!visible)
{
    exit;
}
with (oMapMenu)
{
    if (isOpen)
    {
        exit;
    }
}
with (oPlayer)
{
    if (isWarpDoorEatPause)
    {
        exit;
    }
}
if (respawnAlarm.time != -1)
{
    respawnAlarm.Update();
}
if (bufferAlarm.time != -1)
{
    bufferAlarm.Update();
}
if (voiceAlarm.time != -1)
{
    voiceAlarm.Update();
}
if (mark.visible)
{
    mark.rate = respawnAlarm.GetRate();
}
if (voiceAlarm.time == 0)
{
    var fallOffPos = GetStagePosNearest(oPlayer);
    oSEManager.PlayData(
    {
        soundId: seBlockBreakVoice,
        isSingle: true,
        isFallOff: true,
        fallOffX: fallOffPos.x,
        fallOffY: fallOffPos.y,
        pitch: random_range(0.6, 1.4)
    });
}
if (bufferAlarm.time == 0)
{
    Respawn();
}
if (bufferAlarm.time > 0)
{
    if (!IsHitPlayer())
    {
        Respawn();
    }
}
else if (respawnAlarm.time == 0)
{
    if (IsHitPlayer())
    {
        bufferAlarm.Play();
    }
    else
    {
        Respawn();
    }
}
var blend = 11698684;
if (respawnAlarm.time <= bufferTime)
{
    if ((oTime.time % 6) <= 3)
    {
        blend = 16777215;
    }
}
mark.image_blend = blend;
