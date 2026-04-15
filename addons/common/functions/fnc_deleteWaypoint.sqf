#include "..\script_component.hpp"
// Originally from nr6_hal/HAC_fnc.sqf (RYD_DeleteWP)

/**
 * @description Deletes all waypoints from a group.
 * @param {Group} Group whose waypoints should be deleted
 * @return {Nothing}
 */
params [["_group", grpNull, [grpNull]]];

[_group] call CBA_fnc_clearWaypoints;
