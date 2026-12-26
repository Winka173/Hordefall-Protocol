import bpy,sys,math,os
from mathutils import Vector
D=os.path.dirname(os.path.abspath(__file__))+"/";a=sys.argv[sys.argv.index('--')+1:];body,clip,fr,out=a[0],a[1],float(a[2]),a[3]
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.fps=30
def imp(p):
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=p);return [o for o in bpy.data.objects if o not in old]
mv=imp(D+'all.glb');act=bpy.data.actions[clip];bd=imp(D+body)
for o in mv:o.hide_render=True
arm=[o for o in bd if o.type=='ARMATURE'][0]
if clip!='rest':
    if arm.animation_data is None:arm.animation_data_create()
    arm.animation_data.action=act;arm.animation_data.action_slot=act.slots[0];sc.frame_set(int(act.frame_range[1]*fr))
m=bpy.data.materials.new('v');m.use_nodes=True;nt=m.node_tree;p=[n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'][0];c=nt.nodes.new('ShaderNodeVertexColor');nt.links.new(c.outputs[0],p.inputs['Base Color']);p.inputs['Roughness'].default_value=.75
ms=[o for o in bd if o.type=='MESH' and o.find_armature()]
for o in ms:
    c.layer_name=o.data.color_attributes[0].name;o.data.materials.clear();o.data.materials.append(m)
bpy.ops.mesh.primitive_plane_add(size=40);g=bpy.context.object;gm=bpy.data.materials.new('g');gm.use_nodes=True;[n for n in gm.node_tree.nodes if n.type=='BSDF_PRINCIPLED'][0].inputs['Base Color'].default_value=(.10,.11,.12,1);g.data.materials.append(gm)
s=bpy.data.lights.new('s','SUN');s.energy=4.2;s.angle=.02;s.color=(1,.93,.8);so=bpy.data.objects.new('s',s);so.rotation_euler=(.8,.12,-.75);sc.collection.objects.link(so)
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.36,.46,.62,1);w.node_tree.nodes['Background'].inputs[1].default_value=.75
sc.render.engine='BLENDER_EEVEE';sc.eevee.taa_render_samples=24;sc.view_settings.view_transform='Standard'
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c"));sc.collection.objects.link(cam);sc.camera=cam;cam.data.type='ORTHO';sc.render.image_settings.file_format='JPEG'
for i,(d,sz,res) in enumerate((((-.55,-1,.42),2.15,900),((.7,.95,.5),2.15,900),((0,-27,23),2.6,900))):
    v=Vector(d).normalized();cam.location=Vector((0,0,.98))+v*12;cam.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=sz;sc.render.resolution_x=sc.render.resolution_y=res;sc.render.filepath=D+out+f'_{i}.jpg';bpy.ops.render.render(write_still=True)
