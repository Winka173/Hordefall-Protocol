# blender -b -t 4 -P zoo.py -- out.jpg name name ... : beasts at rest, three
# quarters from the front above, from behind below.
import bpy,sys,os,json,struct,math,numpy as np
from mathutils import Vector
H=os.path.dirname(os.path.abspath(__file__));a=sys.argv[sys.argv.index('--')+1:];out,names=a[0],a[1:];step=float(os.environ.get('STEP',2.));cols=int(os.environ.get('COLS',3));yaws=[float(x) for x in os.environ.get('YAWS','50,215').split(',')]
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
m=bpy.data.materials.new('v');m.use_nodes=True;nt=m.node_tree;p=[n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'][0];c=nt.nodes.new('ShaderNodeVertexColor');c.layer_name='c';nt.links.new(c.outputs[0],p.inputs['Base Color']);p.inputs['Roughness'].default_value=.9
rows=0
for i,n in enumerate(names):
    b=open(f'{H}/{n}.glb','rb').read();k=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+k]);o=28+k;at=j['meshes'][0]['primitives'][0]['attributes']
    def acc(x,dt,w):
        q=j['accessors'][at[x]];v=j['bufferViews'][q['bufferView']];return np.frombuffer(b,dt,q['count']*w,o+v.get('byteOffset',0)).reshape(-1,w).astype(float)
    P=acc('POSITION','<f4',3);C=acc('COLOR_0','<u2',4)[:,:3]/65535;P=np.stack([P[:,0],-P[:,2],P[:,1]],-1)
    for back,y in enumerate(yaws):
        t=math.radians(y);R=np.array([[math.cos(t),-math.sin(t),0],[math.sin(t),math.cos(t),0],[0,0,1]]);r=(i//cols)*len(yaws)+back;rows=max(rows,r+1)
        me=bpy.data.meshes.new(n);Q=P@R.T+[(i%cols)*step,r*-step*1.35,0];me.from_pydata(Q.tolist(),[],np.arange(len(P)).reshape(-1,3).tolist());l=me.color_attributes.new('c','FLOAT_COLOR','POINT');l.data.foreach_set('color',np.concatenate([np.clip(C*1.9,0,1),np.ones((len(C),1))],1).ravel());me.materials.append(m);sc.collection.objects.link(bpy.data.objects.new(n,me))
s=bpy.data.lights.new('s','SUN');s.energy=3.6;s.color=(1,.93,.8);so=bpy.data.objects.new('s',s);so.rotation_euler=(.8,.12,-.6);sc.collection.objects.link(so);s.use_shadow=False
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.36,.46,.62,1);w.node_tree.nodes['Background'].inputs[1].default_value=.8
n=min(cols,len(names));W=step*n+.3;v=Vector((0,-1,.62)).normalized();tall=math.sin(math.atan(1/.62)*0+math.atan(.62));Hh=rows*step*1.35*tall+1.3
sc.render.engine='BLENDER_EEVEE';sc.eevee.taa_render_samples=16;sc.view_settings.view_transform='Standard'
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c"));sc.collection.objects.link(cam);sc.camera=cam;cam.data.type='ORTHO';cam.data.sensor_fit='HORIZONTAL';cam.data.ortho_scale=W;cam.location=Vector(((n-1)*step/2,-(rows-1)*step*1.35/2,.6))+v*30;cam.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler()
sc.render.resolution_x=1800;sc.render.resolution_y=int(1800*Hh/W);sc.render.image_settings.file_format='JPEG';sc.render.filepath=out;bpy.ops.render.render(write_still=True)
