-- 繁荣度的接口
boomVoApi={
    troopsAdd = -1, -- 当前带兵量加成
    resAdd = 0, -- 当前资源产量加成
    boomTroopsChanged = false, -- 带兵量是否变化
    boomLowWTips = 0,--繁荣度过低的提醒间隔次数
    isFall=false,--是否沦陷（当繁荣度小于一定比例时候（详见配置），增加沦陷状态）
    FALL_PERCENT = 0.4,--繁荣度沦陷比例
}

function boomVoApi:add(data)
    boomVo:initWithData(data)
    self:resetIsFall()
end

-- 设置最近计算时间
function boomVoApi:setUpdateTime(time)
    boomVo.updateTime = time==nil and 0 or tonumber(time)
end

-- 获取上次计算时间
function boomVoApi:getUpdateTime()
    return boomVo.updateTime
end

-- 获取当前繁荣度
function boomVoApi:getCurBoom()
    if boomVo.curBoom==nil then
        boomVo.curBoom = 0
    end
    return boomVo.curBoom
end

-- 随时间增长繁荣度
function boomVoApi:addCurBoom()
    if boomVo.curBoom<boomVo.maxBoom then
        boomVo.curBoom = boomVo.curBoom + boomCfg.timeGetBoom
        if boomVo.curBoom>boomVo.maxBoom then
            boomVo.curBoom = boomVo.maxBoom
        end
        self:resetIsFall()
    end
    print("计算 addCurBoom",boomVo.curBoom)
end

-- 获取当前最大繁荣度
function boomVoApi:setMaxBoom(value)
    boomVo.maxBoom = value
    self:resetIsFall()
end

-- 获取当前最大繁荣度
function boomVoApi:getMaxBoom()
    if boomVo.maxBoom==nil then
        boomVo.maxBoom = 0
    end
    return boomVo.maxBoom
end

-- 获取当前繁荣度百分比
function boomVoApi:getBoomPercent()
    if boomVo.curBoom==nil or boomVo.maxBoom==nil or boomVo.maxBoom<=0 then
        return 0
    end
    return (boomVo.curBoom/boomVo.maxBoom)
end

-- 计算带兵量加成
function boomVoApi:updateTroopsAdd()
    if boomCfg then
        local troopsCfg = boomCfg.effect.troops
        self.troopsAdd = math.floor(boomVo.curBoom/troopsCfg.count)*troopsCfg.value
    end
end

-- 获取当前带兵量加成
function boomVoApi:getTroopsAdd()
    return self.troopsAdd
end

-- 计算当前资源产量加成
function boomVoApi:updateResAdd()
    if boomCfg then
        local resCfg = boomCfg.effect.resource
        self.resAdd = math.floor(boomVo.curBoom/resCfg.count)*resCfg.value
    end
end

-- 获取当前资源产量加成
function boomVoApi:getResAdd()
    return self.resAdd
end

-- 计算繁荣度信息 一分钟执行一次
function boomVoApi:updateBoomInfo(addFlag)
    if addFlag==true then
        -- 更新计算时间戳
        self:setUpdateTime(base.serverTime)
        -- 随时间流逝 自然增加繁荣度
        self:addCurBoom()
    end
    -- 计算资源产量加成
    if base.boomRes==1 then
        self:updateResAdd()
    end
    -- 计算带兵量加成
    if base.boomTroops==1 then
        local troopsOld = self:getTroopsAdd()
        self:updateTroopsAdd()
        if troopsOld~=-1 and troopsOld>self:getTroopsAdd() and newGuidMgr:isNewGuiding()==false then
            self:setTroopsChanged(true)
        end
    end
    if mainUI then
        -- 更新主界面资源信息条数据
        mainUI.needRefreshBoomInfo = true
    end
end

function boomVoApi:getGemsCost(buyBoom)
    local gemsCost = 0
    if buyBoom>0 and boomVo.maxBoom>0 then
        gemsCost = math.ceil(buyBoom/(boomVo.maxBoom^0.25))
    end
    return gemsCost
end

-- 计算繁荣度最大值
function boomVoApi:computeMaxBoom()
    -- 繁荣度最大值
    local maxBoom = 0
    -- 繁荣度配置
    if boomCfg==nil then
        do return end
    end
    -- 提取函数，提升效率
    local floor = math.floor
    local allBuildings = buildingVoApi:getAllBuildings()
    if allBuildings==nil then
        do return end
    end
    -- 遍历每一个建筑
    for k,v in pairs(allBuildings) do
        local maxCfg = boomCfg.maxBoom["t"..v.type]
        if maxCfg and v.level>0 then
            maxBoom = maxBoom + maxCfg.base + (v.level*maxCfg.add)
        end
    end
    self:setMaxBoom(maxBoom)
end

function boomVoApi:setTroopsChanged(value)
    self.boomTroopsChanged = value
end

function boomVoApi:checkTroopsChanged()
    return self.boomTroopsChanged
end

function boomVoApi:clear()
    self.troopsAdd = 0 -- 当前带兵量加成
    self.resAdd = 0 -- 当前资源产量加成
    self.boomTroopsChanged = false -- 重置带兵量变化标记
    self.boomLowWTips = 0
    self.isFall = false
end

function boomVoApi:resetIsFall()
    local percent = self:getBoomPercent()
    local isFall = false
    if percent < self.FALL_PERCENT then
        isFall = true
    end
    if self.isFall ~= isFall then
        self.isFall = isFall
        worldScene:updateUserIsFallState()
    end
end
