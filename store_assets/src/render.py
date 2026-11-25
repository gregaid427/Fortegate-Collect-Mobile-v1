import subprocess, sys, os
from PIL import Image
CH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
root=os.path.abspath('src/shots.html')
def shot(query, vw, vh, outW, outH, out):
    dsf=outW/vw
    tmp=out+'.tmp.png'
    for attempt in range(3):
      r=subprocess.run([CH,'--headless=new','--disable-gpu','--hide-scrollbars','--virtual-time-budget=10000',
      f'--force-device-scale-factor={dsf}',f'--window-size={vw},{vh}',f'--screenshot={os.path.abspath(tmp)}',
      f'file://{root}?{query}'],capture_output=True)
      if r.returncode==0 and os.path.exists(tmp): break
    else: raise SystemExit('chrome failed: '+r.stderr.decode()[-500:])
    im=Image.open(tmp).convert('RGB')
    if im.size!=(outW,outH): im=im.resize((outW,outH),Image.LANCZOS)
    im.save(out,optimize=True); os.remove(tmp); print(out,im.size)
os.makedirs('playstore/screenshots',exist_ok=True); os.makedirs('appstore/iphone_6.9',exist_ok=True)
os.makedirs('appstore/iphone_6.5',exist_ok=True); os.makedirs('appstore/ipad_13',exist_ok=True)
only=sys.argv[1:] 
for s in ['1','2','3','4','5','6']:
    if only and s not in only: continue
    shot(f's={s}',1080,1920,1080,1920,f'playstore/screenshots/0{s}.png')
    if only and not os.environ.get("ALL"): continue
    shot(f's={s}',1080,round(2868*1080/1320),1320,2868,f'appstore/iphone_6.9/0{s}.png')
    shot(f's={s}',1080,round(2778*1080/1284),1284,2778,f'appstore/iphone_6.5/0{s}.png')
    shot(f's={s}&tab=1',1440,1920,2064,2752,f'appstore/ipad_13/0{s}.png')
if not only or 'feature' in only:
    shot('s=feature',1024,500,1024,500,'playstore/feature_graphic_1024x500.png')
