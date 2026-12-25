"""Genera un MP3 por frase y por rival: assets/audio/frases/<rival>/<md5 del texto>.mp3"""
import asyncio, hashlib, re, sys
from pathlib import Path

# rival: (voz, velocidad, tono)
VOCES = {
    "pulpero":  ("es-AR-TomasNeural", "-5%",  "-8Hz"),
    "payador":  ("es-AR-TomasNeural", "-15%", "+4Hz"),
    "matrero":  ("es-AR-TomasNeural", "+0%",  "-18Hz"),
    "mandinga": ("es-AR-TomasNeural", "-12%", "-28Hz"),
    "tata":     ("es-AR-TomasNeural", "-22%", "-35Hz"),
}

def leer_frases():
    const, rival, out = None, None, []
    for linea in Path("scripts/TrucoQuotes.gd").read_text(encoding="utf-8").splitlines():
        if m := re.match(r"const (\w+)", linea):
            const, rival = m[1], None
        elif m := re.match(r'\s*"(\w+)":\s*\[', linea):
            rival = m[1]
        elif const and (m := re.match(r'\s*"(.*)",?\s*(#.*)?$', linea)):
            texto = m[1].replace('\\"', '"')
            if rival:
                quienes = [rival]
            elif const == "PULPERIA_RUMORS":
                quienes = ["pulpero"]
            else:
                quienes = list(VOCES)
            out += [(q, texto) for q in quienes if q in VOCES]
    return out

async def main():
    frases = leer_frases()
    print(len(frases), "audios")
    if "--lista" in sys.argv:
        return
    import edge_tts
    for rival, texto in frases:
        destino = Path("assets/audio/frases", rival, hashlib.md5(texto.encode()).hexdigest() + ".mp3")
        if destino.exists():
            continue
        destino.parent.mkdir(parents=True, exist_ok=True)
        voz, velocidad, tono = VOCES[rival]
        temporal = destino.with_suffix(".tmp")
        await edge_tts.Communicate(texto, voz, rate=velocidad, pitch=tono).save(str(temporal))
        temporal.rename(destino)

asyncio.run(main())
