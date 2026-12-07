local Players = game:GetService("Players")

local Replicated = game:GetService("ReplicatedStorage")

local Commf = Replicated:WaitForChild("Remotes"):WaitForChild("CommF_")

Commf:InvokeServer("SetTeam", "Marines")
