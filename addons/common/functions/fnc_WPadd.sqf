#include "..\script_component.hpp"
// Originally from nr6_hal/HAC_fnc.sqf (RYD_WPadd)

/**
 * @description Adds a configured waypoint to a group.
 * @param {Group} Group to add waypoint to
 * @param {Array} Position [x, y, z]
 * @param {String} Waypoint type (MOVE, HOLD, CYCLE, SAD, ...)
 * @param {String} Behaviour (AWARE, COMBAT, SAFE, ...)
 * @param {String} Combat mode (RED, YELLOW, GREEN, BLUE, WHITE)
 * @param {String} Speed (FULL, NORMAL, LIMITED)
 * @param {Array} Statements [condition, onActivation]
 * @param {Boolean} Show waypoint on map
 * @param {Number} Completion radius in metres
 * @param {Array} [Optional] Timeout [min, mid, max]
 * @param {String} [Optional] Formation (NO CHANGE, FILE, DIAMOND, ...)
 * @return {Array} Created waypoint [group, waypointIndex]
 */
// Accept either a group directly or a legacy [group] array-wrapped call site.
private _rawGroup = _this param [0, grpNull];
private _group = if (_rawGroup isEqualType []) then { _rawGroup param [0, grpNull] } else { _rawGroup };

params [
    "",
    ["_pos", [0, 0, 0]],
    ["_type", "MOVE", [""]],
    ["_behaviour", "AWARE", [""]],
    ["_combatMode", "YELLOW", [""]],
    ["_speed", "NORMAL", [""]],
    ["_statements", ["true", ""], [[]]],
    ["_show", false, [false]],
    ["_completionRadius", 0, [0]],
    ["_timeout", [0, 0, 0], [[]]],
    ["_formation", "NO CHANGE", [""]]
];

if (isNull _group) exitWith { [] };

private _wp = _group addWaypoint [_pos, 0];

_wp setWaypointType _type;
_wp setWaypointBehaviour _behaviour;
_wp setWaypointCombatMode _combatMode;
_wp setWaypointSpeed _speed;
_wp setWaypointStatements _statements;
_wp setWaypointVisible _show;
_wp setWaypointCompletionRadius _completionRadius;
_wp setWaypointTimeout _timeout;
_wp setWaypointFormation _formation;

_wp
