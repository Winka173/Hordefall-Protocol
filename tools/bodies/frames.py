# frames.py x.avi outdir every : MJPEG frames of a Godot movie
import sys,struct,pathlib
b=open(sys.argv[1],'rb').read();o=pathlib.Path(sys.argv[2]);o.mkdir(parents=True,exist_ok=True)
for f in o.glob('*.jpg'):f.unlink()
i=b.find(b'movi')+4;n=0;k=int(sys.argv[3])
while i<len(b)-8:
    t=b[i:i+4];s=struct.unpack('<I',b[i+4:i+8])[0]
    if t in(b'00db',b'00dc'):
        if n%k==0:(o/f'{n:04d}.jpg').write_bytes(b[i+8:i+8+s])
        n+=1
    elif t==b'idx1':break
    i+=8+s+(s&1)
print(n)
