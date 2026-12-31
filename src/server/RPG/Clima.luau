--!strict
-- Sorteia o tempo da ilha, igual para todos. O cliente só apresenta o que está no atributo Clima.
local Clima = {}

-- Segundos. O tempo calmo dura bem mais que o ruim.
local PRIMEIRO = NumberRange.new(70, 140)
local CALMARIA = NumberRange.new(170, 340)
local TEMPOS = {
	{ nome = "Ventania", chance = 0.5, duracao = NumberRange.new(45, 80), forca = 26 },
	{ nome = "Chuva", chance = 0.5, duracao = NumberRange.new(70, 120), forca = 13 },
}

function Clima.iniciar()
	local dados = Random.new()
	local function entre(faixa: NumberRange): number
		return dados:NextNumber(faixa.Min, faixa.Max)
	end
	local function mudar(nome: string, forca: number)
		local volta = dados:NextNumber(0, math.pi * 2)
		workspace:SetAttribute("Vento", Vector3.new(math.cos(volta), 0, math.sin(volta)) * forca)
		workspace:SetAttribute("Clima", nome)
	end
	mudar("Calmo", 4)
	task.spawn(function()
		task.wait(entre(PRIMEIRO))
		while true do
			local sorte = dados:NextNumber()
			local tempo = TEMPOS[#TEMPOS]
			for _, opcao in TEMPOS do
				sorte -= opcao.chance
				if sorte < 0 then
					tempo = opcao
					break
				end
			end
			mudar(tempo.nome, tempo.forca)
			task.wait(entre(tempo.duracao))
			mudar("Calmo", 4)
			task.wait(entre(CALMARIA))
		end
	end)
end

return Clima
