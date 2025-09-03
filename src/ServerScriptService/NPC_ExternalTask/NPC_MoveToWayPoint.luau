local task = {}

local SUCCESS, FAIL, RUNNING = 1, 2, 3

local RandomGen = Random.new()

-- Any arguments passed into Tree:run(obj) can be received after the first parameter, obj
-- Example: Tree:run(obj,deltaTime) - > task.start(obj, deltaTime), task.run(obj, deltaTime), task.finish(obj, status, deltaTime)

-- Blackboards
-- objects attached to the tree have tables injected into them called Blackboards.
-- these can be read from and written to by the tree using the Blackboard node, and can be accessed in tasks via object.Blackboard
--

function task.start(obj)
	--[[
		(optional) this function is called directly before the run method
  		is called. It allows you to setup things before starting to run
  		Beware: if task is resumed after calling running(), start is not called.
	--]]

	local Blackboard = obj.Blackboard
end
function task.finish(obj, status)
	--[[
		(optional) this function is called directly after the run method
		is completed with either success() or fail(). It allows you to clean up
		things, after you run the task.
	--]]

	local Blackboard = obj.Blackboard
end
function task.run(obj)
	--[[
		This is the meat of your task. The run method does everything you want it to do.
			
  	 	Finish it by returning one of the following:
	  		SUCCESS - The task did run successfully
	  		FAIL    - The task did fail
	  		RUNNING - The task is still running and will be called directly from parent node
	--]]

	local Blackboard = obj.Blackboard
	local Waypoints = obj.WaypointPart:GetChildren()

	local NPC: Model = obj.NPC
	local HRP: BasePart = NPC:FindFirstChild("HumanoidRootPart")
	local Hum: Humanoid = NPC:FindFirstChild("Humanoid")

	local Path: Path = obj.Path

	if #Waypoints > 0 then
		local Closest = nil

		for idx, waypoint: Attachment in Waypoints do
			if waypoint:IsA("Attachment") then
				if not Closest then
					Closest = waypoint
				else
					local Dist1 = (HRP.Position - waypoint.WorldPosition).Magnitude
					local Dist2 = (HRP.Position - Closest.WorldPosition).Magnitude

					if Dist1 < Dist2 then
						Closest = waypoint
					end
				end
			end
		end

		if Closest then
			table.remove(Waypoints, table.find(Waypoints, Closest))
		end

		local RandomWaypoint = Waypoints[RandomGen:NextInteger(1, #Waypoints)]

		if not RandomWaypoint then
			return
		end

		print("Moving to waypoint:", RandomWaypoint.Name)

		local success, result = pcall(function()
			return Path:ComputeAsync(HRP.Position, RandomWaypoint.WorldPosition)
		end)

		if success and Path.Status == Enum.PathStatus.Success then
			local PathWaypoints = Path:GetWaypoints()
			for _, waypoint in ipairs(PathWaypoints) do
				-- Move the NPC to each waypoint
				Hum:MoveTo(waypoint.Position)
				Hum.MoveToFinished:Wait()
			end
		end

		-- return RUNNING
	end

	return SUCCESS
end
return task
