-- acJdgfTouchManager类
acJdgfTouchManager = {}

function acJdgfTouchManager:new(layerNum,parent)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    -- 初始化属性
    nc.touchEnable = true
    nc.isMoved = false
    nc.firstOldPos = nil
    nc.layerNum = layerNum
    nc.parent = parent  -- 保持对 acJdgfMapDialog 的引用
    nc.bgLayer = parent.bgLayer
    
    -- 拖动相关状态
    nc.dragFromIndex = nil      -- 拖动起始据点索引
    nc.dragToIndex = nil        -- 拖动目标据点索引
    nc.highlightedStrongpoints = {} -- 当前高亮的据点列表
    
    -- 道具拖拽状态
    nc.dragMode = nil           -- "strongpoint" | "prop"
    nc.dragPropType = nil       -- "p1", "p2", "p3"
    nc.dragPropIndex = nil      -- 道具索引 1,2,3
    nc.dragPropIcon = nil       -- 跟随鼠标的道具图标
    nc.dragPropData = nil       -- 道具配置数据
    
    -- 箭头指引状态
    nc.dragArrow = nil          -- 箭头图标
    
    nc:createEventLayer()
    return nc
end

-- 初始化方法
function acJdgfTouchManager:createEventLayer()
    self:setupTouchHandler()
end

-- 设置触摸事件处理
function acJdgfTouchManager:setupTouchHandler()
    local function touchHandler(...)
        return self:touchEvent(...)
    end
    
    self.TouchNodeLayer = CCLayer:create()
    self.TouchNodeLayer:setAnchorPoint(ccp(0, 0))
    self.TouchNodeLayer:setPosition(0, 0)
    self.TouchNodeLayer:setTouchPriority(-(self.layerNum-1)*20-3) -- 设置优先级
    self.TouchNodeLayer:setTouchEnabled(true)
    self.TouchNodeLayer:registerScriptTouchHandler(touchHandler, false,-(self.layerNum-1)*20-3, true)
    self.bgLayer:addChild(self.TouchNodeLayer, 10)
end

-- 触摸事件处理
function acJdgfTouchManager:touchEvent(fn, x, y, touch)
    if fn == "began" then
        -- 如果触摸被禁用或者已经在触摸中
        if not self.touchEnable or self.firstOldPos ~= nil then
            return 0
        end
        
        -- 【防护检查】游戏状态检查
        if self.parent.gameState ~= "playing" or self.parent.gameState == "disposed" then
            return 0
        end
        
        -- 【优先检测道具区域】
        local propInfo = self:getPropAtPosition(x, y)
        if propInfo then
            return self:handlePropDragBegin(propInfo, x, y, touch)
        end
        
        -- 检查触摸点是否有我方据点
        local fromIndex = self:getStrongpointAtPosition(x, y)
        if not fromIndex then
            return 0
        end
        
        local fromStrongpoint = self.parent.strongpoints[fromIndex]
        if not fromStrongpoint then
            return 0
        end
        
        -- 【调试】输出据点信息来排查问题
        
        -- 检查是否是我方据点且有兵力
        if fromStrongpoint.faction ~= 1 or fromStrongpoint.currentTroops <= 0 then
            return 0
        end
        
        
        -- 据点拖拽模式：设置据点拖拽状态
        self.dragMode = "strongpoint"
        self.dragFromIndex = fromIndex
        self.isMoved = false
        self.firstOldPos = CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        
        -- 高亮起点据点
        -- self:setStrongpointHighlight(fromIndex, true)
        
        return 1
        
    elseif fn == "moved" then
        -- 如果触摸被禁用
        if not self.touchEnable then
            return
        end
        
        -- 获取当前位置
        local curPos = CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos = ccpSub(curPos, self.firstOldPos)
        
        -- 检查是否移动距离足够大
        if (math.abs(moveDisPos.y) + math.abs(moveDisPos.x)) < 15 then
            return
        end
        
        self.isMoved = true
        self.firstOldPos = curPos
        
        -- 根据拖拽模式处理移动事件
        if self.dragMode == "strongpoint" then
            self:handleStrongpointDragMove(curPos)
        elseif self.dragMode == "prop" then
            self:handlePropDragMove(curPos)
        end

    elseif fn == "ended" or fn == "cancelled" then
        -- 如果触摸被禁用
        if not self.touchEnable then
            return
        end
        
        -- 根据拖拽模式处理结束事件
        if self.dragMode == "strongpoint" then
            self:handleStrongpointDragEnd()
        elseif self.dragMode == "prop" then
            self:handlePropDragEnd()
        end
        
        -- 重置拖动状态
        self:resetDragState()
    end
end

-- 根据触摸位置获取据点索引
function acJdgfTouchManager:getStrongpointAtPosition(x, y)
    if not self.parent.strongpoints then
        return nil
    end
    
    -- 【调试】输出触摸坐标
    
    local foundStrongpoints = {}  -- 记录所有匹配的据点用于调试
    
    -- 遍历所有据点，检查触摸点是否在据点范围内
    for index, strongpoint in pairs(self.parent.strongpoints) do
        if strongpoint and strongpoint.uiElements and strongpoint.uiElements.icon then
            local icon = strongpoint.uiElements.icon
            
            -- 【参考acFshhTab1】使用更直接的位置计算方法
            local iconSize = icon:getContentSize()
            local iconPosX, iconPosY = icon:getPosition()
            local iconScale = icon:getScale()
            
            -- 获取父节点(mapNode)的位置和缩放
            local mapNode = self.parent.mapNode
            local mapPosX, mapPosY = mapNode:getPosition()
            local mapScale = mapNode:getScale()
            
            -- 计算icon在世界坐标系中的实际位置
            local worldX = mapPosX + (iconPosX * mapScale)
            local worldY = mapPosY + (iconPosY * mapScale)
            
            -- 计算icon在世界坐标系中的实际尺寸
            local actualWidth = iconSize.width * iconScale * mapScale
            local actualHeight = iconSize.height * iconScale * mapScale
            
            -- 创建检测矩形 (参考acFshhTab1的方法)
            local iconRect = CCRect(
                worldX - actualWidth / 2,
                worldY - actualHeight / 2,
                actualWidth,
                actualHeight
            )
            
            -- 【调试】输出每个据点的检测信息
            local distance = math.sqrt((x - worldX)^2 + (y - worldY)^2)
                --   " 位置:(" .. string.format("%.1f", iconPosX) .. "," .. string.format("%.1f", iconPosY) .. ")" ..
                --   " 世界坐标:(" .. string.format("%.1f", worldX) .. "," .. string.format("%.1f", worldY) .. 
                --   ") 距离:" .. string.format("%.1f", distance) .. " 范围:" .. string.format("%.1f", actualWidth/2))
            
            -- 检查触摸点是否在据点的矩形范围内 (参考acFshhTab1的containsPoint方法)
            if iconRect:containsPoint(ccp(x, y)) then
                table.insert(foundStrongpoints, {index = index, id = strongpoint.id, faction = strongpoint.faction, distance = distance})
            end
        end
    end
    
    -- 【调试】输出找到的据点
    if #foundStrongpoints > 0 then
        for _, sp in pairs(foundStrongpoints) do
        end
        
        -- 【优化】优先返回我方据点（势力=1）
        local myStrongpoints = {}
        for _, sp in pairs(foundStrongpoints) do
            if sp.faction == 1 then
                table.insert(myStrongpoints, sp)
            end
        end
        
        if #myStrongpoints > 0 then
            -- 有我方据点，返回距离最近的我方据点
            table.sort(myStrongpoints, function(a, b) return a.distance < b.distance end)
            return myStrongpoints[1].index
        else
            -- 没有我方据点，返回距离最近的据点
            table.sort(foundStrongpoints, function(a, b) return a.distance < b.distance end)
            return foundStrongpoints[1].index
        end
    else
        return nil
    end
end

-- 验证拖动目标是否有效
function acJdgfTouchManager:isValidDragTarget(fromIndex, toIndex)
    if not fromIndex or not toIndex or fromIndex == toIndex then
        return false
    end
    
    local fromStrongpoint = self.parent.strongpoints[fromIndex]
    local toStrongpoint = self.parent.strongpoints[toIndex]
    
    if not fromStrongpoint or not toStrongpoint then
        return false
    end
    
    -- 检查相邻性（使用现有的方法）
    if not fromStrongpoint:canAttackTarget(toStrongpoint.id) then
        return false
    end
    
    -- 目标必须是非己方据点，或者是己方据点（支援）
    -- 所有非己方据点都可以攻击，己方据点可以支援
    return true
end

-- 设置据点高亮效果
function acJdgfTouchManager:setStrongpointHighlight(strongpointIndex, highlight)
    -- 【临时屏蔽】屏蔽高亮效果，后续需要时改为true即可恢复
    local enableHighlight = true
    if not enableHighlight then
        return
    end
    
    if not strongpointIndex then
        return
    end
    
    local strongpoint = self.parent.strongpoints[strongpointIndex]
    if not strongpoint or not strongpoint.uiElements or not strongpoint.uiElements.icon then
        return
    end
    
    if highlight then
        -- 设置绿色高亮
        strongpoint.uiElements.icon:setColor(ccc3(0, 255, 0))
        -- 记录高亮的据点
        self.highlightedStrongpoints[strongpointIndex] = true
    else
        -- 恢复原色（根据势力显示正确颜色）
        -- local strColorArr = {[1] = ccc3(234, 55, 55), [2] = ccc3(128, 128, 128), [3] = ccc3(128, 0, 128), [4] = ccc3(0, 0, 255), [5] = ccc3(0, 255, 0), [6] = ccc3(255, 165, 0), [7] = ccc3(128, 128, 128), [8] = ccc3(255, 192, 203)}
        local strColorArr = acJdgfCfg.strColorArr
        local originalColor = strColorArr[strongpoint.faction] or ccc3(255, 255, 255)
        strongpoint.uiElements.icon:setColor(originalColor)
        -- 移除高亮记录
        self.highlightedStrongpoints[strongpointIndex] = nil
    end
end

-- 清除所有高亮效果
function acJdgfTouchManager:clearAllHighlight()
    for strongpointIndex, _ in pairs(self.highlightedStrongpoints) do
        self:setStrongpointHighlight(strongpointIndex, false)
    end
    self.highlightedStrongpoints = {}
end

-- 清除目标高亮效果（保留起点高亮）
function acJdgfTouchManager:clearTargetHighlight()
    for strongpointIndex, _ in pairs(self.highlightedStrongpoints) do
        -- 只清除非起点的高亮
        if strongpointIndex ~= self.dragFromIndex then
            self:setStrongpointHighlight(strongpointIndex, false)
        end
    end
end

-- 检查据点是否正在高亮显示
function acJdgfTouchManager:isStrongpointHighlighted(strongpointIndex)
    return self.highlightedStrongpoints[strongpointIndex] == true
end

-- 重置拖动状态
function acJdgfTouchManager:resetDragState()
    -- 清除所有高亮效果
    self:clearAllHighlight()
    
    -- 清理道具拖拽图标
    if self.dragPropIcon then
        self.dragPropIcon:removeFromParentAndCleanup(true)
        self.dragPropIcon = nil
    end
    
    -- 清理箭头指引图标
    if self.dragArrow then
        self.dragArrow:removeFromParentAndCleanup(true)
        self.dragArrow = nil
    end
    
    -- 重置拖动状态
    self.dragMode = nil
    self.dragFromIndex = nil
    self.dragToIndex = nil
    self.dragPropType = nil
    self.dragPropIndex = nil
    self.dragPropData = nil
        self.isMoved = false
        self.firstOldPos = nil
end

-- ================================
-- 据点拖拽处理方法
-- ================================

-- 处理据点拖拽移动
function acJdgfTouchManager:handleStrongpointDragMove(curPos)
    if not self.dragFromIndex then
        return
    end
    
    -- 更新箭头指引
    self:updateDragArrow(self.dragFromIndex, curPos)
    
    -- 检测当前位置的目标据点
    local toIndex = self:getStrongpointAtPosition(curPos.x, curPos.y)
    
    -- 如果目标据点改变，更新高亮
    if toIndex ~= self.dragToIndex then
        -- 【修复】先清除之前目标的高亮
        if self.dragToIndex and self.dragToIndex ~= self.dragFromIndex then
            self:setStrongpointHighlight(self.dragToIndex, false)
        end
        
        self.dragToIndex = toIndex
        
        -- 检查新目标是否有效且不是起点
        if toIndex and toIndex ~= self.dragFromIndex and self:isValidDragTarget(self.dragFromIndex, toIndex) then
            -- 高亮新的有效目标
            self:setStrongpointHighlight(toIndex, true)
        end
    end
end

-- 处理据点拖拽结束
function acJdgfTouchManager:handleStrongpointDragEnd()
    -- 如果没有拖动，清理状态并返回
    if not self.dragFromIndex then
        return
    end
    
    -- 如果有有效的拖动目标，执行操作
    if self.isMoved and self.dragToIndex and self:isValidDragTarget(self.dragFromIndex, self.dragToIndex) then
        self:executeDragAction(self.dragFromIndex, self.dragToIndex)
    end
end

-- ================================
-- 道具拖拽处理方法
-- ================================

-- 根据触摸位置获取道具信息
function acJdgfTouchManager:getPropAtPosition(x, y)
    -- 检查道具是否可用
    if not self.parent.propEnabled or not self.parent.bottomSp or not self.parent.bottomSp:isVisible() then
        return nil
    end
    
    local propList = acJdgfVoApi:getPropList()
    if not propList then
        return nil
    end
    
    -- 【调试】输出触摸坐标
    
    for k, v in pairs(propList) do
        -- 从parent.propItems获取实际的道具UI元素
        local propItem = self.parent.propItems and self.parent.propItems[k]
        if propItem and propItem.item then
            local item = propItem.item
            
            -- 使用convertToWorldSpace获取道具的世界坐标
            local itemSize = item:getContentSize()
            local itemPos = ccp(item:getPosition())
            
            -- 道具的锚点是(0, 0.5)，所以需要调整计算
            local worldPos = self.parent.bottomSp:convertToWorldSpace(itemPos)
            
            -- 创建检测矩形（以道具中心为基准）
            local propRect = CCRect(
                worldPos.x,  -- 左边界（锚点已经在左边）
                worldPos.y - itemSize.height/2,  -- 下边界（锚点在中间，需要减去一半高度）
                itemSize.width,
                itemSize.height
            )
            
            -- 【调试】输出道具检测信息
            --       ", w=" .. propRect.size.width .. ", h=" .. propRect.size.height)
            
            if propRect:containsPoint(ccp(x, y)) then
                return {
                    type = propItem.propType,  -- 使用 acJdgfMapDialog 中保存的 propType (v.key)
                    index = k,
                    data = v,
                    position = {x = itemPos.x, y = itemPos.y},
                    worldPos = {x = worldPos.x, y = worldPos.y}
                }
            end
        end
    end
    
    return nil
end

-- 处理道具拖拽开始
function acJdgfTouchManager:handlePropDragBegin(propInfo, x, y, touch)
    -- 获取道具详细状态信息
    local propData = propInfo.data.rd
    
    -- 检查道具状态
    -- propData.usageStatus = "usage_limit"
    if propData.usageStatus == "not_owned" then
        -- 未拥有道具：显示购买弹窗
        self.parent:showPropPurchaseDialog(propInfo.type)
        return 0
    elseif propData.usageStatus == "usage_limit" then
        -- 达到使用上限：显示提示信息
        G_showTipsDialog(getlocal("ac_jdgf_prop_usage_limit"))
        -- self.parent:showPropPurchaseDialog(propInfo.type)
        return 0
    elseif propData.num <= 0 then
        -- 其他数量为0的情况
        G_showTipsDialog(getlocal("backstage30055"))
        return 0
    end
    
    -- 设置道具拖拽状态
    self.dragMode = "prop"
    self.dragPropType = propInfo.type
    self.dragPropIndex = propInfo.index
    self.dragPropData = propInfo.data
    self.isMoved = false
    self.firstOldPos = CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
    
    -- 创建跟随鼠标的道具图标
    self:createDragPropIcon(propInfo, x, y)
    
    return 1
end

-- 处理道具拖拽移动
function acJdgfTouchManager:handlePropDragMove(curPos)
    -- 更新拖拽图标位置
    if self.dragPropIcon then
        self.dragPropIcon:setPosition(curPos)
    end
    
    -- 检测目标据点并高亮
    local toIndex = self:getStrongpointAtPosition(curPos.x, curPos.y)
    if toIndex ~= self.dragToIndex then
        -- 清除之前的高亮
        if self.dragToIndex then
            self:setStrongpointHighlight(self.dragToIndex, false)
        end
        
        self.dragToIndex = toIndex
        
        -- 高亮新的有效目标
        if toIndex and self:isValidPropTarget(self.dragPropType, toIndex) then
            self:setStrongpointHighlight(toIndex, true)
        end
    end
end

-- 处理道具拖拽结束
function acJdgfTouchManager:handlePropDragEnd()
    if not self.dragPropType then
        return
    end
    
    -- 检查是否有有效目标
    if self.isMoved and self.dragToIndex and self:isValidPropTarget(self.dragPropType, self.dragToIndex) then
        -- 执行道具效果
        local success = self.parent:executePropEffect(self.dragPropType, self.dragToIndex)
        if success then
        else
        end
    else
        -- 目标无效，显示提示
        if self.isMoved then
            G_showTipsDialog(getlocal("ac_jdgf_invalid_target"))
        end
    end
end

-- 创建跟随鼠标的道具图标
function acJdgfTouchManager:createDragPropIcon(propInfo, x, y)
    if self.dragPropIcon then
        self.dragPropIcon:removeFromParentAndCleanup(true)
    end
    
    -- 从道具配置中获取图片名称
    local picName = propInfo.data.rd.pic
    self.dragPropIcon = CCSprite:createWithSpriteFrameName(picName)
    
    if self.dragPropIcon then
        self.dragPropIcon:setPosition(ccp(x, y))
        self.dragPropIcon:setScale(0.8)  -- 稍微缩小一点
        self.dragPropIcon:setOpacity(200)  -- 半透明效果
        self.bgLayer:addChild(self.dragPropIcon, 1000)  -- 最高层级
    end
end

-- 检查道具目标是否有效
function acJdgfTouchManager:isValidPropTarget(propType, strongpointIndex)
    local strongpoint = self.parent.strongpoints[strongpointIndex]
    if not strongpoint then
        return false
    end
    
    local propCfg = acJdgfVoApi:getAcCfg("propList")[propType]
    if not propCfg then
        return false
    end
    
    -- 检查目标类型
    if propCfg.tg == 1 then
        -- tg=1: 只能作用于友方据点
        return strongpoint.faction == 1
    elseif propCfg.tg == 2 then
        -- tg=2: 只能作用于敌方/中立据点
        return strongpoint.faction ~= 1
    end
    
    return true  -- 默认允许所有目标
end

-- 执行拖动操作
function acJdgfTouchManager:executeDragAction(fromIndex, toIndex)
    local fromStrongpoint = self.parent.strongpoints[fromIndex]
    local toStrongpoint = self.parent.strongpoints[toIndex]
    
    if not fromStrongpoint or not toStrongpoint then
        return
    end
    
    if toStrongpoint.faction == 1 then
        -- 支援己方据点（调兵）
        self.parent:attackStrongpoint(fromIndex, toIndex)
    else
        -- 攻击敌方/中立据点
        self.parent:attackStrongpoint(fromIndex, toIndex)
    end
end

-- ================================
-- 箭头指引处理方法
-- ================================

-- 更新拖拽箭头指引
function acJdgfTouchManager:updateDragArrow(fromIndex, touchPos)
    if not fromIndex or not touchPos then
        return
    end
    
    -- 获取起始据点的世界坐标
    local fromWorldPos = self:getStrongpointWorldPosition(fromIndex)
    if not fromWorldPos then
        return
    end
    
    -- 计算箭头的角度和长度
    local deltaX = touchPos.x - fromWorldPos.x
    local deltaY = touchPos.y - fromWorldPos.y
    local totalDistance = math.sqrt(deltaX * deltaX + deltaY * deltaY)
    
    -- 【调试】添加坐标调试信息
    -- print("坐标调试: fromWorldPos=(" .. string.format("%.1f", fromWorldPos.x) .. "," .. string.format("%.1f", fromWorldPos.y) .. 
    --       "), touchPos=(" .. string.format("%.1f", touchPos.x) .. "," .. string.format("%.1f", touchPos.y) .. 
    --       "), deltaX=" .. string.format("%.1f", deltaX) .. ", deltaY=" .. string.format("%.1f", deltaY) .. ")")
    
    -- 【修复】优化有效距离计算，更好地反映拖拽意图
    local yDistance = math.abs(deltaY)  -- Y轴方向的距离差
    local xDistance = math.abs(deltaX)  -- X轴方向的距离差
    
    -- 使用主要方向的距离作为有效距离，同时考虑总距离
    local effectiveDistance
    if yDistance > xDistance then
        -- 主要是纵向拖拽，优先考虑Y轴距离
        effectiveDistance = math.max(yDistance, totalDistance * 0.7)
    else
        -- 主要是横向拖拽，使用总距离但适当缩减
        effectiveDistance = totalDistance * 0.8
    end
    
    -- 【优化】更早显示箭头，进一步降低最小距离
    if totalDistance < 15 then
        if self.dragArrow then
            self.dragArrow:setVisible(false)
        end
        return
    end
    
    -- 【修复】坐标系问题：cocos2d的Y轴可能是向下的（屏幕坐标系）
    -- 如果用户触摸左上方但deltaY>0，说明Y轴向下，需要翻转Y轴
    local correctedDeltaY = -deltaY  -- 翻转Y轴方向
    
    -- 计算角度，使用修正后的Y坐标
    local angle = math.atan2(correctedDeltaY, deltaX) * 180 / math.pi
    
    -- 【测试不同的角度调整】箭头图片可能默认指向上方（90度）
    -- 尝试加上90度调整，让箭头从默认向上转到正确方向
    local rotationAngle = angle + 90
    
    -- 【调试】输出修正后的角度计算
    -- print("角度调试: 原始deltaY=" .. string.format("%.1f", deltaY) .. ", 修正deltaY=" .. string.format("%.1f", correctedDeltaY) .. 
    --       ", atan2(" .. string.format("%.1f", correctedDeltaY) .. ", " .. string.format("%.1f", deltaX) .. ") = " .. 
    --       string.format("%.1f", angle) .. "度, 最终角度=" .. string.format("%.1f", rotationAngle) .. "度")
    
    -- 创建或更新箭头
    if not self.dragArrow then
        self.dragArrow = CCSprite:createWithSpriteFrameName("ac_jdgf_arrow.png")
        if self.dragArrow then
            self.dragArrow:setAnchorPoint(ccp(0.5, 0))  -- 底部中心为锚点
            self.bgLayer:addChild(self.dragArrow, 500)  -- 在据点之上，道具拖拽之下
        else
            return
        end
    end
    
    -- 【新增】根据起始据点的势力设置箭头颜色
    local fromStrongpoint = self.parent.strongpoints[fromIndex]
    if fromStrongpoint and fromStrongpoint.faction then
        local strColorArr = acJdgfCfg.strColorArr
        local arrowColor = strColorArr[fromStrongpoint.faction] or ccc3(255, 255, 255)  -- 默认白色
        self.dragArrow:setColor(arrowColor)
    end
    
    -- 设置箭头位置（起始据点的中心）
    self.dragArrow:setPosition(fromWorldPos)
    
    -- 设置箭头角度
    self.dragArrow:setRotation(rotationAngle)
    
    -- 【重新设计】更激进的缩放策略，让箭头长度接近拖拽距离的70%左右
    local minDistance = 15    -- 最小距离
    local shortDistance = 60  -- 短距离基准
    local midDistance = 120   -- 中等距离基准  
    local maxDistance = 200   -- 最大距离（缩小范围，让增长更陡峭）
    
    -- 更激进的缩放参数
    local minScaleY = 1.8     -- 最小缩放：32px高度
    local shortScaleY = 4.0   -- 短距离缩放：72px高度 
    local midScaleY = 6.0     -- 中等距离缩放：108px高度
    local maxScaleY = 8.0     -- 最大缩放：144px高度
    local minScaleX = 1.0     -- X轴缩放范围
    local maxScaleX = 1.4     -- X轴最大缩放
    
    -- 限制有效距离范围
    local clampedDistance = math.max(minDistance, math.min(effectiveDistance, maxDistance))
    
    -- 使用三段式缩放：快速-中速-平缓
    local scaleY, scaleX
    if clampedDistance <= shortDistance then
        -- 第一段：超快速增长 (15-60px)
        local ratio = (clampedDistance - minDistance) / (shortDistance - minDistance)
        scaleY = minScaleY + (shortScaleY - minScaleY) * ratio
        scaleX = minScaleX + (maxScaleX - minScaleX) * ratio * 0.3
    elseif clampedDistance <= midDistance then
        -- 第二段：快速增长 (60-120px) 
        local ratio = (clampedDistance - shortDistance) / (midDistance - shortDistance)
        scaleY = shortScaleY + (midScaleY - shortScaleY) * ratio
        scaleX = minScaleX + (maxScaleX - minScaleX) * (0.3 + ratio * 0.4)
    else
        -- 第三段：平缓增长 (120-200px)
        local ratio = (clampedDistance - midDistance) / (maxDistance - midDistance)
        scaleY = midScaleY + (maxScaleY - midScaleY) * math.sqrt(ratio)
        scaleX = minScaleX + (maxScaleX - minScaleX) * (0.7 + ratio * 0.3)
    end
    
    self.dragArrow:setScaleY(scaleY)
    self.dragArrow:setScaleX(scaleX)  -- X轴也适当缩放
    
    -- 【调试】输出箭头计算信息（简化版）
    -- local dragDirection = yDistance > xDistance and "纵向" or "横向"
    -- local actualHeight = 18 * scaleY  -- 计算实际箭头高度
    -- local heightRatio = (actualHeight / totalDistance) * 100  -- 箭头高度占拖拽距离的百分比
    -- print("箭头调试: 距离=" .. string.format("%.1f", totalDistance) .. 
    --       ", 角度=" .. string.format("%.1f", rotationAngle) .. 
    --       ", 缩放=" .. string.format("%.2f", scaleY) .. 
    --       ", 高度=" .. string.format("%.0f", actualHeight) .. "px (" .. string.format("%.0f", heightRatio) .. "%)")
    
    -- 显示箭头
    self.dragArrow:setVisible(true)
end

-- 获取据点在世界坐标系中的位置
function acJdgfTouchManager:getStrongpointWorldPosition(strongpointIndex)
    local strongpoint = self.parent.strongpoints[strongpointIndex]
    if not strongpoint or not strongpoint.uiElements or not strongpoint.uiElements.icon then
        return nil
    end
    
    local icon = strongpoint.uiElements.icon
    local iconPosX, iconPosY = icon:getPosition()
    
    -- 获取mapNode的位置和缩放
    local mapNode = self.parent.mapNode
    local mapPosX, mapPosY = mapNode:getPosition()
    local mapScale = mapNode:getScale()
    
    -- 计算世界坐标
    local worldX = mapPosX + (iconPosX * mapScale)
    local worldY = mapPosY + (iconPosY * mapScale)
    
    return ccp(worldX, worldY)
end

-- 清理资源
function acJdgfTouchManager:dispose()
    -- 清理拖动状态
    self:resetDragState()
    
    -- 清理触摸层
    if self.TouchNodeLayer then
        self.TouchNodeLayer:removeFromParentAndCleanup(true)
        self.TouchNodeLayer = nil
    end
    
    -- 清理属性
    self.touchEnable = nil
    self.isMoved = nil
    self.firstOldPos = nil
    self.layerNum = nil
    self.parent = nil
    self.bgLayer = nil
    self.dragFromIndex = nil
    self.dragToIndex = nil
    self.highlightedStrongpoints = nil
    
    -- 清理道具拖拽相关属性
    self.dragMode = nil
    self.dragPropType = nil
    self.dragPropIndex = nil
    self.dragPropIcon = nil
    self.dragPropData = nil
    
    -- 清理箭头相关属性
    self.dragArrow = nil
end

return acJdgfTouchManager 