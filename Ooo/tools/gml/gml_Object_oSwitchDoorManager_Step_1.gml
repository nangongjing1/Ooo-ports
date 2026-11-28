// 帧计时探针：本对象是 Begin Step 阶段的第一个计时点，
// 用来把「交换缓冲 / 引擎收尾」和「Begin Step 阶段」分开统计。
if (variable_global_exists("ooPerfOn") && global.ooPerfOn)
{
    global.ooPerfT0 = get_timer();
}

isOn = false;
with (oSwitch)
{
    if (GetIsOn())
    {
        other.isOn = true;
        exit;
    }
}
