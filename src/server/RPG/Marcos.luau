--!strict
-- Provas de pontaria no santuário: alvos que aparecem por pouco tempo e tochas que se apagam.
-- Combate informa cada tiro; aqui se decide o que foi acertado e quando a prova está vencida.
local Marcos = {}
Marcos.__index = Marcos

type Marco = { modelo: Model, meio: Vector3, ate: number, vale: boolean }
type Regra = { tipo: string, total: number, dura: number, juntos: number? }
export type Marcos = typeof(setmetatable({} :: {
	jogador: Player, lugar: Model, centro: Vector3, regra: Regra, molde: Model,
	marcos: { Marco }, feito: number, aoPasso: (number, Vector3?) -> (), sorte: Random,
}, Marcos))

local LONGE_DA_FONTE, FOLGA = 11.5, 1.9
local ESCALA = { Alvos = 0.55, Tochas = 0.6 }

local function plano(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Lugar livre no pátio, com chão. Devolve nada quando há pedra, pedestal ou gente ali.
local function livre(centro: Vector3, volta: number): Vector3?
	local ponto = centro + Vector3.new(math.sin(volta), 0, math.cos(volta)) * LONGE_DA_FONTE
	local filtro = RaycastParams.new()
	filtro.RespectCanCollide = true
	local chao = workspace:Raycast(ponto + Vector3.new(0, 2, 0), Vector3.new(0, -9, 0), filtro)
	-- Em cima de pedestal ou banco não vale: só o piso.
	if not chao or chao.Position.Y > centro.Y - 1.2 then return nil end
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(chao.Position + Vector3.new(0, 2.2, 0)), Vector3.new(3, 3.4, 3)) do
		if p.CanCollide then return nil end
	end
	return chao.Position
end

local function acender(modelo: Model, acesa: boolean)
	modelo:SetAttribute("Aceso", acesa)
	for _, d in modelo:GetDescendants() do
		if d:IsA("Fire") or d:IsA("ParticleEmitter") or d:IsA("Light") then
			d.Enabled = acesa
			if d:IsA("Fire") then
				d.Size, d.Heat, d.Color, d.SecondaryColor = 5, 9, Color3.fromRGB(40, 92, 255), Color3.fromRGB(84, 20, 210)
			elseif d:IsA("PointLight") then
				d.Color, d.Range, d.Brightness = Color3.fromRGB(130, 170, 255), 12, 1.4
			end
		elseif d:IsA("SurfaceAppearance") then
			-- Sem fogo, a brasa pintada na malha também escurece.
			d.Color = if acesa then Color3.new(1, 1, 1) else Color3.fromRGB(120, 122, 128)
		elseif d:IsA("BasePart") and d.Name == "Brasa" then
			d.Material = Enum.Material.Neon
			d.Color, d.Transparency = Color3.fromRGB(120, 180, 255), if acesa then 0.2 else 1
		end
	end
end

function Marcos._por(self: Marcos, chao: Vector3, agora: number)
	local modelo = self.molde:Clone()
	modelo.Name = if self.regra.tipo == "Alvos" then "Alvo da prova" else "Tocha da prova"
	modelo:ScaleTo(modelo:GetScale() * (ESCALA :: any)[self.regra.tipo])
	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored, d.Locked = true, true end
	end
	local para = plano(self.centro - chao)
	-- A face do alvo olha para -X. Ele fica virado para a fonte.
	local pose = CFrame.lookAlong(chao, para) * CFrame.Angles(0, math.rad(-90), 0)
	local eixo = modelo:FindFirstChild("Palha") or modelo:FindFirstChild("Braseiro")
	modelo.PrimaryPart = if eixo and eixo:IsA("BasePart") then eixo else modelo:FindFirstChildWhichIsA("BasePart", true)
	modelo:PivotTo(pose)
	local caixa, tamanho = modelo:GetBoundingBox()
	modelo:PivotTo(modelo:GetPivot() + Vector3.new(0, chao.Y - (caixa.Position.Y - tamanho.Y / 2), 0))
	local peca = modelo.PrimaryPart
	local meio = if peca then peca.Position else chao + Vector3.new(0, 2, 0)
	modelo:SetAttribute("Dono", self.jogador.UserId)
	modelo:AddTag("MarcoDaProva")
	if self.regra.tipo == "Tochas" then
		meio += Vector3.new(0, tamanho.Y * 0.3, 0)
		acender(modelo, false)
	end
	modelo:SetAttribute("Meio", meio)
	modelo.Parent = self.lugar
	table.insert(self.marcos, { modelo = modelo, meio = meio, ate = agora + self.regra.dura, vale = true })
end

-- Falso quando o pátio não tem espaço para montar a prova.
function Marcos.novo(jogador: Player, lugar: Model, centro: Vector3, regra: Regra, molde: Model, aoPasso: (number, Vector3?) -> ()): Marcos?
	local self = setmetatable({
		jogador = jogador, lugar = lugar, centro = centro, regra = regra, molde = molde,
		marcos = {}, feito = 0, aoPasso = aoPasso, sorte = Random.new(),
	}, Marcos)
	if regra.tipo == "Tochas" then
		local livres: { Vector3 } = {}
		for n = 0, 23 do
			local chao = livre(centro, n * math.pi / 12)
			if chao then table.insert(livres, chao) end
		end
		if #livres < regra.total then return nil end
		for n = 1, regra.total do
			self:_por(livres[1 + math.floor((n - 1) * (#livres - 1) / math.max(1, regra.total - 1))], os.clock())
		end
	end
	aoPasso(0)
	return self
end

-- Troca os alvos vencidos e apaga as tochas antigas. Verdadeiro quando a prova foi vencida.
function Marcos.atualizar(self: Marcos, agora: number, corpo: Vector3): boolean
	if self.feito >= self.regra.total then return true end
	if self.regra.tipo == "Tochas" then
		for _, m in self.marcos do
			if m.modelo:GetAttribute("Aceso") and agora >= m.ate then
				acender(m.modelo, false)
				self.feito -= 1
				self.aoPasso(self.feito)
			end
		end
		return false
	end
	for n = #self.marcos, 1, -1 do
		local m = self.marcos[n]
		if agora >= m.ate or not m.vale then
			m.modelo:Destroy()
			table.remove(self.marcos, n)
		end
	end
	for _ = 1, 10 do
		if #self.marcos >= (self.regra.juntos or 1) then break end
		local chao = livre(self.centro, self.sorte:NextNumber(0, 2 * math.pi))
		-- Nem em cima do jogador, nem escondido atrás da fonte.
		if not chao or plano(chao - corpo).Magnitude < 6 then continue end
		local filtro = RaycastParams.new()
		filtro.RespectCanCollide = true
		filtro.FilterDescendantsInstances = { self.jogador.Character :: Instance }
		local alto = chao + Vector3.new(0, 2, 0)
		if workspace:Raycast(corpo, alto - corpo, filtro) then continue end
		self:_por(chao, agora)
	end
	return false
end

function Marcos._acertar(self: Marcos, m: Marco, agora: number)
	if not m.vale or not m.modelo.Parent or self.feito >= self.regra.total then return end
	if self.regra.tipo == "Tochas" then
		m.ate = agora + self.regra.dura
		if m.modelo:GetAttribute("Aceso") then return end
		acender(m.modelo, true)
	else
		m.vale = false
	end
	self.feito += 1
	self.aoPasso(self.feito, m.meio)
end

-- O primeiro na linha do tiro, sem parede antes. Devolve onde bate e o que fazer na chegada.
function Marcos.naLinha(self: Marcos, saida: Vector3, direcao: Vector3, alcance: number): (Vector3?, (() -> ())?)
	local melhor: Marco?, perto = nil, alcance
	for _, m in self.marcos do
		local ate = m.meio - saida
		local avanco = ate:Dot(direcao)
		if m.vale and avanco > 0 and avanco < perto and (ate - direcao * avanco).Magnitude <= FOLGA then melhor, perto = m, avanco end
	end
	if not melhor then return nil, nil end
	local m = melhor :: Marco
	local filtro = RaycastParams.new()
	filtro.RespectCanCollide = true
	filtro.FilterDescendantsInstances = { self.jogador.Character :: Instance, m.modelo }
	if workspace:Raycast(saida, m.meio - saida, filtro) then return nil, nil end
	return m.meio, function() self:_acertar(m, os.clock()) end
end

-- Golpe de área: vale para tudo o que estiver no círculo.
function Marcos.noCirculo(self: Marcos, centro: Vector3, raio: number)
	for _, m in table.clone(self.marcos) do
		if plano(m.meio - centro).Magnitude <= raio and math.abs(m.meio.Y - centro.Y) < 7 then self:_acertar(m, os.clock()) end
	end
end

function Marcos.fim(self: Marcos)
	for _, m in self.marcos do m.modelo:Destroy() end
	table.clear(self.marcos)
end

return Marcos
