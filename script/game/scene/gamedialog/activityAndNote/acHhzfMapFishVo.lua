acHhzfMapFishVo={}
function acHhzfMapFishVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.swarms = {} -- 当前存在的鱼群
    nc.maxSwarms = 3 -- 最大同时存在的鱼群数
    nc.spawnInterval = 5.0 -- 刷出间隔（秒），对应您提到的 m 秒
    nc.screenRect = {x1 = 0, y1 = 0, x2 = 1280, y2 = 720} -- 屏幕区域，请根据实际屏幕尺寸调整
    nc.spawnTimer = 0
    nc.isRunning = false
    return nc
end

-- 生成屏幕外的随机点
function acHhzfMapFishVo:generateRandomPointOutsideScreen()
    local side = math.random(1, 4) -- 1:上, 2:下, 3:左, 4:右
    local x, y
    
    if side == 1 then -- 上方
        x = math.random(self.screenRect.x1, self.screenRect.x2)
        y = self.screenRect.y2 + 100
    elseif side == 2 then -- 下方
        x = math.random(self.screenRect.x1, self.screenRect.x2)
        y = self.screenRect.y1 - 100
    elseif side == 3 then -- 左方
        x = self.screenRect.x1 - 100
        y = math.random(self.screenRect.y1, self.screenRect.y2)
    else -- 右方
        x = self.screenRect.x2 + 100
        y = math.random(self.screenRect.y1, self.screenRect.y2)
    end
    
    return ccp(x, y)
end

-- 生成屏幕内的随机点（确保鱼会经过屏幕）
function acHhzfMapFishVo:generateRandomPointInsideScreen()
    local margin = 100 -- 距离屏幕边缘的边距，确保鱼完全进入视野
    local x = math.random(self.screenRect.x1 + margin, self.screenRect.x2 - margin)
    local y = math.random(self.screenRect.y1 + margin, self.screenRect.y2 - margin)
    return ccp(x, y)
end

-- 创建单条鱼
function acHhzfMapFishVo:createFish()
    local fishSp = G_addOneEff(self.parentNode, ccp(200,200), 10, "ac_hhzf_map_fish", {delay=0.1, anchorCcp=ccp(0.5,0.5), chilNum=3, isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}, noAdd=true})
    -- 设置鱼的锚点为身体中心（通常鱼头朝上时，锚点在身体中部）
    fishSp:setAnchorPoint(ccp(0.5, 0.5))
    
    -- 随机鱼的大小和透明度，增加多样性
    local scale = 0.2 + math.random() * 0.8
    fishSp:setScale(scale)
    fishSp:setOpacity(150 + math.random(100))
    
    return fishSp
end

-- 创建一群鱼
function acHhzfMapFishVo:createSwarm()
    local swarm = {
        fishes = {},
        startPoint = self:generateRandomPointOutsideScreen(),
        endPoint = self:generateRandomPointOutsideScreen(),
        midPoint = self:generateRandomPointInsideScreen(), -- 确保经过屏幕的点
        speed = 10, -- 游动速度
        fishCount = 1 + math.random(5) -- 鱼群数量
    }
    
    -- 创建鱼群中的每条鱼
    for i = 1, swarm.fishCount do
        local fish = self:createFish()
        
        -- 为每条鱼设置随机偏移，使鱼群更自然
        local offsetX = math.random(-250, 250)
        local offsetY = math.random(-250, 250)
        fish.offset = ccp(offsetX, offsetY)
        
        -- 设置鱼的初始位置（在起点附近随机分布）
        fish:setPosition(ccp(
            swarm.startPoint.x + offsetX,
            swarm.startPoint.y + offsetY
        ))
        fish.speed = self.isKuaiSu and math.random(10,20) or math.random(1,5)
        
        -- 计算初始旋转角度
        local rotation = getR(swarm.startPoint, swarm.midPoint)
        fish:setRotation(rotation)
        
        table.insert(swarm.fishes, fish)
    end
    return swarm
end

-- 更新鱼群位置
function acHhzfMapFishVo:updateSwarm(swarm, dt)
    -- 计算鱼群中心点的移动
    local totalDistance = G_getDistance(swarm.startPoint.x, swarm.startPoint.y, swarm.endPoint.x, swarm.endPoint.y)
    local currentDistance = swarm.speed * swarm.elapsedTime
    
    if currentDistance >= totalDistance then
        return false -- 鱼群已到达终点
    end
    
    -- 更新每条鱼的位置和旋转
    for _, fish in ipairs(swarm.fishes) do
        -- 计算当前中心点位置（使用贝塞尔曲线或直线路径）
        local currentDistance = (swarm.speed+fish.speed) * swarm.elapsedTime
        local t = currentDistance / totalDistance
        local centerPos = self:calculateBezierPoint(
            swarm.startPoint,
            swarm.midPoint,
            swarm.endPoint,
            t
        )
        -- 鱼的位置 = 中心点 + 偏移
        local fishPos = ccp(
            centerPos.x + fish.offset.x,
            centerPos.y + fish.offset.y
        )
        local rotation = getR(G_getP(fish), fishPos)
        fish:setPosition(fishPos)
        fish:setRotation(rotation)
    end
    swarm.elapsedTime = swarm.elapsedTime + dt
    
    return true
end

-- 计算贝塞尔曲线点（使游动路径更自然）
function acHhzfMapFishVo:calculateBezierPoint(p0, p1, p2, t)
    local u = 1 - t
    local tt = t * t
    local uu = u * u
    
    local x = uu * p0.x + 2 * u * t * p1.x + tt * p2.x
    local y = uu * p0.y + 2 * u * t * p1.y + tt * p2.y
    
    return ccp(x, y)
end

-- 主更新函数
function acHhzfMapFishVo:update(dt)
    if not self.isRunning then return end
    
    -- 更新刷出计时器
    self.spawnTimer = self.spawnTimer + dt
    if self.spawnTimer >= self.spawnInterval and #self.swarms < self.maxSwarms then
        local newSwarm = self:createSwarm()
        newSwarm.elapsedTime = 0
        table.insert(self.swarms, newSwarm)
        
        -- 将鱼添加到场景中
        for _, fish in ipairs(newSwarm.fishes) do
            self.parentNode:addChild(fish, 3)
        end
        
        self.spawnTimer = 0
    end
    
    -- 更新所有鱼群
    for i = #self.swarms, 1, -1 do
        local swarm = self.swarms[i]
        local isAlive = self:updateSwarm(swarm, dt)
        
        if not isAlive then
            -- 移除到达终点的鱼群
            for _, fish in ipairs(swarm.fishes) do
                fish:removeFromParentAndCleanup(true)
            end
            table.remove(self.swarms, i)
        end
    end
end

-- 开始鱼群动画
function acHhzfMapFishVo:start(parentNode, isKuaiSu)
    self.parentNode = parentNode
    self.isRunning = true
    self.isKuaiSu = isKuaiSu
    self.spawnTimer = self.spawnInterval -- 立即刷出第一群鱼
    
    -- 立即创建第一个鱼群
    local firstSwarm = self:createSwarm()
    firstSwarm.elapsedTime = 0
    table.insert(self.swarms, firstSwarm)
    
    for _, fish in ipairs(firstSwarm.fishes) do
        parentNode:addChild(fish, 3)
    end
end

-- 停止鱼群动画
function acHhzfMapFishVo:dispose()
    self.isRunning = false
    
    -- 移除所有鱼
    for _, swarm in ipairs(self.swarms) do
        for _, fish in ipairs(swarm.fishes) do
            fish:removeFromParentAndCleanup(true)
        end
    end
    self.swarms = {}
end

-- 设置刷出间隔
function acHhzfMapFishVo:setSpawnInterval(seconds)
    self.spawnInterval = seconds
end

-- 设置最大鱼群数
function acHhzfMapFishVo:setMaxSwarms(count)
    self.maxSwarms = count
end

-- 设置屏幕区域
function acHhzfMapFishVo:setScreenRect(screenRect)
    self.screenRect = screenRect
end

return acHhzfMapFishVo
