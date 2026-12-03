
require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfMapItem"
require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfTouchManager"
require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfResult"

acJdgfMapDialog=newSmallDialog:new()

function acJdgfMapDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    G_ap("public/acJdgf/acJdgfImage")
    G_ap("public/acJdgf/acJdgTitleMap1")
    G_ap("public/acJdgf/acJdgTitleMap2")
     -- 游戏状态管理
     nc.gameState = "preparing"     -- preparing, playing, victory, defeat
     nc.mapIndex = 1               -- 当前关卡
     nc.strongpoints = {}          -- 据点数据
     nc.mapNodeArr = {}            -- 据点UI数组
     nc.selectedStrongpoint = nil  -- 当前选中的据点
     nc.canUseProps = false        -- 是否可以使用道具
     nc.connectionLines = {}       -- 连接线
     nc.propsUsed = {}             -- 已使用的道具次数
     
     -- 道具系统管理
     nc.propEnabled = false        -- 道具是否可用
     nc.propEnableTime = 0         -- 道具启用倒计时
     nc.propEnableDelay = 3        -- 道具启用延迟时间（从配置读取）
     nc.bottomSp = nil             -- 底部道具面板
     nc.propItems = {}             -- 道具UI元素引用
     
     -- AI系统重新设计
     nc.aiFactions = {}            -- AI势力数据 {[factionId] = {...}}
     nc.aiActionInterval = 3       -- AI行动间隔（从配置读取）
     
    -- 兵力对比条系统
    nc.powerBar = nil             -- 兵力对比条容器
    nc.powerBarBg = nil           -- 对比条底图
    nc.powerBarColors = {}        -- 势力颜色条 {[factionId] = colorSprite}
    nc.powerBarTimer = nil        -- 更新定时器
    nc.powerBarUpdateInterval = 3 -- 更新间隔（从配置读取）
    
    -- 移动兵力跟踪系统
    nc.movingTroopsTracker = {}   -- 跟踪移动中的兵力 {troopId = {faction, troopCount, fromIndex, toIndex}}
    nc.nextTroopId = 1            -- 兵力ID计数器
	return nc
end

function acJdgfMapDialog:initOtherParams()
    if self.dataTb then
    self.mapIndex = self.dataTb.mapIndex
    end
end

function acJdgfMapDialog:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    
    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acJdgf/ac_jdgf_map_bg.jpg", ccp(G_SW / 2,G_SH), {anchorCcp=ccp(0.5,1)})
   
    self.mapNode = CCNode:create()
    self.mapNode:setPosition(ccp(G_SW / 2,G_SH / 2 - 50))
    self.bgLayer:addChild(self.mapNode)


    --重新开始
    local restartFunc = function()
        self:showRestartDialog()
    end
    G_addSp(self.bgLayer,ccp(8,G_SH - 88),"ac_jdgf_btn_restart.png",{callFun = restartFunc,layerNum = self.layerNum ,anchorCcp=ccp(0,1)})

   
    local closeFunc = function()
        if acJdgfVoApi:acIsStop() then 
            self:close()
            return
        end
        local callback = function()
            acJdgfVoApi:requestRoundOver(self.mapIndex,2,function()
                eventDispatcher:dispatchEvent("jdgf.message",{type = "refresh"})
        self:close()
            end)
        end
        local cancelFunc = function()
           
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callback,getlocal("dialog_title_prompt"),getlocal("ac_jdgf_exit_tips"),nil,self.layerNum+10,nil,nil,cancelFunc)
    end
    G_addSp(self.bgLayer,ccp(G_SW - 7,G_SH - 17),"ac_jdgf_btn_close.png",{childNum = 1,callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})
    
    -- 初始化调试UI
    -- self:initDebugUI()
    
    -- 初始化游戏内容
    self:initMapList()
    self:initPropButtons()
    self:initGameInfo()
    self:initPowerBar()
    self.touchManager = acJdgfTouchManager:new(self.layerNum, self)
    
    -- 【新增】显示开场动画
    self:showStartAnimation()
    -- self:showResultDialog(1)
end


function acJdgfMapDialog:initMapList()
    -- 初始化据点数据
    self:initStrongpointData()
    
    -- 【移除点击逻辑】现在使用拖动触摸管理器，不再需要点击回调
    local mapBack = nil  -- 不再使用点击回调

    -- 创建据点UI
    if self.mapNode then
        local x,y = self.mapNode:getPosition()
        -- CCNode 没有 getOpacity 属性
    end
    
    local uiCreatedCount = 0
    for i, strongpoint in pairs(self.strongpoints) do
        if strongpoint then
            local result = strongpoint:createUI(self.mapNode, self.layerNum, mapBack)
            if result then
                uiCreatedCount = uiCreatedCount + 1
            else
        end
    end
    end
    
    if self.mapNode:getScale() ~= 0.8 then
    self.mapNode:setScale(0.8)
    end
    
    -- 检查mapNode的子节点数量
    if self.mapNode then
    end

    -- 游戏循环已移除，使用事件驱动机制
    -- 【修改】游戏状态由开场动画控制，不在这里设置为playing
    -- self.gameState = "playing"  -- 开始游戏改为由动画控制
end


-- 初始化据点数据
function acJdgfMapDialog:initStrongpointData()
    local stageList = acJdgfVoApi:getAcCfg("stageList")
    if stageList then
        for i = 1, 5 do
        end
    end
    
    local stageData = stageList and stageList[self.mapIndex]
    
    if not stageData then
        return
    end
    
    
    -- 清空旧数据
    self.strongpoints = {}
    
    -- 据点数量统计
    local size = SizeOfTable(stageData.mid)
    
    -- 根据配置创建据点对象
    for k, v in pairs(stageData.mid) do
        local strongpoint = acJdgfMapItem.createFromConfig(k, self)
        if strongpoint then
            self.strongpoints[k] = strongpoint
        else
        end
    end
    
    -- 调试信息：检查地块18的据点信息
    for index, strongpoint in pairs(self.strongpoints) do
        if strongpoint.id == 18 then
            break
        end
    end
    
    -- 初始化AI系统
    self:initAISystem(stageData)
end


-- 据点点击处理
function acJdgfMapDialog:onStrongpointClick(strongpointIndex)
    -- 【防护检查】游戏状态检查
    if self.gameState ~= "playing" or self.gameState == "disposed" then
        return
    end
    
    local strongpoint = self.strongpoints[strongpointIndex]
    if not strongpoint then
        return
    end
    
    -- 如果点击的是我方据点
    if strongpoint.faction == 1 then
        -- 取消之前选中的据点
        if self.selectedStrongpoint then
            local prevSelected = self.strongpoints[self.selectedStrongpoint]
            if prevSelected then
                prevSelected:setSelected(false)
            end
        end
        
        -- 选中该据点
        if self.selectedStrongpoint == strongpointIndex then
            self.selectedStrongpoint = nil  -- 取消选中
            strongpoint:setSelected(false)
        else
            self.selectedStrongpoint = strongpointIndex
            strongpoint:setSelected(true)
        end
        
    -- 如果点击的是其他据点，且已选中我方据点
    elseif self.selectedStrongpoint then
        local selectedStrongpoint = self.strongpoints[self.selectedStrongpoint]
        if selectedStrongpoint and selectedStrongpoint.faction == 1 then
            -- 检查是否相连且有足够兵力
            if selectedStrongpoint.currentTroops <= 0 then
                G_showTipsDialog(getlocal("ac_jdgf_troops_insufficient"))
            elseif selectedStrongpoint:canAttackTarget(strongpoint.id) then
                -- 发起攻击
                self:attackStrongpoint(self.selectedStrongpoint, strongpointIndex)
            else
                G_showTipsDialog(getlocal("ac_jdgf_not_connected"))
            end
        end
    end
end


-- 攻击据点
function acJdgfMapDialog:attackStrongpoint(fromIndex, toIndex)
    local fromStrongpoint = self.strongpoints[fromIndex]
    local toStrongpoint = self.strongpoints[toIndex]
    
    if not fromStrongpoint or not toStrongpoint then
        return
    end
    
    -- 派遣兵力（使用据点对象的方法）
    local attackTroops = fromStrongpoint:dispatchTroops()
    if attackTroops < 1 then
        G_showTipsDialog(getlocal("ac_jdgf_troops_insufficient"))
        return
    end
    
    -- 创建移动中的兵力对象
    self:createMovingTroops(fromIndex, toIndex, attackTroops)
    
    -- 取消选中
    if self.selectedStrongpoint then
        local selectedStrongpoint = self.strongpoints[self.selectedStrongpoint]
        if selectedStrongpoint then
            selectedStrongpoint:setSelected(false)
        end
    end
    self.selectedStrongpoint = nil
end

-- 游戏循环已移除：所有功能都使用事件驱动机制
-- - 移动兵力：使用CCMoveTo独立动作
-- - 征兵更新：各据点1秒主计时器  
-- - AI逻辑：各据点1秒主计时器 + 事件触发
-- - AI状态检查：战斗后事件驱动触发

-- updateGame 已移除：改为事件驱动机制

-- ================================= 移动兵力检查辅助方法 =================================

-- 检查是否有指定势力的移动兵力
function acJdgfMapDialog:hasMovingTroopsOfFaction(factionType)
    if not self.movingTroopsTracker then
        return false
    end
    
    for troopId, troopInfo in pairs(self.movingTroopsTracker) do
        if factionType == "player" and troopInfo.faction == 1 then
            return true
        elseif factionType == "enemy" and troopInfo.faction >= 3 then
            return true
        elseif factionType == "neutral" and troopInfo.faction == 2 then
            return true
        elseif type(factionType) == "number" and troopInfo.faction == factionType then
            return true
        end
    end
    
    return false
end

-- 统计指定势力的移动兵力数量
function acJdgfMapDialog:countMovingTroopsOfFaction(factionType)
    local count = 0
    if not self.movingTroopsTracker then
        return count
    end
    
    for troopId, troopInfo in pairs(self.movingTroopsTracker) do
        if factionType == "player" and troopInfo.faction == 1 then
            count = count + troopInfo.troopCount
        elseif factionType == "enemy" and troopInfo.faction >= 3 then
            count = count + troopInfo.troopCount
        elseif factionType == "neutral" and troopInfo.faction == 2 then
            count = count + troopInfo.troopCount
        elseif type(factionType) == "number" and troopInfo.faction == factionType then
            count = count + troopInfo.troopCount
        end
    end
    
    return count
end

-- 检查胜利条件（优化版 - 考虑移动中的兵力）
function acJdgfMapDialog:checkVictoryCondition()
    -- 【防护检查】游戏状态检查
    if self.gameState ~= "playing" or self.gameState == "disposed" then
        return
    end
    
    -- 【步骤1】统计据点控制情况
    local playerStrongpoints = 0
    local enemyStrongpoints = 0
    
    for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint then
            if strongpoint.faction == 1 then
                playerStrongpoints = playerStrongpoints + 1
            elseif strongpoint.faction >= 3 then
                enemyStrongpoints = enemyStrongpoints + 1
            end
        end
    end
    
    -- 【步骤2】检查移动中的兵力情况
    local hasMovingPlayerTroops = self:hasMovingTroopsOfFaction("player")
    local hasMovingEnemyTroops = self:hasMovingTroopsOfFaction("enemy")
    
    -- 【步骤3】胜负判定（只有在据点和移动兵力都没有的情况下才判负）
    if enemyStrongpoints == 0 and not hasMovingEnemyTroops then
        -- 敌方既没有据点也没有移动兵力，玩家胜利
        self:onVictory()
    elseif playerStrongpoints == 0 and not hasMovingPlayerTroops then
        -- 玩家既没有据点也没有移动兵力，玩家失败
        self:onDefeat()
    end
    
    -- 【调试信息】输出详细的胜负判定状态（可选）
    -- 这里可以添加调试日志，显示据点数量和移动兵力情况
end

-- 胜利处理
function acJdgfMapDialog:onVictory()
    self.gameState = "victory"
    
    -- 【游戏结束清理】停止所有AI行动和定时器
    self:stopAllGameTimers()
    
    

    -- 显示胜利结果对话框
    self:showResultDialog(1)  -- 1=胜利
end

-- 失败处理
function acJdgfMapDialog:onDefeat()
    self.gameState = "defeat"
    
    -- 【游戏结束清理】停止所有AI行动和定时器
    self:stopAllGameTimers()
    
    -- 显示失败结果对话框
    self:showResultDialog(2)  -- 2=失败
end

-- 显示开场动画
function acJdgfMapDialog:showStartAnimation()
    -- 【关键修复】开场动画开始时停止所有据点计时器
    self:stopAllStrongpointTimers()
    
    -- 创建动画层，最高优先级
    self.animationLayer = CCLayer:create()
    self.animationLayer:setPosition(ccp(0, 0))
    self.animationLayer:setTouchPriority(-(self.layerNum-1)*20-100)  -- 最高优先级，屏蔽所有点击
    self.animationLayer:setTouchEnabled(true)
    self.animationLayer:registerScriptTouchHandler(function() return true end, false, -(self.layerNum-1)*20-100, true)
    self.bgLayer:addChild(self.animationLayer, 1000)  -- 最高层级
    
    -- 创建全屏黑色遮罩
    local maskBg = CCLayerColor:create(ccc4(0, 0, 0, 100))
    maskBg:setContentSize(CCSizeMake(G_SW, G_SH))
    self.animationLayer:addChild(maskBg)
    
    -- 【第一阶段】显示"准备"
    local prepareSprite = G_addSp(self.animationLayer, ccp(G_SW/2, G_SH/2), "ac_jdgf_zb_fl.png", {anchorCcp=ccp(0.5,0.5)})
    local prepareLabel = G_addLb(prepareSprite, ccp(G_getCx(prepareSprite),G_getCy(prepareSprite) + 5), getlocal("serverwarteam_battle_prepare"),  G_getLS(30,28), 
        {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,255,255)})
    
    -- 缩放动画效果
    prepareSprite:setScale(0.5)
    prepareLabel:setScale(0.5)
    local scaleAction1 = CCScaleTo:create(0.3, 1.2)
    local scaleAction2 = CCScaleTo:create(0.2, 1.0)
    local scaleSequence = CCSequence:createWithTwoActions(scaleAction1, scaleAction2)
    prepareSprite:runAction(scaleSequence)
    prepareLabel:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.3, 1.2), CCScaleTo:create(0.2, 1.0)))
    
    -- 1.5秒后切换到"开始"
    local function showStart()
        -- 移除"准备"元素
        prepareSprite:removeFromParentAndCleanup(true)
        -- prepareLabel:removeFromParentAndCleanup(true)
        
        -- 【第二阶段】显示"开始"
        local startSprite = G_addSp(self.animationLayer, ccp(G_SW/2, G_SH/2), "ac_jdgf_ks_fl.png", {anchorCcp=ccp(0.5,0.5)})
        local startLabel = G_addLb(startSprite, ccp(G_getCx(startSprite),G_getCy(startSprite) - 2),getlocal("goStr2"), G_getLS(30,28), 
            {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,255,255)})
        
        -- 缩放动画效果
        startSprite:setScale(0.5)
        startLabel:setScale(0.5)
        local startScaleAction1 = CCScaleTo:create(0.3, 1.2)
        local startScaleAction2 = CCScaleTo:create(0.2, 1.0)
        local startScaleSequence = CCSequence:createWithTwoActions(startScaleAction1, startScaleAction2)
        startSprite:runAction(startScaleSequence)
        startLabel:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.3, 1.2), CCScaleTo:create(0.2, 1.0)))
        
        -- 1.5秒后移除整个动画层
        local function removeAnimation()
            if self.animationLayer then
                self.animationLayer:removeFromParentAndCleanup(true)
                self.animationLayer = nil
                
                -- 动画结束，游戏正式开始
                self.gameState = "playing"
                
                -- 【关键修复】重新启动所有据点计时器，从零开始计时
                self:startAllStrongpointTimers()
                
                -- 【优化】设置AI随机行动延迟，避免同时触发
                self:resetAllAIActionTimers()
            end
        end
        
        local removeAction = CCDelayTime:create(1.5)
        local removeFunc = CCCallFunc:create(removeAnimation)
        local removeSequence = CCSequence:createWithTwoActions(removeAction, removeFunc)
        self.animationLayer:runAction(removeSequence)
    end
    
    local delayAction = CCDelayTime:create(1.5)
    local switchFunc = CCCallFunc:create(showStart)
    local switchSequence = CCSequence:createWithTwoActions(delayAction, switchFunc)
    self.animationLayer:runAction(switchSequence)
    
    -- 动画期间暂停游戏状态
    self.gameState = "preparing"
end

-- 显示游戏结果对话框
function acJdgfMapDialog:showResultDialog(isWin)
    acJdgfVoApi:requestRoundOver(self.mapIndex, isWin == 1 and 1 or 2, function()
        eventDispatcher:dispatchEvent("jdgf.message", {type = "refresh"})
        local params = {
            isWin = isWin,              -- 1=胜利, 2=失败
            mapIndex = self.mapIndex,   -- 当前关卡
            parentDialog = self,        -- 父对话框引用
            reward = {}                 -- 奖励信息（如需要）
        }
        acJdgfVoApi:showResultDialog(self.layerNum,params)
    end)
end

function acJdgfMapDialog:showRestartDialog()
    local params = {
        mapIndex = self.mapIndex,   -- 当前关卡
        parentDialog = self,        -- 父对话框引用
        reward = {}                 -- 奖励信息（如需要）
    }
    acJdgfVoApi:showRestartDialog(self.layerNum,params)
end

-- 进入下一关（由结果对话框调用）
function acJdgfMapDialog:gotoNextLevel(nextMapIndex)
    
    -- 检查关卡是否存在
    local stageList = acJdgfVoApi:getAcCfg("stageList")
    if not stageList or not stageList[nextMapIndex] then
        G_showTipsDialog(getlocal("ac_jdgf_all_levels_complete"))
        return
    end
    
    -- 更新关卡数据
    self.mapIndex = nextMapIndex
    if self.dataTb then
        self.dataTb.mapIndex = nextMapIndex
    end
    
    
    -- 重新开始游戏（使用新的关卡数据）
    self:restartGame()
    self:initGameInfo()
    
    G_showTipsDialog(getlocal("ac_jdgf_enter_level", {nextMapIndex}))
end

-- 停止所有游戏相关定时器
function acJdgfMapDialog:stopAllGameTimers()
    -- 停止调试更新定时器
    if self.debugUpdateTimer then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.debugUpdateTimer)
        self.debugUpdateTimer = nil
    end
    
    -- 停止fire定时器
    if self.fireTimer then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
        self.fireTimer = nil
    end
    
    -- 停止兵力对比条定时器
    self:stopPowerBarTimer()
    
    -- 停止所有据点的AI定时器
    if self.strongpoints then
        for _, strongpoint in pairs(self.strongpoints) do
            if strongpoint and strongpoint.removeMainTimer then
                strongpoint:removeMainTimer()
            end
        end
    end
    
    -- 停止所有正在进行的移动动作
    if self.mapNode then
        self.mapNode:stopAllActions()
    end
    
end


-- 创建移动中的兵力
function acJdgfMapDialog:createMovingTroops(fromIndex, toIndex, troopCount)
    -- 【防护检查】只有在playing状态下才能创建移动兵力
    if self.gameState ~= "playing" then
        return
    end
    
    local fromStrongpoint = self.strongpoints[fromIndex]
    local toStrongpoint = self.strongpoints[toIndex]
    
    if not fromStrongpoint or not toStrongpoint then
        return
    end
    
    local fromNode = fromStrongpoint.uiElements
    local toNode = toStrongpoint.uiElements
    
    if not fromNode or not fromNode.icon or not toNode or not toNode.icon then
        return
    end
    
    -- 【修复】记录兵力派出时的原始势力，防止移动过程中出发据点被占领导致的兵力"叛变"
    local originalFaction = fromStrongpoint.faction
    
    -- 【新增】生成兵力ID并记录移动兵力信息（用于胜负判定）
    local troopId = self.nextTroopId
    self.nextTroopId = self.nextTroopId + 1
    self.movingTroopsTracker[troopId] = {
        faction = originalFaction,
        troopCount = troopCount,
        fromIndex = fromIndex,
        toIndex = toIndex
    }
    
    -- 获取据点在mapNode中的位置（据点中心）
    local fromPos = ccp(fromNode.icon:getPosition())  -- mapNode坐标系中的位置
    local toPos = ccp(toNode.icon:getPosition())      -- mapNode坐标系中的位置
    
    -- 计算移动时间：距离 ÷ 移动速度  
    local spd = acJdgfVoApi:getAcCfg("spd") or 150  -- 像素/秒
    local distance = ccpDistance(fromPos, toPos)
    local moveTime = distance / spd
    -- local strColorArr = {[1] = ccc3(234, 55, 55), [2] = ccc3(128, 128, 128), [3] = ccc3(128, 0, 128), [4] = ccc3(0, 0, 255), [5] = ccc3(0, 255, 0), [6] = ccc3(255, 165, 0), [7] = ccc3(128, 128, 128), [8] = ccc3(255, 192, 203)}
    local strColorArr = acJdgfCfg.strColorArr
    
    -- 创建移动兵力图标 - 添加到mapNode上保持坐标系一致
    local troopIcon = G_addSp(self.mapNode, fromPos, "ac_jdgf_troops_fl.png", {scale = 2,anchorCcp=ccp(0.5,0.5), childNum=10})
    troopIcon:setColor(strColorArr[originalFaction])
    -- troopIcon:setScale(0.6)  -- 兵力图标小一点
    local troopLabel = G_addLb(troopIcon, ccp(G_getCx(troopIcon), G_getCy(troopIcon)), tostring(troopCount), 12, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,255,255)})
    
    -- 【修复】设置颜色基于原始势力，而非当前据点势力
    -- if originalFaction == 1 then
    --     troopIcon:setColor(ccc3(0,255,0))  -- 我方绿色
    -- else
    --     troopIcon:setColor(ccc3(255,0,0))  -- 敌方红色
    -- end
    
    -- 创建移动动作
    local moveAction = CCMoveTo:create(moveTime, toPos)
    
    -- 移动完成后的回调
    local function onMoveComplete()
        -- 【防护检查】游戏已结束，直接清理图标和跟踪记录
        if self.gameState == "disposed" or self.gameState == "victory" or self.gameState == "defeat" then
            self.movingTroopsTracker[troopId] = nil  -- 清理跟踪记录
            troopIcon:removeFromParentAndCleanup(true)
            return
        end
        
        -- 【修复】执行战斗时使用原始势力，并传递troopId用于清理跟踪记录
        self:executeBattle(fromIndex, toIndex, troopCount, originalFaction, troopId)
        
        -- 清理兵力图标
        troopIcon:removeFromParentAndCleanup(true)
    end
    
    local completeAction = CCCallFunc:create(onMoveComplete)
    local sequence = CCSequence:createWithTwoActions(moveAction, completeAction)
    
    -- 开始移动
    troopIcon:runAction(sequence)
    
end

-- 移动兵力现在使用CCMoveTo动作，不需要手动更新位置

-- 执行战斗
function acJdgfMapDialog:executeBattle(fromIndex, toIndex, troopCount, originalFaction, troopId)
    -- 【防护检查】只有在playing状态下才能执行战斗
    if self.gameState ~= "playing" then
        -- 【修复】即使不执行战斗，也要清理移动兵力跟踪记录
        if troopId and self.movingTroopsTracker[troopId] then
            self.movingTroopsTracker[troopId] = nil
        end
        return
    end
    
    -- 【新增】清理移动兵力跟踪记录（战斗开始时清理，无论结果如何）
    if troopId and self.movingTroopsTracker[troopId] then
        self.movingTroopsTracker[troopId] = nil
    end
    
    local toStrongpoint = self.strongpoints[toIndex]
    local fromStrongpoint = self.strongpoints[fromIndex]
    
    if not toStrongpoint or not fromStrongpoint then
        return
    end
    
    -- 【修复】使用原始势力而非当前出发据点势力（处理兵力派出后据点被占领的情况）
    local attackingFaction = originalFaction or fromStrongpoint.faction
    
    
    -- 记录战斗前的状态
    local beforeAttackTroops = toStrongpoint.currentTroops
    local beforeFaction = toStrongpoint.faction
    
    -- 【修复】使用兵力的原始势力进行战斗，而非当前出发据点的势力
    local battleResult = toStrongpoint:defendAgainst(troopCount, attackingFaction)
    
    -- 显示战斗结果（针对调试目标）
    if toStrongpoint.id == 31 or attackingFaction == 3 then
        local resultStr = ""
        if battleResult.isOccupied then
            resultStr = "🏴 占领! " .. beforeFaction .. "→" .. toStrongpoint.faction
        elseif battleResult.isVictory then
            resultStr = "⚔️ 获胜!"
        else
            resultStr = "🛡️ 防守成功!"
        end
    end
    
    -- 【修复】只有据点被占领（势力变化）才算状态变化，才需要通知相邻AI执行1秒后判定
    if battleResult.isOccupied then
        self:refreshAllAINeighborStates()
        -- UI已经在updateFaction中更新过了，这里不需要重复调用
        if toStrongpoint.uiElements.icon and toStrongpoint.faction == 1 then
            local x,y = toStrongpoint.uiElements.icon:getPosition()
            G_addOneEff(self.mapNode,ccp(x,y), 10,"ac_jdgf_zl_eff",{isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),childNum=10})
        end

    end
    -- 【移除错误逻辑】兵力变化不等于状态变化，AI按正常预设路线逻辑执行
    
    -- 检查胜败条件
    self:checkVictoryCondition()
    
    -- 更新AI系统（据点势力可能发生变化）
    self:updateAIOnBattle(fromIndex, toIndex, troopCount)
end

-- 初始化道具按钮（只在初始化和重启时调用）
function acJdgfMapDialog:initPropButtons()
    -- 读取道具启用延迟时间
    self.propEnableDelay = acJdgfVoApi:getAcCfg("pt") or 3
    
    -- 清理旧的道具面板
    if self.bottomSp then
        self.bottomSp:removeFromParentAndCleanup(true)
        self.bottomSp = nil
    end
    
    -- 创建底部道具面板
    self.bottomSp = G_addSp(self.bgLayer, ccp(G_SW/2,0), "ac_jdgf_bottom_fl.png", {anchorCcp=ccp(0.5,0)})
    self.bottomLb = G_addWrapLb(self.bottomSp, ccp(300,G_getCy(self.bottomSp)), getlocal("ac_jdgf_prop_usage_tips"),G_getLS(22,20),330, {lbType = "right", anchorCcp=ccp(1,0.5), fColor=ccc3(255,255,255)})
    -- 初始隐藏道具面板，但bottomLb将在启用时显示
    -- self.bottomSp:setVisible(false)
    -- 【一次性创建】创建所有道具UI元素，后续只更新数据不重建
    self:createPropUI()
    
    -- 启动道具启用定时器
    self:startPropEnableTimer()
end

-- ================================= 道具UI系统（极致性能优化版）=================================
-- 【架构设计】:
-- 1. 初始化时：一次性创建所有UI元素（item、itemLb、addIcon、maskSprite、limitLabel）
-- 2. 刷新时：只更新 itemLb 文字内容 + 控制状态UI显示/隐藏
-- 3. 零重建：任何时候都不会移除和重新创建UI元素
-- 【性能优势】: 避免频繁的UI创建/销毁，只有最小的渲染更新开销
-- ===========================================================================================

-- 创建道具UI元素（只在初始化时调用一次）
function acJdgfMapDialog:createPropUI()
    -- 【修复】先移除旧的UI元素，再清理引用
    -- self:clearPropUI()
    
    local propList = acJdgfVoApi:getPropList()
    for k, v in pairs(propList) do
        local x = 322 + (k-1) * 104
        
        -- 【极致性能】一次性创建所有UI元素，后续只更新数据不重建
        local item,scale,itemLb = G_addItem(self.bottomSp, self.layerNum, ccp(x,60), 90, v.rd, {isShowNum = true, anchorCcp=ccp(0,0.5)})
        
        -- 创建+号按钮（默认隐藏，用于未拥有状态）
        local addIcon = G_addSp(item, getCenterPoint(item), "ac_jdgf_prop_add.png", {anchorCcp=ccp(0.5,0.5)})
        addIcon:setVisible(false)
        
        -- 创建黑色遮罩（默认隐藏，用于使用上限状态）
        local itemSize = item:getContentSize()
        local maskSprite = G_addScale9Sp(item, getCenterPoint(item), "BlackBg.png", 
            CCRect(4, 4, 2, 2), CCSizeMake(itemSize.width, itemSize.height), 
            {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180})
        maskSprite:setVisible(false)
        
        -- 保存所有UI引用（一次创建，终身使用）
        self.propItems[k] = {
            item = item,
            propType = v.rd.key,
            itemLb = itemLb,
            addIcon = addIcon,
            maskSprite = maskSprite,
            data = v,
        }
        
        -- 初始状态设置
        self:updatePropUIState(k, v.rd)
    end
    
    -- 【新增】初始化完成后，刷新所有道具状态以确保使用上限提示正确显示
    self:refreshAllPropDisplay()
end

-- 刷新所有道具显示（高性能版本 - 支持独立使用上限）
function acJdgfMapDialog:refreshAllPropDisplay()
    local propList = acJdgfVoApi:getPropList()
    local usageLimitCount = 0  -- 统计达到使用上限的道具数量
    local totalProps = 0       -- 总道具数量
    
    for k, propData in pairs(propList) do
        totalProps = totalProps + 1
        local propItem = self.propItems[k]
        if propItem and propItem.itemLb then
            -- 【高性能】只更新数量文字
            propItem.itemLb:setString(tostring(propData.rd.num))
            
            -- 【高性能】只更新状态UI的显示/隐藏
            self:updatePropUIState(k, propData.rd)
            
            -- 更新数据引用
            propItem.data = propData
            
            -- 统计达到使用上限的道具数量
            if propData.rd.usageStatus == "usage_limit" then
                usageLimitCount = usageLimitCount + 1
            end
        end
    end

    -- 【修改】只有当所有道具都达到使用上限时，才显示上限提示
    -- if self.bottomLb then
    --     if usageLimitCount == totalProps and totalProps > 0 then
    --         -- 所有道具都达到使用上限时显示上限提示
    --         self.bottomLb:setString(getlocal("ac_jdgf_prop_usage_limit"))
    --     else
    --         -- 还有道具可以使用时显示拖动提示
    --         self.bottomLb:setString(getlocal("ac_jdgf_prop_usage_tips"))
    --     end
    --     -- 总是显示，不再隐藏
    --     -- self.bottomLb:setVisible(true)
    -- end
end

-- 清理道具UI元素
function acJdgfMapDialog:clearPropUI()
    if self.propItems then
        for k, propItem in pairs(self.propItems) do
            if propItem.item then
                propItem.item:removeFromParentAndCleanup(true)
            end
            -- 注意：addIcon、maskSprite 都是item的子节点，会被一起清理
        end
    end
    self.propItems = {}
    
    -- 清理底部道具面板（包括 bottomLb）
    if self.bottomSp then
        self.bottomSp:removeFromParentAndCleanup(true)
        self.bottomSp = nil
    end
    -- bottomLb 作为 bottomSp 的子元素会被自动清理，但仍需清空引用
    self.bottomLb = nil
end

-- 更新道具UI状态（简化版 - 使用统一的底部提示）
function acJdgfMapDialog:updatePropUIState(propIndex, propData)
    local propItem = self.propItems[propIndex]
    if not propItem or not propItem.item then
        return
    end
    
    -- 【高性能】只控制显示/隐藏，不移除重新创建
    -- 先隐藏所有状态UI
    if propItem.addIcon then
        propItem.addIcon:setVisible(false)
    end
    if propItem.maskSprite then
        propItem.maskSprite:setVisible(false)
    end
    
    -- 根据状态显示对应的UI效果
    if propData.usageStatus == "not_owned" then
        -- 未拥有道具：显示+号按钮
        if propItem.addIcon then
            propItem.addIcon:setVisible(true)
        end
        
    elseif propData.usageStatus == "usage_limit" then
        -- 达到使用上限：显示黑色遮罩（不显示文字，使用统一的底部提示）
        if propItem.maskSprite then
            propItem.maskSprite:setVisible(true)
        end
    end
    -- normal状态：所有状态UI都隐藏，只显示正常的道具图标
end

-- 启动道具启用定时器
function acJdgfMapDialog:startPropEnableTimer()
    if self.propEnabled then
        return
    end
    
    local function enablePropsDelayed()
        self.propEnabled = true
        if self.bottomSp then
            self.bottomSp:setVisible(true)
        end
    end
    
    -- local delayAction = CCDelayTime:create(self.propEnableDelay)
    -- local enableAction = CCCallFunc:create(enablePropsDelayed)
    -- local sequence = CCSequence:createWithTwoActions(delayAction, enableAction)
    -- self.bgLayer:runAction(sequence)

    --取消计时器 直接可以用 
    enablePropsDelayed()
end


-- 执行道具效果
function acJdgfMapDialog:executePropEffect(propType, strongpointIndex)
    local strongpoint = self.strongpoints[strongpointIndex]
    if not strongpoint then
        return false
    end
    
    local propCfg = acJdgfVoApi:getAcCfg("propList")[propType]
    if not propCfg then
        return false
    end
    
    -- 发送道具使用请求到服务器（先请求，后执行效果）
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data and sData.data.jdgf then
                G_showTipsDialog(getlocal("ac_jdgf_use_porp_tips"))
                -- 服务器确认成功，执行道具效果
                if propCfg.al then
                    -- 增加兵力上限
                    strongpoint.maxTroops = strongpoint.maxTroops + propCfg.al
                    -- 【修复】重新计算征兵速度
                    strongpoint:updateRecruitAbility()
                    -- G_showTipsDialog(getlocal("ac_jdgf_troops_limit_up", {propCfg.al}))
                    -- G_showTipsDialog(getlocal("ac_an2_use_porp_tips"))
                elseif propCfg.as then
                    -- 增加当前兵力
                    strongpoint.currentTroops = strongpoint.currentTroops + propCfg.as
                    -- G_showTipsDialog(getlocal("ac_jdgf_troops_up", {propCfg.as}))
                elseif propCfg.ds then
                    -- 减少当前兵力（模拟攻击战斗逻辑）
                    local attackPower = propCfg.ds
                    local defensePower = strongpoint.currentTroops
                    
                    -- 【修复】总是显示道具的实际减少数值
                    -- G_showTipsDialog(getlocal("ac_jdgf_enemy_troops_down", {attackPower}))
                    
                    -- 【新增】模拟战斗逻辑：如果攻击力 > 防守力，占领据点
                    if attackPower > defensePower then
                        -- 占领据点：剩余兵力 = 攻击力 - 防守力
                        local remainingTroops = attackPower - defensePower
                        strongpoint:receiveTroops(remainingTroops, 1)  -- 1=玩家势力
                        -- G_showTipsDialog(getlocal("ac_jdgf_strongpoint_occupied"))
                        
                        -- 【重要】占领后检查胜负条件（与正常战斗逻辑一致）
                        self:checkVictoryCondition()
                    else
                        -- 未占领：只减少兵力
                        strongpoint.currentTroops = strongpoint.currentTroops - attackPower
                    end
                end
                
                -- 更新据点UI显示
                strongpoint:updateUI()
                
                -- 更新活动数据
                acJdgfVoApi:updateData(sData.data.jdgf)
                
                -- 更新道具UI显示
                self:updatePropDisplay(propType)
                
            end
        else
            -- 服务器返回错误，显示失败提示
            G_showTipsDialog(getlocal("ac_jdgf_prop_use_failed"))
        end
    end
    
    socketHelper:jdgf_useitem(self.mapIndex, propType, callback)
    
    return true
end

-- 更新道具显示（独立使用上限版本 - 始终刷新所有道具以确保一致性）
function acJdgfMapDialog:updatePropDisplay(propType)
    if not self.propItems then
        return
    end
    
    -- 【重要】虽然现在每个道具都有独立的使用上限，但为了确保UI一致性和简化逻辑
    -- 任何道具使用后都刷新所有道具的显示状态
    self:refreshAllPropDisplay()
    
end

-- 更新单个道具显示（保留方法用于特殊情况）
function acJdgfMapDialog:updateSinglePropDisplay(propIndex)
    local propItem = self.propItems[propIndex]
    if not propItem or not propItem.itemLb then
        return
    end
    
    -- 获取最新的道具数据
    local propList = acJdgfVoApi:getPropList()
    local propData = propList[propIndex]
    if not propData then
        return
    end
    
    -- 【极致性能】只更新文字内容，无任何UI重建
    propItem.itemLb:setString(tostring(propData.rd.num))
    
    -- 【极致性能】只控制状态UI的显示/隐藏
    self:updatePropUIState(propIndex, propData.rd)
    
    -- 更新数据引用
    propItem.data = propData
end

-- 显示道具购买弹窗
function acJdgfMapDialog:showPropPurchaseDialog(propType)
    local propCfg = acJdgfVoApi:getAcCfg("propList")[propType]
    if not propCfg then
        return
    end
    
    local onePrice = propCfg.cost
    local canNum = math.floor(playerVoApi:getGems() / onePrice)
    canNum = canNum > 99 and 99 or canNum
    
    if canNum == 0 then 
        local function gotoPayHandler()
            G_goToDialog("gb", self.layerNum + 1, true)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500,400), 
            CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoPayHandler,
            getlocal("dialog_title_prompt"), getlocal("alliance_createAllianceNoGem"), 
            nil, self.layerNum+1, nil, nil, nil, getlocal("confirm"), getlocal("cancel"))
        return 
    end
    
    local function confirmFunc(selectNum)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jdgf then
                acJdgfVoApi:updateData(sData.data.jdgf)
                FormatItem2(sData.data.reward, true, true)
                playerVoApi:setGems(playerVoApi:getGems() - selectNum * onePrice)
                self:updatePropDisplay(propType)
            end
        end
        socketHelper:jdgf_buyitem(propType, selectNum, callback)
    end
    
    local params = {
        layerNum = self.layerNum + 1,
        titleStr = getlocal("activity_xpzp_tab2_new_price2"),
        width = 540,
        height = 500,
        jpgBg = true,
        dataTb = {
            selectCallBack = confirmFunc,
            item = FormatItem(propCfg.p)[1],
            btn = {pic = "newUI_btn5.png", str = getlocal("buy")},
            selectMax = canNum,
            selectMin = canNum > 0 and 1 or 0,
            costItem = FormatItem({u={{gem=onePrice,index=1}}})[1]
        },
    }
    params.dataTb.costItem.scale=0.4
    G_showSelectNumNewSD(params)
end

-- 初始化游戏信息显示
function acJdgfMapDialog:initGameInfo()
    if self.gkFloor then
        self.gkFloor:removeFromParentAndCleanup(true)
        self.gkFloor = nil
    end
    local gkFloor = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH), "ac_jdgf_gk_nfl.png", {anchorCcp=ccp(0.5,1)})
    local gkTitle = getlocal("xxl_fight_title",{self.mapIndex})
    local gkLb = G_addLb(gkFloor, ccp(G_SW / 2,117), gkTitle, G_getLS(28,26), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,255,255)})
    local ndTitle 
    if acJdgfMapItem.AI_DIFFICULTY_DEFAULT == acJdgfMapItem.DIFFICULTY_EASY then
        ndTitle = getlocal("ac_zjdz_lab5",{getlocal("heroTrial_difficulty_1")})
    else
        ndTitle = getlocal("ac_zjdz_lab5",{getlocal("heroTrial_difficulty_3")})
    end
    local ndLb = G_addLb(gkFloor, ccp(G_getPx(gkLb) + G_getW(gkLb) / 2 + 5, G_getPy(gkLb)), ndTitle, G_getLS(22,20), {anchorCcp=ccp(0,0.5), fColor=ccc3(102,220,107)})
    self.gkFloor = gkFloor
end

-- ================================= 兵力对比条系统 =================================

-- 初始化兵力对比条
function acJdgfMapDialog:initPowerBar()
    -- 读取更新间隔
    local stageData = acJdgfVoApi:getCurrentStageData(self.mapIndex)
    self.powerBarUpdateInterval = (stageData and stageData.act) or 3
    
    -- 清理旧的对比条
    self:clearPowerBar()
    
    -- 创建对比条容器（顶部居中）
    self.powerBar = CCNode:create()
    self.powerBar:setPosition(ccp(G_SW / 2, G_SH - 110))  -- 顶部居中，留出一定间距
    self.bgLayer:addChild(self.powerBar,1)
    
    -- 创建底图
    self.powerBarBg = G_addSp(self.powerBar, ccp(0, 0), "ac_jdgf_jd_pro_fl.png", {anchorCcp = ccp(0.5, 0.5)})
    
    -- 启动更新定时器
    self:startPowerBarTimer()
    
    -- 立即更新一次
    self:updatePowerBar()
end

-- 更新兵力对比条
function acJdgfMapDialog:updatePowerBar()
    if not self.powerBar or not self.strongpoints then
        return
    end
    
    -- 【调试】添加更新日志
    -- print("🎯 兵力对比条更新开始")
    
    -- 【步骤1】统计各势力兵力
    local factionTroops = {}
    local totalTroops = 0
    
    for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint then
            local faction = strongpoint.faction
            local troops = strongpoint.currentTroops
            
            if not factionTroops[faction] then
                factionTroops[faction] = 0
            end
            factionTroops[faction] = factionTroops[faction] + troops
            totalTroops = totalTroops + troops
        end
    end
    
    -- 【步骤2】清理零兵力势力的颜色条（移除逻辑）
    for factionId, colorSprite in pairs(self.powerBarColors) do
        if not factionTroops[factionId] or factionTroops[factionId] == 0 then
            -- 势力兵力为0，移除颜色条
            colorSprite:removeFromParentAndCleanup(true)
            self.powerBarColors[factionId] = nil
        end
    end
    
    -- 【步骤3】如果总兵力为0，直接返回
    if totalTroops == 0 then
        return
    end
    
    -- 【调试】输出势力统计
    -- for factionId, troops in pairs(factionTroops) do
    --     print("势力" .. factionId .. ": " .. troops .. "兵力 (" .. math.floor(troops/totalTroops*100) .. "%)")
    -- end
    
    -- 【步骤4】创建/更新颜色条
    local currentX = -186  -- 从左边开始（372/2 = 186）
    
    -- 排序：我方(势力1)固定在左边，其他按势力ID排序
    local sortedFactions = {}
    for factionId, troops in pairs(factionTroops) do
        if troops > 0 then
            table.insert(sortedFactions, factionId)
        end
    end
    
    table.sort(sortedFactions, function(a, b)
        if a == 1 then return true end  -- 势力1(我方)总是在最前面
        if b == 1 then return false end
        return a < b  -- 其他势力按ID排序
    end)
    
    -- 【步骤5】创建或更新每个势力的颜色条
    for _, factionId in ipairs(sortedFactions) do
        local troops = factionTroops[factionId]
        local ratio = troops / totalTroops
        local barWidth = 372 * ratio  -- 每个颜色条应占据的实际宽度
        
        -- 获取或创建颜色条
        local colorSprite = self.powerBarColors[factionId]
        if not colorSprite then
            -- 创建新的颜色条
            local colorImageName = "ac_jdgf_jd_color" .. factionId .. ".png"
            colorSprite = G_addSp(self.powerBar, ccp(currentX, 0), colorImageName, {anchorCcp = ccp(0, 0.5)})
            self.powerBarColors[factionId] = colorSprite
        end
        
        -- 【重新设计】根据颜色条图片的原始尺寸计算缩放比例
        local originalWidth = colorSprite:getContentSize().width
        local scaleX = barWidth / originalWidth  -- 计算需要的缩放比例
        
        -- 设置颜色条的位置和缩放
        colorSprite:setPosition(ccp(currentX, 0))
        colorSprite:setScaleX(scaleX)
        
        -- 【调试】输出颜色条信息
        -- print("势力" .. factionId .. ": 位置=" .. currentX .. ", 占比=" .. math.floor(ratio*100) .. "%, 宽度=" .. math.floor(barWidth) .. "px, 缩放=" .. string.format("%.2f", scaleX))
        
        -- 更新下一个颜色条的起始位置（基于实际应占宽度）
        currentX = currentX + barWidth
    end
end

-- 启动兵力对比条更新定时器
function acJdgfMapDialog:startPowerBarTimer()
    if self.powerBarTimer then
        return
    end
    
    local function updateHandler()
        -- 【防护检查】游戏已结束，停止更新
        if self.gameState == "disposed" then
            return
        end
        
        self:updatePowerBar()
    end
    
    self.powerBarTimer = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(
        updateHandler, self.powerBarUpdateInterval, false)
end

-- 停止兵力对比条定时器
function acJdgfMapDialog:stopPowerBarTimer()
    if self.powerBarTimer then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.powerBarTimer)
        self.powerBarTimer = nil
    end
end

-- 清理兵力对比条
function acJdgfMapDialog:clearPowerBar()
    -- 停止定时器
    self:stopPowerBarTimer()
    
    -- 清理颜色条
    for factionId, colorSprite in pairs(self.powerBarColors) do
        if colorSprite then
            colorSprite:removeFromParentAndCleanup(true)
        end
    end
    self.powerBarColors = {}
    
    -- 清理容器
    if self.powerBar then
        self.powerBar:removeFromParentAndCleanup(true)
        self.powerBar = nil
    end
    self.powerBarBg = nil
end

-- 检查预设行动状态（是否需要切换到随机行动）
function acJdgfMapDialog:checkPresetActionStatus(factionId)
    local aiData = self.aiFactions[factionId]
    if not aiData or aiData.actionMode ~= "preset" then
        return
    end
    
    -- 检查条件1：预设路线是否完成
    if aiData.routeCompleted then
        aiData.actionMode = "random"
        return
    end
    
    -- 检查条件2：路线上的据点是否被敌方占领
    for i = aiData.routeIndex, #aiData.presetRoute do
        local routeStrongpointId = aiData.presetRoute[i]
        local routeIndex = self:findStrongpointIndexById(routeStrongpointId)
        if routeIndex then
            local routeStrongpoint = self.strongpoints[routeIndex]
            if routeStrongpoint.faction ~= 2 and routeStrongpoint.faction ~= factionId then
                -- 路线上的据点被其他势力占领
                aiData.actionMode = "random"
                return
            end
        end
    end
    
    -- 检查条件3：己方任一据点被敌方占领（这个通过相邻状态变化检测）
    -- 已通过neighborChangeTimer机制处理
end


-- 战斗后更新AI系统（简化版）
function acJdgfMapDialog:updateAIOnBattle(fromIndex, toIndex, troopCount)
    -- 检查是否有AI势力的预设路线被打断
    for factionId, aiData in pairs(self.aiFactions) do
        if aiData.actionMode == "preset" then
            self:checkPresetActionStatus(factionId)
        end
    end
end

-- 刷新所有AI据点的相邻状态（据点被占领后调用）
function acJdgfMapDialog:refreshAllAINeighborStates()
    for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint and strongpoint.faction >= 3 then  -- AI据点
            strongpoint.lastNeighborState = strongpoint:getNeighborStatesSnapshot()
        end
    end
end

-- 【新增】通知指定据点的相邻AI据点立即重新评估攻击条件
function acJdgfMapDialog:notifyAdjacentAIStrongpoints(targetIndex)
    local targetStrongpoint = self.strongpoints[targetIndex]
    if not targetStrongpoint then
        return
    end
    
    -- 找到目标据点的所有相邻据点
    for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint and strongpoint.faction >= 3 then  -- AI据点
            -- 检查是否与目标据点相邻
            for _, connectedId in pairs(strongpoint.connections) do
                if connectedId == targetStrongpoint.id then
                    -- 该AI据点与目标相邻，在下一轮正常循环中重新评估
                    if strongpoint.faction == 3 then
                        if targetStrongpoint.currentTroops == 0 then
                        else
                        end
                    end
                    
                    -- 强制更新邻居状态快照，让AI在下次正常循环中检测到变化
                    strongpoint.lastNeighborState = {}  -- 清空旧状态，下次循环会检测到变化
                    break
                end
            end
        end
    end
end

-- 根据ID查找据点索引
function acJdgfMapDialog:findStrongpointIndexById(strongpointId)
    for index, strongpoint in pairs(self.strongpoints) do
        if strongpoint.id == strongpointId then
            return index
        end
    end
    return nil
end

-- ================================= 数据访问接口 =================================

-- 获取当前关卡数据
function acJdgfMapDialog:getCurrentStageData()
    local stageList = acJdgfVoApi:getAcCfg("stageList")
    if not stageList then
        return nil
    end
    
    for _, stage in pairs(stageList) do
        if stage.id == self.mapIndex then
            return stage
        end
    end
    
    return nil
end

-- 获取据点位置
function acJdgfMapDialog:getStrongpointPosition(strongpointId)
    local posArr = acJdgfVoApi:getMapPosCfg(self.mapIndex)
    
    if not posArr or not posArr[strongpointId] then
        -- 返回一个默认位置，避免创建失败
        return ccp(300 + (strongpointId % 10) * 50, 300 + math.floor(strongpointId / 10) * 50)
    end
    
    return ccp(posArr[strongpointId].x, posArr[strongpointId].y)
end

-- 初始化AI系统
function acJdgfMapDialog:initAISystem(stageData)
    self.aiActionInterval = stageData.act or 3  -- 从配置读取行动间隔
    self.aiFactions = {}
    
    -- 识别AI势力并初始化
    local factions = {}
    for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint.faction >= 3 then  -- 敌方势力
            factions[strongpoint.faction] = true
        end
    end
    
    -- 为每个AI势力创建数据结构
    for factionId, _ in pairs(factions) do
        local presetRoute = stageData.mm and stageData.mm[factionId] or {}  -- 预设路线
        
        -- 【修复】如果没有预设路线，直接设置为随机行动模式
        local initialActionMode = "preset"
        if not presetRoute or #presetRoute == 0 then
            initialActionMode = "random"
        end
        
        self.aiFactions[factionId] = {
            id = factionId,
            actionMode = initialActionMode,  -- 根据是否有预设路线决定初始模式
            presetRoute = presetRoute,       -- 预设路线
            routeIndex = 1,                  -- 当前预设路线进度
            routeCompleted = (#presetRoute == 0), -- 如果没有路线，标记为已完成
            difficulty = acJdgfVoApi:checkLevelType()  -- 难度等级（使用抽象配置）
            -- 【清理】移除冗余的config，所有AI配置都使用据点级别的 strongpoint.aiConfig
        }
        -- 只为势力3（调试目标）打印路线信息
        if factionId == 3 then
        end
    end
    
    -- 更新调试UI（如果已初始化）
    if self.debugLabels then
        self:updateDebugInfo()
    end
end

-- 初始化调试UI
function acJdgfMapDialog:initDebugUI()
    self.debugLabels = {}
    
    -- 【调试UI字体大小配置】- 只需修改base值就能调整所有文字大小
    -- 调整说明：
    --   base = 14  → 小字体模式
    --   base = 18  → 标准字体模式 (当前)  
    --   base = 22  → 大字体模式
    --   base = 26  → 超大字体模式
    self.debugFontSize = {
        base = 18,  -- 基础字体大小，其他字体基于此计算
    }
    -- 计算各种文字的字体大小
    self.debugFontSize.title = self.debugFontSize.base + 6     -- 标题 (24)
    self.debugFontSize.normal = self.debugFontSize.base        -- 普通文字 (18)  
    self.debugFontSize.small = self.debugFontSize.base + 6     -- 小文字 (24)
    self.debugFontSize.route = self.debugFontSize.base + 6     -- 路线文字 (24)
    
    -- 计算面板尺寸和间距（基于字体大小）
    local panelWidth = 650 + self.debugFontSize.base * 8      -- 动态宽度
    local panelHeight = 110 + self.debugFontSize.base * 1.5   -- 动态高度（增加高度以容纳难度标签）
    self.debugLineHeight = self.debugFontSize.base + 6        -- 行间距
    
    -- 创建调试信息背景面板
    self.debugPanel = G_addScale9Sp(self.bgLayer, ccp(G_SW / 2, G_SH - 20), "BlackAlphaBg.png", 
        CCRect(10,10,1,1), CCSizeMake(panelWidth, panelHeight), {anchorCcp=ccp(0.5,1), childNum=5})
    self.debugPanel:setOpacity(120)
    
    -- 标题标签和全局难度信息
    local titleText = getlocal("ac_jdgf_debug_title")
    local titleLabel = G_addLb(self.debugPanel, ccp(panelWidth/2, panelHeight - 25), titleText, self.debugFontSize.title, 
        {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 255, 0)})
    
    -- 全局难度标签（放在第二行）
    local globalDifficultyLabel = G_addLb(self.debugPanel, ccp(panelWidth/2, panelHeight - 49), "", self.debugFontSize.normal, 
        {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 255, 255)})
    self.debugLabels.globalDifficulty = globalDifficultyLabel
    
    -- 初始化时创建占位标签，等AI系统初始化后再更新内容
    local placeholderLabel = G_addLb(self.debugPanel, ccp(panelWidth/2, panelHeight - 70), getlocal("ac_jdgf_debug_waiting"), self.debugFontSize.normal, 
        {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 255, 255)})
    self.debugLabels.placeholder = placeholderLabel
    
    -- 启动调试信息更新定时器
    local function debugUpdateHandler()
        if self.aiFactions then
            self:updateDebugInfo()
        end
    end
    
    self.debugUpdateTimer = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(
        debugUpdateHandler, 1.0, false)
end

-- 更新调试信息显示
function acJdgfMapDialog:updateDebugInfo()
    -- 【防护检查】游戏已结束，停止更新
    if self.gameState == "disposed" then
        return
    end
    
    if not self.debugLabels or not self.aiFactions then
        return
    end
    
    -- 移除占位标签
    if self.debugLabels.placeholder then
        self.debugLabels.placeholder:removeFromParentAndCleanup(true)
        self.debugLabels.placeholder = nil
    end
    
    -- 清理旧的标签（保留全局难度标签）
    for key, label in pairs(self.debugLabels) do
        if key ~= "placeholder" and key ~= "globalDifficulty" and label then
            label:removeFromParentAndCleanup(true)
        end
    end
    -- 清理除了全局难度标签外的其他标签引用
    local globalDifficultyLabel = self.debugLabels.globalDifficulty
    self.debugLabels = {}
    self.debugLabels.globalDifficulty = globalDifficultyLabel
    
    -- 获取调试面板
    local debugPanel = self.debugPanel
    if not debugPanel then
        return
    end
    
    -- 【新增】更新全局难度标签
    if globalDifficultyLabel then
        local globalDifficultyText = ""
        local globalDifficultyColor = ccc3(255, 255, 255)
        
        if acJdgfMapItem.AI_DIFFICULTY_DEFAULT == acJdgfMapItem.DIFFICULTY_EASY then
            globalDifficultyText = getlocal("ac_jdgf_difficulty_easy")
            globalDifficultyColor = ccc3(0, 255, 0)   -- 绿色
        elseif acJdgfMapItem.AI_DIFFICULTY_DEFAULT == acJdgfMapItem.DIFFICULTY_HARD then
            globalDifficultyText = getlocal("ac_jdgf_difficulty_hard")
            globalDifficultyColor = ccc3(255, 100, 100)  -- 红色
        else
            globalDifficultyText = getlocal("ac_jdgf_difficulty_unknown")
            globalDifficultyColor = ccc3(128, 128, 128)  -- 灰色
        end
        
        globalDifficultyLabel:setString(globalDifficultyText)
        globalDifficultyLabel:setColor(globalDifficultyColor)
    end
    
    -- 为每个AI势力创建调试信息
    local yStart = self.debugFontSize.base * 3.5           -- 动态起始Y位置（恢复原来的3.5）
    local lineIndex = 0
    
    for factionId, aiData in pairs(self.aiFactions) do
        local yPos = yStart - lineIndex * self.debugLineHeight
        
        -- 势力名称和行动模式
        local factionName = getlocal("ac_jdgf_faction") .. factionId
        local modeText = aiData.actionMode == "preset" and getlocal("ac_jdgf_mode_preset") or getlocal("ac_jdgf_mode_random")
        local modeColor = aiData.actionMode == "preset" and ccc3(0, 255, 0) or ccc3(255, 255, 0)
        
        -- 创建势力信息标签
        local factionLabel = G_addLb(debugPanel, ccp(80, yPos), factionName .. ":", self.debugFontSize.small, 
            {anchorCcp=ccp(0,0.5), fColor=ccc3(255, 255, 255)})
        
        local modeLabel = G_addLb(debugPanel, ccp(140, yPos), modeText, self.debugFontSize.small, 
            {anchorCcp=ccp(0,0.5), fColor=modeColor})
        
        -- 创建路线显示（支持多色彩）
        self:createRouteDisplay(debugPanel, ccp(200, yPos), aiData, factionId)
        
        -- 保存标签引用
        self.debugLabels[factionId .. "_faction"] = factionLabel
        self.debugLabels[factionId .. "_mode"] = modeLabel
        
        lineIndex = lineIndex + 1
    end
end

-- 创建路线显示（支持多色彩）
function acJdgfMapDialog:createRouteDisplay(parent, startPos, aiData, factionId)
    -- 【修复】优先检查是否没有预设路线（初始就是随机模式）
    if not aiData.presetRoute or #aiData.presetRoute == 0 then
        local displayText, displayColor
        if aiData.routeCompleted then
            -- 初始就没有路线，直接随机模式
            displayText = getlocal("ac_jdgf_no_preset_route")
            displayColor = ccc3(128, 128, 255)  -- 蓝色表示初始随机
        else
            -- 其他情况（理论上不应该出现）
            displayText = getlocal("ac_jdgf_no_route") 
            displayColor = ccc3(255, 255, 255)  -- 白色
        end
        local label = G_addLb(parent, startPos, displayText, self.debugFontSize.route, 
            {anchorCcp=ccp(0,0.5), fColor=displayColor})
        self.debugLabels[factionId .. "_route"] = label
        return
    end
    
    -- 有预设路线但切换到了随机模式
    if aiData.actionMode == "random" then
        local label = G_addLb(parent, startPos, getlocal("ac_jdgf_random_mode_switched"), self.debugFontSize.route, 
            {anchorCcp=ccp(0,0.5), fColor=ccc3(255, 255, 0)})
        self.debugLabels[factionId .. "_route"] = label
        return
    end
    
    -- 创建路线节点容器
    local routeNode = CCNode:create()
    routeNode:setPosition(startPos)
    parent:addChild(routeNode)
    
    local xOffset = 0
    local fontSize = self.debugFontSize.route
    
    -- 逐个显示路线节点
    for i, routeId in ipairs(aiData.presetRoute) do
        local nodeText = tostring(routeId)
        local nodeColor = ccc3(255, 255, 255)  -- 默认白色
        
        -- 当前进行到的路线设为红色
        if i == aiData.routeIndex then
            nodeColor = ccc3(255, 0, 0)  -- 红色
        elseif i < aiData.routeIndex then
            nodeColor = ccc3(128, 128, 128)  -- 已完成的设为灰色
        end
        
        local nodeLabel = G_addLb(routeNode, ccp(xOffset, 0), nodeText, fontSize, 
            {anchorCcp=ccp(0,0.5), fColor=nodeColor})
        
        xOffset = xOffset + nodeLabel:getContentSize().width
        
        -- 添加连接符（除了最后一个节点）
        if i < #aiData.presetRoute then
            local dashLabel = G_addLb(routeNode, ccp(xOffset, 0), "-", fontSize, 
                {anchorCcp=ccp(0,0.5), fColor=ccc3(200, 200, 200)})
            xOffset = xOffset + dashLabel:getContentSize().width
        end
        
        -- 防止显示过长，限制显示的节点数（基于字体大小动态调整）
        local maxWidth = 300 + self.debugFontSize.base * 12  -- 动态宽度限制
        if xOffset > maxWidth then
            if i < #aiData.presetRoute then
                local moreLabel = G_addLb(routeNode, ccp(xOffset, 0), "...", fontSize, 
                    {anchorCcp=ccp(0,0.5), fColor=ccc3(200, 200, 200)})
            end
            break
        end
    end
    
    -- 添加进度信息
    local progressText = " (" .. aiData.routeIndex .. "/" .. #aiData.presetRoute .. ")"
    local progressLabel = G_addLb(routeNode, ccp(xOffset + 10, 0), progressText, fontSize, 
        {anchorCcp=ccp(0,0.5), fColor=ccc3(200, 200, 200)})
    
    self.debugLabels[factionId .. "_route"] = routeNode
end


-- 重新开始游戏
function acJdgfMapDialog:restartGame()
    
    -- 【第一步】设置游戏状态为重置中
    self.gameState = "restarting"
    
    -- 【第二步】停止所有定时器和动作
    self:stopAllGameTimers()
    
    -- 【第三步】清理当前游戏对象，但保留UI框架
    if self.strongpoints then
        for _, strongpoint in pairs(self.strongpoints) do
            if strongpoint then
                strongpoint:dispose()
            end
        end
        self.strongpoints = {}
    end
    
    -- 【第四步】清理AI系统数据
    self.aiFactions = {}
    
    -- 【第五步】重置游戏状态变量
    self.selectedStrongpoint = nil
    self.canUseProps = false
    self.propsUsed = {}
    
    -- 【第六步】清理移动中的兵力（兼容新旧系统）
    if self.movingTroops then
        for _, troop in pairs(self.movingTroops) do
            if troop.icon then
                troop.icon:removeFromParentAndCleanup(true)
            end
        end
        self.movingTroops = {}
    end
    
    -- 【新增】清理移动兵力跟踪器
    if self.movingTroopsTracker then
        self.movingTroopsTracker = {}
    end
    self.nextTroopId = 1  -- 重置兵力ID计数器
    
    -- 【第七步】完全重置mapNode状态
    if self.mapNode then
        self.mapNode:stopAllActions()
        self.mapNode:removeAllChildrenWithCleanup(true)
        
        -- 【关键修复】重置mapNode的所有属性到初始状态
        self.mapNode:setPosition(ccp(G_SW / 2, G_SH / 2 - 50))  -- 重置位置
        self.mapNode:setScale(1.0)      -- 重置缩放到1.0，后续由initMapList设置为0.8
        self.mapNode:setVisible(true)   -- 确保可见
        
        local x,y = self.mapNode:getPosition()
    end
    
    -- 【第八步】清理调试UI内容（保留面板结构）
    if self.debugLabels then
        for key, label in pairs(self.debugLabels) do
            if label and label.removeFromParentAndCleanup then
                label:removeFromParentAndCleanup(true)
            end
        end
        self.debugLabels = {}
    end
    
    -- 【第九步】重新初始化游戏内容
    self:initMapList()
    
    -- 【第十步】重新初始化兵力对比条
    self:initPowerBar()
    
    -- 【第十一步】重置触摸管理器（如果存在）
    if self.touchManager then
        self.touchManager:dispose()
        self.touchManager = acJdgfTouchManager:new(self.layerNum, self)
    end
    
    -- 【第十二步】重新启动调试UI更新（如果已初始化）
    if self.debugPanel then
        -- 重新启动调试信息更新定时器
        local function debugUpdateHandler()
            if self.aiFactions then
                self:updateDebugInfo()
            end
        end
        
        self.debugUpdateTimer = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(
            debugUpdateHandler, 1.0, false)
    end
    
    -- 【第十三步】显示开场动画，动画结束后游戏状态会自动设为运行中
    -- 注意：showStartAnimation() 内部会停止和重启计时器
    self:showStartAnimation()
    self:refreshAllPropDisplay()  --刷新道具显示
    
    -- G_showTipsDialog(getlocal("ac_jdgf_game_restarted"))
end

-- 停止所有据点计时器（开场动画期间使用）
function acJdgfMapDialog:stopAllStrongpointTimers()
    if not self.strongpoints then
        return
    end
    
    for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint and strongpoint.removeMainTimer then
            strongpoint:removeMainTimer()
        end
    end
end

-- 启动所有据点计时器（开场动画结束后使用）
function acJdgfMapDialog:startAllStrongpointTimers()
    if not self.strongpoints then
        return
    end
    
    for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint and strongpoint.initMainTimer then
            strongpoint:initMainTimer()
        end
    end
end

-- 重置所有AI据点的行动计时器
function acJdgfMapDialog:resetAllAIActionTimers()
    if not self.strongpoints then
        return
    end
    
    for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint and strongpoint.faction >= 3 then  -- AI势力
            -- 【修改】设置AI随机延迟，避免所有AI同时行动
            strongpoint.aiActionCounter = math.random(0, strongpoint.aiActionInterval - 1)
            
            -- 重置相邻状态变化计时器
            strongpoint.neighborChangeTimer = 0
            
            -- 刷新相邻状态快照
            strongpoint.lastNeighborState = strongpoint:getNeighborStatesSnapshot()
        end
    end
end

function acJdgfMapDialog:dispose()
    -- 【第一步】设置游戏状态为结束，防止后续操作
    self.gameState = "disposed"
    
    -- 【新增】清理开场动画层
    if self.animationLayer then
        self.animationLayer:removeFromParentAndCleanup(true)
        self.animationLayer = nil
    end
    
    -- 【第二步】清理所有定时器
    if self.fireTimer ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
        self.fireTimer = nil
    end
    
    if self.debugUpdateTimer ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.debugUpdateTimer)
        self.debugUpdateTimer = nil
    end
    
    -- 【第三步】清理触摸管理器
    if self.touchManager then
        self.touchManager:dispose()
        self.touchManager = nil
    end
    
    -- 【第四步】清理据点对象（据点对象会自己清理AI计时器）
    if self.strongpoints then
        for _, strongpoint in pairs(self.strongpoints) do
        if strongpoint then
            strongpoint:dispose()
        end
        end
        self.strongpoints = {}
    end
    
    -- 【第五步】清理调试UI相关状态
    if self.debugLabels then
        for _, label in pairs(self.debugLabels) do
            if label and label.removeFromParentAndCleanup then
                label:removeFromParentAndCleanup(true)
            end
        end
        self.debugLabels = {}
    end
    
    if self.debugPanel then
        self.debugPanel:removeFromParentAndCleanup(true)
        self.debugPanel = nil
    end
    
    -- 【第六步】清理游戏状态数据
    self.selectedStrongpoint = nil
    self.aiFactions = {}
    
    -- 【道具系统清理】
    self.propEnabled = false
    self.propEnableTime = 0
    -- 使用专门的清理方法，确保正确移除所有道具UI元素
    self:clearPropUI()
    -- 注意：bottomSp 及其子元素（包括 bottomLb）已在 clearPropUI 中清理
    
    -- 【兵力对比条系统清理】
    self:clearPowerBar()
    
    self.mapNodeArr = {}
    self.connectionLines = {}
    self.propsUsed = {}
    self.debugFontSize = nil
    self.debugLineHeight = nil
    
    -- 【第七步】清理移动中的兵力（兼容旧版本）
    if self.movingTroops then
        for _, troop in pairs(self.movingTroops) do
        if troop.icon then
            troop.icon:removeFromParentAndCleanup(true)
        end
        end
        self.movingTroops = {}
    end
    
    -- 【新增】清理移动兵力跟踪器
    if self.movingTroopsTracker then
        self.movingTroopsTracker = {}
    end
    self.nextTroopId = nil
    
    -- 【第八步】停止所有正在进行的动作
    if self.mapNode then
        self.mapNode:stopAllActions()
        self.mapNode = nil
    end
    
    -- 【第九步】清理背景图片资源
    G_rj("public/acJdgf/ac_jdgf_map_bg.jpg")
    G_rp("public/acJdgf/acJdgfImage")
    G_rp("public/acJdgf/acJdgTitleMap1")
    G_rp("public/acJdgf/acJdgTitleMap2")
    
    -- 【第十步】清理主图层
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    -- 【第十一步】清理其他可能的引用
    self.bkg = nil
    self.dataTb = nil
    self.parentDialog = nil
    
    -- 【调试日志】确认清理完成
end





