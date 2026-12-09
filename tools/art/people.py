"""Townsfolk. People are not all different: there is a small wardrobe of looks and they share it.

Each of the eight hub towns has five looks in its own style of dress (a man, a woman, an elder, a
youth and a guard of the watch): 40 sheets, named folk_<town>_<kind>. Three more are shared by the
whole world, so a trade is recognisable wherever you are: folk_scout, folk_smith and folk_merchant.
With Brindlewick's nine originals from chars.py that makes 52 people sheets in the whole game. Who
wears which look is decided in the game's data (data/world.gd HUBS, data/folk.gd), not here.
"""
from PIL import Image

import chars
from chars import FH, FW, HURT, OX, OY, frames_idle, frames_run, humanoid
from px import C, ground, outline, ramp, sheet

BROWN, BLACK, BLOND, GINGER = (ramp("463b36", "7c634f", "a87755"), ramp("082230", "1b3740", "2c4038"),
                               ramp("a87755", "f5af51", "fede5e"), ramp("78313c", "c1523c", "f89646"))
GREY = ramp("8b8b89", "b1b3b4", "e4e1df")
WHITE = ramp("b1b3b4", "e4e1df", "fbf7ee")
FAIR, TAN, UMBER, PALE = chars.SKIN, ramp("7c634f", "a87755", "e0a193"), ramp("463b36", "7c634f", "a87755"), ramp("e0a193", "ecd5c0", "f5e7c3")
LEATHER = ramp("463b36", "7c634f", "a87755")
SLATE = ramp("3f3d54", "57575d", "6e7980")


def R(t):
    return ramp(*t)


## How each town dresses. cloth: [man, woman, youth, trim]; rich: what its elders wear.
## man / woman / kid: what sets them apart there (headgear, hair). elder / youth: "m" or "f".
## guard: the watch's helm, armour and weapon.
TOWNS = {
    "aurelle": dict(cloth=[("2f4671", "4b6797", "83a2cd"), ("78313c", "b63a49", "f06376"), ("847d40", "b5ae5e", "faeda0"), ("3f3d54", "4c589e", "818dc6")],
                    rich=("5c3e54", "6d63c6", "c7a3d9"), skin=(FAIR, PALE), elder="m", youth="m",
                    man=dict(hat="cap", hair=BROWN), woman=dict(hair=BLOND), kid=dict(hair=GINGER),
                    guard=dict(head="great", armor=("6e7980", "b1b3b4", "e4e1df"), tabard=("2f4671", "4b6797", "83a2cd"), weapon="halberd", plume=("78313c", "b63a49", "f06376"))),
    "hrimhold": dict(cloth=[("2f4671", "4b6797", "83a2cd"), ("57575d", "8b8b89", "b1b3b4"), ("244967", "2d648d", "70b3e4"), ("463b36", "7c634f", "a87755")],
                     rich=("78313c", "b63a49", "f06376"), skin=(PALE, FAIR), elder="f", youth="f", fur=True,
                     man=dict(head="fur", hair=BLOND), woman=dict(hair=BLOND, hat="band"), kid=dict(hair=GINGER),
                     guard=dict(head="horned", armor=("3f3d54", "6e7980", "b1b3b4"), weapon="axe")),
    "tal_oasis": dict(cloth=[("a87755", "e3c48e", "f5e7c3"), ("2f7e92", "3ea0af", "b4dbdd"), ("b1b3b4", "e4e1df", "fbf7ee"), ("78313c", "b63a49", "f06376")],
                      rich=("847d40", "f5af51", "fede5e"), skin=(TAN, UMBER), elder="f", youth="m", robes=True,
                      man=dict(head="turban", hair=BLACK), woman=dict(hair=BLACK, hat="band"), kid=dict(hair=BLACK),
                      guard=dict(head="turban", armor=("a87755", "e3c48e", "f5e7c3"), weapon="scimitar", cape=("78313c", "b63a49", "f06376"))),
    "deepforge": dict(cloth=[("2e5c69", "2f7e92", "3ea0af"), ("595d42", "847d40", "b5ae5e"), ("463b36", "7c634f", "a87755"), ("3f3d54", "57575d", "8b8b89")],
                      rich=("7c634f", "f5af51", "faeda0"), skin=(FAIR, TAN), elder="m", youth="f", stocky=True,
                      man=dict(head="miner", hair=GINGER), woman=dict(hair=GINGER, hat="band"), kid=dict(hair=BROWN),
                      guard=dict(head="miner", armor=("3f3d54", "57575d", "8b8b89"), weapon="hammer", hair=BROWN)),
    "skyhaven": dict(cloth=[("2d648d", "418dc1", "70b3e4"), ("a2b9dd", "d6dfeb", "fbf7ee"), ("b5ae5e", "faeda0", "f5e7c3"), ("418dc1", "9ac9e5", "bbd2e8")],
                     rich=("2f4671", "4b6797", "c2d9fa"), skin=(PALE, FAIR), elder="f", youth="f",
                     man=dict(hat="cap", hair=BLACK), woman=dict(hair=BLOND, wings=True), kid=dict(hair=BLOND, hat="band"),
                     guard=dict(head="winged", armor=("83a2cd", "c2d9fa", "fbf7ee"), weapon="spear", cape=("2d648d", "418dc1", "70b3e4"))),
    "astral_court": dict(cloth=[("b5ae5e", "faeda0", "fbf7ee"), ("818dc6", "c7a3d9", "fbf7ee"), ("b5abc0", "ecd5c0", "fbf7ee"), ("e3c48e", "f5e7c3", "fbf7ee")],
                         rich=("f5af51", "fede5e", "fbf7ee"), skin=(PALE, PALE), elder="m", youth="m", robes=True,
                         man=dict(head="mitre", hair=BLOND), woman=dict(hair=GREY, wings=True), kid=dict(hair=BLOND, wings=True),
                         guard=dict(head="halo", armor=("e3c48e", "f5e7c3", "fbf7ee"), weapon="halberd", tabard=("f5af51", "fede5e", "faeda0"))),
    "brimhold": dict(cloth=[("463b36", "7c634f", "a87755"), ("421c2b", "78313c", "c1523c"), ("3f3d54", "57575d", "8b8b89"), ("5c3e54", "78313c", "b63a49")],
                     rich=("78313c", "c1523c", "f89646"), skin=(UMBER, TAN), elder="f", youth="m",
                     man=dict(head="bandana", hair=BLACK), woman=dict(hair=BLACK, hat="band"), kid=dict(hair=BROWN),
                     guard=dict(head="flame", armor=("3f3d54", "57575d", "8b8b89"), weapon="mace", tabard=("421c2b", "78313c", "c1523c"))),
    "last_lantern": dict(cloth=[("2c4038", "4c7063", "92afa0"), ("3f3d54", "4c589e", "818dc6"), ("1f4b4c", "2e5c69", "3ea0af"), ("1b3740", "3f3d54", "5c3e54")],
                         rich=("3f3d54", "6d63c6", "c7a3d9"), skin=(PALE, PALE), elder="m", youth="f", robes=True,
                         man=dict(head="brim", hair=BLACK), woman=dict(head="cloak", hair=GINGER), kid=dict(hair=GINGER),
                         guard=dict(head="cowl", armor=("1b3740", "3f3d54", "5c3e54"), weapon="spear", cape=("031a39", "13304b", "2f4671"))),
}
KINDS = ["man", "woman", "elder", "youth", "guard"]


def look(town, kind):
    """Returns (style for the humanoid rig, how they carry what they hold)."""
    T = TOWNS[town]
    cloth = [R(c) for c in T["cloth"]]
    st = dict(head="bare", limb=5, arm=4, skin=T["skin"][0], scarf=cloth[3], hat_col=cloth[3])
    carry = {}
    if T.get("stocky"):
        st.update(limb=6, arm=5, bulk=1)
    if T.get("fur"):
        st["fur"] = chars.FUR
    if kind == "guard":
        g = T["guard"]
        st.update(head=g["head"], armor=R(g["armor"]), weapon=g["weapon"], pauldron=True, limb=6, arm=5, bulk=1, eye=C("fede5e"), hair=g.get("hair", GREY))
        for key in ("tabard", "cape", "plume"):
            if key in g:
                st[key] = R(g[key])
        carry = dict(sw=172) if g["weapon"] in ("spear", "halberd") else dict(sw={"axe": 150, "mace": 150, "hammer": 112}.get(g["weapon"], 20))
    elif kind == "man":
        st.update(armor=cloth[0], legs=LEATHER, **T["man"])
        if T.get("robes"):
            st["robe"] = 12
    elif kind == "woman":
        st.update(armor=cloth[1], robe=16, long_hair=True, skin=T["skin"][1], legs=cloth[1], **T["woman"])
        if st.pop("wings", False):
            st["wings"] = WHITE
    elif kind == "elder":
        st.update(armor=R(T["rich"]), robe=17, weapon="staff", hair=GREY if T["elder"] == "m" else WHITE, long_hair=T["elder"] == "f",
                  beard=T["elder"] == "m", skin=T["skin"][1 if T["elder"] == "f" else 0])
        carry = dict(lean=7)
    else:   # youth: slighter, bare-headed, brighter
        st.update(armor=cloth[2], legs=cloth[3] if T["youth"] == "m" else cloth[2], limb=4, arm=3, bulk=0, long_hair=T["youth"] == "f", **T["kid"])
        if T["youth"] == "f":
            st["robe"] = 11
        if st.pop("wings", False):
            st["wings"] = WHITE
        st.pop("fur", None)
    return st, carry


def person(name, st, carry):
    hold = lambda poses: [humanoid(dict(p, **carry), st) for p in poses]
    hurt0 = humanoid(dict(HURT[0], **carry), st, do_outline=False)
    death = [outline(ground(hurt0.rotate(a, resample=Image.NEAREST, center=(OX, OY - 6)), OY)) for a in (0, 28, 58, 90, 90)]
    rows = [("idle", hold(frames_idle()), 4, True), ("run", hold(frames_run(22, 4, 34)), 7, True),
            ("hurt", hold(HURT), 8, False), ("death", death, 8, False)]
    sheet(name, rows, FW, FH, OX, OY, {"hip": chars.HIP_H}, folder="people")


def build():
    for town in TOWNS:
        for kind in KINDS:
            st, carry = look(town, kind)
            person("folk_%s_%s" % (town, kind), st, carry)
    # the scouts who camp outside the boss gates all wear the same travelling green
    person("folk_scout", dict(head="cloak", armor=ramp("2c4038", "3e5a50", "608a6c"), cape=ramp("1b3740", "2c4038", "3e5a50"), legs=LEATHER,
                              weapon="bow", hair=BROWN, skin=FAIR, limb=5, arm=4), {})
    # every town's smith: leather apron, bare arms, a hammer
    person("folk_smith", dict(head="bare", armor=ramp("3f3d54", "57575d", "8b8b89"), tabard=LEATHER, sleeve=TAN, skin=TAN, legs=SLATE, weapon="hammer",
                              hair=BLACK, beard=True, hat="band", limb=6, arm=5, bulk=1), dict(sw=12))
    # every town's merchant: a good coat, a sash and a feathered cap
    person("folk_merchant", dict(head="bare", armor=ramp("5c3e54", "6d63c6", "c7a3d9"), tabard=ramp("847d40", "f5af51", "fede5e"), cape=ramp("3f3d54", "4c589e", "818dc6"),
                                 legs=SLATE, hair=GINGER, long_hair=True, skin=FAIR, hat="cap", hat_col=ramp("847d40", "f5af51", "fede5e"), limb=5, arm=4), {})
    return len(TOWNS) * len(KINDS) + 3
