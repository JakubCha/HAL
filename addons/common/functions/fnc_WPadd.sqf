#include "..\script_component.hpp"
// Originally from nr6_hal/HAC_fnc.sqf (RYD_WPadd, line 599)

/**
 * @description Adds a configured waypoint to a group with full pathfinding support.
 *              Handles HQ Rush mode override, FlatLandNoRoad snap, vehicle flat-empty
 *              expansion, intermediate waypoint insertion via TerraCognita scoring,
 *              HOOK waypoint ammo-box attach, and pre-call of deleteWaypoint.
 * @param {Group|Array} _gp  Group to add waypoint to. Pass as [group] array to suppress
 *                           path-finding (e.g., intermediate waypoints from this function).
 * @param {Array}  _pos     Target position [x, y, z] or object (auto-cast)
 * @param {String} [Optional] Waypoint type (default "MOVE")
 * @param {String} [Optional] Behaviour (default "AWARE")
 * @param {String} [Optional] Combat mode (default "YELLOW")
 * @param {String} [Optional] Speed (default "NORMAL")
 * @param {Array}  [Optional] Statements [condition, onActivation]
 * @param {Boolean}[Optional] Show waypoint on map (default true)
 * @param {Number} [Optional] Completion radius — 0.01 = opt out of WPdel pre-call (default 0)
 * @param {Array}  [Optional] Timeout [min, mid, max] (default [0,0,0])
 * @param {String} [Optional] Formation override (default: current group formation)
 * @return {Array} Created waypoint [group, waypointIndex]
 */
private
    [
    "_HQ","_tp","_beh","_CM","_spd","_sts","_crr","_rds","_TO","_frm","_wp","_vh",
    "_topArr","_fFactor","_posX","_posY","_isWater","_wpn","_addedpath","_assVeh","_wps",
    "_isAir","_sPoint","_dst","_dstFirst","_mPoints","_num","_actDst","_angle","_mPoint",
    "_topPoints","_sPosX","_sPosY","_count","_friendly","_opt","_j","_samplePos","_sRoads","_lastDistance",
    "_dstCheck","_pfAll","_mpl","_frds","_TO2","_isFlat","_Sc","_posX","_posY"
    ];
params ["_gp","_pos"];
_pfAll = true;

if ((typeName _gp) == "ARRAY") then {_pfAll = false;_gp = _gp select 0};

_HQ = grpNull;

if not (isnil "LeaderHQ") then {if (_gp in ((group LeaderHQ) getVariable ["RydHQ_Friends",[]]) ) then {_HQ = (group LeaderHQ)}};
if not (isnil "LeaderHQB") then {if (_gp in ((group LeaderHQB) getVariable ["RydHQ_Friends",[]]) ) then {_HQ = (group LeaderHQB)}};
if not (isnil "LeaderHQC") then {if (_gp in ((group LeaderHQC) getVariable ["RydHQ_Friends",[]]) ) then {_HQ = (group LeaderHQC)}};
if not (isnil "LeaderHQD") then {if (_gp in ((group LeaderHQD) getVariable ["RydHQ_Friends",[]]) ) then {_HQ = (group LeaderHQD)}};
if not (isnil "LeaderHQE") then {if (_gp in ((group LeaderHQE) getVariable ["RydHQ_Friends",[]]) ) then {_HQ = (group LeaderHQE)}};
if not (isnil "LeaderHQF") then {if (_gp in ((group LeaderHQF) getVariable ["RydHQ_Friends",[]]) ) then {_HQ = (group LeaderHQF)}};
if not (isnil "LeaderHQG") then {if (_gp in ((group LeaderHQG) getVariable ["RydHQ_Friends",[]]) ) then {_HQ = (group LeaderHQG)}};
if not (isnil "LeaderHQH") then {if (_gp in ((group LeaderHQH) getVariable ["RydHQ_Friends",[]]) ) then {_HQ = (group LeaderHQH)}};

_tp = "MOVE";
if ((count _this) > 2) then {_tp = _this select 2};

_beh = "AWARE";
if ((count _this) > 3) then {_beh = _this select 3};

_CM = "YELLOW";
if ((count _this) > 4) then {_CM = _this select 4};

_spd = "NORMAL";
if ((count _this) > 5) then {_spd = _this select 5};

if (_HQ getVariable ["RydHQ_Rush",false]) then
    {
    if (_spd == "LIMITED") then
        {
        _spd = "NORMAL";
        };

    if (_beh == "SAFE") then
        {
        _beh = "AWARE";
        }
    };

_sts = ["true","deletewaypoint [(group this), 0]"];
if ((count _this) > 6) then {_sts = _this select 6};

_crr = true;
if ((count _this) > 7) then {_crr = _this select 7};

_rds = 0;
if ((count _this) > 8) then {_rds = _this select 8};

_TO = [0,0,0];
if ((count _this) > 9) then {_TO = _this select 9};

_frm = formation _gp;
if ((count _this) > 10) then {_frm = _this select 10};

if ((typeName _pos) == "OBJECT") then {_pos = position _pos};

if (isNull _gp) exitWith {diag_log format ["wp error group: %1 type: %3 pos: %2",_gp,_pos,typeOf (vehicle (leader _gp))]};
if not ((typename _pos == "ARRAY")) exitWith {diag_log format ["wp error group: %1 typ: %3 pos: %2",_gp,_pos,typeOf (vehicle (leader _gp))]};
if ((count _pos) < 2) exitWith {diag_log format ["wp error group: %1 type: %3 pos: %2",_gp,_pos,typeOf (vehicle (leader _gp))]};
if ((_pos select 0) == 0) exitWith {diag_log format ["wp error group: %1 type: %3 pos: %2",_gp,_pos,typeOf (vehicle (leader _gp))]};

if (isNil "_pos") exitWith {diag_log format ["wp error group: %1 type: %3 pos: %2",_gp,_pos,typeOf (vehicle (leader _gp))]};

_addedpath = false;

if (isPlayer (leader _gp)) then {_pfAll = false};

if not (_rds == 0.01) then {[_gp] call FUNC(deleteWaypoint)};

_frds = floor _rds;
if (_frds == _rds) then
    {
    _pos = [_pos,50] call FUNC(flatLandNoRoad);
    }
else
    {
    _rds = 0
    };

private _assVehLeader = assignedVehicle (leader _gp);
if (!(isNull (_assVehLeader)) && {_gp == (group _assVehLeader)}) then {
    if !((_assVehLeader) isKindOf "Air") then {

        _Sc = 50;
        _pos params ["_posX","_posY"];

        while {_Sc <= 400} do
        {
        _isFlat = _pos isFlatEmpty [10,_Sc,1.5,10,0,false,objNull];

        if ((count _isFlat) > 1) exitWith
            {
            _isFlat params ["_posX","_posY"];
            };

        _Sc = _Sc + 50;
        };

        if (_posX > 0) then {_pos = [_posX,_posY,0]};
    };
};

if ((RydxHQ_PathFinding > 0) and (_pfAll)) then
    {
    if (isNull _assVeh) then
        {
            {
            _vh = assignedVehicle _x;
            if not (isNull _vh) exitWith {_assVeh = _vh};
            _vh = vehicle _x;
            if not (_vh == _x) exitWith {_assVeh = _vh}
            }
        foreach (units _gp)
        };

    if not (isNull _assVeh) exitWith {};//!

    _isAir = false;
    if not (isNull _assVeh) then
        {
        if (_assVeh isKindOf "Air") then {_isAir = true}
        };

    if not (_isAir) then
        {
        _sPoint = getPosATL (vehicle (leader _gp));

        _wps = waypoints _gp;

        if not ((count _wps) == 0) then
            {
            _sPoint = waypointPosition (_wps select ((count _wps) - 1))
            };

        _dst = _sPoint distance _pos;

        _lastDistance = _dst;

        if (_dst > RydxHQ_PathFinding) then
            {
            _dstFirst = _dst;
            _mPoints = [];

            while {(_dst > RydxHQ_PathFinding)} do
                {
                _dst = floor (_dst/2)
                };

            _dst = _dst * 2;

            _num = floor (_dstFirst/_dst);

            if (_num >= 2) then
                {
                _actDst = 0;
                _angle = [_sPoint,_pos,0] call FUNC(angleTowards);

                for "_i" from 1 to _num do
                    {
                    _actDst = _actDst + _dst;
                    _mPoint = [_sPoint,_angle,_actDst] call FUNC(positionTowards2D);
                    _mPoints pushBack _mPoint;
                    };

                _topPoints = [];

                    {
                    _x params ["_sPosX","_sPosY"];

                    _count = 10;

                    _friendly = -1000000;
                    _opt = _x;
                    _samplePos = _x;
                    _mpl = 1.5;

                    for "_i" from 1 to _count do
                        {
                        _samplePos = [_sPosX + ((random (RydxHQ_PathFinding * _mpl)) - ((RydxHQ_PathFinding * _mpl)/2)),_sPosY + ((random (RydxHQ_PathFinding * _mpl)) - ((RydxHQ_PathFinding * _mpl)/2))];

                        _topArr = [_samplePos,1] call FUNC(terraCognita);
                        _topArr params ["_sUrban","_sForest","_sHills","_sFlat","_sSea","_sGr"];

                        _sUrban = round (_sUrban*100);
                        _sForest = round (_sForest*100);
                        _sHills = round (_sHills*100);
                        _sFlat = round (_sFlat*100);
                        _sSea = round (_sSea*100);
                        _sGr = round _sGr;

                        _sRoads = count (_samplePos nearRoads 100);

                        _fFactor = _sUrban + _sForest + _sGr - _sFlat - _sHills;

                        if (not (isNull _assVeh) and (_assVeh isKindOf "LandVehicle")) then
                            {
                            _fFactor = _sFlat + _sHills + _sRoads - _sUrban - _sForest - _sGr;
                            };

                        if (_fFactor > _friendly) then
                            {
                            _opt = _samplePos;
                            _friendly = _fFactor;
                            };
                        };
                    _opt params ["_posX","_posY"];

                    _isWater = surfaceIsWater [_posX,_posY];

                    _dstCheck = [_posX,_posY] distance _pos;

                    if ((not (_isWater)) and (true)) then
                        {
                        _topPoints pushBack [_posX,_posY,0];
                        _lastDistance = _dstCheck;
                        };
                    }
                foreach _mPoints;

                if ((count _topPoints) > 0) then
                    {
                    _wpn = 0;
                    _TO2 = [0,0,0];
                    if (RydHQ_Rush) then
                        {
                        if (_spd in ["NORMAL"]) then
                            {
                            _TO2 = [15,20,25];
                            };
                        };

                        {
                        //if (RydBB_Debug) then {_j = [_x,_gp,(str (random 1000)),"ColorPink","ICON","mil_dot",(str _wpn),"",[0.25,0.25]] call FUNC(mark)};

                        _wpn = _wpn + 1;
                        _wp = _gp addWaypoint [_x, 0];
                        _wp setWaypointType "MOVE";

                        if (_foreachIndex == 0) then
                            {
                            _wp setWaypointBehaviour _beh;
                            _wp setWaypointCombatMode _CM;
                            _wp setWaypointSpeed _spd;
                            _wp setWaypointFormation _frm;
                            };

                        _wp setWaypointStatements ["true","deletewaypoint [(group this), 0]"];
                        _wp setWaypointTimeout _TO2;
                        if ((_crr) and (_wpn == 1)) then {_gp setCurrentWaypoint _wp};
                        }
                    foreach _topPoints;
                    };

                _addedpath = true;
                };
            };
        };
    };

_wp = _gp addWaypoint [_pos, _rds];
_wp setWaypointType _tp;
if ((_tp == "HOOK") and not (isNull (_gp getVariable ["AmmBox" + (str _gp),objNull]))) then {_wp waypointAttachVehicle (_gp getVariable ["AmmBox" + (str _gp),objNull]);_gp setVariable ["AmmBox" + (str _gp),objNull]};
_wp setWaypointStatements _sts;
_wp setWaypointTimeout _TO;

if not (_addedpath) then
    {
    _wp setWaypointBehaviour _beh;
    _wp setWaypointCombatMode _CM;
    _wp setWaypointSpeed _spd;
    _wp setWaypointFormation _frm;

    if (_crr) then
        {
        _gp setCurrentWaypoint _wp;
        };
    };
_wp
