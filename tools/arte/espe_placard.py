# Espe en el placard (Cap. 4): recolorea la foto de referencia de Cris (Drive: "espeenclapard1") con el diseño de Espe.
# Uso: python3 tools/arte/espe_placard.py <espeenclapard1.png> <salida-color.png>
# Después: recortar y=220..1260 y pasar a píxeles a 252 de ancho (promedio), 64 colores con dither y limpiar
# los píxeles sueltos (codixel: P.resize, P.quantize {dither:true}, P.cleanup {tol:20}) -> arte/espe-placard.png
# Recolorea la referencia 1 con el diseño de Espe (pelo castaño claro, vincha roja, vestido verde musgo, zapatos bordó)
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import sys
SRC=sys.argv[1]; K=1211/202  # coords "chicas" (202x216) -> grandes
im=Image.open(SRC).convert('RGB'); A=np.asarray(im).astype(float); H,W,_=A.shape
def mask(poly, blur=0):
  m=Image.new('L',(W,H),0); ImageDraw.Draw(m).polygon([(x*K,y*K) for x,y in poly],fill=255)
  if blur: m=m.filter(ImageFilter.GaussianBlur(blur))
  return np.asarray(m).astype(float)/255
def hexc(h): return np.array([int(h[i:i+2],16) for i in (1,3,5)],float)
def ramp(cols, t):  # t 0..1 -> color interpolado
  cols=[hexc(c) for c in cols]; t=np.clip(t,0,1)*(len(cols)-1); i=np.floor(t).astype(int).clip(0,len(cols)-2); f=(t-i)[...,None]
  C=np.array(cols); return C[i]*(1-f)+C[i+1]*f
L=(A[...,0]*.3+A[...,1]*.59+A[...,2]*.11)
R,G,B=A[...,0],A[...,1],A[...,2]
skin=((R>95)&(R-B>40)&(R>G))
white=((L>120)&(np.abs(R-B)<25))
out=A.copy()
# pelo
hair=mask([(84,49),(95,50),(103,54),(108,60),(111,68),(113,80),(113,96),(106,93),(105,82),(104,70),(96,63),(88,63),(82,64),(78,70),(76,84),(73,93),(67,101),(63,110),(61,121),(59,134),(51,133),(49,116),(51,100),(56,86),(62,74),(67,63),(73,55),(78,51)], blur=4)
hand=mask([(56,91),(69,89),(71,104),(60,107),(55,100)],1)
face=mask([(83,73),(101,72),(103,92),(84,93)],0)
skin2=((R>55)&(R-B>22)&(R>G*1.08))
hm=hair*(1-face)*((L<26)|(~skin2))
th=np.clip((L-2)/42,0,1)**.85
hc=ramp(['#140c08','#2c1c12','#47301e','#64462c','#83603c','#a47c50'], th)
out=out*(1-hm[...,None])+hc*hm[...,None]
# vestido (lo marrón de las piernas y el ruedo en la sombra)
dress=mask([(60,118),(66,118),(72,120),(78,119),(85,117),(100,113),(112,110),(113,140),(104,142),(103,150),(80,147),(77,140),(72,150),(66,160),(57,176),(50,178),(50,150),(54,128)], blur=2)
dm=dress*(~skin)*(~white)
td=np.clip((L-4)/95,0,1)**.8*.86
dc=ramp(['#0e120a','#1a2010','#2c331a','#3f4826','#5f6b3a','#7f8c50'], td)
out=out*(1-dm[...,None])+dc*dm[...,None]
# zapatos bordó
sh=mask([(72,170),(80,166),(92,168),(96,175),(96,197),(72,199),(69,190)],1)+mask([(101,168),(108,164),(113,163),(113,197),(102,197)],1)
sm=np.clip(sh,0,1)*(~white)*(L<90)
tz=np.clip((L-2)/60,0,1)**.7
zc=ramp(['#0a0505','#180907','#2c100e','#441a16','#5e2c26'], tz)
out=out*(1-sm[...,None])+zc*sm[...,None]
# vincha roja: una banda curva sobre la cabeza
vm=np.zeros((H,W))
yy,xx=np.mgrid[0:H,0:W]
cx,cy=90.5*K,74.5*K
r=np.hypot((xx-cx)/1.0,(yy-cy)/1.18)
band=((r>15.2*K)&(r<17.9*K)&(yy<67*K)&(xx>72*K)&(xx<110*K)).astype(float)
band*=hair>0.5
vc=np.where((r<16.5*K)[...,None], hexc('#a8282a'), hexc('#6a1a18'))
out=out*(1-band[...,None])+vc*band[...,None]
Image.fromarray(out.clip(0,255).astype('uint8')).save(sys.argv[2])
