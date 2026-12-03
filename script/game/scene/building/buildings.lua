buildings={
    allBuildings={}
}

function buildings:tick()
    -- 一帧内处理，待优化@liupengbo
    for k,v in pairs(self.allBuildings) do
        if v:tick() == false then
            do return end
        end
    end
end

function buildings:upgrade(id,changeImg)
    self.allBuildings[id]:show(self.allBuildings[id].parent,changeImg)
end

function buildings:removeBuild(id)
    self.allBuildings[id]:show(self.allBuildings[id].parent,true)

end

function buildings:getAllBuildingSp()
    return self.allBuildings
end

function buildings:getBaseBuildingObject(id)
    return self.allBuildings[id]
end

function buildings:getBuildingSpByBid(id)
    return self.allBuildings[id].buildSp
end

function buildings:dispose()
    self.allBuildings={}
end
