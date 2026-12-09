"""The twelve endgame bosses.

Each is sculpted with the kit in sculpt.py (a height field of many overlapping pieces, lit once and
shaded into palette ramps) and exported as separately pivoted layers for the engine's rig. Ten follow
the reference paintings; the Rootmother and the Storm Herald fill the two months the references
skipped, and the thirteenth is the King himself. The models live in bosses_a.py to bosses_e.py.
"""
import bosses_a
import bosses_b
import bosses_c
import bosses_d
import bosses_e
import sculpt


def build():
    for fn in (bosses_a.white_death, bosses_b.mountain_maw, bosses_b.last_titan, bosses_b.bell_keeper,
               bosses_c.sun_tyrant, bosses_c.world_eater, bosses_c.crimson_wyrm, bosses_c.abyssal_eye,
               bosses_d.seraph, bosses_d.thousand_handed, bosses_d.rootmother, bosses_d.storm_herald, bosses_e.hollow_king):
        fn()
    return sculpt.RIGS
