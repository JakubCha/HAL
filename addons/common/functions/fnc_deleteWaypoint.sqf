#include "..\script_component.hpp"
// Originally from nr6_hal/HAC_fnc.sqf (RYD_WPdel, line 113)

/**
 * @description Deletes all waypoints from a group, then inserts a single MOVE waypoint
 *              at the group leader's current position (so the group holds in place rather
 *              than being left with zero waypoints).
 * @param {Group} _gp Group whose waypoints should be cleared
 * @return {Nothing}
 */
private ["_count"];
params ["_gp"];

if (isNil "_gp") exitWith {};
if (isNull _gp) exitWith {};

_count = (count (waypoints _gp));

if (_count == 0) exitWith {};
{deleteWaypoint _x} forEachReversed waypoints _gp;
_gp addWaypoint [position (vehicle (leader _gp)), 0];
