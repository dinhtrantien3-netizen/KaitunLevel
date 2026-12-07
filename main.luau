-- Config: "Pirates" hoặc "Marines"
local TARGET_TEAM = "Pirates"

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local function tryFireTeamRemote(teamName)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")

	if commF and (commF:IsA("RemoteFunction") or commF:IsA("RemoteEvent")) then
		local ok, result = pcall(function()
			if commF:IsA("RemoteFunction") then
				return commF:InvokeServer("SetTeam", teamName)
			else
				commF:FireServer("SetTeam", teamName)
				return true
			end
		end)
		if ok then
			print("[TeamTest] Đã gửi yêu cầu chọn team qua CommF_:", teamName, result)
			return true
		else
			warn("[TeamTest] Lỗi khi gọi CommF_:", result)
		end
	end
	return false
end

local function clickTeamUiButton(teamName)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return false
	end

	-- Tìm các GuiButton có tên hoặc text liên quan tới Pirates / Marines
	local lowerTarget = string.lower(teamName)
	for _, obj in ipairs(playerGui:GetDescendants()) do
		if obj:IsA("GuiButton") and obj.Visible then
			local nameMatch = string.find(string.lower(obj.Name), lowerTarget, 1, true)
			local textProp = obj:FindFirstChild("Text")
			local buttonText = (obj:IsA("TextButton") and obj.Text) or (textProp and textProp:IsA("TextLabel") and textProp.Text) or ""
			local textMatch = string.find(string.lower(buttonText), lowerTarget, 1, true)

			if nameMatch or textMatch then
				local fired = false
				if typeof(firesignal) == "function" then
					local ok = pcall(function()
						firesignal(obj.MouseButton1Click)
						firesignal(obj.Activated)
					end)
					fired = ok
				end

				if fired then
					print("[TeamTest] Đã kích hoạt nút UI:", obj:GetFullName())
					return true
				end
			end
		end
	end

	return false
end

local function selectTeam(teamName)
	if player.Team and string.lower(player.Team.Name) == string.lower(teamName) then
		print("[TeamTest] Đang ở sẵn team:", player.Team.Name)
		return true
	end

	if tryFireTeamRemote(teamName) then
		task.wait(0.5)
		if player.Team and string.lower(player.Team.Name) == string.lower(teamName) then
			print("[TeamTest] Vào team thành công qua Remote:", player.Team.Name)
			return true
		end
	end

	if clickTeamUiButton(teamName) then
		task.wait(0.5)
		if player.Team and string.lower(player.Team.Name) == string.lower(teamName) then
			print("[TeamTest] Vào team thành công qua UI:", player.Team.Name)
			return true
		end
	end

	warn("[TeamTest] Chưa đổi được team sang:", teamName, "- kiểm tra lại tên Remote/UI bằng Spy/Dex.")
	return false
end

selectTeam(TARGET_TEAM)

