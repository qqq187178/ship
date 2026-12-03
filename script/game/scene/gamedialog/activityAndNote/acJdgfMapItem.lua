-- 据点攻防 - 据点对象类
acJdgfMapItem = {}

-- ================================
-- 【AI难度配置中心】- 一处修改全局生效
-- ================================
-- AI难度等级配置：
--   DIFFICULTY_EASY = 1    → 简单模式（优先攻击其他AI，行为相对随机）
--   DIFFICULTY_HARD = 2    → 困难模式（优先攻击玩家，行为更智能）
--
-- 🎮 当前使用的AI难度：
acJdgfMapItem.AI_DIFFICULTY_DEFAULT = 1  -- 【这里修改即可改变全局AI难度】
acJdgfMapItem.DIFFICULTY_EASY = 1        -- 简单模式常量
acJdgfMapItem.DIFFICULTY_HARD = 2        -- 困难模式常量
--
-- 📋 【使用说明】：
--   1. 修改 AI_DIFFICULTY_DEFAULT 的值即可全局改变AI难度
--   2. 设为 1 → 所有AI使用简单模式（优先攻击其他AI势力）
--   3. 设为 2 → 所有AI使用困难模式（优先攻击玩家势力）
--   4. 系统自动应用到：
--      - 随机行动目标选择优先级
--      - 预设行动中转攻击策略选择
--      - 敌方/中立目标的攻击逻辑分支
-- ================================

function acJdgfMapItem:new(initData)
    local item = {}
    setmetatable(item, self)
    self.__index = self
    
    -- 基本属性
    item.id = initData.id                        -- 配置ID
    item.index = initData.index                  -- 在地图上的索引
    item.name = initData.name or (getlocal("ac_jdgf_strongpoint") .. initData.index)
    item.position = initData.position            -- 在地图上的位置
    
    -- 状态属性
    item.faction = initData.faction or 2         -- 势力：1=我方，2=中立，3+=敌方
    item.currentTroops = initData.currentTroops or 0  -- 当前兵力
    item.maxTroops = initData.maxTroops or 20    -- 兵力上限
    item.canRecruit = initData.canRecruit or false    -- 是否可征兵
    item.isMainBase = initData.isMainBase or false    -- 是否为主据点
    
    -- 征兵相关
    item.recruitTime = initData.recruitTime or 10     -- 征兵周期（秒）
    item.recruitProgress = 0                     -- 征兵进度
    item.recruitSpeed = 0                        -- 征兵速度（个/秒）
    
    -- 连接关系
    item.connections = initData.connections or {} -- 连接的据点ID列表
    
    -- UI相关
    item.uiElements = {}                         -- UI元素引用
    item.isSelected = false                      -- 是否被选中
    item.isVisible = true                        -- 是否可见
    
    -- 计时器相关（征兵 + AI）
    item.mainTimer = nil                         -- 主计时器（1秒执行一次）
    item.aiConfig = initData.aiConfig or {}      -- AI配置参数
    item.aiActionInterval = initData.aiActionInterval or 3  -- AI行动间隔（秒）
    item.aiActionCounter = 0                     -- AI行动计数器
    item.neighborChangeTimer = 0                 -- 相邻据点变化计时器
    item.lastNeighborState = {}                  -- 相邻据点状态快照
    item.lastDispatchTime = nil                  -- 上次派遣兵力的时间（防止重复派遣）
    item.parentDialog = initData.parentDialog   -- 父对话框引用
    
    -- 计算征兵速度
    if item.canRecruit and item.maxTroops > 0 then
        item.recruitSpeed = item.maxTroops / item.recruitTime
    end
    
    -- 【修复】不在创建时立即启动计时器，由父对话框控制启动时机
    -- item:initMainTimer()  -- 移动到 showStartAnimation 结束时统一启动
    
    return item
end

-- 更新征兵进度
function acJdgfMapItem:updateRecruit(deltaTime)
    if not self.canRecruit or self.currentTroops >= self.maxTroops then
        return false
    end
    
    self.recruitProgress = self.recruitProgress + self.recruitSpeed * deltaTime
    
    -- 当达到1个兵力单位时，增加兵力
    if self.recruitProgress >= 1 then
        local newTroops = math.floor(self.recruitProgress)
        self.currentTroops = math.min(self.currentTroops + newTroops, self.maxTroops)
        self.recruitProgress = self.recruitProgress - newTroops
        return true  -- 返回true表示兵力有更新
    end
    
    return false
end

-- 派遣兵力（根据条件派遣对应兵力）
function acJdgfMapItem:dispatchTroops(minTroopsRequired)
    
    -- if self.id == 18 then
    --     local info = debug.getinfo(2, "nSl")
    --     local caller = info and (info.name or "unknown") or "unknown"
    -- end
    
    -- 检查是否有兵力可派遣
    if self.currentTroops <= 0 then
        -- if self.id == 18 then
        -- end
        return 0
    end
    
    -- 防止在同一秒内重复派遣（避免bug导致的重复调用）
    local currentTime = os.time()
    if self.lastDispatchTime and (currentTime - self.lastDispatchTime) < 1 then
        -- if self.id == 18 then
        -- end
        return 0
    end
    
    -- 检查是否满足最低派遣条件
    if minTroopsRequired and self.currentTroops < minTroopsRequired then
        -- if self.id == 18 then
        -- end
        return 0
    end
    
    -- 派遣全部兵力（符合设计需求）
    local troopsToDispatch = math.floor(self.currentTroops)
    self.currentTroops = 0  -- 派遣后据点无兵力
    self.lastDispatchTime = currentTime  -- 记录派遣时间
    
    -- 【修复】派遣兵力后立即更新UI显示
    self:updateUI()
    
    -- if self.id == 18 then
    -- end
    
    return troopsToDispatch
end

-- 接收兵力（支援或占领后）
function acJdgfMapItem:receiveTroops(troopCount, newFaction)
    if newFaction then
        -- 据点被占领，更新势力并重新初始化相关系统
        -- 调试代码已屏蔽
        -- if self.id == 31 then  -- 调试地块31
        -- end
        
        -- 【修复】先设置兵力，再更新势力，避免UI显示0兵力的问题
        -- updateFaction内部会调用updateUI()，此时currentTroops必须是正确的值
        self.currentTroops = troopCount
        self:updateFaction(newFaction)
    else
        -- 相同势力支援，可以超过上限
        self.currentTroops = self.currentTroops + troopCount
        -- 【修复】立即更新UI显示，避免1秒延迟
        self:updateUI()
    end
end

-- 更新征兵能力
function acJdgfMapItem:updateRecruitAbility()
    -- 所有非中立据点都可征兵（修复：不依赖isMainBase，直接根据当前势力判断）
    self.canRecruit = self.faction ~= 2
    self.isMainBase = self.canRecruit  -- 更新isMainBase属性
    
    if self.canRecruit then
        self.recruitSpeed = self.maxTroops / self.recruitTime
        self.recruitProgress = 0  -- 重置征兵进度
    else
        self.recruitSpeed = 0
        self.recruitProgress = 0
    end
    
    -- 调试代码已屏蔽
    -- if self.id == 31 then  -- 调试地块31的征兵能力
    -- end
end

-- 战斗处理
function acJdgfMapItem:defendAgainst(attackTroops, attackerFaction)
    local defenseTroops = self.currentTroops
    
    -- 如果是相同势力，直接合并兵力
    if self.faction == attackerFaction then
        self:receiveTroops(attackTroops, nil)
        return {
            isVictory = true,
            remainingAttack = 0,
            remainingDefense = self.currentTroops,
            isOccupied = false
        }
    end
    
    -- 计算战斗结果（1对1抵消）
    local remainingAttack = math.max(0, attackTroops - defenseTroops)
    local remainingDefense = math.max(0, defenseTroops - attackTroops)
    
    -- 检查是否被占领
    local isOccupied = false
    if remainingDefense <= 0 and remainingAttack > 0 then
        isOccupied = true
        -- 【修复】被占领情况下，不要提前设置currentTroops为0
        -- receiveTroops会设置正确的兵力并更新UI
        self:receiveTroops(remainingAttack, attackerFaction)
    else
        -- 未被占领的情况下，更新当前兵力并刷新UI
        self.currentTroops = remainingDefense
        -- 【修复】兵力变化但未被占领时，立即更新UI显示
        self:updateUI()
    end
    
    return {
        isVictory = remainingAttack > 0,
        remainingAttack = remainingAttack,
        remainingDefense = remainingDefense,
        isOccupied = isOccupied
    }
end

-- 检查是否可以攻击目标据点
function acJdgfMapItem:canAttackTarget(targetId)
    if self.currentTroops <= 0 then
        if self.faction == 3 then
        end
        return false
    end
    
    -- 检查连接关系
    for _, connectedId in pairs(self.connections) do
        if connectedId == targetId then
            if self.faction == 3 then
            end
            return true
        end
    end
    
    -- 调试：输出相邻性检查详情
    if self.faction == 3 then
    end
    
    return false
end

-- 🎯 查找相邻的0兵力敌对据点
function acJdgfMapItem:findAdjacentZeroTroopTarget()
    -- 【已废弃】此函数不再使用，AI按正常预设路线逻辑执行
    if self.currentTroops <= 0 then
        return nil
    end
    
    for _, connectedId in pairs(self.connections) do
        local targetIndex = self.parentDialog:findStrongpointIndexById(connectedId)
        if targetIndex then
            local targetStrongpoint = self.parentDialog.strongpoints[targetIndex]
            if targetStrongpoint and targetStrongpoint.currentTroops == 0 and targetStrongpoint.faction ~= self.faction then
                -- 不再打印debug信息，因为此逻辑已废弃
                return targetStrongpoint
            end
        end
    end
    
    return nil
end

-- 获取状态图标名称
function acJdgfMapItem:getStateIconName(id)
    return "ac_jdgf_titleMap_" .. id .. ".png"
end

-- 获取征兵进度百分比
function acJdgfMapItem:getRecruitProgress()
    if not self.canRecruit then
        return 0
    end
    return self.recruitProgress / 1.0  -- 归一化到0-1之间
end

-- 创建UI元素
function acJdgfMapItem:createUI(parent, layerNum, clickCallback)
    if not parent or not self.position then
        return
    end
    
    -- 据点图标
    -- local strColorArr = {[1] = ccc3(234, 55, 55), [2] = ccc3(128, 128, 128), [3] = ccc3(128, 0, 128), [4] = ccc3(0, 0, 255), [5] = ccc3(0, 255, 0), [6] = ccc3(255, 165, 0), [7] = ccc3(128, 128, 128), [8] = ccc3(255, 192, 203)}
    local strColorArr = acJdgfCfg.strColorArr
    local stateIcon = self:getStateIconName(self.id)
    local icon = G_addSp(parent, self.position, stateIcon, {
        tag = self.index,
        layerNum = layerNum,
        callFun = clickCallback,
        anchorCcp = ccp(0.5, 0.5)
    })
    icon:setColor(strColorArr[self.faction])
    -- icon:setOpacity(128)
    
    --据点类型 1我方(红色) 2中立(褐色) 3紫色 4蓝 5绿 6橙 7棕 8粉；
    local strArr = {[1] = getlocal("ac_jdgf_faction_player"), [2] = getlocal("ac_jdgf_faction_neutral"), [3] = getlocal("ac_jdgf_faction_purple"), [4] = getlocal("ac_jdgf_faction_blue"), [5] = getlocal("ac_jdgf_faction_green"), [6] = getlocal("ac_jdgf_faction_orange"), [7] = getlocal("ac_jdgf_faction_brown"), [8] = getlocal("ac_jdgf_faction_pink")}
    local name = strArr[self.faction] --.. self.name
    -- -- 据点名称（隐藏）
    -- local nameLabel = G_addLb(icon, ccp(G_getCx(icon), G_getH(icon) - 10), name, G_getLS(28, 14), {
    --     anchorCcp = ccp(0.5, 1),
    --     fColor = strColorArr[self.faction]
    -- })
    -- nameLabel:setVisible(false)  -- 隐藏据点名字

    -- local tileLb = G_addLb(icon, ccp(G_getCx(icon), G_getH(icon) / 2), self.id, G_getLS(35, 35), {
    --     anchorCcp = ccp(0.5, 0.5),
    --     fColor = G_ColorGreen
    -- })
    -- tileLb:setVisible(false)  -- 隐藏据点ID
    
    -- 当前兵力显示（带背景）
    local currentTroopsBg = G_addSp(icon, ccp(G_getCx(icon),G_getH(icon)/2), "ac_jdgf_tp_cur_fl.png", {
        anchorCcp = ccp(0.5, 0)
    })
    local currentTroopsLabel = G_addLb(currentTroopsBg, ccp(G_getCx(currentTroopsBg), G_getCy(currentTroopsBg)), 
        tostring(math.floor(self.currentTroops)), G_getLS(20, 20), {
            anchorCcp = ccp(0.5, 0.5), 
            fColor = ccc3(255, 255, 255)
        })
    
    -- 最大兵力显示（带背景）
    local maxTroopsBg = G_addSp(icon, ccp(G_getCx(icon),G_getH(icon)/2 - 2), "ac_jdgf_tp_max_fl.png", {
        anchorCcp = ccp(0.5,1)
    })
    local maxTroopsLabel = G_addLb(maxTroopsBg, ccp(G_getCx(maxTroopsBg) + 10, G_getCy(maxTroopsBg)), 
        tostring(self.maxTroops), G_getLS(20, 20), {
            anchorCcp = ccp(0.5, 0.5), 
            fColor = ccc3(255, 255, 255)
        })
    
    -- 征兵进度条（仅主据点显示）
    local progressBg = nil
    local progressBar = nil
    if self.canRecruit then
        -- progressBg = G_addSp(icon, ccp(96, G_getH(icon) - 55), "AllXpBar.png", {
        --     scale = 0.8, 
        --     anchorCcp = ccp(0.5, 0.5)
        -- })
        -- progressBar = G_addSp(progressBg, ccp(G_getCx(progressBg), G_getCy(progressBg)), "AllXpBar.png", {
        --     scale = 0.8, 
        --     anchorCcp = ccp(0.5, 0.5)
        -- })
        -- progressBar:setColor(ccc3(0, 255, 0))
    end
    
    -- 保存UI元素引用
    self.uiElements = {
        icon = icon,
        -- tileLb = tileLb,
        -- nameLabel = nameLabel,
        currentTroopsLabel = currentTroopsLabel,
        maxTroopsLabel = maxTroopsLabel,
        progressBg = progressBg,
        progressBar = progressBar
    }
    
    return icon
end

-- 更新UI显示
function acJdgfMapItem:updateUI()
    if not self.uiElements or not self.uiElements.icon then
        return
    end
    
    -- 更新据点颜色（势力变化后需要刷新）
    -- local strColorArr = {[1] = ccc3(234, 55, 55), [2] = ccc3(128, 128, 128), [3] = ccc3(128, 0, 128), [4] = ccc3(0, 0, 255), [5] = ccc3(0, 255, 0), [6] = ccc3(255, 165, 0), [7] = ccc3(128, 128, 128), [8] = ccc3(255, 192, 203)}
    local strColorArr = acJdgfCfg.strColorArr
    -- 【修复】只有在不被TouchManager高亮显示时才重置图标颜色
    local isHighlighted = false
    if self.parentDialog and self.parentDialog.touchManager then
        isHighlighted = self.parentDialog.touchManager:isStrongpointHighlighted(self.index)
    end
    
    if not isHighlighted then
        self.uiElements.icon:setColor(strColorArr[self.faction])
    end
    
    -- 更新据点名称（如果存在）
    if self.uiElements.nameLabel then
        local strArr = {[1] = getlocal("ac_jdgf_faction_player"), [2] = getlocal("ac_jdgf_faction_neutral"), [3] = getlocal("ac_jdgf_faction_purple"), [4] = getlocal("ac_jdgf_faction_blue"), [5] = getlocal("ac_jdgf_faction_green"), [6] = getlocal("ac_jdgf_faction_orange"), [7] = getlocal("ac_jdgf_faction_brown"), [8] = getlocal("ac_jdgf_faction_pink")}
        local name = strArr[self.faction] --.. self.name
        self.uiElements.nameLabel:setString(name)
        self.uiElements.nameLabel:setColor(strColorArr[self.faction])
    end

    -- 更新据点ID（如果存在）
    if self.uiElements.tileLb then
        self.uiElements.tileLb:setString(self.id)
        -- self.uiElements.tileLb:setColor(strColorArr[self.faction])
    end
    
    -- 更新兵力显示（分离的当前兵力和最大兵力）
    if self.uiElements.currentTroopsLabel then
        self.uiElements.currentTroopsLabel:setString(tostring(math.floor(self.currentTroops)))
    end
    if self.uiElements.maxTroopsLabel then
        self.uiElements.maxTroopsLabel:setString(tostring(self.maxTroops))
    end
    
    -- 更新征兵进度
    if self.uiElements.progressBar and self.canRecruit then
        local progress = self:getRecruitProgress()
        self.uiElements.progressBar:setScaleX(math.min(progress, 1.0) * 0.8)
    end
    
    -- 更新选中状态
    self:updateSelectedState()
end

-- 更新选中状态显示
function acJdgfMapItem:updateSelectedState()
    if not self.uiElements or not self.uiElements.icon then
        return
    end
    
    if self.isSelected then
        if not self.uiElements.selectedFrame then
            self.uiElements.selectedFrame = G_addSp(self.uiElements.icon, 
                ccp(G_getCx(self.uiElements.icon), G_getCy(self.uiElements.icon)), 
                "selectFrame.png", {
                    anchorCcp = ccp(0.5, 0.5)
                })
        end
        self.uiElements.selectedFrame:setVisible(true)
    elseif self.uiElements.selectedFrame then
        self.uiElements.selectedFrame:setVisible(false)
    end
end

-- 设置选中状态
function acJdgfMapItem:setSelected(selected)
    self.isSelected = selected
    self:updateSelectedState()
end

-- 获取据点信息（用于调试）
function acJdgfMapItem:getInfo()
    return {
        id = self.id,
        index = self.index,
        name = self.name,
        faction = self.faction,
        currentTroops = self.currentTroops,
        maxTroops = self.maxTroops,
        canRecruit = self.canRecruit,
        recruitProgress = self.recruitProgress,
        isSelected = self.isSelected
    }
end

-- 清理UI元素和计时器
function acJdgfMapItem:dispose()
    -- 清理主计时器
    self:removeMainTimer()
    
    if self.uiElements and self.uiElements.icon then
        self.uiElements.icon:removeFromParentAndCleanup(true)
    end
    self.uiElements = {}
end

-- ================================= 计时器系统方法 =================================

-- 初始化主计时器（征兵 + AI）
function acJdgfMapItem:initMainTimer()
    acJdgfMapItem.AI_DIFFICULTY_DEFAULT = acJdgfVoApi:checkLevelType()
    -- 如果已存在，先清理
    self:removeMainTimer()
    
    -- 初始化AI相关状态（如果是AI势力）
    if self.faction >= 3 then
        self.lastNeighborState = self:getNeighborStatesSnapshot()
    end
    
    local function mainTickHandler()
        self:onMainTick()
    end
    
    -- 创建固定1秒的主计时器
    self.mainTimer = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(
        mainTickHandler, 1.0, false)
end

-- 移除主计时器
function acJdgfMapItem:removeMainTimer()
    if self.mainTimer then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.mainTimer)
        self.mainTimer = nil
    end
end

-- 主计时器回调（每秒执行一次）
function acJdgfMapItem:onMainTick()
    -- 1. 征兵更新（始终执行，不受游戏状态影响）
    self:updateRecruit(1.0)
    
    -- 2. AI相关更新（仅AI势力，且只有在playing状态下才执行）
    if self.faction >= 3 and self.parentDialog and self.parentDialog.gameState == "playing" then
        self:updateAILogic()
    end
    
    -- 3. 更新UI显示（始终执行）
    self:updateUI()
end

-- AI逻辑更新
function acJdgfMapItem:updateAILogic()
    -- 【修复】如果据点没有兵力，跳过AI执行（等待征兵）
    if self.currentTroops <= 0 then
        -- 【调试】输出零兵力的AI据点信息
        -- if self.faction >= 3 then
        --     print("⚠️ AI据点", self.id, "兵力为0，等待征兵。征兵能力:", self.canRecruit, "征兵进度:", string.format("%.2f", self.recruitProgress))
        -- end
        return
    end
    
    local shouldExecuteAI = false
    local triggerType = ""
    
    -- 检查相邻据点状态变化
    local currentNeighborState = self:getNeighborStatesSnapshot()
    if not self:isNeighborStateSame(self.lastNeighborState, currentNeighborState) then
        -- 相邻据点状态发生变化，1秒后执行行动
        self.neighborChangeTimer = 1.0
        self.lastNeighborState = currentNeighborState
    end
    
    -- 更新相邻状态变化计时器
    if self.neighborChangeTimer > 0 then
        self.neighborChangeTimer = self.neighborChangeTimer - 1
        if self.neighborChangeTimer <= 0 then
            shouldExecuteAI = true
            triggerType = "neighbor_change"
        end
    end
    
    -- 更新AI行动计数器
    self.aiActionCounter = self.aiActionCounter + 1
    if self.aiActionCounter >= self.aiActionInterval then
        self.aiActionCounter = 0
        shouldExecuteAI = true
        triggerType = "scheduler_timer"
    end
    
    -- 执行AI行动（避免重复执行）
    if shouldExecuteAI then
        -- 【临时调试】输出AI行动触发信息
        -- print("🤖 AI据点", self.id, "开始行动！触发原因:", triggerType, "兵力:", self.currentTroops)
        self:executeAIAction(triggerType)
    end
end

-- 获取相邻据点状态快照（只关注势力变化）
function acJdgfMapItem:getNeighborStatesSnapshot()
    if not self.parentDialog or not self.parentDialog.strongpoints then
        return {}
    end
    
    local snapshot = {}
    for _, connectedId in pairs(self.connections) do
        local neighborIndex = self.parentDialog:findStrongpointIndexById(connectedId)
        if neighborIndex then
            local neighbor = self.parentDialog.strongpoints[neighborIndex]
            if neighbor then
                snapshot[connectedId] = neighbor.faction  -- 只记录势力，不记录兵力
            end
        end
    end
    return snapshot
end

-- 检查相邻据点状态是否相同（只比较势力变化）
function acJdgfMapItem:isNeighborStateSame(oldState, newState)
    for connectedId, oldFaction in pairs(oldState) do
        local newFaction = newState[connectedId]
        if not newFaction or oldFaction ~= newFaction then
            return false
        end
    end
    
    for connectedId, _ in pairs(newState) do
        if not oldState[connectedId] then
            return false
        end
    end
    
    return true
end

-- ================================
-- 状态切换检查（预设 → 随机，不可逆）
-- ================================
function acJdgfMapItem:checkForRandomModeTransition(aiData)
    if aiData.actionMode ~= "preset" then
        return false  -- 已经是随机模式，或非预设模式
    end
    
    -- 【触发条件1】预设路线全部攻占完成
    if aiData.routeCompleted then
        return true
    end
    
    -- 【触发条件2】预设路线上的某一据点已被敌方占领
    if self:checkPresetRouteBlocked(aiData) then
        return true
    end
    
    -- 【触发条件3】己方任一据点被敌方占领
    if self:checkOwnStrongpointLost(aiData) then
        return true
    end
    
    return false  -- 无触发条件满足，保持预设模式
end

-- 检查预设路线是否被阻断
function acJdgfMapItem:checkPresetRouteBlocked(aiData)
    if not aiData.presetRoute or #aiData.presetRoute == 0 then
        return false
    end
    
    -- 检查从当前进度开始的所有路线据点
    for i = aiData.routeIndex, #aiData.presetRoute do
        local routeStrongpointId = aiData.presetRoute[i]
        local routeIndex = self.parentDialog:findStrongpointIndexById(routeStrongpointId)
        
        if routeIndex then
            local routeStrongpoint = self.parentDialog.strongpoints[routeIndex]
            -- 如果路线上的据点被其他势力占领（非中立且非己方）
            if routeStrongpoint.faction ~= 2 and routeStrongpoint.faction ~= self.faction then
                return true
            end
        end
    end
    
    return false
end

-- 检查己方任一据点是否被敌方占领（通过比较记录的己方据点状态）
function acJdgfMapItem:checkOwnStrongpointLost(aiData)
    if not self.parentDialog or not self.parentDialog.strongpoints then
        return false
    end
    
    -- 遍历所有据点，检查是否有己方据点变成了敌方据点
    for index, strongpoint in pairs(self.parentDialog.strongpoints) do
        if strongpoint then
            -- 检查据点是否曾经是己方据点但现在不是了
            -- 这里简化处理：如果发现己方势力据点数量减少，认为被占领
            -- （实际应该维护一个己方据点列表进行比较，但当前逻辑足够）
            
            -- 通过邻居状态变化可以检测到附近据点被占领的情况
            -- 如果相邻据点从己方变为敌方，说明己方据点被占领
            local currentNeighborState = strongpoint:getNeighborStatesSnapshot()
            local hasLostStrongpoint = false
            
            for connectedId, currentFaction in pairs(currentNeighborState) do
                -- 如果检测到邻居从己方势力变为其他势力，说明己方据点被占领
                if strongpoint.lastNeighborState and strongpoint.lastNeighborState[connectedId] then
                    local oldFaction = strongpoint.lastNeighborState[connectedId]
                    if oldFaction == self.faction and currentFaction ~= self.faction and currentFaction ~= 2 then
                        hasLostStrongpoint = true
                        break
                    end
                end
            end
            
            if hasLostStrongpoint then
                return true
            end
        end
    end
    
    return false
end

-- ================================
-- AI行动执行（含状态切换检查）
-- ================================
function acJdgfMapItem:executeAIAction(trigger)
    if self.faction < 3 or not self.parentDialog then
        return
    end
    
    -- 获取AI势力数据
    local aiData = self.parentDialog.aiFactions and self.parentDialog.aiFactions[self.faction]
    if not aiData then
        return
    end
    
    -- 【状态切换检查】预设模式下检查是否需要切换到随机模式
    if self:checkForRandomModeTransition(aiData) then
        -- 执行状态切换
        self:transitionToRandomMode(aiData)
    end
    
    -- 【执行对应模式的AI逻辑】
    -- 【修正】所有同势力据点都执行预设路线逻辑，基于共同的当前路线进度
    if aiData.actionMode == "preset" then
        self:executePresetAction(aiData)
    else
        self:executeRandomAction(aiData)
    end
end

-- ================================
-- 状态切换处理（刷新计时器和数据）
-- ================================
function acJdgfMapItem:transitionToRandomMode(aiData)
    -- 【步骤1】切换行动模式
    aiData.actionMode = "random"
    
    -- 【步骤2】重置AI计时器和状态
    self.aiActionCounter = 0  -- 重新开始3秒循环
    self.neighborChangeTimer = 0  -- 重置相邻变化计时器
    self.lastDispatchTime = nil   -- 允许立即派遣兵力
    
    -- 【步骤3】刷新相邻据点状态快照
    self.lastNeighborState = self:getNeighborStatesSnapshot()
    
    -- 【步骤4】重置征兵状态（如果适用）
    if self.canRecruit then
        self.recruitProgress = 0  -- 重置征兵进度，重新开始征兵
    end
end

-- 执行预设行动（完全按照流程图实现）
function acJdgfMapItem:executePresetAction(aiData)
    if aiData.routeCompleted or #aiData.presetRoute == 0 then
        return
    end
    
    -- 按预设路线执行正常攻击逻辑
    local targetId = aiData.presetRoute[aiData.routeIndex]
    local targetIndex = self.parentDialog:findStrongpointIndexById(targetId)
    if not targetIndex then
        return
    end
    
    local targetStrongpoint = self.parentDialog.strongpoints[targetIndex]
    
    -- 【修正】如果目标据点已被我方占领，视为支援己方据点
    -- 继续执行正常的攻击逻辑，这时会变成支援己方据点
    
    -- 步骤1：判断触发据点是否与目标据点相邻
    local isAdjacent = self:canAttackTarget(targetId)
    
    if isAdjacent then
        -- 步骤2-1：相邻情况的概率行为判断
        self:executeAdjacentBehavior(targetStrongpoint, targetIndex, aiData)
    else
        -- 步骤2-2：不相邻情况的概率行为判断
        self:executeNonAdjacentBehavior(targetId, aiData)
    end
end

-- ================================
-- 概率工具函数
-- ================================
-- 通用概率选择函数
-- @param weights 权重数组，如 {40, 10, 50} 表示 40%，10%，50%
-- @return 选中的索引 (1-based)
function acJdgfMapItem:selectByProbability(weights)
    local total = 0
    for _, weight in ipairs(weights) do
        total = total + weight
    end
    
    if total <= 0 then
        return 1  -- 默认选择第一个
    end
    
    local randomValue = math.random(1, total)
    local cumulative = 0
    
    for i, weight in ipairs(weights) do
        cumulative = cumulative + weight
        if randomValue <= cumulative then
            return i
        end
    end
    
    return #weights  -- 兜底：选择最后一个
end

-- ================================
-- 步骤2-1：相邻情况的概率行为判断
-- ================================
function acJdgfMapItem:executeAdjacentBehavior(targetStrongpoint, targetIndex, aiData)
    -- 三重概率分支：配置格式 {理性%, 冒险%, 等待%}
    local adj = aiData.adj or {40,10,50}  -- 默认：40%理性，10%冒险，50%等待
    
    -- 【优化】使用通用概率选择函数
    local choice = self:selectByProbability(adj)
    
    if choice == 1 then
        -- 理性模式
        if self:checkPresetConditionAdjacent(targetStrongpoint, aiData) then
            -- 步骤3-1：派遣兵力占领该据点
            self:executeDirectAttack(targetIndex, aiData)
        end
        -- 条件不满足则等待下一轮循环
        
    elseif choice == 2 then
        -- 冒险模式
        if self:checkAdventureCondition(targetStrongpoint) then
            -- 步骤3-3：派遣兵力攻打该据点（以少攻多）
            self:executeAdventureAttack(targetIndex, aiData)
        end
        -- 条件不满足则等待下一轮循环
        
    else
        -- 无条件等待 (choice == 3)
        -- 步骤3-5：不做操作，等待下一轮循环
        self:executeUnconditionalWait()
    end
end

-- ================================
-- 步骤2-2：非相邻情况的概率行为判断
-- ================================
function acJdgfMapItem:executeNonAdjacentBehavior(targetId, aiData)
    -- 双重概率分支：配置格式 {积极%, 消极%}
    local nonAdj = aiData.nonAdj or {70,30}  -- 默认：70%积极，30%消极
    
    -- 【优化】使用通用概率选择函数
    local choice = self:selectByProbability(nonAdj)
    
    if choice == 1 then
        -- 积极模式
        if self:checkPresetConditionNonAdjacent(aiData) then
            -- 步骤3-2：根据难度判断中转策略
            local difficulty = aiData.difficulty or acJdgfMapItem.AI_DIFFICULTY_DEFAULT
            
            if difficulty == acJdgfMapItem.DIFFICULTY_EASY then
                -- 步骤4-1：简单难度的中转选择
                self:executeTransferAttackEasy(targetId, aiData)
            else
                -- 步骤4-2：困难难度的中转选择
                self:executeTransferAttackHard(targetId, aiData)
            end
        end
        -- 条件不满足则等待下一轮循环
    else
        -- 消极模式 (choice == 2)
        -- 步骤3-4：不做操作，等待下一轮循环
        self:executeUnconditionalWait()
    end
end

-- ================================
-- 新增行动类型实现
-- ================================

-- 检查冒险攻击条件：我方兵力小于目标兵力
function acJdgfMapItem:checkAdventureCondition(targetStrongpoint)
    return self.currentTroops > 0 and self.currentTroops < targetStrongpoint.currentTroops
end

-- 步骤3-3：执行冒险攻击（以少攻多）
function acJdgfMapItem:executeAdventureAttack(targetIndex, aiData)
    -- 冒险攻击：即使兵力不足也尝试攻击
    local attackTroops = self:dispatchTroops(0)  -- 不设置最低要求，派遣全部兵力
    if attackTroops > 0 then
        self.parentDialog:createMovingTroops(self.index, targetIndex, attackTroops)
        -- 冒险攻击不推进路线，让AI继续尝试这个目标
    end
end

-- 步骤3-4：执行强制等待
function acJdgfMapItem:executeForcedWait()
    -- 强制等待：不做任何操作，等待下一轮循环
    -- 这里可以添加一些调试信息，但不执行任何实际操作
    -- 调试代码已屏蔽
    -- if self.faction == 3 then
    --     print("🛌 据点", self.id, "选择强制等待（消极模式）")
    -- end
end

-- 步骤3-5：执行无条件等待
function acJdgfMapItem:executeUnconditionalWait()
    -- 无条件等待：不做任何操作，等待下一轮循环
    -- 这是新增的概率分支，既不检查兵力条件也不执行任何攻击行动
    -- 调试代码已屏蔽
    -- if self.faction == 3 then
    --     print("⏸️ 据点", self.id, "选择无条件等待（10%分支）")
    -- end
end

-- 执行随机行动
-- ================================
-- 随机行动系统主入口
-- ================================
function acJdgfMapItem:executeRandomAction(aiData)
    -- 检查兵力条件（基础过滤）
    if self.currentTroops <= 0 then
        return
    end
    
    -- 【步骤1】根据权重随机选择行为类型：进攻/等待/防守
    local ra = self.aiConfig.ra or {10, 60, 30}  -- 默认权重 {进攻, 防守, 等待}
    local actionType = self:selectRandomActionType(ra)
    
    -- 【分支执行】根据选择的行为类型执行对应逻辑
    if actionType == "attack" then
        -- 1-1 进攻：进入 2-1（判定关卡难度）
        self:executeRandomAttackBehavior(aiData)
    elseif actionType == "wait" then
        -- 1-2 等待：等待下一轮循环
        -- 直接返回，不执行任何操作
    elseif actionType == "defend" then
        -- 1-3 防守：同预设行动逻辑（从相邻性判断开始）
        self:executeRandomDefendBehavior(aiData)
    end
end

-- 查找同势力中能攻击目标的据点
function acJdgfMapItem:findFactionStrongpointCanAttackTarget(targetId)
    if not self.parentDialog or not self.parentDialog.strongpoints then
        return nil, nil
    end
    
    local candidates = {}
    
    -- 遍历所有据点，找到同势力且能攻击目标的据点
    for index, strongpoint in pairs(self.parentDialog.strongpoints) do
        if strongpoint and strongpoint.faction == self.faction then
            if strongpoint:canAttackTarget(targetId) and strongpoint.currentTroops > 0 then
                table.insert(candidates, {
                    strongpoint = strongpoint,
                    index = index,
                    troops = strongpoint.currentTroops
                })
            end
        end
    end
    
    if #candidates == 0 then
        return nil, nil
    end
    
    -- 选择兵力最多的据点作为攻击者
    table.sort(candidates, function(a, b)
        return a.troops > b.troops
    end)
    
    local best = candidates[1]
    return best.strongpoint, best.index
end

-- 检查预设行动条件（保留旧版本，供其他地方使用）
function acJdgfMapItem:checkPresetActionCondition(targetStrongpoint, aiData)
    local minTroopsRatio = aiData.config.ar  -- 兵力系数（默认0.6）
    local minTroops = self.maxTroops * minTroopsRatio
    local targetTroops = targetStrongpoint.currentTroops
    
    -- 当前兵力至少为兵力上限的N%，或大于等于目标据点当前兵力（取二者中较小值）
    local condition1 = self.currentTroops >= minTroops
    local condition2 = self.currentTroops >= targetTroops
    local result = condition1 or condition2
    
    return result
end

-- 检查预设行动条件 - 步骤2-1（相邻情况）
function acJdgfMapItem:checkPresetConditionAdjacent(targetStrongpoint, aiData)
    -- 【修正】根据目标类型使用不同的配置
    local minTroopsRatio = 0.6
    if targetStrongpoint.faction == 2 then
        -- 中立据点：使用an配置
        minTroopsRatio = self.aiConfig.an or 0.6
    else
        -- 敌方据点：使用ar配置
        minTroopsRatio = self.aiConfig.ar or 0.6
    end
    
    local minTroops = self.maxTroops * minTroopsRatio
    local targetTroops = targetStrongpoint.currentTroops
    
    -- 【修正】正确理解规则：兵力 >= min(N%兵力上限, 目标兵力)
    local minRequired = math.min(minTroops, targetTroops)
    local result = self.currentTroops >= minRequired
    
    if self.id == 18 then
        
        -- 【特殊标记】0兵力目标的情况
        if targetTroops == 0 then
            if result == false then
            else
            end
        end
    end
    
    return result
end

-- 检查预设行动条件 - 步骤2-2（不相邻情况）
function acJdgfMapItem:checkPresetConditionNonAdjacent(aiData)
    local minTroopsRatio = self.aiConfig.ar1 or self.aiConfig.ar  -- 不相邻兵力行动系数，如果没有ar1就用ar
    local minTroops = self.maxTroops * minTroopsRatio
    
    -- 我方据点当前兵力至少为兵力上限的N%时
    local result = self.currentTroops >= minTroops
    
    if self.id == 18 then
    elseif self.id == 19 then
    end
    
    return result
end

-- 执行直接攻击 - 步骤3-1
function acJdgfMapItem:executeDirectAttack(targetIndex, aiData)
    local targetStrongpoint = self.parentDialog.strongpoints[targetIndex]
    
    -- 【修正】条件检查已经在调用方完成，这里直接派遣全部兵力
    local attackTroops = self:dispatchTroops(0)  -- 不设置最低要求，派遣全部兵力
    if attackTroops > 0 then
        self.parentDialog:createMovingTroops(self.index, targetIndex, attackTroops)
        -- 【修正】攻击只是派遣兵力，不推进路线；只有占领目标据点时才推进路线
    end
end

-- 执行中转攻击 - 步骤4-1（简单难度）
function acJdgfMapItem:executeTransferAttackEasy(targetId, aiData)
    -- 简单难度：较小概率选择距离目标据点最近的己方据点，较大概率等权重随机选择其他己方据点
    local nearestProbability = 0.3  -- 较小概率选择最近的
    
    -- 检查两个策略是否有可用据点
    local nearestStrongpoint, nearestIndex = self:findNearestFriendlyStrongpoint(targetId)
    local randomStrongpoint, randomIndex = self:selectRandomFriendlyStrongpoint()
    
    local selectedStrongpoint, selectedIndex = nil, nil
    
    -- 根据可用策略选择
    if nearestStrongpoint and randomStrongpoint then
        -- 两个策略都有可用据点，按概率选择策略
        if math.random() < nearestProbability then
            selectedStrongpoint, selectedIndex = nearestStrongpoint, nearestIndex
        else
            selectedStrongpoint, selectedIndex = randomStrongpoint, randomIndex
        end
    elseif nearestStrongpoint then
        -- 只有最近策略有可用据点
        selectedStrongpoint, selectedIndex = nearestStrongpoint, nearestIndex
    elseif randomStrongpoint then
        -- 只有随机策略有可用据点
        selectedStrongpoint, selectedIndex = randomStrongpoint, randomIndex
    else
        -- 两个策略都没有可用据点
        return
    end
    
    if selectedStrongpoint and selectedIndex then
        self:executeTransferAttack(selectedStrongpoint, selectedIndex, aiData)
    end
end

-- 执行中转攻击 - 步骤4-2（困难难度）
function acJdgfMapItem:executeTransferAttackHard(targetId, aiData)
    -- 困难难度：较大概率选择距离目标据点最近的己方据点，较小概率等权重随机选择其他己方据点
    local nearestProbability = 0.7  -- 较大概率选择最近的
    
    -- 检查两个策略是否有可用据点
    local nearestStrongpoint, nearestIndex = self:findNearestFriendlyStrongpoint(targetId)
    local randomStrongpoint, randomIndex = self:selectRandomFriendlyStrongpoint()
    
    local selectedStrongpoint, selectedIndex = nil, nil
    
    -- 根据可用策略选择
    if nearestStrongpoint and randomStrongpoint then
        -- 两个策略都有可用据点，按概率选择策略
        if math.random() < nearestProbability then
            selectedStrongpoint, selectedIndex = nearestStrongpoint, nearestIndex
        else
            selectedStrongpoint, selectedIndex = randomStrongpoint, randomIndex
        end
    elseif nearestStrongpoint then
        -- 只有最近策略有可用据点
        selectedStrongpoint, selectedIndex = nearestStrongpoint, nearestIndex
    elseif randomStrongpoint then
        -- 只有随机策略有可用据点
        selectedStrongpoint, selectedIndex = randomStrongpoint, randomIndex
    else
        -- 两个策略都没有可用据点
        return
    end
    
    if selectedStrongpoint and selectedIndex then
        self:executeTransferAttack(selectedStrongpoint, selectedIndex, aiData)
    end
end

-- 执行中转兵力运送的实际操作
function acJdgfMapItem:executeTransferAttack(transferStrongpoint, transferIndex, aiData)
    if self.currentTroops > 0 then
        -- 【修复】检查当前据点和中转据点是否相邻
        local isAdjacent = self:canAttackTarget(transferStrongpoint.id)
        
        -- 【修复】只有相邻的据点才能派兵，禁止跨据点派兵
        if not isAdjacent then
            -- print("❌ 据点", self.id, "与中转据点", transferStrongpoint.id, "不相邻，取消派兵")
            return
        end
        
        -- 相邻情况：使用相邻条件（向友方据点运送兵力，条件相对宽松）
        local minTroopsRatio = self.aiConfig.ar1 or self.aiConfig.ar or 0.6
        local maxAllowed = self.maxTroops * minTroopsRatio
        -- 向友方运送兵力，不需要考虑目标兵力，直接使用自己的条件
        local minRequired = maxAllowed
        
        local transferTroops = self:dispatchTroops(minRequired)
        if transferTroops > 0 then
            -- 创建移动兵力：从当前据点运送到中转据点（仅相邻据点）
            local fromIndex = self.index
            if fromIndex then
                self.parentDialog:createMovingTroops(fromIndex, transferIndex, transferTroops)
                -- print("✅ 据点", self.id, "向相邻中转据点", transferStrongpoint.id, "派遣", transferTroops, "兵力")
            end
        end
    end
end

-- 查找距离目标最近的己方据点
function acJdgfMapItem:findNearestFriendlyStrongpoint(targetId)
    if not self.parentDialog or not self.parentDialog.strongpoints then
        return nil, nil
    end
    
    local friendlyStrongpoints = {}
    
    -- 收集所有己方据点（排除自己）
    for index, strongpoint in pairs(self.parentDialog.strongpoints) do
        if strongpoint and strongpoint.faction == self.faction and strongpoint.currentTroops > 0 and strongpoint.id ~= self.id then
            local distance = self:calculateDistanceToTarget(strongpoint.id, targetId)
            table.insert(friendlyStrongpoints, {
                strongpoint = strongpoint,
                index = index,
                distance = distance
            })
        end
    end
    
    if #friendlyStrongpoints == 0 then
        return nil, nil
    end
    
    -- 按距离排序，选择最近的
    table.sort(friendlyStrongpoints, function(a, b)
        return a.distance < b.distance
    end)
    
    local nearest = friendlyStrongpoints[1]
    
    return nearest.strongpoint, nearest.index
end

-- 查找符合兵力条件的距离目标最近的己方据点
function acJdgfMapItem:findQualifiedNearestStrongpoint(targetId, aiData)
    if not self.parentDialog or not self.parentDialog.strongpoints then
        return nil, nil
    end
    
    local friendlyStrongpoints = {}
    
    -- 收集所有己方据点（排除自己）并检查兵力条件
    for index, strongpoint in pairs(self.parentDialog.strongpoints) do
        if strongpoint and strongpoint.faction == self.faction and strongpoint.currentTroops > 0 and strongpoint.id ~= self.id then
            -- 检查兵力条件
            local minTroopsRatio = strongpoint.aiConfig.ar1 or strongpoint.aiConfig.ar or 0.6
            local minRequired = strongpoint.maxTroops * minTroopsRatio
            
            if strongpoint.currentTroops >= minRequired then
                local distance = self:calculateDistanceToTarget(strongpoint.id, targetId)
                table.insert(friendlyStrongpoints, {
                    strongpoint = strongpoint,
                    index = index,
                    distance = distance
                })
            end
        end
    end
    
    if #friendlyStrongpoints == 0 then
        return nil, nil
    end
    
    -- 按距离排序，选择最近的
    table.sort(friendlyStrongpoints, function(a, b)
        return a.distance < b.distance
    end)
    
    local nearest = friendlyStrongpoints[1]
    
    return nearest.strongpoint, nearest.index
end

-- 查找符合兵力条件的随机友方据点
function acJdgfMapItem:findQualifiedRandomStrongpoint(aiData)
    if not self.parentDialog or not self.parentDialog.strongpoints then
        return nil, nil
    end
    
    local friendlyStrongpoints = {}
    
    -- 收集所有己方据点（排除自己）并检查兵力条件
    for index, strongpoint in pairs(self.parentDialog.strongpoints) do
        if strongpoint and strongpoint.faction == self.faction and strongpoint.currentTroops > 0 and strongpoint.id ~= self.id then
            -- 检查兵力条件
            local minTroopsRatio = strongpoint.aiConfig.ar1 or strongpoint.aiConfig.ar or 0.6
            local minRequired = strongpoint.maxTroops * minTroopsRatio
            
            if strongpoint.currentTroops >= minRequired then
                table.insert(friendlyStrongpoints, {
                    strongpoint = strongpoint,
                    index = index
                })
            end
        end
    end
    
    if #friendlyStrongpoints == 0 then
        return nil, nil
    end
    
    -- 随机选择
    local randomIndex = math.random(1, #friendlyStrongpoints)
    local selected = friendlyStrongpoints[randomIndex]
    
    return selected.strongpoint, selected.index
end

-- 以上复杂筛选函数已删除，因为中转兵力运送只需要基本的友方据点选择

-- 等权重随机选择己方据点
function acJdgfMapItem:selectRandomFriendlyStrongpoint()
    if not self.parentDialog or not self.parentDialog.strongpoints then
        return nil, nil
    end
    
    local friendlyStrongpoints = {}
    
    -- 收集所有己方据点（排除自己）
    for index, strongpoint in pairs(self.parentDialog.strongpoints) do
        if strongpoint and strongpoint.faction == self.faction and strongpoint.currentTroops > 0 and strongpoint.id ~= self.id then
            table.insert(friendlyStrongpoints, {
                strongpoint = strongpoint,
                index = index
            })
        end
    end
    
    if #friendlyStrongpoints == 0 then
        return nil, nil
    end
    
    -- 随机选择
    local randomIndex = math.random(1, #friendlyStrongpoints)
    local selected = friendlyStrongpoints[randomIndex]
    
    return selected.strongpoint, selected.index
end

-- 计算据点到目标的距离（简化版本 - 基于连接跳数）
function acJdgfMapItem:calculateDistanceToTarget(fromId, targetId)
    if fromId == targetId then
        return 0
    end
    
    -- 简化计算：检查是否直接相邻
    local fromIndex = self.parentDialog:findStrongpointIndexById(fromId)
    if fromIndex then
        local fromStrongpoint = self.parentDialog.strongpoints[fromIndex]
        if fromStrongpoint and fromStrongpoint:canAttackTarget(targetId) then
            return 1  -- 直接相邻
        end
    end
    
    -- 如果不直接相邻，返回一个较大的值表示需要多跳
    return 2
end

-- 以上函数已删除，因为中转兵力运送不需要寻找中转据点的攻击目标

-- 根据权重随机选择行为
-- ================================
-- 随机行动辅助方法
-- ================================

-- 根据权重随机选择行为类型
function acJdgfMapItem:selectRandomActionType(weights)
    -- weights = {进攻权重, 防守权重, 等待权重}
    local totalWeight = weights[1] + weights[2] + weights[3]
    if totalWeight <= 0 then
        return "wait"  -- 权重配置错误，默认等待
    end
    
    local random = math.random(1, totalWeight)
    
    if random <= weights[1] then
        return "attack"  -- 1-1 进攻
    elseif random <= weights[1] + weights[2] then
        return "defend"  -- 1-3 防守
    else
        return "wait"    -- 1-2 等待
    end
end

-- ================================
-- 进攻行为实现（2-1 → 3-1/3-2 → 4-1/4-2/4-3/4-4 → 5-1/5-2/5-3/5-4 → 6-1/6-2）
-- ================================
function acJdgfMapItem:executeRandomAttackBehavior(aiData)
    -- 【步骤2-1】判定当前关卡难度
    local difficulty = aiData.difficulty or acJdgfMapItem.AI_DIFFICULTY_DEFAULT
    
    local targetInfo = nil
    if difficulty == acJdgfMapItem.DIFFICULTY_EASY then
        -- 【步骤3-1】简单难度目标选择
        targetInfo = self:selectRandomAttackTarget_Easy()
    else
        -- 【步骤3-2】困难难度目标选择  
        targetInfo = self:selectRandomAttackTarget_Hard()
    end
    
    if not targetInfo then
        return
    end
    
    -- 【步骤4-1/4-2/4-3/4-4】根据目标类型和难度执行对应逻辑
    if targetInfo.isNeutral then
        -- 中立目标
        if difficulty == acJdgfMapItem.DIFFICULTY_EASY then
            -- 4-2 中立目标（简单） → 5-2
            self:executeRandomAttack_NeutralEasy(targetInfo)
        else
            -- 4-3 中立目标（困难） → 5-3  
            self:executeRandomAttack_NeutralHard(targetInfo)
        end
    else
        -- 敌方目标
        if difficulty == acJdgfMapItem.DIFFICULTY_EASY then
            -- 4-1 敌方目标（简单） → 5-1
            self:executeRandomAttack_EnemyEasy(targetInfo)
        else
            -- 4-4 敌方目标（困难） → 5-4
            self:executeRandomAttack_EnemyHard(targetInfo)
        end
    end
end

-- 【3-1】简单难度目标选择：1其他电脑势力 2玩家势力 3中立据点 4同优先级等权重随机
function acJdgfMapItem:selectRandomAttackTarget_Easy()
    local targets = self:collectAttackableTargets()
    if #targets == 0 then
        return nil
    end
    
    -- 按优先级分组
    local priority1 = {}  -- 其他电脑势力据点
    local priority2 = {}  -- 玩家势力据点
    local priority3 = {}  -- 中立据点
    
    for _, target in pairs(targets) do
        if target.strongpoint.faction >= 3 and target.strongpoint.faction ~= self.faction then
            table.insert(priority1, target)  -- 其他电脑势力
        elseif target.strongpoint.faction == 1 then
            table.insert(priority2, target)  -- 玩家势力
        elseif target.strongpoint.faction == 2 then
            table.insert(priority3, target)  -- 中立
        end
    end
    
    -- 按优先级选择（优先级高的有目标就选择，否则降级）
    local selectedTargets = {}
    if #priority1 > 0 then
        selectedTargets = priority1
    elseif #priority2 > 0 then
        selectedTargets = priority2
    elseif #priority3 > 0 then
        selectedTargets = priority3
    end
    
    if #selectedTargets == 0 then
        return nil
    end
    
    -- 【修复】同优先级按兵力排序，选择兵力最少的
    table.sort(selectedTargets, function(a, b)
        return a.strongpoint.currentTroops < b.strongpoint.currentTroops
    end)
    local selected = selectedTargets[1]
    selected.isNeutral = (selected.strongpoint.faction == 2)
    
    return selected
end

-- 【3-2】困难难度目标选择：1玩家据点 2当前兵力最少的 3其他电脑势力 4当前兵力最少的中立据点
function acJdgfMapItem:selectRandomAttackTarget_Hard()
    local targets = self:collectAttackableTargets()
    if #targets == 0 then
        return nil
    end
    
    -- 按优先级分组并排序
    local playerTargets = {}     -- 玩家据点
    local computerTargets = {}   -- 其他电脑势力据点
    local neutralTargets = {}    -- 中立据点
    
    for _, target in pairs(targets) do
        if target.strongpoint.faction == 1 then
            table.insert(playerTargets, target)  -- 玩家据点
        elseif target.strongpoint.faction >= 3 and target.strongpoint.faction ~= self.faction then
            table.insert(computerTargets, target)  -- 其他电脑势力
        elseif target.strongpoint.faction == 2 then
            table.insert(neutralTargets, target)  -- 中立据点
        end
    end
    
    -- 按兵力排序（从少到多）
    local function sortByTroops(a, b)
        return a.strongpoint.currentTroops < b.strongpoint.currentTroops
    end
    
    table.sort(computerTargets, sortByTroops)
    table.sort(neutralTargets, sortByTroops)
    
    -- 按优先级选择
    local selected = nil
    if #playerTargets > 0 then
        -- 优先级1：玩家据点（选择兵力最少的）
        table.sort(playerTargets, sortByTroops)
        selected = playerTargets[1]
    elseif #computerTargets > 0 then
        -- 优先级2：其他电脑势力据点（选择兵力最少的）
        selected = computerTargets[1]
    elseif #neutralTargets > 0 then
        -- 优先级3：中立据点（选择兵力最少的）
        selected = neutralTargets[1]
    end
    
    if not selected then
        return nil
    end
    
    selected.isNeutral = (selected.strongpoint.faction == 2)
    
    return selected
end

-- 收集可攻击的目标（相邻据点中的非己方据点）
function acJdgfMapItem:collectAttackableTargets()
    local targets = {}
    
    for _, connectedId in pairs(self.connections) do
        local targetIndex = self.parentDialog:findStrongpointIndexById(connectedId)
        if targetIndex then
            local target = self.parentDialog.strongpoints[targetIndex]
            -- 只收集非己方据点作为潜在攻击目标
            if target and target.faction ~= self.faction then
                table.insert(targets, {
                    index = targetIndex,
                    strongpoint = target
                })
            end
        end
    end
    
    return targets
end

-- ================================
-- 攻击执行方法（5-1/5-2/5-3/5-4 → 6-1/6-2）
-- ================================

-- 【5-1】敌方目标（简单）：兵力≥min(N%兵力上限, 目标兵力) → 6-1派遣攻占
function acJdgfMapItem:executeRandomAttack_EnemyEasy(targetInfo)
    -- 【修正】条件检查：兵力≥min(N%兵力上限, 目标兵力)
    local targetTroops = targetInfo.strongpoint.currentTroops
    
    -- 使用ar配置作为兵力比例要求
    local minTroopsRatio = self.aiConfig.ar or 0.6
    local minTroopsFromRatio = self.maxTroops * minTroopsRatio
    
    -- 正确的条件：兵力≥较小值
    local minRequired = math.min(minTroopsFromRatio, targetTroops)
    local canAttack = self.currentTroops >= minRequired
    
    if canAttack then
        -- 6-1 派遣攻占
        local attackTroops = self:dispatchTroops(0)  -- 条件已检查，直接派遣全部兵力
        if attackTroops > 0 then
            self.parentDialog:createMovingTroops(self.index, targetInfo.index, attackTroops)
        end
    end
end

-- 【5-4】敌方目标（困难）：兵力≥min(N%兵力上限, 目标兵力) → 6-2派遣攻占
function acJdgfMapItem:executeRandomAttack_EnemyHard(targetInfo)
    -- 【修正】条件检查：兵力≥min(N%兵力上限, 目标兵力)
    local targetTroops = targetInfo.strongpoint.currentTroops
    
    -- 使用ar配置作为兵力比例要求
    local minTroopsRatio = self.aiConfig.ar or 0.6
    local minTroopsFromRatio = self.maxTroops * minTroopsRatio
    
    -- 正确的条件：兵力≥较小值
    local minRequired = math.min(minTroopsFromRatio, targetTroops)
    local canAttack = self.currentTroops >= minRequired
    
    if canAttack then
        -- 6-2 派遣攻占
        local attackTroops = self:dispatchTroops(0)  -- 条件已检查，直接派遣全部兵力
        if attackTroops > 0 then
            self.parentDialog:createMovingTroops(self.index, targetInfo.index, attackTroops)
        end
    end
end

-- 【5-2】中立目标（简单）：同预设行动逻辑（从相邻性判断开始）
function acJdgfMapItem:executeRandomAttack_NeutralEasy(targetInfo)
    -- 复用预设行动的完整逻辑（从步骤1开始：相邻性判断）
    self:executePresetActionLogic_ForRandomMode(targetInfo.strongpoint.id, targetInfo.index, acJdgfMapItem.DIFFICULTY_EASY)
end

-- 【5-3】中立目标（困难）：同预设行动逻辑（从相邻性判断开始）
function acJdgfMapItem:executeRandomAttack_NeutralHard(targetInfo)
    -- 复用预设行动的完整逻辑（从步骤1开始：相邻性判断）
    self:executePresetActionLogic_ForRandomMode(targetInfo.strongpoint.id, targetInfo.index, acJdgfMapItem.DIFFICULTY_HARD)
end

-- ================================  
-- 防守行为实现（1-3：同预设行动逻辑）
-- ================================
function acJdgfMapItem:executeRandomDefendBehavior(aiData)
    -- 【修复】首先检查防守兵力条件（使用ad配置）
    local minTroopsRatio = self.aiConfig.ad or 0.6  -- 防守据点兵力比例
    local minTroops = self.maxTroops * minTroopsRatio
    
    if self.currentTroops < minTroops then
        return  -- 兵力不足，无法进行防守
    end
    
    -- 选择需要支援的友方据点
    local friendlyTarget = self:selectDefendTarget()
    if not friendlyTarget then
        return
    end
    
    -- 【修复】直接派遣支援，不需要额外的兵力限制（同势力支援）
    local attackTroops = self:dispatchTroops(minTroops)  -- 使用ad配置作为最低要求
    if attackTroops > 0 then
        self.parentDialog:createMovingTroops(self.index, friendlyTarget.index, attackTroops)
    end
end

-- 选择需要防守的友方据点（优先选择受威胁的据点）
function acJdgfMapItem:selectDefendTarget()
    local friendlyTargets = {}
    
    -- 收集相邻的友方据点
    for _, connectedId in pairs(self.connections) do
        local targetIndex = self.parentDialog:findStrongpointIndexById(connectedId)
        if targetIndex then
            local target = self.parentDialog.strongpoints[targetIndex]
            if target and target.faction == self.faction then
                local threat = self:calculateThreatLevel(target)
                table.insert(friendlyTargets, {
                    index = targetIndex,
                    strongpoint = target,
                    threat = threat
                })
            end
        end
    end
    
    if #friendlyTargets == 0 then
        return nil
    end
    
    -- 按威胁程度排序，优先支援受威胁最大的据点
    table.sort(friendlyTargets, function(a, b)
        return a.threat > b.threat
    end)
    
    return friendlyTargets[1]
end

-- 计算据点的威胁程度（周围敌方据点的兵力总和）
function acJdgfMapItem:calculateThreatLevel(strongpoint)
    local threatLevel = 0
    
    for _, connectedId in pairs(strongpoint.connections) do
        local neighborIndex = self.parentDialog:findStrongpointIndexById(connectedId)
        if neighborIndex then
            local neighbor = self.parentDialog.strongpoints[neighborIndex]
            if neighbor and neighbor.faction ~= self.faction and neighbor.faction ~= 2 then
                -- 敌方据点，累加其兵力作为威胁值
                threatLevel = threatLevel + neighbor.currentTroops
            end
        end
    end
    
    return threatLevel
end

-- ================================
-- 预设行动逻辑复用（供随机行动调用）
-- ================================
function acJdgfMapItem:executePresetActionLogic_ForRandomMode(targetId, targetIndex, difficulty)
    local targetStrongpoint = self.parentDialog.strongpoints[targetIndex]
    if not targetStrongpoint then
        return
    end
    
    -- 【步骤1】我方据点是否与目标据点相邻
    local isAdjacent = self:canAttackTarget(targetId)
    
    if isAdjacent then
        -- 【步骤2-1】相邻情况的条件判断
        if self:checkPresetConditionAdjacent_ForRandom(targetStrongpoint) then
            -- 【步骤3-1】直接攻击
            self:executeDirectAttack_ForRandom(targetIndex, targetStrongpoint)
        end
    else
        -- 【步骤2-2】不相邻情况的条件判断
        if self:checkPresetConditionNonAdjacent_ForRandom() then
            -- 【步骤3-2】根据难度选择中转策略
            if difficulty == acJdgfMapItem.DIFFICULTY_EASY then
                self:executeTransferAttackEasy_ForRandom(targetId)
            else
                self:executeTransferAttackHard_ForRandom(targetId)
            end
        end
    end
end

-- 随机模式下的相邻条件检查（使用正确的min逻辑）
function acJdgfMapItem:checkPresetConditionAdjacent_ForRandom(targetStrongpoint)
    -- 【修正】统一使用正确的min逻辑：兵力 >= min(N%兵力上限, 目标兵力)
    local minTroopsRatio = 0.6
    if targetStrongpoint.faction == 2 then
        -- 中立据点：使用an配置
        minTroopsRatio = self.aiConfig.an or 0.6
    else
        -- 敌方据点：使用ar配置  
        minTroopsRatio = self.aiConfig.ar or 0.6
    end
    
    local minTroops = self.maxTroops * minTroopsRatio
    local targetTroops = targetStrongpoint.currentTroops
    local minRequired = math.min(minTroops, targetTroops)
    local result = self.currentTroops >= minRequired
    
    return result
end

-- 随机模式下的不相邻条件检查
function acJdgfMapItem:checkPresetConditionNonAdjacent_ForRandom()
    local minTroopsRatio = self.aiConfig.ar1 or self.aiConfig.ar or 0.6
    local minTroops = self.maxTroops * minTroopsRatio
    local result = self.currentTroops >= minTroops
    
    return result
end

-- 随机模式下的直接攻击
function acJdgfMapItem:executeDirectAttack_ForRandom(targetIndex, targetStrongpoint)
    -- 【修正】条件检查已经在调用方完成，这里直接派遣全部兵力
    local attackTroops = self:dispatchTroops(0)  -- 不设置最低要求，派遣全部兵力
    if attackTroops > 0 then
        self.parentDialog:createMovingTroops(self.index, targetIndex, attackTroops)
    end
end

-- 随机模式下的简单难度中转攻击
function acJdgfMapItem:executeTransferAttackEasy_ForRandom(targetId)
    -- 简单难度：较小概率选择距离目标据点最近的己方据点
    local nearestProbability = 0.3
    
    local selectedStrongpoint, selectedIndex = nil, nil
    
    if math.random() < nearestProbability then
        selectedStrongpoint, selectedIndex = self:findNearestFriendlyStrongpoint(targetId)
    else
        selectedStrongpoint, selectedIndex = self:selectRandomFriendlyStrongpoint()
    end
    
    if selectedStrongpoint and selectedIndex then
        self:executeTransferAttack_ForRandom(selectedStrongpoint, selectedIndex)
    end
end

-- 随机模式下的困难难度中转攻击  
function acJdgfMapItem:executeTransferAttackHard_ForRandom(targetId)
    -- 困难难度：较大概率选择距离目标据点最近的己方据点
    local nearestProbability = 0.7
    
    local selectedStrongpoint, selectedIndex = nil, nil
    
    if math.random() < nearestProbability then
        selectedStrongpoint, selectedIndex = self:findNearestFriendlyStrongpoint(targetId)
    else
        selectedStrongpoint, selectedIndex = self:selectRandomFriendlyStrongpoint()
    end
    
    if selectedStrongpoint and selectedIndex then
        self:executeTransferAttack_ForRandom(selectedStrongpoint, selectedIndex)
    end
end

-- 随机模式下的中转兵力运送执行（简化版）
function acJdgfMapItem:executeTransferAttack_ForRandom(transferStrongpoint, transferIndex)
    -- 随机模式和预设模式使用相同的中转兵力运送逻辑
    self:executeTransferAttack(transferStrongpoint, transferIndex, nil)
end

-- 以上函数已删除，因为中转兵力运送不需要复杂的目标选择逻辑

-- -- ================================
-- -- 旧版随机攻击方法（保留作为备用）
-- -- 新的随机行动系统使用 executeRandomAction → executeRandomAttackBehavior 流程
-- -- ================================
-- function acJdgfMapItem:executeRandomAttack(aiData, isDebugTarget)
--     local targets = {}
    
--     -- 收集可攻击的目标
--     for _, connectedId in pairs(self.connections) do
--         local targetIndex = self.parentDialog:findStrongpointIndexById(connectedId)
--         if targetIndex then
--             local target = self.parentDialog.strongpoints[targetIndex]
--             if target.faction ~= self.faction then
--                 table.insert(targets, {
--                     index = targetIndex,
--                     strongpoint = target,
--                     priority = self:getAttackPriority(target, aiData.difficulty),
--                     troops = target.currentTroops
--                 })
--             end
--         end
--     end
    
--     if #targets == 0 then return end
    
--     -- 根据难度排序目标
--     table.sort(targets, function(a, b)
--         if a.priority ~= b.priority then
--             return a.priority > b.priority  -- 优先级高的在前
--         else
--             return a.troops < b.troops      -- 同优先级的，兵力少的在前
--         end
--     end)
    
--     -- 选择目标并检查攻击条件
--     for _, target in pairs(targets) do
--         if self:checkRandomAttackCondition(target.strongpoint, aiData) then
--             -- 计算最低派遣兵力要求
--             local minRequired = 0
--             if target.strongpoint.faction >= 3 then
--                 -- 敌方据点：需要兵力≥对方兵力
--                 minRequired = target.strongpoint.currentTroops
--             else
--                 -- 中立据点：需要满足an比例或兵力≥目标兵力
--                 local minTroopsRatio = self.aiConfig.an
--                 local minTroops = self.maxTroops * minTroopsRatio
--                 minRequired = math.min(minTroops, target.strongpoint.currentTroops)
--             end
            
--             local attackTroops = self:dispatchTroops(minRequired)
--             if attackTroops > 0 then
--                 self.parentDialog:createMovingTroops(self.index, target.index, attackTroops)
--                 return
--             end
--         end
--     end
-- end

-- 获取攻击优先级
function acJdgfMapItem:getAttackPriority(target, difficulty)
    if difficulty == acJdgfMapItem.DIFFICULTY_EASY then
        -- 简单难度：其他电脑势力 > 玩家势力 > 中立据点
        if target.faction >= 3 then return 3  -- 其他电脑势力
        elseif target.faction == 1 then return 2  -- 玩家势力
        else return 1  -- 中立据点
        end
    else
        -- 困难难度：玩家据点 > 其他电脑势力据点 > 中立据点
        if target.faction == 1 then return 3  -- 玩家据点
        elseif target.faction >= 3 then return 2  -- 其他电脑势力
        else return 1  -- 中立据点
        end
    end
end

-- 【修正】检查随机攻击条件
function acJdgfMapItem:checkRandomAttackCondition(targetStrongpoint, aiData)
    -- 【修正】统一使用正确的min逻辑：兵力 >= min(N%兵力上限, 目标兵力)
    local minTroopsRatio = 0.6
    if targetStrongpoint.faction >= 3 then
        -- 敌方据点：使用ar配置
        minTroopsRatio = self.aiConfig.ar or 0.6
    else
        -- 中立据点：使用an配置
        minTroopsRatio = self.aiConfig.an or 0.6
    end
    
    local minTroops = self.maxTroops * minTroopsRatio
    local targetTroops = targetStrongpoint.currentTroops
    local minRequired = math.min(minTroops, targetTroops)
    
    return self.currentTroops >= minRequired
end

-- 执行随机防守
function acJdgfMapItem:executeRandomDefend(aiData)
    -- 检查防守条件
    local minTroopsRatio = self.aiConfig.ad  -- 防守据点兵力比例
    local minTroops = self.maxTroops * minTroopsRatio
    
    if self.currentTroops < minTroops then
        return  -- 兵力不足，无法防守
    end
    
    -- 寻找友方据点进行支援
    local friendlyTargets = {}
    for _, connectedId in pairs(self.connections) do
        local targetIndex = self.parentDialog:findStrongpointIndexById(connectedId)
        if targetIndex then
            local target = self.parentDialog.strongpoints[targetIndex]
            if target.faction == self.faction then
                table.insert(friendlyTargets, {
                    index = targetIndex,
                    strongpoint = target,
                    distance = self:getDistanceToEnemies(target)
                })
            end
        end
    end
    
    if #friendlyTargets == 0 then return end
    
    -- 根据难度选择支援目标
    local selectedTarget = nil
    local dc = aiData.config.dc  -- 防守选择离敌方据点近的据点概率
    
    if math.random() < dc then
        -- 选择离敌方据点最近的友方据点
        table.sort(friendlyTargets, function(a, b) return a.distance < b.distance end)
        selectedTarget = friendlyTargets[1]
    else
        -- 等权重随机选择其他友方据点
        selectedTarget = friendlyTargets[math.random(#friendlyTargets)]
    end
    
    if selectedTarget then
        local supportTroops = math.floor(self.currentTroops * 0.5)  -- 派遣一半兵力支援
        if supportTroops > 0 then
            self.currentTroops = self.currentTroops - supportTroops
            self.parentDialog:createMovingTroops(self.index, selectedTarget.index, supportTroops)
        end
    end
end

-- 计算到敌方据点的距离（简化版本）
function acJdgfMapItem:getDistanceToEnemies(strongpoint)
    for _, connectedId in pairs(strongpoint.connections) do
        local neighborIndex = self.parentDialog:findStrongpointIndexById(connectedId)
        if neighborIndex then
            local neighbor = self.parentDialog.strongpoints[neighborIndex]
            if neighbor.faction ~= strongpoint.faction and neighbor.faction ~= 2 then
                -- 找到敌方据点，距离为1（相邻）
                return 1
            end
        end
    end
    
    -- 没有直接相邻的敌方据点，返回较大的距离值
    return 10
end

-- 势力变化时更新相关系统
function acJdgfMapItem:updateFaction(newFaction)
    local oldFaction = self.faction
    self.faction = newFaction
    
    -- 【调试】输出势力变化详情
    if newFaction >= 3 then
    end
    
    -- 重新计算征兵能力
    self:updateRecruitAbility()
    
    -- 立即更新UI显示（包括名称和颜色）
    self:updateUI()
    
    -- 调试代码已屏蔽
    -- if self.id == 31 then  -- 调试地块31的UI更新
    -- end
    
    -- 重置派遣时间，允许立即派遣兵力
    self.lastDispatchTime = nil
    
    -- 【修正】检查路线推进：据点被AI势力占领时，检查是否为预设路线目标
    if newFaction >= 3 and oldFaction < 3 then
        -- 据点被AI势力新占领，检查所有AI势力的预设路线推进
        local aiData = self.parentDialog.aiFactions and self.parentDialog.aiFactions[newFaction]
        if aiData and aiData.presetRoute and aiData.actionMode == "preset" then
            local currentTarget = aiData.presetRoute[aiData.routeIndex]
            if currentTarget == self.id then
                -- 当前据点正是预设路线的目标，推进路线
                local oldIndex = aiData.routeIndex
                aiData.routeIndex = aiData.routeIndex + 1
                
                
                if aiData.routeIndex > #aiData.presetRoute then
                    aiData.routeCompleted = true
                    aiData.actionMode = "random"
                else
                end
            end
        end
    end
    
    -- 更新AI相关状态
    if newFaction >= 3 then
        -- AI势力：重新初始化所有AI状态
        self.lastNeighborState = self:getNeighborStatesSnapshot()
        self.aiActionCounter = 0  -- 重置计时器，重新开始3秒循环
        self.neighborChangeTimer = 1.0  -- 【修复】立即触发相邻状态变化检查（1秒后执行）
        
    elseif oldFaction >= 3 then
        -- 从AI势力变为非AI势力，清理AI状态
        self.lastNeighborState = {}
        self.aiActionCounter = 0
        self.neighborChangeTimer = 0
        -- 调试代码已屏蔽  
        -- if self.id == 18 then
        -- end
    end
end

-- 静态方法：从配置创建据点对象（简化版）
--index 据点的下标 
function acJdgfMapItem.createFromConfig(index,parentDialog)
    if not parentDialog then
        return nil
    end
    -- 从父对话框获取必要数据
    local stageData = acJdgfVoApi:getCurrentStageData(parentDialog.mapIndex)
    local adjList = acJdgfVoApi:getAcCfg("adjList")
    
    if not stageData or not stageData.mid or not stageData.mid[index] then
        return nil
    end
    local tos = acJdgfVoApi:getAcCfg("tos")
    local strongpointId = stageData.mid[index]  --据点的地块ID
    local initialTroops = stageData.ims and stageData.ims[index] or 10  -- ims = 据点初始兵力
    local maxTroops = stageData.ms and stageData.ms[index] or 20       -- ms = 据点兵力上限
    local faction = stageData.mt and stageData.mt[index] or 2
    
    -- 从父对话框获取据点位置
    local position = parentDialog:getStrongpointPosition(strongpointId)
    if not position then
        return nil
    end
    
    -- 判断是否可以征兵：所有非中立据点都可征兵
    local canRecruit = faction ~= 2  -- 中立据点(faction=2)不可征兵，其他据点都可以征兵
    local isMainBase = canRecruit    -- 可征兵的据点即为主据点
    
    -- 获取连接关系
    local connections = {}
    if adjList and adjList[strongpointId] then
        connections = adjList[strongpointId].adj or {}
    end
    
    --adj={40,10,50},ar=0.6,nonAdj={70,30},
    -- AI配置参数
    local aiConfig = {
        ar = stageData.ar or 0.6,   -- 相邻兵力系数
        ra = stageData.ra or {10,60,30}, -- 随机行为权重
        adj = stageData.adj or {40,10,50},   -- 相邻情况的概率行为判断（正常，少打多，等待）
        nonAdj = stageData.nonAdj or {70,30},   -- 不相邻情况的概率行为判断(调兵，等待)
        an = stageData.an or 0.6,   -- 派遣中立据点兵力比例
        ad = stageData.ad or 0.6,   -- 防守据点兵力比例
        dc = stageData.dc or 0.3    -- 防守选择离敌方据点近的概率
    }
    
    local initData = {
        id = strongpointId,  --据点的地块ID
        index = index,       --据点在mid里的下标
        name = getlocal("ac_jdgf_strongpoint") .. strongpointId,
        position = position,
        faction = faction,   --势力
        currentTroops = initialTroops, --当前兵力
        maxTroops = maxTroops, --兵力上限
        canRecruit = canRecruit, --是否可征兵
        isMainBase = isMainBase, --是否为主据点
        recruitTime = tos or 10, --征兵周期
        connections = connections, --连接的据点ID列表
        aiConfig = aiConfig,
        aiActionInterval = stageData.act or 3,
        parentDialog = parentDialog
    }
    
    return acJdgfMapItem:new(initData)
end

-- ================================
-- 【随机行动系统实现总结】
--
-- ✅ 完整实现了随机行动流程图的所有分支和逻辑
--
-- 🔄 【状态切换】（预设→随机，不可逆）
--   - 3种触发条件：路线完成/被阻断/己方据点被占领
--   - 自动刷新计时器、数据状态、征兵进度
--
-- 🎯 【行为类型】
--   - 进攻：完整的2-1→3-1/3-2→4-1~4-4→5-1~5-4→6-1/6-2流程
--   - 等待：跳过操作，等待下轮循环
--   - 防守：复用预设行动逻辑，支援友方据点
--
-- 🎮 【难度区分】
--   - 简单：优先攻击其他电脑势力
--   - 困难：优先攻击玩家，选择兵力少的目标
--
-- 📋 【预设逻辑复用】
--   - 完整的相邻性判断
--   - ar/ar1/an/ad配置参数使用
--   - 中转攻击策略选择
--
-- 💥 【兵力派遣】
--   - 根据目标类型使用不同的最低兵力要求
--   - 敌方目标：直接比较兵力
--   - 中立目标：使用配置比例检查
--
-- 📊 【调试支持】
--   - 每个判断分支都有详细注释和调试输出
--   - 清晰的流程追踪和状态显示
-- ================================

return acJdgfMapItem


