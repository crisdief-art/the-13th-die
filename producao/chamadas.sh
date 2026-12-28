set -e
B="scale=1098:1920:flags=lanczos,crop=1080:1920,unsharp=5:5:0.5:5:5:0,fps=24,setsar=1"
C="eq=gamma=1.22:contrast=1.04:saturation=1.06,format=yuv420p"; D="eq=gamma=1.15:contrast=1.04:saturation=1.03,format=yuv420p"
S="aformat=sample_rates=48000:channel_layouts=stereo"; Z="setpts=PTS-STARTPTS"; AZ="asetpts=PTS-STARTPTS"
V="highpass=80,acompressor=threshold=-22dB:ratio=3:attack=8:release=160:makeup=1.6,aecho=0.9:0.5:38|71:0.10|0.06,asplit[voz][ch]"
FIM="[m][ch]sidechaincompress=threshold=0.025:ratio=5:attack=15:release=300[cama];[cama][voz][fx]amix=3:normalize=0:duration=first,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000[a]"
OUT="-c:v libx264 -preset medium -crf 18 -maxrate 14M -bufsize 28M -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart"
cd /home/claude
ffmpeg -v error -y -i filme/c4.mp4 -i filme/c5.mp4 -framerate 24 -i filme/abertura24/%03d.jpg -f lavfi -i color=black:s=1080x1920:r=24 -i filme/v4.mp3 -i filme/v5.mp3 -i filme/trilha.wav -i ch2/sfx.wav -filter_complex "
[0:v]$B,$C,trim=start_frame=30:end_frame=102,$Z[a0];[1:v]$B,$C,trim=start_frame=0:end_frame=96,$Z[b];[2:v]trim=end_frame=46,$Z,setsar=1,format=yuv420p[c];[3:v]trim=end_frame=66,setsar=1,format=yuv420p[d];[a0][b][c][d]concat=n=4:v=1:a=0,ass=ch2/leg.ass:fontsdir=filme/fontes[v];
[4:a]$S,atrim=start=1.4,$AZ,adelay=150:all=1[w1];[5:a]$S,adelay=3850:all=1[w2];[w1][w2]amix=2:normalize=0:duration=longest,apad,atrim=0:11.667,$V;
[6:a]$S,atrim=21:32,$AZ,apad,atrim=0:11.667,afade=t=in:d=0.2[m];[7:a]$S[fx];$FIM" -map "[v]" -map "[a]" -t 11.667 $OUT ch2/p.mp4 && mv ch2/p.mp4 "ch2/The 13th Die - Chamada 02.mp4"
ffmpeg -v error -y -i filme2/c1.mp4 -i filme2/c2.mp4 -i filme2/c3.mp4 -framerate 24 -i filme2/abertura13/%03d.jpg -f lavfi -i color=black:s=1080x1920:r=24 -i filme2/v1.mp3 -i filme2/v2.mp3 -i filme2/v3.mp3 -i filme2/trilha.wav -i ch3/sfx.wav -filter_complex "
[0:v]$B,$D,trim=start_frame=30:end_frame=102,$Z[a0];[1:v]$B,$D,split[p][q];[p]trim=start_frame=42:end_frame=66,$Z[b];[q]trim=start_frame=66:end_frame=67,$Z,scale=2160:3840,zoompan=z='1+0.002*on':x='iw/2-iw/zoom/2':y='ih*0.3-ih*0.3/zoom':d=36:s=1080x1920:fps=24,setsar=1,format=yuv420p[b2];
[2:v]$B,$D,trim=start_frame=60:end_frame=108,$Z[c];[3:v]trim=end_frame=46,$Z,setsar=1,format=yuv420p[d];[4:v]trim=end_frame=66,setsar=1,format=yuv420p[e];[a0][b][b2][c][d][e]concat=n=6:v=1:a=0,ass=ch3/leg.ass:fontsdir=filme/fontes[v];
[5:a]$S,highpass=350,lowpass=3200,volume=2dB,adelay=300:all=1[w1];[6:a]$S,atrim=start=1.25,$AZ,afade=t=in:d=0.05,adelay=3350:all=1[w2];[7:a]$S,atrim=0:1.4,$AZ,adelay=5600:all=1[w3];[w1][w2][w3]amix=3:normalize=0:duration=longest,apad,atrim=0:12.167,$V;
[8:a]$S,atrim=4:16.2,$AZ,atrim=0:12.167,volume=-2dB,afade=t=in:d=0.2,afade=t=out:st=11.8:d=0.36[m];[9:a]$S[fx];$FIM" -map "[v]" -map "[a]" -t 12.167 $OUT ch3/p.mp4 && mv ch3/p.mp4 "ch3/The 13th Die - Chamada 03.mp4"
