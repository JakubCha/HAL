#include "..\script_component.hpp"
// Originally from nr6_hal/HAC_fnc.sqf (RYD_RandomAround)
// Note: the canonical migrated form of this function is fnc_positionAround.sqf.
// This entry point exists for call sites that reference FUNC(randomAround) directly.

/**
 * @description Returns a random position within given radius of a center point.
 * @param {Array} Center position [x, y] or [x, y, z]
 * @param {Number} Radius
 * @return {Array} Random position [x, y, 0]
 */
params [["_center", [0, 0, 0], [[]]], ["_radius", 0, [0]]];

[_center, _radius] call FUNC(positionAround)
