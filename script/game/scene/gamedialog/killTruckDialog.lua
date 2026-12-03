
-- 花花僵尸 游戏界面
local killTruckDialog = class("killTruckDialog")

G_requireLua("game/gamemodel/killTruck/killTruckVoApi")

local tank = G_requireLua("game/gamemodel/killTruck/tank")
local truck = G_requireLua("game/gamemodel/killTruck/truck")
local armor = G_requireLua("game/gamemodel/killTruck/armor")

local killTruckMath = G_requireLua("game/gamemodel/killTruck/killTruckMath")

local bornRect = CCRect(G_SW * 0.5 - 50, 0, 100, 120)

local tankDragArea = CCRect(0, 0, 640, G_SH - G_is5x(735,645)) --坦克拖拽的区域

local propDragArea = CCRect(0, 0, 100, 100) --道具拖拽的区域

local tankArea = CCRect(18, G_SH - G_is5x(1010,870), 604, G_is5x(270,220)) --坦克所在区域

local enemyArea = CCRect(18, G_SH - 648, 604, 470) --敌人所在区域

local TANK_GRID_ROW_COUNT = 2

local TANK_GRID_COL_COUNT = 5

local moveZorder = 10

local rstate = {
    START = 0, --回合开始
    BORNENEMY = 1, --敌人出生
    MOVING = 2, --敌人移动中
    OPRATING = 3, --可以操作阶段
    ATTACKING = 4, --坦克攻击阶段
    OVER = 5, --回合结束
}

local gstate = {
    OVER = 0,
    GAMING = 1,
}

function killTruckDialog:ctor(layerNum)
    self.layerNum = layerNum
    self.isMoving = false
    self.touchArr = {}
    self.isTankBorning = false
    self.touchEnabled = true
    self.isDebug = false --本地调试标识，最终上线需要改为false
end

function killTruckDialog:initLayer()
    base.pauseSync = true

    self.bgLayer = CCLayer:create()

    local vo=acHhjsVoApi:getAcVo()

    self.verStr = ""
    if vo and vo.appear >= 2 then
        self.verStr = "_v"..vo.appear
    end

    G_ap("public/acHhjs/acHhjs_battleImage")
    G_ap("public/acZshp/acZshp")
    G_ap("public/towerDefence/tdMapCell")

    G_addScale9Sp(self.bgLayer, getCenterPoint(self.bgLayer), "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, opacity = 0.8 * 255, layerNum=self.layerNum, touchNum=1})

    local bgPic = G_is5x("public/acHhjs/acHhjs_battleMap"..self.verStr..".jpg","public/acHhjs/acHhjs_battleMap2"..self.verStr..".jpg")
    G_addSp_noPlist(self.bgLayer, bgPic, ccp(G_SW * 0.5,G_SH), {anchorCcp=ccp(0.5,1), childNum=1})
    
    self.zombieMap = CCLayer:create()
    self.zombieMap:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.zombieMap, 3)

    G_addSp_noTouch(self.bgLayer, ccp(G_SW/2, 0), "acHhjs_bottomBg.png", {anchorCcp = Anchor.LowerCenter, childNum = 2})

    -- local ft = 1 / 30
    local borngSp = G_addSp_noTouch(self.bgLayer, ccp(G_SW/2, 0), "acHhjs_lightAction1.png", {scale=2, anchorCcp = Anchor.LowerCenter, opacity = 255 * 0.5, childNum = 15})
    G_setBlendFunc(borngSp, GL_SRC_ALPHA, GL_ONE)
    local borngAction = G_getImageSequenceAnimate("acHhjs_lightAction",1,10,0.1,true)
    borngSp:runAction(borngAction)

    self.touchLayer = CCLayer:create()
    self.bgLayer:addChild(self.touchLayer, self.layerNum + 5)

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.touchLayer:registerScriptTouchHandler(tmpHandler, false, -(self.layerNum - 1) * 20 - 3, true)
    self.touchLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.touchLayer:setTouchEnabled(true)

    base:addNeedRefresh(self)

    local function tmpFastTick(dt)
        return self:fastTick(dt)
    end
    self.fastTickID = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tmpFastTick, 0, false)

    self:startGamePlay()

    --刷新
    self.refreshListener = function (event, data)
        if data.action == "born" then --刷新新的敌人
            local atank = killTruckVoApi:getTank(0, 0)
            if not atank or atank.kind < data.kind then --低级弹药不能替换高级弹药
                self:bornTank(data.kind)
            end
        elseif data.action == "kn" then --刷新击杀敌人的数量
            self:refreshKillNum()
        elseif data.action == "floor" then
            if self.floorNumLb and tolua.cast(self.floorNumLb, "CCLabelTTF") then
                self.floorNumLb:setString(string.format("当前层：%d", killTruckVoApi:getFloor()))
            end
        elseif data.action == "en" then
            if self.enemyNumLb and tolua.cast(self.enemyNumLb, "CCLabelTTF") then
                self.enemyNumLb:setString(string.format("敌人数：%d", killTruckVoApi:getEnemyNum()))
            end
        elseif data.action == "showResult" then
            self:showResult()
        end
    end
    eventDispatcher:addEventListener("killtruck.refresh", self.refreshListener)
    self.killNumBg = G_addSp_noTouch(self.bgLayer, ccp(5, G_SH - 50), "acHhjs_killNumBg.png", {anchorCcp = Anchor.MiddleLeft})
    self:refreshKillNum()

    if self.isDebug then
        self.floorNumLb = G_addLb(self.bgLayer, ccp(G_SW * 0.5, G_SH - 60), string.format("当前层：%d", killTruckVoApi:getFloor()), 22, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorWhite})
        self.enemyNumLb = G_addLb(self.bgLayer, ccp(G_SW * 0.5, G_SH - 90), string.format("敌人数：%d", killTruckVoApi:getEnemyNum()), 22, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorWhite})
        self.timeLb = G_addLb(self.bgLayer, ccp(G_SW * 0.5, G_SH - 30), GetTimeStr(base.serverTime - self.gameSt), 26, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorWhite, bold = true})
    end

    local propBg = G_addSp(self.zombieMap, ccp(G_SW - 45, G_SH - 460), "acHhjs_prop_a1.png", {anchorCcp = Anchor.MiddleCenter, zorder = moveZorder})
    -- local paodanSp = G_addSp(propBg, getCenterPoint(propBg), "ac_hczb_prop_a1.png", {anchorCcp = Anchor.MiddleCenter})
    self.propNumLb = G_addLb(propBg, ccp(G_getW(propBg)/2+5, 20), acHhjsVoApi:getProp(), 23, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorWhite})

    propDragArea = CCRect(G_SW - 100, G_getPy(propBg) - 50, 100, 100)

    self:initRewardBox()

    local function closeHandler()
        local function confirmHandler( ... )
            self:gameover()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("killtruck_closeTip"),nil,self.layerNum+2,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    G_addSp(self.bgLayer, ccp(G_SW - 60, G_SH - 50), "closeBtn_2020.png", {layerNum=self.layerNum, touchNum = 6, anchorCcp = Anchor.MiddleCenter, callFun = closeHandler})

    local function showGuideHandler()
        self:showGuide()
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-60, 75), 1, "",{anchorCcp=ccp(0.5,0.5), clickHandler=showGuideHandler, touchNum = 6, childNum = 5})

    return self.bgLayer
end

function killTruckDialog:initRewardBox()
    self.rwdBoxNumLb = {}
    for k = 1, 3, 1 do
        local acCfg = acHhjsVoApi:getCfg()
        local key = "rp"..k
        if acCfg[key] then
            local boxSp = G_addSp(self.bgLayer, ccp(40, G_SH - 115 - (k-1)*70), "acHhjs_box_rp"..k..".png", {anchorCcp = ccp(0.5,1)})
            local lb = G_addLb(boxSp, ccp(50, 28), 0, 20, {anchorCcp = ccp(0,1), fColor = G_ColorWhite})
            self.rwdBoxNumLb[key] = lb
        end
    end
end

function killTruckDialog:refreshKillNum()
    if self.killNumBg and tolua.cast(self.killNumBg, "CCSprite") then
        if self.killNumLb then
            self.killNumLb:removeFromParentAndCleanup(true)
            self.killNumLb = nil
        end
        self.killNumLb = G_getNumPictureLabel(killTruckVoApi:getKillTruckNum(), "ac_zshp_num_", 55)
        self.killNumLb:setAnchorPoint(ccp(0.5,0.5))
        self.killNumLb:setPosition(115,self.killNumBg:getContentSize().height/2)
        self.killNumLb:setScale(0.4)
        self.killNumBg:addChild(self.killNumLb)
    end
end

function killTruckDialog:touchEvent(fn, x, y, touch)
    -- print("touchEvent", fn, x, y, touch)
    if fn == "began" then
        if not self.touchEnabled then
            return 0
        end
        --回合空闲状态才可调整坦克位置或合成
        if self.round_state ~= rstate.OPRATING then
            return 0
        end
        --判断是否在触摸区域，不支持多点触摸
        if SizeOfTable(self.touchArr) >= 1 then
            return 0
        end

        --不在拖拽区域内直接return
        if tankDragArea:containsPoint(ccp(x, y)) == true then
            self.dragType = 1
        elseif propDragArea:containsPoint(ccp(x, y)) == true and self.round_state == rstate.OPRATING then
            self.dragType = 2
        else
            return 0
        end

        if self.dragType == 1 then
            if self.isTankBorning then
                return 0
            end
            local atank, grid = self:isHasTankWithPos(x, y)
            if not atank then --没有触摸到任何网格中的坦克，包括出生地的坦克
                return 0
            end

            self.beginTank = atank
            self.beginGrid = grid

            self.zombieMap:reorderChild(self.beginTank.sprite, moveZorder)

            --生成预览坦克
            if self.beginGrid.row ~= 0 and self.beginGrid.col ~= 0 then
                self:checkRefreshPreviewTank(false, self.beginGrid.row, self.beginGrid.col, atank.kind)
            end
        elseif self.dragType == 2 then
            --检查道具使用情况
            local status = acHhjsVoApi:isPropCanUse()
            if status ~= 0 then
                G_showTipsDialog(getlocal(string.format("acHhjs_useProp%d", status), status == 2 and {acHhjsVoApi:getCfg().use} or {}))
                return 0
            end
            local useType = self:checkUsePropType(x, y)
            if useType == 0 then
                return 0
            end
            self:refreshUsePropShow(x, y, useType)
        end

        self.isMoved = false

        self.touchArr[touch] = touch

        local touchIndex = 0
        for k, v in pairs(self.touchArr) do
            local temTouch = tolua.cast(v, "CCTouch")
            if self and temTouch then
                if touchIndex == 0 then
                    self.firstOldPos = CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                    self.secondOldPos = CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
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
        self.isMoved = true
        if self.multTouch == true then --双点触摸

        else --单点触摸
            local curPos = CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos = ccpSub(curPos, self.firstOldPos)
            -- 部分安卓设备可能存在灵敏度问题
            local moveDisTmp = ccpSub(curPos, self.lastTouchDownPoint)
            if G_isIOS() == false then
                if (math.abs(moveDisTmp.y) + math.abs(moveDisTmp.x)) < 13 then
                    self.isMoved = false
                    do return end
                end
            else
                if (math.abs(moveDisTmp.y) + math.abs(moveDisTmp.x)) < 30 then
                    self.isMoved = false
                    do return end
                end
            end

            self.autoMoveAddPos = ccp((curPos.x - self.firstOldPos.x) * 3, (curPos.y - self.firstOldPos.y) * 3)

            if self.dragType == 1 then
                local tmpPos = ccpAdd(ccp(G_getPx(self.beginTank.sprite), G_getPy(self.beginTank.sprite)), ccp(moveDisPos.x, moveDisPos.y))
                self.beginTank.sprite:setPosition(tmpPos)

                if self.targetTank then
                    self.targetTank.sprite:setVisible(true)
                end

                -- 移动到的
                local tank, targetGrid = self:isHasTankWithPos(G_getPx(self.beginTank.sprite), G_getPy(self.beginTank.sprite), true)
                if targetGrid and targetGrid.row ~= 0 and targetGrid.col ~= 0 then
                    self.targetTank = killTruckVoApi:getTank(targetGrid.row, targetGrid.col)
                    if not self.targetTank or killTruckVoApi:isGridSame(self.beginGrid, targetGrid) then
                        self:checkRefreshPreviewTank(false, targetGrid.row, targetGrid.col, self.beginTank.kind)
                    else
                        self.targetTank.sprite:setVisible(false)
                        if self.beginTank.kind == self.targetTank.kind then
                            self:checkRefreshPreviewTank(false, targetGrid.row, targetGrid.col, self.beginTank.kind + 1)
                        else
                            self:checkRefreshPreviewTank(false, targetGrid.row, targetGrid.col, self.beginTank.kind)
                        end
                    end
                end
            elseif self.dragType == 2 then
                local tmpPos = ccpAdd(ccp(G_getPx(self.usePropSprite), G_getPy(self.usePropSprite)), ccp(moveDisPos.x, moveDisPos.y))
                local useType = self:checkUsePropType(G_getPx(self.usePropSprite), G_getPy(self.usePropSprite))
                self:refreshUsePropShow(tmpPos.x, tmpPos.y, useType)
            end

            self.firstOldPos = curPos
            self.isMoving = true
        end
    elseif fn == "ended" then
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

            if self.dragType == 1 then
                local tank, targetGrid = self:isHasTankWithPos(G_getPx(self.beginTank.sprite), G_getPy(self.beginTank.sprite), true)
                if targetGrid and not killTruckVoApi:isGridSame(self.beginGrid, targetGrid) then
                    --播放放置特效
                    self:playTankPutDownAnim(targetGrid.row, targetGrid.col, function (...)

                    end)

                    local beginKind = self.beginTank.kind

                    --坦克网格状态有变化则需要更新坦克网格信息
                    killTruckVoApi:updateTankGrids(self.beginGrid, targetGrid)

                    --更新坦克状态的显示变化
                    self:updateTankGrids()

                    --坦克位置有变化，不论是移动、合成还是替换位置代表一次有效操作，则可以触发坦克的开火
                    self:doFire()

                    --更新坦克位置操作日志
                    killTruckVoApi:updateOpLog({beginGrid = self.beginGrid, targetGrid = targetGrid})
                else
                    --更新坦克状态的显示变化
                    self:updateTankGrids()
                end

                --销毁预览坦克
                self:checkRefreshPreviewTank(true)
            elseif self.dragType == 2 then
                local useType = self:checkUsePropType(G_getPx(self.usePropSprite), G_getPy(self.usePropSprite))

                self:removeUsePropShow()

                --检测道具是否可以生效（在不在冷却回合中）
                local isInCoolingCd, cd = killTruckVoApi:isPropInCoolingCd(useType)
                if not isInCoolingCd then
                    local status = killTruckVoApi:isPropCanUse(useType)
                    if status ~= 0 then
                        G_showTipsDialog(getlocal(string.format("killtruck_useproplimit%d", useType * 10 + status)))
                    else
                        --使用道具
                        acHhjsVoApi:sendRequest("useprop", {}, function ()

                            self.touchEnabled = false

                            self:playUsePropAnim(useType, function (...)

                                self.touchEnabled = true

                                killTruckVoApi:setPropTakeEffect(useType)

                                if useType == 1 then
                                    killTruckVoApi:costPropTakeEffect(useType)
                                    self:playEnemySilentAnim()
                                end

                                self:refreshProp()

                                --更新坦克状态的显示变化
                                self:updateTankGrids()

                                --使用道具后直接开火
                                self:doFire()

                                --更新使用道具日志
                                killTruckVoApi:updateOpLog({usp = useType})


                            end)

                            eventDispatcher:dispatchEvent("acHhjs.refresh", {action = "others"})

                            --使用道具数量打点
                            G_dadian2(string.format("acHhjs_useProp%d", useType), 1)

                        end)
                    end
                elseif useType > 0 and cd and cd > 0 then
                    G_showTipsDialog(getlocal("killtruck_usepropcooling", {cd}))
                end
            end
        end
        self:clearTouchEventVars()
    else
        self:clearTouchEventVars()
    end
end

--清除一些在触摸移动过程中创建的变量
function killTruckDialog:clearTouchEventVars()
    self.beginGrid = nil
    self.beginTank = nil
    self.targetTank = nil
    self.touchArr = nil
    self.touchArr = {}
    self.dragType = 0
    self.multTouch = false
    self.secondOldPos = nil
    self.firstOldPos = nil
    self.isMoving = false
    self.isMoved = false
    self.touchEnabled = true
    self:removeUsePropShow()
end

function killTruckDialog:isHasTankWithPos(x, y, isMoveEnd)
    --判断是否触摸到网格中的坦克
    local tankTb = killTruckVoApi:getTanks()

    --判断是否触摸到了坦克的出生地
    local bornRow, bornCol = 0, 0
    if bornRect:containsPoint(ccp(x, y)) and tankTb and tankTb[bornRow] and tankTb[bornRow][bornCol] then
        local bornTank = tankTb[bornRow][bornCol]
        local sprite = tolua.cast(bornTank.sprite, "CCSprite")

        local tRect = CCRect(killTruckMath.bornPos.x - G_getW(sprite) * 0.5, killTruckMath.bornPos.y - G_getH(sprite) * 0.5, G_getW(sprite), G_getH(sprite))
        if tRect:containsPoint(ccp(x, y)) == true then
            return bornTank, {row = bornRow, col = bornCol}
        end
    end

    --筛出移动到的网格
    for m = 1, TANK_GRID_ROW_COUNT do
        for n = 1, TANK_GRID_COL_COUNT do
            local tmpTank
            if tankTb[m] and tankTb[m][n] then
                tmpTank = tankTb[m][n]
            end
            local tPos = killTruckMath:getTankGridPos(m, n)
            local tRect = CCRect(tPos.x - killTruckMath.gridSize.width * 0.5, tPos.y - killTruckMath.gridSize.height * 0.5, killTruckMath.gridSize.width, killTruckMath.gridSize.height)
            if tRect:containsPoint(ccp(x, y)) == true then
                return tmpTank, {row = m, col = n}
            end
        end
    end

    return nil
end

--1：拖到敌方区域，2：拖到己方区域
function killTruckDialog:checkUsePropType(x, y, isMoveEnd)
    if enemyArea:containsPoint(ccp(x, y)) then
        return 1
    elseif tankArea:containsPoint(ccp(x, y)) then
        return 2
    end
    return 0
end

function killTruckDialog:refreshUsePropShow(x, y, useType)
    local propShow
    if self.usePropSprite and tolua.cast(self.usePropSprite, "CCSprite") then
        propShow = self.usePropSprite
    end
    if not propShow or (propShow and propShow:getTag() ~= useType) then
        self:removeUsePropShow()
        propShow = nil
    end
    if propShow then
        G_setP(self.usePropSprite, ccp(x, y))
        do return end
    end

    local pic = "acHhjs_prop_a1.png"

    self.usePropSprite = G_addSp(self.zombieMap, ccp(x, y), pic, {anchorCcp = Anchor.MiddleCenter, tag = useType, zorder = moveZorder, scale = 1})
    if useType > 0 and not self.usePropAreaSprite and not self.propEffectLb then
        self.usePropAreaSprite = G_addSp(self.zombieMap, useType == 1 and ccp(323, G_SH - 417) or ccp(320, G_SH - 873), string.format("acHhjs_propArea%d.png", useType), {anchorCcp = Anchor.MiddleCenter, tag = useType})
        self.propEffectTipBg = G_addSp(self.zombieMap, useType == 1 and ccp(320, G_SH - 368) or ccp(320, G_SH - 874), string.format("acHhjs_propEffectBg%d.png", useType), {anchorCcp = Anchor.MiddleCenter, zorder = moveZorder - 1})
        G_addSp(self.propEffectTipBg, ccp(65, G_getH(self.propEffectTipBg) - 58), pic, {anchorCcp = Anchor.MiddleCenter, scale = 0.5})
        G_addWrapLb(self.propEffectTipBg, ccp(250, G_getH(self.propEffectTipBg) - 48), getlocal(string.format("killtruck_propeffect%d", useType)), G_getLS(20, 16), 256, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorWhite, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    end
end

function killTruckDialog:removeUsePropShow()
    if self.usePropSprite and tolua.cast(self.usePropSprite, "CCSprite") then
        self.usePropSprite:removeFromParentAndCleanup(true)
        self.usePropSprite = nil
    end
    if self.usePropAreaSprite and tolua.cast(self.usePropAreaSprite, "CCSprite") then
        self.usePropAreaSprite:removeFromParentAndCleanup(true)
        self.usePropAreaSprite = nil
    end
    if self.propEffectTipBg and tolua.cast(self.propEffectTipBg, "CCSprite") then
        self.propEffectTipBg:removeFromParentAndCleanup(true)
        self.propEffectTipBg = nil
    end
end

function killTruckDialog:startGamePlay()
    self:resetGamePlay()
    self:bornTank(1) --初始就生成最普通的坦克
end

function killTruckDialog:resetGamePlay()
    killTruckVoApi:reset()

    self.round_state = rstate.START --回合开始
    self.game_state = gstate.GAMING --游戏状态

    self.dragType = 0 --1 拖拽坦克， 2 拖拽道具

    self.gameSt = base.serverTime --游戏开始时间戳
end

function killTruckDialog:playGameOver(overInfo)

    local overLayerNum = self.layerNum + 1

    self.overBg = G_addScale9Sp(self.bgLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function()end, opacity = 255 * 0.8, layerNum = overLayerNum, touchNum = 1, childNum = 20})

    local scoreBg = G_addSp(self.overBg, ccp(G_SW * 0.5, G_SH - G_is5x(300,220)), "acHhjs_resultBg1.png", {anchorCcp = Anchor.MiddleCenter})

    G_addOneEff(scoreBg, ccp(326,208.5), 10, "acHhjs_resultAction", {isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, delay = 0.1, scale = 4, childNum=1})

    local totalkillNumLb = G_getNumPictureLabel(killTruckVoApi:getKillTruckNum(), "ac_zshp_num_", 55)
    totalkillNumLb:setAnchorPoint(ccp(0.5,0.5))
    local numLen = string.len(tostring(killTruckVoApi:getKillTruckNum()))
    totalkillNumLb:setPosition(G_getW(scoreBg) * 0.5 - ((numLen-1)/2)*60, G_getH(scoreBg) * 0.5)
    scoreBg:addChild(totalkillNumLb)

    local rewardBg = G_addScale9Sp(self.overBg, ccp(G_SW * 0.5, G_getPy(scoreBg) - 120), "acHhjs_resultBg2.png", CCRect(0, 130, G_SW, 131), CCSizeMake(G_SW,500), {anchorCcp = Anchor.UpperCenter})
    G_addWrapLb(rewardBg, ccp(G_getW(rewardBg) * 0.5, G_getH(rewardBg) - 77), getlocal("acHhjs_result_title"), G_getLS(38, 26), 200, {anchorCcp = Anchor.MiddleCenter, fColor = ccc3(254,255,206), lbType = "center", lbTypeV = "center"})

    local function okHandler()
        self.tv = nil
        self.overBg:removeFromParentAndCleanup(true)
        self.overBg = nil

        self:resetGamePlay()
        self:close()

        base.pauseSync = false
        G_SyncData()

        eventDispatcher:dispatchEvent("acHhjs.refresh", {action = "show"})
    end
    G_addBtn(rewardBg, overLayerNum, ccp(G_getW(rewardBg)/2,0), getlocal("confirm"), "newUI_btn8.png", "newUI_btn8.png", okHandler, {touchNum=6,anchorCcp=ccp(0.5,0.5),childNum=5})

    if overInfo and overInfo.reward then
        self.cellWidth = G_SW
        self.cellHeight = 100
        self.oneRowNum = 5
        self.overRewardTb = overInfo.reward
        local num = #self.overRewardTb
        self.tvNum = math.ceil(num/self.oneRowNum)
        self.tvPosXTb = G_getIconSequencePosx(2,self.cellHeight,self.cellWidth/2,self.oneRowNum)

        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,self.cellHeight*3),nil)
        self.tv:setTableViewTouchPriority(-(overLayerNum-1)*20-4)
        self.tv:setPosition(0,90)
        rewardBg:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function killTruckDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local iconWidth = self.cellHeight - 10
        local overLayerNum = self.layerNum + 1

        for k = 1, self.oneRowNum, 1 do
            local cellIdx = self.oneRowNum * idx + k
            local cellData = self.overRewardTb[cellIdx]
            if cellData then
                local iconSp = G_getItemIcon(cellData,iconWidth,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true,iconWidth,20,nil,true)
                iconSp:setPosition(self.tvPosXTb[k],self.cellHeight/2)
                iconSp:setTouchPriority(-(overLayerNum-1)*20-3)
                cell:addChild(iconSp)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function killTruckDialog:gameIsOver()
    --检查最后一行格子中是否有敌人，如果有说明游戏就结束了
    for n = 1, killTruckMath.col do
        local enemy = killTruckVoApi:getEnemy(killTruckMath.row, n)
        if enemy and enemy.tag == 1 and enemy.hp and tonumber(enemy.hp) > 0 and not killTruckVoApi:isPropTakeEffect(killTruckMath.propType.ENEMY_TAKEEFFECT) then
            self.game_state = gstate.OVER
            return true
        end
    end
    return false
end

function killTruckDialog:timeOutCallBack()
    self:showResult()
    acHhjsVoApi:sendRequest("get", {})
end

function killTruckDialog:showResult()
    local overInfo = {}
    -- 获得前端存储的奖励数据
    overInfo.reward = FormatItem(acHhjsVoApi:getRewardData())    
    self:playGameOver(overInfo)
end

function killTruckDialog:gameover()
    local opLog = killTruckVoApi:getOpLog()
    local nborn = killTruckVoApi:getnborn(true)
    local gc = acHhjsVoApi:getVo().uc
    local areaid = killTruckVoApi:getAreaid()
    local kn = killTruckVoApi:getKillTruckNum()

    local function overHandler()
        base:removeTimeOutEvent(self)
        self:showResult()
    end
    base:addTimeOutEvent(self)
    acHhjsVoApi:requestRandOver(overHandler, true)

    --游戏时长打点 1 - 20 分钟内
    local time = math.floor((base.serverTime - self.gameSt) / 60)
    if time >= 1 and time <= 20 then
        G_dadian2(string.format("acHhjs_gtime%d", time), 1)
    end
end

function killTruckDialog:bornTank(kind)
    killTruckVoApi:bornTank(kind)
    self:updateTank(0, 0)

    self.isTankBorning = true

    local bTank = killTruckVoApi:getTank(0, 0)

    local tPos = killTruckMath:getTankGridPos(0, 0, bTank.kind)
    bTank.sprite:setPosition(ccp(tPos.x, tPos.y - 120))
    bTank.sprite:runAction(CCSequence:createWithTwoActions(CCMoveTo:create(0.3, tPos), CCCallFunc:create(function (...)

        self.isTankBorning = false

    end)))
end

function killTruckDialog:bornEnemys()
    self.round_state = rstate.BORNENEMY
    killTruckVoApi:updateFloor()

    local enemys = killTruckVoApi:getBornEnemys()

    --生成敌人
    if enemys and enemys.e and next(enemys.e) then
        local tr = truck:create(enemys.e.k, enemys.e.h, 0, enemys.e.c, enemys.e)
        killTruckVoApi:setEnemy(tr, 0, enemys.e.c)

        local tPos = killTruckMath:getEnemyGridPos(0, enemys.e.c, enemys.e.k, true, tr.tag)

        tr:setParent(self.zombieMap)

        G_setP(tr.sprite, tPos)

        killTruckVoApi:addEnemyNum()
    end

    --生成弹药
    if enemys and enemys.a and next(enemys.a) then
        local ar = armor:create(enemys.a.k, 0, enemys.a.c)
        killTruckVoApi:setEnemy(ar, 0, enemys.a.c)

        local tPos = killTruckMath:getEnemyGridPos(0, enemys.a.c, enemys.a.k, true, ar.tag)

        ar:setParent(self.zombieMap)

        G_setP(ar.sprite, tPos)
    end

    --生成敌人后记录生成日志
    if enemys and (enemys.e or enemys.a) then
        killTruckVoApi:updateOpLog({enemys = enemys})
    end

    --生成敌人和弹药后开始前进一格
    self:doMoving()
end

--更新坦克网格显示
function killTruckDialog:updateTankGrids(isRefreshBorn)
    for m = 1, TANK_GRID_ROW_COUNT do
        for n = 1, TANK_GRID_COL_COUNT do
            self:updateTank(m, n)
        end
    end
    if isRefreshBorn ~= false then
        self:updateTank(0, 0)
    end
end

function killTruckDialog:updateTank(row, col)
    local atank = killTruckVoApi:getTank(row, col)
    if atank then
        atank:updateTex()
        atank:setParent(self.zombieMap)

        local tPos = killTruckMath:getTankGridPos(row, col, atank.kind)
        G_setP(atank.sprite, tPos)

        self.zombieMap:reorderChild(atank.sprite, (row == 0) and moveZorder or row)
    end
end

--敌人移动
function killTruckDialog:doMoving()
    self.round_state = rstate.MOVING

    for m = killTruckMath.row, 0, -1 do
        for n = 1, killTruckMath.col do
            local enemy = killTruckVoApi:getEnemy(m, n)
            if enemy then
                killTruckVoApi:moveForward(m, n)
                enemy:moveForward()
                enemy:removeSilentEffect()
            end
        end
    end

    killTruckVoApi:updateOpLog({isMoving = '1'})
end

--坦克开火
function killTruckDialog:doFire()
    self.round_state = rstate.ATTACKING --开火后视为回合攻击状态

    --开火前先更新一下每一列坦克是否可以开火的状态
    killTruckVoApi:updateCanFire()

    for m = 1, TANK_GRID_ROW_COUNT do
        for n = 1, TANK_GRID_COL_COUNT do
            local atank = killTruckVoApi:getTank(m, n)
            if atank and atank.doFire and type(atank.doFire) == "function" then
                atank:doFire()
            end
        end
    end
end

function killTruckDialog:tick()
    if self.isDebug and self.game_state ~= gstate.OVER then
        if self.timeLb and tolua.cast(self.timeLb, "CCLabelTTF") then
            self.timeLb:setString(GetTimeStr(base.serverTime - self.gameSt))
        end
    end

    if self and self.bgLayer and self.rwdBoxNumLb then
        for k, v in pairs(self.rwdBoxNumLb) do
            v:setString(acHhjsVoApi:getRewardBoxNum(k))
        end
    end
end

function killTruckDialog:fastTick(dt)
    if self.game_state == gstate.OVER then --已结束无需检测其它逻辑
        do return end
    end
    --检测回合状态
    if self.round_state == rstate.MOVING then --敌人往前推进需要检测是否推进结束
        local flag = false
        for m = 0, killTruckMath.row do
            for n = 1, killTruckMath.col do
                local enemy = killTruckVoApi:getEnemy(m, n)
                if enemy and enemy.isMoving then
                    flag = true
                end
            end
        end

        if not flag then --如果敌方目标都已推进一步视为回合处于空闲状态
            self.round_state = rstate.OPRATING
        end
    elseif self.round_state == rstate.ATTACKING then --如果仍处于攻击状态，则需要检测是否攻击结束
        self.round_state = rstate.OVER
        for m = 1, TANK_GRID_ROW_COUNT do
            for n = 1, TANK_GRID_COL_COUNT do
                local atank = killTruckVoApi:getTank(m, n)
                if atank and atank.fastTick and type(atank.fastTick) == "function" then
                    atank:fastTick(dt)
                end
                if atank and atank.isFiring then
                    self.round_state = rstate.ATTACKING
                end
                if atank and atank.bullets and next(atank.bullets) then
                    for k, bt in pairs(atank.bullets) do
                        if bt and bt.fastTick then
                            bt:fastTick(dt)
                            self.round_state = rstate.ATTACKING --如果还有一颗子弹在进攻中，则将回合状态再次重置为进攻状态
                        end
                    end
                end
            end
        end
    elseif self.round_state == rstate.OVER then
        if self:gameIsOver() then
            self:gameover()
        else
            self.round_state = rstate.START
        end
    elseif self.round_state == rstate.START then
        --更新回合数
        killTruckVoApi:updateRound()

        --检测是否消耗己方道具生效回合数
        local isTake = killTruckVoApi:isPropTakeEffect(killTruckMath.propType.OWNSIDE_TAKEEFFECT)
        if isTake then
            killTruckVoApi:costPropTakeEffect(killTruckMath.propType.OWNSIDE_TAKEEFFECT)
        end
        --如果己方使用道具效果不生效了则坦克恢复到生效前的状态
        if isTake and not killTruckVoApi:isPropTakeEffect(killTruckMath.propType.OWNSIDE_TAKEEFFECT) then

            killTruckVoApi:revertTanks()

            self:updateTankGrids(false)
        end

        --如果抑制敌人前进技能生效，则直接处理return，无需生成新的敌人和弹药
        if killTruckVoApi:isPropTakeEffect(killTruckMath.propType.ENEMY_TAKEEFFECT) then

            killTruckVoApi:costPropTakeEffect(killTruckMath.propType.ENEMY_TAKEEFFECT)

            self.round_state = rstate.OPRATING
        else
            self:bornEnemys()
        end
    end
end

--坦克放置后的特效
function killTruckDialog:playTankPutDownAnim(row, col, callback)
    local pos = killTruckMath:getTankGridPos(row, col)
    local putyanSp = CCSprite:createWithSpriteFrameName("acHhjs_putyan1.png")
    G_playFrame(putyanSp, {frmn = 10, perdelay = 0.1, frname = "acHhjs_putyan", callback = function (...)

        putyanSp:removeFromParentAndCleanup(true)
        putyanSp = nil

        if callback then
            callback()
        end

    end})
    G_setP(putyanSp, pos)
    self.zombieMap:addChild(putyanSp, row)
end

--坦克升级动画
function killTruckDialog:playUsePropAnim(useType, callback)
    if useType == 1 then
        local pos = {ccp(474.5, G_SH - 587), ccp(191, G_SH - 474), ccp(462, G_SH - 227), ccp(406, G_SH - 386.5), ccp(242.5, G_SH - 239.5), ccp(193, G_SH - 435), ccp(461.5, G_SH - 189)}
        local scale = {1.59, 1.61, 1.38, 1.06, 1.10, 1.38, 0.95}
        local planeSp = G_addSp(self.zombieMap, ccp(G_SW * 0.5, 0), "acHhjs_plane.png", {anchorCcp = Anchor.UpperCenter, zorder = moveZorder})
        planeSp:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.3, ccp(0, G_SH + 108)), CCCallFunc:create(function (...)

            planeSp:removeFromParentAndCleanup(true)
            planeSp = nil

            for k = 1, 7 do

                self.zombieMap:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(k * 0.1), CCCallFunc:create(function (...)

                    local paozhaSp = CCSprite:createWithSpriteFrameName("acHhjs_baozha1.png")

                    G_playFrame(paozhaSp, {frmn = 10, perdelay = 0.1, frname = "acHhjs_baozha", callback = function (...)

                        paozhaSp:removeFromParentAndCleanup(true)
                        paozhaSp = nil

                    end})
                    G_setP(paozhaSp, pos[k])
                    self.zombieMap:addChild(paozhaSp, moveZorder)
                    paozhaSp:setScale(scale[k])

                end)))

            end

        end)))
    elseif useType == 2 then
        for m = 1, TANK_GRID_ROW_COUNT do
            for n = 1, TANK_GRID_COL_COUNT do
                local btank = killTruckVoApi:getTank(m, n)
                if btank then
                    local pos = killTruckMath:getTankGridPos(m, n)
                    local upgradeSp = CCSprite:createWithSpriteFrameName("acHhjs_upgrade1.png")
                    G_setBlendFunc(upgradeSp, GL_SRC_ALPHA, GL_ONE)

                    G_playFrame(upgradeSp, {frmn = 10, perdelay = 0.1, frname = "acHhjs_upgrade", callback = function (...)

                        upgradeSp:removeFromParentAndCleanup(true)
                        upgradeSp = nil

                    end})
                    G_setP(upgradeSp, ccp(pos.x + 9, pos.y + 51))
                    self.zombieMap:addChild(upgradeSp, m)
                end
            end
        end
    end

    self.zombieMap:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(useType == 1 and 1.6 or 1.0), CCCallFunc:create(function (...)
        if callback then
            callback()
        end
    end)))
end

function killTruckDialog:playEnemySilentAnim()
    local egrids = killTruckVoApi:getEnemys()
    if egrids and next(egrids) then
        for m, es in pairs(egrids) do
            for m, e in pairs(es) do
                if e and e.kind then
                    e:addSilentEffect()
                end
            end
        end
    end
end

--敌人出现的提示
function killTruckDialog:refreshBornTip(col, kind)
    if self.bornTip and kind ~= self.bornTip:getTag() then
        self.bornTip:removeFromParentAndCleanup(true)
        self.bornTip = nil
    end
    local tPos = killTruckMath:getEnemyGridPos(0, col, kind)
    if not self.bornTip then
        self.bornTip = G_addSp_noTouch(self.zombieMap, tPos, kind == 1 and "acHhjs_bornTip.png" or "acHhjs_boss.png", {anchorCcp = Anchor.MiddleCenter, zorder = 15, tag = kind})
    else
        G_setP(self.bornTip, tPos)
    end
end

--在坦克拖动过程中创建预览坦克
function killTruckDialog:checkRefreshPreviewTank(isRemove, row, col, kind)
    if self.previewTank then
        self.previewTank:destroy()
        self.previewTank = nil
    end

    if isRemove then
        do return end
    end

    self.previewTank = tank:create(kind, row, col)

    self.previewTank:updateTex()
    self.previewTank:setParent(self.zombieMap)
    self.previewTank.sprite:setOpacity(255 * 0.5)
    local tPos = killTruckMath:getTankGridPos(row, col, self.previewTank.kind)
    G_setP(self.previewTank.sprite, tPos)
end

function killTruckDialog:refreshProp()
    if self.propNumLb and tolua.cast(self.propNumLb, "CCLabelTTF") then
        self.propNumLb:setString(acHhjsVoApi:getProp())
    end
end

--引导
function killTruckDialog:showGuide()
    self.guideLayer = CCLayer:create()
    self.guideLayer:setAnchorPoint(ccp(0, 0))
    self.guideLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.guideLayer, moveZorder + 10)

    local function closeGuideHandler( ... )
        if self.guideLayer and tolua.cast(self.guideLayer,"CCLayer") then
            self.guideLayer:removeFromParentAndCleanup(true)
            self.guideLayer = nil
            self.guideMap = nil
        end
    end

    G_addScale9Sp(self.guideLayer, getCenterPoint(self.guideLayer), "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {callFun=closeGuideHandler, anchorCcp = Anchor.MiddleCenter, opacity = 255, layerNum=self.layerNum+1, touchNum = 2})

    self.guideMap = G_addSp_noPlist(self.guideLayer, "public/acHhjs/acHhjs_guideBg.jpg", ccp(G_SW/2,G_SH), {anchorCcp=ccp(0.5,1), childNum=1})

    local scaleY = G_is5x(1, G_SH/self.guideMap:getContentSize().height)
    self.guideMap:setScaleY(scaleY)

    local mapH = G_getH(self.guideMap)

    local tb = {
        {anchor = Anchor.LowerLeft, pos = ccp(310, mapH - 205), width = 330},
        {anchor = Anchor.LowerLeft, pos = ccp(265, mapH - 592), width = 230},
        {anchor = Anchor.LowerLeft, pos = ccp(190, mapH - 675), width = 320},
        {anchor = Anchor.LowerLeft, pos = ccp(325, mapH - 910), width = 230},
        {anchor = Anchor.LowerCenter, pos = ccp(320, mapH - 995), width = 600},
        {anchor = Anchor.MiddleLeft, pos = ccp(190, mapH - 50), width = 330},
    }

    for k, v in pairs(tb) do
        local hAlignment, vAlignment = kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter
        if v.anchor.x == 1 then
            hAlignment = kCCTextAlignmentRight
        elseif v.anchor.x == 0 then
            hAlignment = kCCTextAlignmentLeft
        end
        if v.anchor.y == 1 then
            vAlignment = kCCVerticalTextAlignmentTop
        elseif v.anchor.y == 0 then
            vAlignment = kCCVerticalTextAlignmentBottom
        end
        local lb = GetTTFLabelWrap(getlocal(string.format("killtruck_guide%d", k)),G_getLS(20, 16),CCSizeMake(v.width,0),hAlignment,vAlignment)
        lb:setAnchorPoint(v.anchor)
        lb:setPosition(v.pos)
        lb:setScaleY(1/scaleY)
        self.guideMap:addChild(lb, 1)
    end
end

function killTruckDialog:close()
    self:dispose()
end

function killTruckDialog:dispose()
    killTruckVoApi:reset()
    base:removeFromNeedRefresh(self)

    self.bgLayer:stopAllActions()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self.touchArr = {}

    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fastTickID)
    self.fastTickID = nil

    eventDispatcher:removeEventListener("killtruck.refresh", self.refreshListener)
    self.refreshListener = nil

    G_rp("public/acHhjs/acHhjs_battleImage")
    G_rp("public/acZshp/acZshp")
    G_rp("public/towerDefence/tdMapCell")
end

return killTruckDialog
