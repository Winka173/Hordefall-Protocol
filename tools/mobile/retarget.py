"""Moves clips of the Meshy library (F:/RigLibrary/01-Meshy, classic Meshy bone names) onto a Meshy
unity_humanoid rig and writes one GLB that holds only the skeleton and the clips.

  blender -b -P retarget.py -- <target rig .glb> <out .glb> <clips.json> [--sheet out.jpg]

clips.json: [{"name": "run", "file": "WalkAndRun/0511-Rifle Charge.glb", "strip": true, "mirror": false}, ...]
strip removes the steady travel of the hips (the game moves the body), keeps sway and bounce.
"""
import bpy, sys, json, math, os
from mathutils import Quaternion, Vector, Matrix

LIB = "F:/RigLibrary/01-Meshy/"
CHILD = {"Spine": "Chest", "Chest": "UpperChest", "UpperChest": "Neck", "Neck": "Head"}
ORDER_NAMES = ["Hips", "Spine", "Chest", "UpperChest", "Neck", "Head"]
for s_ in ("Left", "Right"):
    CHILD.update({s_ + "Shoulder": s_ + "UpperArm", s_ + "UpperArm": s_ + "LowerArm", s_ + "LowerArm": s_ + "Hand",
                  s_ + "UpperLeg": s_ + "LowerLeg", s_ + "LowerLeg": s_ + "Foot", s_ + "Foot": s_ + "Toes"})
    ORDER_NAMES += [s_ + n for n in ("Shoulder", "UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot", "Toes")]
MAP = set(ORDER_NAMES)
CLASSIC = {"Spine": "Spine02", "Chest": "Spine01", "UpperChest": "Spine", "Neck": "neck", "UpperArm": "Arm",
           "LowerArm": "ForeArm", "UpperLeg": "UpLeg", "LowerLeg": "Leg", "Toes": "ToeBase"}
MIXAMO = {"Spine": "Spine", "Chest": "Spine1", "UpperChest": "Spine2", "Neck": "Neck", "UpperArm": "Arm",
          "LowerArm": "ForeArm", "UpperLeg": "UpLeg", "LowerLeg": "Leg", "Toes": "ToeBase"}


# Universal Animation Library (Quaternius, CC0): one file with many clips, so a clip entry names its "action"
UAL = {"Hips": "hips", "Spine": "spine.001", "Chest": "spine.002", "UpperChest": "spine.003", "Neck": "neck", "Head": "head", "Shoulder": "shoulder",
       "UpperArm": "upper_arm", "LowerArm": "forearm", "Hand": "hand", "UpperLeg": "thigh", "LowerLeg": "shin", "Foot": "foot", "Toes": "toe"}


def source_map(names):
    """target bone -> bone of this clip's skeleton, or None. The library holds three naming schemes."""
    names = set(names)
    out = {}
    for tb in ORDER_NAMES:
        side = "Left" if tb.startswith("Left") else "Right" if tb.startswith("Right") else ""
        core = tb[len(side):]
        if "Spine02" in names:
            cand = side + CLASSIC.get(core, core)
        elif "DEF-hips" in names:
            cand = "DEF-" + UAL[core] + (".L" if side == "Left" else ".R" if side == "Right" else "")
        elif any(n.startswith("mixamorig:") for n in names):
            cand = "mixamorig:" + side + MIXAMO.get(core, core)
        else:
            cand = tb
        out[tb] = cand if cand in names else None
    return out


argv = sys.argv[sys.argv.index("--") + 1:]
target, out, clips_path = argv[0], argv[1], argv[2]
sheet = argv[argv.index("--sheet") + 1] if "--sheet" in argv else None
clips = json.load(open(clips_path, encoding="utf-8"))

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 30
bpy.ops.import_scene.gltf(filepath=target)
dst = next(o for o in bpy.data.objects if o.type == "ARMATURE")
dst.name = "Armature"
dst_meshes = [o for o in bpy.data.objects if o.type == "MESH" and o.parent == dst or (o.type == "MESH" and o.find_armature() == dst)]
for o in list(bpy.data.objects):
    if o.type == "MESH" and o not in dst_meshes:
        bpy.data.objects.remove(o)
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
dst.animation_data_clear()
order = [b.name for b in dst.data.bones if b.name in MAP]  # parents come first in Blender's list
D0 = {n: dst.data.bones[n].matrix_local.to_quaternion() for n in order}
Dhead = {b.name: b.head_local.copy() for b in dst.data.bones}
made = []


def bake(clip):
    path = clip["file"] if os.path.isabs(clip["file"]) else LIB + clip["file"]
    before = set(bpy.data.objects)
    acts_before = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    src = next(o for o in new if o.type == "ARMATURE")
    for o in new:
        if o.type == "MESH":
            bpy.data.objects.remove(o)
    act = next(a for a in bpy.data.actions if a not in acts_before and (not clip.get("action") or a.name.split(".")[0] == clip["action"]))
    if clip.get("action"):
        src.animation_data_create()
        for t in list(src.animation_data.nla_tracks):
            src.animation_data.nla_tracks.remove(t)
        src.animation_data.action = act
        if getattr(act, "slots", None):
            src.animation_data.action_slot = act.slots[0]
    f0, f1 = int(round(act.frame_range[0])), int(round(act.frame_range[1]))
    if clip.get("frames"):
        f0, f1 = f0 + clip["frames"][0], min(f1, f0 + clip["frames"][1])
    bpy.context.view_layer.update()
    Mw = src.matrix_world.copy()   # library rigs often sit under a turned or scaled parent
    Rw = Mw.to_quaternion()
    S0 = {b.name: Rw @ b.matrix_local.to_quaternion() for b in src.data.bones}
    Shead = {b.name: Mw @ b.head_local for b in src.data.bones}
    sm = source_map(S0.keys())
    C = {}
    for tb in order:
        sb, tc = sm[tb], CHILD.get(tb)
        sc = sm.get(tc) if tc else None
        if sb and tc and tc in Dhead and sc:
            dd = (Dhead[tc] - Dhead[tb]).normalized()
            ds = (Shead[sc] - Shead[sb]).normalized()
            C[tb] = dd.rotation_difference(ds)
        else:
            C[tb] = Quaternion()
    hips_name = sm["Hips"]
    hs, hd = Shead[hips_name], Dhead["Hips"]
    scale = hd.z / hs.z
    n = f1 - f0 + 1
    rot = {tb: [] for tb in order}
    hips = []
    for f in range(f0, f1 + 1):
        scene.frame_set(f)
        world = {}
        for tb in order:
            sb = sm[tb]
            if sb is None:   # this clip's skeleton has no such bone: it follows its parent
                par = dst.data.bones[tb].parent
                world[tb] = world[par.name] @ (D0[par.name].inverted() @ D0[tb]) if par and par.name in world else D0[tb]
                continue
            S = Rw @ src.pose.bones[sb].matrix.to_quaternion()
            world[tb] = (S @ S0[sb].inverted()) @ C[tb] @ D0[tb]
        for tb in order:
            par = dst.data.bones[tb].parent
            while par and par.name not in world:
                par = par.parent
            if par:
                rest_local = D0[par.name].inverted() @ D0[tb]
                local = world[par.name].inverted() @ world[tb]
            else:
                rest_local, local = D0[tb], world[tb]
            q = rest_local.inverted() @ local
            if rot[tb] and rot[tb][-1].dot(q) < 0:
                q = -q
            rot[tb].append(q)
        hips.append(Mw @ src.pose.bones[hips_name].matrix.to_translation())
    delta = [(p - hs) * scale for p in hips]
    if clip.get("strip"):
        a, b = delta[0].copy(), delta[-1].copy()
        for i, d in enumerate(delta):
            t = i / max(1, n - 1)
            d.x -= a.x + (b.x - a.x) * t
            d.y -= a.y + (b.y - a.y) * t
    if clip.get("mirror"):
        swapped = {}
        for tb in order:
            o = tb.replace("Left", "@").replace("Right", "Left").replace("@", "Right")
            swapped[tb] = rot[o]
        # reflect across the YZ plane: world-space quaternion (w,x,y,z) -> (w,x,-y,-z); done on rest-relative locals
        # through the rest frames of both sides
        res = {}
        for tb in order:
            o = tb.replace("Left", "@").replace("Right", "Left").replace("@", "Right")
            lst = []
            for q in swapped[tb]:
                # bone-local -> armature space of the other side's rest, mirror, back into this side's rest
                wq = D0[o] @ q @ D0[o].inverted()
                wq = Quaternion((wq.w, wq.x, -wq.y, -wq.z))
                lq = D0[tb].inverted() @ wq @ D0[tb]
                if lst and lst[-1].dot(lq) < 0:
                    lq = -lq
                lst.append(lq)
            res[tb] = lst
        rot = res
        for d in delta:
            d.x = -d.x
    new_act = bpy.data.actions.new(clip["name"])
    frames = list(range(n))
    for tb in order:
        path_q = 'pose.bones["%s"].rotation_quaternion' % tb
        for i in range(4):
            fc = new_act.fcurves.new(path_q, index=i, action_group=tb)
            fc.keyframe_points.add(n)
            flat = []
            for k in range(n):
                flat += [frames[k], rot[tb][k][i]]
            fc.keyframe_points.foreach_set("co", flat)
            fc.update()
    inv = D0["Hips"].inverted()
    for i in range(3):
        fc = new_act.fcurves.new('pose.bones["Hips"].location', index=i, action_group="Hips")
        fc.keyframe_points.add(n)
        flat = []
        for k in range(n):
            flat += [frames[k], (inv @ delta[k])[i]]
        fc.keyframe_points.foreach_set("co", flat)
        fc.update()
    new_act.use_fake_user = True
    bpy.data.objects.remove(src)
    bpy.data.actions.remove(act)
    made.append((new_act, n))
    print("CLIP", clip["name"], n, "frames", "src", [round(v, 2) for v in Mw.to_euler()], round(Mw.to_scale().x, 3), "hips", round(hs.z, 2))


for c in clips:
    try:
        bake(c)
    except Exception as e:  # noqa: BLE001
        print("FAILED", c["name"], e)

for pb in dst.pose.bones:
    pb.rotation_mode = "QUATERNION"
ad = dst.animation_data_create()


def use(act):
    ad.action = act
    try:
        if act and act.slots:
            ad.action_slot = act.slots[0]
    except Exception:  # noqa: BLE001
        pass


if sheet:
    import mathutils
    cols = 6
    cam_d = bpy.data.cameras.new("c"); cam = bpy.data.objects.new("c", cam_d); scene.collection.objects.link(cam)
    cam_d.type = "ORTHO"; cam_d.ortho_scale = 2.6
    cam.location = (2.2, -6, 2.6)
    cam.rotation_euler = (mathutils.Vector((0, 0, 0.95)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    sd = bpy.data.lights.new("s", "SUN"); sd.energy = 3; so = bpy.data.objects.new("s", sd); scene.collection.objects.link(so)
    so.rotation_euler = (math.radians(50), 0, math.radians(30))
    w = bpy.data.worlds.new("w"); scene.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.3, 0.32, 0.36, 1)
    scene.render.engine = "BLENDER_EEVEE_NEXT"; scene.render.resolution_x = 220; scene.render.resolution_y = 260
    scene.render.image_settings.file_format = "JPEG"
    tmp = os.path.dirname(sheet) + "/_fr"
    os.makedirs(tmp, exist_ok=True)
    names = []
    for act, n in made:
        use(act)
        for k in range(cols):
            scene.frame_set(int(k * (n - 1) / (cols - 1)))
            scene.render.filepath = "%s/%s_%d.jpg" % (tmp, act.name, k)
            bpy.ops.render.render(write_still=True)
        names.append(act.name)
    json.dump({"names": names, "cols": cols, "dir": tmp}, open(sheet + ".json", "w"))

use(None)
ad.action = None
for act, n in made:
    tr = ad.nla_tracks.new(); tr.name = act.name
    st = tr.strips.new(act.name, 0, act)
    try:
        st.action_slot = act.slots[0]
    except Exception:  # noqa: BLE001
        pass
for o in dst_meshes:
    bpy.data.objects.remove(o)
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=True, export_animation_mode="NLA_TRACKS",
                          export_skins=True, export_def_bones=False, export_optimize_animation_size=True,
                          export_force_sampling=True, export_yup=True)
print("WROTE", out, len(made), "clips")
