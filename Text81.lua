local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

--------------------------------------------------
-- congelar Criminals reales
--------------------------------------------------
for _, player in pairs(Players:GetPlayers()) do
	
	if player ~= LocalPlayer and player.Team and player.Team.Name == "Criminals" then
		
		-- buscar modelo real en workspace
		local model = workspace:FindFirstChild(player.Name)
		
		if model and model:IsA("Model") then
			
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			local hrp = model:FindFirstChild("HumanoidRootPart")
			local audio = model:FindFirstChildWhichIsA("AudioEmitter", true)
			
			-- solo congelar si es el modelo real
			if humanoid and humanoid.Health > 0 and hrp and audio then
				hrp.Anchored = true
				humanoid.WalkSpeed = 0
				humanoid.JumpPower = 0
			end
			
		end
		
	end
	
end

print("Todos los Criminals reales actuales están quietos ✅")
