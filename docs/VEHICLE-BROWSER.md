# Vehicle browser

Press **T** on foot to open the vehicle icon browser. Search by name or engine code, select Warden/Colonial/neutral, and choose Tanks, Boats, Planes, Trains, Field Guns, or Other. Double-click a vehicle, or select it and press Place.

The mesh ghost follows the terrain under the cursor. Hold **Q/E** to rotate continuously, or hold right mouse and move the cursor to aim the ghost's heading. Right-drag anchors its position until released; clicking without moving no longer adds a 15-degree step. Left-click places exactly one vehicle. Escape cancels and restores gameplay input. The browser and preview only poll while open. Icons are read from the local installed game archive; no extracted game icons are bundled. The catalog stores each icon's archive path and the browser finds it through the pak index when it opens, so game patches that reshuffle the pak do not break icons. After adding vehicles, run `python Native/vehicle-browser-icons.py` to fill their icon paths. Name colour shows the faction: blue Warden, green Colonial, white neutral.

Train ghosts snap to compatible large, small or crane track. Both bogies must have usable track. Red means the train cannot be placed there; move along the rail or choose another track. Native track traversal supports curved and connected track. After placement use Q to enter and W/S to drive a powered train. Wagons need a locomotive. Crane deployment remains a separate existing feature.

Console commands remain available: `foxvehicles [filter]` lists vehicles, `foxvehicle CODE [heading]` selects one, and Insert immediately spawns it at the cursor. Page Up/Down cycle selections. Console spawning does not open the placement preview or rail validator.

Vehicle previews use plain mesh actors with collision disabled. Actual vehicle construction, fuel, aircraft parts and equipment initialization only run after confirmation. Vehicle spawning is restricted to the standalone copied client. Ctrl+S/Ctrl+O save and restore these vehicles alongside buildings; Ctrl+Shift+S exports their Planner representations.

## Train coupling

With both cars stopped and their couplers close together on compatible track, point at the adjoining ends and press **Y**. The same key decouples an existing connection. When operating a train, Y can use the occupied car if the cursor does not hit another train. Coupling also creates the game's native cable chain between the coupler attachment points; decoupling removes it. This visual refresh runs on the coupling action, with cable motion handled by the engine. The native link/unlink operations preserve the game's train relationships and movement calculations; incompatible or moving cars can be rejected. Configure the key through `Hotkeys.TrainCoupling`.
