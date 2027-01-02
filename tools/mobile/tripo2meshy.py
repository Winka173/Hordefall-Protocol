"""Puts a Tripo-rigged character on the skeleton the game's animations were made for (Meshy unity_humanoid).

  blender -b -P tripo2meshy.py -- tripo_rig.glb meshy_reference_rig.glb out.glb height_m [arm_radius_m]

arm_radius_m: for a body in a long coat. What lies further than this from the arm bones loses its arm weights to the
trunk or the thigh nearest to it, so the coat stops following the hands.

The Tripo weights are kept. The reference armature is taken over bone by bone: every joint moves to where the Tripo
rig has it, every bone points at its child as Meshy bones do, and its roll follows the reference. Weights of bones
the reference does not have (fingers, eyes, twist bones) go to the nearest parent that it has.
"""
import bpy, sys
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
src, ref, out, height = argv[:4]
height = float(height)
armr = float(argv[4]) if len(argv) > 4 else 0.0
CHAIN = {"Hips": "Spine", "Spine": "Chest", "Chest": "UpperChest", "UpperChest": "Neck", "Neck": "Head", "Head": "HeadEnd"}
for s in ("Left", "Right"):
    CHAIN.update({s + "Shoulder": s + "UpperArm", s + "UpperArm": s + "LowerArm", s + "LowerArm": s + "Hand", s + "Hand": s + "MiddleDistalEnd",
                  s + "UpperLeg": s + "LowerLeg", s + "LowerLeg": s + "Foot", s + "Foot": s + "Toes", s + "Toes": s + "ToesEnd"})


def tname(n):      # the Tripo name of a Meshy bone
    for s in ("Left", "Right"):
        if n.startswith(s):
            return s + "_" + n[len(s):]
    return n


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=ref)
R = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
for o in [o for o in bpy.data.objects if o.type == "MESH"]:
    bpy.data.objects.remove(o)
refd = {b.name: (b.head_local.copy(), b.tail_local.copy(), b.matrix_local.to_3x3().col[2].copy(), b.parent.name if b.parent else None) for b in R.data.bones}
ref_h = max(v[0].z for v in refd.values())
keep = set(bpy.data.objects)

bpy.ops.import_scene.gltf(filepath=src)
new = [o for o in bpy.data.objects if o not in keep]
T = [o for o in new if o.type == "ARMATURE"][0]
meshes = [o for o in new if o.type == "MESH" and not o.name.startswith("Icosphere")]
lo = 1e9; hi = -1e9
for o in meshes:
    for v in o.data.vertices:
        z = (o.matrix_world @ v.co).z
        lo = min(lo, z); hi = max(hi, z)
k = height / (hi - lo)
Rinv = R.matrix_world.inverted()
tpos = {b.name: Rinv @ ((T.matrix_world @ b.head_local - Vector((0, 0, lo))) * k) for b in T.data.bones}
tpar = {b.name: (b.parent.name if b.parent else None) for b in T.data.bones}
print("CONV scale", round(k, 3), "tripo bones", len(tpos), "missing", [n for n in refd if tname(n) not in tpos])

# the meshes: out of the Tripo armature, to the new size, feet on the ground
for o in meshes:
    mw = o.matrix_world.copy()
    o.parent = None
    for md in list(o.modifiers):
        o.modifiers.remove(md)
    for v in o.data.vertices:
        v.co = Rinv @ ((mw @ v.co - Vector((0, 0, lo))) * k)
    o.matrix_world = R.matrix_world.copy()

# the skeleton: joints where Tripo found them, bones laid out the Meshy way
bpy.context.view_layer.objects.active = R
bpy.ops.object.mode_set(mode="EDIT")
eb = R.data.edit_bones
pos = {}
order = sorted(refd, key=lambda n: len(eb[n].parent_recursive))
for n in order:
    h0, t0, z0, par = refd[n]
    if tname(n) in tpos:
        pos[n] = tpos[tname(n)]
    else:      # no such joint in the Tripo rig: keep the reference offset from the parent, at this body's size
        pos[n] = pos[par] + (h0 - refd[par][0]) * (height / ref_h) if par else h0 * (height / ref_h)
for n in order:
    h0, t0, z0, par = refd[n]
    b = eb[n]
    b.use_connect = False
    b.head = pos[n]
    child = CHAIN.get(n)
    if child in pos and (pos[child] - pos[n]).length > 0.005:
        b.tail = pos[child]
    else:
        b.tail = pos[n] + (t0 - h0).normalized() * max(0.03, (t0 - h0).length * height / ref_h)
    b.align_roll(z0)
bpy.ops.object.mode_set(mode="OBJECT")

# the weights: under the Meshy names; what has no bone there goes to the nearest parent that has one
have = set(refd)
back = {tname(n): n for n in refd if tname(n) in tpos}
def target(g):
    while g is not None and g not in back:
        g = tpar.get(g)
    return back.get(g, "Hips")
for o in meshes:
    idx = {g.index: g.name for g in o.vertex_groups}
    acc = [dict() for _ in o.data.vertices]
    for v in o.data.vertices:
        for ge in v.groups:
            t = target(idx[ge.group])
            acc[v.index][t] = acc[v.index].get(t, 0.0) + ge.weight
    if armr > 0.0:
        def seg(p, a, b):
            ab = b - a
            t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9)))
            return (p - (a + ab * t)).length
        arms = [s + x for s in ("Left", "Right") for x in ("UpperArm", "LowerArm", "Hand")]
        body = ["Hips", "Spine", "Chest"]      # not the thighs: a skirt that hangs from the hips does not split open at every step
        moved = 0
        for v in o.data.vertices:
            d = acc[v.index]
            for n in arms:
                if n in d:
                    far = seg(v.co, pos[n], pos[CHAIN[n]]) - armr * (1.2 if n.endswith("Hand") else 1.0)
                    if far > 0.0:
                        part = d[n] * min(1.0, far / (armr * 0.5))
                        to = min(body, key=lambda q: seg(v.co, pos[q], pos[CHAIN[q]]))
                        d[n] -= part
                        d[to] = d.get(to, 0.0) + part
                        moved += 1
        print("CONV coat vertices taken off the arms:", moved)
    for g in list(o.vertex_groups):
        o.vertex_groups.remove(g)
    groups = {n: o.vertex_groups.new(name=n) for n in refd}
    for i, d in enumerate(acc):
        tot = sum(d.values()) or 1.0
        for n, w in d.items():
            groups[n].add([i], w / tot, "REPLACE")
    o.parent = R
    md = o.modifiers.new("Armature", "ARMATURE")
    md.object = R
for o in list(bpy.data.objects):
    if o is not R and o not in meshes:
        bpy.data.objects.remove(o)
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=False, export_skins=True, export_yup=True, export_apply=False)
print("CONV wrote", out, "tris", sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in meshes))
