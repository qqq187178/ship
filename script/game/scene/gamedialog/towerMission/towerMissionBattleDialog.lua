
-- 爬塔关卡战斗界面
towerMissionBattleDialog=commonDialog:new()

local cellSize = CCSizeMake(100, 100)

function towerMissionBattleDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mapDirection=0
    -- x
    nc.layerWidth=0
    nc.boundingBoxWidth=0
    -- y
    nc.layerHeight=0
    nc.boundingBoxHeight=0

    nc.touchArr = {}
    nc.isMoving = false
    nc.firstOldPos = nil
    nc.secondOldPos = nil
    nc.touchEnable = false -- 是否可以触摸
    nc.isMoved = false
    nc.moveType = 0 -- 当前拖拽状态 0=空闲 1=准备动 2=正在动

    nc.parent = nil
    nc.chapterId = nil
    nc.stageId = nil
    nc.gameState = 0 -- 游戏状态 0=进行中 1=胜利 2=失败

    nc.towerRowTb = nil -- 塔中每一层背景精灵
    nc.towerStateTb = nil -- 塔中每层的剩余怪物数 二维数组 索引为 tb[towerId][rowId] = value
    nc.towerEnemyTb = nil -- 塔中所有怪物精灵
    nc.enemyStateTb = nil -- 每个怪物的状态 索引为 tb[towerId..rowId..cellId] = value
    nc.canPlaceTb = nil -- 每一次拖拽计算的可降落的塔row精灵

    nc.addResPathTb = nil

    nc.guideStep = nil

    G_ap("boatImage/pressedPkg/newBattleImage", 1)
    return nc
end

function towerMissionBattleDialog:initData(params)
    self.layerNum = params.layerNum
    self.parent = params.parent
    self.chapterId = params.chapter
    self.stageId = params.stage
    -- 小关卡id
    self.eid = towerMissionVoApi:getStageIdByChapter(self.chapterId, self.stageId, true)
    -- 所有塔配置
    self.columnCfg = towerMissionVoApi:getColumnCfg(self.eid)
    -- 几个塔
    self.towerNum = SizeOfTable(self.columnCfg)
    self.mapNum = math.ceil(self.towerNum / 3)
end

function towerMissionBattleDialog:init(params)

    self:initData(params)

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 2, 2),function()end)
    self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bgLayer:ignoreAnchorPointForPosition(false)
    self.bgLayer:setAnchorPoint(CCPointMake(0.5,0.5))
    self.bgLayer:setPosition(CCPointMake(G_VisibleSizeWidth/2,-G_VisibleSizeHeight/2))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,1)

    local function close()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick) 
        if self.touchEnable==false then
            do return end
        end  
        return self:closeForSelf()
    end

    self.closeBtnItem = GetButtonItem6("towerMission_exit.png",close)
    self.closeBtnItem:setAnchorPoint(ccp(1,1))
    self.closeBtnItem:setPosition(G_VisibleSizeWidth - 15, G_VisibleSizeHeight - 20) 

    local function replayFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick) 
        if self.touchEnable==false then
            do return end
        end
        self:replayHandler()
    end

    local replayItem = GetButtonItem6("towerMission_replay.png",replayFunc)
    replayItem:setAnchorPoint(ccp(1,1))
    replayItem:setPosition(self.closeBtnItem:getPositionX() - self.closeBtnItem:getContentSize().width - 20, self.closeBtnItem:getPositionY()) 

    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:addChild(replayItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    self.closeBtn:setPosition(0,0)
    self.bgLayer:addChild(self.closeBtn,3)

    local function tmpHandler(...)
        return self:clayerTouchEvent(...)
    end

    self.clayer=CCLayer:create()
    self.clayer:setPosition(0,0)
    self.clayer:setTouchEnabled(true)
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.bgLayer:addChild(self.clayer,2)

    local mapPic = "public/towerMission/towerMission_battleBg.jpg"
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapSp = CCSprite:create(mapPic)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mapSp:setAnchorPoint(ccp(0,0))
    mapSp:setPosition(0,0)
    mapSp:setScale(G_VisibleSizeHeight/mapSp:getContentSize().height)
    self.clayer:addChild(mapSp)

    if mapSp:getContentSize().width*mapSp:getScale() < 960 then
        self.mapNum = math.ceil(self.towerNum / 2)
    end

    if self.mapNum > 1 then
        for num=2, self.mapNum, 1 do
            local mapSp1 = CCSprite:create(mapPic)
            mapSp1:setAnchorPoint(ccp(0,0))
            mapSp1:setPosition((num-1)*mapSp:getContentSize().width,0)
            mapSp:addChild(mapSp1)
        end
    end

    self.layerWidth = self.layerWidth + (G_VisibleSizeWidth / 2 * self.towerNum)
    self.layerHeight=self.layerHeight+G_VisibleSizeHeight
    self.boundingBoxWidth = self.boundingBoxWidth + (G_VisibleSizeWidth / 2 * self.towerNum)
    self.boundingBoxHeight=self.boundingBoxHeight+G_VisibleSizeHeight

    self:initTower()

    self:initHero()

    self:show()

    self:displayAllTowers()

    return self.dialogLayer
end

function towerMissionBattleDialog:displayAllTowers()
    if self.layerWidth > G_VisibleSizeWidth then
        local move1 = CCMoveTo:create(1, ccp(-(self.layerWidth - G_VisibleSizeWidth), 0))
        local move2 = CCMoveTo:create(1, ccp(0, 0))
        local function endHandler()
            self:openTouch()
            self:checkShowGuide()
        end
        local endFunc = CCCallFunc:create(endHandler)
        local delayTime1 = CCDelayTime:create(0.5)
        local delayTime2 = CCDelayTime:create(0.5)
        self.clayer:runAction(G_getActionSequence({delayTime1, move1, delayTime2, move2, endFunc}))
    else
        self:openTouch()
        self:checkShowGuide()
    end
end

function towerMissionBattleDialog:initTower()

    if self.towerLayer then
        self.towerLayer:removeFromParentAndCleanup(true)
        self.towerLayer = nil
    end

    self.towerLayer = CCLayer:create()
    self.towerLayer:setPosition(0,0)
    self.clayer:addChild(self.towerLayer)

    self.towerRowTb = {}
    self.towerStateTb = {}
    self.towerEnemyTb = {}
    self.enemyStateTb = {}
    local startPosX = 10
    local startPosY = self:getRowStartPosY()
    local maxHeight = 0
    for towerId, towerKey in pairs(self.columnCfg) do
        self.towerRowTb[towerId] = {} -- 塔中每一层背景精灵
        self.towerStateTb[towerId] = {} -- 塔中每一层剩余怪物数量
        local towerData = towerMissionVoApi:getNpcCfg(towerKey)
        for rowId, rowData in pairs(towerData) do
            -- 层背景
            local rowBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("towerMission_cell1.png",CCRect(24, 24, 2, 2),function()end)
            rowBgSp:setContentSize(CCSizeMake(cellSize.width * towerMissionVoApi:getMaxCellNum(),cellSize.height))
            rowBgSp:setAnchorPoint(ccp(0, 0))
            rowBgSp:setPosition(startPosX, startPosY + 10)
            self.towerLayer:addChild(rowBgSp, 1)
            rowBgSp.towerId = towerId
            rowBgSp.rowId = rowId

            local flagSp = LuaCCScale9Sprite:createWithSpriteFrameName("towerMission_cell2.png",CCRect(24, 24, 2, 2),function()end)
            flagSp:setContentSize(rowBgSp:getContentSize())
            flagSp:setPosition(getCenterPoint(rowBgSp))
            flagSp:setVisible(false)
            rowBgSp:addChild(flagSp, 2)
            rowBgSp.flagSp = flagSp

            -- 层
            self.towerRowTb[towerId][rowId] = rowBgSp
            if self.towerStateTb[towerId][rowId] == nil then
                self.towerStateTb[towerId][rowId] = 0
            end

            for cellId = 1, towerMissionVoApi:getMaxCellNum(), 1 do
                local cellData = rowData[cellId]
                if cellData then
                    local enemySp = self:getFleetSp(cellData[1], cellData[2])
                    enemySp:setPosition(cellSize.width / 2 + (cellId - 1) * cellSize.width, cellSize.height / 2)
                    rowBgSp:addChild(enemySp, 1)
                    enemySp.towerId = towerId
                    enemySp.rowId = rowId
                    enemySp.cellId = cellId

                    self.towerEnemyTb[towerId..rowId..cellId] = enemySp
                    self.enemyStateTb[towerId..rowId..cellId] = 1 -- 怪物状态1：活着
                    self.towerStateTb[towerId][rowId] = self.towerStateTb[towerId][rowId] + 1 -- 怪物数加1
                end
            end

            startPosY = startPosY + cellSize.height + 10
            maxHeight = math.max(maxHeight, startPosY + cellSize.height)
        end
        startPosX = startPosX + 20 + cellSize.width * towerMissionVoApi:getMaxCellNum()
        startPosY = self:getRowStartPosY()
    end

    self.touchRect = CCRect(0,startPosY,G_VisibleSizeWidth,maxHeight)
end

function towerMissionBattleDialog:getTowerRowSp(towerId, rowId)
    if self.towerRowTb and self.towerRowTb[towerId] then
        return self.towerRowTb[towerId][rowId]
    end
end

function towerMissionBattleDialog:getFleetSp(key, num)
    local fleetSp = nil
    local firstChar = string.sub(key, 2)
    local boatType = 1
    if G_checkIsSameString(key, towerMissionVoApi:getConfig("uesrShip")) == true then -- 是英雄
        boatType = 2
    end
    if towerMissionVoApi:checkIsNpc(key) == true then
        self:addRes(key)
        fleetSp = tankVoApi:getFleetPicSp(key, nil, boatType, nil, nil, true)
        fleetSp:setScale(0.465)
        fleetSp:setRotation(-25)
    elseif towerMissionVoApi:checkIsPropBuff(key) == true then
        fleetSp = CCSprite:createWithSpriteFrameName(towerMissionVoApi:getPropPic(key))
    end
    fleetSp:setAnchorPoint(ccp(0.5, 0.5))
    fleetSp.key = key

    self:refreshFleetNum(fleetSp, num)

    return fleetSp
end

function towerMissionBattleDialog:refreshFleetNum(parent, num)
    if parent.numNode and tolua.cast(parent.numNode, "CCNode") then
        parent.numNode:removeFromParentAndCleanup(true)
    end
    parent.numNode = nil
    if parent.numNode == nil then
        local yDiff = 50
        local fontColorType = 1
        if G_checkIsSameString(parent.key, towerMissionVoApi:getConfig("uesrShip")) == true then
            fontColorType = 2
        elseif towerMissionVoApi:checkIsPropBuff(parent.key) == true then
            fontColorType = 3
            yDiff = 22
        end

        local numNode = G_getNumberFont(num, "towerMission_font"..fontColorType.."_")
        numNode:setAnchorPoint(ccp(0.5, 0))
        numNode:setPosition(parent:getContentSize().width / 2,parent:getContentSize().height / 2 + yDiff)
        numNode:setScale(1 / parent:getScale())
        numNode:setRotation(-parent:getRotation())
        parent:addChild(numNode)

        parent.numNode = numNode
        parent.curNum = num
    end
end

function towerMissionBattleDialog:initHero()
    if self.heroSp then
        self.heroSp:removeFromParentAndCleanup(true)
        self.heroSp = nil
    end
    self.heroSp = self:getFleetSp(towerMissionVoApi:getConfig("uesrShip"), towerMissionVoApi:getHeroInitNum(self.eid))
    self.heroPos = ccp(1, 1) -- 标记当前英雄在第几个塔的第几层 x坐标代表塔id，y坐标代表层数
    local firstRowSp = self:getTowerRowSp(self.heroPos.x, self.heroPos.y)
    if firstRowSp then
        self.heroSp:setPosition(firstRowSp:getPositionX() + cellSize.width / 2, firstRowSp:getPositionY() + cellSize.height / 2)
    end
    self.towerLayer:addChild(self.heroSp, 3)
end

function towerMissionBattleDialog:clayerTouchEvent(fn,x,y,touch)
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if fn=="began" then
        if self.touchEnable==false or self.touchRect:containsPoint(ccp(x,y))==false or self.bgLayer:isVisible()==false then
            return 0
        end
        self.isMoved=false
        if tolua.cast(touch,"CCTouch") then
            self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            if self:isTouchHero(self.firstOldPos.x, self.firstOldPos.y, touch:getLocationInView()) == true then
                self.moveType = 1 -- 准备拖拽
            end
            return 1
        end
        return 0
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        if self.moveType == 1 then -- 准备拖拽，修改英雄状态
            self.moveType = 2
            self:heroBeginMove()
        end
        if self.moveType == 2 then -- 开始拖拽
            self:heroMoving(moveDisPos)
        else -- 拖拽屏幕
            if (math.abs(moveDisPos.y)+math.abs(moveDisPos.x))<20 then
                self.isMoved=false
                do return end
            end
            local tmpPos
            if self.mapDirection==0 then
                tmpPos=ccpAdd(ccp(self.clayer:getPosition()),ccp(moveDisPos.x,0))
            else
                tmpPos=ccpAdd(ccp(self.clayer:getPosition()),ccp(0,moveDisPos.y))
            end
            self.clayer:setPosition(tmpPos)
            self:checkBound()
            self.isMoving=true
        end
        self.firstOldPos=curPos
    elseif fn=="ended" then
        if self.touchEnable==false then
            do return end
        end
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        if self.isMoving==true then
            self.isMoving=false
        end
        if self.moveType == 2 then
            self.moveType = 0
            self:heroMoveEnd(self.firstOldPos)
        end
    else -- 点击到触摸区域外
        
    end
end

-- 是否触摸英雄
function towerMissionBattleDialog:isTouchHero(x, y, tmp)
    local pos = ccp(math.floor(self.heroSp:getPositionX()+self.clayer:getPositionX()), self.heroSp:getPositionY())
    local heroRect = CCRect(pos.x - cellSize.width / 2, pos.y - cellSize.height / 2, cellSize.width, cellSize.height)
    if heroRect:containsPoint(ccp(x, y)) == true then
        return true
    else
        return false
    end
end

function towerMissionBattleDialog:placeHero(towerId, rowId)
    local targetRowSp = self:getTowerRowSp(towerId, rowId)
    if targetRowSp then
        self.heroPos.x = towerId
        self.heroPos.y = rowId
        self.heroSp:setPosition(targetRowSp:getPositionX() + cellSize.width / 2, targetRowSp:getPositionY() + cellSize.height / 2)
    end
end

-- 检测当前位置是否可以放置，可以返回地块的精灵
function towerMissionBattleDialog:checkCanPlace(targetPos)
    if self.canPlaceTb then
        for k, v in pairs(self.canPlaceTb) do
            local placePos = ccp(math.floor(v:getPositionX() + self.clayer:getPositionX()), v:getPositionY())
            local targetRect = CCRect(placePos.x, placePos.y, v:getContentSize().width, v:getContentSize().height)
            if targetRect:containsPoint(targetPos) == true then
                return v
            end
        end
    end
end

function towerMissionBattleDialog:checkIsEnd()
    if self.gameState == 0 or self.gameState == nil then
        return false
    else
        return true
    end
end

function towerMissionBattleDialog:heroBeginMove()
    self:stopHandAction()
    self.heroSp:setScale(self.heroSp:getScale() * 1.2)
    self.canPlaceTb = self:getPlaceRowSp()
    if self.canPlaceTb then
        for k, v in pairs(self.canPlaceTb) do
            if v.flagSp then
                v.flagSp:setVisible(true)
                v.flagSp:setOpacity(150)
            end
        end
    end
end

function towerMissionBattleDialog:heroMoving(targetPos)
    local tmpPos = ccpAdd(ccp(self.heroSp:getPositionX(), self.heroSp:getPositionY()), ccp(targetPos.x, targetPos.y))
    self.heroSp:setPosition(tmpPos)
end

function towerMissionBattleDialog:heroMoveEnd(targetPos)
    self.heroSp:setScale(self.heroSp:getScale() / 1.2)
    local tmpRowSp = self:checkCanPlace(targetPos)
    if tmpRowSp then
        self:placeHero(tmpRowSp.towerId, tmpRowSp.rowId)
        self:startBattle()
    else
        self:placeHero(self.heroPos.x, self.heroPos.y)
    end
    if self.canPlaceTb then
        for k, v in pairs(self.canPlaceTb) do
            if v.flagSp then
                v.flagSp:setVisible(false)
            end
        end
        self.canPlaceTb = nil
    end
end

function towerMissionBattleDialog:getHeroTower()
    return self.heroPos.x
end

function towerMissionBattleDialog:getHeroRow()
    return self.heroPos.y
end

-- 检测当前所在的塔是否通过（所有怪物被杀死）
function towerMissionBattleDialog:checkTowerPassed(towerId)
    if self.towerStateTb and self.towerStateTb[towerId] then
        for k, v in pairs(self.towerStateTb[towerId]) do
            if self:checkRowPassed(towerId, k) == false then
                return false
            end
        end
        return true
    else
        return false
    end
end

function towerMissionBattleDialog:checkRowPassed(towerId, rowId)
    if self.towerStateTb and self.towerStateTb[towerId] and self.towerStateTb[towerId][rowId] then
        if self.towerStateTb[towerId][rowId] ~= 0 then
            return false
        else
            return true
        end
    else
        return true
    end
end

-- 怪物减少
function towerMissionBattleDialog:towerRowStateChange(towerId, rowId)
    if self.towerStateTb and self.towerStateTb[towerId] and self.towerStateTb[towerId][rowId] and self.towerStateTb[towerId][rowId] > 0 then
        self.towerStateTb[towerId][rowId] = self.towerStateTb[towerId][rowId] - 1
    end
end

-- 获取当前塔的最高层数
function towerMissionBattleDialog:getCurTowerMaxRowNum()
    local curTower = self:getHeroTower()
    if self.columnCfg then
        local towerKey = self.columnCfg[curTower]
        if towerKey then
            local towerData = towerMissionVoApi:getNpcCfg(towerKey)
            return SizeOfTable(towerData)
        end
    end 
    return 0
end

-- 获取英雄可以降落的格子
function towerMissionBattleDialog:getPlaceRowSp()
    if self:checkIsEnd() == true then
        do return end
    end
    local curTower = self:getHeroTower()
    -- 当前塔的怪物是否全都消灭
    if self:checkTowerPassed(curTower) == true then
        return self:getTowerRowSp(curTower + 1)
    else
        local tb = {}
        local curTowerMaxRow = self:getCurTowerMaxRowNum()
        local curRow = self:getHeroRow()

        -- 如果当前层未消灭完，则当前层也可放置
        if self:checkRowPassed(curTower, curRow) == false then
            table.insert(tb, self:getTowerRowSp(curTower, curRow))
        end

        -- 先从当前层往上查找，需要判断是否消灭完，消灭完的不可移动
        for rowId = curRow + 1, curTowerMaxRow, 1 do
            if self:checkRowPassed(curTower, rowId) == false then
                table.insert(tb, self:getTowerRowSp(curTower, rowId))
                do break end
            end
        end

        -- 再从当前层往下查找，需要判断是否消灭完，消灭完的不可移动
        for rowId = curRow - 1, 1, -1 do
            if self:checkRowPassed(curTower, rowId) == false then
                table.insert(tb, self:getTowerRowSp(curTower, rowId))
                do break end
            end
        end
        return tb
    end
end

-- 获取塔中的层背景精灵
function towerMissionBattleDialog:getTowerRowSp(towerId, rowId)
    if towerId then
        if rowId then
            return self.towerRowTb[towerId][rowId]
        else
            if self.towerRowTb[towerId] then
                local tb = {}
                for k, v in pairs(self.towerRowTb[towerId]) do
                    table.insert(tb, v)
                end
                return tb
            end
        end
    end
end

function towerMissionBattleDialog:showFireAction(targetSp, direct, actionCallBack, npcSp)
    
    local actionSp = nil

    local function removeSelf()
        if actionSp and tolua.cast(actionSp, "CCSprite") then
            actionSp:removeFromParentAndCleanup(true)
            actionSp = nil
        end
        if actionCallBack then
            actionCallBack()
        end
    end

    local pos = ccp(targetSp:getPositionX(), targetSp:getPositionY())
    -- 英雄与敌人的格子距离
    local moveDistance = 0
    if npcSp and npcSp.cellId then
        moveDistance = npcSp.cellId - 1
    elseif targetSp.cellId then
        moveDistance = targetSp.cellId - 1
        if targetSp:getParent() then
            pos.x = targetSp:getParent():getPositionX() + (targetSp.cellId - 0.5) * cellSize.width
            pos.y = targetSp:getParent():getPositionY() + cellSize.height/2
        end
    end

    if moveDistance > 0 then
        moveDistance = moveDistance * cellSize.width
        actionSp = CCSprite:createWithSpriteFrameName("yulei.png")
        actionSp:setPosition(pos)
        actionSp:setScale(targetSp:getScale())
        actionSp:setOpacity(0)
        self.towerLayer:addChild(actionSp, 2)

        local fireParticle = CCParticleSystemQuad:create("boatImage/Wave.plist")
        fireParticle:setPositionType(kCCPositionTypeFree)
        fireParticle:setAnchorPoint(ccp(0, 0.5))
        fireParticle:setPositionX(actionSp:getContentSize().width)
        actionSp:addChild(fireParticle)

        if direct ~= 1 then
            actionSp:setFlipX(true)
            fireParticle:setPositionX(0)
        else
            moveDistance = 0 - moveDistance
        end

        -- local fireAc = G_getImageSequenceAnimate("newFire1_", 1, 20, 0.05)
        local move1 = CCMoveBy:create(0.5, ccp(moveDistance, 0))
        local fadeIn = CCFadeIn:create(0.05)
        local fadeOut = CCFadeOut:create(0.05)
        local endFunc = CCCallFunc:create(removeSelf)

        actionSp:runAction(G_getActionSequence({fadeIn, move1, fadeOut, endFunc}))

        PlayEffect(audioCfg.tank_2)
    else
        removeSelf()
    end
end

function towerMissionBattleDialog:showHitAction(targetSp, actionCallBack)
    local actionSp = CCSprite:createWithSpriteFrameName("newHitShip1_1.png")
    actionSp:setPosition(getCenterPoint(targetSp))
    actionSp:setOpacity(0)
    actionSp:setScale(1.45)
    targetSp:addChild(actionSp)

    local function removeSelf()
        if tolua.cast(actionSp, "CCSprite") then
            actionSp:removeFromParentAndCleanup(true)
            actionSp = nil
        end
        if actionCallBack then
            actionCallBack()
        end
    end

    local fireAc = G_getImageSequenceAnimate("newHitShip1_", 1, 16, 0.025)
    local fadeIn = CCFadeIn:create(0.1)
    local fadeOut = CCFadeOut:create(0.1)
    local endFunc = CCCallFunc:create(removeSelf)

    actionSp:runAction(G_getActionSequence({fadeIn, fireAc, fadeOut, endFunc}))
    PlayEffect(audioCfg.tankHit)
end

function towerMissionBattleDialog:getEnemySp(targetPos)
    local towerId = targetPos.x
    local rowId = targetPos.y
    if self:checkRowPassed(towerId, rowId) == false then
        for cellId = 1, towerMissionVoApi:getMaxCellNum(), 1 do
            if self.enemyStateTb[towerId..rowId..cellId] == 1 and self.towerEnemyTb[towerId..rowId..cellId] ~= nil then
                return self.towerEnemyTb[towerId..rowId..cellId]
            end
        end
    end
end

function towerMissionBattleDialog:heroAddNum(addNum)
    if addNum and tolua.cast(self.heroSp, "CCSprite") then
        self.heroSp.curNum = self.heroSp.curNum + addNum
        self:refreshFleetNum(self.heroSp, self.heroSp.curNum)
    end
end

function towerMissionBattleDialog:enemyDead(enemySp)
    if tolua.cast(enemySp, "CCSprite") then
        local towerId = enemySp.towerId
        local rowId = enemySp.rowId
        local cellId = enemySp.cellId
        if self.towerEnemyTb[towerId..rowId..cellId] then
            self:heroAddNum(self.towerEnemyTb[towerId..rowId..cellId].curNum)
            local function removeCallBack()
                -- 移除掉敌人精灵
                self.towerEnemyTb[towerId..rowId..cellId]:removeFromParentAndCleanup(true)
                self.towerEnemyTb[towerId..rowId..cellId] = nil
                self.enemyStateTb[towerId..rowId..cellId] = 0 -- 0=死亡 
            end
            removeCallBack()
            self:towerRowStateChange(towerId, rowId)
            -- self:showRemainsFrame(self.towerEnemyTb[towerId..rowId..cellId], removeCallBack)
        end
    end
end

function towerMissionBattleDialog:showRemainsFrame(targetSp, callBack)
    if targetSp and tolua.cast(targetSp, "CCSprite") then
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newBoatDie2.png")
        targetSp:setDisplayFrame(frame)
        local fadeOut = CCFadeOut:create(0.5)
        local backFunc = CCCallFunc:create(callBack)
        targetSp:runAction(G_getActionSequence({fadeOut, backFunc}))
    end
end

function towerMissionBattleDialog:setGameState(state)
    self.gameState = state
end

-- 检测本剧游戏是否胜利
function towerMissionBattleDialog:checkGameVictory()
    local allPassed = true
    for towerId = 1, self.towerNum, 1 do
        if self:checkTowerPassed(towerId) == false then
            allPassed = false
            do break end
        end
    end
    if allPassed == true then
        self:setGameState(1)
        self:showResult(true)
    end
    return allPassed
end

function towerMissionBattleDialog:gameOver()
    self.heroSp:removeFromParentAndCleanup(true)
    self.heroSp = nil
    self:setGameState(2)
    self:showResult(false)
end

function towerMissionBattleDialog:stopTouch()
    self.touchEnable = false
end

function towerMissionBattleDialog:openTouch()
    self.touchEnable = true
end

-- 每次击杀敌人之后调用，判断当前塔是否刚通关
function towerMissionBattleDialog:checkCurTowerPassed()
    local curTower = self:getHeroTower()
    if self:checkTowerPassed(curTower) == true then
        self:stopTouch()
        local function endHandler()
            self:openTouch()
        end
        local endFunc = CCCallFunc:create(endHandler)
        local moveAction = CCMoveTo:create(1, ccp(-(G_VisibleSizeWidth / 2 * (curTower - 1)), 0))
        self.clayer:runAction(G_getActionSequence({moveAction, endFunc}))
    end
end

-- 与敌人比拼数字
function towerMissionBattleDialog:battleWithNpc(enemySp)
    if self.heroSp.curNum > enemySp.curNum then -- 胜利
        local function fireCallBack()
            if tolua.cast(enemySp, "CCSprite") then
                local function hitCallBack()
                    self:enemyDead(enemySp)
                    if self:checkGameVictory() == false then
                        self:openTouch()
                        self:checkShowGuide()
                        self:checkCurTowerPassed()
                    end
                end
                local function showChangeHandler()
                    self:showNumChangeAction(enemySp, hitCallBack)
                end
                self:showHitAction(enemySp, showChangeHandler)
            end
        end
        self:showFireAction(self.heroSp, nil, fireCallBack, enemySp)
    else -- 失败
        local function fireCallBack()
            if tolua.cast(self.heroSp, "CCSprite") then
                local function hitCallBack()
                    self:gameOver()
                end
                self:showHitAction(self.heroSp, hitCallBack)
            end
        end
        self:showFireAction(enemySp, 1, fireCallBack)
    end
end

-- 播放数字变化动画
function towerMissionBattleDialog:showNumChangeAction(enemySp, actionCallBack)
    if enemySp and enemySp.numNode and enemySp.cellId then
        local actionTime = 0.04
        local moveDistance = (enemySp.cellId - 1)

        local numDownSp = G_addSp(enemySp.numNode, getCenterPoint(enemySp.numNode), "towerMission_num_down1.png", {anchorCcp=ccp(0.5,0.55), childNum=1})
        G_setBlendFunc(numDownSp, GL_SRC_ALPHA, GL_ONE)
        local downAction = G_getImageSequenceAnimate("towerMission_num_down", 1, 11, actionTime)

        local linePos = ccp(enemySp.numNode:getPositionX(),enemySp.numNode:getPositionY() + enemySp.numNode:getContentSize().height / 2)
        local lineMoveSp = nil

        local function moveHandler()

            if lineMoveSp then
                lineMoveSp:removeFromParentAndCleanup(true)
            end

            local numUpSp = G_addSp(self.heroSp.numNode, getCenterPoint(self.heroSp.numNode), "towerMission_num_up1.png", {anchorCcp=ccp(0.5,0.58), childNum=1})
            numUpSp:setScale(0.5)
            G_setBlendFunc(numUpSp, GL_SRC_ALPHA, GL_ONE)

            local function upHandler()
                numUpSp:removeFromParentAndCleanup(true)
                actionCallBack()
            end

            local upAction = G_getImageSequenceAnimate("towerMission_num_up", 1, 12, actionTime)
            local upFunc = CCCallFunc:create(upHandler)
            local upSeq = G_getActionSequence({upAction, upFunc})
            numUpSp:runAction(upSeq)

            local curScale = self.heroSp.numNode:getScale()

            local numScale1 = CCScaleTo:create(0.2, curScale * 1.8, curScale * 1.8)
            local numScale2 = CCScaleTo:create(0.4, curScale, 1)
            local numSeq = G_getActionSequence({numScale1, numScale2})
            self.heroSp.numNode:runAction(numSeq)
        end

        local function downHandler()

            numDownSp:removeFromParentAndCleanup(true)

            enemySp.numNode:removeFromParentAndCleanup(true)
            enemySp.numNode = nil

            lineMoveSp = G_addSp(enemySp, linePos, "towerMission_num_line1.png", {anchorCcp=ccp(1,0.5), childNum=1})
            lineMoveSp:setScaleX(moveDistance)
            lineMoveSp:setRotation(-enemySp:getRotation())
            G_setBlendFunc(lineMoveSp, GL_SRC_ALPHA, GL_ONE)
            
            local lineAction = G_getImageSequenceAnimate("towerMission_num_line", 1, 15, actionTime)
            local lineFunc = CCCallFunc:create(moveHandler)
            local lineSeq = G_getActionSequence({lineAction, lineFunc})
            lineMoveSp:runAction(lineSeq)
        end
        local downFunc = CCCallFunc:create(downHandler)
        local downSeq = G_getActionSequence({downAction, downFunc})
        numDownSp:runAction(downSeq)
        enemySp.numNode:runAction(CCScaleTo:create(actionTime * 13, 0.01, 0.01))
        enemySp:runAction(CCFadeOut:create(actionTime * 6))
    end
end

-- 吃掉道具
function towerMissionBattleDialog:dealWithProp(enemySp)
    self:enemyDead(enemySp)
    self:openTouch()
end

function towerMissionBattleDialog:startBattle()
    local enemySp = self:getEnemySp(self.heroPos)
    if enemySp then -- 找到坏人
        self:stopTouch()
        if towerMissionVoApi:checkIsNpc(enemySp.key) == true then
            self:battleWithNpc(enemySp)
        elseif towerMissionVoApi:checkIsPropBuff(enemySp.key) == true then
            self:dealWithProp(enemySp)
        end
    end
end

-- 检查滑动边缘，防止地图出界
function towerMissionBattleDialog:checkBound(pos)
    local tmpPos
    if pos==nil then
        tmpPos= ccp(self.clayer:getPosition())
    else
        tmpPos=pos
    end
    if self.mapDirection==0 then
        if tmpPos.x>0 then
            tmpPos.x=0
        elseif tmpPos.x<(G_VisibleSize.width-(self.boundingBoxWidth)) then
            tmpPos.x=G_VisibleSize.width-(self.boundingBoxWidth)
        end
    else
        if tmpPos.y>0 then
            tmpPos.y=0
        elseif tmpPos.y<(G_VisibleSize.height-(self.boundingBoxHeight)) then
            tmpPos.y=G_VisibleSize.height-(self.boundingBoxHeight)
        end
    end
    if pos==nil then
        self.clayer:setPosition(tmpPos)
    else
        return tmpPos
    end
end

function towerMissionBattleDialog:replayHandler()
    self:stopTouch()
    self.clayer:setPosition(0,0)
    self:setGameState(nil)
    self:initTower()
    self.heroSp = nil
    self.canPlaceTb = nil
    self:initHero()
    self:openTouch()
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("signAgainBtn"),28)
end

function towerMissionBattleDialog:showResult(isWin)
    local function showResultSD(noReward)
        local params = {}
        params.isWin = isWin
        local function replayFunc()
            self:replayHandler()
        end
        params.replay = replayFunc
        if noReward ~= true and isWin == true then
            params.reward = towerMissionVoApi:getStageReward(self.eid)
        end
        local function closeFunc()
            if params.reward then
                G_showRewardTip(params.reward,true,nil,nil,nil,self.bgLayer)
            end
            self:closeForSelf()
        end
        params.close = closeFunc
        towerMissionVoApi:showResultSmallDialog(self.layerNum + 1, self, params)
    end
    if isWin == true then
        towerMissionVoApi:requestFinish(showResultSD,self.eid,self.chapterId,self.stageId)
    else
        showResultSD()
    end
end

-- 显示新手引导
function towerMissionBattleDialog:checkShowGuide()
    if self.chapterId == 1 and self.stageId == 1 then
        if G_getCache("towerMissionNewGuide") ~= "1" then
            G_setCache("towerMissionNewGuide", "1")
            if self.guideStep == nil then
                self.guideStep = 1
            end
        end
        self:shwoGuide()
    end
end

function towerMissionBattleDialog:shwoGuide()
    if self.guideStep then
        local targetRowSp = self.guideStep == 1 and self:getTowerRowSp(2, 2) or self:getTowerRowSp(2, 1)
        if targetRowSp then
            local pos = ccp(targetRowSp:getPositionX() + cellSize.width / 2, targetRowSp:getPositionY() + cellSize.height / 2)
            self:guideAction(pos)
        end
        self.guideStep = self.guideStep + 1
        if self.guideStep > 2 then
            self.guideStep = nil
        end
    end
end

function towerMissionBattleDialog:guideAction(pos)
    if self.handSp == nil then
        self.handSp = CCSprite:createWithSpriteFrameName("towerMission_hand.png")
        self.handSp:setAnchorPoint(ccp(0,1))
        self.towerLayer:addChild(self.handSp, 100)
    end

    self.handSp:setPosition(self.heroSp:getPositionX(), self.heroSp:getPositionY())
    self.handSp:setVisible(true)
    self.handSp:stopAllActions()

    local move1 = CCMoveTo:create(self.guideStep == 1 and 1 or 0.5, pos)
    local function setPosHandler()
        self.handSp:setPosition(self.heroSp:getPositionX(), self.heroSp:getPositionY())
    end
    local setFunc = CCCallFunc:create(setPosHandler)
    local repeatForever = CCRepeatForever:create(G_getActionSequence({move1, setFunc}))
    self.handSp:runAction(repeatForever)
end

function towerMissionBattleDialog:stopHandAction()
    if self.handSp and tolua.cast(self.handSp, "CCSprite") then
        self.handSp:stopAllActions()
        self.handSp:setVisible(false)
    end
end

function towerMissionBattleDialog:closeForSelf()
    if self and self.parent then
        if self.parent.refreshStageSp then
            self.parent:refreshStageSp(self.stageId)
            if self.stageId < towerMissionVoApi:getMaxStageNum() then
                self.parent:refreshStageSp(self.stageId + 1)
            end
        end
        if self.parent.refreshBottomContent then
            self.parent:refreshBottomContent()
        end
        -- 刷新所有线
        if self.parent.refreshStageLineSpAll then
            self.parent:refreshStageLineSpAll()
        end
    end
    self:close()
end

function towerMissionBattleDialog:getRowStartPosY()
    if self.rowStartPosY == nil then
        -- 最大层数
        local maxRowNum = 0
        for k, v in pairs(self.columnCfg) do
            local towerData = towerMissionVoApi:getNpcCfg(v)
            local rowNum = SizeOfTable(towerData)
            if maxRowNum < rowNum then
                maxRowNum = rowNum
            end
        end
        local canPlaceY = G_VisibleSizeHeight - 320
        local rowHei = maxRowNum * cellSize.height
        self.rowStartPosY = canPlaceY/2 - rowHei/2
    end
    return self.rowStartPosY
end


function towerMissionBattleDialog:tick()
end

function towerMissionBattleDialog:resetTab()
end

function towerMissionBattleDialog:doUserHandler()
end

function towerMissionBattleDialog:initTableView()
end

function towerMissionBattleDialog:addRes(fleetKey)
    if self.addResPathTb == nil then
        self.addResPathTb = {}
    end
    local tid = tonumber(RemoveFirstChar(fleetKey))
    tid = GetTankOrderByTankId(tid)
    local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
    if self.addResPathTb[path] ~= 1 then
        G_ap(path, 1)
        self.addResPathTb[path] = 1
    end
end

function towerMissionBattleDialog:removeRes()
    if self.addResPathTb and SizeOfTable(self.addResPathTb) > 0 then
        for path, v in pairs(self.addResPathTb) do
            G_rp(path, 1)
        end
    end
end


function towerMissionBattleDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function towerMissionBattleDialog:dispose()
    
    G_displayAllCommonDialog()

    self.bgLayer = nil

    self:removeRes()

    G_rp("boatImage/pressedPkg/newBattleImage", 1)

    self = nil
end
