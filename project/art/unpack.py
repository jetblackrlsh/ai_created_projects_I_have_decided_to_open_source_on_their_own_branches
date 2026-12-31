"""Extract the original film clips without executing any web code."""
import base64
import json
from pathlib import Path

page = Path("index.html").read_text(encoding="utf-8")
clips, _ = json.JSONDecoder().raw_decode(page.split("const films=", 1)[1])
assert len(clips) == 6
Path("cinema").mkdir(exist_ok=True)
for i, clip in enumerate(clips):
    path = Path(f"cinema/chapter{i}.mp4")
    data = base64.b64decode(clip, validate=True)
    if path.exists() and path.read_bytes() != data:
        raise FileExistsError(path)
    path.write_bytes(data)
    print(path, len(data))
