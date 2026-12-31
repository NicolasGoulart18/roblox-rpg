-- Apenas no cliente local de Play. Dados do FBX releito, sem IDs externos.
local rs=game:GetService("RunService")
assert(rs:IsStudio() and rs:IsRunning() and rs:IsClient() and game.PlaceId==0)
assert(game.Name=="Ilhas.rbxlx" and not workspace:FindFirstChild("Enseada FBX"))
assert(#workspace["Ponta da Vigília"]["Forja da Enseada"]:GetDescendants()==355)
local data=game:GetService("ReplicatedStorage"):FindFirstChild("TesteBpy05")
local a=game:GetService("AssetService")
local e=game:GetService("EncodingService")
local function read(k)
    local encoded=if data:FindFirstChild(k.."0") then data[k.."0"].Value..data[k.."1"].Value else data[k].Value
    return e:DecompressBuffer(e:Base64Decode(buffer.fromstring(encoded)),Enum.CompressionAlgorithm.Zstd)
end
local V,C=Vector3.new,CFrame.new
local origin=C(-58,18.45,190)*CFrame.Angles(0,math.rad(12),0)
local model=Instance.new("Model")
model.Name="Enseada FBX"
local args={}
for key,name in {BaseColor="ColorMap", Normal="NormalMap", Roughness="RoughnessMap", Metallic="MetalnessMap"} do
    local size=Vector2.new(512,256)
    local img=assert(a:CreateEditableImage({Size=size}))
    img:WritePixelsBuffer(Vector2.zero,size,read(key))
    args[name]=Content.fromObject(img)
end
local summary={}
for _,name in {"Fornalha","Oficina","Ardosia"} do
    local mesh=assert(a:CreateEditableMesh())
    local raw=read(name)
    local nv=buffer.readu16(raw,0)
    local nt=buffer.readu16(raw,2)
    assert(nt<=20000 and buffer.len(raw)==4+nv*6+nt*18)
    local verts={}
    local uvs={}
    local pos=4
    for i=0,nv-1 do
        local v=V(buffer.readi16(raw,pos),buffer.readi16(raw,pos+4),-buffer.readi16(raw,pos+2))/1000
        verts[i]=mesh:AddVertex(v)
        pos+=6
    end
    for j=1,nt do
        local vi,ui={},{}
        for k=1,3 do
            vi[k]=verts[buffer.readu16(raw,pos)]
            local index=buffer.readu32(raw,pos+2)
            if not uvs[index] then
                uvs[index]=mesh:AddUV(Vector2.new(buffer.readu16(raw,pos+2),buffer.readu16(raw,pos+4))/65535)
            end
            ui[k]=uvs[index]
            pos+=6
        end
        local fid=mesh:AddTriangle(vi[1],vi[2],vi[3])
        mesh:SetFaceUVs(fid,ui)
        local normal=mesh:AddNormal()
        mesh:SetFaceNormals(fid,{normal,normal,normal})
    end
    mesh:RemoveUnused()
    local mid=mesh:GetCenter()
    for _,v in verts do mesh:SetPosition(v,mesh:GetPosition(v)-mid) end
    local p=a:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    p.Name=name
    p.Anchored=true
    p.CanCollide=false
    p.CanQuery=false
    p.CanTouch=false
    p.CFrame=origin*C(mid)
    p.Color=Color3.new(1,1,1)
    a:CreateSurfaceAppearanceAsync(args).Parent=p
    p.Parent=model
    summary[name]={#mesh:GetFaces(),tostring(p.Size)}
end
local function collision(pos,size)
    local p=Instance.new("Part")
    p.Name="Colisor"
    p.Transparency=1
    p.Anchored=true
    p.Size=size
    p.CFrame=origin*C(pos)
    p.Parent=model
end
collision(V(0,-1.7,0),V(27,3.4,20))
for i=0,2 do collision(V(-1,-.3-i*.22,10.45+i*.82),V(8+i*.44,.4,1)) end
collision(V(0,5,-9.46),V(26,10,1))
collision(V(-13,1.34,0),V(1,2.68,19))
collision(V(13,4.6,0),V(1,9.2,19))
collision(V(9,4.8,9.6),V(9,9.6,2.3))
collision(V(-13,5,9),V(1.5,10,1.5))
collision(V(-7,4.45,-4.6),V(8,8.9,6.4))
collision(V(-6,1.82,4),V(3,3.64,2.85))
collision(V(-10,1.2,4),V(3.2,2.4,3.2))
collision(V(6,1.4,-5),V(9,2.8,3.6))
collision(V(10,1.65,5),V(2.7,3.3,2.7))
local island=workspace["Ponta da Vigília"]
local original=island["Forja da Enseada"]
local plants=workspace["Mata da Vigília"]
local kept=0
for _,item in original:GetChildren() do
    if item:IsA("Model") and plants:FindFirstChild(item.Name) then
        kept+=1+#item:GetDescendants()
    elseif item:IsA("BasePart") and (item.Name=="Forno" or item.Name=="Vidro de âmbar") then
        item.Transparency=1
        item.CanCollide=false
        item.Parent=model
    else
        item.Parent=data
    end
end
model.Parent=workspace
summary.total=#model:GetDescendants()
summary.kept=kept
return summary
