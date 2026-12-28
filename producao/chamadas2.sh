set -e
cd /home/claude; B="scale=1098:1920:flags=lanczos,crop=1080:1920,unsharp=5:5:0.5:5:5:0,fps=24,setsar=1"
D="eq=gamma=1.15:contrast=1.04:saturation=1.03,format=yuv420p"; C="eq=gamma=1.2:contrast=1.04:saturation=1.04,format=yuv420p"; K="eq=gamma=1.32:contrast=1.06:saturation=0.8,noise=alls=9:allf=t,vignette=PI/4.5,format=yuv420p"
S="aformat=sample_rates=48000:channel_layouts=stereo"; Z="setpts=PTS-STARTPTS"; AZ="asetpts=PTS-STARTPTS"
V="highpass=80,acompressor=threshold=-22dB:ratio=3:attack=8:release=160:makeup=1.6,aecho=0.9:0.5:38|71:0.10|0.06,asplit[voz][ch]"
FIM="[m][ch]sidechaincompress=threshold=0.025:ratio=5:attack=15:release=300[cama];[cama][voz][fx]amix=3:normalize=0:duration=first,loudnorm=I=-14:TP=-2:LRA=11,aresample=48000[a]"
OUT="-c:v libx264 -preset medium -crf 19 -maxrate 14M -bufsize 28M -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart"
ffmpeg -v error -y -i filme2/c4.mp4 -i filme2/c5.mp4 -framerate 24 -i filme2/abertura13/%03d.jpg -f lavfi -i color=black:s=1080x1920:r=24 -i filme2/v5.mp3 -i filme2/v6.mp3 -i filme2/trilha.wav -i ch4/sfx.wav -filter_complex "
[0:v]$B,$D,trim=start_frame=20:end_frame=92,$Z[a0];[1:v]$B,eq=gamma=1.75:contrast=1.14,format=yuv420p,trim=start_frame=62:end_frame=158,$Z,scale=1620:2880,zoompan=z='1+0.38*pow(max(0,on-4)/92,1.6)':x='(iw-iw/zoom)*0.92':y='(ih-ih/zoom)*0.12':d=1:s=1080x1920:fps=24,setsar=1,format=yuv420p[b];
[2:v]trim=end_frame=46,$Z,setsar=1,format=yuv420p[c];[3:v]trim=end_frame=66,setsar=1,format=yuv420p[d];[a0][b][c][d]concat=n=4:v=1:a=0,ass=ch4/leg.ass:fontsdir=filme3/fontes[v];
[4:a]$S,adelay=400:all=1[w1];[5:a]$S,adelay=3600:all=1[w2];[w1][w2]amix=2:normalize=0:duration=longest,apad,atrim=0:11.667,$V;
[6:a]$S,atrim=20:31.6,$AZ,apad,atrim=0:11.667,volume=-3dB,afade=t=in:d=0.2[m];[7:a]$S[fx];$FIM" -map "[v]" -map "[a]" -t 11.667 $OUT ch4/p.mp4 && mv ch4/p.mp4 "ch4/The 13th Die - Chamada 04.mp4"
ffmpeg -v error -y -i filme3/c1.mp4 -i filme3/c2.mp4 -framerate 24 -i filme3/abertura/%03d.jpg -f lavfi -i color=black:s=1080x1920:r=24 -f lavfi -i "color=gray:s=216x384:r=24,noise=alls=100:allf=t,hue=s=0,eq=contrast=1.5:brightness=-0.18" -loop 1 -framerate 24 -i filme3/linhas.png -i filme3/v1.mp3 -i filme3/v2.mp3 -i filme3/trilha.wav -i ch5/sfx.wav -filter_complex "
[0:v]$B,$C,trim=start_frame=60:end_frame=108,$Z[a0];[1:v]$B,$K,split[p][q];[p]trim=start_frame=10:end_frame=50,$Z[b];[q]trim=start_frame=68:end_frame=104,$Z[b2];[4:v]trim=end_frame=4,$Z,scale=1080:1920:flags=neighbor,setsar=1,format=yuv420p[g];
[2:v]trim=end_frame=46,$Z,setsar=1,format=yuv420p[c];[3:v]trim=end_frame=66,setsar=1,format=yuv420p[d];[a0][b][b2][g][c][d]concat=n=6:v=1:a=0[vv];[vv][5:v]overlay=enable='between(n,48,127)':shortest=1[vl];[vl]ass=ch5/leg.ass:fontsdir=filme3/fontes[v];
[6:a]$S,atrim=start=0.15,$AZ,adelay=50:all=1[w1];[7:a]$S,adelay=3300:all=1[w2];[w1][w2]amix=2:normalize=0:duration=longest,apad,atrim=0:10,$V;
[8:a]$S,atrim=2.9:12.9,$AZ,volume=-7dB,afade=t=in:d=0.2,afade=t=out:st=9.6:d=0.4[m];[9:a]$S[fx];$FIM" -map "[v]" -map "[a]" -t 10 $OUT ch5/p.mp4 && mv ch5/p.mp4 "ch5/The 13th Die - Chamada 05.mp4"
