acLoggingMapVo = {}
function acLoggingMapVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acLoggingMapVo:dispose()
    G_rj("public/acLogging/loggingMap.jpg")
    for k,v in pairs(self.buildVoTb) do
        if v.dispose then
            v:dispose()
        end
    end
    for k,v in pairs(self.cubSpTb) do
        v:stopAllActions()
        v:removeFromParentAndCleanup(true)
        v = nil
    end
end

function acLoggingMapVo:getMoveSpeed()
    return acLoggingVoApi:getCfg2().moveSpeed
end

function acLoggingMapVo:initMap(parentDialog)
    self.parentDialog = parentDialog
    self.moveLayer = parentDialog.moveLayer
    self.mapLayer = parentDialog.mapLayer
    self.unlockLayer = parentDialog.unlockLayer
    local mapSp=G_addSp_noPlist(self.mapLayer, "public/acLogging/loggingMap.jpg", ccp(0,0), {anchorCcp=ccp(0, 0), childNum=1})
    self.mapW = G_getW(mapSp)
    self.mapH = G_getH(mapSp)
    self.allCellTb = {}
    self.cubSpTb = {}
    self.cubSpTb2 = {}
    
    local cfg2 = acLoggingVoApi:getCfg2()
    self.polygonTb = cfg2.polygonTb
    self.buildInfoTb = cfg2.allBuilds
    local playerPos = cfg2.playerPos
    self.leftTreeVoTb = {}
    self.rightTreeVoTb = {}

    -- 地图焦点
    local fx,fy=self:checkMoveMap(G_SW*0.5-playerPos[1], G_SH*0.5-playerPos[2])
    self.moveLayer:setPosition(fx, fy)

    local cfg = acLoggingVoApi:getCfg2()
    
    self:initMapCell(1)
    if cfg.cfgState==2 then
        self:initTest(20)
    elseif cfg.cfgState==3 then
        self:initEditMap(20)
    end
    self:initBuild(3)
    self:initTree(5,3)
    self:initPeople(4, playerPos[1], playerPos[2])
    self:refreshUnlockSp()
end

-- 测试用---生成六边形网格地图
function acLoggingMapVo:initEditMap(childNum)
    local allCells = acLoggingVoApi:getCfg2().allCells
    self.selectCellIdx = 1
    local cellNode = CCNode:create()
    self.moveLayer:getParent():addChild(cellNode, childNum)

    local pathIdTb = {}
    local testBtn=G_addSp(self.moveLayer:getParent(), ccp(100,G_SH-300), "acLogging_cell3.png", {anchorCcp=ccp(0.5,0.5), childNum=10, scale=1, layerNum=100, touchNum=20, callFun=function()
        local pathStr = G_Json.encode(pathIdTb)
        G_copyToClipboard(pathStr)
        print(pathStr)
    end})
    G_addLb(testBtn, G_getC(testBtn), "测试层", 20, {anchorCcp=ccp(0.5,0.5)})

    local mapSp = G_addSp_noPlist(cellNode, "public/acLogging/loggingMap.jpg", ccp(0,0), {anchorCcp=ccp(0, 0), childNum=0})

    cellNode:setScaleX(G_SW/G_getW(mapSp))
    cellNode:setScaleY(G_SH/G_getH(mapSp)*0.6)

    local w = 122*1.5-2    -- 六边形宽度（像素）
    local h = 74    -- 六边形高度（像素）
    local offsetX = 90  -- 相邻行水平偏移（示例值，需调整）
    local spacingY = 35 -- 垂直间距（示例值，需调整）

    -- 目标地图尺寸
    local mapWidth = self.mapW
    local mapHeight = self.mapH

    -- 遍历铺贴（分奇偶行错位）
    for row = 0, math.ceil(mapHeight / spacingY) do
        local startX = (row % 2 == 0) and 0 or offsetX
        for col = 0, math.ceil(mapWidth / w) do
            local x = startX + col * w
            local y = row * spacingY
            if x <= mapWidth and y <= mapHeight then
                local idx = row*math.ceil(mapWidth/w)+col
                local cellSp
                cellSp = G_addSp(mapSp, ccp(x, y), "acLogging_cell1.png", {anchorCcp=ccp(0,0), layerNum=100, touchNum
                =100, callFun=function(a,b,tag)
                    print(tag)
                    cellSp.tag=idx
                    local lb = tolua.cast(cellSp:getChildByTag(1136),"CCLabelTTF")
                    if cellSp:getChildByTag(1136) then
                        smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), function()end, getlocal("dialog_title_prompt"), "已经点过这个了地块了，是忽略还是取消这个地块" , nil, 10000, nil, nil, function()
                                cellSp:removeAllChildrenWithCleanup(true)
                                self.selectCellIdx = self.selectCellIdx - 1
                            end, "什么也不做","取消此地块标记")
                        return
                    end
                    G_addLb(cellSp, G_getC(cellSp), self.selectCellIdx, 45, {anchorCcp=ccp(0.5,0.5), isblend=true, tag=1136})
                    local sp=G_addSp(cellSp, ccp(0,0), "acLogging_cell2.png", {anchorCcp=ccp(0,0)})
                    sp:setColor(ccc3(0,0,0))
                    pathIdTb[self.selectCellIdx] = idx
                    self.selectCellIdx = self.selectCellIdx + 1
                end, tag=idx})
                for k,v in pairs(allCells) do
                    if idx==v then
                        G_addLb(cellSp, ccp(G_getW(cellSp)*0.5, G_getH(cellSp)*0.5+10), self.selectCellIdx, 30, {anchorCcp=ccp(0.5,0.5), isblend=true, tag=1136})
                        G_addLb(cellSp, ccp(G_getW(cellSp)*0.5, G_getH(cellSp)*0.5-10), idx, 30, {anchorCcp=ccp(0.5,0.5), isblend=true, tag=1136, fColor=G_ColorRed})
                        local sp=G_addSp(cellSp, ccp(0,0), "acLogging_cell2.png", {anchorCcp=ccp(0,0)})
                        sp:setColor(ccc3(0,0,0))
                        pathIdTb[self.selectCellIdx] = idx
                        self.selectCellIdx = self.selectCellIdx + 1
                    end
                end
            end
        end
    end
end

function acLoggingMapVo:initPeople(childNum, bx, by)
    -- local playerNode = CCNode:create()
    -- self.treeNode:addChild(playerNode, childNum)
    self.playerVo=acLoggingPlayerVo:new()
    self.playerVo:init(self.treeNode, bx, by)
end

function acLoggingMapVo:focusBuild1(callFun, isGoBack)
    local b1Cfg = acLoggingVoApi:getCfg2().allBuilds[1]
    local x,y=b1Cfg.px, b1Cfg.py
    if isGoBack then
        x,y=self:getPlayerPos()
    end
    local mx, my = self:checkMoveMap(G_SW*0.5-x-100, G_SH*0.5-y+150)
    E_moveTo(self.moveLayer, ccp(mx, my), 0.5)
    E_moveTo(self.unlockLayer, ccp(mx, my), 0.5, function()
        if callFun then
            callFun()
        end
    end)
end

function acLoggingMapVo:initBuild(childNum)
    local buildNode = CCNode:create()
    self.mapLayer:addChild(buildNode, childNum)
    self.buildVoTb = {}
    for k,v in pairs(self.buildInfoTb) do
        local buildVo
        if v.type==1 then
            buildVo = acLoggingBuild1Vo:new(function(callback, isGoBack) self:focusBuild1(callback, isGoBack) end, self.parentDialog.layerNum)
        elseif v.type==2 then
            buildVo = acLoggingBuild2Vo:new()
        elseif v.type==3 then
            buildVo = acLoggingBuild3Vo:new()
        elseif v.type==4 then
            buildVo = acLoggingBuild4Vo:new()
        elseif v.type==5 then
            buildVo = acLoggingBuild5Vo:new()
        elseif v.type==6 then
            buildVo = acLoggingBuild6Vo:new()
        end
        buildVo:init(buildNode, v)
        table.insert(self.buildVoTb, buildVo)
    end
end

-- 生成树林
function acLoggingMapVo:initTree(childNum_up, childnum_down)
    local treeNode=CCNode:create()--CCSpriteBatchNode:create("public/acLogging/loggingMapTree.pvr.ccz")
    self.treeNode = treeNode
    self.mapLayer:addChild(treeNode, childNum_up)

    local treeNode2=CCSpriteBatchNode:create("public/acLogging/loggingMapTree.pvr.ccz")
    self.mapLayer:addChild(treeNode2, childnum_down)

    local cfg = acLoggingVoApi:getCfg2()
    local leftTreeCfg = cfg.leftTreeCells
    for k,v in pairs(leftTreeCfg) do
        local cellSp = self.allCellTb[v]
        local treeVo = acLoggingTreeVo:new()
        if cellSp then
            treeVo:init(treeNode, cellSp, k, true, v, treeNode2)
            table.insert(self.leftTreeVoTb, treeVo)
        end
    end

    local rightTreeCfg = cfg.rightTreeCells
    for k,v in pairs(rightTreeCfg) do
        local cellSp = self.allCellTb[v]
        local treeVo = acLoggingTreeVo:new()
        if cellSp then
            treeVo:init(treeNode, cellSp, k, false, v, treeNode2)
            table.insert(self.rightTreeVoTb, treeVo)
        end
    end
end

-- 检测砍树
function acLoggingMapVo:checkCutTree(isLeft, rect)
    local cutTb = {}
    local tb = isLeft and self.leftTreeVoTb or self.rightTreeVoTb
    for k,v in pairs(tb) do
        local isCut = v:checkCutTree(rect)
        if isCut then
            table.insert(cutTb, v.cellIdx)
        end
    end
    return cutTb
end

function acLoggingMapVo:getCutTreeDesc(isLeft)
    local hasNoCut = false --是否有没砍的
    local isAllNoCut = true --是否全没砍
    local tb = isLeft and self.leftTreeVoTb or self.rightTreeVoTb
    for k,v in pairs(tb) do
        if v.isUnlock==true then
            if v.canCut==true then
                hasNoCut = true
            else
                isAllNoCut = false
            end
        end
    end
    return hasNoCut,isAllNoCut
end

-- 恢复树木
function acLoggingMapVo:huiFu(isLeft)
    if isLeft then
        for k,v in pairs(self.leftTreeVoTb) do
            v:huiFu()
        end
    else
        for k,v in pairs(self.rightTreeVoTb) do
            v:huiFu()
        end
    end
end

function acLoggingMapVo:initTest(childNum)
    local testNode = CCNode:create()
    self.mapLayer:addChild(testNode, childNum)
    testNode:setVisible(false)

    local testBtn=G_addSp(self.moveLayer:getParent(), ccp(100,300), "acLogging_cell3.png", {anchorCcp=ccp(0.5,0.5), childNum=10, scale=1, layerNum=100, touchNum=20, callFun=function()
        print("hide")
        testNode:setVisible(not testNode:isVisible())
    end})
    G_addLb(testBtn, G_getC(testBtn), "测试层", 20, {anchorCcp=ccp(0.5,0.5)})

    local mapSp=G_addSp_noPlist(testNode, "public/acLogging/loggingMap.jpg", ccp(0,0), {anchorCcp=ccp(0, 0), childNum=1})
    mapSp:setOpacity(0)

    for k,v in pairs(self.polygonTb) do
        local cellSp = G_addSp(testNode, ccp(v[1], v[2]), "acLogging_cell3.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=1})
        G_addLb(cellSp, G_getC(cellSp), k, 36, {anchorCcp=ccp(0.5,0.5)})
    end

    for k,v in pairs(self.buildInfoTb) do
        local cellSp = G_addSp(testNode, ccp(v.x, v.y), "acLogging_handler2.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        cellSp:setScale(v.w/G_getW(cellSp))
        G_addLb(cellSp, G_getC(cellSp), "build-"..v.id, 36, {anchorCcp=ccp(0.5,0.5), scale=1/(v.w/G_getW(cellSp))})
    end

    local w = 122*1.5-2    -- 六边形宽度（像素）
    local h = 74    -- 六边形高度（像素）
    local offsetX = 90  -- 相邻行水平偏移（示例值，需调整）
    local spacingY = 35 -- 垂直间距（示例值，需调整）

    -- 目标地图尺寸
    local mapWidth = self.mapW
    local mapHeight = self.mapH

    local allCells = acLoggingVoApi:getCfg2().allCells
    -- 遍历铺贴（分奇偶行错位）
    for row = 0, math.ceil(mapHeight / spacingY) do
        local startX = (row % 2 == 0) and 0 or offsetX
        for col = 0, math.ceil(mapWidth / w) do
            local x = startX + col * w
            local y = row * spacingY
            if x <= mapWidth and y <= mapHeight then
                local idx = row*math.ceil(mapWidth/w)+col
                for k,v in pairs(allCells) do
                    if idx==v then
                        -- local cellSp = G_addSp(cellNode, ccp(x, y), "acLogging_cell1.png", {anchorCcp=ccp(0,0), childNum=3})
                        G_addLb(mapSp, ccp(x+61, y+37+15), k, 30, {anchorCcp=ccp(0.5,0.5), isblend=true, tag=1136})
                        G_addLb(mapSp, ccp(x+61, y+37-15), idx, 30, {anchorCcp=ccp(0.5,0.5), isblend=true, tag=1136, fColor=G_ColorRed})
                        -- self.allCellTb[idx] = cellSp
                    end
                end
                
            end
        end
    end
end

function acLoggingMapVo:getTreeVoByCellId(cellId)
    for k,v in pairs(self.leftTreeVoTb) do
        if v.cellId == cellId then
            return v
        end
    end
    for k,v in pairs(self.rightTreeVoTb) do
        if v.cellId == cellId then
            return v
        end
    end
end

function acLoggingMapVo:getBuildVoByCellId(cellId)
    local vo = acLoggingVoApi:getAcVo()
    local cfg = acLoggingVoApi:getCfg2()
    for k1,bcfg in pairs(cfg.allBuilds) do
        for k2,v in pairs(bcfg.cellTb or {}) do
            if cellId==v then
                return self.buildVoTb[bcfg.id]
            end
        end
    end
end

function acLoggingMapVo:refreshUnlockSp()
    local clkSp
    local costIcon
    local costLb
    local vo = acLoggingVoApi:getAcVo()
    local cellSp1 = self:getCellSpById()
    if cellSp1==nil then
        return
    end
    local x,y = G_getPx(cellSp1), G_getPy(cellSp1)
    local costNum = acLoggingVoApi:getUnlockCostById()
    if self.clkSp==nil then
        clkSp = G_addSp(self.unlockLayer, ccp(x,y), "acLogging_cell1.png", {anchorCcp=ccp(0,0), layerNum=self.parentDialog.layerNum, touchNum=3, callFun=function(a,b,tag)
            if self.parentDialog.curUidx~=self.parentDialog.UI_UNLOCK and self.parentDialog.curUidx~=self.parentDialog.UI_MAIN then
                print("不在解锁模式")
                return
            end
            local cellSp = self:getCellSpById()
            if cellSp==nil then
                return
            end
            if self.parentDialog.curUidx==self.parentDialog.UI_MAIN then
                self.parentDialog:gotoUnlock()
            end
            if acLoggingVoApi:getAcVo().p1<acLoggingVoApi:getUnlockCostById() then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
                local td = acFhjtbGetDiceSD:new()
                local params = {layerNum = self.parentDialog.layerNum, titleStr = getlocal("tactical_getWay"), buyCallFun=function()
                        eventDispatcher:dispatchEvent("acLoggingRefreshRes")
                        self:refreshUnlockSp()
                    end, width = 540, height = 500, dataTb={acType="fmhd", wayTb=vo.acCfg.getActive}}
                td:init(params)
                return
            end
            local cid = acLoggingVoApi:getUnlockCellIdx()
            local allCells = acLoggingVoApi:getCfg2().allCells
            local cellId = allCells[cid]
            local function getRawardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.fmhd then

                    costIcon:setVisible(false)
                    costLb:setVisible(false)
                    local treeVo = self:getTreeVoByCellId(cellId)
                    if treeVo then
                        treeVo.treeSp:setVisible(false)
                    end

                    local buildVo = self:getBuildVoByCellId(cellId)
                    if buildVo then
                        buildVo.buildSp:setVisible(false)
                    end

                    local function showFun()
                        cellSp:removeAllChildrenWithCleanup(true)

                        local treeVo = self:getTreeVoByCellId(cellId)
                        if treeVo then
                            treeVo.treeSp:setVisible(true)
                            treeVo:huiFu(true)
                        end

                        local buildVo = self:getBuildVoByCellId(cellId)
                        if buildVo then
                            buildVo.buildSp:setVisible(true)
                            buildVo:refreshState(true)
                        end
                    end


                    G_addOneEff(clkSp, ccp(G_getW(clkSp)*0.5, G_getH(clkSp)+10), 5, "logging_cellEff", {isblend=false, isOne=true, delay = 0.1, anchorCcp=ccp(0.5, 0.5), callBack=function()
                            acLoggingVoApi:updateData(sData.data.fmhd)
                            FormatItem2(sData.data.fmhd.reward, true, true)
                            showFun()
                            local cellSp3 = self:getCellSpById()
                            if cellSp3 then
                                cellSp3:setOpacity(0)
                                G_addSp(cellSp3, ccp(0,0), "acLogging_cell3.png", {anchorCcp=ccp(0,0), childNum=3})
                                local x,y = G_getPx(cellSp3), G_getPy(cellSp3)
                                local mx, my = self:checkMoveMap(G_SW*0.5-x, G_SH*0.5-y)
                                E_moveTo(self.moveLayer, ccp(mx, my), 0.5)
                                E_moveTo(self.unlockLayer, ccp(mx, my), 0.5, function()
                                    self.parentDialog:hideWait()
                                    eventDispatcher:dispatchEvent("acLoggingRefreshRes")
                                end)
                            else
                                self.parentDialog:hideWait()
                                eventDispatcher:dispatchEvent("acLoggingRefreshRes")
                            end
                    end})
                end
            end

            self.parentDialog:showWait()
            local cid = acLoggingVoApi:getUnlockCellIdx()
            socketHelper:fmhd_unland(cid, getRawardCallback)
        end, opacity=1})
        local clkSpW = G_getW(clkSp)
        local clkSpH = G_getH(clkSp)
        G_addLb(clkSp, ccp(clkSpW*0.5, clkSpH*0.5), 0, 25, {anchorCcp=ccp(0.5,0.5), isblend=true, tag=666})
        G_addSp(clkSp, ccp(clkSpW*0.5, clkSpH*0.5), "acLogging_p1.png", {anchorCcp=ccp(1,0.5), scale=0.4, tag=888})
        self.clkSp = clkSp
    end
    self.clkSp:setPosition(x, y)
    
    local clkSpW = G_getW(self.clkSp)
    costLb = tolua.cast(self.clkSp:getChildByTag(666),"CCLabelTTF")
    costIcon = tolua.cast(self.clkSp:getChildByTag(888),"CCSprite")
    costLb:setString(costNum)
    costLb:setPositionX(clkSpW*0.5+15)
    costIcon:setPositionX(G_getPx(costLb)-G_getW(costLb)*0.5)
    costIcon:setVisible(true)
    costLb:setVisible(true)
    self.unlockLayer:setPosition(G_getPx(self.moveLayer), G_getPy(self.moveLayer))
    if vo.p1<costNum then
        costLb:setColor(G_ColorRed)
    else
        costLb:setColor(G_ColorWhite)
    end

    self:updateCubSp(1)
    self:updateCubSp(2)
    local tb, tb2, len2 = acLoggingVoApi:getNearUnlockInfo()
    for i=1,len2 do
        self:updateCubSp2(i,tb2[i])
    end
end

-- 生成六边形网格地图
function acLoggingMapVo:initMapCell(childNum)
    local cellNode=CCSpriteBatchNode:create("public/acLogging/loggingMapCell.pvr.ccz")
    self.mapLayer:addChild(cellNode, childNum)

    local w = 122*1.5-2    -- 六边形宽度（像素）
    local h = 74    -- 六边形高度（像素）
    local offsetX = 90  -- 相邻行水平偏移（示例值，需调整）
    local spacingY = 35 -- 垂直间距（示例值，需调整）

    -- 目标地图尺寸
    local mapWidth = self.mapW
    local mapHeight = self.mapH

    local allCells = acLoggingVoApi:getCfg2().allCells
    local cid = acLoggingVoApi:getUnlockCellIdx()
    local cellId = allCells[cid]
    -- 遍历铺贴（分奇偶行错位）
    for row = 0, math.ceil(mapHeight / spacingY) do
        local startX = (row % 2 == 0) and 0 or offsetX
        for col = 0, math.ceil(mapWidth / w) do
            local x = startX + col * w
            local y = row * spacingY
            if x <= mapWidth and y <= mapHeight then
                local idx = row*math.ceil(mapWidth/w)+col
                for k=1,#allCells do
                    local v = allCells[k]
                    if idx==v then
                        local cellSp = G_addSp(cellNode, ccp(x, y), "acLogging_cell1.png", {anchorCcp=ccp(0,0), childNum=3, tag=k})
                        if k<cid then
                            cellSp:setOpacity(0)
                        end
                        self.allCellTb[idx] = cellSp
                        if idx==cellId then
                            cellSp:setOpacity(0)
                            G_addSp(cellSp, ccp(0,0), "acLogging_cell3.png", {anchorCcp=ccp(0,0), childNum=3})
                        end
                    end
                end
                
            end
        end
    end
end

function acLoggingMapVo:getCellSpById()
    local cid = acLoggingVoApi:getUnlockCellIdx()
    local allCells = acLoggingVoApi:getCfg2().allCells
    local cellId = allCells[cid]
    local sp = self.allCellTb[cellId]
    return sp, cellId
end

function acLoggingMapVo:getPlayerPos()
    return self.playerVo:getPlayerPos()
end

-- 检查障碍物，在不规则多边形里自由移动，躲避障碍
function acLoggingMapVo:checkThings(x, y)
    local canMove = true
    -- 在不规则多边形里自由移动
    if G_isPointInPolygon(x, y, self.polygonTb)==false then
        print("移动范围超出多边形")
        return false
    end

    -- 角色圆和建筑圆是否相交
    for k,v in pairs(self.buildInfoTb) do
        if G_getDistance3(x, y-self.playerVo.spr, v.x, v.y, self.playerVo.spr+v.w*0.5)==true then
            if v.id==5 or v.id==6 or v.id==7 or v.id==8 then
                print("到运送点了...", v.id)
                
                if v.id==5 or v.id==6 then
                    self.playerVo:startCarry(v.id, self)
                elseif v.id==7 then
                    if self.playerVo.carryNum>0 and self.playerVo.carryType==1 then
                        self.playerVo:stopCarry(v.id, self)
                    else
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true and sData.data.fmhd then
                                acLoggingVoApi:updateData(sData.data.fmhd)
                                eventDispatcher:dispatchEvent("acLoggingRefreshRes")
                                self.playerVo:startCarry(v.id, self)
                            end
                        end
                        socketHelper:fmhd_get(requestCallBack)
                    end
                elseif v.id==8 and self.playerVo.carryNum>0 and self.playerVo.carryType==2 then
                    self.playerVo:stopCarry(v.id, self)
                end
            else
                print("遇到障碍物...", v.id)
                return false
            end
        end
    end
    
    return canMove
end

-- 地图移动
function acLoggingMapVo:move(x,y,ax,ay,rNum)
    x=G_getInt(x)
    y=G_getInt(y)
    local moveLayer=self.moveLayer
    local fx=G_getPx(moveLayer)
    local fy=G_getPy(moveLayer)

    local function getLimit2(xx,yy,rx,ry)
        if xx<rx then
            xx=rx
        elseif xx>self.mapW-rx then
            xx=self.mapW-rx
        end

        if yy<ry then
            yy=ry
        elseif yy>self.mapH-ry then
            yy=self.mapH-ry
        end
        return xx,yy
    end

    local w,h = self.playerVo:getPlayerWH()
    x,y=getLimit2(x, y, w*0.5, h*0.5)

    if x+fx>G_SW*0.5 and ax>0 then
        fx=G_getPx(moveLayer)-ax
    elseif x+fx<G_SW*0.5 and ax<0 then
        fx=G_getPx(moveLayer)-ax
    end

    if y+fy>G_SH*0.5 and ay>0 then
        fy=G_getPy(moveLayer)-ay
    elseif y+fy<G_SH*0.5 and ay<0 then
        fy=G_getPy(moveLayer)-ay
    end

    local function getLimit1(xx,yy)
        if xx>0 then
            xx=0
        elseif xx<G_SW-self.mapW then
            xx=G_SW-self.mapW
        end

        if yy>0 then
            yy=0
        elseif yy<G_SH-self.mapH then
            yy=G_SH-self.mapH
        end
        return xx,yy
    end

    fx,fy=self:checkMoveMap(fx, fy)

    self.playerVo:setRotation(rNum)
    if self:checkThings(x,y)==true then
        self.moveLayer:setPosition(fx, fy)
        self.unlockLayer:setPosition(fx, fy)
        self.playerVo:setPosition(x, y)
    end
end

function acLoggingMapVo:checkMoveMap(xx, yy)
    local scale = self.moveLayer:getScale()
    if xx>0 then
        xx=0
    elseif xx<G_SW-self.mapW*scale then
        xx=G_SW-self.mapW*scale
    end

    if yy>0 then
        yy=0
    elseif yy<G_SH-self.mapH*scale then
        yy=G_SH-self.mapH*scale
    end
    return xx,yy
end

function acLoggingMapVo:tick()
    local b1vo = self.buildVoTb[1]
    if b1vo then
        b1vo:refreshQiPao()
    end
    local b2vo = self.buildVoTb[2]
    if b2vo then
        b2vo:making()
    end
end

function acLoggingMapVo:fastTick(dt)
    if self.playerVo then
        self.playerVo:fastTick(dt)
    end
end

function acLoggingMapVo:startRun()
   if self.playerVo then
        self.playerVo:startRun()
    end 
end

function acLoggingMapVo:stopRun()
   if self.playerVo then
        self.playerVo:stopRun()
    end 
end


function acLoggingMapVo:updateCubSp(showIdx)
    if self.cubSpTb[showIdx]==nil then
        self.cubSpTb[showIdx] = G_addSp(self.unlockLayer, ccp(0, 0), "logging_qp.png", {anchorCcp=ccp(0.5,0), childNum=20})--, layerNum=self.parentDialog.layerNum, touchNum=20, callFun=function() end})
        G_addSp(self.cubSpTb[showIdx], G_getC(self.cubSpTb[showIdx]), "logging_qp.png", {anchorCcp=ccp(0.5,0.5), tag=3366})
        
        local time = 0.07
        local rotate1=CCRotateTo:create(time, 30)
        local rotate2=CCRotateTo:create(time, -30)
        local rotate3=CCRotateTo:create(time, 20)
        local rotate4=CCRotateTo:create(time, -20)
        local rotate5=CCRotateTo:create(time, 0)

        local delay=CCDelayTime:create(1)
        local acArr=CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(delay)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        self.cubSpTb[showIdx]:runAction(repeatForever)


        local showFun=CCCallFunc:create(function() self.cubSpTb[showIdx]:setVisible(true) end)
        local hideFun=CCCallFunc:create(function() self.cubSpTb[showIdx]:setVisible(false) end)
        local showDelay=CCDelayTime:create(5)
        local hideDelay=CCDelayTime:create(5)

        local acArr=CCArray:create()
        acArr:addObject(showFun)
        acArr:addObject(showDelay)
        acArr:addObject(hideFun)
        acArr:addObject(hideDelay)

        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        self.cubSpTb[showIdx]:runAction(repeatForever)
    end

    local cid = acLoggingVoApi:getUnlockCellIdx()
    local allCells = acLoggingVoApi:getCfg2().allCells
    local cellId = allCells[cid]
    -- local sp = self.allCellTb[cellId]

    local tb = acLoggingVoApi:getNearUnlockInfo()
    if tb[showIdx]==nil then
        self.cubSpTb[showIdx]:setVisible(false)
    else
        local cellId = tb[showIdx][1]
        local cellCfg = tb[showIdx][2]
        local sp = self.allCellTb[cellId]

        local iconSp = tolua.cast(self.cubSpTb[showIdx]:getChildByTag(3366), "CCSprite")
        if iconSp then
            iconSp:removeFromParentAndCleanup(true)
            iconSp = nil
        end
        iconSp = G_addSp(self.cubSpTb[showIdx], G_getC(self.cubSpTb[showIdx]), "logging_qp.png", {anchorCcp=ccp(0.5,0.5), tag=3366})
        local item = FormatItem(cellCfg.r)[1]
        G_addItem(iconSp, self.layerNum, ccp(G_getW(iconSp)*0.5, G_getH(iconSp)*0.5+10), 50, item, {anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=true, isNoBg=true})
        self.cubSpTb[showIdx]:setPosition(G_getPx(sp)+G_getW(sp)*0.5, G_getPy(sp)+G_getH(self.cubSpTb[showIdx])*0.5)
    end
end

function acLoggingMapVo:updateCubSp2(showIdx, v)
    if self.cubSpTb2[showIdx]==nil then
        self.cubSpTb2[showIdx] = G_addSp(self.unlockLayer, ccp(0, 0), "logging_qp.png", {anchorCcp=ccp(0.5,0), childNum=20})
        G_addSp(self.cubSpTb[showIdx], G_getC(self.cubSpTb[showIdx]), "logging_qp.png", {anchorCcp=ccp(0.5,0.5), tag=3366})
        
        local time = 0.07
        local rotate1=CCRotateTo:create(time, 30)
        local rotate2=CCRotateTo:create(time, -30)
        local rotate3=CCRotateTo:create(time, 20)
        local rotate4=CCRotateTo:create(time, -20)
        local rotate5=CCRotateTo:create(time, 0)

        local delay=CCDelayTime:create(1)
        local acArr=CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(delay)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        self.cubSpTb2[showIdx]:runAction(repeatForever)
    end

    local cid = acLoggingVoApi:getUnlockCellIdx()
    local allCells = acLoggingVoApi:getCfg2().allCells
    local cellId = allCells[cid]

    if v==nil then
        self.cubSpTb2[showIdx]:setVisible(false)
    else
        local cellId = v[1]
        local cellCfg = v[2]
        local sp = self.allCellTb[cellId]

        local iconSp = tolua.cast(self.cubSpTb2[showIdx]:getChildByTag(3366), "CCSprite")
        if iconSp then
            iconSp:removeFromParentAndCleanup(true)
            iconSp = nil
        end
        iconSp = G_addSp(self.cubSpTb2[showIdx], G_getC(self.cubSpTb2[showIdx]), "logging_qp.png", {anchorCcp=ccp(0.5,0.5), tag=3366})
        local item = FormatItem(cellCfg.r)[1]
        G_addItem(iconSp, self.layerNum, ccp(G_getW(iconSp)*0.5, G_getH(iconSp)*0.5+10), 50, item, {anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=true, isNoBg=true})
        self.cubSpTb2[showIdx]:setPosition(G_getPx(sp)+G_getW(sp)*0.5, G_getPy(sp)+G_getH(self.cubSpTb2[showIdx])*0.5)
    end
end



