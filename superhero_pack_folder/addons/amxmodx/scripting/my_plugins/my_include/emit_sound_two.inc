#if defined emit_sound_two_inc
  #endinput
#endif
#define emit_sound_two_inc


/*
* id - Player index which play the sound.
* receiver - Player index which receives the sound.
* channel - Channel
* sample - Sample sound
* volume - Volume sound
* attn - Attenuation
* pitch - Pitch sound
* origin - Coordinates play the sound if "id" equal 0 (worldspawn)
*/

native bool:rh_emit_sound2(const entity, const recipient, const channel, const sample[], Float:vol = 1.0, Float:attn = 0.3, const flags = 0, const pitch = 100, emitFlags = 0, const Float:origin[3] = {0.0,0.0,0.0});
