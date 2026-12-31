"""Python 3.14+. Compacta somente dados da releitura do FBX para a prévia local."""
from pathlib import Path
from compression import zstd
import base64
import json
import struct
import sys

folder = Path(sys.argv[1])

def save(key, raw):
    data = base64.b64encode(zstd.compress(raw, level=8))
    (folder / (key+".b64")).write_bytes(data)
    chunks = [data[i:i+160000] for i in range(0, len(data), 160000)]
    assert len(chunks) <= 2
    for i, chunk in enumerate(chunks):
        name = key + (str(i) if len(chunks)>1 else "")
        (folder / (name+".client.txt")).write_text(f"""
local s=game:GetService("RunService")
assert(s:IsStudio() and s:IsRunning() and s:IsClient() and game.PlaceId==0)
local r=game:GetService("ReplicatedStorage")
local f=r:FindFirstChild("TesteBpy05") or Instance.new("Folder",r)
f.Name="TesteBpy05"
local v=f:FindFirstChild("{name}") or Instance.new("StringValue",f)
v.Name="{name}"
v.Value="{chunk.decode('ascii')}"
return #v.Value
""", encoding="ascii")
    print(key, len(raw), len(data))

for name, vertices, triangles in json.loads((folder/"roundtrip.json").read_text()):
    payload = bytearray(struct.pack("<HH", len(vertices), len(triangles)))
    for v in vertices:
        payload.extend(struct.pack("<hhh", *(round(x*1000) for x in v)))
    for tri in triangles:
        for idx, u, v in tri:
            payload.extend(struct.pack("<HHH", idx, round(u*65535), round((1-v)*65535)))
    save(name, payload)

for k in ["Metallic","BaseColor","Normal","Roughness"]:
    data = (folder/(k+".rgba")).read_bytes()
    assert len(data) == 512*256*4
    save(k, data)
