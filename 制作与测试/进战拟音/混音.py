from pathlib import Path
import subprocess, math,wave,array
music=Path(__file__).resolve().parent
folder=music.parent.parent/'Godot源码/audio/scroll'
for name,tr in [('engage',[('06_02',0,0,.30,-5),('04_01',78,0,1.68,-1.5),('18_03',360,.10,.95,0),('17_09',303,.23,4.0,-6),('14_02',762,.015,2.8,-8)]),('engage_wild',[('06_02',0,0,.3,-3),('18_03',36,.1,.90,-1),('17_09',5,.24,4.3,-3),('09_06',335,0,.94,-3.5)])]:
 cmd=['ffmpeg','-v','error','-y']
 fx=[]
 for i,(code,delay,start,length,db) in enumerate(tr):
  src=next(music.glob(code+'*.mp3'))
  cmd+=['-ss',str(start),'-t',str(length),'-i',str(src)]
  fx.append(f'[{i}:a]aresample=44100,highpass=f=39,volume={db}dB,afade=t=out:st={length*.59}:d={length*.40},adelay={delay}:all=1[p{i}]')
 fx.append(''.join(f'[p{i}]' for i in range(len(tr)))+f'amix=inputs={len(tr)}:normalize=0:duration=longest,volume=-9dB')
 tmp=music/(name+'_mix.wav')
 subprocess.run(cmd+['-filter_complex',';'.join(fx),'-ar','44100','-ac','2',str(tmp)],check=True)
 with wave.open(str(tmp),'rb') as z:
  dat=array.array('h',z.readframes(z.getnframes()))
  db=20*math.log10(32767/max(map(abs,dat)))-2.8
 subprocess.run(['ffmpeg','-loglevel','error','-y','-i',str(tmp),'-af',f'volume={db}dB',str(folder/(name+'.wav'))],check=True)
 print(name,len(dat)/88200,db)