--地图左上角为（0,0）点
--横向坐标  1*80 3*80 5*80  7*80  (公式: 横向地块坐标索引为x   像素坐标为: (2x-1)*80 )
--纵向坐标  60    60+100  60+200  (公式: 纵向地块坐标索引为y   像素坐标为: 60+(y-1)*100)
worldScene = {
    clayer,
    btnPopLayer,
    sceneSp,
    touchEnable = true,
    touchArr = {},
    
    mapSprites = {},
    spRealSize, --世界地图小地图块的真实大小
    spSize, --小地图块的可视大小
    
    -- mapBgSprites={},
    -- spBgSize,
    
    fieldSize = CCSizeMake(100, 100),
    worldSize = CCSizeMake((2 * 601 - 1) * 80, 60 + 600 * 100),
    topGap = 110,
    bottomGap = 180,
    curShowBases = {},
    isMoved = false,
    showInfo = true,
    lastRefreshTime = 0,
    waitShowBase = false,
    writeSpriteMenu = nil,
    openCollectSpriteMenu = nil,
    islandInfoDialog = nil,
    btnTab = {},
    clickAreaAble = false,
    needFadeEffectPos = nil, --定位时需要闪烁的基地
    baseOldx,
    baseOldy,
    posTipBar,
    lastTouchDownPoint,
    hasGetDataFromServer = {},
    
    preScreenPos = nil, --之前的屏幕中心坐标
    nowScreenPos = nil, --当前的屏幕中心坐标
    worldSpBatchNode, --渲染地图小图片
    worldSpBatchNodeBg, --渲染地图小图片的背景
    cellSprites = nil, --扫描小图片
    scanLine = nil, --扫描光纤
    removeScanFlag = false, --是否可以移除扫描小图片
    removeScanRunning = false,
    -- removeScanTimer=nil, --控制移除扫描小图片的计时器
    -- runScanDelay=0, --延迟扫描动画的秒数
    
    seaSpBuff = nil, --用于提前生成所有海面小图片
    seaSpCount = 0, --记录当前海面缓存的count
    seaSpInitOk = false, --海面精灵是否初始化
    
    -- needShowIndexs=nil,  --存储需要添加的位置数据
    -- needRemoveIndexs=nil, --存储需要移除的位置数据
    -- showFrameNum=0,  --每帧添加多少个精灵
    -- showPageIndex=0,  --当前添加到第几个table
    -- showPageMax=0, --table总数
    -- showWidth=0,  --水平方向精灵数量
    -- showHeight=0,  --竖直方向精灵数量
    
    lastTouchDownPoint = ccp(0, 0),
    mapMoveDisPos = ccp(0, 0),
    startDeaccleary = false,
    
    showTankLine = {}, -- 存储行军路线的路线精灵  slotId是索引  在clayer的1000层
    showTankLineIcon = {}, -- 存储行军路线的图标精灵
    tankLineState = {}, -- 存储行军路线的状态
    tankLineIcon = {}, -- 存储行军图标精灵
    tankLineCount = 0, -- 已经显示的路线数量
    tankLineRefreshTime = 0, -- 行军路线的刷新计数器
    oneWarEventTd = nil, -- 行军事件窗口类，控制窗口数量
    tankLineDialogNum = 0, -- 控制行军事件窗口的数量
    leftTimeLbTb = {},
    
    allianceDomainLandBatchNode = nil, -- 军团领地岛屿的batchnode
    allianceDomainNamebg = {}, -- 存储所有军团领地的名字背景精灵
    allianceDomainRangeBatchNode = nil, -- 军团领地辐射范围的batchnode
    allianceDomainRangebg = {}, -- 存储所有军团领地辐射范围背景精灵
    
    minScale = 1.0,
    curScale = 1.0, --1.2,
    maxScale = 2.5,
    zoomMidPosForWorld,
    zoomMidPosForSceneSp,

    goldMineLeftTimePause = nil, -- 金矿剩余时间刷新暂停（同步数据时刷新会报错）

    plistTb = {}, -- 涂装资源
    effectPlist = {}, -- 涂装特效资源
    
    require "luascript/script/game/gamemodel/worldBases/worldBaseVo"
}

function worldScene:toPiexl(point, scale)
    if scale == nil then
        scale = 1
    end
    return ccp((2 * point.x - 1) * 80 * scale, 60 + 100 * point.y * scale)
end

function worldScene:toCellPoint(point)
    return ccp(math.ceil((point.x / 80 + 1) / 2), 600 - math.ceil((point.y - 60) / 100))
end

function worldScene:getNearPiexlPoint(point)
    if point.y <= 160 then
        point.y = 160
    end
    if point.y >= 60060 then
        point.y = 60060
    end
    
    if point.x < 80 then
        point.x = 80
    end
    
    if point.x > 95920 then
        point.x = 95920
    end
    
    local cpmin = ccp(math.floor((point.x + 80) / 160), math.floor((point.y - 60) / 100)) --基地坐标，不是像素坐标
    local cpmax = ccp(math.ceil((point.x + 80) / 160), math.ceil((point.y - 60) / 100))
    local cpmin_p = self:toPiexl(cpmin) --转像素坐标
    local cpmax_p = self:toPiexl(cpmax) --转像素坐标
    
    local resultX
    local resultY
    if math.abs(cpmin_p.x - point.x) > math.abs(cpmax_p.x - point.x) then
        resultX = cpmax.x
    else
        resultX = cpmin.x
    end
    
    if math.abs(cpmin_p.y - point.y) > math.abs(cpmax_p.y - point.y) then
        resultY = cpmax.y
    else
        resultY = cpmin.y
    end
    local resultPiexl = self:toPiexl(ccp(resultX, resultY))
    local areaX = math.ceil(resultPiexl.x / 1000)
    local areaY = math.ceil(resultPiexl.y / 1000)
    if worldBaseVoApi.allBaseByArea[areaX * 1000 + areaY] == nil then
        do
            return nil, nil
        end
    end
    
    if worldBaseVoApi.allBaseByArea[areaX * 1000 + areaY][resultX * 1000 + resultY] ~= nil then
        do
            return nil, nil
        end
    else
        do
            return resultPiexl, ccp(resultX, resultY)
        end
    end
end

function worldScene:getMinAndMaxXYByAreaID(areaID)
    
    local x, y = math.floor(areaID / 1000), areaID % 1000
    
    local pMinX, pMinY, pMaxX, pMaxY = (x - 1) * 1000, (y - 1) * 1000, x * 1000, y * 1000
    
    local minX, maxX, minY, maxY = math.ceil((pMinX + 80) / 160), math.floor((pMaxX + 80) / 160), math.ceil((pMinY - 60) / 100), math.floor((pMaxY - 60) / 100)
    
    if (pMaxX + 80) % 160 == 0 then --一个区域取最小的 不取最大的（边界问题）
        maxX = maxX - 1
    end
    
    if (pMaxY - 60) % 100 == 0 then --一个区域取最小的 不取最大的（边界问题）
        maxY = maxY - 1
    end
    
    return minX, maxX, minY, maxY
end

--convertToWorldSpace
--convertToNodeSpace
--ccpMidpoint
function worldScene:show()
    self.clayer = CCLayer:create()
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if G_isPressedPkg() == false then
        -- 静态图片叠加
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/worldMap.plist")
        self.worldSpBatchNode = CCSpriteBatchNode:create("boatImage/worldMap/worldMap.pvr.ccz")
        self.clayer:addChild(self.worldSpBatchNode)
    else
        -- 静态图片叠加
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldMap.plist")
        self.worldSpBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/worldMap.png")
        self.clayer:addChild(self.worldSpBatchNode)
    end
    
    self.allianceDomainLandBatchNode = CCSpriteBatchNode:create("public/allianceDomain/allianceDomainBuild.pvr.ccz")
    self.clayer:addChild(self.allianceDomainLandBatchNode, 1000)
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainRangeImage.plist")
    self.allianceDomainRangeBatchNode = CCSpriteBatchNode:create("public/allianceDomain/allianceDomainRangeImage.pvr.ccz")
    self.clayer:addChild(self.allianceDomainRangeBatchNode)
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/tank_slot_image.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    self.sceneSp = CCSprite:createWithSpriteFrameName("worldMap_1.png")
    -- 海面小图片真实大小
    self.spRealSize = self.sceneSp:getContentSize()
    -- 海面小图片可视大小
    self.spSize = CCSizeMake(172, 110)
    
    self.seaSpBuff = {}
    local rowNums = 7
    local columnNums = 10
    -- 初始化海面精灵
    for k = 1, rowNums * columnNums do
        local rand = math.random(1, 14)
        -- 随机第一帧
        local tmpSp = CCSprite:createWithSpriteFrameName("worldMap_"..rand..".png")
        tmpSp:setAnchorPoint(ccp(0, 0))
        tmpSp:setPosition(ccp(-999, -999))
        self.seaSpBuff[k] = tmpSp
        self.seaSpCount = self.seaSpCount + 1
        -- 图片名
        local nameStr
        -- 每一帧
        local frame
        -- 添加海水动画
        local seaArr = CCArray:create()
        -- 随机动画第一帧
        for i = rand, 14 do
            nameStr = "worldMap_"..i..".png"
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                seaArr:addObject(frame)
            end
        end
        if rand > 1 then
            for i = 1, rand - 1 do
                nameStr = "worldMap_"..i..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    seaArr:addObject(frame)
                end
            end
        end
        local animation = CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(0.1)
        local animate = CCAnimate:create(animation)
        local actionRepeat = CCRepeatForever:create(animate)
        tmpSp:runAction(actionRepeat)
    end
    -- 海面精灵初始化完成
    self.seaSpInitOk = true
    
    self.curScale = 1.0
    self.clayer:setScale(self.curScale)
    self.clayer:setTouchEnabled(true)
    self:focus(playerVoApi:getMapX(), playerVoApi:getMapY())
    sceneGame:addChild(self.clayer, 1)
    self.clayer:setTouchPriority(3)
    self.clayer:setBSwallowsTouches(false)
    
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler, false, -1, false)
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/iconLevel.plist")
    local function onMineChange(event, data)
        self:mineChange(data)
    end
    self.mineChangeListener = onMineChange
    eventDispatcher:addEventListener("worldScene.mineChange", onMineChange)
    
    local function refreshMine(event, data)
        local function refreshCallback(...)
            if self.clayer and self.refreshMine then
                self:refreshMine(data)
            end
        end
        local delay = CCDelayTime:create(5)
        local callFunc2 = CCCallFuncN:create(refreshCallback)
        local acArr = CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        self.clayer:runAction(seq)
    end
    self.mineListener = refreshMine
    eventDispatcher:addEventListener("worldScene.refreshMine", refreshMine)
    
    --CCTextureCache:sharedTextureCache():dumpCachedTextureInfo()
    if G_checkSwitchOpen("tradeWorldSkinSwitch") then
        self:initBtnPopLayer()
    end
end



function worldScene:setShow()
    --local function baseCallback()
    
    --end
    -- socketHelper:worldBaseData(baseCallback)
    if self.clayer == nil then
        self:show()
    end
    self.touchEnable = true
    self.clayer:setVisible(true)
end

function worldScene:setHide()
    if self.clayer ~= nil then
        self.touchArr = nil
        self.touchArr = {}
        self.touchEnable = false
        self.clayer:setVisible(false)
    end
end

--waitShowAction 当需要显示聚焦动画而当前又因为没有加载数据而无法显示时，就记录坐标并等待数据加载完后再次判断并进行显示
function worldScene:focus(x, y, noAction, waitShowAction)
    if self.clayer == nil then
        do return end
    end
    self.curScale = 1.0
    self.clayer:setScale(self.curScale)
    
    local mapX, mapY = x, y
    self.needFadeEffectPos = ccp(x, y)
    if waitShowAction == true and noAction ~= true then
        self.waitShowFocusCirclePos = ccp(x, y)
    end
    -- mainUI:worldLandMove(self.needFadeEffectPos)
    mainUI:directSignMove(self.needFadeEffectPos)
    local cPoint = self:toPiexl(ccp(x, y), self.curScale)
    x = cPoint.x
    y = cPoint.y
    
    local xPos = G_VisibleSize.width / 2 - x
    local yPos = y + G_VisibleSize.height / 2 - self.worldSize.height * self.curScale
    
    self.clayer:setPosition(ccp(xPos, yPos))
    self:getNeedShowSps()
    self:checkBound()
    --self:showBase()
    self.waitShowBase = true
    
    -- 军团基地不显示聚焦动画
    local baseVo = worldBaseVoApi:getBaseVo(mapX, mapY)
    if baseVo and baseVo.type == 9 then
        noAction = true
    end
    
    local foucsPosX, foucsPosY = self:twinkleOnFocus(noAction)
    if noAction ~= true then
        if foucsPosX and foucsPosY then
            self:showFocusCircle(foucsPosX, foucsPosY)
            self.waitShowFocusCirclePos = nil
        end
    end
    
    -- 获得当前屏幕位置
    self.preScreenPos = self.clayer:convertToNodeSpace(ccp(G_VisibleSize.width / 2, G_VisibleSize.height / 2))
    -- 区分首次显示
    self.preScreenPos.x = self.preScreenPos.x + 1
    self.preScreenPos.y = self.preScreenPos.y + 1
    self.nowScreenPos = self.preScreenPos
end

-- 每帧处理海面
function worldScene:getNeedShowSps()
    
    -- 判断是否已创建layer
    if self.clayer == nil then
        return
    end
    if self.seaSpInitOk == false then
        return
    end
    -- 更新当前坐标
    self.nowScreenPos = self.clayer:convertToNodeSpace(ccp(G_VisibleSize.width / 2, G_VisibleSize.height / 2))
    -- 如果新旧坐标有空的，不刷新
    if self.nowScreenPos == nil or self.preScreenPos == nil then
        return
    end
    -- 位置不变，不刷新
    if self.nowScreenPos.x == self.preScreenPos.x and self.nowScreenPos.y == self.preScreenPos.y then
        return
    end
    
    -- 更新旧位置
    self.preScreenPos = self.nowScreenPos
    -- 将math函数存到local，提高代码效率
    local mathFloor = math.floor
    -- 计算水平坐标中心点
    local xIndex = mathFloor(self.nowScreenPos.x / self.spSize.width) + 1
    -- 计算竖直坐标中心点
    local yIndex = mathFloor(self.nowScreenPos.y / self.spSize.height) + 1
    --原始代码
    local yStartIndex = yIndex - 6
    local yEndIndex = yIndex + 5
    local inTableIndex
    local needShowIndexs = {} --所有需要加载地图图片的格子
    for xv = xIndex - 2, xIndex + 2, 1 do --这个循环只限制了最小值没有限制最大值
        if xv >= 1 then
            for yv = yStartIndex, yEndIndex, 1 do
                if yv >= 0 then
                    inTableIndex = xv * 10000 + yv
                    -- 优化代码，{xv,yv}属于小table，添加的效率特别低
                    needShowIndexs[inTableIndex] = inTableIndex --{xv,yv}
                end
            end
        end
    end
    
    -- 将需要移除的精灵重新放入缓存中
    local needRemoveSp = {}
    for k, v in pairs(self.mapSprites) do
        if needShowIndexs[k] == nil then --需要移除掉了
            self.mapSprites[k]:removeFromParentAndCleanup(false)
            self.seaSpCount = self.seaSpCount + 1
            self.seaSpBuff[self.seaSpCount] = self.mapSprites[k]
            self.mapSprites[k] = nil
        end
    end
    needRemoveSp = nil
    
    -- 算出x与y的坐标
    local xv = 0
    local yv = 0
    local xDiff = (self.spRealSize.width - self.spSize.width) / 2
    local yDiff = (self.spRealSize.height - self.spSize.height) / 2
    for k, v in pairs(needShowIndexs) do
        if self.mapSprites[k] == nil then --加载地图并显示
            xv = v / 10000
            yv = v % 10000
            local seaSp = self.seaSpBuff[self.seaSpCount]
            if seaSp ~= nil then
                self.seaSpBuff[self.seaSpCount] = nil
                self.seaSpCount = self.seaSpCount - 1
                seaSp:setPosition(ccp((xv - 1) * (self.spSize.width) - xDiff, (yv - 1) * (self.spSize.height) - yDiff))
                if self.worldSpBatchNode then
                    -- 使用batchNode渲染
                    self.worldSpBatchNode:addChild(seaSp)
                else
                    self.clayer:addChild(seaSp)
                end
                self.mapSprites[k] = seaSp
            end
        end
    end
    
end

function worldScene:touchEvent(fn, x, y, touch)
    if fn == "began" then
        if self.touchEnable == false or SizeOfTable(self.touchArr) >= 2 then
            return 0
        end
        self.isMoved = false
        self.startDeaccleary = false
        self.touchArr[touch] = touch
        local touchIndex = 0
        for k, v in pairs(self.touchArr) do
            if touchIndex == 0 then
                self.firstOldPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
            else
                self.secondOldPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
            end
            touchIndex = touchIndex + 1
        end
        if touchIndex == 1 then
            self.secondOldPos = nil
            self.lastTouchDownPoint = self.firstOldPos
        end
        if SizeOfTable(self.touchArr) > 1 then
            self.multTouch = true
        else
            self.multTouch = false
        end
        return 1
    elseif fn == "moved" then
        if self.touchEnable == false then
            do
                return
            end
        end
        self.isMoved = true
        self.needFadeEffectPos = nil
        self.waitShowFocusCirclePos = nil
        self.clickAreaAble = false
        if self.multTouch == false then --单点触摸
            local curPos = CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos = ccpSub(curPos, self.firstOldPos)
            local moveDisTmp = ccpSub(curPos, self.lastTouchDownPoint)
            self.mapMoveDisPos = moveDisPos
            if (math.abs(moveDisTmp.y) + math.abs(moveDisTmp.x)) < 3 then
                self.clickAreaAble = true
                self.isMoved = false
                do
                    return
                end
            end
            -- 拖动的时候 隐藏标签信息
            -- self:dragHideInfo()
            self.autoMoveAddPos = ccp((curPos.x - self.firstOldPos.x) * 3, (curPos.y - self.firstOldPos.y) * 3)
            
            local tmpPos = ccpAdd(ccp(self.clayer:getPosition()), moveDisPos)
            self.clayer:setPosition(tmpPos)
            self.firstOldPos = curPos
            self.isMoving = true
            --self:getNeedShowSps()
            self:checkBound()
            if self.posTipBar == nil or self.posTipBar.status == 0 then
                require "luascript/script/componet/tipDialog"
                self.posTipBar = tipDialog:showTipsBar(mainUI.myUILayer, ccp(320, G_VisibleSizeHeight + 26), ccp(320, G_VisibleSizeHeight - 6 - 109), "", 80, 11, false)
            end
            local screenCenterPosInClayer = self.clayer:convertToNodeSpace(ccp(G_VisibleSize.width / 2, G_VisibleSize.height / 2))
            --local pxPos,indexPos=self:getNearPiexlPoint(screenCenterPosInClayer)
            local centerRealPos = ccp(screenCenterPosInClayer.x, self.worldSize.height - screenCenterPosInClayer.y)
            local pPos = ccp(math.floor((centerRealPos.x + 80) / 160), math.floor((centerRealPos.y - 60) / 100))
            local tipLb = tolua.cast(self.posTipBar.lable, "CCLabelTTF")
            if tipLb ~= nil then
                tipLb:setString(pPos.x..","..pPos.y)
            end
            mainUI:worldLandMove(pPos)
            mainUI:directSignMove(pPos)
        else
            -- 双点触摸
            self.zoomMidPosForSceneSp = self.clayer:convertToNodeSpace(ccpMidpoint(self.firstOldPos, self.secondOldPos))
            self.zoomMidPosForWorld = ccpMidpoint(self.firstOldPos, self.secondOldPos)
            local beforeZoomDis = ccpDistance(self.firstOldPos, self.secondOldPos)
            local pIndex = 0
            local curFirstPos
            local curSecondPos
            for k, v in pairs(self.touchArr) do
                if v == touch then
                    if pIndex == 0 then
                        curFirstPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                    else
                        curSecondPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                    end
                    do break end
                end
                pIndex = pIndex + 1
            end
            local afterZoomDis
            if curFirstPos ~= nil then
                afterZoomDis = ccpDistance(curFirstPos, self.secondOldPos)
                self.firstOldPos = curFirstPos
            elseif curSecondPos ~= nil then
                afterZoomDis = ccpDistance(self.firstOldPos, curSecondPos)
                self.secondOldPos = curSecondPos
            end
            local subDis = 0
            local sl = 1
            
            if afterZoomDis == nil or beforeZoomDis == nil then
                afterZoomDis = 0
                beforeZoomDis = 0
            end
            if afterZoomDis > beforeZoomDis then --放大
                subDis = afterZoomDis - beforeZoomDis
                sl = (subDis / 200) * 0.2
                self.curScale = math.min(self.maxScale, sl + self.clayer:getScale())
                self.clayer:setScale(self.curScale)
            else --缩小
                subDis = afterZoomDis - beforeZoomDis
                sl = (subDis / 200) * 0.2
                self.curScale = math.max(self.minScale, sl + self.clayer:getScale())
                self.clayer:setScale(self.curScale)
            end
            local newPosForSceneSpToWorld = self.clayer:convertToWorldSpace(self.zoomMidPosForSceneSp)
            local newAddPos = ccpSub(newPosForSceneSpToWorld, self.zoomMidPosForWorld)
            local newClayerPos = ccpSub(ccp(self.clayer:getPosition()), newAddPos)
            self.clayer:setPosition(newClayerPos)
            self:checkBound()
        end
    elseif fn == "ended" then
        if self.touchEnable == false then
            do
                return
            end
        end
        if self.isMoved == true then
            self.waitShowBase = true
            self.lastRefreshTime = G_getCurDeviceMillTime()
        end
        self:checkRemoveBase()
        self:checkIfHide()
        
        if self.touchArr[touch] ~= nil then
            self.touchArr[touch] = nil
            local touchIndex = 0
            for k, v in pairs(self.touchArr) do
                if touchIndex == 0 then
                    self.firstOldPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                    self.secondOldPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex = touchIndex + 1
            end
            if touchIndex == 1 then
                self.secondOldPos = nil
            end
            if SizeOfTable(self.touchArr) > 1 then
                self.multTouch = true
            else
                self.multTouch = false
            end
        end
        if self.isMoving == true then
            self.isMoving = false
            self.startDeaccleary = true
            
            -- local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
            -- tmpToPos=self:checkBound(tmpToPos)
            
            -- local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
            -- local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            -- local function callBack()
            --     self:getNeedShowSps()
            --     -- self:getNeedShowBgs()
            -- end
            -- local callFunc=CCCallFunc:create(callBack)
            -- local arr=CCArray:create()
            -- arr:addObject(cceaseOut)
            -- arr:addObject(callFunc)
            -- local seq=CCSequence:create(arr)
            -- self.clayer:runAction(seq)
            
        else --地图没有移动过
            -- deviceHelper:luaPrint("=========*******"..tostring(self.clickAreaAble))
            if self.clickAreaAble == true then
                --self.firstOldPos
                PlayEffect(audioCfg.mouseClick)
                local mapPos = self.clayer:convertToNodeSpace(self.firstOldPos)
                local realPoint = ccp(mapPos.x, self.worldSize.height - mapPos.y)
                local piexlPoint, pt = self:getNearPiexlPoint(realPoint)
                if piexlPoint ~= nil then
                    if allianceDomainVoApi:getSelectAllianceBaseFlag() == true then
                        print("mapPos=", pt.x, pt.y)
                        self:showAllianceSelectedArea(piexlPoint.x, piexlPoint.y, pt.x, pt.y)
                    else
                        if worldBaseVoApi:getBaseVo(pt.x, pt.y) == nil then
                            self:showSelectedArea(piexlPoint.x, piexlPoint.y, pt.x, pt.y)
                        end
                    end
                end
            end
        end
    else
        self.touchArr = nil
        self.touchArr = {}
    end
end

function worldScene:checkBound(pos)
    
    local clayerPos
    if pos == nil then
        clayerPos = ccp(self.clayer:getPosition())
    else
        clayerPos = pos
    end
    if clayerPos.x > 0 then
        clayerPos.x = 0
    end
    
    if clayerPos.x < (G_VisibleSize.width - self.worldSize.width * self.curScale) then
        clayerPos.x = G_VisibleSize.width - self.worldSize.width * self.curScale
    end
    
    if clayerPos.y < (G_VisibleSize.height - (self.worldSize.height * self.curScale + self.topGap)) then
        clayerPos.y = G_VisibleSize.height - (self.worldSize.height * self.curScale + self.topGap)
    end
    
    if clayerPos.y > self.bottomGap then
        clayerPos.y = self.bottomGap
    end
    if pos == nil then
        self.clayer:setPosition(clayerPos)
    else
        return clayerPos
    end
end

function worldScene:showBase(needSendRequest)
    local areaTb = {}
    local fourPoints = self:get4Points()
    for k, v in pairs(fourPoints) do
        if areaTb[v.x * 1000 + v.y] == nil and self.curShowBases[v.x * 1000 + v.y] == nil then --没有显示在地图上的，已经显示的不再进行处理
            areaTb[v.x * 1000 + v.y] = v.x * 1000 + v.y
        end
    end
    
    local needShowInMapTb = {}
    local needRequestFromServer = {}
    local haveData = nil
    local chapterGuidePosX=nil
    local chapterGuidePosY=nil
    local chapterGuideMinLv=nil
    for k, v in pairs(areaTb) do
        local tmpTb = worldBaseVoApi:getBasesByArea(k)
        if((tmpTb == nil or SizeOfTable(tmpTb) < 2) and needSendRequest == true)then
            needRequestFromServer[k] = v --需要请求服务器获取数据
        else
            needShowInMapTb[k] = tmpTb
            if tmpTb then
                for k, v in pairs(tmpTb) do --章节任务引导 jq31，34引导用坐标
                    haveData = true
                    if 0<v.type and v.type < 6 and v.oid == 0 and math.abs(playerVoApi:getMapX()-v.x) <= 5 and math.abs(playerVoApi:getMapY()-v.y) <= 5 then
                        if chapterGuideMinLv == nil or chapterGuideMinLv > v.curLv then
                            chapterGuideMinLv = v.curLv
                            chapterGuidePosX = v.x
                            chapterGuidePosY = v.y
                        end
                    end
                end
            end
        end
    end

    self:setGuidePos(chapterGuidePosX,chapterGuidePosY,haveData)

    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if needSendRequest == false and state and state ~= "false" and (taskCfg.type == "jq31" or taskCfg.type == "jq34") then
        local guidePosX,guidePosY,havedata = self:getGuidePos()
        if guidePosX then
            self:focus(guidePosX,guidePosY)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("taskGuide_lb_noMine"),30)
            chapterTaskVoApi:stopCurStep()
        end
    end
    
    
    self:realShowBase(needShowInMapTb)
    if needSendRequest == true then
        if SizeOfTable(needRequestFromServer) > 0 then
            --发送网络请求
            local retMinX, retMinY, retMaxX, retMaxY = 9999, 9999, 0, 0
            for k, v in pairs(needRequestFromServer) do
                local minX, maxX, minY, maxY = worldScene:getMinAndMaxXYByAreaID(v)
                if retMinX > minX then
                    retMinX = minX
                end
                if retMinY > minY then
                    retMinY = minY
                end
                if maxX > retMaxX then
                    retMaxX = maxX
                end
                if maxY > retMaxY then
                    retMaxY = maxY
                end
            end
            local function serverResponseHandler(fn, data)
                local retStr, retTb = base:checkServerData(data, false)
                if retTb then
                    if retTb.msg ~= "Success" then
                        return false
                    end
                    for k, v in pairs(retTb.data.map) do
                        local skinId = 0
                        local wallId = 0
                        if v[16] then
                            skinId = tonumber(v[16])
                        end
                        
                        local boomPer = 0
                        if v[20] then
                            boomPer = tonumber(v[20])
                        end

                        local omegTeamInfo = nil  -- 欧米伽小队的数据
                        if v[23] then
                            omegTeamInfo = v[23]
                        end

                        if v[25] and tonumber(v[25]) > 0 then
                            wallId = tonumber(v[25])
                        end

                        if tonumber(v[4]) == G_landType_omegaTeam then --记录欧米伽小队地块坐标
                            if self.omegaPosTb == nil then
                                self.omegaPosTb = {}
                            end
                            table.insert(self.omegaPosTb, {x = tonumber(v[2]), y = tonumber(v[3])})
                        end

                        -- 玩家被死斗的次数
                        local beDeathFightNum=0
                        if v[24] then
                            beDeathFightNum = v[24]
                        end

                        -- 玩家头像
                        local userPic = tonumber(v[12])
                        if v[26] and next(v[26]) then -- 用了带有效期的头像
                            local cd = v[26][2]
                            if cd == 0 or (cd > 0 and cd > base.serverTime) then -- 永久的
                                userPic = v[26][1]
                            end
                        end

                        -- 玩家名片
                        local userCard = nil
                        if v[27] and next(v[27]) then -- 用了带有效期的头像
                            userCard = v[27]
                        end

                        worldBaseVoApi:add(tonumber(v[1]), tonumber(v[7]), v[8], tonumber(v[4]), tonumber(v[5]), tonumber(v[2]), tonumber(v[3]), tonumber(v[10]), tonumber(v[9]), tonumber(v[11]), userPic, v[13], tonumber(v[14]), tonumber(v[15]), skinId, tonumber(v[17]), tonumber(v[18]), v[19], boomPer, v[21], v[22], omegTeamInfo, beDeathFightNum,wallId,userCard)--tonumber(v[17])存储矿点当前的经验值（用来升级）
                    end

                    -- 测试 todo --
                    -- local testData = {
                    --     b = {2, 1, "s15"},
                    --     eTs = 1706630400
                    -- }
                    -- worldBaseVoApi:add(300000, 0, 0, G_landType_omegaTeam, 10, 410, 307, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, testData)
                    -- 测试 --

                    if retTb.data.goldMineMap then
                        for k, v in pairs(retTb.data.goldMineMap) do
                            goldMineVoApi:addGoldMine(tonumber(v[1]), tonumber(v[3]), tonumber(v[2]))
                        end
                    end
                    
                    self:showBase(false)
                    self:checkRemoveBase()
                    self.clickAreaAble = true
                    if self.infoStationGoFightFun then
                        self:infoStationGoFightFun()
                    end
                end
            end
            
            local flag = worldBaseVoApi:getGoldmineFlag()
            local goldmineflag, invaderFlag
            if flag == false and base.wl == 1 and base.goldmine == 1 then
                goldmineflag = 1
            end
            if invaderVoApi and invaderVoApi:isOpen() > 0 then
                local status = invaderVoApi:getBattleStatus()
                if status == 0 or status == 1 then--准备期和保卫期
                    invaderFlag = 1
                end
            end
            socketHelper:getWorldMap(retMinX, retMinY, retMaxX, retMaxY, goldmineflag, serverResponseHandler, invaderFlag)
            --检测扫矿是否合法
            local searchFlag = worldBaseVoApi:getSearchFlag()
            if searchFlag == true then
                worldBaseVoApi:checkSaokIllegal()
                worldBaseVoApi:setSearchFlag(false)
            end
        else --不需要请求服务器
            self.clickAreaAble = true
        end
    end
end

function worldScene:setInfoStationGoFightFun(callFun)
    self.infoStationGoFightFun = callFun
end

function worldScene:setGuidePos(x,y,haveData)
    if x and y and (self.setPosTime == nil or base.serverTime - self.setPosTime > 5) then
        self.guidePosX = x
        self.guidePosY = y
        self.setPosTime = base.serverTime
    end
    self.haveData = haveData
end

function worldScene:getGuidePos()
    return self.guidePosX,self.guidePosY,self.haveData
end

function worldScene:realShowBase(dataTb, isMoveBase)
    for k, v in pairs(dataTb) do
        if self.curShowBases[k] == nil then
            self.curShowBases[k] = {}
        end
        for kk, vv in pairs(v) do
            if vv.type ~= nil then
                if self.curShowBases[k][vv.x * 1000 + vv.y] == nil then
                    
                    if vv.type == 9 and base.allianceDomainSwitch ~= 1 then
                        do return end
                    end
                    
                    local function baseClick()
                        if self.touchEnable == false then
                            do return end
                        end
                        if G_checkClickEnable() == false then
                            do return end
                        end
                        if self.isMoved == false then
                            if vv.type == 100 and invaderVoApi:checkIfInBattle() == false then
                                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("invader_beReady"), 30)
                                do return end
                            end
                            base.setWaitTime = G_getCurDeviceMillTime()
                            PlayEffect(audioCfg.mouseClick)
                            if vv.type == 9 then
                                self:clickAllianceDomain(vv)
                            else
                                if(base.landFormOpen == 1)then
                                    self:clickIslandHandler(vv)
                                else
                                    self:clickIslandHandlerOld(vv)
                                end
                            end
                        end
                    end
                    
                    -- 扫矿验证相关
                    local illegalFlag = worldBaseVoApi:isIllegalSaok()
                    if illegalFlag == true then
                        if vv.richLv then
                            vv.richLv = 0
                        end
                    end
                    
                    -- 建筑的图片名
                    local picName, skinId = worldBaseVoApi:getBasePicName(vv)
                    local wallId = worldBaseVoApi:getBaseWallId(vv)
                    -- 建筑精灵
                    local baseSp
                    if(vv.type == 7)then
                        baseSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(0, 0, 10, 10), baseClick)
                        baseSp:setContentSize(CCSizeMake(160, 100))
                        baseSp:setOpacity(0)
                        -- 图标加粒子特效
                        local rebelParticle = CCParticleSystemQuad:create("public/rebel/rebelFire.plist")
                        rebelParticle:setPositionType(kCCPositionTypeGrouped)
                        rebelParticle:setPosition(ccp(baseSp:getContentSize().width / 2, baseSp:getContentSize().height / 2 - 10))
                        baseSp:addChild(rebelParticle)
                        
                        local tankID = tonumber(RemoveFirstChar(rebelVoApi:getRebelIconTank(vv.level, vv.rebelIndex)))
                        local testTankPos = {
                            {baseSp:getContentSize().width / 2, baseSp:getContentSize().height / 2 - 5},
                            {baseSp:getContentSize().width / 2 + 10, baseSp:getContentSize().height / 2 + 29},
                        }
                        
                        for i = 1, 2 do
                            local icon = CCSprite:createWithSpriteFrameName(tankCfg[tankID].iconBig)
                            icon:setAnchorPoint(ccp(0.5, 0.5))
                            icon:setPosition(testTankPos[i][1], testTankPos[i][2])
                            baseSp:addChild(icon)
                            local scaleX = 100 / icon:getContentSize().width
                            local scaleY = 100 / icon:getContentSize().height
                            if scaleX > scaleY then
                                icon:setScale(scaleY)
                            else
                                icon:setScale(scaleX)
                            end
                        end
                    elseif vv.type == 100 then
                        if invaderVoApi:checkIfInBattle() == true then
                            baseSp = LuaCCSprite:createWithSpriteFrameName(picName, baseClick)
                        else
                            baseSp = LuaCCSprite:createWithSpriteFrameName("invader_icon.png", baseClick)--非战斗期只显示占位符
                        end
                    elseif vv.type == G_landType_YbtzMonster and vv.expireTime and vv.expireTime > base.serverTime then -- 佣兵挑战小怪 -- todo
                        baseSp = LuaCCSprite:createWithSpriteFrameName("ybtz_monster.png", baseClick)
                    elseif vv.type == G_landType_YbtzBoss and vv.expireTime and vv.expireTime > base.serverTime then -- 佣兵挑战军团boss
                        local realx, realy = self:getBaseSpRealPoint(vv, G_landType_YbtzBoss) -- 展示的位置是右下角那个坐标对应的位置
                        if realx and realy and G_checkIsSameString(vv.x, realx) and G_checkIsSameString(vv.y, realy) then
                            local cx, cy = self:toCityPiexl(realx, realy)
                            baseSp = self:createYbtzBoss(cx, cy, baseClick)
                        end
                    elseif vv.type == G_landType_acYxcb then -- 元宵城堡
                        if acYxcbVoApi and acYxcbVoApi:acIsStop() == false and vv.yxcbLandInfo and vv.yxcbLandInfo.det and vv.yxcbLandInfo.det > base.serverTime then
                            local cx, cy = self:toCityPiexl(vv.x, vv.y)
                            baseSp = self:createYxcbLand(cx, cy, baseClick)
                        end
                    elseif vv.type == G_landType_omegaTeam then -- 欧米伽小队
                        if omegaTeamVoApi:isOpen() == true then
                            -- local realx, realy = vv.x, vv.y
                            local realx, realy = self:getBaseSpRealPoint(vv, G_landType_omegaTeam)                            
                            -- boss数据格式
                            -- vv.omegaTeamInfo = {   
                            --     "b": [2, 1, "s15"],
                            --     "eTs": 1706630400
                            -- }

                            -- print("G_landType_omegaTeam、、、、、", realx, realy)
                            if realx and realy and vv.omegaTeamInfo and vv.omegaTeamInfo.b then
                                local bx, by = worldBaseVoApi:getAreaXY(realx, realy)
                                if true then
                                    local skinId = vv.omegaTeamInfo.b[3] or "s13"

                                    local cx, cy = self:toCityPiexl(realx, realy)
                                    baseSp = self:createOmegaTroops(skinId, cx, cy, baseClick)
                                    baseSp:setTouchPriority(4)

                                    local bossIconBgStr = "ProductTankDialog.png"
                                    
                                    local bgScale = 1.2
                                    local bossIconBg = G_addSp(baseSp, ccp(baseSp:getContentSize().width / 2, baseSp:getContentSize().height), bossIconBgStr, {scale=bgScale, anchorCcp=ccp(0.5, 1)})
                                    bossIconBg:setTouchPriority(5)
                                    if bossIconBg then
                                        -- boss图标
                                        local bossIcon = G_addSp(bossIconBg, ccp(G_getW(bossIconBg)/2, G_getH(bossIconBg)/2 + 10), "omg_bossIcon_1.png", {scale=1/bgScale * 0.8, anchorCcp=ccp(0.5,0.5)})
                                        bossIcon:setTouchPriority(5)
                                    end


                                    local nameStr = omegaTeamVoApi:getOmegaTeamName()
                                    local cityNameLb = GetTTFLabelWrap(nameStr, 24, CCSizeMake(250, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
                                    local tmpLb = GetTTFLabel(nameStr, 24)
                                    local realW = tmpLb:getContentSize().width
                                    if realW > cityNameLb:getContentSize().width then
                                        realW = cityNameLb:getContentSize().width
                                    end
                                    realW = realW + 40
                                    if realW < 120 then
                                        realW = 120
                                    end
                                    local realH = 36
                                    if realH < (cityNameLb:getContentSize().height + 4) then
                                        realH = cityNameLb:getContentSize().height + 4
                                    end
                                    local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png", CCRect(20, 20, 10, 10), function () end)
                                    nameBg:setAnchorPoint(ccp(0.5, 0.5))
                                    nameBg:setOpacity(255 * 0.7)
                                    nameBg:setContentSize(CCSizeMake(realW, realH))
                                    nameBg:setPosition(baseSp:getContentSize().width / 2, 40)
                                    nameBg:setTouchPriority(5)
                                    baseSp:addChild(nameBg, 2)
                                    cityNameLb:setPosition(getCenterPoint(nameBg))
                                    -- cityNameLb:setColor(G_ColorYellowPro)
                                    nameBg:addChild(cityNameLb)
                                    -- nameBg:setScale(0.7)

                                    if vv.x ~= realx and vv.y ~= realy then
                                        baseSp:setVisible(false)
                                    end
                                end
                            end
                        end
                    elseif vv.type == G_landType_acYlbd and vv.id then -- 银龙部队
                        if acYlbdVoApi then
                            local acVo = acYlbdVoApi:getAcVo()
                            if acVo and activityVoApi:isStart(acVo) == true and vv.infoStation and vv.infoStation.et and vv.infoStation.et > base.serverTime then
                                baseSp = self:createYlbdTroops(baseClick)
                            end
                        end
                    elseif vv.type==G_landType_infoStation_t1 then
                        -- local quality=vv.q
                        baseSp = LuaCCSprite:createWithSpriteFrameName("infoStation_map1.png", baseClick)--非战斗期只显示占位符
                    elseif vv.type==G_landType_infoStation_t2 then
                        baseSp = LuaCCSprite:createWithSpriteFrameName("infoStation_map2.png", baseClick)--非战斗期只显示占位符
                    elseif vv.type==G_landType_infoStation_t3 then
                        if vv.infoStation.xy and vv.infoStation.xy[1]==vv.x and vv.infoStation.xy[2]==vv.y then
                            baseSp = LuaCCSprite:createWithSpriteFrameName("infoStation_map4.png", baseClick)--非战斗期只显示占位符
                        end
                    elseif vv.type==G_landType_infoStation_t4 then
                        baseSp = LuaCCSprite:createWithSpriteFrameName("infoStation_map5.png", baseClick)
                    elseif vv.type == G_landType_acYlc_t1 or vv.type == G_landType_acYlc_t2 then
                        if vv.infoStation and vv.infoStation.oid==playerVoApi:getUid() then
                            baseSp = LuaCCSprite:createWithSpriteFrameName(picName, baseClick)
                        else
                            baseSp = nil
                        end
                    elseif vv.type == G_landType_acYlc_t3 then
                        if vv.infoStation and vv.infoStation.oid==playerVoApi:getUid() and (vv.infoStation.xy and vv.infoStation.xy[1]==vv.x and vv.infoStation.xy[2]==vv.y) then
                            baseSp = LuaCCSprite:createWithSpriteFrameName(picName, baseClick)
                        end
                    elseif picName then
                        if vv.type == 6 and picName == "world_island_6_142.png" then
                            picName = "world_island_6_132.png"
                        end
                        baseSp = LuaCCSprite:createWithSpriteFrameName(picName, baseClick)
                        if skinId == 25 then
                            baseSp:setOpacity(0)
                        end
                    end
                    if baseSp == nil then
                    else
                        if vv.type == 6 then
                            if base.baseSkinSwitch == 1 then
                                if skinId and skinId == 24 then
                                    baseSp:setScale(0.8)
                                elseif skinId and skinId == 69 then
                                    baseSp:setScale(0.7)
                                else
                                    baseSp:setScale(0.85)
                                end
                            else
                                if skinId and skinId == 24 then
                                    baseSp:setScale(0.75)
                                else
                                    baseSp:setScale(0.8)
                                end
                            end
                        elseif vv.type == 8 then
                            -- 图标加粒子特效
                            local rebelParticle = CCParticleSystemQuad:create("public/rebel/rebelFire.plist")
                            rebelParticle:setPositionType(kCCPositionTypeGrouped)
                            rebelParticle:setPosition(ccp(baseSp:getContentSize().width / 2, baseSp:getContentSize().height / 2 - 10))
                            baseSp:addChild(rebelParticle)
                            
                            local lv = vv.level
                            local scaleLevel = 0
                            if lv then
                                scaleLevel = (math.floor(lv / 10)) * 0.02 + 0.7
                            end
                            if scaleLevel > 1 then
                                scaleLevel = 1
                            end
                            baseSp:setScale(scaleLevel)
                        elseif vv.type == 9 then --军团领地
                        elseif vv.type == 100 or vv.type == G_landType_acYxcb then--入侵军 元宵城堡
                            baseSp:setScale(1)
                        elseif vv.type == G_landType_fireLand then--火焰岛
                            baseSp:setScale(0.9)
                        elseif(vv.type ~= 7)then
                            local lv = vv.level
                            local scaleLevel = 0
                            local baseScale = 0.7
                            if vv.type == G_landType_alienMoster and vv.name and string.sub(vv.name, 1, 1) == "k" then
                                baseScale = 0.8
                            end
                            if lv then
                                scaleLevel = (math.floor(lv / 10)) * 0.05 + baseScale
                            end
                            baseSp:setScale(scaleLevel)
                        end
                        baseSp:setAnchorPoint(ccp(0.5, 0.5))
                        local toLayerPoint = self:toPiexl(ccp(vv.x, vv.y))
                        if vv.type == G_landType_fireLand then--火焰岛
                            baseSp:setTouchPriority(4)
                        else
                            baseSp:setTouchPriority(5)
                        end
                        baseSp:setIsSallow(false)
                        if vv.type==G_landType_infoStation_t3 then
                            baseSp:setPosition(toLayerPoint.x+self.fieldSize.width*0.5, self.worldSize.height - toLayerPoint.y-self.fieldSize.width*0.5)
                        elseif vv.type==G_landType_acYlc_t3 then
                            baseSp:setPosition(toLayerPoint.x, self.worldSize.height - toLayerPoint.y)
                        elseif vv.type ~= G_landType_omegaTeam then
                            local realPoint = ccp(toLayerPoint.x, self.worldSize.height - toLayerPoint.y)
                            baseSp:setPosition(realPoint)
                            if vv.type == 6 then
                                if picName == "world_island_6_144.png" then
                                    local btn = G_addBtn(baseSp,1,ccp(0,0),"",picName,picName,baseClick,{anchorCcp=ccp(0,0),tag=144})
                                    btn:setOpacity(1)
                                else
                                    if baseSp:getChildByTag(144) ~= nil then
                                        baseSp:getChildByTag(144):removeFromParentAndCleanup(true)
                                    end
                                end
                            end
                        end
                        if vv.type == 9 then
                            self.allianceDomainLandBatchNode:addChild(baseSp, allianceDomainVoApi:getDomainBuildShowPriority(vv.name))
                        else
                            if self.clayer then
                                self.clayer:addChild(baseSp, 10 + vv.y)
                            end
                        end

                        if self.curShowBases[k] == nil then
                            self.curShowBases[k] = {}
                        end
                        self.curShowBases[k][vv.x * 1000 + vv.y] = baseSp

                        if self.allianceDomainNamebg[k] == nil then
                            self.allianceDomainNamebg[k] = {}
                        end
                        if(vv.type == 7)then
                            local lb = GetTTFLabel(vv.name, 20)
                            local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("BattleTankNumBg.png", CCRect(19, 10, 1, 1), function (...)end)
                            nameBg:setOpacity(200)
                            nameBg:setContentSize(CCSizeMake(lb:getContentSize().width + 20, lb:getContentSize().height + 4))
                            nameBg:setPosition(baseSp:getContentSize().width / 2, baseSp:getContentSize().height + 10)
                            baseSp:addChild(nameBg)
                            lb:setPosition(nameBg:getContentSize().width / 2, nameBg:getContentSize().height / 2)
                            nameBg:addChild(lb)
                            local middleX = baseSp:getContentSize().width / 2
                            local lvTipBg = CCSprite:createWithSpriteFrameName("rebel_levelIconBg.png")
                            lvTipBg:setAnchorPoint(ccp(1, 0.5))
                            lvTipBg:setPosition(ccp(nameBg:getPositionX() - nameBg:getContentSize().width / 2 + 10, baseSp:getContentSize().height + 10))
                            baseSp:addChild(lvTipBg, 1)
                            local lvTipLb = GetTTFLabel(vv.level, 20)
                            lvTipLb:setPosition(getCenterPoint(lvTipBg))
                            lvTipBg:addChild(lvTipLb)
                            local progressBg = CCSprite:createWithSpriteFrameName("rebel_barBg.png")
                            progressBg:setScaleX(122 / progressBg:getContentSize().width)
                            progressBg:setScaleY(1.5)
                            progressBg:setPosition(middleX, 30)
                            baseSp:addChild(progressBg)
                            local progressHp = CCSprite:createWithSpriteFrameName("rebel_bar.png")
                            progressHp:setTag(101)
                            progressHp:setAnchorPoint(ccp(0, 0.5))
                            progressHp:setScaleX(vv.hp / vv.maxHp * 120 / progressHp:getContentSize().width)
                            progressHp:setScaleY(1.5)
                            progressHp:setPosition(middleX - 60, 30)
                            baseSp:addChild(progressHp)
                            local lbHp = GetTTFLabel(G_keepNumber(vv.hp / vv.maxHp * 100, 2) .. "%", 20)
                            lbHp:setTag(103)
                            lbHp:setPosition(middleX, 30)
                            baseSp:addChild(lbHp)
                            local lbTime = GetTTFLabel(GetTimeStr(math.max(vv.ptEndTime - base.serverTime, 0)), 20)
                            lbTime:setTag(104)
                            lbTime:setOpacity(0)
                            lbTime:setPosition(middleX, 30)
                            baseSp:addChild(lbTime)
                        elseif(vv.type == 8)then
                            local middleX = baseSp:getContentSize().width / 2
                            local topY = baseSp:getContentSize().height - 10
                            local lvTipBg = CCSprite:createWithSpriteFrameName("rebel_levelIconBg.png")
                            lvTipBg:setScale(1.2)
                            lvTipBg:setAnchorPoint(ccp(1, 0.5))
                            lvTipBg:setPosition(ccp(middleX - 51, topY))
                            baseSp:addChild(lvTipBg, 1)
                            local lvTipLb = GetTTFLabel(vv.level, 20)
                            lvTipLb:setScale(0.8)
                            lvTipLb:setPosition(getCenterPoint(lvTipBg))
                            lvTipBg:addChild(lvTipLb)
                            
                            local progressBg = CCSprite:createWithSpriteFrameName("rebel_barBg.png")
                            progressBg:setScaleX(122 / progressBg:getContentSize().width)
                            progressBg:setScaleY(1.5)
                            progressBg:setPosition(middleX, topY)
                            baseSp:addChild(progressBg)
                            local progressHp = CCSprite:createWithSpriteFrameName("rebel_bar.png")
                            progressHp:setTag(101)
                            progressHp:setAnchorPoint(ccp(0, 0.5))
                            progressHp:setScaleX(vv.hp / vv.maxHp * 120 / progressHp:getContentSize().width)
                            progressHp:setScaleY(1.5)
                            progressHp:setPosition(middleX - 60, topY)
                            baseSp:addChild(progressHp)
                            local lbHp = GetTTFLabel(G_keepNumber(vv.hp / vv.maxHp * 100, 2) .. "%", 20)
                            lbHp:setTag(103)
                            lbHp:setPosition(middleX, topY)
                            baseSp:addChild(lbHp)
                            
                            local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("BattleTankNumBg.png", CCRect(19, 10, 1, 1), function (...)end)
                            nameBg:setPosition(baseSp:getContentSize().width / 2, 40)
                            baseSp:addChild(nameBg)
                            
                            local lbTime = GetTTFLabel(GetTimeStr(math.max(vv.ptEndTime - base.serverTime, 0)), 20)
                            lbTime:setTag(104)
                            lbTime:setPosition(middleX, 40)
                            baseSp:addChild(lbTime)
                            
                            nameBg:setContentSize(CCSizeMake(120, lbTime:getContentSize().height + 10))
                        elseif vv.type == 6 then --玩家基地
                            if skinId then
                                if skinId== 25 then
                                    G_getMainBuildAddSkin(skinId, baseSp ,nil, baseSp:getContentSize().width*0.5-70,baseSp:getContentSize().height*0.5-60)
                                elseif skinId== 97 then
                                    G_getMainBuildAddSkin(skinId, baseSp,nil,baseSp:getContentSize().width*0.5,baseSp:getContentSize().height*0.5,nil,true)
                                elseif skinId== 98 then
                                    G_getMainBuildAddSkin(skinId, baseSp,nil,baseSp:getContentSize().width*0.5 + 12,baseSp:getContentSize().height*0.5 - 20,nil,true)
                                elseif skinId== 99 then
                                    G_getMainBuildAddSkin(skinId, baseSp,nil,baseSp:getContentSize().width*0.5 + 12)
                                elseif skinId== 53 or skinId == 72 or skinId== 73 or skinId== 74 or skinId== 77 or skinId== 80 or skinId== 81 or skinId== 82 or skinId== 86 or skinId== 88 or skinId == 96 or skinId>= 90 then 
                                    G_getMainBuildAddSkin(skinId, baseSp,nil,nil,nil,nil,true)
                                elseif skinId== 87 then
                                    G_getMainBuildAddSkin(skinId, baseSp,nil,nil,baseSp:getContentSize().height*0.8,0.75,true)
                                elseif skinId== 89 then
                                    local skinSp=G_getMainBuildAddSkin(skinId, baseSp,nil,nil,nil,nil,true)
                                    skinSp:setScale(0.65)
                                elseif skinId== 91 then
                                    G_getMainBuildAddSkin(skinId, baseSp,nil,baseSp:getContentSize().width*0.65,baseSp:getContentSize().height*0.8,nil,true)
                                else
                                    G_getMainBuildAddSkin(skinId, baseSp)
                                end
                            end
                            if wallId then
                                local showScaleCfg = {w7=0.75, w12=0.65}
                                local showScale = showScaleCfg["w"..wallId]
                                local wallPtb = {scale1 = showScale,isWorld = true, skinId=skinId}
                                if wallId == 22  or wallId == 15 then
                                    wallPtb.childNum1 = 2
                                    wallPtb.childNum2 = -1
                                end
                                G_getMainBuildAddWall(wallId, baseSp, wallPtb)
                            end
                            local lb = GetTTFLabel((vv.name == "" and "****" or vv.name), 24)
                            lb:setAnchorPoint(ccp(0.5, 0.5))
                            if vv.allianceName ~= playerVoApi:getPlayerAname() and allianceDomainVoApi:checkOtherAllianceSignUp(vv.allianceName) == true then
                                lb:setColor(G_ColorRed)
                            end
                            local function userNameClick()
                            end
                            
                            local userNameSp = LuaCCScale9Sprite:createWithSpriteFrameName("world_scene_play_name_bkg.png", CCRect(80, 10, 1, 1), userNameClick)
                            -- userNameSp:setOpacity(200)
                            local nameSpW = math.max(G_getW(userNameSp), lb:getContentSize().width + 66)
                            userNameSp:setAnchorPoint(ccp(0.5, 0))
                            userNameSp:setPosition(ccp(baseSp:getContentSize().width / 2, 18))--baseSp:getContentSize().height-12
                            baseSp:addChild(userNameSp, 2)
                            userNameSp:setContentSize(CCSizeMake(nameSpW, 44))
                            userNameSp:addChild(lb)
                            userNameSp:setTouchPriority(10)
                            lb:setTag(1001)
                            lb:setPosition(ccp(nameSpW*0.5+18, G_getH(userNameSp)*0.5))
                            userNameSp:setTag(100)
                            userNameSp:setVisible(self.showInfo)
                            if userNameSp.setCascadeColorEnabled then
                                userNameSp:setCascadeColorEnabled(true)
                            end

                            G_addLb(userNameSp, ccp(26, G_getH(userNameSp)*0.5), vv.level, 18, {anchorCcp=ccp(0.5,0.5), tag=1002})
                            
                            if base.youhuaSwitch == 1 and base.switchBoom == 1 and vv.boomPer then
                                local per, perStr
                                if vv.oid == playerVoApi:getUid() and boomVoApi then --玩家自己
                                    per = boomVoApi:getBoomPercent() * 100
                                else
                                    per = vv.boomPer
                                end
                                -- 充值进度条
                                local noFull = per < boomVoApi.FALL_PERCENT * 100
                                if noFull then
                                    perStr = "worldBoom_barRed.png"
                                else
                                    perStr = "worldBoom_barGreen.png"
                                end
                                
                                local boomPerBg = CCSprite:createWithSpriteFrameName("worldBoom_barBg.png")
                                boomPerBg:setTag(107)
                                boomPerBg:setPosition(baseSp:getContentSize().width / 2, userNameSp:getPositionY() + userNameSp:getContentSize().height + 8)
                                baseSp:addChild(boomPerBg, 10)
                                
                                local boomPerSp = CCSprite:createWithSpriteFrameName(perStr)
                                boomPerSp:setTag(106)
                                boomPerSp:setAnchorPoint(ccp(0, 0.5))
                                boomPerSp:setPosition(boomPerBg:getPositionX() - boomPerBg:getContentSize().width / 2, boomPerBg:getPositionY())
                                baseSp:addChild(boomPerSp, 11)
                                
                                local scale = 1 - per / 100
                                if scale > 0 then
                                    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(1, 1, 1, 1), function()end)
                                    bkg:setContentSize(CCSizeMake(boomPerSp:getContentSize().width, boomPerSp:getContentSize().height))
                                    bkg:setAnchorPoint(ccp(1, 0.5))
                                    bkg:setScaleX(scale)
                                    bkg:setTag(1)
                                    bkg:setPosition(boomPerSp:getContentSize().width, boomPerSp:getContentSize().height / 2)
                                    boomPerSp:addChild(bkg)
                                end

                                boomPerBg:setVisible(per<100)
                                boomPerSp:setVisible(per<100)
                                
                            end
                            
                            local showProtectSp = false
                            if vv.oid == playerVoApi:getUid() then --玩家自己
                                if playerVoApi:getProtectEndTime() > base.serverTime then
                                    showProtectSp = true
                                end
                                if skinId==25 then
                                    print("per, perStr====",per, perStr,playerVoApi:getProtectEndTime(),base.serverTime,showProtectSp)
                                end
                            else
                                if vv.ptEndTime > base.serverTime then
                                    showProtectSp = true
                                end
                            end
                            if showProtectSp == true then
                                local protectedSp = CCSprite:createWithSpriteFrameName("ShieldingShape_new.png")
                                protectedSp:setAnchorPoint(ccp(0.5, 0.5))
                                protectedSp:setPosition(ccp(baseSp:getContentSize().width / 2, baseSp:getContentSize().height / 2 + 8))
                                baseSp:addChild(protectedSp, 1)
                                protectedSp:setTag(102)
                                protectedSp:setScale(0.9)
                                
                                -- 大号，需要检测是否报名海域战争，如果可被打飞，则保护罩为红色（失效）
                                if allianceDomainVoApi:checkUserCanAttackFly(vv.level, vv.allianceName, vv.x, vv.y) == true then
                                    protectedSp:setColor(G_ColorRed)
                                end
                            end
                            
                            local allianceSp, allianceIcon = nil, nil
                            local allianceSpPosX, allianceSpPosY = userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, userNameSp:getPositionY() + userNameSp:getContentSize().height / 2 - 4
                            if allianceVoApi:getSelfAlliance() ~= nil and vv.allianceName == allianceVoApi:getSelfAlliance().name then
                                if(base.allianceFlagSwitch == 1)then
                                    
                                    allianceSp, allianceIcon = allianceFlagVoApi:getCurFlagAndIcon()
                                    local allianceSpBefore = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
                                    allianceSp:setScale(allianceSpBefore:getContentSize().width / allianceSp:getContentSize().width)
                                    allianceSp:setAnchorPoint(ccp(1, 0.5))
                                    allianceSp:setPosition(ccp(allianceSpPosX, allianceSpPosY))
                                    
                                    allianceIcon:setAnchorPoint(ccp(0.5, 0.5))
                                    allianceIcon:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height / 2 + 15)
                                    allianceSp:addChild(allianceIcon, 1)
                                    
                                    local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
                                    pole:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height + 12)
                                    pole:setAnchorPoint(ccp(0.5, 1))
                                    allianceSp:addChild(pole, -1)
                                    
                                    baseSp:addChild(allianceSp, 2)
                                    allianceSp:setTag(103)
                                else
                                    allianceSp = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
                                    allianceSp:setAnchorPoint(ccp(1, 0.5))
                                    allianceSp:setPosition(ccp(userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, userNameSp:getPositionY() + userNameSp:getContentSize().height / 2))
                                    baseSp:addChild(allianceSp)
                                    allianceSp:setTag(103)
                                end
                                
                            elseif base.allianceFlagSwitch == 1 and vv.allianceName and tostring(vv.allianceName) ~= "0" and tostring(vv.allianceName) ~= "" and vv.allianceName ~= getlocal("alliance_info_content") then
                                if vv.allianceFlag ~= nil and SizeOfTable(vv.allianceFlag) == SizeOfTable(allianceFlagCfg.list) then
                                    allianceSp, allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(vv.allianceFlag[1], vv.allianceFlag[2], vv.allianceFlag[3], vv.allianceFlag[4])
                                else
                                    local flagTb = allianceFlagVoApi:getDefaultFlag(vv.allianceName or "")
                                    allianceSp, allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(flagTb[1], flagTb[2], flagTb[3], flagTb[4])
                                end
                                local allianceSpBefore = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
                                allianceSp:setScale(allianceSpBefore:getContentSize().width / allianceSp:getContentSize().width)
                                allianceSp:setAnchorPoint(ccp(1, 0.5))
                                allianceSp:setPosition(ccp(allianceSpPosX, allianceSpPosY))
                                allianceIcon:setAnchorPoint(ccp(0.5, 0.5))
                                allianceIcon:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height / 2 + 15)
                                allianceSp:addChild(allianceIcon, 1)
                                local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
                                pole:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height + 12)
                                pole:setAnchorPoint(ccp(0.5, 1))
                                allianceSp:addChild(pole, -1)
                                baseSp:addChild(allianceSp, 2)
                                allianceSp:setTag(103)
                            end
                            local isShow = true
                            if self.showInfo ~= nil then
                                isShow = self.showInfo
                            end
                            if allianceSp then
                                allianceSp:setVisible(isShow)
                            end
                        elseif vv.type == 9 then --军团领地 建筑特殊化处理
                            
                            if vv.name == "b2" or vv.name == "b5" or vv.name == "b8" then
                                baseSp:setFlipX(true)
                            end
                            -- 大于0级  显示建筑
                            if vv.level > 0 then
                                local xDiff, yDiff = allianceDomainVoApi:getAllianceBuildPosDiff(vv.name)
                                local buildPicName = worldBaseVoApi:getAllianceBaseBuildName(vv.name)
                                if allianceDomainVoApi:checkIsDomainWarStart() == true then
                                    buildPicName = worldBaseVoApi:getAllianceBaseBuildName(vv.name, vv.id)
                                end
                                local buildSp = LuaCCSprite:createWithSpriteFrameName(buildPicName, baseClick)
                                if buildSp then
                                    buildSp:setPosition(ccp(baseSp:getContentSize().width / 2 + xDiff, baseSp:getContentSize().height / 2 + yDiff))
                                    buildSp:setTouchPriority(4)
                                    buildSp:setTag(3058)
                                    baseSp:addChild(buildSp, 1)
                                    
                                    local adBuildId = tonumber(RemoveFirstChar(vv.name))
                                    if allianceDomainVoApi:getBuildStatusOfWar(vv.id) == 0 and adBuildId ~= nil and adBuildId < 6 then
                                        local actionSp = CCSprite:createWithSpriteFrameName("ad_build_"..adBuildId.."_1.png")
                                        if actionSp then
                                            actionSp:setPosition(ccp(buildSp:getContentSize().width / 2, buildSp:getContentSize().height / 2))
                                            buildSp:addChild(actionSp, 2)
                                            local pzArr = CCArray:create()
                                            local endIndex = 4
                                            if vv.name == "b4" or vv.name == "b5" then
                                                endIndex = 10
                                            end
                                            for kk = 1, endIndex do
                                                local nameStr = "ad_build_"..adBuildId.."_"..kk..".png"
                                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                                if frame then
                                                    pzArr:addObject(frame)
                                                end
                                            end
                                            local animation = CCAnimation:createWithSpriteFrames(pzArr)
                                            animation:setDelayPerUnit(0.3)
                                            local animate = CCAnimate:create(animation)
                                            local repeatEver
                                            if vv.name == "b1" or vv.name == "b3" then
                                                local seq = CCSequence:createWithTwoActions(animate, animate:reverse())
                                                repeatEver = CCRepeatForever:create(seq)
                                            else
                                                repeatEver = CCRepeatForever:create(animate)
                                            end
                                            actionSp:runAction(repeatEver)
                                        end
                                        -- 添加着火动画
                                    elseif allianceDomainVoApi:checkIsDomainWarStart() == true and allianceDomainVoApi:checkBuildCanBattle(vv.name) == true and allianceDomainVoApi:getBuildStatusOfWar(vv.id) == 1 then
                                        local firePos = allianceDomainVoApi:getFireSpPos(vv.name)
                                        local fireCount = 1
                                        if vv.name == "b1" then
                                            fireCount = 2
                                        end
                                        for addIdx = 1, fireCount do
                                            local fireSp = CCSprite:createWithSpriteFrameName("ad_build_fire_1.png")
                                            fireSp:setAnchorPoint(ccp(0.5, 0))
                                            fireSp:setPosition(buildSp:getContentSize().width / 2 + firePos[addIdx].x, buildSp:getContentSize().height / 2 + firePos[addIdx].y)
                                            if addIdx == 2 then
                                                fireSp:setScale(0.7)
                                            end
                                            buildSp:addChild(fireSp)
                                            local pzArr = CCArray:create()
                                            -- 随机动画第一帧
                                            local randIdx = math.random(1, 8)
                                            for i = randIdx, 8 do
                                                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ad_build_fire_"..i..".png")
                                                if frame then
                                                    pzArr:addObject(frame)
                                                end
                                            end
                                            if randIdx > 1 then
                                                for i = 1, randIdx - 1 do
                                                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ad_build_fire_"..i..".png")
                                                    if frame then
                                                        pzArr:addObject(frame)
                                                    end
                                                end
                                            end
                                            local animation = CCAnimation:createWithSpriteFrames(pzArr)
                                            animation:setDelayPerUnit(0.1)
                                            local animate = CCAnimate:create(animation)
                                            local repeatEver = CCRepeatForever:create(animate)
                                            fireSp:runAction(repeatEver)
                                        end
                                    end
                                    if allianceDomainVoApi:checkIsDomainWarStart() == true then
                                        -- 不参加海域战争的建筑需要加保护罩
                                        if allianceDomainVoApi:checkOtherAllianceSignUp(vv.allianceName) == false or allianceDomainVoApi:checkBuildCanBattle(vv.name) == false then
                                            local domainProtectSp = CCSprite:createWithSpriteFrameName("ad_build_protect.png")
                                            local domainProtectDiff, domainProtectScale = allianceDomainVoApi:getDomainBuildProtectInfo(vv.name)
                                            domainProtectSp:setPosition(buildSp:getContentSize().width / 2 + domainProtectDiff.x, buildSp:getContentSize().height / 2 + domainProtectDiff.y)
                                            domainProtectSp:setScale(domainProtectScale)
                                            buildSp:addChild(domainProtectSp, 2)
                                        elseif vv.oid == playerVoApi:getPlayerAid() then
                                            if allianceDomainVoApi:getBuildStatusOfWar(vv.id) ~= 2 then
                                                if allianceDomainVoApi:checkBuildHasEnemy(vv.name) == true then
                                                    local enemyIcon = CCSprite:createWithSpriteFrameName("ad_enemy_comming.png")
                                                    enemyIcon:setScale(40 / enemyIcon:getContentSize().height)
                                                    enemyIcon:setAnchorPoint(ccp(0.5, 0.5))
                                                    enemyIcon:setTag(3059)
                                                    enemyIcon:setPosition(buildSp:getContentSize().width / 2, buildSp:getContentSize().height / 2)
                                                    buildSp:addChild(enemyIcon)
                                                end
                                            end
                                        end
                                        if allianceDomainVoApi:getBuildStatusOfWar(vv.id) ~= 2 and allianceDomainVoApi:checkBuildOccupyBySelf(vv.x, vv.y) == true then
                                            local iconPosX, iconPosY = allianceDomainVoApi:getDefenseIconPos(vv.name)
                                            local defenseIcon = CCSprite:createWithSpriteFrameName("ad_troop_denfense.png")
                                            defenseIcon:setAnchorPoint(ccp(0.5, 0))
                                            defenseIcon:setTag(3060)
                                            defenseIcon:setPosition(buildSp:getContentSize().width / 2 + iconPosX, buildSp:getContentSize().height + iconPosY)
                                            buildSp:addChild(defenseIcon)
                                        end
                                    end
                                end
                            else
                                if vv.oid == playerVoApi:getPlayerAid() then
                                    local adBuildStatus = allianceDomainVoApi:getBuildingStatus(vv.name)
                                    local xDiff, yDiff = allianceDomainVoApi:getAllianceBuildPosDiff(vv.name, adBuildStatus)
                                    if adBuildStatus == 2 then -- 可升级
                                    elseif adBuildStatus == 1 then -- 可建造
                                        local buildSp = CCSprite:createWithSpriteFrameName(worldBaseVoApi:getAllianceBaseBuildName(vv.name))
                                        buildSp:setPosition(ccp(baseSp:getContentSize().width / 2 + xDiff, baseSp:getContentSize().height / 2 + yDiff))
                                        baseSp:addChild(buildSp)
                                        buildSp:setColor(ccc3(255, 255, 255))
                                        buildSp:setOpacity(130)
                                    elseif vv.name ~= "b6" and vv.name ~= "b7" and vv.name ~= "b8" and vv.name ~= "b9" then -- 锁定或未开放
                                        local lockIcon = CCSprite:createWithSpriteFrameName("ad_build_lock.png")
                                        lockIcon:setPosition(ccp(baseSp:getContentSize().width / 2 + xDiff, baseSp:getContentSize().height / 2 + yDiff))
                                        lockIcon:setScale(0.8)
                                        baseSp:addChild(lockIcon)
                                    end
                                end
                            end
                            
                            -- 中心基地需要显示军团名称
                            if vv.name == "b1" then
                                if self.allianceDomainNamebg[k][vv.x * 1000 + vv.y] == nil then
                                    local lb = GetTTFLabel((vv.allianceName == "" and "****" or "LV."..vv.level.." "..vv.allianceName), 25)
                                    if vv.oid ~= playerVoApi:getPlayerAid() and allianceDomainVoApi:checkOtherAllianceSignUp(vv.allianceName) == true then
                                        lb:setColor(G_ColorRed)
                                    end
                                    
                                    local userNameSp = LuaCCScale9Sprite:createWithSpriteFrameName("BattleTankNumBg.png", CCRect(19, 10, 1, 1), function()end)
                                    userNameSp:setContentSize(CCSizeMake(lb:getContentSize().width + 15, lb:getContentSize().height + 4))
                                    userNameSp:setOpacity(200)
                                    userNameSp:setAnchorPoint(ccp(0.5, 0.5))
                                    userNameSp:setPosition(ccp(baseSp:getPositionX(), baseSp:getPositionY() + baseSp:getContentSize().height / 2 + 40))
                                    userNameSp:addChild(lb)
                                    userNameSp:setVisible(self.showInfo)
                                    
                                    lb:setAnchorPoint(ccp(0.5, 0.5))
                                    lb:setTag(1001)
                                    lb:setPosition(ccp(userNameSp:getContentSize().width / 2, userNameSp:getContentSize().height / 2))
                                    self.clayer:addChild(userNameSp, 1001)
                                    
                                    self.allianceDomainNamebg[k][vv.x * 1000 + vv.y] = userNameSp
                                else
                                    self.allianceDomainNamebg[k][vv.x * 1000 + vv.y]:setVisible(true)
                                end
                                if base.allianceDomainWar == 1 or (base.allianceDomainWar ~= 1 and tonumber(vv.oid) == tonumber(playerVoApi:getPlayerAid())) then
                                    -- 显示军团海域辐射范围
                                    local range = allianceBuid.buildValue[1].range[vv.level] or 5
                                    self:showAllianceDomainRange(vv.x, vv.y, range, tonumber(vv.oid) == tonumber(playerVoApi:getPlayerAid()), vv.allianceName)
                                end
                            end
                        elseif vv.type == 100 then--入侵军
                            if invaderVoApi:checkIfInBattle() == true then
                                local lb = GetTTFLabel((vv.name == "" and "****" or getlocal("invader_difficult2", {vv.level}) .. " "..vv.name), 22)
                                lb:setAnchorPoint(ccp(0.5, 0.5))
                                local function userNameClick()
                                end
                                local userNameSp = LuaCCScale9Sprite:createWithSpriteFrameName("BattleTankNumBg.png", CCRect(19, 10, 1, 1), userNameClick)
                                userNameSp:setOpacity(200)
                                userNameSp:setAnchorPoint(ccp(0.5, 0.5))
                                userNameSp:setPosition(ccp(baseSp:getContentSize().width / 2, baseSp:getContentSize().height - 12))
                                baseSp:addChild(userNameSp)
                                userNameSp:setContentSize(CCSizeMake(lb:getContentSize().width + 15, lb:getContentSize().height + 4))
                                userNameSp:addChild(lb)
                                userNameSp:setTouchPriority(10)
                                lb:setTag(1001)
                                lb:setPosition(ccp(userNameSp:getContentSize().width / 2, userNameSp:getContentSize().height / 2))
                                userNameSp:setTag(100)
                                userNameSp:setVisible(self.showInfo)
                                if userNameSp.setCascadeColorEnabled then
                                    userNameSp:setCascadeColorEnabled(true)
                                end
                            end
                        elseif vv.type==G_landType_fireLand then -- 火焰岛 显示基地动画
                            fireLandVoApi:addActionToLandSp(baseSp)
                        elseif vv.type == G_landType_omegaTeam then
                        elseif vv.type == G_landType_acYlbd then -- 银龙部队
                            if vv.infoStation and vv.infoStation.lv and vv.infoStation.lv > 0 then
                                local middleX = baseSp:getContentSize().width / 2
                                local lvTipBg = CCSprite:createWithSpriteFrameName("rebel_levelIconBg.png")
                                lvTipBg:setAnchorPoint(ccp(0.5, 0.5))
                                lvTipBg:setPosition(getCenterPoint(baseSp))
                                baseSp:addChild(lvTipBg, 1)
    
                                local lvTipLb = GetTTFLabel(vv.infoStation.lv, 20)
                                lvTipLb:setPosition(getCenterPoint(lvTipBg))
                                lvTipBg:addChild(lvTipLb)
                            end
                        elseif vv.type == G_landType_YbtzMonster then -- 佣兵挑战小怪
                            if vv.infoStation and vv.infoStation.id and vv.infoStation.g and vv.infoStation.id > 0 then
                                local q = ybtzVoApi:getGradeQualityIdx(vv.infoStation.g)

                                local middleX = baseSp:getContentSize().width / 2
                                local lvTipBg = CCSprite:createWithSpriteFrameName("ybtz_mapLvBg"..q..".png")
                                lvTipBg:setAnchorPoint(ccp(0.5, 0.5))
                                lvTipBg:setPosition(ccp(G_getW(baseSp)/2, 15))
                                baseSp:addChild(lvTipBg, 1)
    
                                local lvTipLb = GetTTFLabel(G_LV()..vv.infoStation.id, 20)
                                lvTipLb:setPosition(getCenterPoint(lvTipBg))
                                lvTipBg:addChild(lvTipLb)
                            end
                        elseif vv.type == G_landType_acYxcb then -- 元宵城堡

                            local nameBgSp = G_addSp(baseSp, ccp(G_getW(baseSp)/2, 10), "newUI_label_blackBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

                            G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2,G_getH(nameBgSp)/2), vv.name, G_getLS(20,16), 170, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                        elseif vv.type == G_landType_YbtzBoss then -- 佣兵挑战boss
                        elseif vv.type == G_landType_infoStation_t1 or vv.type == G_landType_infoStation_t2 or vv.type == G_landType_infoStation_t3 or vv.type == G_landType_infoStation_t4 or vv.type == G_landType_acYlc_t1 or vv.type == G_landType_acYlc_t2 or vv.type == G_landType_acYlc_t3 then

                        else
                            self:baseShowLvTip(baseSp, vv)
                        end
                        if baseSp.setCascadeColorEnabled then
                            baseSp:setCascadeColorEnabled(true)
                            if vv.type == 6 and skinId and skinId == 25 then

                            else
                                baseSp:setOpacity(0)
                            end
                            local rdtime = math.random(1, 9) * 0.05
                            local fadeto = CCFadeTo:create(0.5 + rdtime, 255)
                            if vv.type == 6 and skinId and skinId == 25 then

                            else
                                baseSp:runAction(fadeto)
                            end
                        end
                        if vv.type == G_landType_alienMoster then
                            self:addSmallMoveAction(baseSp)
                        end
                    end
                    
                else
                    if vv.type ~= 6 and vv.type ~= 7 and vv.type ~= 8 and vv.type ~= 9 and vv.type ~= 100 and vv.type ~= G_landType_omegaTeam and vv.type~=G_landType_infoStation_t1 and vv.type~=G_landType_infoStation_t2 and vv.type~=G_landType_infoStation_t3 and vv.type~=G_landType_infoStation_t4 and vv.type ~= G_landType_acYlc_t1 and vv.type ~= G_landType_acYlc_t2 and vv.type ~= G_landType_acYlc_t3 and vv.type ~= G_landType_acYlbd and vv.type ~= G_landType_YbtzMonster and vv.type ~= G_landType_YbtzBoss and vv.type ~= G_landType_acYxcb then
                        self:baseShowLvTip(self.curShowBases[k][vv.x * 1000 + vv.y], vv)
                    end
                end
            end
        end
    end
    if self.waitShowFocusCirclePos ~= nil then
        self:showFocusCircle()
    end
    self:checkIfHide()
end

function worldScene:clickIslandHandler(islandData,layerNum)
    -- 获取据点数据
    local island = islandData
    if island.type >= 1 and island.type <= 6 then
        -- 记录用户点击过的据点（包括6种类型）
        require "luascript/script/game/gamemodel/clickRecord/clickRecordVoApi"
        clickRecordVoApi:addClickRecord(island)
    end
    local islandType
    if island.type == 6 then
        if island.oid == playerVoApi:getUid() then
            islandType = 1
        else
            islandType = 2
        end
    elseif(island.type == 7)then
        local function showDialog()
            require "luascript/script/game/scene/gamedialog/worldRebelSmallDialog"
            local sd = worldRebelSmallDialog:new(island)
            sd:init(layerNum or 3)
        end
        rebelVoApi:rebelGet(showDialog, 1)
        do return end
    elseif(island.type == 8)then
        require "luascript/script/game/scene/gamedialog/heroDialog/heroTrialSmallDialog"
        local sd = heroTrialSmallDialog:new(island)
        sd:init(3)
        do return end
    elseif island.type == 100 then
        local function showInfo()
            local newIsLand = worldBaseVoApi:getBaseVo(island.x, island.y)
            if newIsLand then
                worldBaseVoApi:showWorldBaseSD(3, 4, newIsLand)
            end
        end
        invaderVoApi:getInvaderInfoNow(island.oid, showInfo)
        do return end
    elseif(island.type == G_landType_alienMoster)then -- 异星巨兽
        alienMonsterVoApi:showMonsterInfoSmallDialog(layerNum or 3, self, island)
        do return end
    elseif(island.type == G_landType_fireLand)then -- 火焰岛
        fireLandVoApi:showFireLandSmallDialog(3, self, island)
        do return end
    elseif (island.type == G_landType_omegaTeam) then -- 欧米伽小队
        if omegaTeamVoApi:isCanEnter(true) == true then
            if base.serverTime >= island.omegaTeamInfo.eTs then -- boss过期，不能攻打
                G_showTipsDialog(getlocal("backstage65021"))
            else
                omegaTeamVoApi:showOmegaTeamMainDialog(island, 3)
            end
        end
        do return end
    elseif island.type==G_landType_infoStation_t1 or island.type==G_landType_infoStation_t2 or island.type==G_landType_infoStation_t3 or island.type==G_landType_infoStation_t4 then
        if island.infoStation.oid==playerVoApi:getUid() then
            infoStationVoApi:showMapInfo(3, island.infoStation.idx, island)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("infostation_island_tips"),30)
        end
        do return end
    elseif island.type==G_landType_acYlc_t1 or island.type==G_landType_acYlc_t2 then
        if island.infoStation.oid==playerVoApi:getUid() then
            if acYlcVoApi and acYlcVoApi:acIsStop() == false then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYlcTaskSD"
                local sd=acYlcTaskSD:new()
                sd:init(3, nil, island.infoStation.nid,island)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("infostation_island_tips"),30)
        end
        do return end
    elseif island.type==G_landType_acYlc_t3 then
        if island.infoStation.oid==playerVoApi:getUid() then
            if acYlcVoApi and acYlcVoApi:acIsStop() == false then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYlcBossSD"
                local sd=acYlcBossSD:new()
                sd:init(3, nil, island.infoStation.nid,island)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("infostation_island_tips"),30)
        end
        do return end
    elseif island.type == G_landType_acYlbd then
        local acVo = acYlbdVoApi:getAcVo()
        if acVo and activityVoApi:isStart(acVo) == true then
            local finderAid = island.infoStation.aid -- 发现者的军团id
            local selfAid = nil
            local selfAlliance = allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.aid then
                selfAid = selfAlliance.aid
            end
    
            if selfAid == nil then
                G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
                do return end
            elseif selfAid then
                if G_checkIsSameString(selfAid, finderAid) == false then -- 不是同一个军团的
                    G_showTipsDialog(getlocal("ac_ylbd_tips_canNotAttack"))
                    do return end    
                end
            end
            acYlbdVoApi:showBossInfoSD(3, island)
        end
        do return end
    elseif (island.type == G_landType_YbtzMonster) then -- 佣兵挑战小怪
        ybtzVoApi:showMonsterInfo(3, island)
        do return end
    elseif (island.type == G_landType_YbtzBoss) then -- 佣兵挑战军团怪
        ybtzVoApi:showBossInfo(3, island)
        do return end
    elseif (island.type == G_landType_acYxcb) then -- 元宵城堡
        if acYxcbVoApi then
            acYxcbVoApi:clickBuildHandler(3,self,island)
        end
        do return end
    else
        islandType = 3
    end
    return worldBaseVoApi:showWorldBaseSD(layerNum or 3, islandType, island)
end

function worldScene:clickIslandHandlerOld(islandData)
    -- 获取据点数据
    local island = islandData
    if island.type >= 1 and island.type <= 6 then
        -- 记录用户点击过的据点（包括6种类型）
        require "luascript/script/game/gamemodel/clickRecord/clickRecordVoApi"
        clickRecordVoApi:addClickRecord(island)
    end
    local islandType
    if island.type == 6 then
        if island.oid == playerVoApi:getUid() then
            islandType = 1
        else
            islandType = 2
        end
    elseif(island.type == 7)then
        local function showDialog()
            require "luascript/script/game/scene/gamedialog/worldRebelSmallDialog"
            local sd = worldRebelSmallDialog:new(island)
            sd:init(3)
        end
        rebelVoApi:rebelGet(showDialog, 1)
        do return end
    elseif(island.type == 8)then
        require "luascript/script/game/scene/gamedialog/heroDialog/heroTrialSmallDialog"
        local sd = heroTrialSmallDialog:new(island)
        sd:init(3)
        do return end
    else
        islandType = 3
    end
    local bookmarkTypeTab = {0, 0, 0}
    local function writeHandler(tag, object)
        if island.type ~= 6 then
            do return end
        end
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        local target = island.name
        local lyNum = 4
        require "luascript/script/game/scene/gamedialog/emailDetailDialog"
        local td = emailDetailDialog:new(lyNum, nil, nil, target)--这里没有传邮件的接受者iD，后端没返回
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("email_write"), false, lyNum)
        sceneGame:addChild(dialog, lyNum)
        PlayEffect(audioCfg.mouseClick)
    end
    local writeBtn = GetButtonItem("worldBtnModify.png", "worldBtnModify_Down.png", "worldBtnModify_Down.png", writeHandler, nil, nil, nil)
    local writeSpriteMenu = CCMenu:createWithItem(writeBtn)
    writeSpriteMenu:setAnchorPoint(ccp(1, 0))
    writeSpriteMenu:setPosition(ccp(480, 280))
    writeSpriteMenu:setTouchPriority(-4)
    
    local function openCollectHandler(tag, object)
        PlayEffect(audioCfg.mouseClick)
        if self.islandInfoDialog then
            self.islandInfoDialog.dialogLayer:setVisible(false)
            self.islandInfoDialog:close()
            self.islandInfoDialog = nil
        end
        local function operateHandler(tag1, object)
            PlayEffect(audioCfg.mouseClick)
            local selectIndex = self.btnTab[tag1]:getSelectedIndex()
            if selectIndex == 1 then
                bookmarkType = tag1
            else
                bookmarkType = 0
            end
            bookmarkTypeTab[tag1] = bookmarkType
        end
        
        self.btnTab = {}
        local tabBtn = CCMenu:create()
        for i = 1, 3 do
            local height = 0
            local tabBtnItem
            if i == 1 then
                local selectSp1 = CCSprite:createWithSpriteFrameName("worldBtnSelf.png")
                local selectSp2 = CCSprite:createWithSpriteFrameName("worldBtnSelf.png")
                local menuItemSp1 = CCMenuItemSprite:create(selectSp1, selectSp2)
                local selectSp3 = CCSprite:createWithSpriteFrameName("worldBtnSelf_Down.png")
                local selectSp4 = CCSprite:createWithSpriteFrameName("worldBtnSelf_Down.png")
                local menuItemSp2 = CCMenuItemSprite:create(selectSp3, selectSp4)
                tabBtnItem = CCMenuItemToggle:create(menuItemSp1)
                tabBtnItem:addSubItem(menuItemSp2)
                tabBtnItem:setPosition(0, height)
            elseif i == 2 then
                local btnStr = "worldBtnEnemy.png"
                local btnDownStr = "worldBtnEnemy_Down.png"
                if G_getBHVersion() == 2 then
                    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
                    btnStr = "worldBtnEnemy_banhao.png"
                    btnDownStr = "worldBtnEnemy_Down_banhao.png"
                end
                local selectSp1 = CCSprite:createWithSpriteFrameName(btnStr)
                local selectSp2 = CCSprite:createWithSpriteFrameName(btnStr)
                local menuItemSp1 = CCMenuItemSprite:create(selectSp1, selectSp2)
                local selectSp3 = CCSprite:createWithSpriteFrameName(btnDownStr)
                local selectSp4 = CCSprite:createWithSpriteFrameName(btnDownStr)
                local menuItemSp2 = CCMenuItemSprite:create(selectSp3, selectSp4)
                tabBtnItem = CCMenuItemToggle:create(menuItemSp1)
                tabBtnItem:addSubItem(menuItemSp2)
                tabBtnItem:setPosition(160, height)
            elseif i == 3 then
                local selectSp1 = CCSprite:createWithSpriteFrameName("worldBtnFriend.png")
                local selectSp2 = CCSprite:createWithSpriteFrameName("worldBtnFriend.png")
                local menuItemSp1 = CCMenuItemSprite:create(selectSp1, selectSp2)
                local selectSp3 = CCSprite:createWithSpriteFrameName("worldBtnFriend_Down.png")
                local selectSp4 = CCSprite:createWithSpriteFrameName("worldBtnFriend_Down.png")
                local menuItemSp2 = CCMenuItemSprite:create(selectSp3, selectSp4)
                tabBtnItem = CCMenuItemToggle:create(menuItemSp1)
                tabBtnItem:addSubItem(menuItemSp2)
                tabBtnItem:setPosition(320, height)
            end
            tabBtnItem:setAnchorPoint(CCPointMake(0, 0))
            tabBtnItem:registerScriptTapHandler(operateHandler)
            tabBtnItem:setSelectedIndex(0)
            tabBtn:addChild(tabBtnItem)
            tabBtnItem:setTag(i)
            self.btnTab[i] = tabBtnItem
        end
        tabBtn:setPosition(ccp(70, 20))
        
        local function returnHandler()
            local writeBtn = GetButtonItem("worldBtnModify.png", "worldBtnModify_Down.png", "worldBtnModify_Down.png", writeHandler, nil, nil, nil)
            local writeSpriteMenu = CCMenu:createWithItem(writeBtn)
            writeSpriteMenu:setAnchorPoint(ccp(1, 0))
            writeSpriteMenu:setPosition(ccp(480, 280))
            writeSpriteMenu:setTouchPriority(-4)
            
            local openCollectBtn = GetButtonItem("worldBtnadd.png", "worldBtnadd_Down.png", "worldBtnadd_Down.png", openCollectHandler, nil, nil, nil)
            local openCollectSpriteMenu = CCMenu:createWithItem(openCollectBtn)
            openCollectSpriteMenu:setAnchorPoint(ccp(1, 0))
            openCollectSpriteMenu:setPosition(ccp(480, 205))
            openCollectSpriteMenu:setTouchPriority(-4)
            
            self.islandInfoDialog = self:showIslandInfo(islandType, island, writeSpriteMenu, openCollectSpriteMenu)
        end
        local function saveHandler()
            local maxNum = bookmarkVoApi:getMaxNum()
            if bookmarkVoApi:getBookmarkNum(0) >= maxNum then
                smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("collect_border_max_num", {maxNum}), nil, 4)
                do return end
            end
            if bookmarkVoApi:isBookmark(island.x, island.y) then
                smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("collect_border_same_book_mark", {island.x, island.y}), nil, 4)
                do return end
            end
            
            local ifAddToNoTag = true
            local desc = G_getIslandName(island.type, island.name)..getlocal("city_info_level", {island.level})
            
            local function serverSuperMark(fn, data)
                --local retTb=OBJDEF:decode(data)
                
                if base:checkServerData(data) == true then
                end
            end
            
            socketHelper:markBookmark(bookmarkTypeTab, desc, island.x, island.y, serverSuperMark)
            return true
        end
        local title = getlocal("collect_border_title")
        local content1 = getlocal("collect_border_siteInfo")
        local nameStr = G_getIslandName(island.type, island.name)
        local content2 = getlocal("collect_border_name_loc", {nameStr, island.x, island.y})
        local content3 = getlocal("collect_border_type")
        local content = {{content1, 30}, {content2, 25}, {content3, 30}}
        local leftStr = getlocal("collect_border_return")
        local rightStr = getlocal("collect_border_save")
        local itemTab = {tabBtn}
        smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png", CCSizeMake(550, 450), CCRect(0, 0, 400, 400), CCRect(168, 86, 10, 10), leftStr, returnHandler, rightStr, saveHandler, title, content, nil, 3, 5, itemTab, nil, nil, island.pic)
    end
    local openCollectBtn = GetButtonItem("worldBtnadd.png", "worldBtnadd_Down.png", "worldBtnadd_Down.png", openCollectHandler, nil, nil, nil)
    local openCollectSpriteMenu = CCMenu:createWithItem(openCollectBtn)
    openCollectSpriteMenu:setAnchorPoint(ccp(1, 0))
    openCollectSpriteMenu:setPosition(ccp(480, 205))
    openCollectSpriteMenu:setTouchPriority(-4)
    
    self.islandInfoDialog = self:showIslandInfo(islandType, island, writeSpriteMenu, openCollectSpriteMenu)
end

function worldScene:showIslandInfo(islandType, island, writeSpriteMenu, openCollectSpriteMenu)
    local title
    local content = {}
    local content1
    local content2
    local content3
    local content4
    local leftStr
    local rightStr
    local itemTab = {}
    local leftHandler
    local rightHandler
    local titleSize = 30
    local labelSize = 25
    local function enterPort()
        mainUI:changeToMyPort()
    end
    local function scoutCallBack()
        print("---------dmj-----------scoutCallBack:scout")
        --判断是否被占领
        if island.oid == playerVoApi:getUid() then
            --smallDialog:showTipsDialog("SuccessPanelSmall.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("city_info_cant_scout_tip"),30)
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("city_info_cant_scout_tip"), true, 4)
            do return end
        end
        --判断被保护
        if island.ptEndTime >= base.serverTime then
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("playerhavenoFightBuffview"), true, 4)
            do return end
        end
        --[[
        --判断是否是盟友 同联盟
        if island.allianceName and allianceVoApi:isSameAlliance(island.allianceName) then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("city_info_cant_attack_tip_1"),true,4)
            do return end
        end
        ]]
        require "luascript/script/config/gameconfig/island"
        local scoutRes = tonumber(islandCfg.scoutConsume[island.level]) or 0
        local function callBack()
            if playerVoApi:getGold() >= scoutRes then
                local function showScoutDetail(mailData)
                    if base.isCheckCode == 1 and base.isCheckCode2 == 0 then
                        local checkcodeNum = CCUserDefault:sharedUserDefault():getIntegerForKey(G_checkCodeKey..playerVoApi:getUid())
                        CCUserDefault:sharedUserDefault():setIntegerForKey(G_checkCodeKey..playerVoApi:getUid(), (checkcodeNum + 1))
                        CCUserDefault:sharedUserDefault():setIntegerForKey(G_lastMapscoutTime..playerVoApi:getUid(), base.serverTime)
                    end
                    if self.islandInfoDialog then
                        self.islandInfoDialog:realClose()
                    end
                    local reportTb
                    if mailData and mailData.report then
                        reportTb = mailData.report
                    end
                    if reportTb then
                        local eid
                        for k, v in pairs(reportTb) do
                            if v then
                                eid = v.eid
                            end
                        end
                        if eid then
                            require "luascript/script/game/scene/gamedialog/emailDetailDialog"
                            local layerNum = 4
                            local td = emailDetailDialog:new(layerNum, 2, eid)
                            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("scout_content_scout_title"), false, layerNum)
                            sceneGame:addChild(dialog, layerNum)
                        end
                    end
                end
                local function mapScoutHandler(fn, data)
                    local cresult, retTb = base:checkServerData(data)
                    if cresult == true then
                        if base.isCheckCode2 == 1 and retTb.data.captcha == true and retTb.data.question and retTb.data.captchaTs then
                            local function sucCallBack(data)
                                self:showScoutDetail(data)
                            end
                            require "luascript/script/game/scene/gamedialog/checkCodeDialog"
                            local target = {x = island.x, y = island.y}
                            local sd = checkCodeDialog:new(target, retTb.data.question, tonumber(retTb.data.captchaTs), sucCallBack)
                            sd:init(5)
                            do return end
                        elseif base.isCheckCode2 == 1 and retTb.data.captcha == false and retTb.data.captchaTs then
                            local cdTs = tonumber(retTb.data.captchaTs) - base.serverTime--失效剩余CD时间
                            if cdTs < 0 then
                                cdTs = 0
                            end
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("checkCode2_inCDing", {G_getCountdownTimeStr(cdTs)}), 30)
                            do return end
                        end
                        showScoutDetail(retTb.data.mail)
                    end
                end
                local function realSendRequest()
                    local target = {x = island.x, y = island.y}
                    socketHelper:mapScout(target, mapScoutHandler)
                end
                -- 验证码
                local function sendRequest()
                    if base.isCheckCode == 1 and base.isCheckCode2 == 0 then
                        local function checkcodeSuccess(fn, data)
                            local ret, sData = base:checkServerData(data)
                            realSendRequest()
                            if ret == true then
                                if sData and sData.data and sData.data.reward then
                                    local reward = FormatItem(sData.data.reward)
                                    G_showRewardTip(reward)
                                end
                            end
                        end
                        socketHelper:checkcodereward(checkcodeSuccess)
                    end
                end
                
                if G_isCheckCode() == true then
                    if self.islandInfoDialog then
                        self.islandInfoDialog:realClose()
                    end
                    smallDialog:initCheckCodeDialog(4, sendRequest)
                else
                    realSendRequest()
                end
                
            else
                smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("reputation_scene_money_require"), true, 4)
            end
            
        end
        if island.type == 7 then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callBack, getlocal("dialog_title_prompt"), getlocal("rebel_info_scout_tip", {scoutRes}), nil, 4)
        elseif island.type == 8 then
            --名将试炼任务目标点不用侦查
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callBack, getlocal("dialog_title_prompt"), getlocal("city_info_scout_tip", {scoutRes}), nil, 4)
        end
    end
    local function attackCallBack()
        --判断是否被占领
        if island.oid == playerVoApi:getUid() then
            --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("city_info_cant_attack_tip"),30)
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("city_info_cant_attack_tip"), true, 4)
            do return end
        end
        --判断被保护
        if island.ptEndTime >= base.serverTime then
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("playerhavenoFightBuffattack"), true, 4)
            do return end
        end
        --判断是否是盟友 同联盟
        if island.allianceName and allianceVoApi:isSameAlliance(island.allianceName) then
            --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("city_info_cant_attack_tip_1"),30)
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("city_info_cant_attack_tip_1"), true, 4)
            do return end
        end
        --判断是否有能量
        if playerVoApi:getEnergy() <= 0 then
            
            local function buyEnergy()
                G_buyEnergy(5)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyEnergy, getlocal("dialog_title_prompt"), getlocal("energyis0"), nil, 4)
            
            do return end
        end
        --[[
        if G_checkClickEnable()==false then
                do
                    return
                end
        end
        ]]
        if self.islandInfoDialog then
            self.islandInfoDialog:realClose()
        end
        require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
        local td = tankAttackDialog:new(island.type, island, 4)
        local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 7)
        sceneGame:addChild(dialog, 4)
    end
    local function helpDefendCallBack()
        --判断是否是盟友 同联盟
        if island.allianceName and allianceVoApi:isSameAlliance(island.allianceName) then
            --判断是否有能量
            if playerVoApi:getEnergy() <= 0 then
                
                local function buyEnergy()
                    G_buyEnergy(5)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyEnergy, getlocal("dialog_title_prompt"), getlocal("energyis0"), nil, 4)
                
                do return end
            end
            --关小板子
            if self.islandInfoDialog then
                self.islandInfoDialog:realClose()
            end
            --弹大板子
            require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
            local td = tankAttackDialog:new(island.type, island, 4)
            local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("fleetCover"), true, 7)
            sceneGame:addChild(dialog, 4)
        else
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("backstage5009"), true, 4)
        end
    end
    --判断岛屿类型 1自己 2敌人 3资源岛
    if islandType == 1 then
        island.pic = playerVoApi:getPic()
        title = getlocal("city_info_myIsland")
        local rank = tonumber(playerVoApi:getRank())
        if rank == nil or rank == 0 then
            rank = 1
        end
        content1 = getlocal("player_message_info_name", {G_getShowNameForGm(playerVoApi:getUid(), playerVoApi:getPlayerName()), playerVoApi:getPlayerLevel(), playerVoApi:getRankName(tonumber(rank))})
        content2 = getlocal("city_info_coordinate") .. "    "..getlocal("city_info_coordinate_style", {playerVoApi:getMapX(), playerVoApi:getMapY()})
        content3 = getlocal("player_message_info_power") .. "    "..playerVoApi:getPlayerPower()
        --是否有联盟
        if island.allianceName and island.allianceName ~= "0" and tostring(island.allianceName) ~= "" then
            content4 = getlocal("player_message_info_alliance") .. "    "..island.allianceName
        else
            content4 = getlocal("player_message_info_alliance") .. "    "..getlocal("alliance_info_content")
        end
        content = {{content1, titleSize}, {content2, labelSize}, {content3, labelSize}, {content4, labelSize}}
        leftStr = getlocal("city_info_enterPort")
        itemTab = {nil, nil}
        leftHandler = enterPort
    elseif islandType == 2 then
        title = getlocal("scout_content_target_info")
        local rank = tonumber(island.rank)
        if rank == nil or rank == 0 then
            rank = 1
        end
        content1 = getlocal("player_message_info_name", {island.name, island.level, playerVoApi:getRankName(rank)})
        content2 = getlocal("city_info_coordinate") .. "    "..getlocal("city_info_coordinate_style", {island.x, island.y})
        content3 = getlocal("player_message_info_power") .. "    "..island.power
        --是否有联盟
        if island.allianceName and island.allianceName ~= "0" and tostring(island.allianceName) ~= "" then
            content4 = getlocal("player_message_info_alliance") .. "    "..island.allianceName
        else
            content4 = getlocal("player_message_info_alliance") .. "    "..getlocal("alliance_info_content")
        end
        content = {{content1, titleSize}, {content2, labelSize}, {content3, labelSize}, {content4, labelSize}}
        leftStr = getlocal("city_info_scout")
        rightStr = getlocal("city_info_attack")
        itemTab = {writeSpriteMenu, openCollectSpriteMenu}
        leftHandler = scoutCallBack
        --判断是否是盟友 同联盟
        if island.allianceName and allianceVoApi:isSameAlliance(island.allianceName) then
            rightStr = getlocal("city_info_doubleCover")
            rightHandler = helpDefendCallBack
        else
            rightStr = getlocal("city_info_attack")
            rightHandler = attackCallBack
        end
    elseif islandType == 3 then
        title = getlocal("scout_content_target_info")
        content1 = getlocal("world_island_" .. (island.type))..getlocal("city_info_level", {island.level})
        content2 = getlocal("city_info_coordinate") .. "    "..getlocal("city_info_coordinate_style", {island.x, island.y})
        content = {{content1, titleSize}, {content2, labelSize}}
        --判断是否被占领
        if island.oid == playerVoApi:getUid() then
            content3 = getlocal("city_info_ownned")
            table.insert(content, {content3, labelSize, G_ColorYellow})
        end
        leftStr = getlocal("city_info_scout")
        rightStr = getlocal("city_info_attack")
        itemTab = {nil, openCollectSpriteMenu}
        leftHandler = scoutCallBack
        rightHandler = attackCallBack
    end
    --判断被保护
    local protected = false
    if island.ptEndTime >= base.serverTime then
        protected = true
    end
    return smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png", CCSizeMake(550, 450), CCRect(0, 0, 400, 400), CCRect(168, 86, 10, 10), leftStr, leftHandler, rightStr, rightHandler, title, content, nil, 3, islandType + 1, itemTab, nil, protected, island.pic)
end

--将像素坐标转换为区域坐标
function worldScene:getAreaPos(x, y)
    x = math.ceil(x / 1000)
    y = math.ceil((self.worldSize.height - y) / 1000)
    if x <= 0 then
        x = 1
    end
    if y <= 0 then
        y = 1
    end
    return x, y
end

function worldScene:checkRemoveBase()
    local fourPoints = self:get4Points()
    local inScreen = false
    for k, v in pairs(self.curShowBases) do
        inScreen = false
        
        for kk, vv in pairs(fourPoints) do
            if k == (vv.x * 1000 + vv.y) then --移除掉出了显示屏的基地图片
                inScreen = true
            end
        end
        
        if inScreen == false then
            for kk, vv in pairs(v) do
                vv:removeFromParentAndCleanup(true)
                vv = nil
            end
            self.curShowBases[k] = nil
            
            if self.allianceDomainNamebg[k] then
                for kk, vv in pairs(self.allianceDomainNamebg[k]) do
                    vv:removeFromParentAndCleanup(true)
                    vv = nil
                    self.allianceDomainNamebg[k][kk] = nil
                end
                self.allianceDomainNamebg[k] = nil
            end
        end
    end
end

function worldScene:twinkleOnFocus(noAction)
    for k, v in pairs(self.curShowBases) do
        for kk, vv in pairs(v) do
            if self.needFadeEffectPos ~= nil or self.waitShowFocusCirclePos ~= nil then
                local x = math.floor(kk / 1000)
                local y = kk % 1000
                local flag = false
                if (self.needFadeEffectPos and x == self.needFadeEffectPos.x and y == self.needFadeEffectPos.y) then
                    flag = true
                elseif (self.waitShowFocusCirclePos and x == self.waitShowFocusCirclePos.x and y == self.waitShowFocusCirclePos.y) then
                    flag = true
                end
                if flag == true then
                    --闪烁
                    local acArr = CCArray:create()
                    local fadeOut = CCTintTo:create(0.3, 80, 80, 80)
                    local fadeIn = CCTintTo:create(0.3, 255, 255, 255)
                    acArr:addObject(fadeOut)
                    acArr:addObject(fadeIn)
                    acArr:addObject(fadeOut)
                    acArr:addObject(fadeIn)
                    local seq = CCSequence:create(acArr)
                    if noAction == true then
                    else
                        vv:runAction(seq)
                    end
                    return vv:getPositionX(), vv:getPositionY()
                end
            end
        end
    end
    self.needFadeEffectPos = nil
end

function worldScene:checkIfHide()
    if self.clayer == nil then
        return
    end
    local winPos = ccp(0, 0)
    for k, v in pairs(self.curShowBases) do
        
        for kk, vv in pairs(v) do
            winPos = self.clayer:convertToWorldSpace(ccp(vv:getPosition()))
            if winPos.x >= -100 and winPos.x <= 700 and winPos.y > -100 and winPos.y < G_VisibleSizeHeight + 60 then
                vv:setVisible(true)
            else
                vv:setVisible(false)
            end
        end
    end
    
end

-- 移动的时候，隐藏文字标签等
function worldScene:dragHideInfo()
    if self.dragHideFlag==nil then
        if self.showInfo==true then
            self.dragHideFlag = true
            self:setShowInfo()
        end
    end
end

-- 移动结束的时候，显示文字标签等
function worldScene:dragShowInfo()
    if self.dragHideFlag then
        self.dragHideFlag = nil
        if self.showInfo==false then
            self:setShowInfo()
        end
    end
end

--设置信息是否显示
function worldScene:setShowInfo()
    local vis
    if self.showInfo == true then
        vis = false
        self.showInfo = false
    else
        vis = true
        self.showInfo = true
    end
    local userSp
    local alliacneSp = nil
    local boomPerSp = nil
    local boomPerBg = nil
    for k, v in pairs(self.curShowBases) do
        for kk, vv in pairs(v) do
            if vv:getChildByTag(100) ~= nil then
                userSp = tolua.cast(vv:getChildByTag(100), "LuaCCScale9Sprite")
                alliacneSp = tolua.cast(vv:getChildByTag(103), "LuaCCScale9Sprite")
            else
                userSp = tolua.cast(vv:getChildByTag(101), "CCSprite")
            end
            
            if vv:getChildByTag(106) ~= nil then
                boomPerSp = tolua.cast(vv:getChildByTag(106), "CCSprite")
            end
            
            if vv:getChildByTag(107) ~= nil then
                boomPerBg = tolua.cast(vv:getChildByTag(107), "CCSprite")
            end
            
            if userSp ~= nil then
                if vis == true then
                    userSp:setVisible(true)
                else
                    userSp:setVisible(false)
                end
            end
            if alliacneSp ~= nil then
                if vis == true then
                    alliacneSp:setVisible(true)
                else
                    alliacneSp:setVisible(false)
                end
            end
            
            if boomPerSp ~= nil then
                boomPerSp:setVisible(vis)
            end
            if boomPerBg ~= nil then
                boomPerBg:setVisible(vis)
            end
        end
    end
    
    for k, v in pairs(self.allianceDomainNamebg) do
        for kk, vv in pairs(v) do
            if vis == true then
                vv:setVisible(true)
            else
                vv:setVisible(false)
            end
        end
    end
end

function worldScene:get4Points()
    local centerScenePoint = self.clayer and self.clayer:convertToNodeSpace(ccp(G_VisibleSize.width / 2, G_VisibleSize.height / 2)) or ccp(0, 0)
    local fourPoints = {}
    local x, y = self:getAreaPos(centerScenePoint.x - G_VisibleSize.width / 2, centerScenePoint.y + ((G_VisibleSize.height / 2) > 480 and 480 or (G_VisibleSize.height / 2))) --左上角
    fourPoints[1] = ccp(x, y)
    x, y = self:getAreaPos(centerScenePoint.x - G_VisibleSize.width / 2, centerScenePoint.y - ((G_VisibleSize.height / 2) > 480 and 480 or (G_VisibleSize.height / 2))) --左下角
    fourPoints[2] = ccp(x, y)
    
    x, y = self:getAreaPos(centerScenePoint.x + G_VisibleSize.width / 2, centerScenePoint.y + ((G_VisibleSize.height / 2) > 480 and 480 or (G_VisibleSize.height / 2))) --右上角
    fourPoints[3] = ccp(x, y)
    
    x, y = self:getAreaPos(centerScenePoint.x + G_VisibleSize.width / 2, centerScenePoint.y - ((G_VisibleSize.height / 2) > 480 and 480 or (G_VisibleSize.height / 2))) --右下角
    fourPoints[4] = ccp(x, y)
    --[[
    if G_isIphone5()==true then
         x,y=self:getAreaPos(centerScenePoint.x,centerScenePoint.y)    --中心点
         fourPoints[5]=ccp(x,y)
    end
    ]]
    return fourPoints
end

function worldScene:baseShowLvTip(baseSp, vv)
    if baseSp:getChildByTag(101) ~= nil then
        tolua.cast(baseSp:getChildByTag(101), "CCSprite"):removeFromParentAndCleanup(true)
    end
    local lvTip
    local lv = vv.richLv
    local flag, level = goldMineVoApi:isGoldMine(vv.id)
    local monsterTipScale = 1
    if vv.oid ~= playerVoApi:getUid() then
        if flag == true then
            lvTip = CCSprite:createWithSpriteFrameName("IconLevelWhite.png")--goldmine_lv_bg
            lvTip:setColor(worldBaseVoApi:getRichMineColorByLv(4))
            self:addDisappearTimeLb(baseSp, vv.id, vv.x, vv.y)
        elseif(lv > 0)then
            lvTip = CCSprite:createWithSpriteFrameName("IconLevelWhite.png")
            lvTip:setColor(worldBaseVoApi:getRichMineColorByLv(lv))
        else
            local tmpPicName = "IconLevel.png"
            if vv.type == G_landType_alienMoster then -- 异星怪兽更换等级背景
                tmpPicName = "monsterLvBg.png"
                monsterTipScale = 0.65
            end
            lvTip = CCSprite:createWithSpriteFrameName(tmpPicName)
        end
    else
        if flag == true then
            lvTip = CCSprite:createWithSpriteFrameName("IconLevelFlag.png")
            local tmp = CCSprite:createWithSpriteFrameName("IconLevelWhite.png")
            tmp:setColor(worldBaseVoApi:getRichMineColorByLv(4))
            tmp:setPosition(ccp(lvTip:getContentSize().width / 2, lvTip:getContentSize().height / 2 - 10))
            -- tmp:setScale(0.9)
            lvTip:addChild(tmp)
            self:addDisappearTimeLb(baseSp, vv.id, vv.x, vv.y)
        elseif(lv > 0)then
            lvTip = CCSprite:createWithSpriteFrameName("IconLevelFlag.png")
            local tmp = CCSprite:createWithSpriteFrameName("IconLevelWhite.png")
            tmp:setColor(worldBaseVoApi:getRichMineColorByLv(lv))
            tmp:setPosition(ccp(lvTip:getContentSize().width / 2, lvTip:getContentSize().height / 2 - 10))
            tmp:setScale(0.9)
            lvTip:addChild(tmp)
            
        else
            lvTip = CCSprite:createWithSpriteFrameName("IconLevelOccupy.png")
        end
    end
    local mineLv = vv.curLv
    if flag == true then
        mineLv = level
        lvTip:setPosition(ccp(baseSp:getContentSize().width / 2 - 40, baseSp:getContentSize().height - 10))
    end
    local lvLb = GetTTFLabel(mineLv, 25)
    if vv.oid ~= playerVoApi:getUid() then
        lvLb:setPosition(ccp(lvTip:getContentSize().width / 2, lvTip:getContentSize().height / 2))
    else
        lvLb:setPosition(ccp(lvTip:getContentSize().width / 2, lvTip:getContentSize().height / 2 - 10))
    end
    lvTip:setScale(0.7 * monsterTipScale)
    if monsterTipScale < 1 then
        lvLb:setScale(1 / monsterTipScale)
    end
    lvTip:addChild(lvLb)
    lvTip:setAnchorPoint(ccp(0.5, 0.5))
    lvTip:setPosition(ccp(baseSp:getContentSize().width / 2, baseSp:getContentSize().height - 40))
    baseSp:addChild(lvTip, 5)
    lvTip:setTag(101)
    lvTip:setVisible(self.showInfo)
    if lvTip.setCascadeColorEnabled then
        lvTip:setCascadeColorEnabled(true)
    end
end

-- 每秒刷新
function worldScene:worldBaseTick()
    --[[
    --服务器测试扫矿次数代码
    local retMinX,retMinY,retMaxX,retMaxY=9999,9999,0,0
    local  minX,maxX,minY,maxY=worldScene:getMinAndMaxXYByAreaID(10*1000+10)
    if retMinX>minX then
        retMinX=minX
    end
    if retMinY>minY then
        retMinY=minY
    end
    if maxX>retMaxX then
        retMaxX=maxX
    end
    if maxY>retMaxY then
        retMaxY=maxY
    end
    self.requestFlag=self.requestFlag or true
    self.rcount=self.rcount or 0
    local function callback(fn,data)                       
        local retStr,retTb=base:checkServerData(data,false)
        self.requestFlag=true
        self.rcount=self.rcount+1
        print("self.rcount---------->",self.rcount)
    end
    if self.requestFlag==true then
        print("<-----------getWorldMap----------->")
        socketHelper:getWorldMap(retMinX,retMinY,retMaxX+20,retMaxY+20,1,callback)
        self.requestFlag=false
    end
    --服务器测试扫矿次数代码结束--]]
    if self.clayer:isVisible() == false then
        do
            return
        end
    end
    local tankSlots = attackTankSoltVoApi:getAllAttackTankSlots()
    local userResoureBases = {}
    for k, v in pairs(tankSlots) do
        if ((v.isGather == 2 and v.bs == nil) or (v.isGather == 3 and v.bs == nil)) then
            userResoureBases[v.targetid[1] * 1000 + v.targetid[2]] = 1
        end
    end
    for k, v in pairs(self.curShowBases) do
        for kk, vv in pairs(v) do
            local curBaseVo = worldBaseVoApi:getBaseVo(math.floor(kk / 1000), kk % 1000)
            if(curBaseVo and curBaseVo.type == 7)then
                if(base.serverTime >= curBaseVo.ptEndTime or curBaseVo.hp <= 0)then
                    curBaseVo.expireTime = 0
                    vv:removeFromParentAndCleanup(true)
                    self.curShowBases[k][kk] = nil
                else
                    local lbTime = tolua.cast(vv:getChildByTag(104), "CCLabelTTF")
                    lbTime:setString(GetTimeStr(curBaseVo.ptEndTime - base.serverTime))
                    if(base.serverTime % 6 == 0)then
                        lbTime:setOpacity(0)
                        local lbHp = tolua.cast(vv:getChildByTag(103), "CCLabelTTF")
                        lbHp:setOpacity(255)
                        lbHp:setString(G_keepNumber(curBaseVo.hp / curBaseVo.maxHp * 100, 2) .. "%")
                    elseif(base.serverTime % 3 == 0)then
                        lbTime:setOpacity(255)
                        local lbHp = tolua.cast(vv:getChildByTag(103), "CCLabelTTF")
                        local progressHp = tolua.cast(vv:getChildByTag(101), "CCSprite")
                        lbHp:setOpacity(0)
                        lbHp:setString(G_keepNumber(curBaseVo.hp / curBaseVo.maxHp * 100, 2) .. "%")
                        progressHp:setScaleX(curBaseVo.hp / curBaseVo.maxHp * 120 / progressHp:getContentSize().width)
                    end
                end
            elseif(curBaseVo and curBaseVo.type == 8)then--名将试炼任务目标点信息
                if(base.serverTime >= curBaseVo.ptEndTime or curBaseVo.hp <= 0)then
                    curBaseVo.expireTime = 0
                    vv:removeFromParentAndCleanup(true)
                    self.curShowBases[k][kk] = nil
                else
                    local lbTime = tolua.cast(vv:getChildByTag(104), "CCLabelTTF")
                    lbTime:setString(GetTimeStr(curBaseVo.ptEndTime - base.serverTime))
                    
                    local lbHp = tolua.cast(vv:getChildByTag(103), "CCLabelTTF")
                    local progressHp = tolua.cast(vv:getChildByTag(101), "CCSprite")
                    lbHp:setString(G_keepNumber(curBaseVo.hp / curBaseVo.maxHp * 100, 2) .. "%")
                    progressHp:setScaleX(curBaseVo.hp / curBaseVo.maxHp * 120 / progressHp:getContentSize().width)
                end
            elseif curBaseVo ~= nil and curBaseVo.type == 9 then
                
            elseif curBaseVo ~= nil and curBaseVo.type == 100 then
                if(base.serverTime >= curBaseVo.ptEndTime or curBaseVo.hp <= 0 or invaderVoApi:getKilledPercent() >= 100)then
                    curBaseVo.expireTime = 0
                    vv:removeFromParentAndCleanup(true)
                    self.curShowBases[k][kk] = nil
                end
            elseif curBaseVo ~= nil and curBaseVo.type == G_landType_alienMoster and curBaseVo.monsterIsKill == 1 then
                vv:removeFromParentAndCleanup(true)
                self.curShowBases[k][kk] = nil
            elseif curBaseVo ~= nil and curBaseVo.type == G_landType_omegaTeam and curBaseVo.omegaTeamInfo and curBaseVo.omegaTeamInfo.eTs and base.serverTime >= curBaseVo.omegaTeamInfo.eTs then
                vv:removeFromParentAndCleanup(true) 
                self.curShowBases[k][kk] = nil
            elseif curBaseVo ~= nil and curBaseVo.type == G_landType_acYlbd and (curBaseVo.monsterIsKill == 1 or (curBaseVo.infoStation and curBaseVo.infoStation.et and curBaseVo.infoStation.et <= base.serverTime)) then
                vv:removeFromParentAndCleanup(true) 
                self.curShowBases[k][kk] = nil
                worldBaseVoApi:removeBaseVo(curBaseVo.x,curBaseVo.y)
            elseif curBaseVo ~= nil and curBaseVo.type == G_landType_YbtzMonster and (curBaseVo.monsterIsKill == 1 or (curBaseVo.expireTime and curBaseVo.expireTime <= base.serverTime)) then
                vv:removeFromParentAndCleanup(true) 
                self.curShowBases[k][kk] = nil
                worldBaseVoApi:removeBaseVo(curBaseVo.x,curBaseVo.y)
            elseif curBaseVo ~= nil and curBaseVo.type == G_landType_YbtzBoss and (curBaseVo.expireTime and curBaseVo.expireTime <= base.serverTime) then
                vv:removeFromParentAndCleanup(true) 
                self.curShowBases[k][kk] = nil
                worldBaseVoApi:removeBaseVo(curBaseVo.x,curBaseVo.y)
            elseif curBaseVo ~= nil and curBaseVo.type == G_landType_acYxcb and curBaseVo.yxcbLandInfo and acYxcbVoApi then
                local buildStatus = acYxcbVoApi:getBuildStatus(curBaseVo.yxcbLandInfo, curBaseVo.x, curBaseVo.y)
                -- 建筑到达消失时间或者奖励已全部领完
                if buildStatus == 0 then
                    vv:removeFromParentAndCleanup(true)
                    self.curShowBases[k][kk] = nil
                    worldBaseVoApi:removeBaseVo(curBaseVo.x,curBaseVo.y)
                else
                    -- 建造中
                    if buildStatus == 1 then
                        acYxcbVoApi:addBuildStatusIcon(vv)
                    elseif buildStatus == 2 then -- 领奖中
                        acYxcbVoApi:changeBuildStatusIcon(vv)
                    end
                end
            elseif curBaseVo ~= nil and curBaseVo.type ~= 6 and curBaseVo.type ~= G_landType_acYlbd and curBaseVo.type ~= G_landType_YbtzMonster and curBaseVo.type ~= G_landType_YbtzBoss and curBaseVo.type ~= G_landType_acYxcb then
                if userResoureBases[kk] ~= nil then
                    --此岛被占领
                    if curBaseVo.oid == 0 then
                        --设置占领图标
                        curBaseVo.oid = playerVoApi:getUid()
                        self:baseShowLvTip(vv, curBaseVo)
                    end
                else
                    --此岛没被占领
                    if curBaseVo.oid == playerVoApi:getUid() then
                        --设置未占领图标
                        curBaseVo.oid = 0
                        self:baseShowLvTip(vv, curBaseVo)
                    end
                end
            end
        end
    end
    
    -- 刷新行军路线的剩余时间label
    if self.tankLineIcon ~= nil then
        for k, v in pairs(self.tankLineIcon) do
            local index, slotVo = attackTankSoltVoApi:getSlotIndexById(k)
            if slotVo then
                local leftTime = 0
                if slotVo.bs ~= nil then
                    leftTime = slotVo.bs - base.serverTime
                else
                    leftTime = slotVo.dist - base.serverTime
                end
                if leftTime <= 0 then
                    self:removeTankSlotSp(slotVo.slotId)
                else
                    local timeLbl = tolua.cast(v:getChildByTag(171), "CCLabelTTF")
                    if timeLbl ~= nil then
                        timeLbl:setString(GetTimeStr(leftTime))
                    end
                end
            end
        end
    end
    
    if worldBaseVoApi:isNeedRefreshMine() == true then
        print("**********矿点数据发生变化**********")
        worldBaseVoApi:setRefreshMineFlag(false)
        self:refreshChangedMine()
    end
    if goldMineVoApi:needRefreshNewMine() == true then
        --有新的金矿刷新出来
        print("*******有新的金矿刷新出来*******")
        goldMineVoApi:setRefreshNewMineFlag(false)
        self:refreshChangedMine()
    end
    --刷新金矿消失倒计时
    if base.wl == 1 and base.goldmine == 1 then
        if self.leftTimeLbTb and self.goldMineLeftTimePause == nil then
            for areaX, v in pairs(self.leftTimeLbTb) do
                for areaY, timeLb in pairs(v) do
                    if self.goldMineLeftTimePause == true then
                        do return end
                    end
                    if self.curShowBases[areaX] ~= nil and self.curShowBases[areaX][areaY] ~= nil then
                        timeLb = tolua.cast(timeLb, "CCLabelTTF")
                        if timeLb then
                            local baseVo = worldBaseVoApi:getBaseVoByAreaXY(areaX, areaY)
                            if baseVo then
                                local leftTime = goldMineVoApi:getGoldMineLeftTime(baseVo.id)
                                if leftTime > 0 then
                                    timeLb:setString(GetTimeStr(leftTime))
                                else
                                    self:removeDisappearTimeLb(areaX, areaY)
                                    worldBaseVoApi:setRefreshMineFlag(true)
                                end
                            end
                        end
                    else
                        self:removeDisappearTimeLb(areaX, areaY)
                    end
                end
            end
        end
    end
end

-- 逐秒刷新
function worldScene:tick()
    if self.waitShowBase == true then
        -- 上次刷新时间戳
        if self.lastRefreshTime == 0 then
            self.lastRefreshTime = G_getCurDeviceMillTime()
        end
        if (G_getCurDeviceMillTime() - self.lastRefreshTime) >= 1000 and self.startDeaccleary == false then
            self.waitShowBase = false
            self.lastRefreshTime = G_getCurDeviceMillTime()
            if self.posTipBar ~= nil and self.posTipBar.status == 1 then
                self.posTipBar:close()
                self.posTipBar = nil
            end
            self:showBase(true)
            -- self:dragShowInfo()
        end
    end
    
    -- 每帧刷新海面动画
    self:getNeedShowSps()
    -- 检测行军路线
    self:checkTankSlot()
    -- 逐帧刷新
    self:fastTick()
end

-- 逐帧刷新
function worldScene:fastTick()
    
    if self.startDeaccleary == true then --缓动减速效果
        -- print("self.mapMoveDisPos=",self.mapMoveDisPos.x,self.mapMoveDisPos.y)
        if self.mapMoveDisPos.x > 60 then
            self.mapMoveDisPos.x = 60
        elseif self.mapMoveDisPos.x < -60 then
            self.mapMoveDisPos.x = -60
        end
        if self.mapMoveDisPos.y > 50 then
            self.mapMoveDisPos.y = 50
        elseif self.mapMoveDisPos.y < -50 then
            self.mapMoveDisPos.y = -50
        end
        
        self.mapMoveDisPos = ccpMult(self.mapMoveDisPos, 0.95)
        
        local tmpPos = ccpAdd(ccp(self.clayer:getPosition()), self.mapMoveDisPos)
        
        if tmpPos.x > 0 then
            tmpPos.x = 0
            self.mapMoveDisPos.x = 0
        elseif tmpPos.x < (G_VisibleSize.width - self.worldSize.width) then
            tmpPos.x = G_VisibleSize.width - self.worldSize.width
            self.mapMoveDisPos.x = 0
        end
        if tmpPos.y >= self.bottomGap then
            tmpPos.y = self.bottomGap
            self.mapMoveDisPos.y = 0
        elseif tmpPos.y < (G_VisibleSize.height - (self.worldSize.height + self.topGap)) then
            tmpPos.y = G_VisibleSize.height - (self.worldSize.height + self.topGap)
            self.mapMoveDisPos.y = 0
        end
        
        self.clayer:setPosition(ccpAdd(ccp(self.clayer:getPosition()), self.mapMoveDisPos))
        if (math.abs(self.mapMoveDisPos.x) + math.abs(self.mapMoveDisPos.y)) < 1 then
            self.startDeaccleary = false
            self.isMoved = false
            -- self:dragShowInfo()
        end
    end
    
end

function worldScene:dispose()
    eventDispatcher:removeEventListener("worldScene.mineChange", self.mineChangeListener)
    eventDispatcher:removeEventListener("worldScene.refreshMine", self.mineListener)
    self.mineChangeListener = nil
    self.mineListener = nil
    self.clayer = nil
    self.sceneSp = nil
    self.touchEnable = true
    self.touchArr = {}
    self.mapSprites = {}
    self.spRealSize = nil
    self.spSize = nil
    self.fieldSize = CCSizeMake(100, 100)
    self.worldSize = CCSizeMake((2 * 601 - 1) * 80, 60 + 600 * 100)
    self.topGap = 110
    self.bottomGap = 180
    self.curShowBases = {}
    self.isMoved = false
    self.showInfo = true
    self.lastRefreshTime = 0
    self.waitShowBase = false
    self.writeSpriteMenu = nil
    self.openCollectSpriteMenu = nil
    self.islandInfoDialog = nil
    self.btnTab = {}
    self.hasGetDataFromServer = {}
    
    -- 超级舰队新添加
    self.preScreenPos = nil --之前的屏幕中心坐标
    self.nowScreenPos = nil --当前的屏幕中心坐标
    self.worldSpBatchNode = nil -- 渲染地图小图片
    self.worldSpBatchNodeBg = nil -- 渲染地图小图片的背景
    self.cellSprites = nil -- 扫描小图片
    self.removeScanFlag = false -- 是否可以移除扫描小图片
    self.removeScanRunning = false
    -- self.removeScanTimer=nil --控制移除扫描小图片的计时器
    self.scanLine = nil --扫描光纤
    self.seaSpBuff = nil --用于提前生成所有海面小图片
    self.seaSpCount = 0 --记录当前海面缓存的count
    self.seaSpInitOk = false --海面精灵是否初始化
    
    self.lastTouchDownPoint = ccp(0, 0)
    self.mapMoveDisPos = ccp(0, 0)
    self.startDeaccleary = false
    
    self.showTankLine = {} -- 存储行军路线的精灵  slotId是索引
    self.showTankLineIcon = {} -- 存储行军路线的图标精灵
    self.tankLineState = {} -- 存储行军路线的状态
    self.tankLineIcon = {} -- 存储行军图标精灵
    self.tankLineCount = 0 --已经显示的路线数量
    self.tankLineRefreshTime = 0 -- 行军路线的刷新计数器
    -- self.tankLineDialogNum = 0 -- 控制行军事件窗口的数量
    self.oneWarEventTd = nil -- 行军事件窗口类，控制窗口数量
    self.leftTimeLbTb = {}
    
    self.allianceDomainLandBatchNode = nil
    self.allianceDomainNamebg = {} -- 存储所有军团领地的名字背景精灵
    self.allianceDomainRangeBatchNode = nil -- 军团领地辐射范围的batchnode
    self.allianceDomainRangebg = {} -- 存储所有军团领地辐射范围背景精灵
    
    self.minScale = 1.0
    self.curScale = 1.0
    self.maxScale = 2.5
    self.zoomMidPosForWorld = nil
    self.zoomMidPosForSceneSp = nil

    -- 移除相关涂装的资源
    for k,v in pairs(self.plistTb) do
        spriteController:removePlist(v.plist)
        spriteController:removeTexture(v.png)
    end
    self.plistTb = {}

    for k,v in pairs(self.effectPlist) do
        spriteController:removePlist(v.plist)
        spriteController:removeTexture(v.png)
    end
    self.effectPlist = {}

    self.goldMineLeftTimePause = nil

    --章节任务引导
    self.guidePosX = nil
    self.guidePosY = nil
    self.haveData = nil

    --行军地图皮肤新增
    self.btnPopLayer = nil
    self.curTimeLb = nil
    self.popName = nil
    self.nameFloor = nil
    self.btnFloor = nil
    self.isShowBtnPopLayer = false
end

function worldScene:showSelectedArea(x, y, px, py)
    if G_checkClickEnable() == false then
        do return end
    end
    base.setWaitTime = G_getCurDeviceMillTime()
    base:setWait()
    local function clickAreaHandler()
    end
    local selectSp = LuaCCScale9Sprite:createWithSpriteFrameName("world_select_area.png", CCRect(28, 28, 2, 2), clickAreaHandler)
    selectSp:setAnchorPoint(ccp(0.5, 0.5))
    selectSp:setTouchPriority(5)
    selectSp:setOpacity(0)
    selectSp:setIsSallow(false)
    selectSp:setPosition(ccp(x, self.worldSize.height - y))
    selectSp:setContentSize(CCSizeMake(150, 80))
    self.clayer:addChild(selectSp, 10)
    
    -- 按钮点击加粒子特效
    local moveParticleS = CCParticleSystemQuad:create("public/btnParticle/worldMoveParticle.plist")
    moveParticleS.positionType = kCCPositionTypeFree
    moveParticleS:setScale(1.6)
    moveParticleS:setPosition(ccp(x, self.worldSize.height - y - 5))
    moveParticleS:setAutoRemoveOnFinish(true) -- 自动移除
    self.clayer:addChild(moveParticleS, 10)
    
    local function callBack() --弹出移岛确认对话框(指定移岛位置)
        base:cancleWait()
        selectSp:removeFromParentAndCleanup(true)
        selectSp = nil
        local gemsCost = 98
        --国土保卫战期间buff
        if invaderVoApi then
            local buffEffected = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_2)
            if buffEffected == true then
                local buffValueCfg = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_2)
                gemsCost = gemsCost * (1 - buffValueCfg)
            end
        end
        
        local descStr
        if bagVoApi:getItemNumId(16) > 0 then
            descStr = getlocal("move_island_tip1", {getlocal("sample_prop_name_1006"), px, py})
        else
            if playerVoApi:getGems() < gemsCost then
                descStr = getlocal("move_island_alert", {gemsCost - playerVoApi:getGems()})
            else
                descStr = getlocal("move_island_tip2", {gemsCost, px, py})
            end
        end
        local function callBack()
            if playerVoApi:getGems() < gemsCost and bagVoApi:getItemNumId(16) == 0 then --弹出充值面板
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                end
                vipVoApi:showRechargeDialog(4)
            else
                --向后台发送请求
                local function baseChangeCallback(fn, data)
                    local cresult, retTb = base:checkServerData(data)
                    if cresult == true then
                        if retTb.data.status == 1 then --迁岛成功
                            self.baseOldx, self.baseOldy = playerVoApi:getMapOldPoint()
                            enemyVoApi:deleteEnemy(self.baseOldx, self.baseOldy)
                            local playerBaseVo = worldBaseVoApi:getBaseVo(self.baseOldx, self.baseOldy)
                            local newMid
                            if retTb.data.mid then
                                newMid = tonumber(retTb.data.mid)
                            end
                            if playerBaseVo ~= nil then
                                if newMid == nil then
                                    newMid = playerBaseVo.id
                                end
                                
                                print("移动信息", self.baseOldx, self.baseOldy, px, py)
                                worldBaseVoApi:add(newMid, playerBaseVo.oid, playerBaseVo.name, playerBaseVo.type, playerBaseVo.level, px, py, playerBaseVo.ptEndTime, playerBaseVo.power, playerBaseVo.rank, playerBaseVo.pic, playerBaseVo.allianceName, nil, nil, playerBaseVo.skinId, playerBaseVo.mineExp, nil, playerBaseVo.allianceFlag, playerBaseVo.boomPer, playerBaseVo.bpic, playerBaseVo.apic, playerBaseVo.omegaTeamInfo, playerBaseVo.beDeathFightNum, playerBaseVo.wallId) --添加新的Vo
                                worldBaseVoApi:removeBaseVo(self.baseOldx, self.baseOldy) --移除旧的Vo
                            elseif retTb.data.oldland then
                                local oldland = retTb.data.oldland
                                local level = tonumber(oldland.level)
                                local protect = tonumber(oldland.protect)
                                local allianceFlag = oldland.allianceFlag
                                local boomPer = oldland.boomPer
                                if tonumber(oldland.oid) == playerVoApi:getUid() then --玩家自己
                                    level = playerVoApi:getPlayerLevel()
                                    protect = playerVoApi:getProtectEndTime()
                                    if base.allianceFlagSwitch == 1 and allianceVoApi then
                                        local selfAlliance = allianceVoApi:getSelfAlliance()
                                        if selfAlliance then
                                            allianceFlag = selfAlliance.allianceFlag
                                        end
                                    end
                                    if boomVoApi then
                                        boomPer = boomVoApi:getBoomPercent() * 100
                                    end
                                end
                                
                                worldBaseVoApi:add(newMid, tonumber(oldland.oid), oldland.name, tonumber(oldland.type), level, px, py, protect, tonumber(oldland.power), tonumber(oldland.rank), tonumber(oldland.pic), oldland.alliance, nil, nil, tonumber(oldland.skinId), 0, nil, allianceFlag, boomPer, oldland.bpic, oldland.apic, oldland.omegaTeamInfo, oldland.beDeathFightNum,tonumber(oldland.wallId)) --添加新的Vo
                            end
                            local ppoint = self:toPiexl(ccp(self.baseOldx, self.baseOldy))
                            local areaX = math.ceil(ppoint.x / 1000)
                            local areaY = math.ceil(ppoint.y / 1000)
                            
                            if self.curShowBases[areaX * 1000 + areaY] ~= nil then --显示在屏幕上
                                local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][self.baseOldx * 1000 + self.baseOldy]
                                if playerBaseSp ~= nil then
                                    self:forbidAllTouch()
                                    local function baseMoveUpCallBack()
                                        local newPixelPoint = self:toPiexl(ccp(px, py))
                                        playerBaseSp:setPosition(ccp(newPixelPoint.x, self.worldSize.height - newPixelPoint.y)) --基地改变坐标
                                        self.clayer:reorderChild(playerBaseSp, 10 + py)
                                        self.curShowBases[areaX * 1000 + areaY][self.baseOldx * 1000 + self.baseOldy] = nil
                                        local newPixelPt = self:toPiexl(ccp(px, py))
                                        local newAreaX = math.ceil(newPixelPt.x / 1000)
                                        local newAreaY = math.ceil(newPixelPt.y / 1000)
                                        self.curShowBases[newAreaX * 1000 + newAreaY][px * 1000 + py] = playerBaseSp
                                        -- 海域战争期间,是否改变保护罩颜色
                                        if allianceDomainVoApi:checkIsDomainWarStart() == true and playerBaseSp:getChildByTag(102) ~= nil then
                                            local protectedSp = tolua.cast(playerBaseSp:getChildByTag(102), "CCSprite")
                                            if protectedSp then
                                                if playerBaseVo and allianceDomainVoApi:checkUserCanAttackFly(playerBaseVo.level, playerBaseVo.allianceName, px, py) == true then
                                                    protectedSp:setColor(G_ColorRed)
                                                else
                                                    protectedSp:setColor(G_ColorWhite)
                                                end
                                            end
                                        end
                                        local function baseMoveDownCallBack()
                                            G_showTipsDialog(getlocal("promptIslandMove", {px, py}), 28)
                                            self:allowAllTouch()
                                        end
                                        baseMoveVoApi:playBaseMoveEffect(playerBaseSp,baseMoveVoApi:getUseMoveId(),2,baseMoveDownCallBack)
                                    end
                                    baseMoveVoApi:playBaseMoveEffect(playerBaseSp,baseMoveVoApi:getUseMoveId(),1,baseMoveUpCallBack)
                                end
                            else
                                local tmpDataTb = {}
                                local newPixelPt = self:toPiexl(ccp(px, py))
                                local newAreaX = math.ceil(newPixelPt.x / 1000)
                                local newAreaY = math.ceil(newPixelPt.y / 1000)
                                local curUserBaseVo = worldBaseVoApi:getBaseVo(px, py)
                                print("~~~~~~~~~~~isHere????", curUserBaseVo.boomPer)
                                tmpDataTb[newAreaX * 1000 + newAreaY] = {[px * 1000 + py] = curUserBaseVo}
                                self:realShowBase(tmpDataTb, true)
                                if self.curShowBases[newAreaX * 1000 + newAreaY] ~= nil then
                                    local playerBaseSp = self.curShowBases[newAreaX * 1000 + newAreaY][px * 1000 + py]
                                    if playerBaseSp ~= nil then
                                        playerBaseSp:setVisible(false)
                                        self:forbidAllTouch()
                                        local function baseMoveDownCallBack()
                                            G_showTipsDialog(getlocal("promptIslandMove", {px, py}), 28)
                                            self:allowAllTouch()
                                        end
                                        baseMoveVoApi:playBaseMoveEffect(playerBaseSp,baseMoveVoApi:getUseMoveId(),2,baseMoveDownCallBack)
                                    end
                                end
                            end
                            --更改用户基地坐标
                            playerVoApi:setBasePos(px, py)
                            -- 清除附近据点的信息
                            nearSearchVoApi:clearNearTb()
                            
                            if playerBaseVo ~= nil then--不加载自己的基地直接搬家的情况很少，这里不刷新了
                                local params = {uid = playerVoApi:getUid(), oldx = self.baseOldx, oldy = self.baseOldy, newx = px, newy = py, id = playerBaseVo.id, oid = playerBaseVo.oid, name = playerBaseVo.name, type = playerBaseVo.type, level = playerBaseVo.level, x = playerBaseVo.x, y = playerBaseVo.y, ptEndTime = playerBaseVo.ptEndTime, power = playerBaseVo.power, rank = playerBaseVo.rank, pic = playerBaseVo.pic, allianceName = playerBaseVo.allianceName, nil, nil, skinId = playerBaseVo.skinId, allianceFlag = playerBaseVo.allianceFlag, boomPer = playerBaseVo.boomPer, bpic = playerBaseVo.bpic, apic = playerBaseVo.apic, baseMoveId=baseMoveVoApi:getUseMoveId()}
                                
                                chatVoApi:sendUpdateMessage(3, params) --搬家后发通知给全服
                            elseif retTb.data.oldland then
                                local oldland = retTb.data.oldland
                                local params = {uid = playerVoApi:getUid(), oldx = self.baseOldx, oldy = self.baseOldy, newx = px, newy = py, id = tonumber(oldland.id), oid = tonumber(oldland.oid), name = oldland.name, type = tonumber(oldland.type), level = tonumber(oldland.level), x = tonumber(oldland.x), y = tonumber(oldland.y), ptEndTime = tonumber(oldland.protect), power = tonumber(oldland.power), rank = tonumber(oldland.rank), pic = tonumber(oldland.pic), allianceName = oldland.alliance, nil, nil, skinId = tonumber(oldland.skin), allianceFlag = oldland.allianceFlag, boomPer = oldland.boomPer, bpic = oldland.bpic, apic = oldland.apic, baseMoveId=baseMoveVoApi:getUseMoveId()}
                                
                                chatVoApi:sendUpdateMessage(3, params) --搬家后发通知给全服
                            end
                            helpDefendVoApi:clear()--清空协防
                            eventDispatcher:dispatchEvent("user.basemove")
                        end
                    end
                end
                if SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots()) > 0 then
                    smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("randomMoveIslandError1"), nil, 4)
                elseif helpDefendVoApi:isHasArrive() then
                    smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("backstage2007"), nil, 4)
                else
                    self.baseOldx, self.baseOldy = playerVoApi:getMapX(), playerVoApi:getMapY()
                    socketHelper:baseChange(baseChangeCallback, px, py)
                    if invaderVoApi and invaderVoApi:isOpen() > 0 then
                        if bagVoApi:getItemNumId(16) > 0 then
                            -- print("~~~~~~~~~国土保卫战期间迁城消耗的道具数量：",1)
                            local events = {invader_3 = {type = 1, value = 1}}
                            statisticsHelper:behaviorEvents(events)
                            statisticsHelper:behaviorEvents({}, 1, 1, "invader_3")
                        else
                            -- print("~~~~~~~~~国土保卫战期间迁城消耗的钻石数量：",gemsCost)
                            local events = {invader_4 = {type = 2, value = gemsCost}}
                            statisticsHelper:behaviorEvents(events)
                            statisticsHelper:behaviorEvents({}, 2, gemsCost, "invader_4")
                        end
                    end
                end
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callBack, getlocal("dialog_title_prompt"), descStr, nil, 4)
    end
    local fadeOut = CCFadeTo:create(0.5, 100)
    local fadeIn = CCFadeTo:create(0.5, 255)
    local delayTime = CCDelayTime:create(0.5)
    local callFunc = CCCallFunc:create(callBack)
    local arr = CCArray:create()
    arr:addObject(delayTime)
    arr:addObject(fadeIn)
    arr:addObject(fadeOut)
    arr:addObject(callFunc)
    local seq = CCSequence:create(arr)
    selectSp:runAction(seq)
end

function worldScene:changeBaseRandom(oldx, oldy, newx, newy, uid, tb)
    
    -- 搬家之后也需要往下走，init新的vo，移除旧的vo
    -- if SizeOfTable(self.curShowBases)==0 then
    -- worldBaseVoApi:removeBaseVo(oldx,oldy) --移除旧的Vo
    -- print("self.curShowBases size ",SizeOfTable(self.curShowBases))
    -- do return end
    -- end
    
    local playerBaseVo = worldBaseVoApi:getBaseVo(oldx, oldy)
    -- if playerBaseVo==nil and uid~=nil then
    if playerBaseVo == nil and uid ~= nil and uid ~= playerVoApi:getUid() and tb ~= nil then
        --不是自己的基地
        playerBaseVo = worldBaseVo:new(tb.id, tb.oid, tb.name, tb.type, tb.level, tb.x, tb.y, tb.ptEndTime, tb.power, tb.rank, tb.pic, tb.allianceName, nil, nil, tb.skinId, tb.mineExp, nil, tb.allianceFlag, tb.boomPer, tb.bpic, tb.apic, tb.omegaTeamInfo, tb.beDeathFightNum)
    end

    local baseMoveId = nil
    if tb and tb.baseMoveId then
        baseMoveId = tb.baseMoveId
    end
    
    if playerBaseVo ~= nil then
        local ppoint = self:toPiexl(ccp(oldx, oldy))
        local areaX = math.ceil(ppoint.x / 1000)
        local areaY = math.ceil(ppoint.y / 1000)
        if self.curShowBases[areaX * 1000 + areaY] ~= nil then --显示在屏幕上
            local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][oldx * 1000 + oldy]
            if playerBaseSp ~= nil then
                local newPixelPoint = self:toPiexl(ccp(newx, newy))
                self.curShowBases[areaX * 1000 + areaY][oldx * 1000 + oldy] = nil
                local newPixelPt = self:toPiexl(ccp(newx, newy))
                local newAreaX = math.ceil(newPixelPt.x / 1000)
                local newAreaY = math.ceil(newPixelPt.y / 1000)
                if self.curShowBases[newAreaX * 1000 + newAreaY] ~= nil then -- 新坐标的地图区域目前本机已经加载了，需要显示传送动画
                    local function baseMoveDownCallBack()
                        playerBaseSp:removeFromParentAndCleanup(true)
                        worldBaseVoApi:add(playerBaseVo.id, playerBaseVo.oid, playerBaseVo.name, playerBaseVo.type, playerBaseVo.level, newx, newy, playerBaseVo.ptEndTime, playerBaseVo.power, playerBaseVo.rank, playerBaseVo.pic, playerBaseVo.allianceName, nil, nil, playerBaseVo.skinId, playerBaseVo.mineExp, playerBaseVo.richLv, playerBaseVo.allianceFlag, playerBaseVo.boomPer, playerBaseVo.bpic, playerBaseVo.apic, playerBaseVo.omegaTeamInfo, playerBaseVo.beDeathFightNum,playerBaseVo.wallId) --添加新的Vo
                        local tmpDataTb = {}
                        tmpDataTb[newAreaX * 1000 + newAreaY] = {[newx * 1000 + newy] = worldBaseVoApi:getBaseVo(newx, newy)}
                        self:realShowBase(tmpDataTb, true)
                        local playerBaseSpNew = self.curShowBases[newAreaX * 1000 + newAreaY][newx * 1000 + newy]
                        if playerBaseSpNew ~= nil then
                            playerBaseSpNew:setVisible(false)
                            baseMoveVoApi:playBaseMoveEffect(playerBaseSpNew,baseMoveId,2)
                        end
                    end
                    baseMoveVoApi:playBaseMoveEffect(playerBaseSp,baseMoveId,1,baseMoveDownCallBack)
                else
                    worldBaseVoApi:add(playerBaseVo.id, playerBaseVo.oid, playerBaseVo.name, playerBaseVo.type, playerBaseVo.level, newx, newy, playerBaseVo.ptEndTime, playerBaseVo.power, playerBaseVo.rank, playerBaseVo.pic, playerBaseVo.allianceName, nil, nil, playerBaseVo.skinId, playerBaseVo.mineExp, playerBaseVo.richLv, playerBaseVo.allianceFlag, playerBaseVo.boomPer, playerBaseVo.bpic, playerBaseVo.apic, playerBaseVo.omegaTeamInfo, playerBaseVo.beDeathFightNum,playerBaseVo.wallId) --添加新的Vo
                    
                    local function baseMoveDownCallBack()
                        playerBaseSp:removeFromParentAndCleanup(true)
                    end
                    baseMoveVoApi:playBaseMoveEffect(playerBaseSp,baseMoveId,1,baseMoveDownCallBack)
                end
            end
        else
            local tmpDataTb = {}
            local newPixelPt = self:toPiexl(ccp(newx, newy))
            local newAreaX = math.ceil(newPixelPt.x / 1000)
            local newAreaY = math.ceil(newPixelPt.y / 1000)
            worldBaseVoApi:add(playerBaseVo.id, playerBaseVo.oid, playerBaseVo.name, playerBaseVo.type, playerBaseVo.level, newx, newy, playerBaseVo.ptEndTime, playerBaseVo.power, playerBaseVo.rank, playerBaseVo.pic, playerBaseVo.allianceName, nil, nil, playerBaseVo.skinId, playerBaseVo.mineExp, playerBaseVo.richLv, playerBaseVo.allianceFlag, playerBaseVo.boomPer, playerBaseVo.bpic, playerBaseVo.apic, playerBaseVo.omegaTeamInfo, playerBaseVo.beDeathFightNum,playerBaseVo.wallId) --添加新的Vo
            tmpDataTb[newAreaX * 1000 + newAreaY] = {[newx * 1000 + newy] = worldBaseVoApi:getBaseVo(newx, newy)}
            if self.curShowBases[newAreaX * 1000 + newAreaY] ~= nil then
                worldBaseVoApi:add(playerBaseVo.id, playerBaseVo.oid, playerBaseVo.name, playerBaseVo.type, playerBaseVo.level, newx, newy, playerBaseVo.ptEndTime, playerBaseVo.power, playerBaseVo.rank, playerBaseVo.pic, playerBaseVo.allianceName, nil, nil, playerBaseVo.skinId, playerBaseVo.mineExp, playerBaseVo.richLv, playerBaseVo.allianceFlag, playerBaseVo.boomPer, playerBaseVo.bpic, playerBaseVo.apic, playerBaseVo.omegaTeamInfo, playerBaseVo.beDeathFightNum,playerBaseVo.wallId) --添加新的Vo
                self:realShowBase(tmpDataTb, true)
                local playerBaseSpNew = self.curShowBases[newAreaX * 1000 + newAreaY][newx * 1000 + newy]
                if playerBaseSpNew ~= nil then
                    playerBaseSpNew:setVisible(false)
                    baseMoveVoApi:playBaseMoveEffect(playerBaseSpNew,baseMoveId,2)
                end
            end
        end
        worldBaseVoApi:removeBaseVo(oldx, oldy) --移除旧的Vo
        if playerBaseVo.oid == playerVoApi:getUid() then --自己搬家发通知给全服
            local params = {uid = playerVoApi:getUid(), oldx = oldx, oldy = oldy, newx = newx, newy = newy, id = playerBaseVo.id, oid = playerBaseVo.oid, name = playerBaseVo.name, type = playerBaseVo.type, level = playerBaseVo.level, x = playerBaseVo.x, y = playerBaseVo.y, ptEndTime = playerBaseVo.ptEndTime, power = playerBaseVo.power, rank = playerBaseVo.rank, pic = playerBaseVo.pic, allianceName = playerBaseVo.allianceName, nil, nil, skinId = playerBaseVo.skinId, allianceFlag = playerBaseVo.allianceFlag, boomPer = playerBaseVo.boomPer, bpic = playerBaseVo.bpic, apic = playerBaseVo.apic, baseMoveId=baseMoveVoApi:getUseMoveId()}
            chatVoApi:sendUpdateMessage(3, params)
        end
    end
end

function worldScene:addProtect(x, y, uid, edTime, name)
    local mapx, mapy, oid, endTime
    if uid == nil then
        mapx = playerVoApi:getMapX()
        mapy = playerVoApi:getMapY()
        oid = playerVoApi:getUid()
        endTime = playerVoApi:getProtectEndTime()
    else
        mapx = x
        mapy = y
        oid = uid
        endTime = edTime
    end
    local playerBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
    if playerBaseVo ~= nil and playerBaseVo.type == 6 and playerBaseVo.oid == oid then
        playerBaseVo.ptEndTime = endTime
    end
    if uid == nil then --玩家自己加了保护要通知全服
        local params = {uid = playerVoApi:getUid(), x = playerVoApi:getMapX(), y = playerVoApi:getMapY(), endTime = endTime, name = playerVoApi:getPlayerName()}
        chatVoApi:sendUpdateMessage(1, params)
    end
    if playerBaseVo ~= nil and playerBaseVo.type == 6 then
        for k, v in pairs(self.curShowBases) do
            for kk, vv in pairs(v) do
                local baseVo = worldBaseVoApi:getBaseVo(math.floor(kk / 1000), kk % 1000)
                if baseVo and (baseVo.oid == oid or baseVo.name == name) and baseVo.type == 6 then
                    if vv:getChildByTag(102) == nil then
                        local protectedSp = CCSprite:createWithSpriteFrameName("ShieldingShape_new.png")
                        protectedSp:setAnchorPoint(ccp(0.5, 0.5))
                        protectedSp:setPosition(ccp(vv:getContentSize().width / 2, vv:getContentSize().height / 2 + 8))
                        protectedSp:setTag(102)
                        protectedSp:setScale(0.9)
                        vv:addChild(protectedSp)
                        -- 大号，需要检测是否报名海域战争，如果可被打飞，则保护罩为红色（失效）
                        if allianceDomainVoApi:checkUserCanAttackFly(baseVo.level, baseVo.allianceName, baseVo.x, baseVo.y) == true then
                            protectedSp:setColor(G_ColorRed)
                        end
                    else
                        -- 海域战争期间,是否改变保护罩颜色
                        if allianceDomainVoApi:checkIsDomainWarStart() == true then
                            local protectedSp = tolua.cast(vv:getChildByTag(102), "CCSprite")
                            if protectedSp then
                                if allianceDomainVoApi:checkUserCanAttackFly(baseVo.level, baseVo.allianceName, mapx, mapy) == true then
                                    protectedSp:setColor(G_ColorRed)
                                else
                                    protectedSp:setColor(G_ColorWhite)
                                end
                            end
                        end
                    end
                    do return end
                end
            end
        end
    end
end

function worldScene:removeProtect(x, y, uid, name)
    local mapx, mapy, oid
    if uid == nil then
        mapx = playerVoApi:getMapX()
        mapy = playerVoApi:getMapY()
        oid = playerVoApi:getUid()
    else
        mapx = x
        mapy = y
        oid = uid
    end
    local playerBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
    if playerBaseVo == nil then
        do return end
    end
    --先判断自己是不是有保护
    if oid == playerVoApi:getUid() then
        if playerBaseVo.ptEndTime > 0 and playerBaseVo.ptEndTime >= base.serverTime then
            --G_dayin(playerBaseVo)
            worldBaseVoApi:updateBaseVoProtectEndTime(playerBaseVo.x, playerBaseVo.y, 0)
        else
            do return end
        end
    end
    if playerBaseVo ~= nil and playerBaseVo.type == 6 and playerBaseVo.oid == oid then
        playerBaseVo.ptEndTime = 0
    end
    if oid == playerVoApi:getUid() then --玩家自己移除了保护，发消息通知全服
        local params = {uid = playerVoApi:getUid(), x = playerVoApi:getMapX(), y = playerVoApi:getMapY(), endTime = 0, name = playerVoApi:getPlayerName()}
        chatVoApi:sendUpdateMessage(2, params)
        -- 移除buff显示
        useItemSlotVoApi:remove(14)
    end
    if playerBaseVo ~= nil and playerBaseVo.type == 6 then
        for k, v in pairs(self.curShowBases) do
            for kk, vv in pairs(v) do
                local baseVo = worldBaseVoApi:getBaseVo(math.floor(kk / 1000), kk % 1000)
                if baseVo and (baseVo.oid == oid or baseVo.name == name) and baseVo.type == 6 then
                    if oid == playerVoApi:getUid() then
                        print("remove 102 sp")
                        if vv:getChildByTag(102) ~= nil then
                            tolua.cast(vv:getChildByTag(102), "CCSprite"):removeFromParentAndCleanup(true)
                        end
                    else
                        vv:removeFromParentAndCleanup(true)
                        self.curShowBases[k][kk] = nil
                        local tmpDataTb = {}
                        local newPixelPt = self:toPiexl(ccp(mapx, mapy))
                        local newAreaX = math.ceil(newPixelPt.x / 1000)
                        local newAreaY = math.ceil(newPixelPt.y / 1000)
                        tmpDataTb[newAreaX * 1000 + newAreaY] = {[mapx * 1000 + mapy] = worldBaseVoApi:getBaseVo(mapx, mapy)}
                        self:realShowBase(tmpDataTb, true)
                    end
                    do return end
                end
            end
        end
    end
end

function worldScene:updateUserName(x, y, uid, uName)
    local mapx, mapy, oid, userName
    if uid == nil then
        mapx = playerVoApi:getMapX()
        mapy = playerVoApi:getMapY()
        oid = playerVoApi:getUid()
        userName = ""
        if playerVoApi:getPlayerName() then
            userName = G_getShowNameForGm(playerVoApi:getUid(), playerVoApi:getPlayerName()) --获取自己玩家名称
        end
        for k, v in pairs(self.curShowBases) do
            for kk, vv in pairs(v) do
                if mapx == math.floor(kk / 1000) and mapy == kk % 1000 then
                    local curBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
                    if curBaseVo ~= nil and curBaseVo.type == 6 and curBaseVo.oid == oid then
                        local userNameSp = vv:getChildByTag(100)
                        local lvLb = tolua.cast(userNameSp:getChildByTag(1002), "CCLabelTTF")
                        lvLb:setString(playerVoApi:getPlayerLevel())
                        local nameLb = tolua.cast(userNameSp:getChildByTag(1001), "CCLabelTTF")
                        nameLb:setString(userName)
                        local nameSpW = math.max(G_getW(userNameSp), nameLb:getContentSize().width + 90)
                        userNameSp:setContentSize(CCSizeMake(nameSpW, 59))
                        nameLb:setPosition(getCenterPoint(userNameSp))
                        nameLb:setPositionX(nameSpW*0.5+26)
                    end
                end
            end
        end
    else
        mapx = x
        mapy = y
        oid = uid
        userName = G_getShowNameForGm(uid, uName) or "*****"
        local playerBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
        for k, v in pairs(self.curShowBases) do
            for kk, vv in pairs(v) do
                if mapx == math.floor(kk / 1000) and mapy == kk % 1000 then
                    local curBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
                    if curBaseVo ~= nil and curBaseVo.type == 6 and curBaseVo.oid == oid then
                        local userNameSp = vv:getChildByTag(100)
                        local lvLb = tolua.cast(userNameSp:getChildByTag(1002), "CCLabelTTF")
                        lvLb:setString(curBaseVo.level)
                        local lb = tolua.cast(userNameSp:getChildByTag(1001), "CCLabelTTF")
                        lb:setString(userName)
                    end
                end
            end
        end
        
    end
    local playerBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
    if playerBaseVo ~= nil and playerBaseVo.type == 6 and playerBaseVo.oid == oid then
        playerBaseVo.name = userName
    end
    
end

function worldScene:updateUserIsFallState()
    if base.youhuaSwitch == 1 and base.switchBoom == 1 then
        local mapx, mapy, oid
        mapx = playerVoApi:getMapX()
        mapy = playerVoApi:getMapY()
        oid = playerVoApi:getUid()
        for k, v in pairs(self.curShowBases) do
            for kk, vv in pairs(v) do
                if mapx == math.floor(kk / 1000) and mapy == kk % 1000 then
                    local curBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
                    if curBaseVo ~= nil and curBaseVo.type == 6 and curBaseVo.oid == oid then
                        local barX, barY
                        local barSp = tolua.cast(vv, "CCSprite"):getChildByTag(106)
                        if barSp ~= nil then
                            barX = barSp:getPositionX()
                            barY = barSp:getPositionY()
                            
                            local bkg = tolua.cast(barSp, "CCSprite"):getChildByTag(1)
                            if bkg ~= nil then
                                bkg:removeFromParentAndCleanup(true)
                                bkg = nil
                            end
                            barSp:removeFromParentAndCleanup(true)
                            barSp = nil
                        end
                        
                        if barX and barY then
                            local per = boomVoApi:getBoomPercent() * 100
                            local perStr
                            local noFull = per < boomVoApi.FALL_PERCENT * 100
                            if noFull then
                                perStr = "worldBoom_barRed.png"
                            else
                                perStr = "worldBoom_barGreen.png"
                            end
                            
                            local boomPerSp = CCSprite:createWithSpriteFrameName(perStr)
                            boomPerSp:setTag(106)
                            boomPerSp:setAnchorPoint(ccp(0, 0.5))
                            boomPerSp:setPosition(barX, barY)
                            vv:addChild(boomPerSp, 11)
                            
                            local scale = 1 - per / 100
                            if scale > 0 then
                                local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(1, 1, 1, 1), function()end)
                                bkg:setContentSize(CCSizeMake(boomPerSp:getContentSize().width, boomPerSp:getContentSize().height))
                                bkg:setAnchorPoint(ccp(1, 0.5))
                                bkg:setScaleX(scale)
                                bkg:setPosition(boomPerSp:getContentSize().width, boomPerSp:getContentSize().height / 2)
                                boomPerSp:addChild(bkg)
                                bkg:setTag(1)
                            end

                            boomPerSp:setVisible(per<100)
                            
                        end
                    end
                end
            end
        end
    end
end

function worldScene:updateAllianceName(x, y, uid, aName)
    local mapx, mapy, oid, allianceName
    if uid == nil then
        mapx = playerVoApi:getMapX()
        mapy = playerVoApi:getMapY()
        oid = playerVoApi:getUid()
        allianceName = ""
        local alliance = allianceVoApi:getSelfAlliance()
        if alliance and alliance.name then
            allianceName = alliance.name --获取自己的公会名
        end
    else
        mapx = x
        mapy = y
        oid = uid
        allianceName = aName or getlocal("alliance_info_content")
        local playerBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
        for k, v in pairs(self.curShowBases) do
            for kk, vv in pairs(v) do
                if mapx == math.floor(kk / 1000) and mapy == kk % 1000 then
                    local curBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
                    if curBaseVo ~= nil and curBaseVo.type == 6 then
                        if(base.allianceFlagSwitch == 1)then
                            if allianceName == getlocal("alliance_info_content") and curBaseVo.oid == playerVoApi:getUid() then
                                if tolua.cast(vv, "CCSprite"):getChildByTag(103) ~= nil then
                                    
                                    tolua.cast(vv:getChildByTag(103), "CCSprite"):removeFromParentAndCleanup(true)
                                end
                            elseif allianceVoApi:getSelfAlliance() and allianceName == allianceVoApi:getSelfAlliance().name and curBaseVo.oid == playerVoApi:getUid() then
                                if tolua.cast(vv, "CCSprite"):getChildByTag(103) == nil then
                                    local userNameSp = vv:getChildByTag(100)
                                    local allianceSp, allianceIcon = allianceFlagVoApi:getCurFlagAndIcon()
                                    
                                    local allianceSpBefore = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
                                    allianceSp:setScale(allianceSpBefore:getContentSize().width / allianceSp:getContentSize().width)
                                    allianceSp:setAnchorPoint(ccp(1, 0.5))
                                    allianceSp:setPosition(ccp(userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, vv:getContentSize().height - 16))
                                    
                                    allianceIcon:setAnchorPoint(ccp(0.5, 0.5))
                                    allianceIcon:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height / 2 + 15)
                                    allianceSp:addChild(allianceIcon, 1)
                                    
                                    local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
                                    pole:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height + 12)
                                    pole:setAnchorPoint(ccp(0.5, 1))
                                    allianceSp:addChild(pole, -1)
                                    
                                    vv:addChild(allianceSp, 2)
                                    allianceSp:setTag(103)
                                end
                            end
                        else
                            if allianceName == getlocal("alliance_info_content") then
                                if tolua.cast(vv, "CCSprite"):getChildByTag(103) ~= nil then
                                    
                                    tolua.cast(vv:getChildByTag(103), "CCSprite"):removeFromParentAndCleanup(true)
                                end
                            elseif allianceVoApi:getSelfAlliance() and allianceName == allianceVoApi:getSelfAlliance().name then
                                if tolua.cast(vv, "CCSprite"):getChildByTag(103) == nil then
                                    local userNameSp = vv:getChildByTag(100)
                                    local allianceSp = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
                                    allianceSp:setAnchorPoint(ccp(1, 0.5))
                                    allianceSp:setPosition(ccp(userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, vv:getContentSize().height - 12))
                                    vv:addChild(allianceSp)
                                    allianceSp:setTag(103)
                                end
                            end
                        end
                    end
                end
            end
        end
        
    end
    local playerBaseVo = worldBaseVoApi:getBaseVo(mapx, mapy)
    if playerBaseVo ~= nil and playerBaseVo.type == 6 and playerBaseVo.oid == oid then
        playerBaseVo.allianceName = allianceName
    end
    
end
--修改地图上自己的名字
function worldScene:addSelfAllianceName()
    local playerBaseVo = worldBaseVoApi:getBaseVo(playerVoApi:getMapX(), playerVoApi:getMapY())
    if playerBaseVo ~= nil and playerBaseVo.type == 6 then
        local alliance = allianceVoApi:getSelfAlliance()
        if alliance and alliance.name then
            playerBaseVo.allianceName = alliance.name --获取自己的公会名
        end
    end
end

function worldScene:addAllianceSp()
    for k, v in pairs(self.curShowBases) do
        for kk, vv in pairs(v) do
            local curBaseVo = worldBaseVoApi:getBaseVo(math.floor(kk / 1000), kk % 1000)
            if(base.allianceFlagSwitch == 1)then
                if curBaseVo ~= nil and curBaseVo.type == 6 and curBaseVo.oid == playerVoApi:getUid() then
                    if tolua.cast(vv, "CCSprite"):getChildByTag(103) == nil then
                        local userNameSp = vv:getChildByTag(100)
                        local allianceSp, allianceIcon = allianceFlagVoApi:getCurFlagAndIcon()

                        local allianceSpPosX, allianceSpPosY = userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, userNameSp:getPositionY() + userNameSp:getContentSize().height / 2 - 4
                        
                        local allianceSpBefore = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
                        allianceSp:setScale(allianceSpBefore:getContentSize().width / allianceSp:getContentSize().width)
                        allianceSp:setAnchorPoint(ccp(1, 0.5))
                        allianceSp:setPosition(allianceSpPosX, allianceSpPosY)
                        
                        allianceIcon:setAnchorPoint(ccp(0.5, 0.5))
                        allianceIcon:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height / 2 + 15)
                        allianceSp:addChild(allianceIcon, 1)
                        
                        local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
                        pole:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height + 12)
                        pole:setAnchorPoint(ccp(0.5, 1))
                        allianceSp:addChild(pole, -1)
                        
                        vv:addChild(allianceSp, 2)
                        allianceSp:setTag(103)
                    end
                end
                -- if(curBaseVo~=nil and curBaseVo.type==6 and allianceVoApi:getSelfAlliance() and curBaseVo.allianceName==allianceVoApi:getSelfAlliance().name and curBaseVo.oid~=playerVoApi:getUid())then -- 如果本人有工会 且和本人一个公会的设置颜色
                --     local userNameSp=vv:getChildByTag(100)
                --     local lb=tolua.cast(userNameSp:getChildByTag(1001),"CCLabelTTF")
                --     lb:setColor(G_ColorBlue2)
                -- end
            else
                if curBaseVo ~= nil and curBaseVo.type == 6 and curBaseVo.allianceName == allianceVoApi:getSelfAlliance().name then
                    if tolua.cast(vv, "CCSprite"):getChildByTag(103) == nil then
                        local userNameSp = vv:getChildByTag(100)
                        local allianceSp = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
                        allianceSp:setAnchorPoint(ccp(1, 0.5))
                        allianceSp:setPosition(ccp(userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, vv:getContentSize().height - 12))
                        vv:addChild(allianceSp)
                        allianceSp:setTag(103)
                    end
                end
            end
        end
    end
end
function worldScene:removeAllianceSp()
    for k, v in pairs(self.curShowBases) do
        for kk, vv in pairs(v) do
            local curBaseVo = worldBaseVoApi:getBaseVo(math.floor(kk / 1000), kk % 1000)
            if(base.allianceFlagSwitch == 1)then
                if curBaseVo ~= nil and curBaseVo.type == 6 and curBaseVo.oid == playerVoApi:getUid() then
                    if tolua.cast(vv, "CCSprite"):getChildByTag(103) ~= nil then
                        tolua.cast(vv:getChildByTag(103), "CCSprite"):removeFromParentAndCleanup(true)
                    end
                elseif(curBaseVo ~= nil and curBaseVo.type == 6 and curBaseVo.oid ~= playerVoApi:getUid())then -- 自己没有公会 其他所有人设置为其他颜色
                    local userNameSp = vv:getChildByTag(100)
                    local lb = tolua.cast(userNameSp:getChildByTag(1001), "CCLabelTTF")
                    lb:setColor(G_ColorWhite)
                end
            else
                if curBaseVo ~= nil and curBaseVo.type == 6 then
                    if tolua.cast(vv, "CCSprite"):getChildByTag(103) ~= nil then
                        tolua.cast(vv:getChildByTag(103), "CCSprite"):removeFromParentAndCleanup(true)
                    end
                end
            end
        end
    end
end

function worldScene:mineChange(data)
    -- print("mineChange", SizeOfTable(self.curShowBases))
    local needRefresh = false
    for k, v in pairs(data) do
        -- local vo = worldBaseVoApi:getBaseVo(v.x, v.y)
        -- if base.baseSkinSwitch==1 or (vo and vo.type>=1 and vo.type<=5) then  -- 注释，此处不再限制只刷新矿点
        worldBaseVoApi:setBaseExpireTime(v.x, v.y, 0)
        for areaIndex, areaTb in pairs(self.curShowBases) do
            if(needRefresh)then
                break
            end
            for kk, vv in pairs(areaTb) do
                if(math.floor(kk / 1000) == v.x and kk % 1000 == v.y)then
                    needRefresh = true
                    break
                end
            end
        end
        -- end
    end
    if(needRefresh)then
        self.lastRefreshTime = G_getCurDeviceMillTime()
        for k, v in pairs(self.curShowBases) do
            for kk, vv in pairs(v) do
                vv:removeFromParentAndCleanup(true)
                vv = nil
            end
            self.curShowBases[k] = nil
        end
        self.waitShowBase = true
    end
end

function worldScene:refreshMine(data)
    if data then
        for k, v in pairs(data) do
            local areaX, areaY = worldBaseVoApi:getAreaXY(v.x, v.y)
            if self.curShowBases[areaX] then
                local baseSp = self.curShowBases[areaX][areaY]
                local baseVo = worldBaseVoApi:getBaseVo(v.x, v.y)
                if baseSp and baseVo then
                    baseVo.level = v.lv
                    if base.minellvl == 1 and base.wl == 1 and baseVo.mineExp then
                        baseVo.curLv = worldBaseVoApi:getMineLvByBaseLevelAndExp(baseVo.mineExp, baseVo.level)
                    else
                        baseVo.curLv = baseVo.level
                    end
                    local dataTb = {}
                    dataTb[areaX] = {[areaY] = baseVo}
                    self:realShowBase(dataTb)
                end
            end
        end
    end
end
-- 获得当前屏幕中心点在世界地图的位置
function worldScene:getScreenPos()
    local screenCenterPosInClayer = self.clayer:convertToNodeSpace(ccp(G_VisibleSize.width / 2, G_VisibleSize.height / 2))
    local centerRealPos = ccp(screenCenterPosInClayer.x, self.worldSize.height - screenCenterPosInClayer.y)
    local pPos = ccp(math.floor((centerRealPos.x + 80) / 160), math.floor((centerRealPos.y - 60) / 100))
    return pPos
end

-- 每帧检查是否需要生成行军路线
function worldScene:checkTankSlot()
    -- 判断是否支持行军路线
    if G_isShowLineSprite() == false then
        do return end
    end
    -- 判断是否已创建layer
    if self.clayer == nil or self.clayer:isVisible() == false then
        do return end
    end
    -- 10帧检查一次行军路线
    if self.tankLineRefreshTime < 50 then
        self.tankLineRefreshTime = self.tankLineRefreshTime + 1
        do return end
    end
    -- 回归计数器
    self.tankLineRefreshTime = 0
    -- 获取行军队列
    local tankSlot = attackTankSoltVoApi:getAllAttackTankSlots(true)
    -- 判断是否有新添加的
    for k, v in pairs(tankSlot) do
        -- 逐帧判断是否有未初始化完成的路线
        if self.showTankLine[v.slotId] == nil then
            -- 生成行军路线
            self:addTankLineSp(v)
        else
            local nowState, leftTime = attackTankSoltVoApi:getSlotStateAndTime(v)
            if nowState ~= nil and self.tankLineState[v.slotId] ~= nowState then
                -- print("removeTankSlotSp ~= state",v.slotId)
                -- 移除旧路线
                self:removeTankSlotSp(v.slotId)
                -- 生成新路线 (换方向)
                self:addTankLineSp(v)
            elseif leftTime ~= nil and self.showTankLine[v.slotId] ~= v.slotId and leftTime <= 0 then
                -- print("removeTankSlotSp leftTime<0",v.slotId)
                -- 移除旧路线
                self:removeTankSlotSp(v.slotId)
                -- 生成新路线 (换方向)
                self:addTankLineSp(v)
            end
        end
    end
end

-- 每次同步行军队列数据之后，检查是否有需要移除的路线
function worldScene:checkEndTankSlot()
    -- print("worldScene:checkEndTankSlot()")
    -- 判断是否支持行军路线
    if G_isShowLineSprite() == false then
        do return end
    end
    local attackTankSlot = attackTankSoltVoApi:getAllAttackTankSlots(true)
    local tankSlotBySlotId = {}
    for k, v in pairs(attackTankSlot) do
        tankSlotBySlotId[v.slotId] = v.slotId
        -- print("slot id",v.slotId)
    end
    -- 遍历查找是否有需要移除的路线精灵
    for k, v in pairs(self.showTankLine) do
        if tankSlotBySlotId[k] == nil then
            -- print("removeTankSlotSp == nil",k)
            -- 移除路线精灵
            self:removeTankSlotSp(k)
        end
    end
end

-- 添加行军路线
function worldScene:addTankLineSp(slotVo)
    -- 判断集结队列是否需要展示行军路线
    local slotState, leftTime, totalTime = attackTankSoltVoApi:getSlotStateAndTime(slotVo)
    if slotState == 0 then -- 非前进和返航
        -- 则需要判断是否为集结队列
        if armyGatherVoApi:checkIsGatherWait(slotVo) < 0 then
            do return end
        end
    end
    if slotState ~= 1 and slotState ~= 4 then
        self.showTankLine[slotVo.slotId] = slotVo.slotId -- 存储路线精灵
        self.tankLineState[slotVo.slotId] = slotState -- 存储路线状态
        self.tankLineCount = self.tankLineCount + 1
        do return end
    end
    -- print("slotState === ",slotState)
    -- 玩家坐标
    local startPoint
    if slotVo:getStartPoint() == nil then
        local xPos = tonumber(slotVo.captainPos==nil and playerVoApi:getMapX() or slotVo.captainPos[1])
        local yPos = tonumber(slotVo.captainPos==nil and playerVoApi:getMapY() or slotVo.captainPos[2])
        startPoint = CCPointMake(xPos, yPos)
        startPoint = self:toPiexl(ccp(startPoint.x, startPoint.y))
        startPoint = ccp(startPoint.x, self.worldSize.height - startPoint.y)
        slotVo:setStartPoint(startPoint)
    else
        startPoint = slotVo:getStartPoint()
    end
    -- 目标坐标
    local endPoint
    if slotVo:getEndPoint() == nil then
        endPoint = CCPointMake(tonumber(slotVo.targetid[1]), tonumber(slotVo.targetid[2]))
        endPoint = self:toPiexl(ccp(endPoint.x, endPoint.y))
        endPoint = ccp(endPoint.x, self.worldSize.height - endPoint.y)
        slotVo:setEndPoint(endPoint)
    else
        endPoint = slotVo:getEndPoint()
    end
    -- 如果行军状态是4，返航需要调换坐标
    if slotState == 4 then
        local pos = endPoint
        endPoint = startPoint
        startPoint = pos
        pos = nil
    end
    -- openGL实现路线渲染系统
    local tankLineSp = LineSprite:create("boatImage/pressedPkg/tank_slot_line.png")
    tankLineSp:setColor(attackTankSoltVoApi:getFleetLineColor(slotVo))
    tankLineSp:setSpeed(0.13)
    self.clayer:addChild(tankLineSp, 1000)
    tankLineSp:setLine(startPoint, endPoint)
    self.showTankLine[slotVo.slotId] = tankLineSp -- 存储路线精灵
    self.tankLineState[slotVo.slotId] = slotState -- 存储路线状态
    self.tankLineCount = self.tankLineCount + 1
    -- 剩余时间和全部时间必须大于0
    if leftTime > 0 and totalTime > 0 then
        -- 航行距离
        local distance = self:getDistance(startPoint, endPoint)
        -- 航行速度
        local speed = distance / totalTime
        -- 已经航行时间
        local passedTime = totalTime - leftTime
        -- 已经航行的距离
        local passedDistance = speed * passedTime
        -- 起始坐标
        local xOff = ((endPoint.x - startPoint.x) / distance) * passedDistance
        local yOff = ((endPoint.y - startPoint.y) / distance) * passedDistance
        -- 添加行军路线的图标
        function clickTankIcon()
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            if fireLandVoApi:checkIsMyGatherSlot(slotVo)==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fireLand_gatherTroopPrompt1"),28)
                do return end
            end
            self:showTankSlotWarEvent(slotVo)
        end
        local usemSkinId = nil --TODO
        if tradeWarVoApi then
            usemSkinId = tradeWarVoApi:getUsemSkinId()
        end
        -- usemSkinId = nil
        if usemSkinId and G_checkSwitchOpen("tradeWorldSkinSwitch") then
                local directId = tradeWarVoApi:getWorldMapDirectId(startPoint, endPoint)
                -- 使用玩家的皮肤ID
                local shipSp, spName = tradeWarVoApi:getWorldSkinSp(usemSkinId,directId)
                
                -- 创建货船点击处理函数
                local function clickShipIcon()
                    PlayEffect(audioCfg.mouseClick)
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    if fireLandVoApi:checkIsMyGatherSlot(slotVo)==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fireLand_gatherTroopPrompt1"),28)
                        do return end
                    end
                    -- 显示按钮气泡在全局层
                    self:showShipActionBubbleGlobal(slotVo)
                end
                local tankIconBg = LuaCCSprite:createWithSpriteFrameName(spName, clickShipIcon)
                tankIconBg:setAnchorPoint(ccp(0.5,0.5))
                tankIconBg:setPosition(ccp(startPoint.x + xOff, startPoint.y + yOff))
                tankIconBg:setTouchPriority(1)
                tankIconBg:setIsSallow(true)
                tankIconBg:setOpacity(0)
                self.clayer:addChild(tankIconBg, 1001)
                -- local mask = G_addLayerColor(shipClickArea,ccp(0,0),{size = CCSizeMake(G_getW(shipSp,true), G_getH(shipSp,true)),opacity = 120,color = ccc3(255,0,0)})
                
                -- 将货船精灵添加到点击区域上
                shipSp:setAnchorPoint(ccp(0.5, 0.5))
                shipSp:setPosition(ccp(tankIconBg:getContentSize().width / 2, tankIconBg:getContentSize().height / 2))
                tankIconBg:addChild(shipSp, 1)
                
                -- 添加时间显示标签到货船上
                local shipTimeLbl = GetTTFLabel(GetTimeStr(leftTime), 17)
                shipTimeLbl:setAnchorPoint(ccp(0.5, 1))
                shipTimeLbl:setPosition(ccp(tankIconBg:getContentSize().width / 2, tankIconBg:getContentSize().height - 6))
                tankIconBg:addChild(shipTimeLbl, 1)
                shipTimeLbl:setTag(171) 
                shipTimeLbl:setVisible(false)
                
                -- 存储货船图标（替代原来的tankLineIcon存储）
                self.tankLineIcon[slotVo.slotId] = tankIconBg
                
                -- 货船到达目的地移除回调
                local function removeShipCallBack()
                    if tankIconBg ~= nil then
                        self:hideShipActionBubbleGlobal()
                        self.tankLineIcon[slotVo.slotId] = nil
                        tankIconBg:removeFromParentAndCleanup(true)
                        tankIconBg = nil
                    end
                end
                
                -- 货船移动动画
                local shipMoveTo = CCMoveTo:create(leftTime, endPoint)
                local shipRemoveFunc = CCCallFunc:create(removeShipCallBack)
                local shipSeq = CCSequence:createWithTwoActions(shipMoveTo, shipRemoveFunc)
                tankIconBg:runAction(shipSeq)
                --添加行军路线的货船 end
        else
            -- 图标背景
            local tankIconBg = LuaCCSprite:createWithSpriteFrameName("tank_slot_icon.png", clickTankIcon)
            tankIconBg:setAnchorPoint(ccp(0.5, 0))
            tankIconBg:setPosition(ccp(startPoint.x + xOff, startPoint.y + yOff))
            tankIconBg:setTouchPriority(1)
            tankIconBg:setIsSallow(true)
            self.clayer:addChild(tankIconBg, 1001)
            -- 剩余时间显示
            local leftTimeLbl = GetTTFLabel(GetTimeStr(leftTime), 17)
            leftTimeLbl:setAnchorPoint(ccp(0.5, 1))
            leftTimeLbl:setPosition(ccp(tankIconBg:getContentSize().width / 2, tankIconBg:getContentSize().height - 6))
            tankIconBg:addChild(leftTimeLbl, 1)
            leftTimeLbl:setTag(171)
            -- 存储行军图标
            self.tankLineIcon[slotVo.slotId] = tankIconBg
            
            -- 到达目的地 移除自己
            function removeSelfCallBack()
                if tankIconBg ~= nil then
                    self.tankLineIcon[slotVo.slotId] = nil
                    tankIconBg:removeFromParentAndCleanup(true)
                    tankIconBg = nil
                end
            end
            -- 前进动画
            local moveTo = CCMoveTo:create(leftTime, endPoint)
            local removeFunc = CCCallFunc:create(removeSelfCallBack)
            local seq = CCSequence:createWithTwoActions(moveTo, removeFunc)
            tankIconBg:runAction(seq)
        end
    end
    
end

-- 移除行军队列信息图标
function worldScene:removeTankSlotSp(slotIndex)
    if self.showTankLine[slotIndex] ~= nil then
        -- print("remove TankSlot",slotIndex)
        if self.tankLineState[slotIndex] == 1 or self.tankLineState[slotIndex] == 4 then
            self.showTankLine[slotIndex]:removeFromParentAndCleanup(true)
            -- 移除舰队图标
            if self.tankLineIcon[slotIndex] ~= nil then
                self:hideShipActionBubbleGlobal()
                self.tankLineIcon[slotIndex]:removeFromParentAndCleanup(true)
                self.tankLineIcon[slotIndex] = nil
            end
        end
        self.showTankLine[slotIndex] = nil
        self.tankLineState[slotIndex] = nil
        self.tankLineCount = self.tankLineCount - 1
    end
end

-- 显示单一行军信息面板
function worldScene:showTankSlotWarEvent(slotVo)
    if self.clayer:isVisible() == false then
        do return end
    end
    local function closeCallBack()
    end
    local dlayerNum = 4
    if self.oneWarEventTd == nil then
        require "luascript/script/game/scene/gamedialog/warEvent/oneWarEventDialog"
        self.oneWarEventTd = oneWarEventDialog:new()
    end
    local dialog = self.oneWarEventTd:initDialog("PanelHeaderPopup.png", CCSizeMake(600, 270), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), dlayerNum, getlocal("fleetEvent"), slotVo, closeCallBack)
    if dialog then
        dialog:setPosition(getCenterPoint(sceneGame))
        sceneGame:addChild(dialog, dlayerNum)
    end
end

-- 定位行军队列信息图标
function worldScene:showTankSlotSp(slotVo)
    -- print("worldScene:showTankSlotSp()")
    -- 判断图标是否存在
    if self.tankLineIcon == nil then
        do return end
    end
    if slotVo.bs == nil and (slotVo.isGather == 2 or slotVo.isGather == 3 or slotVo.isGather == 4 or slotVo.isGather == 5) then
        local posX = tonumber(slotVo.targetid[1])
        local posY = tonumber(slotVo.targetid[2])
        if posX and posY then
            self:focus(posX, posY)
        end
    else
        for k, v in pairs(self.tankLineIcon) do
            if k == slotVo.slotId then
                local slotPosX = v:getPositionX()
                local slotPosY = v:getPositionY()
                local posX = -(slotPosX - G_VisibleSize.width / 2)
                local posY = -(slotPosY - G_VisibleSize.height / 2)
                local pos = ccp(posX, posY)
                self:focusByTankSlot(pos, v)
                do return end
            end
        end
    end
end

-- 定位行军队列信息图标
function worldScene:focusTankSlotSp(slotVo)
    -- 判断是否支持行军路线
    if G_isShowLineSprite() == false then
        self:showTankSlotWarEvent(slotVo)
    else
        self:showTankSlotSp(slotVo)
        local slotState = attackTankSoltVoApi:getSlotStateAndTime(slotVo)
        if slotState ~= 1 and slotState ~= 4 then
            self:showTankSlotWarEvent(slotVo)
        end
    end
end

function worldScene:getDistance(point1, point2)
    local diffX = point1.x - point2.x
    local diffY = point1.y - point2.y
    local distance = math.sqrt((diffX * diffX) + (diffY * diffY))
    return distance
end

-- 根据行军队列定位图标，坐标是clayer的真实坐标，不是世界地图的虚拟坐标（0，0）-（600，600）
function worldScene:focusByTankSlot(pos, icon)
    self.clayer:setPosition(ccp(pos.x, pos.y))
    self.needFadeEffectPos = worldScene:getScreenPos()
    mainUI:directSignMove(self.needFadeEffectPos)
    self:getNeedShowSps()
    self:checkBound()
    self.waitShowBase = true
    
    local function blinkSlotIconFunc(node)
        -- 图标闪烁
        local delayTime = CCDelayTime:create(0.1)
        local fadeOut = CCTintTo:create(0.3, 80, 80, 80)
        local fadeIn = CCTintTo:create(0.3, 255, 255, 255)
        local acArr = CCArray:create()
        acArr:addObject(delayTime)
        acArr:addObject(fadeOut)
        acArr:addObject(fadeIn)
        acArr:addObject(fadeOut)
        acArr:addObject(fadeIn)
        local seq = CCSequence:create(acArr)
        node:runAction(seq)
    end
    if icon ~= nil then
        -- 定位之后，行军图标闪烁
        blinkSlotIconFunc(icon)
    end
    
    -- 获得当前屏幕位置
    self.preScreenPos = self.clayer:convertToNodeSpace(ccp(G_VisibleSize.width / 2, G_VisibleSize.height / 2))
    -- 区分首次显示
    self.preScreenPos.x = self.preScreenPos.x + 1
    self.preScreenPos.y = self.preScreenPos.y + 1
    self.nowScreenPos = self.preScreenPos
end

--添加金矿倒计时
function worldScene:addDisappearTimeLb(baseSp, mid, x, y)
    if baseSp then

        self.goldMineLeftTimePause = true

        local ppoint = self:toPiexl(ccp(x, y))
        local areaX = math.ceil(ppoint.x / 1000)
        local areaY = math.ceil(ppoint.y / 1000)
        if ppoint.x % 1000 == 0 then
            areaX = areaX + 1
        end
        if ppoint.y % 1000 == 0 then
            areaY = areaY + 1
        end
        if self.leftTimeLbTb[areaX * 1000 + areaY] == nil then
            self.leftTimeLbTb[areaX * 1000 + areaY] = {}
        end
        if self.leftTimeLbTb[areaX * 1000 + areaY][x * 1000 + y] == nil then
            local tipBg = LuaCCScale9Sprite:createWithSpriteFrameName("goldmineTimeBg.png", CCRect(5, 10, 1, 1), function () end)
            tipBg:setContentSize(CCSizeMake(90, 28))
            tipBg:setPosition(ccp(baseSp:getContentSize().width / 2, baseSp:getContentSize().height / 2 - 12))
            tipBg:setTouchPriority(-2)
            tipBg:setIsSallow(false)
            baseSp:addChild(tipBg, 2)
            local lefttime = goldMineVoApi:getGoldMineLeftTime(mid)
            local timeLb = GetTTFLabel(GetTimeStr(lefttime), 20)
            timeLb:setAnchorPoint(ccp(0.5, 0.5))
            timeLb:setPosition(ccp(tipBg:getContentSize().width / 2, tipBg:getContentSize().height / 2))
            -- timeLb:setColor(G_ColorYellowPro)
            tipBg:addChild(timeLb)
            self.leftTimeLbTb[areaX * 1000 + areaY][x * 1000 + y] = timeLb
            --添加粒子动画
            if baseSp:getChildByTag(1022) == nil then
                local starAni = CCParticleSystemQuad:create("public/goldmine/jinkuang.plist")
                starAni:setPosition(baseSp:getContentSize().width / 2, baseSp:getContentSize().height / 2 - 20)
                starAni:setTag(1022)
                starAni:setPositionType(kCCPositionTypeGrouped)
                baseSp:addChild(starAni)
                
                local starAni2 = CCParticleSystemQuad:create("public/goldmine/jinkuang2.plist")
                starAni2:setPosition(starAni:getContentSize().width / 2, -20)
                starAni2:setPositionType(kCCPositionTypeGrouped)
                starAni:addChild(starAni2)
            end
        end
        self.goldMineLeftTimePause = nil
    end
end

function worldScene:removeDisappearTimeLb(x, y)
    self.goldMineLeftTimePause = true
    if self.curShowBases[x] == nil then
        self.leftTimeLbTb[x] = nil
    elseif self.curShowBases[x][y] == nil then
        self.leftTimeLbTb[x][y] = nil
    else
        if self.leftTimeLbTb and self.leftTimeLbTb[x] and self.leftTimeLbTb[x][y] and tolua.cast(self.leftTimeLbTb[x][y], "CCLabelTTF") then
            if self.leftTimeLbTb[x][y]:getParent() then
                self.leftTimeLbTb[x][y]:getParent():removeFromParentAndCleanup(true)
                self.leftTimeLbTb[x][y] = nil
            end
            --添加粒子动画
            local baseSp = self.curShowBases[x][y]
            local starAni = baseSp:getChildByTag(1022)
            if starAni ~= nil then
                starAni:removeAllChildrenWithCleanup(true)
                starAni:removeFromParentAndCleanup(true)
            end
        end
    end
    self.goldMineLeftTimePause = nil
end

function worldScene:refreshChangedMine()
    if self.clayer == nil then
        return
    end
    local areaTb = {}
    local fourPoints = self:get4Points()
    for k, v in pairs(fourPoints) do
        if self.curShowBases[v.x * 1000 + v.y] ~= nil then --只刷新地图上显示出来的矿点
            areaTb[v.x * 1000 + v.y] = v.x * 1000 + v.y
        end
    end
    local needShowInMapTb = {}
    for k, v in pairs(areaTb) do
        local refreshTb = worldBaseVoApi:getBasesByArea(k)
        if refreshTb then
            needShowInMapTb[k] = refreshTb
        end
    end
    self:realShowBase(needShowInMapTb)
end

function worldScene:changeAllianceSp()
    if(base.allianceFlagSwitch ~= 1)then
        do return end
    end
    if allianceVoApi:getSelfAlliance() == nil then
        do return end
    end
    for k, v in pairs(self.curShowBases) do
        for kk, vv in pairs(v) do
            local curBaseVo = worldBaseVoApi:getBaseVo(math.floor(kk / 1000), kk % 1000)
            if curBaseVo ~= nil and curBaseVo.type == 6 then
                if curBaseVo.allianceName == allianceVoApi:getSelfAlliance().name and curBaseVo.oid ~= playerVoApi:getUid() then
                    if tolua.cast(vv, "CCSprite"):getChildByTag(103) ~= nil then
                        tolua.cast(vv:getChildByTag(103), "CCSprite"):removeFromParentAndCleanup(true)
                    end
                    local userNameSp = vv:getChildByTag(100)
                    local allianceSp, allianceIcon = allianceFlagVoApi:getCurFlagAndIcon()
                    
                    local allianceSpBefore = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
                    allianceSp:setScale(allianceSpBefore:getContentSize().width / allianceSp:getContentSize().width)
                    allianceSp:setAnchorPoint(ccp(1, 0.5))
                    allianceSp:setPosition(ccp(userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, vv:getContentSize().height - 16))
                    
                    allianceIcon:setAnchorPoint(ccp(0.5, 0.5))
                    allianceIcon:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height / 2 + 15)
                    allianceSp:addChild(allianceIcon, 1)
                    
                    local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
                    pole:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height + 12)
                    pole:setAnchorPoint(ccp(0.5, 1))
                    allianceSp:addChild(pole, -1)
                    
                    vv:addChild(allianceSp, 2)
                    allianceSp:setTag(103)
                    
                    -- local lb=tolua.cast(userNameSp:getChildByTag(1001),"CCLabelTTF")
                    -- if(lb~=nil)then
                    --     lb:setColor(G_ColorBlue2)
                    -- end
                end
            end
            if curBaseVo ~= nil and curBaseVo.type == 6 and (tostring(curBaseVo.allianceName) == "0" or tostring(vv.allianceName) == "" or curBaseVo.allianceName == getlocal("alliance_info_content")) and curBaseVo.oid ~= playerVoApi:getUid() then
                if tolua.cast(vv, "CCSprite"):getChildByTag(103) ~= nil then
                    tolua.cast(vv:getChildByTag(103), "CCSprite"):removeFromParentAndCleanup(true)
                end
                local userNameSp = vv:getChildByTag(100)
                local lb = tolua.cast(userNameSp:getChildByTag(1001), "CCLabelTTF")
                if(lb ~= nil)then
                    lb:setColor(G_ColorWhite)
                end
            end
        end
    end
end

-- 军团领地选址显示选定框
function worldScene:showAllianceSelectedArea(x, y, px, py)
    
    if base.allianceDomainSwitch ~= 1 then
        do return end
    end
    
    if G_checkClickEnable() == false then
        do return end
    end
    base.setWaitTime = G_getCurDeviceMillTime()
    base:setWait()
    local function clickAreaHandler()
    end
    local selectSp = LuaCCScale9Sprite:createWithSpriteFrameName("world_select_area.png", CCRect(28, 28, 2, 2), clickAreaHandler)
    selectSp:setContentSize(CCSizeMake(163 * 3, 103 * 3))
    selectSp:setAnchorPoint(ccp(0.5, 0.5))
    selectSp:setTouchPriority(5)
    selectSp:setOpacity(0)
    selectSp:setIsSallow(false)
    selectSp:setPosition(ccp(x, self.worldSize.height - y))
    self.clayer:addChild(selectSp, 10)
    
    local function callBack() --弹出移岛确认对话框(指定移岛位置)
        base:cancleWait()
        selectSp:removeFromParentAndCleanup(true)
        selectSp = nil
        
        local flag = worldBaseVoApi:checkSeaCanCreateAllianceDomain(px, py)
        if flag > 0 then
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("allianceDomain_select_area_error_"..flag), nil, 4)
            do return end
        end
        
        -- local descStr=getlocal("allianceDomain_base_move",{px,py})
        -- -- 炸矿消耗
        -- local destroyMineCost = worldBaseVoApi:getAllianceDomainDestroyMineCost(px,py)
        -- if destroyMineCost>0 then
        --     if allianceVoApi:getAlliancePoint()<destroyMineCost then
        --         descStr=getlocal("allianceDomain_base_move_2",{px,py,destroyMineCost})
        --         smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),descStr,nil,4)
        --         do return end
        --     else
        --         descStr=getlocal("allianceDomain_base_move_1",{px,py,destroyMineCost})
        --     end
        -- end
        
        local function callBack()
            local function selectAreaCallBack(data)
                -- 移除旧领地
                self:removeAllianceDomain(data.old)
                -- 搞定新领地
                self:createAllianceDomain(data)
                -- 恢复旧矿点
                self:recoverAllianceDomainMine(data.originalMine)
            end
            local destroyMineCost = worldBaseVoApi:getAllianceDomainDestroyMineCost(px, py)
            allianceDomainVoApi:selectAreaHandler(selectAreaCallBack, px, py, playerVoApi:getPlayerAid(), destroyMineCost)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callBack, getlocal("dialog_title_prompt"), getlocal("allianceDomain_base_move", {px, py}), nil, 4)
    end
    local fadeOut = CCFadeTo:create(0.5, 0)
    local fadeIn = CCFadeTo:create(0.5, 255)
    local delayTime = CCDelayTime:create(0)
    local callFunc = CCCallFunc:create(callBack)
    local arr = CCArray:create()
    arr:addObject(delayTime)
    arr:addObject(fadeIn)
    arr:addObject(fadeOut)
    arr:addObject(callFunc)
    local seq = CCSequence:create(arr)
    selectSp:runAction(seq)
end

-- 领地搬家之后,恢复之前被屏蔽的矿点
function worldScene:recoverAllianceDomainMine(data)
    
    if base.allianceDomainSwitch ~= 1 then
        do return end
    end
    
    if data == nil or type(data) ~= "table" then
        do return end
    end
    
    for k, v in pairs(data) do
        
        local posX, posY = v[2], v[3]
        -- 只有此处数据已初始化，才进行更改
        if worldBaseVoApi:checkHasMapData(posX, posY) == true then
            -- 后端没有传，自己初始化
            v[6] = 0
            v[7] = 0
            v[8] = ""
            v[9] = "0"
            v[10] = "0"
            v[11] = "0"
            v[12] = nil
            v[13] = "0"
            v[14] = 0
            v[15] = 0
            v[16] = 0
            v[17] = "0"
            v[18] = 0
            v[19] = {}
            v[20] = 0
            v[21] = ""
            v[22] = ""
            v[23] = nil
            v[24] = 0
            local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(posX, posY)
            -- 1=id 2=oid 3=name 4=type 5=level 6=x 7=ptEndTime 8=power 9=rank 10=pic 11=allianceName 12=nil 13=nil 14=skinId 15=mineExp 16=nil 17=allianceFlag 18=boomPer 19=bpic 20=apic
            worldBaseVoApi:add(tonumber(v[1]), tonumber(v[7]), v[8], tonumber(v[4]), tonumber(v[5]), tonumber(v[2]), tonumber(v[3]), tonumber(v[10]), tonumber(v[9]), tonumber(v[11]), tonumber(v[12]), v[13], tonumber(v[14]), tonumber(v[15]), skinId, tonumber(v[17]), tonumber(v[18]), v[19], boomPer, v[21], v[22], v[23], v[24])
            -- 创建新的岛屿精灵
            local tmpDataTb = {}
            local curUserBaseVo = worldBaseVoApi:getBaseVo(posX, posY)
            tmpDataTb[areaX * 1000 + areaY] = {[posX * 1000 + posY] = curUserBaseVo}
            self:realShowBase(tmpDataTb, true)
        end
    end
end

-- 添加新的军团领地,新领地9个地块的数据
function worldScene:createAllianceDomain(data)
    
    if base.allianceDomainSwitch ~= 1 then
        do return end
    end
    
    if data == nil or type(data) ~= "table" then
        do return end
    end
    
    if data.new then
        for k, v in pairs(data.new) do
            -- 新数据结构 1=type 2=name 3=allianceName 4=level 5=x 6=y 7=aid
            local posX, posY = v[5], v[6]
            -- 只有此处数据已初始化，才进行更改
            if worldBaseVoApi:checkHasMapData(posX, posY) == true then
                -- 原数据结构 1=id 2=oid 3=name 4=type 5=level 6=x 7=y 8=ptEndTime 9=power 10=rank 11=pic 12=allianceName 13=nil 14=nil 15=skinId 16=mineExp 17=nil 18=allianceFlag 19=boomPer 20=bpic 21=apic 22=omegaTeamInfo 23=beDeathFightNum
                worldBaseVoApi:add(G_getMidByPos(posX, posY), v[7], v[2], v[1], v[4], v[5], v[6], nil, nil, nil, nil, v[3], nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 0) --添加新的Vo
                
                local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(posX, posY)
                
                -- 移除新坐标上的旧矿点
                if self.curShowBases[areaX * 1000 + areaY] ~= nil then
                    local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][posX * 1000 + posY]
                    if playerBaseSp ~= nil then
                        playerBaseSp:removeFromParentAndCleanup(true)
                        playerBaseSp = nil
                        self.curShowBases[areaX * 1000 + areaY][posX * 1000 + posY] = nil
                    end
                end
                
                local tmpDataTb = {}
                local curUserBaseVo = worldBaseVoApi:getBaseVo(posX, posY)
                tmpDataTb[areaX * 1000 + areaY] = {[posX * 1000 + posY] = curUserBaseVo}
                self:realShowBase(tmpDataTb, true)
            end
        end
    end
end

-- 移除旧的军团领地
function worldScene:removeAllianceDomain(posTb)
    
    if base.allianceDomainSwitch ~= 1 then
        do return end
    end
    
    if posTb == nil or type(posTb) ~= "table" then
        do return end
    end
    
    -- 遍历所有坐标点
    for k, v in pairs(posTb) do
        local posX, posY = v[1], v[2]
        -- 只有此处数据已初始化，才进行更改
        if worldBaseVoApi:checkHasMapData(posX, posY) == true then
            -- 删除数据vo
            worldBaseVoApi:removeBaseVo(posX, posY)
            
            local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(posX, posY)
            -- 删除精灵
            if self.curShowBases[areaX * 1000 + areaY] ~= nil then
                local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][posX * 1000 + posY]
                if playerBaseSp ~= nil then
                    playerBaseSp:removeFromParentAndCleanup(true)
                    playerBaseSp = nil
                    self.curShowBases[areaX * 1000 + areaY][posX * 1000 + posY] = nil
                end
                if k == 1 then -- 删除主基地的时候，需要移除掉头顶的军团名称
                    if self.allianceDomainNamebg[areaX * 1000 + areaY] and self.allianceDomainNamebg[areaX * 1000 + areaY][posX * 1000 + posY] then
                        self.allianceDomainNamebg[areaX * 1000 + areaY][posX * 1000 + posY]:removeFromParentAndCleanup(true)
                        self.allianceDomainNamebg[areaX * 1000 + areaY][posX * 1000 + posY] = nil
                    end
                end
            end
            -- 移除掉领地辐射效果
            self:removeAllianceDomainRange(posX, posY)
        end
    end
    
end

-- 点击军团领地建筑
function worldScene:clickAllianceDomain(data)
    
    if base.allianceDomainSwitch ~= 1 then
        do return end
    end
    
    local layerNum = 4
    
    -- 地块
    if data.level <= 0 then
        -- 非本军团人点击
        if data.oid ~= tonumber(playerVoApi:getPlayerAid()) then
            do return end
        end
        local function initCallBack()
            local canClick, promptStr = allianceDomainVoApi:getBuildingStatus(data.name)
            print("canClick===", canClick, promptStr)
            if canClick == 1 then
                allianceDomainVoApi:showBuildingUpgradeDialog(data.name, nil, layerNum)
            else
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), promptStr, 30)
            end
        end
        allianceDomainVoApi:refreshData(initCallBack)
    else
        local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(data.x, data.y)
        print("点击建筑，弹出按钮", data.x, data.y, areaX, areaY, (areaX * 1000 + areaY), (data.x * 1000 + data.y))
        -- 点击建筑，弹出按钮
        if self.curShowBases[areaX * 1000 + areaY] ~= nil then
            local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][data.x * 1000 + data.y]
            if playerBaseSp then
                -- 本军团人点击
                if data.oid == tonumber(playerVoApi:getPlayerAid()) then
                    local btnTb = {}
                    local containerSp
                    local btnBg
                    local function removeSelf(callback)
                        local moveTime = 0.2
                        for k, v in pairs(btnTb) do
                            local moveTo = CCMoveTo:create(moveTime, ccp(btnBg:getContentSize().width / 2, btnBg:getContentSize().height))
                            local scaleSmall = CCScaleTo:create(moveTime, 0.3, 0.3)
                            local acSpawn = CCSpawn:createWithTwoActions(moveTo, scaleSmall)
                            v:runAction(acSpawn)
                        end
                        local delayTime = CCDelayTime:create(moveTime)
                        local function delete()
                            if containerSp then
                                containerSp:removeFromParentAndCleanup(true)
                                containerSp = nil
                            end
                            if callback then
                                callback()
                            end
                        end
                        local deleteCall = CCCallFunc:create(delete)
                        local seq = CCSequence:createWithTwoActions(delayTime, deleteCall)
                        containerSp:runAction(seq)
                    end
                    
                    -- 按钮名字
                    local btnNameTb = {}
                    -- 按钮触发方法
                    local btnFuncTb = {}
                    
                    -- 详情按钮
                    table.insert(btnNameTb, getlocal("playerInfo"))
                    -- 进入详情界面
                    local function gotoDetail()
                        allianceDomainVoApi:showBuildingDetailDialog(data.name, layerNum, data.level)
                    end
                    table.insert(btnFuncTb, gotoDetail)
                    
                    -- 进入主界面
                    local function gotoMain()
                        if data.name == "b1" then -- 中心基地
                            allianceDomainVoApi:showTaskDialog(data.name, layerNum, data)
                        elseif data.name == "b2" then-- 仓库
                            allianceDomainVoApi:showBagDialog(data.name, layerNum, data)
                        elseif data.name == "b3" then-- 控制台
                            allianceDomainVoApi:showControlDialog(data.name, layerNum, data)
                        elseif data.name == "b4" then -- 铀矿
                            allianceDomainVoApi:showCollectDialog(data.name, layerNum, data)
                        elseif data.name == "b5" then -- 天然气
                            allianceDomainVoApi:showCollectDialog(data.name, layerNum, data)
                        else
                            allianceDomainVoApi:ShowBuildDetailSmallDialog(layerNum, data.name, data, true)
                        end
                    end
                    if data.name == "b6" or data.name == "b7" or data.name == "b8" or data.name == "b9" then
                        -- 进入按钮
                        table.insert(btnNameTb, getlocal("allianceWar_enter"))
                        table.insert(btnFuncTb, gotoMain)
                    else
                        -- 进入按钮
                        table.insert(btnNameTb, getlocal("allianceWar_enter"))
                        table.insert(btnFuncTb, gotoMain)
                    end
                    
                    -- 升级按钮
                    if data.name == "b4" or data.name == "b5" then
                    else
                        -- if allianceDomainVoApi:checkIfCanPublieTask()==true then
                        table.insert(btnNameTb, getlocal("upgradeBuild"))
                        -- 进入升级界面
                        local function gotoLevelUp()
                            allianceDomainVoApi:showBuildingUpgradeDialog(data.name, nil, layerNum)
                        end
                        table.insert(btnFuncTb, gotoLevelUp)
                        -- end
                    end
                    
                    local function clickContainer()
                        removeSelf()
                    end
                    containerSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 1, 1), clickContainer)
                    containerSp:setContentSize(CCSizeMake(G_VisibleSizeWidth * 2, G_VisibleSizeHeight * 2))
                    containerSp:setAnchorPoint(ccp(0.5, 0.5))
                    containerSp:setTouchPriority(-26)
                    containerSp:setOpacity(50)
                    containerSp:setPosition(ccp(playerBaseSp:getPositionX(), playerBaseSp:getPositionY()))
                    self.clayer:addChild(containerSp, 1002)
                    
                    local function clickHandler(object, name, tag)
                        local function removeCallBack()
                            btnFuncTb[tag - 1000]()
                        end
                        removeSelf(removeCallBack)
                    end
                    
                    self:focus(data.x, data.y, true)
                    
                    print("本军团人点击", data.oid)
                    
                    btnBg = CCSprite:createWithSpriteFrameName("aD_build_btn_bg.png")
                    btnBg:setAnchorPoint(ccp(0.5, 1))
                    local bgDiffX = 0
                    local bgDiffY = 0
                    if data.name == "b2" or data.name == "b3" then
                        bgDiffY = 40
                    elseif data.name == "b7" then
                        bgDiffX = -47
                        bgDiffY = 30
                    elseif data.name == "b8" then
                        bgDiffX = 47
                        bgDiffY = 30
                    end
                    btnBg:setPosition(ccp(containerSp:getContentSize().width / 2 + bgDiffX, containerSp:getContentSize().height / 2 + bgDiffY))
                    containerSp:addChild(btnBg)
                    
                    local btnPos = {{x = -110, y = -70}, {x = 110, y = -70}, {x = 0, y = -125}}
                    local diffPos1 = {{x = 15, y = 15}, {x = -15, y = 15}, {x = 0, y = 20}}
                    local diffPos2 = {{x = -5, y = -5}, {x = 5, y = -5}, {x = 0, y = -5}}
                    if SizeOfTable(btnNameTb) == 2 then
                        btnPos = {{x = -80, y = -100}, {x = 80, y = -100}}
                        diffPos1 = {{x = 15, y = 15}, {x = -15, y = 15}}
                        diffPos2 = {{x = -5, y = -5}, {x = 5, y = -5}}
                    end
                    for k, v in pairs(btnNameTb) do
                        local btnSp = LuaCCSprite:createWithSpriteFrameName("aD_build_btn_"..k..".png", clickHandler)
                        btnSp:setPosition(ccp(btnBg:getContentSize().width / 2, btnBg:getContentSize().height))
                        btnSp:setTouchPriority(-27)
                        btnSp:setScale(0.3)
                        btnSp:setTag(1000 + k)
                        btnBg:addChild(btnSp)
                        
                        local nameLb = GetTTFLabelWrap(v, 20, CCSizeMake(70, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                        nameLb:setPosition(ccp(btnSp:getContentSize().width / 2, 25))
                        btnSp:addChild(nameLb)
                        
                        table.insert(btnTb, btnSp)
                        
                        local move1 = CCMoveBy:create(0.2, ccp(btnPos[k].x, btnPos[k].y))
                        local scaleBig = CCScaleTo:create(0.2, 1, 1)
                        local acSpawn = CCSpawn:createWithTwoActions(move1, scaleBig)
                        local move2 = CCMoveBy:create(0.08, ccp(diffPos1[k].x, diffPos1[k].y))
                        local move3 = CCMoveBy:create(0.05, ccp(diffPos2[k].x, diffPos2[k].y))
                        local acArr = CCArray:create()
                        acArr:addObject(acSpawn)
                        acArr:addObject(move2)
                        acArr:addObject(move3)
                        local seq = CCSequence:create(acArr)
                        btnSp:runAction(seq)
                    end
                else
                    if allianceDomainVoApi:checkIsDomainWarStart() == true and allianceDomainVoApi:checkBaseNeedForSelf(true) == true and allianceDomainVoApi:checkBaseNeedForOther(data, true) == true then
                        allianceDomainVoApi:ShowBuildDetailSmallDialog(layerNum, data.name, data, false)
                    else
                        allianceDomainVoApi:showBuildingDetailDialog(data.name, layerNum, data.level)
                    end
                end
            end
        end
    end
end

-- 刷新军团领地建筑
function worldScene:refreshAllianceDomainBuilding(data)
    
    if base.allianceDomainSwitch ~= 1 then
        do return end
    end
    
    if data == nil or type(data) ~= "table" then
        do return end
    end
    
    -- 是否为本军团领地刷新，如果是，需要刷新模块内数据
    local isMyAlliance = false
    -- 移除旧建筑
    local removePosTb = {}
    -- 添加新建筑
    local newData = {}
    newData.new = {}
    
    for k, v in pairs(data) do
        table.insert(removePosTb, {v[5], v[6]})
        local baseVo = worldBaseVoApi:getBaseVo(v[5], v[6])
        local aName = ""
        if baseVo then
            aName = baseVo.allianceName
        end
        if v[3] == nil or v[3] == "" then
            v[3] = aName
        end
        table.insert(newData.new, v)
        -- 判断是否需要重新请求数据
        if isMyAlliance == false then
            isMyAlliance = allianceDomainVoApi:checkIsAllianceDomainPos(v[5], v[6])
        end
    end
    
    self:removeAllianceDomain(removePosTb)
    self:createAllianceDomain(newData)
    
    if isMyAlliance == true then
        -- 需要刷新数据
        allianceDomainVoApi:setRefreshFlag(isMyAlliance)
    end
end

-- 显示军团领地的辐射范围
function worldScene:showAllianceDomainRange(x, y, range, isSelfAlliance, targetAllianceName)
    local toLayerPoint = self:toPiexl(ccp(x, y))
    local realPoint = ccp(toLayerPoint.x, self.worldSize.height - toLayerPoint.y)
    print("showRange=====", x * 1000 + y, self.allianceDomainRangebg[x * 1000 + y])
    if self.allianceDomainRangebg[x * 1000 + y] ~= nil then
        for k, v in pairs(self.allianceDomainRangebg[x * 1000 + y]) do
            v:removeFromParentAndCleanup(true)
        end
    end
    self.allianceDomainRangebg[x * 1000 + y] = {}
    
    local rangPicName = "ad_range_line_"
    if base.allianceDomainWar == 1 and isSelfAlliance == false then
        if allianceDomainVoApi:checkIsDomainWarStart() == false or allianceDomainVoApi:checkOtherAllianceSignUp(targetAllianceName) == false then
            rangPicName = "ad_range_line_other_"
        else
            rangPicName = "ad_range_line_fight_"
        end
    end
    
    local width = 162
    local height = 101
    local diff = math.floor(range / 2)
    local moveToPos = {ccp(realPoint.x - width / 2 - width * diff, realPoint.y), ccp(realPoint.x, realPoint.y + height / 2 + height * diff), ccp(width / 2 + width * diff + realPoint.x, realPoint.y), ccp(realPoint.x, realPoint.y - height / 2 - height * diff)}
    local scaleTb = {{1, range}, {range, 1}, {1, range}, {range, 1}}
    local anchorPoint = {ccp(0, 0.5), ccp(0.5, 1), ccp(1, 0.5), ccp(0.5, 0)}
    local moveTime = diff * 4
    
    for n = 1, 4 do
        
        local lineSp = CCSprite:createWithSpriteFrameName(rangPicName..n..".png")
        lineSp:setAnchorPoint(anchorPoint[n])
        lineSp:setPosition(moveToPos[n])
        lineSp:setScaleX(scaleTb[n][1])
        lineSp:setScaleY(scaleTb[n][2])
        if self.allianceDomainRangeBatchNode then
            self.allianceDomainRangeBatchNode:addChild(lineSp, 2)
        end
        
        if self.allianceDomainRangebg[x * 1000 + y] then
            table.insert(self.allianceDomainRangebg[x * 1000 + y], lineSp)
        end
    end
    
    local delayTime
    local moveTo
    local scaleTo
    local spawn
    local resetFunc
    local acArr
    local seq
    local repeatEver
    
    local times = 0
    local timer = nil
    
    local function timerFunc()
        if times >= 2 then
            if timer then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(timer)
                timer = nil
            end
            do return end
        end
        for n = 1, 4 do
            
            local lineSp = CCSprite:createWithSpriteFrameName(rangPicName..n..".png")
            lineSp:setAnchorPoint(anchorPoint[n])
            lineSp:setPosition(realPoint)
            if (n % 2) == 1 then
                lineSp:setScaleY(0.01)
            else
                lineSp:setScaleX(0.01)
            end
            if self.allianceDomainRangeBatchNode then
                self.allianceDomainRangeBatchNode:addChild(lineSp, 1)
            end
            
            moveTo = CCMoveTo:create(moveTime, moveToPos[n])
            scaleTo = CCScaleTo:create(moveTime, scaleTb[n][1], scaleTb[n][2])
            spawn = CCSpawn:createWithTwoActions(moveTo, scaleTo)
            local function moveEndFunc()
                if lineSp then
                    lineSp:setPosition(realPoint)
                    if (n % 2) == 1 then
                        lineSp:setScaleY(0.01)
                    else
                        lineSp:setScaleX(0.01)
                    end
                end
            end
            local resetFunc = CCCallFunc:create(moveEndFunc)
            acArr = CCArray:create()
            acArr:addObject(spawn)
            acArr:addObject(resetFunc)
            seq = CCSequence:create(acArr)
            repeatEver = CCRepeatForever:create(seq)
            lineSp:runAction(repeatEver)
            
            if self.allianceDomainRangebg[x * 1000 + y] then
                table.insert(self.allianceDomainRangebg[x * 1000 + y], lineSp)
            end
        end
        times = times + 1
    end
    timerFunc()
    timer = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(timerFunc, diff * 2, false)
end

--移除军团领地的辐射范围（搬家）
function worldScene:removeAllianceDomainRange(x, y)
    print("removeRange ==", x * 1000 + y, self.allianceDomainRangebg[x * 1000 + y])
    if self.allianceDomainRangebg[x * 1000 + y] then
        for k, v in pairs(self.allianceDomainRangebg[x * 1000 + y]) do
            v:removeFromParentAndCleanup(true)
            self.allianceDomainRangebg[x * 1000 + y][k] = nil
        end
        self.allianceDomainRangebg[x * 1000 + y] = nil
    end
end

-- 显示军团海域建筑头顶敌军来袭图标
function worldScene:showAllianceDomainWarBuildEnemyIcon(posX, posY)
    if worldBaseVoApi:checkHasMapData(posX, posY) == true then
        local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(posX, posY)
        if self.curShowBases[areaX * 1000 + areaY] ~= nil then
            local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][posX * 1000 + posY]
            if playerBaseSp ~= nil then
                local buildSp = tolua.cast(playerBaseSp:getChildByTag(3058), "CCSprite")
                if buildSp then
                    local enemyIcon = tolua.cast(buildSp:getChildByTag(3059), "CCSprite")
                    if enemyIcon == nil then
                        enemyIcon = CCSprite:createWithSpriteFrameName("ad_enemy_comming.png")
                        enemyIcon:setAnchorPoint(ccp(0.5, 0.5))
                        enemyIcon:setPosition(buildSp:getContentSize().width / 2, buildSp:getContentSize().height / 2)
                        enemyIcon:setTag(3059)
                        enemyIcon:setScale(65 / enemyIcon:getContentSize().height)
                        buildSp:addChild(enemyIcon)
                    end
                end
            end
        end
    end
end

-- 移除军团海域建筑头顶敌军来袭图标
function worldScene:removeAllianceDomainWarBuildEnemyIcon(posX, posY)
    if worldBaseVoApi:checkHasMapData(posX, posY) == true then
        local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(posX, posY)
        if self.curShowBases[areaX * 1000 + areaY] ~= nil then
            local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][posX * 1000 + posY]
            if playerBaseSp ~= nil then
                local buildSp = tolua.cast(playerBaseSp:getChildByTag(3058), "CCSprite")
                if buildSp then
                    local ememyIcon = tolua.cast(buildSp:getChildByTag(3059), "CCSprite")
                    if ememyIcon then
                        ememyIcon:removeFromParentAndCleanup(true)
                        ememyIcon = nil
                    end
                end
            end
        end
    end
end

-- 显示军团海域建筑头顶敌军来袭图标
function worldScene:showAllianceDomainWarBuildDefenseIcon(posX, posY, bid)
    if worldBaseVoApi:checkHasMapData(posX, posY) == true then
        local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(posX, posY)
        if self.curShowBases[areaX * 1000 + areaY] ~= nil then
            local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][posX * 1000 + posY]
            if playerBaseSp ~= nil then
                local buildSp = tolua.cast(playerBaseSp:getChildByTag(3058), "CCSprite")
                if buildSp then
                    local defenseIcon = tolua.cast(buildSp:getChildByTag(3060), "CCSprite")
                    if defenseIcon == nil then
                        local iconPosX, iconPosY = allianceDomainVoApi:getDefenseIconPos(bid)
                        defenseIcon = CCSprite:createWithSpriteFrameName("ad_troop_denfense.png")
                        defenseIcon:setAnchorPoint(ccp(0.5, 0))
                        defenseIcon:setPosition(buildSp:getContentSize().width / 2 + iconPosX, buildSp:getContentSize().height + iconPosY)
                        defenseIcon:setTag(3060)
                        buildSp:addChild(defenseIcon)
                    end
                end
            end
        end
    end
end

-- 移除军团海域建筑头顶敌军来袭图标
function worldScene:removeAllianceDomainWarBuildDefenseIcon(posX, posY)
    if worldBaseVoApi:checkHasMapData(posX, posY) == true then
        local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(posX, posY)
        if self.curShowBases[areaX * 1000 + areaY] ~= nil then
            local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][posX * 1000 + posY]
            if playerBaseSp ~= nil then
                local buildSp = tolua.cast(playerBaseSp:getChildByTag(3058), "CCSprite")
                if buildSp then
                    local defenseIcon = tolua.cast(buildSp:getChildByTag(3060), "CCSprite")
                    if defenseIcon then
                        defenseIcon:removeFromParentAndCleanup(true)
                        defenseIcon = nil
                    end
                end
            end
        end
    end
end

-- 基地打飞处理
function worldScene:baseFlyHandler(oldPosX, oldPosY, newPosX, newPosY)
    if oldPosX and oldPosY and newPosX and newPosY then
        local oldBaseVo = worldBaseVoApi:getBaseVo(oldPosX, oldPosY)
        -- 已经初始化
        if oldBaseVo then
            -- 则处理数据层
            oldBaseVo = G_clone(oldBaseVo)
            worldBaseVoApi:removeBaseVo(oldPosX, oldPosY)
            local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(oldPosX, oldPosY)
            -- 移除新坐标上的旧基地
            if self.curShowBases[areaX * 1000 + areaY] ~= nil then
                local playerBaseSp = self.curShowBases[areaX * 1000 + areaY][oldPosX * 1000 + oldPosY]
                if playerBaseSp ~= nil then
                    playerBaseSp:removeFromParentAndCleanup(true)
                    playerBaseSp = nil
                    self.curShowBases[areaX * 1000 + areaY][oldPosX * 1000 + oldPosY] = nil
                end
            end
            
            -- 如果是自己的基地被打飞
            if oldPosX == playerVoApi:getMapX() and oldPosY == playerVoApi:getMapY() then
                -- 更改用户基地坐标
                playerVoApi:setBasePos(newPosX, newPosY)
            end
            
            if worldBaseVoApi:checkHasMapData(newPosX, newPosY) == true then
                local newBaseVo = worldBaseVoApi:getBaseVo(newPosX, newPosY)
                if newBaseVo == nil then
                    print("baseFlyHandler 555")
                    oldBaseVo.id = G_getMidByPos(newPosX, newPosY)
                    oldBaseVo.x = newPosX
                    oldBaseVo.y = newPosY
                    worldBaseVoApi:addByBaseVo(newPosX, newPosY, oldBaseVo)
                    
                    areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(newPosX, newPosY)
                    -- 添加新基地
                    local tmpDataTb = {}
                    local curUserBaseVo = worldBaseVoApi:getBaseVo(newPosX, newPosY)
                    tmpDataTb[areaX * 1000 + areaY] = {[newPosX * 1000 + newPosY] = curUserBaseVo}
                    self:realShowBase(tmpDataTb, true)
                end
            end
        end
    end
end

-- 显示定位圈动画
function worldScene:showFocusCircle(posX, posY)
    local foucsPosX, foucsPosY
    if posX and posY then
        foucsPosX = posX
        foucsPosY = posY
    else
        foucsPosX, foucsPosY = self:twinkleOnFocus()
    end
    -- 显示定位圈动画
    local function showFocusCirCleFunc(pos)
        local circleSp = CCSprite:createWithSpriteFrameName("world_focus_circle.png")
        circleSp:setScale(7)
        circleSp:setOpacity(0)
        circleSp:setPosition(ccp(pos.x, pos.y - 20))
        self.clayer:addChild(circleSp, 2)
        local scaleTo = CCScaleTo:create(0.5, 0, 0)
        local fadeIn = CCFadeIn:create(0.5)
        local spwanAction = CCSpawn:createWithTwoActions(fadeIn, scaleTo)
        -- 移除精灵
        local function removeCircleFunc()
            if circleSp ~= nil then
                circleSp:removeFromParentAndCleanup(true)
                circleSp = nil
            end
        end
        local removeCall = CCCallFunc:create(removeCircleFunc)
        local seq = CCSequence:createWithTwoActions(spwanAction, removeCall)
        circleSp:runAction(seq)
    end
    if foucsPosX then
        self.waitShowFocusCirclePos = nil
        showFocusCirCleFunc(ccp(foucsPosX, foucsPosY))
    end
end

--刷新当前显示的入侵军图标
function worldScene:updateInvaderSp()
    for k, v in pairs(self.curShowBases) do
        for kk, vv in pairs(v) do
            local curBaseVo = worldBaseVoApi:getBaseVo(math.floor(kk / 1000), kk % 1000)
            if curBaseVo ~= nil and curBaseVo.type == 100 then
                local baseSp = tolua.cast(vv, "CCSprite")
                if baseSp then
                    baseSp:removeFromParentAndCleanup(true)
                    baseSp = nil
                end
                self.curShowBases[k][curBaseVo.x * 1000 + curBaseVo.y] = nil
                local function baseClick()
                    if self.touchEnable == false then
                        do return end
                    end
                    if G_checkClickEnable() == false then
                        do return end
                    end
                    if self.isMoved == false then
                        if invaderVoApi:checkIfInBattle() == false then
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("invader_beReady"), 30)
                            do return end
                        end
                        base.setWaitTime = G_getCurDeviceMillTime()
                        PlayEffect(audioCfg.mouseClick)
                        if(base.landFormOpen == 1)then
                            self:clickIslandHandler(curBaseVo)
                        else
                            self:clickIslandHandlerOld(curBaseVo)
                        end
                    end
                end
                
                if invaderVoApi:checkIfInBattle() == false then
                    baseSp = LuaCCSprite:createWithSpriteFrameName("invader_icon.png", baseClick)--非战斗期只显示占位符
                else
                    -- 建筑的图片名
                    local picName = worldBaseVoApi:getBasePicName(curBaseVo)
                    baseSp = LuaCCSprite:createWithSpriteFrameName(picName, baseClick)
                end
                
                if baseSp == nil then
                    do return end
                end
                
                baseSp:setAnchorPoint(ccp(0.5, 0.5))
                local toLayerPoint = self:toPiexl(ccp(curBaseVo.x, curBaseVo.y))
                local realPoint = ccp(toLayerPoint.x, self.worldSize.height - toLayerPoint.y)
                baseSp:setTouchPriority(5)
                baseSp:setIsSallow(false)
                baseSp:setPosition(realPoint)
                self.clayer:addChild(baseSp, 10 + curBaseVo.y)
                if self.curShowBases[k] == nil then
                    self.curShowBases[k] = {}
                end
                self.curShowBases[k][curBaseVo.x * 1000 + curBaseVo.y] = baseSp
                if invaderVoApi:checkIfInBattle() == true then
                    local lb = GetTTFLabel((curBaseVo.name == "" and "****" or getlocal("invader_difficult2", {curBaseVo.level}) .. " "..curBaseVo.name), 22)
                    lb:setAnchorPoint(ccp(0.5, 0.5))
                    local function userNameClick()
                    end
                    local userNameSp = LuaCCScale9Sprite:createWithSpriteFrameName("BattleTankNumBg.png", CCRect(19, 10, 1, 1), userNameClick)
                    userNameSp:setOpacity(200)
                    userNameSp:setAnchorPoint(ccp(0.5, 0.5))
                    userNameSp:setPosition(ccp(baseSp:getContentSize().width / 2, baseSp:getContentSize().height - 12))
                    baseSp:addChild(userNameSp)
                    userNameSp:setContentSize(CCSizeMake(lb:getContentSize().width + 15, lb:getContentSize().height + 4))
                    userNameSp:addChild(lb)
                    userNameSp:setTouchPriority(10)
                    lb:setTag(1001)
                    lb:setPosition(ccp(userNameSp:getContentSize().width / 2, userNameSp:getContentSize().height / 2))
                    userNameSp:setTag(100)
                    userNameSp:setVisible(self.showInfo)
                    if userNameSp.setCascadeColorEnabled then
                        userNameSp:setCascadeColorEnabled(true)
                    end
                end
                if baseSp.setCascadeColorEnabled then
                    baseSp:setCascadeColorEnabled(true)
                    baseSp:setOpacity(0)
                    local rdtime = math.random(1, 9) * 0.05
                    local fadeto = CCFadeTo:create(0.5 + rdtime, 255)
                    baseSp:runAction(fadeto)
                end
            end
        end
    end
end

-- 异星怪兽上下浮动动画
function worldScene:addSmallMoveAction(baseSp)
    local posx, posy = baseSp:getPosition()
    local delay = CCDelayTime:create(math.random() * 2)
    local moveto = CCMoveTo:create(1.0, ccp(posx, posy + 3))
    local moveback = CCMoveTo:create(1.0, ccp(posx, posy))
    local moveArr = CCArray:create()
    moveArr:addObject(delay)
    moveArr:addObject(moveto)
    moveArr:addObject(moveback)
    local moveSeq = CCSequence:create(moveArr)
    baseSp:runAction(CCRepeatForever:create(moveSeq))
end

--获取军团城市在地图中的像素坐标
function worldScene:toCityPiexl(x, y)
    local land_p = self:toPiexl(ccp(x, y))
    local realPoint = ccp(land_p.x, self.worldSize.height - land_p.y)
    local city_x, city_y = realPoint.x - 80, realPoint.y + 50 --城市放在四个地块的中心位置，校准坐标
    return city_x, city_y
end

-- 创建银龙部队形象
function worldScene:createYlbdTroops(baseClick)
    local baseSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), baseClick)
    baseSp:setContentSize(CCSizeMake(150, 150))
    baseSp:setAnchorPoint(ccp(0.5, 0.5))
    baseSp:setOpacity(0)

    local skinShowCfg = acYlbdVoApi:getAcCfg("showBoatSkinMap")
    local shipPosTb = {
        {ccp(baseSp:getContentSize().width / 2 - 30, baseSp:getContentSize().height / 2 + 50)}, 
        {ccp(baseSp:getContentSize().width / 2 - 20, baseSp:getContentSize().height / 2 - 40)},
        {ccp(baseSp:getContentSize().width / 2 + 30, baseSp:getContentSize().height / 2 + 30)}
    }
    for k, skinId in pairs(skinShowCfg) do
        local skinCfg = boatSkinVoApi:getSkinCfg(skinId)

        self.plistTb[skinCfg.shipId] = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
        local skinPic = boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,skinId,nil,true)

        local tankSp = CCSprite:createWithSpriteFrameName(skinPic)
        local hideFlag = boatSkinVoApi:checkHideSkin(skinCfg.shipId)
        if hideFlag == nil or hideFlag~=1 then
            self.effectPlist[skinId] = boatSkinVoApi:addSkinEffect(nil,3,tankSp,nil,nil,skinId)
        end

        tankSp:setPosition(shipPosTb[k][1])
        tankSp:setScale(150 / tankSp:getContentSize().width)
        baseSp:addChild(tankSp, 1)
    end

    return baseSp
end

-- 佣兵挑战boss
function worldScene:createYbtzBoss(x, y, baseClick)
    local showSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), baseClick)
    showSp:setContentSize(CCSizeMake(360, 220))
    showSp:setAnchorPoint(ccp(1, 0))
    showSp:setPosition(ccp(x, y))
    showSp:setOpacity(0)

    G_addSp(showSp, ccp(G_getW(showSp)/2, G_getH(showSp)/2+50), "ybtz_boss.png", {childNum=1, anchorCcp=ccp(0.5, 0.5),noTouch=true})
    return showSp
end

-- 元宵城堡
function worldScene:createYxcbLand(x, y, baseClick)

    if acYxcbVoApi then
        acYxcbVoApi:syncBuildRwdLog(x, y, nil)
    end

    local showSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), baseClick)
    showSp:setContentSize(CCSizeMake(150, 100))
    showSp:setAnchorPoint(ccp(0.5, 0.5))
    showSp:setPosition(ccp(x, y))
    showSp:setOpacity(0)

    if acYxcbVoApi then
        local pic = "acYxcb_mapLand_"..acYxcbVoApi:getVersion()..".png"
        G_addSp(showSp, ccp(G_getW(showSp)/2, G_getH(showSp)/2), pic, {childNum=1, anchorCcp=ccp(0.5, 0.5),noTouch=true})
    end
    
    return showSp
end

--创建欧米伽小队
--欧米伽小队显示随机出来的坦克皮肤
function worldScene:createOmegaTroops(skinId, x, y, baseClick)
    local baseSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), baseClick)
    baseSp:setContentSize(CCSizeMake(360, 220))
    baseSp:setAnchorPoint(ccp(1, 0))
    baseSp:setPosition(ccp(x, y))
    baseSp:setOpacity(0)

    local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
    self.plistTb[skinCfg.shipId] = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
    local skinPic = boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,skinId)

    for k = 1, 3 do
        if skinCfg then

            local tankSp = CCSprite:createWithSpriteFrameName(skinPic)
            local hideFlag = boatSkinVoApi:checkHideSkin(skinCfg.shipId)
            if hideFlag == nil or hideFlag~=1 then
                self.effectPlist[skinId] = boatSkinVoApi:addSkinEffect(nil,3,tankSp,nil,nil,skinId)
            end
    
            if k == 1 then
                tankSp:setPosition(baseSp:getContentSize().width / 2 - 100, baseSp:getContentSize().height / 2 + 50)
            elseif k == 2 then
                tankSp:setPosition(baseSp:getContentSize().width / 2 - 20, baseSp:getContentSize().height / 2 - 50)
            else
                tankSp:setPosition(baseSp:getContentSize().width / 2 + 100, baseSp:getContentSize().height / 2 + 50)
            end
            tankSp:setScale(200 / tankSp:getContentSize().width)
            baseSp:addChild(tankSp)
        end
    end
    return baseSp
end

--欧米伽小队的实际显示的坐标
function worldScene:getBaseSpRealPoint(vv, landType) -- 2x2的面积，实际显示的右下角那个小队的位置
    if vv == nil then
        return nil, nil
    end
    if vv.type == landType then
        local x, y = vv.x, vv.y
        local baseVo = worldBaseVoApi:getBaseVo(x - 1, y - 1)
        if baseVo and (baseVo.type == landType) then --先判断自己是不是欧米伽小队
            return x, y
        end
        baseVo = worldBaseVoApi:getBaseVo(x + 1, y + 1)
        if baseVo and (baseVo.type == landType) then --如果自己不是的话，判断右下角是不是
            return x + 1, y + 1
        end
        local adjoinCfg = {{adjoin = {x, y - 1}, real = {x + 1, y}}, {adjoin = {x - 1, y}, real = {x, y + 1}}}
        for k, v in pairs(adjoinCfg) do
            local adjoin = v.adjoin
            local real = v.real
            baseVo = worldBaseVoApi:getBaseVo(adjoin[1], adjoin[2])
            if baseVo and (baseVo.type == landType) then
                baseVo = worldBaseVoApi:getBaseVo(real[1], real[2])
                if baseVo and (baseVo.type == landType) then
                    return real[1], real[2]
                end
            end
        end
    end
    return nil, nil
end

--清除
function worldScene:clearShow()
    if self.clayer == nil then
        do return end
    end

    local fourPoints = self:get4Points()
    for k, v in pairs(self.curShowBases) do
        for kk, vv in pairs(v) do
            vv:removeFromParentAndCleanup(true)
            vv = nil
        end
        self.curShowBases[k] = nil  
    end

    local fourPoints = self:get4Points()
    for k, v in pairs(fourPoints) do
        worldBaseVoApi:removeBaseVo(v.x,v.y)
    end

end

function worldScene:refreshShow()
    self:clearShow()
    self:showBase(true)
end

-- 在self.curShowBases中增加(x,y)的假数据，然后调用mineChange才能触发刷新逻辑
function worldScene:addCurShowBaseForRefreshMap(x,y)
    local areaX, areaY = worldBaseVoApi:getWorldBaseAreaXY(x, y)
    -- print("addCurShowBaseForRefreshMap",x,y,areaX,areaY,areaX*1000+areaY,x*1000+y)
    if self.curShowBases and self.curShowBases[areaX*1000+areaY] then
        -- print("self.curShowBases[areaX*1000+areaY][x*1000+y] === ",self.curShowBases[areaX*1000+areaY][x*1000+y])
        if self.curShowBases[areaX*1000+areaY][x*1000+y] == nil then
            self.curShowBases[areaX*1000+areaY][x*1000+y] = CCSprite:createWithSpriteFrameName("newUI_bkg.png")
        end
    end
end

--获取两个地块的距离
function worldScene:getDistanceByPos(sp, ep)
    local startPoint = self:toPiexl(ccp(sp.x, sp.y))
    startPoint = ccp(startPoint.x, self.worldSize.height - startPoint.y)
    local endPoint = self:toPiexl(ccp(ep.x, ep.y))
    endPoint = ccp(endPoint.x, self.worldSize.height - endPoint.y)
    return self:getDistance(startPoint, endPoint)
end

function worldScene:forbidAllTouch()
    if G_isNull(sceneGame) == false then
        if G_isNull(self.forbidTouchLayer) == true then
            self.forbidTouchLayer = CCLayer:create()
            self.forbidTouchLayer:setContentSize(CCSizeMake(G_SW, G_SH))
            self.forbidTouchLayer:setAnchorPoint(ccp(0, 0))
            self.forbidTouchLayer:setPosition(0, 0)
            sceneGame:addChild(self.forbidTouchLayer, 100)

            local sp = G_addScale9Sp(self.forbidTouchLayer, ccp(0,0), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=100, touchNum=1})
            sp:setVisible(false)
        end
    end
end

function worldScene:allowAllTouch()
    if G_isNull(sceneGame) == false then
        if G_isNull(self.forbidTouchLayer) == false then
            self.forbidTouchLayer:removeFromParentAndCleanup(true)
            self.forbidTouchLayer = nil
        end
    end
end

function worldScene:initBtnPopLayer()
    self.btnPopLayer = CCLayer:create()
    self.btnPopLayer:setContentSize(CCSizeMake(self.worldSize.width, self.worldSize.height))
    self.btnPopLayer:setAnchorPoint(ccp(0, 0))
    self.btnPopLayer:setPosition(ccp(0, 0))
    self.clayer:addChild(self.btnPopLayer,1003)

    local function onMaskTouch(eventType, x, y)
        self:hideShipActionBubbleGlobal()
    end
    
    local maskTouch = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(0, 0, 10, 10), onMaskTouch)
    maskTouch:setContentSize(CCSizeMake(self.worldSize.width, self.worldSize.height))
    maskTouch:setOpacity(0) -- 完全透明
    maskTouch:setAnchorPoint(ccp(0, 0))
    maskTouch:setPosition(ccp(0, 0))
    maskTouch:setTouchPriority(-998) -- 比气泡按钮优先级低
    self.btnPopLayer:addChild(maskTouch, 0)

    -- 创建按钮气泡
    self.btnFloor = G_addSp(self.btnPopLayer, ccp(0, 0), "trade_world_btn_fl.png", {noTouch = true, anchorCcp = ccp(0.5, 1)})
    self.nameFloor = G_addSp(self.btnPopLayer, ccp(0, 0), "trade_world_name_fl.png", {noTouch = true, anchorCcp = ccp(0.5,0)})
    self.popName = G_addLb(self.nameFloor, getCenterPoint(self.nameFloor), "", 18,{fColor = G_ColorRed, anchorCcp = ccp(0.5,0.5)})
    self.curTimeLb = nil
    self.isShowBtnPopLayer = true
    self:hideShipActionBubbleGlobal()
end

function worldScene:hideShipActionBubbleGlobal()
    if not self.btnPopLayer and G_isNull(self.btnPopLayer) == true then
        return
    end
    if self.isShowBtnPopLayer == false then
        return
    end
    self.isShowBtnPopLayer = false
    self:setBtnFloorParent(self.btnPopLayer)
    self:setNameFloorParent(self.btnPopLayer)
    self.nameFloor:setVisible(false)
    if self.btnPopLayer then
        self.btnPopLayer:setVisible(false)
        self.btnPopLayer:setScale(0)
    end
    if self.curTimeLb ~= nil and tolua.cast(self.curTimeLb, "CCLabelTTF") ~= nil then
        self.curTimeLb:setVisible(false)
    end
end

function worldScene:setBtnFloorParent(parent)
    -- 严格的空指针和有效性检查
    if not self.btnFloor or G_isNull(self.btnFloor) == true then
        return
    end
    
    -- 检查父节点的有效性
    if not parent or G_isNull(parent) == true then
        return
    end
    
    -- 安全的节点转移
    local currentParent = self.btnFloor:getParent()
    if currentParent then
        -- 如果已经是同一个父节点，直接返回
        if currentParent == parent then
            return
        end
        -- 使用更安全的方式转移节点
        self.btnFloor:retain()
        self.btnFloor:removeFromParentAndCleanup(false)
        parent:addChild(self.btnFloor)
        self.btnFloor:release()
        self.btnFloor:setPosition(ccp(0, 0))
    end
   
end

function worldScene:setNameFloorParent(parent)
    -- 严格的空指针和有效性检查
    if not self.nameFloor or G_isNull(self.nameFloor) == true then
        return
    end
    
    -- 检查父节点的有效性
    if not parent or G_isNull(parent) == true then
        return
    end
    
    -- 安全的节点转移
    local currentParent = self.nameFloor:getParent()
    if currentParent then
        -- 如果已经是同一个父节点，直接返回
        if currentParent == parent then
            return
        end
        -- 使用更安全的方式转移节点
        self.nameFloor:retain()
        self.nameFloor:removeFromParentAndCleanup(false)
        parent:addChild(self.nameFloor)
        self.nameFloor:release()
        self.nameFloor:setPosition(ccp(0, 0))
    end
end

-- 在btnPopLayer显示货船操作气泡
function worldScene:showShipActionBubbleGlobal(slotVo)
    if not self.btnPopLayer or G_isNull(self.btnPopLayer) == true then
        return
    end
    local layerNum = 5
    if self.isShowBtnPopLayer == true then
        return
    end
    self.isShowBtnPopLayer = true

    self.btnPopLayer:setVisible(true)
    self.btnPopLayer:setScale(1)
    self.nameFloor:setVisible(false)
    
    if self.btnFloor then
        self.btnFloor:removeAllChildrenWithCleanup(true)
        -- 停止气泡之前的移动动画
        self.btnFloor:stopAllActions()
    end

    --从 oneWarEventDialog copy过来的
    local showUp = true
    local showInfo = true
    local cellTankSlot = slotVo
    local armyStatus = armyGatherVoApi:checkIsAllianceGather(slotVo)
    if armyStatus and armyStatus < armyGatherVoApi:getArriveCaptainStatus() then
        if armyGatherVoApi:getPartnerWaitStatus() then
            showInfo = false
            showUp = false
        end
        armyGatherVoApi:addSlotOperateBtnNew(armyStatus, cellTankSlot,self.btnFloor,layerNum)
    --情况1 采集中的时候
    elseif cellTankSlot.isGather==2 and cellTankSlot.bs==nil then
    --情况2 采集满的时候
    elseif cellTankSlot.isGather==3 and cellTankSlot.bs==nil then
    --情况3 协防正在进行时
    elseif cellTankSlot.isHelp~=nil and cellTankSlot.bs==nil and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 then
    
    --情况4 协防已经达到的时候
    elseif (cellTankSlot.isGather==4 or cellTankSlot.isGather==5) and cellTankSlot.bs==nil then
    --情况5 返航的时候
    elseif cellTankSlot.bs~=nil then
    --情况6 部队前行中
        if slotVo.type==9 then      --海域战争
            showUp = false
        end
    else
        if slotVo.type==9 then      --海域战争
            showUp = false
        end
    end
    
        -- 获取货船当前位置
    local shipClickArea = self.tankLineIcon[slotVo.slotId]
    if shipClickArea == nil then
        return 
    end
    local menuItem = shipClickArea 
    if menuItem ~= nil then
        self:setBtnFloorParent(menuItem)
        self.btnFloor:setPosition(ccp(menuItem:getContentSize().width / 2,G_getH(menuItem)/2))
        local timeLbl = tolua.cast(menuItem:getChildByTag(171), "CCLabelTTF")
        if timeLbl ~= nil then
            timeLbl:setVisible(true)
            timeLbl:setPosition(ccp(G_getPx(self.btnFloor),G_getPy(self.btnFloor)-67))
            timeLbl:setColor(G_ColorWhite)
            self.curTimeLb = timeLbl
        end
    end
    
    local btnClick = function(t1, t2, tag)
        if tag == 111 then
            G_showFleetSlotInfoDialog(layerNum+1,slotVo,nil)
            -- 显示信息后隐藏气泡
            self:hideShipActionBubbleGlobal()
        elseif tag == 222 then
            if slotVo.bs~=nil then    
                local function speedBack()
                    local function troopBackSpeedupCallBack(fn,data)
                        local retTb=G_Json.decode(tostring(data))
                        if base:checkServerData(data)==true then
                            local vo =activityVoApi:getActivityVo("speedupdisc")
                            if vo and activityVoApi:isStart(vo) then
                                local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                if open and vo.currentCost>0 and vo.rand>0 then
                                    local getTip=getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28)
                                    vo:resetDiscountAndCost()
                                end
                            end
                        end
                    end
                 if slotVo~=nil then
                        local cidSend=slotVo.slotId
                        socketHelper:troopBackSpeedup(cidSend,troopBackSpeedupCallBack)
                 end
                end
                local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(slotVo.slotId)
                
                if leftTime>=0 then
                    if isDomainWarSlot==true then
                        allianceDomainVoApi:showSpeedUpSmallDialog(layerNum+1,6,slotVo.slotId,function()end)
                    else
                        local needGemsNum=TimeToGems(leftTime)
                        local needGems=getlocal("speedUp",{needGemsNum})
                        if needGemsNum>playerVoApi:getGems() then --金币不足
                            GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                            do return end
                        else
                            local addContent
                            local vo =activityVoApi:getActivityVo("speedupdisc")
                            if vo and activityVoApi:isStart(vo) then
                                local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                if open and vo.speedup and vo.speedup["troop"] then
                                  local speedCfg = vo.speedup["troop"]
                                  addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                end
                            end
                            if addContent then
                                smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+1)
                            else
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                            end
                        end
                    end    
                end
            else
                local function cronBack()
                    local function cronAttackCallBack(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.gemCost then
                                --print("~~~~~~~~~国土保卫战期间加速攻打入侵军花费的钻石：",sData.data.gemCost)
                                local events = {invader_2={type=2,value=sData.data.gemCost}}
                                statisticsHelper:behaviorEvents(events)
                                statisticsHelper:behaviorEvents({},2,sData.data.gemCost,"invader_2")
                            end
                            local vo =activityVoApi:getActivityVo("speedupdisc")
                            if vo and activityVoApi:isStart(vo) then
                                local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                if open and vo.currentCost>0 and vo.rand>0 then
                                    local getTip=getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28)
                                    vo:resetDiscountAndCost()
                                end
                            end
                          
                            if(slotVo.targetid[1] and slotVo.targetid[2])then
                                eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=slotVo.targetid[1],y=slotVo.targetid[2]}})
                            end
                            if base.heroSwitch==1 then
                                --请求英雄数据
                                local function heroGetlistHandler(fn,data)
                                    local ret,sData=base:checkServerData(data)
                                    if ret==true then

                                    end
                                end
                                socketHelper:heroGetlist(heroGetlistHandler)
                            end
                        end
                    end
                    local cronidSend=slotVo.slotId
                    local targetSend=slotVo.targetid
                    local attackerSend=playerVoApi:getUid()
                    socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack)
                    if invaderVoApi and invaderVoApi:isOpen() > 0 then
                        local events = {invader_1={type=1,value=1}}
                        statisticsHelper:behaviorEvents(events)
                        statisticsHelper:behaviorEvents({},1,1,"invader_1")
                    end
                end
                
                local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(slotVo.slotId)
                
                if leftTime>=0 then
                    if isDomainWarSlot==true then
                        allianceDomainVoApi:showSpeedUpSmallDialog(layerNum+1,6,slotVo.slotId,function()end)
                    else
                        local needGemsNum=TimeToGems(leftTime)
                        local needGems=getlocal("speedUp",{needGemsNum})
                        if needGemsNum>playerVoApi:getGems() then --金币不足
                            print("金币不足，请充值面板")
                            GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                            do return end
                        else
                            print("确定是否加速面板")
                            local addContent
                            local vo =activityVoApi:getActivityVo("speedupdisc")
                            if vo and activityVoApi:isStart(vo) then
                                local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                if open and vo.speedup and vo.speedup["troop"] then
                                  local speedCfg = vo.speedup["troop"]
                                  addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                end
                            end
                            --国土保卫战期间buff(折扣取值没有区间)
                            if slotVo.type == 100 and invaderVoApi then
                                local buffEffected = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_1)
                                if buffEffected == true then
                                    if addContent then
                                        addContent = {addContent,getlocal("invader_buff_tip")}
                                    else
                                        local buffValueCfg = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_1)
                                        addContent = getlocal("invader_buff_discount",{math.ceil(needGemsNum*buffValueCfg)})
                                    end
                                end
                            end
                            if addContent then
                                smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+1)
                            else
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                            end
                        end
                    end
                end
            end
            -- 加速后隐藏气泡
            self:hideShipActionBubbleGlobal()
        end
    end

    local infoBtn = G_addSp(self.btnFloor, ccp(61, 35), "trade_world_btn_info.png", {
        anchorCcp = ccp(0.5, 0.5),
        callFun = btnClick,
        touchNum = -999, -- 比遮罩层优先级高
        tag = 111,
        scale = 0.75,
    })
    infoBtn:setVisible(showInfo)

    infoBtn:setTouchPriority(-999)
    if not showUp then   --集结和参与集结出发时不显示加速按钮
        return
    end
    local upBtn = G_addSp(self.btnFloor, ccp(201, 35), "trade_world_btn_up.png", {
        anchorCcp = ccp(0.5, 0.5),
        callFun = btnClick,
        touchNum = -999, -- 比遮罩层优先级高
        tag = 222,
        scale = 0.75,
    })
    upBtn:setTouchPriority(-999)
end
