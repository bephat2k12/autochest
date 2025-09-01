-- AutoFarmClient (LocalScript)
local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local humanoid = char:WaitForChild("Humanoid")

local RequestCollect = ReplicatedStorage:WaitForChild("RequestCollect")

local SEARCH_INTERVAL = 1.0
local CLOSE_ENOUGH = 3

local function findNearestCoin()
    local nearest = nil
    local minDist = math.huge
    for _, coin in pairs(workspace:GetDescendants()) do
        if coin:IsA("BasePart") and coin.Name == "Coin" then
            local d = (hrp.Position - coin.Position).Magnitude
            if d < minDist then
                minDist = d
                nearest = coin
            end
        end
    end
    return nearest, minDist
end

local function walkToPosition(pos)
    local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
    path:ComputeAsync(hrp.Position, pos)
    if path.Status ~= Enum.PathStatus.Success then
        return false
    end
    local waypoints = path:GetWaypoints()
    for _, wp in ipairs(waypoints) do
        if wp.Action == Enum.PathWaypointAction.Jump then
            humanoid.Jump = true
        end
        humanoid:MoveTo(wp.Position)
        local reached = humanoid.MoveToFinished:Wait()
        if not reached then
            return false
        end
    end
    return true
end

-- main loop
spawn(function()
    while true do
        local coin, dist = findNearestCoin()
        if coin then
            -- try move near coin
            local success = walkToPosition(coin.Position)
            if success then
                -- nếu còn tồn tại và gần đủ, request server thu thập
                if coin and coin.Parent then
                    if (hrp.Position - coin.Position).Magnitude <= CLOSE_ENOUGH then
                        RequestCollect:FireServer(coin)
                    end
                end
            else
                -- di chuyển thất bại: chờ rồi tìm coin khác
            end
        end
        wait(SEARCH_INTERVAL)
    end
end)
