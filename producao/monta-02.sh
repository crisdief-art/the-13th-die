set -e
B="scale=1098:1920:flags=lanczos,crop=1080:1920,unsharp=5:5:0.5:5:5:0,fps=24,setsar=1"
C="eq=gamma=1.15:contrast=1.04:saturation=1.03,format=yuv420p"
S="aformat=sample_rates=48000:channel_layouts=stereo"
ffmpeg -v error -y -framerate 24 -i abertura13/%03d.jpg -i c1.mp4 -i c2.mp4 -i c3.mp4 -i c4.mp4 -i c5.mp4 -i v1.mp3 -i v2.mp3 -i v3.mp3 -i v4.mp3 -i v5.mp3 -i v6.mp3 -i trilha.wav -i sfx.wav -f lavfi -i color=black:s=1080x1920:r=24 -filter_complex "
[0:v]trim=end_frame=46,setpts=PTS-STARTPTS,setsar=1,format=yuv420p[a0];
[1:v]$B,$C,trim=start_frame=6:end_frame=116,setpts=PTS-STARTPTS[a1];
[2:v]$B,$C,split[p][q];[p]trim=start_frame=30:end_frame=66,setpts=PTS-STARTPTS[a2];
[q]trim=start_frame=66:end_frame=67,setpts=PTS-STARTPTS,scale=2160:3840,zoompan=z='1+0.0012*on':x='iw/2-iw/zoom/2':y='ih*0.3-ih*0.3/zoom':d=60:s=1080x1920:fps=24,setsar=1,format=yuv420p[a2b];
[3:v]$B,$C,trim=start_frame=24:end_frame=156,setpts=PTS-STARTPTS[a3];[4:v]$B,$C,trim=end_frame=124,setpts=PTS-STARTPTS[a4];
[5:v]$B,eq=gamma=1.75:contrast=1.14,format=yuv420p,trim=end_frame=158,setpts=PTS-STARTPTS,scale=1620:2880,zoompan=z='1+0.38*pow(max(0,on-66)/92,1.6)':x='(iw-iw/zoom)*0.92':y='(ih-ih/zoom)*0.12':d=1:s=1080x1920:fps=24,setsar=1,format=yuv420p[a5];
[14:v]trim=end_frame=36,setsar=1,format=yuv420p[a6];
[a0][a1][a2][a2b][a3][a4][a5][a6]concat=n=8:v=1:a=0,ass=leg.ass:fontsdir=fontes[v];
[1:a]$S,atrim=0.25:4.833,asetpts=PTS-STARTPTS,volume=-3dB,adelay=1917:all=1[n1];[2:a]$S,atrim=1.25:2.75,asetpts=PTS-STARTPTS,afade=t=out:st=1.44:d=0.06,adelay=6500:all=1[n2];
[4:a]$S,atrim=0:5.16,asetpts=PTS-STARTPTS,afade=t=in:d=0.2,volume=-7dB,adelay=16000:all=1[n4];[5:a]$S,atrim=0:6.55,asetpts=PTS-STARTPTS,afade=t=out:st=6.45:d=0.1,adelay=21167:all=1[n5];
[6:a]$S,highpass=350,lowpass=3200,volume=2dB,adelay=2500:all=1[w1];[7:a]$S,adelay=5100:all=1[w2];[8:a]$S,adelay=9000:all=1[w3];[9:a]$S,adelay=12300:all=1[w4];[10:a]$S,adelay=17600:all=1[w5];[11:a]$S,adelay=23300:all=1[w6];
[w1][w2][w3][w4][w5][w6]amix=6:normalize=0:duration=longest,apad,atrim=0:29.25,highpass=80,acompressor=threshold=-22dB:ratio=3:attack=8:release=160:makeup=1.6,aecho=0.9:0.5:38|71:0.10|0.06,asplit[voz][ch];
[12:a]$S,atrim=0:29.25,volume=-4dB[m];[13:a]$S[fx];
[n1][n2][n4][n5][m]amix=5:normalize=0:duration=longest,apad,atrim=0:29.25[amb];[amb][ch]sidechaincompress=threshold=0.025:ratio=6:attack=15:release=350[cama];
[cama][voz][fx]amix=3:normalize=0:duration=first,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000[a]" -map "[v]" -map "[a]" -t 29.25 -c:v libx264 -preset medium -crf 18 -maxrate 16M -bufsize 32M -pix_fmt yuv420p -profile:v high -c:a aac -b:a 192k -movflags +faststart parte.mp4
mv parte.mp4 "The 13th Die - The Countdown.mp4"
