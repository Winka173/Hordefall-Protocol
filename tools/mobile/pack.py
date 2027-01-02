"""Cleans Meshy models for the game and writes small GLBs into mobile/art.

  blender -b -P pack.py -- manifest.json [name ...]

manifest.json: {"src": "F:/HordefallAssets/cache/cloud3d", "out": ".../mobile/art", "items": {name: {...}}}
tris = face count to reduce a static model to (Tripo models); file may be an absolute path.
item: kind "char" (rigged, kept as is), "prop" (static, bottom centre at the origin), "gun" (barrel along +Z,
origin at the centre); size = height of a char or prop in metres, length of a gun; tex = texture edge in pixels;
yaw = extra turn in degrees; file = name of the source GLB inside src (searched in all folders).
"""
import bpy, sys, json, os, math, glob
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
man = json.load(open(argv[0], encoding="utf-8"))
only = set(argv[1:])


def find(fname):
    hits = glob.glob(os.path.join(man["src"], "*", fname))
    return hits[0] if hits else None


def bounds(objs):
    lo, hi = Vector((1e9,) * 3), Vector((-1e9,) * 3)
    for o in objs:
        m = o.matrix_world
        for v in o.data.vertices:   # the cached bound box lags behind applied transforms
            w = m @ v.co
            lo = Vector(map(min, lo, w)); hi = Vector(map(max, hi, w))
    return lo, hi


def shrink_images(edge):
    for img in bpy.data.images:
        if img.size[0] > edge:
            img.scale(edge, edge)


for name, it in man["items"].items():
    if only and name not in only:
        continue
    src = find(it["file"])
    if not src:
        print("MISSING", name, it["file"]); continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    for o in list(bpy.data.objects):
        if o.type == "MESH" and o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o)
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    for o in meshes:
        for p in o.data.polygons:
            p.use_smooth = True
    shrink_images(it.get("tex", 1024))
    kind = it["kind"]
    if kind != "char":
        for o in bpy.data.objects:
            o.select_set(o.type == "MESH")
        bpy.context.view_layer.objects.active = meshes[0]
        if len(meshes) > 1:
            bpy.ops.object.join()
        ob = bpy.context.view_layer.objects.active
        ob.parent = None
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        if it.get("tris"):
            # a Tripo model comes with hundreds of thousands of faces: weld it and bring it down to the count asked for
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_all(action="SELECT")
            bpy.ops.mesh.remove_doubles(threshold=0.0001)
            bpy.ops.object.mode_set(mode="OBJECT")
            now = sum(len(q.vertices) - 2 for q in ob.data.polygons)
            if now > it["tris"]:
                md = ob.modifiers.new("dec", "DECIMATE")
                md.ratio = it["tris"] / now
                bpy.ops.object.modifier_apply(modifier="dec")
        yaw = it.get("yaw", 0) + (90 if kind == "gun" else 0)   # Meshy puts the muzzle at -X; the game wants it at glTF +Z
        ob.rotation_mode = "XYZ"   # glTF objects come in quaternion mode, where an euler is ignored
        ob.rotation_euler = (0, 0, math.radians(yaw))
        bpy.ops.object.transform_apply(rotation=True)
        lo, hi = bounds([ob])
        d = hi - lo
        ref = max(d.x, d.y, d.z) if kind == "gun" else (d.z if it.get("by", "height") == "height" else max(d.x, d.y))
        s = it["size"] / ref
        ob.scale = (s, s, s)
        bpy.ops.object.transform_apply(scale=True)
        lo, hi = bounds([ob])
        c = (lo + hi) / 2
        ob.location = (-c.x, -c.y, -c.z if kind == "gun" else -lo.z)
        bpy.ops.object.transform_apply(location=True)
        ob.name = name
        for o in list(bpy.data.objects):
            if o != ob:
                bpy.data.objects.remove(o)
        lo, hi = bounds([ob])
        print("PACK", name, kind, "dim", [round(v, 2) for v in (hi - lo)], "tri", sum(len(p.vertices) - 2 for p in ob.data.polygons))
    else:
        lo, hi = bounds(meshes)
        print("PACK", name, kind, "dim", [round(v, 2) for v in (hi - lo)], "minz", round(lo.z, 3),
              "tri", sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in meshes))
    out = os.path.join(man["out"], it.get("dir", kind + "s"), name + ".glb")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=False, export_skins=True,
                              export_image_format="JPEG", export_jpeg_quality=88, export_yup=True,
                              export_apply=False, export_materials="EXPORT")
    print("WROTE", out, os.path.getsize(out) // 1024, "KB")
