// 为 PortMaster / GMLoaderNext 打的补丁
// Steamworks 扩展（v2.1.2）只包含 Windows 的 DLL，GMLoaderNext 用的 Android runner 加载不了它。这里删掉所有 steam_* 调用，但保留各平台类的原有结构，菜单逻辑和游戏其余部分不受影响。
function BasePlatformAPI() constructor
{
    Initialize = function()
    {
    };

    Finalize = function()
    {
    };

    Update = function()
    {
    };

    Screenshot = function()
    {
    };

    GIFCapture = function(arg0)
    {
    };

    GetPlatform = function()
    {
        return UnknownEnum.Value_0;
    };

    GetVersion = function()
    {
        return "v1.0.13.0";
    };

    SetAchievement = function(arg0)
    {
    };
}

function WindowsAPI() : BasePlatformAPI() constructor
{
    Screenshot = function()
    {
        screen_capture();
    };

    GIFCapture = function(arg0)
    {
        gif_capture(arg0);
    };

    GetPlatform = function()
    {
        return UnknownEnum.Value_0;
    };
}

function SteamAPI() : BasePlatformAPI() constructor
{
    Initialize = function()
    {
        global.isPlaySteamDeck = false;
    };

    Finalize = function()
    {
    };

    Update = function()
    {
    };

    Screenshot = function()
    {
    };

    SetAchievement = function(arg0)
    {
    };

    GetPlatform = function()
    {
        return UnknownEnum.Value_0;
    };
}

function ItchioHtmlAPI() : BasePlatformAPI() constructor
{
    GetPlatform = function()
    {
        return UnknownEnum.Value_2;
    };
}

function GxgamesAPI() : BasePlatformAPI() constructor
{
    GetPlatform = function()
    {
        return UnknownEnum.Value_3;
    };
}

enum UnknownEnum
{
    Value_0,
    Value_1,
    Value_2,
    Value_3
}
