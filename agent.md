Build a complete, playable single-screen 2D puzzle-platformer prototype in Godot GDScript around the concept of "Death as a Resource".

CORE MECHANICS:
1. Player Controller:
   - Left/Right movement, Jump, and a "Self-Destruct" key (R).
   - Crisp, responsive 2D platforming physics.

2. Corpse / Echo Mechanics:
   - When the player touches a hazard (spikes) or presses Self-Destruct, the current player instance dies on the spot and leaves behind a solid Corpse node.
   - The Corpse acts as a rigid 2D physics body/platform: the player can jump on it, push it, and use it to block hazards (like a laser beam or spike pit).
   - Immediately respawn a new player character at the level spawn point upon death.

3. Corpse Limit & Queue:
   - Maximum allowed corpses on screen at once: 3.
   - If the player dies while 3 corpses already exist, automatically destroy the OLDEST corpse (FIFO queue) before spawning the new one. Visually tint corpses to indicate age (e.g., freshest is solid gray, oldest is cracked/faded).

4. Level Elements:
   - Hazards: Static spikes (instant death on contact) and a continuous horizontal Laser Beam (instant death, but blocked if a Corpse sits in front of it).
   - Interactive: A Weighted Pressure Switch that stays activated only while a Player or Corpse sits on top of it.
   - Goal: A Level Exit Door that unlocks only when the Pressure Switch is held down.

5. Structure:
   - Build 2 sample puzzle rooms to demonstrate the mechanics:
     - Level 1: A wide spike gap requiring 2-3 corpses dropped into the pit to build a bridge.
     - Level 2: A room with a laser blocking the door and a pressure plate on a ledge; requires using a corpse to block the laser and another on the plate.
   - Keep visuals minimalist (colored shapes/colored CollisionShapes are fine). Prioritize tight game logic, fast respawns, and clean state management.
