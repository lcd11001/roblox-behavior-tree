local ServerScriptService = game:GetService("ServerScriptService")
local BTC = require(ServerScriptService.BehaviorTreeCreator)

local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")

local ServerStorage = game:GetService("ServerStorage")
local TreeFolder = ServerStorage:WaitForChild("Trees")

local SpawnPart = workspace:WaitForChild("SpawnPart")
local WallPart = workspace:WaitForChild("WallPart")

local NPC_Setup = {}

function NPC_Setup:InitNpc()
	local NPC_Tree = TreeFolder:WaitForChild("NPC_Tree")
	local NPC_Model = ServerStorage:WaitForChild("NPC"):Clone()

	NPC_Model.Parent = workspace
	NPC_Model:PivotTo(SpawnPart.CFrame)
    task.defer(function()
        -- Prevent NPC lagging
        NPC_Model:WaitForChild("HumanoidRootPart"):SetNetworkOwner(nil)
    end)

	local AgentSettings = {
		AgentRadius = 3,
		AgentHeight = 6,
		AgentCanJump = true,
		AgentCanClimb = false,
		WaypointSpacing = 5,
	}

	local CurrentNpc_Tree = BTC:Create(NPC_Tree)

	local NPC_Obj = {
		NPC = NPC_Model,
		Path = PathfindingService:CreatePath(AgentSettings),
        WaypointPart = WallPart,
		Blackboard = {
			isTired = false,
            isDead = NPC_Model:FindFirstChild("Humanoid").Health <= 0,
		},
	}

	local TreeRunningState = false

	local function Update(_, dt)
		if TreeRunningState then
			return
		end

        -- NPC_Obj.Blackboard.isDead = NPC_Model:FindFirstChild("Humanoid").Health <= 0

        print("NPC isDead: " .. tostring(NPC_Obj.Blackboard.isDead))

		local Result = CurrentNpc_Tree:run(NPC_Obj)
		-- local SUCCESS,FAIL,RUNNING = 1,2,3
		TreeRunningState = (Result == 3)
	end

	RunService.Stepped:Connect(Update)
end

return NPC_Setup
