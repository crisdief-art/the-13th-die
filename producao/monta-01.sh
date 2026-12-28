set -e
X="scale=1098:1920:flags=lanczos,crop=1080:1920,unsharp=5:5:0.5:5:5:0,eq=gamma=1.22:contrast=1.04:saturation=1.06,fps=24,setsar=1,format=yuv420p"
ffmpeg -v error -y -framerate 24 -i abertura24/%03d.jpg -i c1.mp4 -i c2.mp4 -i c3.mp4 -i c4.mp4 -i c5.mp4 -i v1.mp3 -i v2.mp3 -i v3.mp3 -i v4.mp3 -i v5.mp3 -i trilha.wav -i sfx.wav -f lavfi -i color=black:s=1080x1920:r=24 -filter_complex "
[0:v]trim=end_frame=46,setpts=PTS-STARTPTS,setsar=1,format=yuv420p[a0];
[1:v]$X,trim=end_frame=120,setpts=PTS-STARTPTS[a1];[2:v]$X,trim=end_frame=122,setpts=PTS-STARTPTS[a2];[3:v]$X,trim=end_frame=110,setpts=PTS-STARTPTS[a3];
[4:v]$X,trim=end_frame=144,setpts=PTS-STARTPTS[a4];[5:v]$X,trim=end_frame=156,setpts=PTS-STARTPTS[a5];[13:v]trim=end_frame=32,setsar=1,format=yuv420p[a6];
[a0][a1][a2][a3][a4][a5][a6]concat=n=7:v=1:a=0,ass=leg.ass:fontsdir=fontes[v];
[1:a]aformat=sample_rates=48000:channel_layouts=stereo,atrim=0:5,afade=t=out:st=4.8:d=0.2,volume=3dB,adelay=1917:all=1[n1];
[2:a]aformat=sample_rates=48000:channel_layouts=stereo,atrim=0:5.08,afade=t=in:d=0.2,afade=t=out:st=4.9:d=0.18,volume=-14dB,adelay=6917:all=1[n2];
[3:a]aformat=sample_rates=48000:channel_layouts=stereo,atrim=0:4.58,afade=t=out:st=2.6:d=0.6,volume=-5dB,adelay=12000:all=1[n3];
[4:a]aformat=sample_rates=48000:channel_layouts=stereo,atrim=0:6,afade=t=out:st=5.8:d=0.2,volume=4dB,adelay=16583:all=1[n4];
[5:a]aformat=sample_rates=48000:channel_layouts=stereo,atrim=0:6.5,afade=t=out:st=6.4:d=0.1,volume=-2dB,adelay=22583:all=1[n5];
[6:a]aformat=sample_rates=48000:channel_layouts=stereo,adelay=2350:all=1[w1];[7:a]aformat=sample_rates=48000:channel_layouts=stereo,adelay=7200:all=1[w2];[8:a]aformat=sample_rates=48000:channel_layouts=stereo,adelay=13000:all=1[w3];[9:a]aformat=sample_rates=48000:channel_layouts=stereo,adelay=17100:all=1[w4];[10:a]aformat=sample_rates=48000:channel_layouts=stereo,adelay=25000:all=1[w5];
[w1][w2][w3][w4][w5]amix=5:normalize=0:duration=longest,apad,atrim=0:30.417,highpass=80,acompressor=threshold=-22dB:ratio=3:attack=8:release=160:makeup=1.5,aecho=0.9:0.5:38|71:0.10|0.06,asplit[voz][chave];
[11:a]aformat=sample_rates=48000:channel_layouts=stereo,atrim=0:30.417,volume=-3dB,afade=t=out:st=30:d=0.4[mus];
[12:a]aformat=sample_rates=48000:channel_layouts=stereo[fx];
[n1][n2][n3][n4][n5][mus]amix=6:normalize=0:duration=longest,apad,atrim=0:30.417[amb];
[amb][chave]sidechaincompress=threshold=0.03:ratio=5:attack=20:release=350[cama];
[cama][voz][fx]amix=3:normalize=0:duration=first,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000[a]" -map "[v]" -map "[a]" -t 30.417 -c:v libx264 -preset medium -crf 18 -maxrate 14M -bufsize 28M -pix_fmt yuv420p -profile:v high -c:a aac -b:a 192k -movflags +faststart parte.mp4
mv parte.mp4 "The 13th Die - Dont Open the Door.mp4"
