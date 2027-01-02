"""Makes a thin weapon model from a side-view picture: the silhouette is cut out of a grid and given a thickness.

  blender -b -P flat_blade.py -- cut.png out.glb length_m [thickness_m] [cells_along]

cut.png: RGBA, background transparent, tip to the right. The model comes out as the game's guns do: point along glTF +Z,
origin at the centre. Good for blades and other flat things; the picture is the texture on both faces.
"""
import bpy, bmesh, sys
argv = sys.argv[sys.argv.index("--") + 1:]
src, out, length = argv[0], argv[1], float(argv[2])
thick = float(argv[3]) if len(argv) > 3 else 0.02
cells = int(argv[4]) if len(argv) > 4 else 220

bpy.ops.wm.read_factory_settings(use_empty=True)
img = bpy.data.images.load(src)
w, h = img.size
px = list(img.pixels)          # rows from the bottom, RGBA floats
def alpha(x, y):
    return px[(min(h - 1, max(0, y)) * w + min(w - 1, max(0, x))) * 4 + 3]
xs = [x for x in range(0, w, 2) for y in range(0, h, 2) if alpha(x, y) > 0.5]
ys = [y for x in range(0, w, 2) for y in range(0, h, 2) if alpha(x, y) > 0.5]
x0, x1, y0, y1 = min(xs), max(xs) + 1, min(ys), max(ys) + 1
step = (x1 - x0) / cells
k = length / (x1 - x0)
bm = bmesh.new()
uv = bm.loops.layers.uv.new("UVMap")
verts = {}
def vert(i, j):
    if (i, j) not in verts:
        verts[(i, j)] = bm.verts.new((0.0, -((x0 + i * step) - (x0 + x1) / 2) * k, ((y0 + j * step) - (y0 + y1) / 2) * k))
    return verts[(i, j)]
rows = int((y1 - y0) / step) + 1
n = 0
for i in range(cells):
    for j in range(rows):
        cx, cy = int(x0 + (i + 0.5) * step), int(y0 + (j + 0.5) * step)
        if alpha(cx, cy) > 0.5:
            f = bm.faces.new((vert(i, j), vert(i + 1, j), vert(i + 1, j + 1), vert(i, j + 1)))
            for lp, (a, b) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))):
                lp[uv].uv = ((x0 + a * step) / w, (y0 + b * step) / h)
            n += 1
me = bpy.data.meshes.new("blade")
bm.to_mesh(me)
bm.free()
ob = bpy.data.objects.new("blade", me)
bpy.context.scene.collection.objects.link(ob)
bpy.context.view_layer.objects.active = ob
ob.select_set(True)
# the flat of it needs no grid: only the outline keeps its points
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.dissolve_limited(angle_limit=0.02)
bpy.ops.mesh.quads_convert_to_tris(quad_method="BEAUTY", ngon_method="BEAUTY")
bpy.ops.object.mode_set(mode="OBJECT")
md = ob.modifiers.new("solid", "SOLIDIFY")
md.thickness = thick
md.offset = 0.0
bpy.ops.object.modifier_apply(modifier="solid")
img.scale(1024, max(2, int(1024 * h / w)))      # after the cut-out was read: the texture itself can be small
mat = bpy.data.materials.new("blade")
mat.use_nodes = True
tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
tex.image = img
mat.node_tree.links.new(mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"], tex.outputs["Color"])
me.materials.append(mat)
for p in me.polygons:
    p.use_smooth = False
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=False, export_yup=True,
                          export_image_format="JPEG", export_jpeg_quality=88, export_materials="EXPORT")
print("FLAT", out, "cells", n, "tris", sum(len(p.vertices) - 2 for p in me.polygons), "size", round(length, 2), round((y1 - y0) * k, 2))
