# blender -b -P mp4.py -- out.mp4 dirA dirB ... : stills to one mp4 (h264)
import bpy,sys,glob,os
a=sys.argv[sys.argv.index('--')+1:]
s=bpy.context.scene;s.sequence_editor_create()
ed=s.sequence_editor;st=ed.strips if hasattr(ed,'strips') else ed.sequences
at=1
for d in a[1:]:
    f=sorted(os.path.basename(x) for x in glob.glob(d+'/*.jpg'))
    q=st.new_image(name=os.path.basename(d),filepath=os.path.join(d,f[0]),channel=1,frame_start=at)
    for x in f[1:]:q.elements.append(x)
    at+=len(f)
s.frame_start=1;s.frame_end=at-1
r=s.render;r.resolution_x=1280;r.resolution_y=720;r.resolution_percentage=100;r.fps=30;r.use_sequencer=True
s.view_settings.view_transform='Standard'
im=r.image_settings
if hasattr(im,'media_type'):im.media_type='VIDEO'
im.file_format='FFMPEG'
r.ffmpeg.format='MPEG4';r.ffmpeg.codec='H264';r.ffmpeg.constant_rate_factor='HIGH';r.ffmpeg.ffmpeg_preset='GOOD'
r.filepath=a[0]
bpy.ops.render.render(animation=True)
