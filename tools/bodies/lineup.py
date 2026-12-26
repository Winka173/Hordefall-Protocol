# blender -b -t 4 -P lineup.py -- out.jpg name name ... : bodies side by side at rest,
# front above, back below, with the colours of their class filled in.
import bpy,sys,os,json,struct,re,math,numpy as np
from mathutils import Vector
H=os.path.dirname(os.path.abspath(__file__));a=sys.argv[sys.argv.index('--')+1:];out,names=a[0],a[1:]
src=open(H+'/../../game/attire.gd',encoding='utf8').read();jobs=[json.loads(x) for x in re.findall(r'^\t(\{"c".*?\})',src[src.index('const JOBS'):src.index('const PILOTS')],re.M)]
lin=lambda h:np.array([(lambda c:c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4)(int(h[i:i+2],16)/255) for i in(0,2,4)])
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
m=bpy.data.materials.new('v');m.use_nodes=True;nt=m.node_tree;p=[n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'][0];c=nt.nodes.new('ShaderNodeVertexColor');c.layer_name='c';nt.links.new(c.outputs[0],p.inputs['Base Color']);p.inputs['Roughness'].default_value=.8
for i,n in enumerate(names):
    b=open(f'{H}/{n}.glb','rb').read();k=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+k]);o=28+k;at=j['meshes'][0]['primitives'][0]['attributes']
    def acc(x,dt,w):
        q=j['accessors'][at[x]];v=j['bufferViews'][q['bufferView']];return np.frombuffer(b,dt,q['count']*w,o+v.get('byteOffset',0)).reshape(-1,w).astype(float)
    P=acc('POSITION','<f4',3);C=acc('COLOR_0','<u2',4)[:,:3]/65535;P=np.stack([P[:,0],-P[:,2],P[:,1]],-1)
    if 'TEXCOORD_0' in at:
        s=(acc('TEXCOORD_0','<f4',2)[:,0]*8).astype(int);r=jobs[int(n[1:])] if n[0]=='j' else dict(c="5f8f86",p="3a4350",g="4a3a2c",k="e2d6bd");r=r if n[0]!="z" else dict(c=["8a6a3f","5d7360","4f6d85","8f8a7c","7a3f34"][i%5],p=["4d5a66","5a4c3c","3e4a45"][i%3],g="5a4632",k="c98a35",skin=["a8a290","98a188","b3a596"][i%3]);pal=[np.ones(3)*.5]+[lin(r[x]) for x in'cpgk']+[lin(r.get('skin',"bd875c"))];C=C*2*np.array(pal)[s]
    for back in(0,1):
        me=bpy.data.meshes.new(n);Q=P*([-1,-1,1] if back else 1)+[i*1.15,0,-2.05*back];me.from_pydata(Q.tolist(),[],np.arange(len(P)).reshape(-1,3).tolist());l=me.color_attributes.new('c','FLOAT_COLOR','POINT');l.data.foreach_set('color',np.concatenate([np.clip(C*1.7,0,1),np.ones((len(C),1))],1).ravel());me.materials.append(m);sc.collection.objects.link(bpy.data.objects.new(n,me))
s=bpy.data.lights.new('s','SUN');s.energy=4;s.color=(1,.93,.8);so=bpy.data.objects.new('s',s);so.rotation_euler=(.8,.12,-.6);sc.collection.objects.link(so);s.use_shadow=False
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.36,.46,.62,1);w.node_tree.nodes['Background'].inputs[1].default_value=.8
sc.render.engine='BLENDER_EEVEE';sc.eevee.taa_render_samples=16;sc.view_settings.view_transform='Standard';W=1.15*len(names)+.6
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c"));sc.collection.objects.link(cam);sc.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=W;v=Vector((0,-1,.28)).normalized();cam.location=Vector(((len(names)-1)*.575,0,-.1))+v*20;cam.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler()
sc.render.resolution_x=2000;sc.render.resolution_y=int(2000*4.25/W);sc.render.image_settings.file_format='JPEG';sc.render.filepath=out;bpy.ops.render.render(write_still=True)
