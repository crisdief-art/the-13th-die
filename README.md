# the-13th-die

Robo do canal The 13th Die (YouTube Shorts): microfilmes de suspense, terror psicologico e ficcao cientifica.

- Chaves em Settings > Secrets and variables > Actions: YT_CLIENT_ID, YT_CLIENT_SECRET, YT_REFRESH_TOKEN. Nunca escrever chave em arquivo.
- Cada filme: videos/NN/filme.mp4 (1080x1920) e videos/NN/video.json (titulo, descricao, tags, aprovado).
- Este repositorio e publico: so subir o filme depois que o King Bale aprovar.
- Regras: nada sai sem aprovacao, nada repetido, musica so do ElevenMusic (nunca Suno), licenca conferida antes de publicar, selo de conteudo sintetico sempre ligado.
- Textos (video, bio, chamadas): nunca escrever que foi feito com IA. O selo oficial do YouTube continua ligado; se alguem perguntar, nunca negar.
- Playlists: uma por temporada (temporadas.json), so com os filmes. Temporada 1: filmes 01 a 13.
- Fio da temporada 1 (aprovado em 27/12/2026): cada filme e completo, mas o mesmo vulto aparece em todos, as vezes escondido; pistas se cruzam (3:07, o celular, a mulher de sueter verde); o filme 13 revela quem ele e.
- Dado: 01 = 1, 02 = 13, 03 = 7.
- Ritmo: filmes seg e qui, chamadas de vespera dom e qua, chamadas de pergunta ter e sex, 20h de Brasilia, YouTube e TikTok (@the13thdie, pelo Zernio).
- Depois de publicar, gravar o "id" no video.json.
- Numeros da semana: gh workflow run publicar -R crisdief-art/the-13th-die -f ordem=numeros (so leitura; ler no log as linhas NUMEROS).
- Producao: producao/ tem as receitas (monta-NN.sh, legenda-NN.ass, chamadas*.sh), a cena 3D do dado (dado/; trocar o primeiro numero da lista nums) e as fontes. Os caminhos dos scripts sao do ambiente onde foram feitos: adaptar. material-03 = cenas, vozes e trilha do filme 03, para a chamada de pergunta de 05/01/2027. Trilhas: Made with ElevenMusic.
- Sons: so usar os sons das proprias cenas depois de conferir no espectrograma que nao ha fala.
