"""Characters: a posable humanoid rig (knight, enemies, villagers), horse, slimes, wisp."""
import math

from PIL import Image, ImageDraw

from px import C, Mask, add, darker, ground, ipt, mix, outline, put, ramp, shade, sheet, vec

FW, FH, OX, OY = 96, 80, 48, 76
THIGH, SHIN, FOOT, TORSO, UARM, FARM = 11, 11, 3, 17, 8, 8
HIP_H = THIGH + SHIN + FOOT

STEEL = ramp("3b4a63", "7d8fa8", "c8d6e6")
SKIN = ramp("a86a4a", "e0a47a", "f6cba0")


def humanoid(pose, st, do_outline=True):
    g = lambda k, d=0: pose.get(k, d)
    size = (FW, FH)
    lean = g("lean")
    hip = (0.0, 0.0)

    def leg(th, kb):
        knee = add(hip, vec(th, THIGH))
        return knee, add(knee, vec(th - kb, SHIN))

    kF, aF = leg(g("tf"), g("kf"))
    kB, aB = leg(g("tb"), g("kb"))
    if g("air"):
        off = (OX + g("dx"), OY - HIP_H + g("dy"))
    else:
        off = (OX + g("dx"), OY - (max(aF[1], aB[1]) + FOOT))
    P = lambda p: (p[0] + off[0], p[1] + off[1])

    up = vec(180 - lean)
    fw = vec(90 - lean)
    sh = add(hip, (up[0] * TORSO, up[1] * TORSO + g("breath")))
    hd = add(sh, vec(180 - lean * 0.6, 8))
    hd = (hd[0] + 1, hd[1])
    shj = add(sh, (0, 3))

    def arm(ua, eb):
        el = add(shj, vec(ua, UARM))
        return el, add(el, vec(ua + eb, FARM))

    eF, hF = arm(g("af"), g("ef"))
    eB, hB = arm(g("ab"), g("eb"))

    body = st["armor"]
    legs = st.get("legs", body)
    sleeve = st.get("sleeve", body)
    lw = st.get("limb", 5)
    aw = st.get("arm", lw - 1)
    bulk = st.get("bulk", 0)
    img = Image.new("RGBA", size)

    def foot(m, ank):
        a = ipt(P(ank))
        m.rect(a[0] - lw // 2, a[1] - 1, a[0] + lw // 2 + 2, a[1] + FOOT - 1)

    # far arm
    m = Mask(size); m.limb(P(shj), P(eB), aw); m.limb(P(eB), P(hB), aw)
    put(img, m, darker(sleeve))
    # shield slung on the back
    if st.get("shield") and not g("noshield"):
        c = ipt(P(add(add(hip, (up[0] * 9, up[1] * 9)), (-fw[0] * 6, -fw[1] * 6))))
        m = Mask(size); m.ellipse(c[0] - 6 - bulk, c[1] - 10, c[0] + 4, c[1] + 11)
        put(img, m, st["shield"])
    # far leg
    if st.get("nolegs"):
        s_ = g("cloth", 0)
        m = Mask(size)
        m.poly([P(add(hip, (-5, -2))), P(add(hip, (5, -2))), P(add(hip, (4 + s_, 10))), P(add(hip, (1, 6))), P(add(hip, (-1 + s_, 16))),
                P(add(hip, (-4, 8))), P(add(hip, (-8 + s_, 13)))])
        put(img, m, darker(body))
    elif not g("nobackleg"):
        m = Mask(size); m.limb(P(hip), P(kB), lw); m.limb(P(kB), P(aB), lw - 1); foot(m, aB)
        put(img, m, darker(legs))
    # plume / long hair goes behind the head
    hx, hy = ipt(P(hd))
    if st.get("plume"):
        s = g("plume", 0)
        m = Mask(size)
        m.poly([(hx - 1, hy - 7), (hx + 2, hy - 9), (hx - 4, hy - 12), (hx - 10, hy - 9 + s), (hx - 13, hy - 2 + s), (hx - 8, hy - 5)])
        put(img, m, st["plume"])
    # things worn on the back
    if st.get("cape"):
        s_ = g("cloth", 0)
        m = Mask(size)
        m.poly([P(add(sh, (-fw[0] * 5, -fw[1] * 5))), P(add(sh, (fw[0] * 2, fw[1] * 2))), P(add(hip, (-2 + s_, 12))), P(add(hip, (-12 + s_ * 2, 15)))])
        put(img, m, st["cape"])
    if st.get("wings"):
        f_ = g("plume", 0) * 2
        b_ = P(add(sh, (-fw[0] * 3, -fw[1] * 3)))
        m = Mask(size)
        m.poly([b_, (b_[0] - 13, b_[1] - 12 + f_), (b_[0] - 19, b_[1] - 2 + f_), (b_[0] - 13, b_[1] + 1), (b_[0] - 15, b_[1] + 8), (b_[0] - 8, b_[1] + 7), (b_[0] - 2, b_[1] + 9)])
        put(img, m, st["wings"])
    # torso
    m = Mask(size)
    wb, wc = 4 + bulk, 5 + bulk
    pts = [add(hip, (-fw[0] * wb, -fw[1] * wb + 1)), add(hip, (fw[0] * wb, fw[1] * wb + 1)),
           add(sh, (fw[0] * (wc + 1), fw[1] * (wc + 1))), add(sh, (-fw[0] * wc, -fw[1] * wc))]
    m.poly([P(p) for p in pts])
    m.circle(P(add(sh, (up[0] * -2, up[1] * -2))), wc)
    put(img, m, body)
    if st.get("ribs"):
        d = ImageDraw.Draw(img)
        for t_ in (0.22, 0.42, 0.62, 0.82):
            c_ = P((hip[0] + (sh[0] - hip[0]) * t_, hip[1] + (sh[1] - hip[1]) * t_))
            d.line([ipt((c_[0] - fw[0] * 3, c_[1] - fw[1] * 3)), ipt((c_[0] + fw[0] * 4, c_[1] + fw[1] * 4))], fill=st["ribs"])
    if st.get("fur"):
        m = Mask(size)
        for k_ in (-5, -2, 1, 4):
            m.circle(P(add(sh, (fw[0] * k_, fw[1] * k_ + 1))), 2.5)
        put(img, m, st["fur"])
    if st.get("robe"):
        r = st["robe"]
        m = Mask(size)
        m.poly([P(add(hip, (-4, -1))), P(add(hip, (4, -1))), P(add(hip, (6, r))), P(add(hip, (-6, r)))])
        put(img, m, body)
    # near leg
    if not st.get("nolegs"):
        m = Mask(size); m.limb(P(hip), P(kF), lw); m.limb(P(kF), P(aF), lw - 1); foot(m, aF)
        put(img, m, legs)
    # tabard + belt
    if st.get("tabard"):
        s = g("cloth", 0)
        m = Mask(size)
        m.poly([P(add(hip, (-wb, -2))), P(add(hip, (wb, -2))), P(add(hip, (wb - 1 + s, 10))), P(add(hip, (-wb + 1 + s, 13)))])
        put(img, m, st["tabard"])
        d = ImageDraw.Draw(img)
        b0, b1 = ipt(P(add(hip, (-fw[0] * wb, -fw[1] * wb - 2)))), ipt(P(add(hip, (fw[0] * wb, fw[1] * wb - 2))))
        d.line([b0, b1], fill=C("3a2a22"), width=2)
    # head
    d = ImageDraw.Draw(img)
    kind = st["head"]
    if kind == "great":
        m = Mask(size); m.rect(hx - 6, hy - 8, hx + 5, hy + 5)
        put(img, m, body)
        d = ImageDraw.Draw(img)
        d.line([(hx, hy - 1), (hx + 5, hy - 1)], fill=C("161a26"))
        d.line([(hx + 2, hy - 7), (hx + 2, hy - 2)], fill=body[2])
        for px in ((hx + 2, hy + 2), (hx + 4, hy + 2), (hx + 3, hy + 4)):
            d.point(px, fill=body[0])
    elif kind == "kettle":
        m = Mask(size); m.rect(hx - 4, hy, hx + 4, hy + 5)
        put(img, m, ramp("1c1820", "2e2630", "40363e"))
        m = Mask(size); m.ellipse(hx - 5, hy - 7, hx + 5, hy + 2); m.rect(hx - 7, hy - 1, hx + 7, hy)
        put(img, m, body)
        d = ImageDraw.Draw(img); d.point((hx + 2, hy + 2), fill=st.get("eye", C("ffd27a")))
    elif kind == "hood":
        m = Mask(size); m.circle((hx, hy), 6); m.poly([(hx - 5, hy - 4), (hx - 9, hy + 3), (hx - 3, hy + 5)])
        put(img, m, body)
        d = ImageDraw.Draw(img)
        d.ellipse([hx, hy - 2, hx + 5, hy + 3], fill=C("161a26"))
        d.point((hx + 3, hy), fill=st.get("eye", C("ffd27a")))
    elif kind != "bare":
        heads(img, kind, hx, hy, st, body, g)
    else:
        skin = st.get("skin", SKIN)
        m = Mask(size); m.ellipse(hx - 5, hy - 5, hx + 4, hy + 5)
        put(img, m, skin)
        hair = st.get("hair")
        if hair:
            m = Mask(size); m.ellipse(hx - 6, hy - 6, hx + 4, hy + 2)
            if st.get("long_hair"):
                m.rect(hx - 6, hy - 2, hx - 2, hy + 8)
            m.rect(hx, hy - 2, hx + 7, hy + 8, fill=0)
            put(img, m, hair)
            if st.get("beard"):
                m = Mask(size); m.rect(hx - 1, hy + 3, hx + 3, hy + 6)
                put(img, m, hair)
        d = ImageDraw.Draw(img)
        d.point((hx + 2, hy), fill=C("2a1c1c"))
        hat = st.get("hat")
        if hat == "straw":
            m = Mask(size); m.rect(hx - 9, hy - 5, hx + 8, hy - 4); m.rect(hx - 4, hy - 8, hx + 3, hy - 5)
            put(img, m, ramp("a8843a", "d9b65a", "f2dc8c"))
        elif hat == "cap":
            m = Mask(size); m.ellipse(hx - 6, hy - 8, hx + 4, hy - 1); m.rect(hx + 2, hy - 4, hx + 7, hy - 3)
            put(img, m, st.get("hat_col", ramp("3a4a7a", "5670a8", "86a0d0")))
        elif hat == "band":
            ImageDraw.Draw(img).line([(hx - 5, hy - 3), (hx + 4, hy - 3)], fill=C("e8e4d8"), width=2)
    # weapon (drawn under the near hand)
    d = ImageDraw.Draw(img)
    weapon = None if g("nosword") else st.get("weapon")
    tip = None
    if weapon == "sword":
        sw = g("sw", 40)
        dv = vec(sw); nv = vec(sw + 90)
        h = P(hF)
        d.line([ipt(add(h, (-dv[0] * 2, -dv[1] * 2))), ipt(add(h, (dv[0] * 3, dv[1] * 3)))], fill=C("5a3a26"), width=2)
        g0 = add(h, (dv[0] * 3, dv[1] * 3))
        b0 = ipt(add(h, (dv[0] * 4, dv[1] * 4))); tip = ipt(add(h, (dv[0] * 25, dv[1] * 25)))
        d.line([b0, tip], fill=C("8fa2b8"), width=3)
        d.line([b0, tip], fill=C("eef4fb"), width=1)
        d.line([ipt(add(g0, (nv[0] * 3, nv[1] * 3))), ipt(add(g0, (-nv[0] * 3, -nv[1] * 3)))], fill=C("c9a24a"), width=2)
    elif weapon == "bow":
        h = P(hF)
        aim = g("aim", 90)
        pts = [ipt(add(h, add(vec(aim + t, 15), vec(aim, -13)))) for t in range(-58, 59, 10)]
        d.line(pts, fill=C("7a4a2a"), width=2)
        if g("draw"):
            d.line([pts[0], ipt(P(hB)), pts[-1]], fill=C("e8e4d8"))
            d.line([ipt(P(hB)), ipt(add(P(hB), vec(aim, 16)))], fill=C("d8c8a0"))
        else:
            d.line([pts[0], pts[-1]], fill=C("e8e4d8"))
    elif weapon == "staff":
        h = P(hF)
        d.line([ipt(add(h, (0, -18))), ipt(add(h, (0, 22)))], fill=C("6a4a30"), width=2)
    elif weapon:
        arms(d, weapon, P(hF), P(hB), g, st)
    # near arm, hand, pauldron
    m = Mask(size); m.limb(P(shj), P(eF), aw); m.limb(P(eF), P(hF), aw)
    put(img, m, sleeve)
    m = Mask(size); m.circle(P(hF), 1.5)
    put(img, m, st.get("skin", body) if st.get("head") == "bare" else body)
    if st.get("claws"):
        d = ImageDraw.Draw(img)
        for h_ in (P(hF), P(hB)):
            for k_ in (-2, 0, 2):
                d.line([ipt(h_), ipt((h_[0] + 5, h_[1] + k_ + 2))], fill=st["claws"])
    if st.get("pauldron"):
        m = Mask(size); m.circle(P(add(shj, (-1, -2))), 3 + aw // 2)
        put(img, m, body)
        m = Mask(size); m.circle(P(kF), 2)
        put(img, m, body)

    if do_outline:
        img = outline(img)
        orb = g("orb")
        if orb:
            d = ImageDraw.Draw(img); c = ipt(P(add(hB, (3, 0))))
            r = orb + 1
            d.ellipse([c[0] - r - 1, c[1] - r - 1, c[0] + r + 1, c[1] + r + 1], fill=C("5fd0e8", 150))
            d.ellipse([c[0] - r + 1, c[1] - r + 1, c[0] + r - 1, c[1] + r - 1], fill=C("e8fbff"))
        arc = g("arc")
        if arc:
            slash(img, ipt(P(shj)), 31, arc[0], arc[1], arc[2] if len(arc) > 2 else 1.0)
    return img


FUR = ramp("b1b3b4", "e4e1df", "fbf7ee")
BONE = ramp("b5abc0", "ecd5c0", "fbf7ee")
DARK = ramp("082230", "1b3740", "2c4038")


def heads(img, kind, hx, hy, st, body, g):
    """The heads of things that are not villagers. hx, hy is the middle of the skull; the face looks right."""
    size = img.size
    eye = st.get("eye", C("ffd27a"))
    skin = st.get("skin", SKIN)
    body = st.get("headcol", body)
    d = ImageDraw.Draw(img)

    def face():
        m = Mask(size); m.rect(hx - 4, hy - 1, hx + 4, hy + 5)
        put(img, m, skin)

    if kind == "cloak":       # a travelling hood, thrown back enough to show the face and a lock of hair
        m = Mask(size); m.ellipse(hx - 7, hy - 8, hx + 4, hy + 6); m.poly([(hx - 6, hy), (hx - 10, hy + 9), (hx - 2, hy + 6)])
        put(img, m, body)
        m = Mask(size); m.ellipse(hx - 3, hy - 5, hx + 5, hy + 5)
        put(img, m, skin)
        m = Mask(size); m.rect(hx - 2, hy - 6, hx + 3, hy - 4)
        put(img, m, st.get("hair", DARK))
        m = Mask(size); m.poly([(hx - 4, hy - 7), (hx + 4, hy - 8), (hx + 6, hy - 4), (hx + 1, hy - 6), (hx - 4, hy - 3)])
        put(img, m, body)
        ImageDraw.Draw(img).point((hx + 3, hy), fill=C("082230"))
    elif kind == "horned":    # a fur-rimmed helm with two horns
        face()
        m = Mask(size); m.ellipse(hx - 6, hy - 8, hx + 5, hy + 1)
        put(img, m, body)
        m = Mask(size); m.poly([(hx - 3, hy - 6), (hx - 9, hy - 14), (hx - 6, hy - 5)]); m.poly([(hx + 2, hy - 7), (hx + 8, hy - 13), (hx + 5, hy - 5)])
        put(img, m, BONE)
        m = Mask(size); m.rect(hx - 6, hy - 1, hx + 5, hy)
        put(img, m, FUR)
        m = Mask(size); m.rect(hx - 1, hy + 3, hx + 4, hy + 8)
        put(img, m, st.get("hair", FUR))
        ImageDraw.Draw(img).point((hx + 2, hy + 1), fill=C("082230"))
    elif kind == "bandana":   # bare-headed, a cloth over the mouth
        m = Mask(size); m.ellipse(hx - 5, hy - 5, hx + 4, hy + 5)
        put(img, m, skin)
        m = Mask(size); m.ellipse(hx - 6, hy - 7, hx + 4, hy - 1); m.rect(hx - 9, hy - 4, hx - 5, hy - 2)
        put(img, m, st.get("hair", DARK))
        m = Mask(size); m.rect(hx - 4, hy + 1, hx + 4, hy + 5); m.poly([(hx - 4, hy + 2), (hx - 9, hy + 6), (hx - 4, hy + 5)])
        put(img, m, st["scarf"])
        ImageDraw.Draw(img).point((hx + 2, hy - 1), fill=C("082230"))
    elif kind == "brim":      # a wide hat pulled low
        face()
        m = Mask(size); m.rect(hx - 10, hy - 3, hx + 9, hy - 2); m.poly([(hx - 5, hy - 3), (hx - 3, hy - 10), (hx + 2, hy - 10), (hx + 4, hy - 3)])
        put(img, m, body)
        ImageDraw.Draw(img).point((hx + 2, hy + 1), fill=eye)
    elif kind == "turban":    # wound cloth, a veil, a jewel
        face()
        m = Mask(size); m.ellipse(hx - 7, hy - 9, hx + 6, hy + 1); m.poly([(hx - 5, hy - 2), (hx - 10, hy + 9), (hx - 4, hy + 6)])
        put(img, m, st["scarf"])
        m = Mask(size); m.rect(hx - 2, hy + 2, hx + 4, hy + 5)
        put(img, m, darker(st["scarf"]))
        d = ImageDraw.Draw(img)
        d.line([(hx - 6, hy - 5), (hx + 5, hy - 3)], fill=st["scarf"][0]); d.point((hx + 2, hy - 6), fill=C("f06376")); d.point((hx + 2, hy), fill=C("082230"))
    elif kind == "cowl":      # a deep hood with one burning slit
        m = Mask(size); m.ellipse(hx - 7, hy - 8, hx + 6, hy + 6); m.poly([(hx - 6, hy), (hx - 11, hy + 8), (hx - 2, hy + 6)]); m.poly([(hx - 2, hy - 8), (hx + 2, hy - 13), (hx + 3, hy - 7)])
        put(img, m, body)
        d = ImageDraw.Draw(img)
        d.ellipse([hx - 1, hy - 3, hx + 5, hy + 4], fill=C("082230")); d.line([(hx + 1, hy), (hx + 4, hy)], fill=eye)
    elif kind == "skull":
        m = Mask(size); m.ellipse(hx - 5, hy - 6, hx + 5, hy + 3); m.rect(hx - 1, hy + 2, hx + 4, hy + 5)
        put(img, m, body)
        d = ImageDraw.Draw(img)
        d.rectangle([hx + 1, hy - 2, hx + 3, hy], fill=C("082230")); d.point((hx + 2, hy - 1), fill=eye)
        for x_ in (hx, hx + 2, hx + 4):
            d.point((x_, hy + 4), fill=C("082230"))
    elif kind == "winged":    # an open helm with a wing at each temple
        face()
        m = Mask(size); m.ellipse(hx - 6, hy - 8, hx + 5, hy); m.rect(hx + 3, hy - 3, hx + 5, hy + 3)
        put(img, m, body)
        m = Mask(size); m.poly([(hx - 3, hy - 4), (hx - 12, hy - 13 + g("plume", 0)), (hx - 9, hy - 6), (hx - 12, hy - 5), (hx - 6, hy - 2)])
        put(img, m, FUR)
        ImageDraw.Draw(img).point((hx + 2, hy + 1), fill=C("082230"))
    elif kind == "halo":      # a smooth, faceless helm under a ring of light
        m = Mask(size); m.ellipse(hx - 6, hy - 7, hx + 5, hy + 6)
        put(img, m, body)
        d = ImageDraw.Draw(img)
        d.line([(hx + 1, hy - 3), (hx + 1, hy + 2)], fill=eye); d.line([(hx - 1, hy - 1), (hx + 4, hy - 1)], fill=eye)
        d.ellipse([hx - 7, hy - 13, hx + 6, hy - 10], outline=C("fede5e"))
    elif kind == "flame":     # a great helm with fire where the plume should be
        m = Mask(size); m.rect(hx - 6, hy - 8, hx + 5, hy + 5)
        put(img, m, body)
        f_ = g("plume", 0)
        m = Mask(size); m.poly([(hx - 5, hy - 8), (hx - 8 - f_, hy - 16), (hx - 3, hy - 12), (hx - 1 - f_, hy - 19), (hx + 2, hy - 12), (hx + 5, hy - 15 + f_), (hx + 4, hy - 8)])
        put(img, m, ramp("c1523c", "f89646", "fede5e"))
        d = ImageDraw.Draw(img)
        d.line([(hx, hy - 1), (hx + 5, hy - 1)], fill=C("fede5e")); d.line([(hx + 2, hy + 1), (hx + 2, hy + 4)], fill=body[0])
    elif kind == "void":      # no face at all: a tall hood and two lights
        m = Mask(size); m.ellipse(hx - 6, hy - 9, hx + 5, hy + 6); m.poly([(hx - 4, hy - 7), (hx - 2, hy - 15), (hx + 2, hy - 8)])
        put(img, m, body)
        d = ImageDraw.Draw(img)
        d.ellipse([hx - 2, hy - 4, hx + 5, hy + 4], fill=C("031a39")); d.point((hx, hy - 1), fill=eye); d.point((hx + 3, hy - 1), fill=eye)
    elif kind == "fur":       # a fur hood
        face()
        m = Mask(size); m.ellipse(hx - 7, hy - 8, hx + 4, hy + 6)
        put(img, m, body)
        m = Mask(size)
        for a_ in range(0, 7):
            m.circle((hx + 2 - abs(a_ - 3), hy - 7 + a_ * 2), 2)
        put(img, m, FUR)
        ImageDraw.Draw(img).point((hx + 3, hy), fill=C("082230"))
    elif kind == "mask":      # a carved mask with a crest of feathers
        m = Mask(size); m.poly([(hx - 4, hy - 7), (hx + 5, hy - 7), (hx + 5, hy + 3), (hx + 1, hy + 8), (hx - 4, hy + 4)])
        put(img, m, body)
        for k_, col in enumerate((ramp("78313c", "b63a49", "f06376"), ramp("595d42", "f5af51", "fede5e"), ramp("155f4e", "48a97f", "68d081"))):
            m = Mask(size); m.poly([(hx - 3 + k_ * 3, hy - 7), (hx - 6 + k_ * 4, hy - 15 - (k_ == 1) * 2 + g("plume", 0)), (hx + k_ * 3, hy - 7)])
            put(img, m, col)
        d = ImageDraw.Draw(img)
        d.rectangle([hx + 1, hy - 3, hx + 3, hy - 2], fill=C("082230")); d.line([(hx, hy + 2), (hx + 4, hy + 2)], fill=C("082230")); d.point((hx + 2, hy - 3), fill=eye)
    elif kind == "miner":     # short, bearded, a lamp on the helmet
        face()
        m = Mask(size); m.ellipse(hx - 6, hy - 7, hx + 5, hy); m.rect(hx - 6, hy - 2, hx + 6, hy - 1)
        put(img, m, body)
        m = Mask(size); m.poly([(hx - 3, hy + 2), (hx + 5, hy + 2), (hx + 3, hy + 11), (hx - 1, hy + 9)])
        put(img, m, st.get("hair", FUR))
        d = ImageDraw.Draw(img)
        d.rectangle([hx + 3, hy - 6, hx + 6, hy - 4], fill=C("fede5e")); d.point((hx + 7, hy - 5), fill=C("fbf7ee")); d.point((hx + 2, hy), fill=C("082230"))
    elif kind == "mitre":     # a tall pointed hood with a halo behind it
        d.ellipse([hx - 9, hy - 12, hx + 6, hy + 3], outline=C("faeda0"))
        m = Mask(size); m.ellipse(hx - 5, hy - 5, hx + 4, hy + 5)
        put(img, m, skin)
        m = Mask(size); m.poly([(hx - 6, hy - 1), (hx - 1, hy - 16), (hx + 5, hy - 3), (hx + 3, hy - 4), (hx - 5, hy + 6), (hx - 7, hy + 6)])
        put(img, m, body)
        ImageDraw.Draw(img).point((hx + 2, hy), fill=C("082230"))


def arms(d, weapon, h, hb, g, st):
    """Weapons beyond the knight's sword. h is the near hand, hb the far one; pose key "sw" is its angle."""
    sw = g("sw", 40)
    dv = vec(sw); nv = vec(sw + 90)
    wood, steel, edge = C("7c634f"), st.get("blade", C("8b8b89")), st.get("edge", C("e4e1df"))
    at = lambda k, n=0.0: ipt((h[0] + dv[0] * k + nv[0] * n, h[1] + dv[1] * k + nv[1] * n))
    if weapon == "axe":
        d.line([at(-4), at(22)], fill=wood, width=2)
        d.polygon([at(14), at(22, 8), at(26, 5), at(24), at(22, -2)], fill=steel); d.line([at(22, 8), at(26, 5)], fill=edge)
    elif weapon == "mace":
        d.line([at(-3), at(18)], fill=wood, width=2)
        c = at(21); d.ellipse([c[0] - 4, c[1] - 4, c[0] + 4, c[1] + 4], fill=steel)
        for k, n in ((21, 6), (21, -6), (27, 0)):
            d.point(at(k, n), fill=edge)
    elif weapon == "hammer":
        # a T: a short haft and a long head set square across the end of it, a striking face at each end
        d.line([at(-3), at(16)], fill=wood, width=2)
        d.polygon([at(15, -9), at(21, -9), at(21, 9), at(15, 9)], fill=steel)
        d.polygon([at(15, -9), at(21, -9), at(21, -7), at(15, -7)], fill=edge); d.polygon([at(15, 7), at(21, 7), at(21, 9), at(15, 9)], fill=edge)
        d.line([at(15, -2), at(21, -2)], fill=C("57575d")); d.line([at(15, 2), at(21, 2)], fill=C("57575d"))
    elif weapon == "club":
        d.line([at(-3), at(10)], fill=wood, width=2); d.line([at(10), at(22)], fill=wood, width=5); d.line([at(12, 2), at(21, 2)], fill=C("a87755"))
    elif weapon == "scimitar":
        pts = [at(3), at(10, 1), at(17, 4), at(22, 9)]
        d.line([at(-2), at(3)], fill=wood, width=2); d.line(pts, fill=steel, width=3); d.line(pts, fill=edge, width=1); d.line([at(3, -3), at(3, 3)], fill=C("f5af51"), width=2)
    elif weapon == "cleaver":
        d.line([at(-2), at(4)], fill=wood, width=2); d.polygon([at(4, -1), at(19, -1), at(19, 5), at(6, 4)], fill=steel); d.line([at(6, 4), at(19, 5)], fill=edge)
    elif weapon == "greatsword":
        d.line([at(-5), at(4)], fill=C("463b36"), width=2); d.line([at(4, -4), at(4, 4)], fill=steel, width=2)
        d.line([at(5), at(34)], fill=steel, width=5); d.line([at(5), at(35)], fill=edge, width=1)
    elif weapon in ("spear", "halberd", "javelin"):
        back = 12 if weapon != "javelin" else 8
        reach = 30 if weapon != "javelin" else 20
        d.line([at(-back), at(reach)], fill=wood, width=2)
        d.polygon([at(reach, -3), at(reach + 8), at(reach, 3)], fill=edge)
        if weapon == "halberd":
            d.polygon([at(reach - 9), at(reach - 6, 8), at(reach - 1, 7), at(reach - 2)], fill=steel); d.line([at(reach - 6, 8), at(reach - 1, 7)], fill=edge)
    elif weapon == "dagger":
        d.line([at(-1), at(3)], fill=wood, width=2); d.line([at(3), at(12)], fill=edge, width=2)
    elif weapon == "crossbow":
        aim = vec(g("aim", 90)); side = vec(g("aim", 90) + 90)
        q = lambda k, n=0.0: ipt((h[0] + aim[0] * k + side[0] * n, h[1] + aim[1] * k + side[1] * n))
        d.line([q(-6), q(12)], fill=wood, width=3)
        bend = 3 if g("draw") else 6
        d.line([q(10 - bend, -8), q(12), q(10 - bend, 8)], fill=steel, width=2)
        d.line([q(10 - bend, -8), q(2 if g("draw") else 9), q(10 - bend, 8)], fill=C("e4e1df"))
        if g("draw"):
            d.line([q(2), q(15)], fill=edge)
    elif weapon == "blowpipe":
        aim = vec(g("aim", 90))
        d.line([ipt((h[0] - aim[0] * 8, h[1] - aim[1] * 8)), ipt((h[0] + aim[0] * 16, h[1] + aim[1] * 16))], fill=C("8aa34e"), width=2)
    elif weapon == "pick":
        d.line([at(-3), at(16)], fill=wood, width=2); d.line([at(15, -8), at(17), at(15, 8)], fill=steel, width=2); d.point(at(15, -8), fill=edge)
    elif weapon == "lyre":
        c = at(8)
        d.arc([c[0] - 7, c[1] - 9, c[0] + 7, c[1] + 9], 20, 340, fill=C("fede5e"), width=2)
        for k in (-3, 0, 3):
            d.line([(c[0] + k, c[1] - 6), (c[0] + k, c[1] + 6)], fill=C("fbf7ee"))


def slash(img, c, r, a0, a1, strength=1.0):
    """Crescent sword trail between two angles (same convention as vec)."""
    n = 14
    outer, inner = [], []
    for i in range(n + 1):
        t = i / n
        a = a0 + (a1 - a0) * t
        th = 7.0 * math.sin(math.pi * t) ** 0.8 * strength
        v = vec(a)
        outer.append((c[0] + v[0] * r, c[1] + v[1] * r))
        inner.append((c[0] + v[0] * (r - th), c[1] + v[1] * (r - th)))
    d = ImageDraw.Draw(img)
    d.polygon([ipt(p) for p in outer + inner[::-1]], fill=C("bfe6ff", int(210 * strength)))
    d.line([ipt(p) for p in outer], fill=C("ffffff", int(255 * strength)), width=1)


IDLE = dict(tf=6, kf=4, tb=-8, kb=6, af=8, ef=18, ab=-12, eb=14, sw=35)


def frames_idle():
    return [dict(IDLE, breath=b, sw=35 + b * 3, plume=b) for b in (0, 0, 1, 1)]


def frames_run(amp=36, lean=10, knee=58):
    out = []
    for i in range(8):
        f = 2 * math.pi * i / 8
        s, c = math.sin(f), math.cos(f)
        out.append(dict(lean=lean, tf=amp * s, kf=12 + knee * max(0, c), tb=-amp * s, kb=12 + knee * max(0, -c),
                        af=-32 * s, ef=45, ab=32 * s, eb=45, sw=-55 - 10 * s, plume=int(round(1 + c)), cloth=int(round(-2 + s))))
    return out


JUMP = [dict(air=1, lean=5, tf=55, kf=75, tb=8, kb=45, af=140, ef=20, ab=-60, eb=30, sw=150, plume=2),
        dict(air=1, lean=3, tf=48, kf=66, tb=2, kb=38, af=146, ef=14, ab=-66, eb=26, sw=156, plume=1)]
FALL = [dict(air=1, lean=-4, tf=25, kf=25, tb=-20, kb=30, af=150, ef=-10, ab=-110, eb=20, sw=170, plume=-2),
        dict(air=1, lean=-6, tf=30, kf=20, tb=-26, kb=24, af=158, ef=-14, ab=-118, eb=16, sw=176, plume=-3)]
CROUCH = dict(lean=32, tf=62, kf=92, tb=22, kb=82, af=40, ef=60, ab=30, eb=60, sw=60)
TUCK = dict(air=1, dy=6, lean=58, tf=98, kf=122, tb=84, kb=116, af=60, ef=84, ab=50, eb=84, nosword=1)
ATTACK1 = [dict(lean=-6, tf=10, kf=8, tb=-14, kb=10, af=170, ef=30, ab=40, eb=30, sw=222, plume=1),
           dict(lean=-10, tf=12, kf=10, tb=-16, kb=12, af=178, ef=36, ab=46, eb=30, sw=232, plume=2),
           dict(lean=10, tf=30, kf=30, tb=-26, kb=6, af=118, ef=-8, ab=-30, eb=30, sw=104, arc=(226, 104), plume=-1),
           dict(lean=18, tf=34, kf=36, tb=-30, kb=4, af=62, ef=6, ab=-46, eb=30, sw=52, arc=(150, 46, 0.7), plume=-2),
           dict(lean=12, tf=26, kf=28, tb=-22, kb=6, af=40, ef=8, ab=-30, eb=26, sw=30),
           dict(IDLE, lean=4)]
ATTACK2 = [dict(lean=8, tf=18, kf=22, tb=-16, kb=8, af=-24, ef=10, ab=30, eb=30, sw=-64),
           dict(lean=12, tf=20, kf=26, tb=-18, kb=8, af=-34, ef=6, ab=36, eb=30, sw=-78, plume=1),
           dict(lean=6, tf=30, kf=28, tb=-26, kb=6, af=72, ef=10, ab=-30, eb=30, sw=96, arc=(-20, 100), plume=-1),
           dict(lean=-4, tf=28, kf=24, tb=-24, kb=6, af=134, ef=14, ab=-44, eb=30, sw=168, arc=(70, 172, 0.7), plume=-2),
           dict(lean=0, tf=18, kf=14, tb=-16, kb=6, af=110, ef=30, ab=-24, eb=24, sw=150),
           dict(IDLE, lean=2)]
CAST = [dict(IDLE, ab=60, eb=20), dict(IDLE, ab=94, eb=6, orb=1, lean=2),
        dict(IDLE, ab=100, eb=0, orb=2, lean=5, plume=-1), dict(IDLE, ab=80, eb=12, lean=2)]
HURT = [dict(lean=-18, tf=28, kf=22, tb=-6, kb=28, af=-50, ef=-20, ab=-70, eb=-10, sw=-100, plume=-3),
        dict(lean=-10, tf=22, kf=18, tb=-8, kb=22, af=-30, ef=-10, ab=-50, eb=0, sw=-70, plume=-2)]
RIDE = [dict(air=1, lean=4, tf=72, kf=80, af=45, ef=45, ab=40, eb=45, nosword=1, nobackleg=1)]
SHOOT = [dict(IDLE, af=80, ef=6, ab=60, eb=40, aim=90),
         dict(IDLE, af=90, ef=0, ab=-40, eb=130, aim=90, draw=1),
         dict(IDLE, af=90, ef=0, ab=-90, eb=172, aim=90, draw=1, lean=-4),
         dict(IDLE, af=90, ef=0, ab=30, eb=30, aim=90, lean=2),
         dict(IDLE, af=70, ef=10, aim=80)]


def humanoid_sheet(name, st, full=True, walk=False, attacks=None, carry=None, folder=""):
    def R(poses):
        return [humanoid(p, st) for p in poses]

    attack1, attack2 = attacks or (ATTACK1, ATTACK2)
    run = frames_run(22, 4, 34) if walk else frames_run()
    rows = [("idle", R([dict(p, **(carry or {})) for p in frames_idle()]), 4, True), ("run", R(run), 7 if walk else 11, True)]
    hurt0 = humanoid(HURT[0], st, do_outline=False)
    death = [outline(ground(hurt0.rotate(a, resample=Image.NEAREST, center=(OX, OY - 6)), OY)) for a in (0, 28, 58, 90, 90)]
    if full:
        tuck = humanoid(TUCK, st, do_outline=False)
        roll = [humanoid(CROUCH, st)]
        roll += [outline(ground(tuck.rotate(-a, resample=Image.NEAREST, center=(OX, OY - 26)), OY)) for a in (0, 90, 180, 270)]
        roll += [humanoid(CROUCH, st)]
        rows += [("jump", R(JUMP), 6, True), ("fall", R(FALL), 6, True), ("roll", roll, 16, False),
                 ("attack1", R(attack1), 11, False), ("attack2", R(attack2), 11, False),
                 ("cast", R(CAST), 9, False), ("ride", R(RIDE), 1, True)]
    if st.get("weapon") == "bow":
        rows += [("attack", R(SHOOT), 6, False)]
    elif st.get("weapon") == "sword" and not full:
        rows += [("attack", R(ATTACK1), 7, False)]
    rows += [("hurt", R(HURT), 8, False), ("death", death, 8, False)]
    sheet(name, rows, FW, FH, OX, OY, {"hip": HIP_H}, folder=folder)


# --------------------------------------------------------------------------- horse

HW, HH, HOX, HOY = 128, 80, 64, 76
COAT = ramp("4e2a1c", "7c4628", "a6663a")
MANE = ramp("1c1210", "2e1c18", "44302a")


def horse(p):
    size = (HW, HH)
    img = Image.new("RGBA", size)
    by = HOY - 34 + p.get("dy", 0)
    cx = HOX
    chest, rump = (cx + 14, by), (cx - 15, by)

    def leg(m, root, up, bend, far):
        knee = add(root, vec(up, 13))
        hoof = add(knee, vec(up - bend, 13))
        m.limb(root, knee, 5); m.limb(knee, hoof, 3)
        h = ipt(hoof)
        return (h[0] - 2, h[1], h[0] + 2, h[1] + 2)

    def legs(far):
        m = Mask(size); hooves = []
        o = 3 if far else 0
        hooves.append(leg(m, (chest[0] + 2 + o, by + 5), p["f" + ("b" if far else "a")], p["fk" + ("b" if far else "a")], far))
        hooves.append(leg(m, (rump[0] - 1 + o, by + 4), p["h" + ("b" if far else "a")], p["hk" + ("b" if far else "a")], far))
        put(img, m, darker(COAT) if far else COAT)
        d = ImageDraw.Draw(img)
        for hb in hooves:
            d.rectangle(hb, fill=C("201614"))

    legs(True)
    # tail
    m = Mask(size); t = p.get("tail", 0)
    m.limb((rump[0] - 8, by - 5), (rump[0] - 15 - t, by + 4), 4); m.limb((rump[0] - 15 - t, by + 4), (rump[0] - 17 - t * 2, by + 17), 4)
    put(img, m, MANE)
    # body, neck, head
    m = Mask(size)
    m.circle(chest, 10); m.circle(rump, 10); m.rect(rump[0], by - 9, chest[0], by + 8)
    na = p.get("neck", 0)
    nb = (chest[0] + 6, by - 4)
    nt = add(nb, vec(140 - na, 22))
    m.poly([(nb[0] - 8, nb[1] - 4), (nb[0] + 5, nb[1] + 6), add(nt, (4, 3)), add(nt, (-4, -2))])
    hd = add(nt, vec(52 - na, 14))
    m.limb(nt, hd, 7); m.circle(add(hd, (1, 1)), 3)
    m.poly([add(nt, (-3, -3)), add(nt, (-1, -9)), add(nt, (2, -3))])
    put(img, m, COAT)
    # mane
    m = Mask(size); m.limb(add(nt, (-4, -3)), (nb[0] - 9, nb[1] - 4), 4)
    put(img, m, MANE)
    d = ImageDraw.Draw(img)
    e = ipt(add(nt, (4, 2))); d.point(e, fill=C("120c0c")); d.point(ipt(add(hd, (2, 1))), fill=C("2a1814"))
    # saddle + blanket
    m = Mask(size); m.rect(cx - 12, by - 11, cx + 6, by + 1)
    put(img, m, ramp("26365e", "3c5590", "6a86c0"))
    m = Mask(size); m.rect(cx - 9, by - 13, cx + 3, by - 10); m.rect(cx - 10, by - 15, cx - 8, by - 10); m.rect(cx + 2, by - 14, cx + 4, by - 10)
    put(img, m, ramp("3a2218", "6a4028", "946040"))
    d = ImageDraw.Draw(img)
    d.line([(cx - 3, by - 9), (cx - 3, by + 9)], fill=C("2a1c18"))
    d.line([ipt(add(hd, (-2, 3))), (cx + 4, by - 12)], fill=C("2a1c18"))
    legs(False)
    return outline(img)


def horse_sheet():
    idle = []
    for i in range(4):
        idle.append(horse(dict(fa=2, fka=4, fb=-3, fkb=3, ha=-4, hka=-10, hb=3, hkb=-8,
                               neck=(0, 2, 4, 2)[i], tail=(0, 1, 2, 1)[i])))
    gal, bob = [], []
    for i in range(6):
        f = 2 * math.pi * i / 6
        s, c = math.sin(f), math.cos(f)
        dy = int(round(-2 - 2 * s))
        bob.append(dy)
        gal.append(horse(dict(dy=dy, fa=52 * s + 8, fka=18 + 70 * max(0, c), fb=52 * math.sin(f - 0.5) + 8, fkb=18 + 70 * max(0, math.cos(f - 0.5)),
                              ha=-46 * s - 6, hka=-24 + 50 * max(0, c), hb=-46 * math.sin(f - 0.5) - 6, hkb=-24 + 50 * max(0, math.cos(f - 0.5)),
                              neck=-6 + 6 * s, tail=int(round(3 + 2 * c)))))
    sheet("horse", [("idle", idle, 3, True), ("run", gal, 12, True)], HW, HH, HOX, HOY,
          {"seat": [-3, -(34 + 11)], "bob": bob})


# --------------------------------------------------------------------------- monsters

def blob(w, h, sq, rp, face=True, flat=0.0, hurt=False):
    """A slime: sq squashes (+) or stretches (-) it; flat melts it for the death frames."""
    img = Image.new("RGBA", (32, 28))
    bw = int(round(w * (1 + sq * 0.25 + flat * 0.5))); bh = max(2, int(round(h * (1 - sq * 0.3) * (1 - flat))))
    x0 = 16 - bw // 2; y1 = 23; y0 = y1 - bh
    m = Mask((32, 28)); m.ellipse(x0, y0, x0 + bw, y1 + bh * 0.35); m.rect(0, y1 + 1, 31, 27, fill=0)
    put(img, m, rp)
    d = ImageDraw.Draw(img)
    if bh > 6:
        d.ellipse([x0 + 3, y0 + 2, x0 + 6, y0 + 4], fill=mix(rp[2], C("ffffff"), 0.6))
    if face and bh > 7:
        ey = y0 + int(bh * 0.5)
        if hurt:
            for ex in (16, 21):
                d.line([(ex - 1, ey - 1), (ex + 1, ey + 1)], fill=C("161a26")); d.line([(ex - 1, ey + 1), (ex + 1, ey - 1)], fill=C("161a26"))
        else:
            d.rectangle([15, ey - 1, 16, ey + 1], fill=C("161a26")); d.rectangle([20, ey - 1, 21, ey + 1], fill=C("161a26"))
            d.point((15, ey - 1), fill=C("ffffff")); d.point((20, ey - 1), fill=C("ffffff"))
    return outline(img)


def slime_sheet(name, rp, moss=False):
    B = lambda sq, **k: blob(20, 15, sq, rp, **k)
    frames = dict(idle=[B(0), B(0.15), B(0.3), B(0.15)], run=[B(0.5), B(-0.5), B(-0.3), B(0.6)],
                  attack=[B(0.5), B(-0.5), B(-0.3), B(0.6)], hurt=[B(0.4, hurt=True), B(-0.2, hurt=True)],
                  death=[B(0.3, hurt=True), B(0, flat=0.3, face=False), B(0, flat=0.6, face=False), B(0, flat=0.85, face=False)])
    if moss:
        for fr in frames.values():
            for f in fr:
                d = ImageDraw.Draw(f); a = f.load()
                for x in range(8, 25):
                    for y in range(4, 16):
                        if a[x, y][3] and a[x, y] != (26, 28, 44, 255) and not a[x, y - 2][3] if y > 1 else False:
                            d.point((x, y), fill=C("9fd24a")); d.point((x, y + 1), fill=C("5a9a3a"))
    rows = [("idle", frames["idle"], 5, True), ("run", frames["run"], 8, True), ("attack", frames["attack"], 8, False),
            ("hurt", frames["hurt"], 8, False), ("death", frames["death"], 8, False)]
    sheet(name, rows, 32, 28, 16, 24)


def wisp(i, glow=0, fade=0.0, hurt=False, cols=("2f8f8a", "4fd0c0", "a8f5e6")):
    img = Image.new("RGBA", (32, 32))
    d = ImageDraw.Draw(img)
    core = C("fff0e0") if hurt else C("e8fff8")
    a = int(255 * (1 - fade))
    wob = (0, 1, 0, -1)[i % 4]
    for k, (r, col, al) in enumerate([(9 + glow, cols[0], 90), (7 + glow, cols[1], 150), (5, cols[2], 230)]):
        d.ellipse([16 - r, 15 - r + wob, 16 + r, 15 + r + wob], fill=C(col, int(al * (1 - fade))))
    for k in range(4):  # trailing flame
        y = 22 + k * 2 + wob; w = 3 - k * 0.7
        d.ellipse([16 - w + (k % 2) * (1 if i % 2 else -1), y - 1, 16 + w + (k % 2) * (1 if i % 2 else -1), y + 2], fill=C(cols[1], int(150 * (1 - fade) * (1 - k / 5))))
    d.ellipse([13, 12 + wob, 19, 18 + wob], fill=core[:3] + (a,))
    if not fade:
        d.point((14, 15 + wob), fill=C("16303a")); d.point((18, 15 + wob), fill=C("16303a"))
    return img


def wisp_sheet(name="wisp", cols=("2f8f8a", "4fd0c0", "a8f5e6")):
    W = lambda *a, **k: wisp(*a, cols=cols, **k)
    rows = [("idle", [W(i) for i in range(4)], 7, True), ("run", [W(i) for i in range(4)], 9, True),
            ("attack", [W(0, 1), W(1, 2), W(2, 3), W(3, 1)], 6, False),
            ("hurt", [W(0, 2, hurt=True), W(1, 0, hurt=True)], 8, False),
            ("death", [W(0, 3, 0.2), W(1, 4, 0.5), W(2, 5, 0.75), W(3, 6, 0.95)], 8, False)]
    sheet(name, rows, 32, 32, 16, 16)


def bat_sheet():
    def bat(up, hurt=False, fade=0.0):
        img = Image.new("RGBA", (40, 28)); m = Mask((40, 28))
        m.ellipse(15, 9, 25, 21); m.poly([(17, 9), (16, 4), (20, 9)]); m.poly([(23, 9), (24, 4), (20, 9)])
        wy = 4 if up else 18
        for s in (-1, 1):
            m.poly([(20 + s * 4, 12), (20 + s * 18, wy), (20 + s * 14, 14), (20 + s * 10, 18 if up else 12), (20 + s * 5, 17)])
        put(img, m, ramp("7a7a86", "b4b4c0", "eaeaf2"))
        d = ImageDraw.Draw(img)
        for ex in (17, 22):
            d.point((ex, 13), fill=C("ff5040") if not hurt else C("ffffff"))
        img = outline(img)
        if fade:
            a = img.split()[3].point(lambda v: int(v * (1 - fade))); img.putalpha(a)
        return img
    rows = [("idle", [bat(True), bat(False)], 8, True), ("run", [bat(True), bat(False)], 12, True), ("attack", [bat(False), bat(True), bat(False)], 12, False),
            ("hurt", [bat(True, True), bat(False, True)], 8, False), ("death", [bat(False, True, 0.2), bat(False, True, 0.5), bat(False, True, 0.8)], 8, False)]
    sheet("bat", rows, 40, 28, 20, 14)


# --------------------------------------------------------------------------- cast list

def cloth(d, b, l):
    return ramp(d, b, l)


def build():
    brown, grey, blond, black, ginger = (ramp("2e1c14", "5a3a24", "80583a"), ramp("6a6a72", "a8a8b0", "d8d8e0"),
                                         ramp("8a6a2a", "d0a848", "f0d880"), ramp("14141c", "2a2a36", "44445a"), ramp("7a3418", "b85a28", "e08a48"))
    pants = ramp("2c2c3c", "464660", "66668a")
    villagers = {
        "elder": dict(hair=grey, beard=True, armor=cloth("3a2a5a", "5c4690", "8a74c0"), robe=17, weapon="staff"),
        "smith": dict(hair=black, beard=True, armor=cloth("4a2c1c", "7a4a2c", "a87044"), legs=pants, hat="band"),
        "merchant": dict(hair=brown, armor=cloth("1f4a4a", "2f7a74", "58aa9e"), legs=pants, hat="cap", hat_col=ramp("7a2a2a", "b84040", "e07060")),
        "stablehand": dict(hair=ginger, armor=cloth("5a4a1c", "8c7830", "bca850"), legs=ramp("3a2a1c", "5e4630", "846a4a"), hat="straw"),
        "fisher": dict(hair=grey, beard=True, armor=cloth("1c3a5a", "30608c", "5890bc"), legs=pants, hat="straw"),
        "cook": dict(hair=black, long_hair=True, armor=cloth("5a1c2c", "8c3044", "bc5870"), robe=14, hat="band"),
        "guard": dict(head="kettle", armor=ramp("3a4456", "6a7a92", "a4b4c8"), tabard=ramp("1c3a6a", "2f5ca0", "5a88cc"), pauldron=True, limb=6, arm=5, bulk=1, weapon="staff"),
        "villager_a": dict(hair=blond, long_hair=True, armor=cloth("2c5a2c", "4a8c44", "78b86c"), robe=16),
        "villager_b": dict(hair=brown, armor=cloth("5a3a1c", "8c6030", "b88a50"), legs=pants),
    }
    for name, st in villagers.items():
        st.setdefault("head", "bare"); st.setdefault("limb", 5); st.setdefault("arm", 4)
        humanoid_sheet(name, st, full=False, walk=True)
    horse_sheet()
    slime_sheet("slime", ramp("2c5aa8", "4f8fe0", "9cc8ff"))
    slime_sheet("moss_slime", ramp("2a5a34", "4a8f4a", "8fc86a"), moss=True)
    wisp_sheet()
