#!/bin/sh
# Makes the three sounds from nothing but noise and sine waves. Only needed after changing them. Needs ffmpeg.
cd "$(dirname "$(readlink -f "$0")")" || exit 1
make() { ffmpeg -v error -y -f lavfi -i "$2" -af "$3" -ac 1 -ar 48000 -c:a libvorbis -q:a 3 "$1.ogg"; }
# a thumper: two low beats, the pitch falling as each one lands
beat='sin(2*PI*(52*T+3.2*(1-exp(-T*28))))*exp(-T*11)*min(1,T*400)'
make thumper "aevalsrc='0.8*(if(lt(t,0.32),$(echo "$beat" | sed 's/T/t/g'),0)+if(gte(t,0.32),0.7*$(echo "$beat" | sed 's/T/(t-0.32)/g'),0))':d=0.85:s=48000" "lowpass=f=900"
# wind over the dunes: brown noise that swells and dies
make wind "anoisesrc=c=brown:d=2.6:r=48000:a=0.9:seed=7" "bandpass=f=420:w=500,tremolo=f=1.3:d=0.5,afade=t=in:d=0.7,afade=t=out:st=1.1:d=1.5,volume=24,alimiter=limit=0.7"
# a tick, like a grain on glass
make tick "aevalsrc='0.35*sin(2*PI*1900*t)*exp(-t*260)':d=0.05:s=48000" "anull"
