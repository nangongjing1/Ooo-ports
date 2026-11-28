# Öoo丨炸弹毛毛虫的大冒险

## 说明

感谢 [NamaTakahashi](https://store.steampowered.com/app/2721890/oo/) 制作这款优秀的探索解谜平台游戏！

Öoo 是只发布 Windows 版的 GameMaker Studio 2（2024.4）游戏，编译为 VM bytecode。本移植用 [GMLoaderNext](https://github.com/JohnnyonFlame/gmloader-next) 运行，配的是 2024.8 运行时 wrapper（`Ooo.port` 里的 `libyoyo.so`）；这一对二进制与运行时是和已合并的 GameMaker 端口相同的组合。

首次启动会用 UndertaleModTool 把 `gamedata/data.win` 转换成 `game.droid`，再和 `audiogroup*.dat`、`options.ini` 一起打包进 `Ooo.port`。打包时替换的 GML 脚本都在 `Ooo/tools/gml/`：

- `gml_GlobalScript_scBasePlatformAPI`：移除 Steamworks 调用，成就与 Steam 截图不可用。
- `gml_Object_oPubsubManager_Create_0`：`Publish("PlayerCheckCollision", ...)` 每帧会派发给 300 多个精灵（检查点、传送门、钥匙门、钥匙……），即便它们都在画面外几千像素处。现在这条主题只派发给 `visible == true` 的精灵；其他主题（`ChangeLevel`、`Retry`、`PauseStart` 等）保持原样全量派发，否则画面外的对象永远无法重新变可见。
- `gml_Object_oKey_Step_0`：玩家和已放下的炸弹（二者都是 `oBaseMover`）都超过 600 像素时才直接返回（此时 `collision_circle` 必然为 false）。
- `gml_Object_oCheckPoint_Step_0` / `oKeyDoor_Step_0` / `oBreakWall_Step_0`：开头 `if (!visible) exit;`，画面外的实例不跑 Step。这几类的 `visible` 只由换屏事件重算，单向置 false 会让它们永久消失。
- `gml_Object_oPlatformAPI_Step_0`：按区域停用实例（墙体 / 灯 / 尖刺 / 钥匙 / 传送门部件等）、装饰对象 `visible` 重算、传送门 `visible` 兜底、管理类实例兜底激活，以及可选的帧计时探针。玩家放下的炸弹按「第二个主角」计算：炸弹实例本身、它的 `oBaseWall` 碰撞体，以及炸弹周围两屏内的实例都保持活跃；离玩家最近的那把钥匙也不参与停用。
- `gml_Object_oScreen_Draw_77`：最终合成。输出按实际分辨率取整数倍缩放；画面完全填满输出区域时跳过被 100% 覆盖的平铺背景；镜不抖且冲击波静止时跳过两个直通 shader 通道。
- `gml_Object_oSpike_Draw_0` / `oPoisonBubble_Draw_0` / `oSeacretBreakWall_Draw_0`：把描边用的 `draw_sprite_data({...})` 展开成等价的 `draw_sprite_ext`，去掉每帧数百次的 struct 分配与 hash 查找。
- `gml_Object_oCamera_Step_2` / `oSwitchDoorManager_Step_1`：只加了计时标记（`perf_on` 未启用时是一条 `if`），用来把一帧切段归因。

`visible` 说明：只有引擎侧的 `visible == false` 才会跳过绘制，而这套标志由游戏自己维护（换屏事件里按 `oCamera.In()` 重算）。本项目只在两种安全场合写它：① 游戏从来没赋过值的纯装饰对象，按视口**双向**重算；② 玩家附近的传送门，用游戏自己的 `oCamera.In(x, y)` 公式重算。两种情况都不会出现"置 false 之后永远不恢复"。

## 安装

1. 在 Steam 购买并安装游戏。
2. 把 Steam 安装目录里的全部文件复制到 `ports/Ooo/gamedata/`。
3. 启动一次，等待打包流程结束。

## 操作

| 按键 | 功能 |
|--|--|
| 十字键 / 左摇杆 | 移动 |
| A | 放置炸弹 |
| X | 引爆炸弹 |
| Y | 重试 |
| Start | 暂停 |

键盘操作：WASD / 方向键移动，X 放置炸弹，C 引爆炸弹，R 重试，Esc 暂停。

### 调试

在 `Ooo/saves/` 下建空文件 `perf_on`，每 120 帧把平均值写进 `Ooo/saves/perf.txt`，第一行是换房间时的环境快照：

```
room= 房间名 scale= 最终合成倍数 filter= Scanline 开关 disp= win= gui= full= layers=...
f= frame= fps= pre= begin= step= draw= comp= n= vis= types: 逐类型活跃实例数
```

一帧被切成五段（顺序）：`pre`（引擎收尾 + **交换缓冲 / 呈现等待**）、`begin`（Begin Step + 排在 `oPlatformAPI` 之前的 Step）、`step`、`draw`、`comp`。单位微秒。

判读方法：**`pre` 能涨能缩、总把一帧补到 ~19ms，就说明 CPU 在等 GPU**，此时继续压 GML 没有意义。

`saves/perf_notiles` 会隐藏全部 tile 图层，仅用于定性判断——隐藏后破坏/交互的表现会一起消失，不能正常游玩。

## 注意

- 存档在 `Ooo/saves/main.bin`。
- 打包不会删除 `gamedata` 里的文件；`Ooo.port` 内旧的 `assets/` 条目会先清掉再重新写入。
- 打包失败看 `Ooo/patchlog_error.txt`，删掉 `Ooo/install_completed` 后重新启动即可重试。
- 启动闪退请保留 `Ooo/log.txt` 与 `Ooo/patchlog.txt` 一起反馈。

## 致谢

- NamaTakahashi、tiny cactus studio、Tsuyomi 制作了这款游戏
- JohnnyOnFlame 开发了 GMLoaderNext
- PortMaster 团队提供运行时与补丁工具
