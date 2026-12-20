from PIL import Image,ImageDraw,ImageEnhance
import math,os
im=Image.open("pi.png").convert("RGBA"); w=im.width//4
out=os.path.expanduser("~/Desktop/HABLOX-assets/robux-icons/")
sheet=Image.new("RGB",(2048,512))
for i,(n,c) in enumerate([("petplus",(54,150,110)),("pet_disco",(206,66,170)),("pet_cloud",(70,160,236)),("pet_drake",(128,72,220))]):
    S=1024; bg=Image.new("RGB",(S,S),c); d=ImageDraw.Draw(bg)
    lt=tuple(int(x+(255-x)*.22) for x in c)
    for k in range(10):
        a=k*math.pi/5; d.polygon([(S/2,S/2)]+[(S/2+1600*math.cos(a+o),S/2+1600*math.sin(a+o)) for o in(0,math.pi/10)],fill=lt)
    t=im.crop((i*w+(200 if i==1 else 0),0,i*w+w,w)); box=t.getbbox(); t=t.crop(box); k=min(900/t.width,900/t.height); t=t.resize((int(t.width*k),int(t.height*k)),Image.LANCZOS)
    r=t.convert("RGB").point(lambda v:min(255,int((v/255)**.62*275))); r.putalpha(t.getchannel("A"))
    sil=Image.new("RGBA",r.size,(40,20,50,255)); al=r.getchannel("A")
    x,y=(S-r.width)//2,(S-r.height)//2
    for ox,oy in [(math.cos(q*math.pi/8)*14,math.sin(q*math.pi/8)*14) for q in range(16)]: bg.paste(sil,(int(x+ox),int(y+oy)),al)
    bg.paste(r,(x,y),al); bg=bg.resize((512,512),Image.LANCZOS); bg.save(out+"icon_%s.png"%n); sheet.paste(bg,(i*512,0))
sheet.resize((1024,256)).save("pisheet.png")
