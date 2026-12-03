
-- 贸易战 大地图界面
tradeWarTradeMapDialog=commonDialog:new()

function tradeWarTradeMapDialog:new(targetData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mapData = nil
    nc.targetData = targetData
    -- 海面小图片可视大小
    nc.spSize = CCSizeMake(172, 110)
    nc.worldSize = CCSizeMake((2 * 601 - 1) * nc.spSize.width/2, 600 * nc.spSize.height)
    nc.pauseTick = true
    nc.plistNameTb = {}

    G_ap("public/tradeWar/tradeWarMapImage1")
    G_ap("public/tradeWar/tradeWarMapCloud")
    return nc
end

function tradeWarTradeMapDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function tradeWarTradeMapDialog:dispose()

    G_displayAllCommonDialog()

    for k, v in pairs(self.plistNameTb) do
        G_rp(v)
    end

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/tradeWar/tradeWarMapImage1")
    G_rp("public/tradeWar/tradeWarMapCloud")
    G_rj("public/tradeWar/tradeWar_map_2.jpg")
end

function tradeWarTradeMapDialog:show()
    self:showCompleted()
end

function tradeWarTradeMapDialog:initTableView()

    base:addNeedRefresh(self)

    if G_isNull(self.bgLayer) == false then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil 
    end

    self.mapData = tradeWarVoApi:getMapData(self.targetData)
    -- print("mapData ======== ")
    -- G_dayin(self.mapData)

    self:initUiAndSea()

    base:cancleWait()

    self:initTroopLine()
end

function tradeWarTradeMapDialog:initUiAndSea()
    
    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:setPosition(0,0)
    self.dialogLayer:addChild(self.bgLayer,1)

    local titleBgSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH), "newUI_top_bg.png",CCRect(168, 1, 4, 79), CCSizeMake(G_SW, 79), {anchorCcp=ccp(0.5,1), childNum=11})
    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,G_getH(titleBgSp)/2), getlocal("tradeWar_map_title"), G_getLS(32,22), 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local function closeHandler()
        self:close()
    end
    G_addBtn(titleBgSp, self.layerNum, ccp(G_getW(titleBgSp)-134/2, G_getH(titleBgSp)-84/2), nil, "closeBtn_2020.png","closeBtn_Down_2020.png", closeHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=9})

    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-G_getH(titleBgSp)), "tradeWar_blackAlpha1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=10})
    G_addSp(self.bgLayer, ccp(G_SW/2,0), "tradeWar_blackAlpha2.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

    self.mapType = 1 -- 地图类型 1=海洋 2=陆地
    if self.targetData.tradeData and self.targetData.tradeData.trade then
        local targetSkinId = self.targetData.tradeData.trade.skin
        if targetSkinId then
            local skinCfg = tradeWarVoApi:getSkinCfgById(targetSkinId)
            if skinCfg and skinCfg.skinBgType then
                self.mapType = skinCfg.skinBgType
            end
        end
    end

    self.clayer = CCLayer:create()
    self.bgLayer:addChild(self.clayer, 1)

    self.seaSpCount = 0
    self.seaSpBuff = {}
    self.mapSprites = {}

    if self.mapType == 1 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        if G_isPressedPkg() == false then
            -- 静态图片叠加
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/worldMap.plist")
            self.worldSpBatchNode = CCSpriteBatchNode:create("boatImage/worldMap/worldMap.pvr.ccz")
            self.clayer:addChild(self.worldSpBatchNode,0)
        else
            -- 静态图片叠加
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldMap.plist")
            self.worldSpBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/worldMap.png")
            self.clayer:addChild(self.worldSpBatchNode,0)
        end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        local sceneSp = CCSprite:createWithSpriteFrameName("worldMap_1.png")
        -- 海面小图片真实大小
        self.spRealSize = sceneSp:getContentSize()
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
    else
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local sceneSp = CCSprite:create("public/tradeWar/tradeWar_map_2.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        -- 陆地图片真实大小
        self.spRealSize = sceneSp:getContentSize()
        local rowNums = 3
        local columnNums = 3
        -- 初始化陆地精灵
        for k = 1, rowNums * columnNums do
            -- 随机第一帧
            local tmpSp = CCSprite:create("public/tradeWar/tradeWar_map_2.jpg")
            tmpSp:setAnchorPoint(ccp(0.5, 0.5))
            tmpSp:setPosition(ccp(-999, -999))
            self.clayer:addChild(tmpSp,0)
            self.seaSpBuff[k] = tmpSp
            self.seaSpCount = self.seaSpCount + 1
        end
    end

    -- 海面精灵初始化完成
    self.seaSpInitOk = true

    local curMapPos = tradeWarVoApi:getTradeSlotMapPosNow(self.targetData.sPos, self.targetData.ePos, self.targetData.st, self.targetData.et)
    self:focus(curMapPos.x, curMapPos.y)
end

function tradeWarTradeMapDialog:focus(mapX, mapY, noAction, waitShowAction)
    if self.clayer == nil then
        do return end
    end
    
    local cPoint = tradeWarVoApi:toPiexl(ccp(mapX, mapY))
    local x = cPoint.x
    local y = cPoint.y
    
    local xPos = G_SW / 2 - x
    local yPos = y + G_SH / 2 - self.worldSize.height
    -- print("focus ====== ",mapX,mapY,x,y,xPos,yPos)
    self.clayer:setPosition(ccp(xPos, yPos))
    
    self:refreshSeaHandler()

    -- 获得当前屏幕位置
    self.preScreenPos = self.clayer:convertToNodeSpace(ccp(G_SW / 2, G_SH / 2))
    -- 区分首次显示
    self.preScreenPos.x = self.preScreenPos.x + 1
    self.preScreenPos.y = self.preScreenPos.y + 1
    self.nowScreenPos = self.preScreenPos
end

function tradeWarTradeMapDialog:refreshSeaHandler()
    self:getNeedShowSps()
    self:checkBound()
    self:showCloud()
end

-- 每帧处理海面
function tradeWarTradeMapDialog:getNeedShowSps()

    if self.seaSpInitOk ~= true then
        return
    end

    -- 判断是否已创建layer
    if self.clayer == nil then
        return
    end
    
    -- 更新当前坐标
    self.nowScreenPos = self.clayer:convertToNodeSpace(ccp(G_SW / 2, G_SH / 2))    
    -- 更新旧位置
    self.preScreenPos = self.nowScreenPos

    if self.mapType == 1 then
        -- 将math函数存到local，提高代码效率
        local mathFloor = math.floor
        -- 计算水平坐标中心点
        local xIndex = mathFloor(self.nowScreenPos.x / self.spSize.width) + 1
        -- 计算竖直坐标中心点
        local yIndex = mathFloor(self.nowScreenPos.y / self.spSize.height) + 1
        --原始代码
        local yEndIndex = yIndex + 5
        local yStartIndex = yIndex - 6
        -- print("111 ===== yIndex, yStartIndex, yEndIndex", yIndex,yStartIndex, yEndIndex)
        if yEndIndex > 600 then
            local yDiff = yEndIndex - 601
            yEndIndex = 601
            yStartIndex = yStartIndex - yDiff
        elseif yStartIndex < 0 then
            yEndIndex = yEndIndex - yStartIndex
            yStartIndex = 0
        end
        -- print("222 ===== yIndex, yStartIndex, yEndIndex", yIndex,yStartIndex, yEndIndex)
        local xStartIndex = xIndex - 2
        local xEndIndex = xIndex + 2
        if xEndIndex < 4 then
            xEndIndex = xEndIndex + 1
            xStartIndex = xStartIndex + 1
        end
        -- print("333 ===== xIndex, xStartIndex, xEndIndex", xIndex,xStartIndex, xEndIndex)
        local needShowIndexs = {} --所有需要加载地图图片的格子
        for xv = xStartIndex, xEndIndex, 1 do --这个循环只限制了最小值没有限制最大值
            if xv >= 1 then
                for yv = yStartIndex, yEndIndex, 1 do
                    if yv >= 0 then
                        -- 优化代码，{xv,yv}属于小table，添加的效率特别低
                        needShowIndexs[xv * 10000 + yv] = xv * 10000 + yv --{xv,yv}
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
    else
        local idx = math.random(1, self.seaSpCount)
        -- 陆地地图只需要在中心点周围铺九张地图切片就行 3*3的九宫格
        for x = -1, 1, 1 do
            for y = -1, 1, 1 do
                local posX = self.nowScreenPos.x + x * self.spRealSize.width
                local posY = self.nowScreenPos.y + y * self.spRealSize.height
                local sp = self.seaSpBuff[idx]
                if sp then
                    sp:setPosition(posX, posY)
                end
                idx = idx + 1
                if idx > self.seaSpCount then
                    idx = 1
                end
            end
        end
    end
end

function tradeWarTradeMapDialog:checkBound(pos)
    
    local clayerPos
    if pos == nil then
        clayerPos = ccp(self.clayer:getPosition())
    else
        clayerPos = pos
    end
    if clayerPos.x > 0 then
        clayerPos.x = 0
    end
    
    if clayerPos.x < (G_SW - self.worldSize.width) then
        clayerPos.x = G_SW - self.worldSize.width
    end
    
    if clayerPos.y < (G_SH - (self.worldSize.height + 80)) then
        clayerPos.y = G_SH - (self.worldSize.height + 80)
    end
    
    if clayerPos.y > 80 then
        clayerPos.y = 80
    end
    if pos == nil then
        self.clayer:setPosition(clayerPos)
    else
        return clayerPos
    end
end

function tradeWarTradeMapDialog:initTroopLine()

    self.slotLineSpTb = {}
    self.slotFleetSpTb = {}

    local vo = {}
    local tradeData = self.targetData.tradeData
    local tradeTaskData = tradeData.trade or tradeData
    vo[1] = tradeData.utype
    vo[2] = tradeTaskData.coord
    vo[3] = tradeData.zid
    vo[4] = tradeData.aid or tradeData.uid
    vo[5] = alienWeaponTradeVoApi:getRobotNameStr(tradeData.nickname or "")
    vo[6] = tradeData.level or 1
    vo[7] = tradeData.aname or ""
    vo[8] = tradeTaskData.skin
    vo[9] = tradeData.slot
    vo[10] = vo[1] == 3 and 4 or tradeTaskData.tid
    vo[11] = tradeTaskData.st
    vo[12] = tradeTaskData.bs
    vo[13] = tradeData.uid
    vo[14] = tradeTaskData.rob -- 被抢夺次数
   
    self:addOneTradeLine(vo)

    self.pauseTick = false
end

function tradeWarTradeMapDialog:refreshTroopLine()
    if self.slotLineSpTb then
        for k, v in pairs(self.slotLineSpTb) do
            if G_isNull(v) == false then
                v:removeFromParentAndCleanup(true)
                self.slotLineSpTb[k] = nil
            end
        end
    end

    if self.slotFleetSpTb then
        for k, v in pairs(self.slotFleetSpTb) do
            if G_isNull(v) == false then
                v:removeFromParentAndCleanup(true)
                self.slotFleetSpTb[k] = nil
            end
        end
    end

    self:initTroopLine()
end

function tradeWarTradeMapDialog:slotEndHandler(tradeData)

    if G_isNull(self.clayer) == true then
        do return end
    end

    local sMapPos = ccp(tradeData[2][1].x, tradeData[2][1].y)  -- 出发点 地图坐标
    local eMapPos = ccp(tradeData[2][2].x, tradeData[2][2].y)  -- 到达点 地图坐标
    local key = self:getSlotKey(sMapPos,eMapPos)  -- 根据地图坐标生成唯一key
    if self.slotLineSpTb then
        if G_isNull(self.slotLineSpTb[key]) == false then
            self.slotLineSpTb[key]:removeFromParentAndCleanup(true)
            self.slotLineSpTb[key] = nil
        end
    end

    if self.slotFleetSpTb then
        if G_isNull(self.slotFleetSpTb[key]) == false then
            self.slotFleetSpTb[key]:removeFromParentAndCleanup(true)
            self.slotFleetSpTb[key] = nil
        end
    end
end

function tradeWarTradeMapDialog:addOneTradeLine(v)

    if G_isNull(self.clayer) == true then
        do return end
    end

    if self.slotLineSpTb == nil then
        do return end
    end
    
    if self.slotFleetSpTb == nil then
        do return end
    end

    local st = v[11] -- 出发时间
    local et = v[12] -- 到达时间

    -- 还未到达或已经结束的队列不做处理
    if base.serverTime < st or base.serverTime >= et then
        do return end
    end

    -- 非目标在过去出发的队列,只初始化5分钟之内的
    if self:checkIsTarget(v) == false and (base.serverTime - st) > 300 then
        do return end
    end

    local quality = v[10]  -- 任务品质(颜色)
    local sMapPos = ccp(v[2][1].x, v[2][1].y)  -- 出发点 地图坐标
    local eMapPos = ccp(v[2][2].x, v[2][2].y)  -- 到达点 地图坐标
    local key = self:getSlotKey(sMapPos, eMapPos)  -- 根据地图坐标生成唯一key

    if self.slotLineSpTb[key] ~= nil or self.slotFleetSpTb[key] ~= nil then
        do return end
    end

    local sPos = tradeWarVoApi:toPiexl(sMapPos)  -- 出发点像素坐标
    sPos.y = self.worldSize.height - sPos.y -- y轴坐标需要翻转
    local ePos = tradeWarVoApi:toPiexl(eMapPos)  -- 到达点像素坐标
    ePos.y = self.worldSize.height - ePos.y -- y轴坐标需要翻转

    if quality == 0 then
        quality = 4
    end
    local sPointSp = G_addSp(self.clayer, ccp(sPos.x, sPos.y), "tradeWar_map_base_"..quality..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    local ePointSp = G_addSp(self.clayer, ccp(ePos.x, ePos.y), "tradeWar_map_flag_"..quality..".png", {noTouch=true, anchorCcp=ccp(0.38, 0.23), childNum=1})

    if G_isShowLineSprite() == true then
        local lineSp = LineSprite:create("boatImage/pressedPkg/tank_slot_line.png")
        local lineColor = G_ColorWhite
        if self:checkIsTarget(v) == true then
            lineColor = G_ColorRed
        end
        if tradeWarVoApi:checkIsMySelf(v[3], v[13]) == true then
            lineColor = G_ColorEquipGreen
        end
        lineSp:setColor(lineColor)
        lineSp:setSpeed(0.13)
        self.clayer:addChild(lineSp, 2)
        lineSp:setLine(sPos, ePos)
        self.slotLineSpTb[key] = lineSp -- 存储路线精灵
    end

    local curPos = tradeWarVoApi:getTradeSlotMapPosNow(sPos, ePos, st, et, true)  -- 当前位置地图坐标

    local fleetSp, plistName = tradeWarVoApi:getMapTargetSp(v)
    fleetSp:setPosition(curPos)
    self.clayer:addChild(fleetSp, 3)
    self.slotFleetSpTb[key] = fleetSp

    if plistName then
        table.insert(self.plistNameTb, plistName)
    end

    local function clickFleetHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:battleHandler(v)
    end

    local touchNum = self:checkIsTarget(v) == true and 7 or 6
    local fleetTouchSp = G_addSp(fleetSp, getCenterPoint(fleetSp), "newUI_bkg6.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=touchNum, callFun=clickFleetHandler})
    fleetTouchSp:setVisible(false)
    fleetTouchSp:setScaleX(G_getW(fleetSp)/G_getW(fleetTouchSp))
    fleetTouchSp:setScaleY(G_getH(fleetSp)/G_getH(fleetTouchSp))

    local acMove1 = CCMoveTo:create(et-base.serverTime, ePos)
    local function endCb()
        self:slotEndHandler(v,key)
    end
    local endFunc = CCCallFunc:create(endCb)
    local seq = CCSequence:createWithTwoActions(acMove1, endFunc)
    fleetSp:runAction(seq)
end

function tradeWarTradeMapDialog:battleHandler(data)
    if self:checkIsTarget(data) == true then
        -- 如果是自己，显示报告详情
        if tradeWarVoApi:checkIsMySelf(data[3], data[13]) == true then
            print("如果是自己，显示报告详情")
            local tmpData = self.targetData.tradeData
            local function rCallBack(cellData)
                if cellData then
                    local userData = {nickname=tmpData.nickname,zid=tmpData.zid,pic=tmpData.pic,bpic=tmpData.bpic,apic=tmpData.apic,level=tmpData.level,fc=tmpData.fc}
                    tradeWarVoApi:showTradeDetailDialog(self.layerNum+1,cellData,userData)
                end
            end
            local rob = {uid=tmpData.uid,zid=tmpData.zid,slot=tmpData.slot,utype=tmpData.utype,bs=tmpData.trade.bs}
            tradeWarVoApi:request2GetTradeLog(rCallBack,rob)
            do return end
        end
        local isAlliance = data[1] == 3
        local function confirm()
            local targetId = data[3].."-"..data[4].."-"..data[9].."-"..data[12]
            if isAlliance == false then
                targetId = targetId.."-"..data[1]
            end
            local function rCallBack(backData)
                self:close()
                if backData then
                    -- local needRwdRequest = false
                    if isAlliance == true then
                        if backData.report then
                            local params = backData.report
                            params.win = 2 - params.win
                            params.rw = backData.reward
                            local tmpData = self.targetData.tradeData
                            params.userInfo = {nickname=tmpData.nickname,zid=tmpData.zid,pic=tmpData.pic,bpic=tmpData.bpic,apic=tmpData.apic}
                            -- if params.win == 1 then
                            --     needRwdRequest = true
                            -- end
                            for i = 1, 3, 1 do
                                params.br[i] = 2 - params.br[i]
                            end
                            tradeWarVoApi:showAllianceRobResultSD(self.layerNum+1,self,params)
                        end
                    else
                        if backData.report and SizeOfTable(backData.report) > 0 then
                            if backData.reward then
                                backData.report.r = backData.reward
                            end
                            if backData.win then
                                backData.report.w = backData.win
                            end
                            -- if backData.win == 1 then
                            --     needRwdRequest = true
                            -- end
                            local battleData={data={report=backData.report},isAttacker=true}
                            battleData.battleType=G_FIGHT_TYPE_tradeWar_pRob
                            battleScene:initData(battleData)
                        end
                    end

                    local function refreshRobListHandler()
                        local function robListHandler()
                            eventDispatcher:dispatchEvent("tradeWar.main.refresh2")
                        end
                        tradeWarVoApi:requestGetRobList(robListHandler)
                    end

                    -- if needRwdRequest == true then
                        tradeWarVoApi:requestRobGotoReward(refreshRobListHandler,targetId)
                    -- else
                    --     refreshRobListHandler()
                    -- end
                end
            end
            tradeWarVoApi:request2RobBattle(rCallBack,targetId,isAlliance)
        end
        G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_robPrompt7"),confirm)
    else
        G_showTipsDialog(getlocal("tradeWar_robPrompt10"))
    end
end

function tradeWarTradeMapDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.bgLayer) == true then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    if self.mapData then
        for k, v in pairs(self.mapData) do
            self:addOneTradeLine(v)
        end
    end
end

function tradeWarTradeMapDialog:fastTick()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.bgLayer) == true then
        do return end
    end

    if self.targetData and self.targetData.sPos and self.targetData.ePos then
        local targetKey = self:getSlotKey(self.targetData.sPos, self.targetData.ePos)
        if self.slotFleetSpTb and self.slotFleetSpTb[targetKey] then
            local cPoint = ccp(G_getPx(self.slotFleetSpTb[targetKey]),G_getPy(self.slotFleetSpTb[targetKey]))
            cPoint.y = self.worldSize.height - cPoint.y -- y轴坐标翻转
            local x = G_SW / 2 - cPoint.x
            local y = cPoint.y + G_SH / 2 - self.worldSize.height
            self.clayer:setPosition(ccp(x, y))

            self:refreshSeaHandler()

            -- 获得当前屏幕位置
            self.preScreenPos = self.clayer:convertToNodeSpace(ccp(G_SW / 2, G_SH / 2))
            -- 区分首次显示
            self.preScreenPos.x = self.preScreenPos.x + 1
            self.preScreenPos.y = self.preScreenPos.y + 1
            self.nowScreenPos = self.preScreenPos
        end
    end
end

function tradeWarTradeMapDialog:getSlotKey(s,e)
    return s.x..s.y..e.x..e.y
end

function tradeWarTradeMapDialog:checkIsTarget(tradeData)
    local sMapPos = ccp(tradeData[2][1].x, tradeData[2][1].y)  -- 出发点 地图坐标
    local eMapPos = ccp(tradeData[2][2].x, tradeData[2][2].y)  -- 到达点 地图坐标
    local st = tradeData[11] -- 出发时间
    local et = tradeData[12] -- 到达时间
    if self.targetData.sPos.x == sMapPos.x and self.targetData.sPos.y == sMapPos.y and self.targetData.ePos.x == eMapPos.x and self.targetData.ePos.y == eMapPos.y and self.targetData.st == st and self.targetData.et == et then
        return true
    end
    return false
end

-- 请求超时会调用此方法
function tradeWarTradeMapDialog:timeOutCallBack()
    self.pauseTick = false
end

function tradeWarTradeMapDialog:showCloud()

    if G_isNull(self.clayer) == true then
        do return end
    end

    if self.cloudBatchNode == nil then
        self.cloudBatchNode = CCSpriteBatchNode:create("public/tradeWar/tradeWarMapCloud.pvr.ccz")
        self.clayer:addChild(self.cloudBatchNode,100)
    end

    if self.cloudTb == nil then
        self.cloudTb = {}
    end

    local function addCloud(x,y)
        local sp = CCSprite:createWithSpriteFrameName("tradeWar_map_cloud.png")
        sp:setPosition(ccp(x,y))
        self.cloudBatchNode:addChild(sp)
        return sp
    end

    local curPos = self.clayer:convertToNodeSpace(ccp(G_SW / 2, G_SH / 2))

    -- 显示一个云的区域尺寸
    local areaSize = CCSizeMake(1500, 600)
    -- 当前区域的坐标
    local x = math.floor(curPos.x / areaSize.width) + 1
    local y = math.floor(curPos.y / areaSize.height) + 1
    
    -- 周围一圈，一次检查铺9个区域
    for m = -1, 1, 1 do
        for n = -1, 1, 1 do
            local x1 = (x + m - 1) * areaSize.width
            local y1 = (y + n - 1) * areaSize.height
            
            if self.cloudTb[x1..y1] == nil then
                local x2 = x1 + math.random(areaSize.width*0.3, areaSize.width*0.7)
                local y2 = y1 + math.random(areaSize.height*0.3, areaSize.height*0.7)

                self.cloudTb[x1..y1] = addCloud(x2, y2)
            end
        end
    end
end