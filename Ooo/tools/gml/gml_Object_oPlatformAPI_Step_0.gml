// 把画面外的实例停用，省掉每帧的事件派发
// 绝大多数 Step 在画面外几千像素处，光是派发就要吞掉 Step 阶段一大半时间。
api.Update();

var _cam = view_camera[0];
if (_cam >= 0)
{
    var _vx = camera_get_view_x(_cam);
    var _vy = camera_get_view_y(_cam);
    var _vw = camera_get_view_width(_cam);
    var _vh = camera_get_view_height(_cam);

    // 视口再放宽一屏，避免在边界上反复切换
    var _dl = _vx - 160;
    var _dt = _vy - 120;
    var _dr = _dl + _vw + 320;
    var _db = _dt + _vh + 240;

    // 地图画面是游戏自己用 with(oBaseAreaWall) / with(oWarpDoor) / with(oSpike) ...遍历实例画出来的，而 with 会跳过被停用的实例。
    // 所以地图开着的时候必须把一切恢复活跃，否则走过的地方会变成灰色、传送点也选不了。
    var _mapOpen = false;
    with (oMapMenu)
    {
        _mapOpen = isOpen;
    }

    if (!_mapOpen)
    {
        // 纯装饰对象：游戏从来没给它们的 visible 赋过值（默认恒为 true），结果这些实例每帧都被提交绘制。
        // 这里每帧按视口双向重算：视口内恢复 true、视口外置 false，不会像单向赋值那样永久消失。
        var _pl = _vx - 48;
        var _pt = _vy - 48;
        var _pr = _pl + _vw + 96;
        var _pb = _pt + _vh + 96;
        with (oSeacretBreakWall)
        {
            visible = !(x < _pl || x > _pr || y < _pt || y > _pb);
        }
        with (oKeyFether)
        {
            visible = !(x < _pl || x > _pr || y < _pt || y > _pb);
        }
        with (oPoisonWall)
        {
            visible = !(x < _pl || x > _pr || y < _pt || y > _pb);
        }
        with (oSwitchDoorEye)
        {
            visible = !(x < _pl || x > _pr || y < _pt || y > _pb);
        }
    }

    // 玩家瞬移（传送门/钥匙门）时立刻重排
    var _jump = false;
    if (instance_exists(oPlayer))
    {
        if (!variable_global_exists("ooLastPx"))
        {
            global.ooLastPx = oPlayer.x;
            global.ooLastPy = oPlayer.y;
        }
        else if (abs(oPlayer.x - global.ooLastPx) > 200 || abs(oPlayer.y - global.ooLastPy) > 150)
        {
            _jump = true;
        }
        global.ooLastPx = oPlayer.x;
        global.ooLastPy = oPlayer.y;
    }

    // 摄像机换格、瞬移、开关地图，或者每 10 帧兜底重排一次
    var _sig = (_vx div 160) + ((_vy div 120) * 1000);
    if (!variable_global_exists("ooDeactTick"))
    {
        global.ooDeactTick = 0;
        global.ooDeactSig = _sig;
        global.ooDeactMap = _mapOpen;
        global.ooDeactMapOn = false;
        global.ooDeactCount = instance_count;
    }
    global.ooDeactTick++;

    // 暂停结束、关闭地图时游戏会 instance_activate_all()，活跃实例数会突然变大；
    // 用它当重排信号，避免"刚退出菜单时所有墙体都还活着"。
    var _bulk = (abs(instance_count - global.ooDeactCount) > 200);
    global.ooDeactCount = instance_count;

    if (_jump || _bulk || global.ooDeactTick >= 10 || global.ooDeactSig != _sig || global.ooDeactMap != _mapOpen)
    {
        global.ooDeactTick = 0;
        global.ooDeactSig = _sig;
        global.ooDeactMap = _mapOpen;

        if (_mapOpen)
        {
            // 地图画面靠 with() 遍历各类实例来画，只恢复一次就够了
            if (!global.ooDeactMapOn)
            {
                instance_activate_all();
                global.ooDeactMapOn = true;
            }
        }
        else
        {
            global.ooDeactMapOn = false;

            // 房间里有 2300 多个墙体实例。它们没有事件、visible 也基本是 false，
            // 但只要处于活跃状态，引擎每帧就要在事件表和碰撞网格里过一遍。
            // 玩法涉及的范围（玩家、炸弹、钥匙、传送门、尖刺）都在玩家附近，
            // 所以整类停用后再按摄像机周围几屏恢复即可。
            instance_deactivate_object(oArea1Wall);
            instance_deactivate_object(oArea2Wall);
            instance_deactivate_object(oArea3Wall);
            instance_deactivate_object(oArea4Wall);
            instance_deactivate_object(oArea5Wall);
            instance_deactivate_object(oArea6Wall);
            instance_deactivate_object(oArea6CutsceneWall);
            instance_deactivate_object(oArea7Wall);
            instance_deactivate_object(oArea7CutsceneWall);
            instance_deactivate_object(oArea8Wall);
            instance_deactivate_object(oArea9Wall);
            instance_deactivate_object(oArea10Wall);
            instance_deactivate_object(oArea11Wall);
            instance_deactivate_object(oOnewayWall);
            instance_deactivate_object(oBaseWall);
            instance_deactivate_object(oSpike);
            instance_deactivate_object(oBaseHazardWall);
            instance_deactivate_object(oTorch);
            instance_deactivate_object(oStreetLamp);
            instance_deactivate_object(oPandantLamp);
            instance_deactivate_object(oCrystalLamp);
            // oLightDrawer 每帧 with (oBaseLightObject) 遍历所有灯并逐个调 GetLightOffset()，
            instance_deactivate_object(oBaseLightObject);

            // 恢复区域：视口各方向各放宽 3 屏，另外再保证玩家周围同样一大片（过场/传送时玩家可能在视口外）
            var _rw = (7 * _vw) + 320;
            var _rh = (7 * _vh) + 240;
            instance_activate_region(_dl - (3 * _vw), _dt - (3 * _vh), _rw, _rh, true);
            if (instance_exists(oPlayer))
            {
                instance_activate_region(oPlayer.x - (_rw div 2), oPlayer.y - (_rh div 2), _rw, _rh, true);
            }

            // 先整类恢复（停用的实例不会被遍历到），再挑出远处的停用
            instance_activate_object(oCheckPoint);
            instance_activate_object(oWarpDoorBGBody);
            instance_activate_object(oWarpDoorWallBody);
            instance_activate_object(oWarpDoor);
            instance_activate_object(oBreakWallMark);
            instance_activate_object(oKey);
            instance_activate_object(oKeyFether);
            instance_activate_object(oPoisonWall);
            instance_activate_object(oPoisonBubble);
            instance_activate_object(oEasterEggArea);
            instance_activate_object(oWallMap);
            instance_activate_object(oBaseSwitchDoor);
            instance_activate_object(oSwitch);

            // 玩家周围一大片也必须保持活跃：读档后玩家会被放在某个传送门上，而摄像机的 End Step 要到这一帧末尾才跟上
            var _hasP = instance_exists(oPlayer);
            var _pxl = 0;
            var _pyt = 0;
            var _pxr = 0;
            var _pyb = 0;
            if (_hasP)
            {
                _pxl = oPlayer.x - (2 * _vw);
                _pyt = oPlayer.y - (2 * _vh);
                _pxr = oPlayer.x + (2 * _vw);
                _pyb = oPlayer.y + (2 * _vh);
            }

            // 离玩家最近的钥匙永远保持活跃，远处的钥匙照常停用。
            var _nearKey = noone;
            if (_hasP)
            {
                _nearKey = instance_nearest(oPlayer.x, oPlayer.y, oKey);
            }

            var _off = [];
            with (oCheckPoint)
            {
                if (state == 0 && (x < _dl || x > _dr || y < _dt || y > _db))
                {
                    if (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb)
                    {
                        array_push(_off, id);
                    }
                }
            }
            with (oWarpDoorBGBody)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oWarpDoorWallBody)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oWarpDoor)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oBreakWallMark)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            // oKey 的 Step 第一句就是「距玩家 > 600px 直接 visible=false; exit」，但最近的那把不受停用影响
            with (oKey)
            {
                if (id != _nearKey && (x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oKeyFether)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oPoisonWall)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oPoisonBubble)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oEasterEggArea)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oWallMap)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oBaseSwitchDoor)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            with (oSwitch)
            {
                if ((x < _dl || x > _dr || y < _dt || y > _db) && (!_hasP || x < _pxl || x > _pxr || y < _pyt || y > _pyb))
                {
                    array_push(_off, id);
                }
            }
            for (var _i = 0; _i < array_length(_off); _i++)
            {
                instance_deactivate_object(_off[_i]);
            }

            // 炸弹与玩家同等计算，炸弹本身没有 Step，位置、碰撞和连锁引爆都由 oPlayer 用 place_meeting / with (oBomb) 驱动。
            instance_activate_object(oBomb);
            with (oBomb)
            {
                instance_activate_region(x - (2 * _vw), y - (2 * _vh), 4 * _vw, 4 * _vh, true);
                if (instance_exists(wall))
                {
                    instance_activate_object(wall);
                }
            }

            // 常驻实例必须永远保持活跃。oBgmManager 之类会用 obj.member 的形式直接引用这些对象
            instance_activate_object(oPlatformAPI);
            instance_activate_object(oScreen);
            instance_activate_object(oCamera);
            instance_activate_object(oPlayer);
            instance_activate_object(oGameplay);
            instance_activate_object(oInput);
            instance_activate_object(oTime);
            instance_activate_object(oPubsubManager);
            instance_activate_object(oBgmManager);
            instance_activate_object(oAreaBgm);
            instance_activate_object(oBaseBgm);
            instance_activate_object(oSEManager);
            instance_activate_object(oSaveLoad);
            instance_activate_object(oPause);
            instance_activate_object(oMapMenu);
            instance_activate_object(oMapMenuFade);
            instance_activate_object(oFadeManager);
            instance_activate_object(oHitStopper);
            instance_activate_object(oBoxCollision);
            instance_activate_object(oLightDrawer);
            instance_activate_object(oDustDrawer);

            // 读档 / 换房间时摄像机的 End Step 还没跟上，而 oCamera.Follow() 只在
            // 格子真的变了才 Publish("ChangeLevel")，这里把玩家附近的那几个重算一次。
            if (_hasP && instance_exists(oCamera))
            {
                with (oWarpDoor)
                {
                    if (x >= _pxl && x <= _pxr && y >= _pyt && y <= _pyb)
                    {
                        visible = oCamera.In(x, y);
                        path.visible = visible;
                        bgBody.visible = visible;
                    }
                }
            }
        }

        global.ooDeactCount = instance_count;
    }
}

// 帧计时探针：只有 saves/perf_on 存在时才记录，正常游玩零开销。
//   step  = oPlatformAPI 的 Step → oCamera 的 End Step（Step 阶段）
//   draw  = 上面那个点 → Post-Draw 起点（整段 Draw 事件 + tile 图层）
//   comp  = Post-Draw 内部（最终合成）
//   begin = 首帧 Begin Step → oPlatformAPI Step（Begin Step 阶段）
//   pre   = 上一帧 Post-Draw 结束 → 首帧 Begin Step（只剩引擎收尾 + 交换缓冲）
//   frame = 整帧周期
// frame 减去 step+draw+comp+begin 就是"测不到的那部分"，也就是呈现/驱动侧的开销。
// 另加 saves/perf_notiles 可隐藏全部 tile 图层，用来单独计量 tile 渲染成本。
if (!variable_global_exists("ooPerfOn"))
{
    global.ooPerfOn = file_exists("perf_on");
    global.ooPerfFrame = 0;
    global.ooPerfPrev = 0;
    global.ooPerfAcc = 0;
    global.ooPerfAccN = 0;
    global.ooPerfStepAcc = 0;
    global.ooPerfDrawAcc = 0;
    global.ooPerfCompAcc = 0;
    global.ooPerfLog = "";
    global.ooPerfInfo = "";
    global.ooPerfDrawF = 0;
    global.ooPerfStep = 0;
    global.ooPerfT0 = 0;
    global.ooPerfT2 = 0;
    global.ooPerfT3 = 0;
    global.ooPerfRoom = -1;
    global.ooPerfBeginAcc = 0;
    global.ooPerfPreAcc = 0;
}

if (global.ooPerfOn)
{
    // 换房间时重做一次环境快照与开关
    if (room != global.ooPerfRoom)
    {
        global.ooPerfRoom = room;

        // 输出缩放倍数与各层分辨率，用来确认有没有白画多出来的像素
        var _ow = display_get_width();
        var _oh = display_get_height();
        if (!window_get_fullscreen())
        {
            _ow = window_get_width();
            _oh = window_get_height();
        }
        var _wsc = -1;
        var _filter = -1;
        if (instance_exists(oScreen))
        {
            _wsc = oScreen.windowScale;
            _filter = oScreen.isFilter;
        }
        var _info = "room=" + room_get_name(room) + " scale=" + string(min(_ow div 320, _oh div 240));
        _info += " filter=" + string(_filter);
        _info += " wsc=" + string(_wsc);
        _info += " disp=" + string(display_get_width()) + "x" + string(display_get_height());
        _info += " win=" + string(window_get_width()) + "x" + string(window_get_height());
        _info += " gui=" + string(display_get_gui_width()) + "x" + string(display_get_gui_height());
        _info += " full=" + string(window_get_fullscreen());
        var _lay = layer_get_all();
        _info += " layers=" + string(array_length(_lay));
        for (var _li = 0; _li < array_length(_lay); _li++)
        {
            var _lid = _lay[_li];
            _info += " [" + string(layer_get_name(_lid)) + ":" + string(layer_get_depth(_lid)) + "/" + string(layer_get_visible(_lid));
            var _tm = layer_tilemap_get_id(_lid);
            if (_tm != -1)
            {
                _info += "/tm" + string(tilemap_get_width(_tm)) + "x" + string(tilemap_get_height(_tm));
            }
            _info += "]";
        }
        global.ooPerfInfo = _info;

        if (file_exists("perf_notiles"))
        {
            for (var _ti = 0; _ti < array_length(_lay); _ti++)
            {
                if (layer_tilemap_get_id(_lay[_ti]) != -1)
                {
                    layer_set_visible(_lay[_ti], false);
                }
            }
        }
    }
}

if (global.ooPerfOn)
{
    var _now = get_timer();
    global.ooPerfFrame++;
    if (global.ooPerfPrev != 0)
    {
        global.ooPerfAcc += _now - global.ooPerfPrev;
        global.ooPerfAccN++;
        global.ooPerfStepAcc += global.ooPerfStep - global.ooPerfPrev;
        if (global.ooPerfT0 > global.ooPerfPrev && global.ooPerfT0 <= _now)
        {
            global.ooPerfBeginAcc += _now - global.ooPerfT0;
            if (global.ooPerfDrawF == global.ooPerfFrame - 1)
            {
                global.ooPerfPreAcc += global.ooPerfT0 - global.ooPerfT3;
                global.ooPerfDrawAcc += global.ooPerfT2 - global.ooPerfStep;
                global.ooPerfCompAcc += global.ooPerfT3 - global.ooPerfT2;
            }
        }
    }
    global.ooPerfPrev = _now;

    if ((global.ooPerfFrame mod 120) == 0 && global.ooPerfAccN > 0)
    {
        var _drawn = 0;
        with (all)
        {
            if (visible)
            {
                _drawn++;
            }
        }
        var _n = global.ooPerfAccN;
        var _avg = global.ooPerfAcc / _n;
        var _cnt = "";
        var _objs = [oPlayer, oPlayerBody, oBomb, oSpike, oCheckPoint, oKeyDoor, oKey, oKeyFether, oSeacretBreakWall, oBreakWall, oBreakWallMark, oPoisonWall, oPoisonBubble, oWarpDoor, oWarpDoorBodyPath, oWarpDoorBGBody, oWarpDoorWallBody, oTunnel, oEasterEggArea, oWallMap, oHeart, oAreaBgm, oBaseBgm, oBaseSwitchDoor, oSwitch, oTorch, oStreetLamp, oPandantLamp, oCrystalLamp, oBaseHazardWall, oDustDrawer, oBaseLightObject, oBoxCollision];
        var _names = ["player", "body", "bomb", "spike", "cp", "keydoor", "key", "feather", "secret", "breakwall", "mark", "poison", "bubble", "warp", "warppath", "warpbg", "warpwall", "tunnel", "egg", "wallmap", "heart", "areabgm", "basebgm", "switchdoor", "switch", "torch", "street", "pandant", "crystal", "hazard", "dust", "light", "boxcol"];
        for (var _oi = 0; _oi < array_length(_objs); _oi++)
        {
            var _c2 = instance_number(_objs[_oi]);
            if (_c2 > 0)
            {
                _cnt += " " + _names[_oi] + "=" + string(_c2);
            }
        }
        var _line = "f=" + string(global.ooPerfFrame);
        _line += " frame=" + string(_avg);
        _line += " fps=" + string(1000000 div _avg);
        _line += " pre=" + string(global.ooPerfPreAcc div _n);
        _line += " begin=" + string(global.ooPerfBeginAcc div _n);
        _line += " step=" + string(global.ooPerfStepAcc div _n);
        _line += " draw=" + string(global.ooPerfDrawAcc div _n);
        _line += " comp=" + string(global.ooPerfCompAcc div _n);
        _line += " n=" + string(instance_count);
        _line += " vis=" + string(_drawn);
        _line += " types:" + _cnt;
        global.ooPerfLog += _line + "\n";
        global.ooPerfAcc = 0;
        global.ooPerfAccN = 0;
        global.ooPerfStepAcc = 0;
        global.ooPerfBeginAcc = 0;
        global.ooPerfPreAcc = 0;
        global.ooPerfDrawAcc = 0;
        global.ooPerfCompAcc = 0;
        if (string_length(global.ooPerfLog) > 8000)
        {
            global.ooPerfLog = string_delete(global.ooPerfLog, 1, string_length(global.ooPerfLog) - 6000);
        }
        var _out = global.ooPerfInfo + "\n" + global.ooPerfLog;
        var _buf = buffer_create(string_byte_length(_out) + 128, buffer_grow, 1);
        buffer_write(_buf, buffer_string, _out);
        buffer_save(_buf, "perf.txt");
        buffer_delete(_buf);
    }
}
