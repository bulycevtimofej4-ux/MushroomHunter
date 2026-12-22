local Workspace = game:GetService("Workspace")

local function cleanTreesInRocks()
	local voxelWorld = Workspace:WaitForChild("VoxelWorld", 15)
	if not voxelWorld then
		return
	end

	task.wait(2) -- Ждём прогрузки геометрии леса

	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Include

	-- Собираем все скалы, камни и граничные стены в фильтр
	local rockObjects = {}
	for _, obj in ipairs(voxelWorld:GetDescendants()) do
		if obj:IsA("BasePart") then
			local lowerName = string.lower(obj.Name)
			local parentName = obj.Parent and string.lower(obj.Parent.Name) or ""
			if string.find(lowerName, "rock")
				or string.find(lowerName, "stone")
				or string.find(lowerName, "cliff")
				or string.find(lowerName, "border")
				or string.find(lowerName, "wall")
				or string.find(parentName, "rock")
				or string.find(parentName, "cliff")
				or string.find(parentName, "border")
				or obj.Material == Enum.Material.Slate
				or obj.Material == Enum.Material.Rock
			then
				table.insert(rockObjects, obj)
			end
		end
	end

	if #rockObjects == 0 then
		return
	end

	overlapParams.FilterDescendantsInstances = rockObjects

	local removedCount = 0
	for _, item in ipairs(voxelWorld:GetChildren()) do
		local lowerName = string.lower(item.Name)
		if string.find(lowerName, "tree") or string.find(lowerName, "pine") or string.find(lowerName, "oak") then
			local cf, size
			if item:IsA("Model") then
				cf, size = item:GetBoundingBox()
			elseif item:IsA("BasePart") then
				cf, size = item.CFrame, item.Size
			end

			if cf and size then
				-- Проверяем нижнюю и среднюю часть ствола (с запасом 1.5 студа по краям)
				local checkSize = Vector3.new(math.max(2, size.X * 0.45), size.Y * 0.75, math.max(2, size.Z * 0.45))
				local checkCFrame = cf * CFrame.new(0, -size.Y * 0.1, 0)
				local hits = Workspace:GetPartBoundsInBox(checkCFrame, checkSize, overlapParams)

				if #hits > 0 then
					item:Destroy()
					removedCount += 1
				end
			end
		end
	end

	if removedCount > 0 then
		print("[TreeRockCleaner] Удалено деревьев, застрявших в скалах:", removedCount)
	end
end

task.spawn(cleanTreesInRocks)
