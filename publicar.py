"""Robo do The 13th Die (YouTube Shorts).
publicar.txt diz o que fazer: 'conferir' (so confere a chave e o canal) | 'playlists' (uma por temporada) | 'numeros' (views, likes e comentarios, so leitura) | 'NN teste' (privado) | 'NN publico' | 'NN 2027-01-04T20:00' (agendado, Brasilia) | 'NN texto' (troca so titulo, descricao e tags do video ja enviado, pelo "id" do video.json, e a bio do canal).
NN e um filme (01, 02...); cNN e uma chamada (c01, c02...).
Travas: so publica no canal certo, so com "aprovado": true no video.json e nunca repete um titulo que ja esta no canal."""
import json, os, re, subprocess, time
CANAL = "the13thdie"
CHAVES = '"horror short film" "psychological horror" "scary stories" "time paradox" "sci-fi horror" "microfilm" "plot twist"'
def ler_ordem(texto):
    o = texto.split()
    if o in (["conferir"], ["playlists"], ["numeros"]): return None, o[0]
    if len(o) == 2 and re.fullmatch(r"c?\d\d", o[0]) and re.fullmatch(r"teste|publico|texto|\d{4}-\d\d-\d\dT\d\d:\d\d", o[1]): return o[0], o[1]
    raise SystemExit("Ordem invalida em publicar.txt. Nada foi feito.")
def conferir_filme(arq, v, modo):
    if modo != "teste" and v.get("aprovado") is not True: raise SystemExit("Filme ainda nao aprovado. Nada foi publicado.")
    d = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", arq]))
    i = next(s for s in d["streams"] if s["codec_type"] == "video"); som = any(s["codec_type"] == "audio" for s in d["streams"]); t = float(d["format"]["duration"])
    if (i["width"], i["height"]) != (1080, 1920) or not som or not 8 <= t <= 180: raise SystemExit(f"Arquivo fora do padrao: {i['width']}x{i['height']}, {t:.0f}s, som: {som}.")
    if not v["titulo"].strip() or len(v["titulo"]) > 100: raise SystemExit("Titulo vazio ou longo demais.")
def titulos(yt, canal):
    env = canal["contentDetails"]["relatedPlaylists"]["uploads"]; r, pag = set(), None
    while True:
        try: l = yt.playlistItems().list(part="snippet", playlistId=env, maxResults=50, pageToken=pag).execute()
        except Exception as x:
            if "playlistNotFound" in str(x): return r   # canal ainda sem videos
            raise
        r |= {i["snippet"]["title"].strip().lower() for i in l["items"]}; pag = l.get("nextPageToken")
        if not pag: return r
def playlists(yt, canal, novo=None):
    """Uma playlist por temporada (temporadas.json), so com os filmes, em ordem; chamadas ficam de fora. Pode rodar varias vezes: nao repete nada. Filme agendado entra ja e aparece para o publico quando estreia."""
    import glob
    tem = {x["snippet"]["title"]: x["id"] for x in yt.playlists().list(part="snippet", mine=True, maxResults=50).execute().get("items", [])}
    filmes = {p.split("/")[1]: json.load(open(p, encoding="utf-8")).get("id") for p in glob.glob("videos/[0-9][0-9]/video.json")}
    if novo and novo[0] in filmes: filmes[novo[0]] = novo[1]
    for t in json.load(open("temporadas.json", encoding="utf-8")):
        lista = [filmes[n] for n in sorted(filmes) if filmes[n] and t["de"] <= int(n) <= t["ate"]]
        if not lista: continue
        pid = tem.get(t["nome"])
        if not pid:
            pid = yt.playlists().insert(part="snippet,status", body={"snippet": {"title": t["nome"], "description": t["descricao"], "defaultLanguage": "en"}, "status": {"privacyStatus": "public"}}).execute()["id"]; time.sleep(5)
        ja = {i["contentDetails"]["videoId"] for i in yt.playlistItems().list(part="contentDetails", playlistId=pid, maxResults=50).execute().get("items", [])}
        for vid in lista:
            if vid not in ja: yt.playlistItems().insert(part="snippet", body={"snippet": {"playlistId": pid, "resourceId": {"kind": "youtube#video", "videoId": vid}}}).execute(num_retries=3); time.sleep(2)
        q = yt.playlistItems().list(part="contentDetails", playlistId=pid, maxResults=50).execute().get("items", [])
        print("Playlist:", t["nome"], "|", len(q), "filme(s) | https://www.youtube.com/playlist?list="+pid)
def main():
    n, modo = ler_ordem(os.environ.get("ORDEM", "").strip() or open("publicar.txt").read())
    e = {k: os.environ.get(k, "").strip() for k in ("YT_CLIENT_ID", "YT_CLIENT_SECRET", "YT_REFRESH_TOKEN")}
    falta = [k for k, x in e.items() if not x]
    if falta: print("Chaves que faltam:", ", ".join(falta), "- nada a fazer."); return
    from google.oauth2.credentials import Credentials
    from googleapiclient.discovery import build
    from googleapiclient.http import MediaFileUpload as M
    yt = build("youtube", "v3", credentials=Credentials(None, refresh_token=e["YT_REFRESH_TOKEN"], client_id=e["YT_CLIENT_ID"], client_secret=e["YT_CLIENT_SECRET"], token_uri="https://oauth2.googleapis.com/token"))
    c = yt.channels().list(part="snippet,brandingSettings,contentDetails", mine=True).execute().get("items", []); nome = c[0]["snippet"]["title"] if c else "nenhum"
    if re.sub(r"[^a-z0-9]", "", nome.lower()) != CANAL: raise SystemExit(f"A chave abre '{nome}', nao o The 13th Die. Nada foi feito.")
    print("Canal OK:", nome, c[0]["snippet"].get("customUrl", ""))
    try:   # so preenche o que estiver vazio
        b = c[0]["brandingSettings"]; k = b.setdefault("channel", {}); mudou = False
        for campo, valor in (("description", open("bio-youtube.txt", encoding="utf-8").read().strip()), ("keywords", CHAVES)):
            if not k.get(campo) or (modo == 'texto' and campo == 'description' and k[campo].strip() != valor): k[campo] = valor; mudou = True
        if not (b.get("image") or {}).get("bannerExternalUrl"):
            b["image"] = {"bannerExternalUrl": yt.channelBanners().insert(media_body=M("banner.jpg", mimetype="image/jpeg")).execute()["url"]}; mudou = True
        if mudou: yt.channels().update(part="brandingSettings", body={"id": c[0]["id"], "brandingSettings": b}).execute()
        print("Descricao e banner conferidos. Preencheu agora:", mudou)
    except Exception as x: print("Canal nao preenchido:", x)
    if modo == "conferir": return
    if modo == "numeros":   # so leitura
        import glob
        ids = {json.load(open(p, encoding="utf-8")).get("id"): p.split("/")[1] for p in sorted(glob.glob("videos/*/video.json"))}; ids.pop(None, None)
        k = yt.channels().list(part="statistics", id=c[0]["id"]).execute()["items"][0]["statistics"]; print("NUMEROS canal | inscritos", k.get("subscriberCount"), "| views", k.get("viewCount"))
        for v in yt.videos().list(part="snippet,status,statistics", id=",".join(ids)).execute()["items"]:
            z = v["statistics"]; print("NUMEROS", ids[v["id"]], "|", v["status"]["privacyStatus"], "|", v["status"].get("publishAt") or v["snippet"]["publishedAt"], "| views", z.get("viewCount", 0), "| likes", z.get("likeCount", 0), "| comentarios", z.get("commentCount", 0), "|", v["snippet"]["title"])
        return
    if modo == "playlists": playlists(yt, c[0]["id"]); return
    if modo == "texto":   # mantem a estreia e garante o selo de conteudo sintetico
        v = json.load(open(f"videos/{n}/video.json", encoding="utf-8")); i = yt.videos().list(part="snippet", id=v["id"]).execute().get("items", [])
        if not i or i[0]["snippet"]["channelId"] != c[0]["id"]: raise SystemExit("Video nao encontrado neste canal. Nada foi alterado.")
        yt.videos().update(part="snippet", body={"id": v["id"], "snippet": {"title": v["titulo"], "description": v["descricao"], "tags": v["tags"], "categoryId": "24", "defaultLanguage": "en", "defaultAudioLanguage": "en"}}).execute()
        st = yt.videos().list(part="status", id=v["id"]).execute()["items"][0]["status"]
        novo = {"privacyStatus": st["privacyStatus"], "selfDeclaredMadeForKids": False, "containsSyntheticMedia": True, "embeddable": True, "publicStatsViewable": True, "license": "youtube"}
        if st.get("publishAt"): novo["publishAt"] = st["publishAt"]   # mantem a estreia
        r = yt.videos().update(part="status", body={"id": v["id"], "status": novo}).execute(); print("Selo na resposta:", r["status"])
        d = yt.videos().list(part="snippet,status", id=v["id"]).execute()["items"][0]; b = yt.channels().list(part="brandingSettings", id=c[0]["id"]).execute()["items"][0]["brandingSettings"]["channel"].get("description", "")
        ia = lambda x: bool(re.search(r"\bAI\b", x)); print("Texto conferido | IA no video:", ia(d["snippet"]["description"]), "| IA na bio:", ia(b), "|", d["status"]["privacyStatus"], "| estreia:", d["status"].get("publishAt"), "| envio:", d["status"]["uploadStatus"], "| selo:", d["status"].get("containsSyntheticMedia")); return
    p = f"videos/{n}/"; v = json.load(open(p+"video.json", encoding="utf-8")); conferir_filme(p+"filme.mp4", v, modo)
    if v["titulo"].strip().lower() in titulos(yt, c[0]): raise SystemExit("Este titulo ja esta no canal. Nada foi enviado, para nao repetir.")
    s = {"privacyStatus": "public" if modo == "publico" else "private", "selfDeclaredMadeForKids": False, "containsSyntheticMedia": True}
    if modo[0] == "2": s["publishAt"] = modo+":00-03:00"
    q = yt.videos().insert(part="snippet,status", body={"snippet": {"title": v["titulo"], "description": v["descricao"], "tags": v["tags"], "categoryId": "24", "defaultLanguage": "en", "defaultAudioLanguage": "en"}, "status": s}, media_body=M(p+"filme.mp4", mimetype="video/mp4", chunksize=8 << 20, resumable=True))
    r = None
    while r is None: _, r = q.next_chunk(num_retries=5)
    print("Enviado:", modo, "https://youtu.be/"+r["id"])
    if modo != "teste" and n[0] != "c":
        try: playlists(yt, c[0]["id"], (n, r["id"]))
        except Exception as x: print("Playlists:", x)
if __name__ == "__main__": main()
