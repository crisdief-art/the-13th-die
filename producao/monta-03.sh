set -e
B="scale=1098:1920:flags=lanczos,crop=1080:1920,unsharp=5:5:0.5:5:5:0,fps=24,setsar=1"; C="eq=gamma=1.2:contrast=1.04:saturation=1.04,format=yuv420p"
K="eq=gamma=1.32:contrast=1.06:saturation=0.8,noise=alls=9:allf=t,vignette=PI/4.5,format=yuv420p"; K2="eq=gamma=1.65:contrast=1.08:saturation=0.85,noise=alls=9:allf=t,format=yuv420p"; Z="setpts=PTS-STARTPTS"; S="aformat=sample_rates=48000:channel_layouts=stereo"; AZ="asetpts=PTS-STARTPTS"
ffmpeg -v error -y -framerate 24 -i abertura/%03d.jpg -i c1.mp4 -i c2.mp4 -i c3.mp4 -i c4.mp4 -i c5.mp4 -i v1.mp3 -i v2.mp3 -i v3.mp3 -i v4.mp3 -i v5.mp3 -i trilha.wav -i sfx.wav -f lavfi -i color=black:s=1080x1920:r=24 -f lavfi -i "color=gray:s=216x384:r=24,noise=alls=100:allf=t,hue=s=0,eq=contrast=1.5:brightness=-0.18" -loop 1 -framerate 24 -i linhas.png -filter_complex "
[0:v]trim=end_frame=46,$Z,setsar=1,format=yuv420p[a0];[1:v]$B,$C,trim=start_frame=34:end_frame=109,$Z[a1];
[2:v]$B,$K,split[p][q];[p]trim=start_frame=14:end_frame=50,$Z[a2];[q]trim=start_frame=68:end_frame=150,$Z[a3];
[3:v]$B,$C,trim=end_frame=124,$Z[a4];[4:v]$B,$C,trim=start_frame=4:end_frame=121,$Z[a5];
[5:v]$B,$K2,split[r][s];[r]trim=end_frame=10,$Z,format=yuv420p[a6];[14:v]trim=end_frame=4,$Z,scale=1080:1920:flags=neighbor,setsar=1,format=yuv420p[g];[s]trim=start_frame=30:end_frame=158,$Z[a7];[13:v]trim=end_frame=44,setsar=1,format=yuv420p[a8];
[a0][a1][a2][a3][a4][a5][a6][g][a7][a8]concat=n=10:v=1:a=0[vv];[vv][15:v]overlay=enable='between(n,121,238)+between(n,480,621)':shortest=1[vl];[vl]ass=leg.ass:fontsdir=fontes[v];
[1:a]$S,atrim=1.4:4.5,$AZ,adelay=1917:all=1[n1];[2:a]$S,atrim=0.6:5.5,$AZ,volume=2dB,adelay=5042:all=1[n2];[3:a]$S,atrim=0:5.1,$AZ,adelay=9958:all=1[n3];[4:a]$S,atrim=0.17:5,$AZ,volume=-8dB,adelay=15125:all=1[n4];[5:a]$S,atrim=0.6:6.4,$AZ,volume=-7dB,afade=t=out:st=5.7:d=0.1,adelay=20000:all=1[n5];
[6:a]$S,adelay=2400:all=1[w1];[7:a]$S,adelay=7600:all=1[w2];[8:a]$S,adelay=10300:all=1[w3];[9:a]$S,adelay=16200:all=1[w4];[10:a]$S,adelay=22000:all=1[w5];
[w1][w2][w3][w4][w5]amix=5:normalize=0:duration=longest,apad,atrim=0:27.75,highpass=80,acompressor=threshold=-22dB:ratio=3:attack=8:release=160:makeup=1.6,aecho=0.9:0.5:38|71:0.10|0.06,asplit[voz][ch];
[11:a]$S,atrim=0:27.75,volume=-8dB,afade=t=out:st=27.2:d=0.5[m];[12:a]$S[fx];
[n1][n2][n3][n4][n5][m]amix=6:normalize=0:duration=longest,apad,atrim=0:27.75[amb];[amb][ch]sidechaincompress=threshold=0.025:ratio=6:attack=15:release=350[cama];
[cama][voz][fx]amix=3:normalize=0:duration=first,loudnorm=I=-14:TP=-2:LRA=11,aresample=48000[a]" -map "[v]" -map "[a]" -t 27.75 -c:v libx264 -preset medium -crf 19 -maxrate 14M -bufsize 28M -pix_fmt yuv420p -profile:v high -c:a aac -b:a 192k -movflags +faststart parte.mp4
mv parte.mp4 "The 13th Die - Camera 13.mp4"
