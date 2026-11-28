# Öoo 

## 内容

- `Ooo.sh`：启动脚本
- `Ooo/`：移植项目根目录
  - `Ooo.port`：GameMaker 2024.8 运行时 wrapper（内含 `lib/arm64-v8a/libyoyo.so`）
  - `gmloadernext.aarch64`：GMLoaderNext
  - `gmloader.json`、`Ooo.gptk`：加载器配置与手柄映射
  - `lib/arm64-v8a/`：`libc++_shared.so`、`libcompiler_rt.so`、`libm.so`
  - `tools/patchscript`：首次启动时把 `gamedata/data.win` 转成 `game.droid` 并打包进 `Ooo.port`
  - `tools/gml/gml_GlobalScript_scBasePlatformAPI.gml`：把 Steamworks 扩展的调用去掉
  - `port.json`、`gameinfo.xml`、`cover.jpg`、`screenshot.png`

`gamedata/`（Steam 版游戏文件）没有打包，需要自己复制进去。

## 安装

1. 把 Steam 版游戏的全部文件复制到 `Ooo/gamedata/`。
2. 把 `Ooo.sh` 和 `Ooo/` 放到 `/storage/roms/ports/`。
3. 启动一次，等打包流程结束。
