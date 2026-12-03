-- 联合对抗 抽奖界面
acLhdkTab1=commonDialog:new()

function acLhdkTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.touchArr={}

    G_ap("public/acLhdk/acLhdkEff")

    return nc
end

function acLhdkTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.fragmentSize = CCSizeMake(120, 120)
    self.bgMainH = 610
    self.rolePosY = G_SH-585

    local sx = 0
    local sy = -8

    self:initTableView()

    return self.bgLayer
end

function acLhdkTab1:initTableView()
    -- 背景图
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acLhdk/ac_lhdk_tab1Bkg.jpg", ccp(G_SW/2, G_SH-60), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- -- 活动时间
    local timeStr1 = acLhdkVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-210), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5),childNum=3})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, G_SH-90), 8, "ac_lhdk_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {acLhdkVoApi:getAcCfg("helpReward")}, {}, {}, {}, {}, {acLhdkVoApi:getAcCfg("dailyLimit")}}})

    -- 活动描述
    local topDescLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH-225), getlocal("ac_lhdk_tabDesc"), G_getLS(20,16), G_SW-20, {anchorCcp=ccp(0.5, 1), childNum=3, lbType="center"})

    -- 按钮
    local topBtnY = G_SH-270
    local function btnFun(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then
            local titleStr = getlocal("ac_ryml_tab1")
            acLhdkVoApi:showRewardArrSD(self.layerNum+1, titleStr, 540, 540, "ac_lhdkSD_bkg.png", CCRect(270, 70, 1, 1), "ac_lhdkSD_closeBtn.png", 515)
        elseif tag == 2 then
            require "luascript/script/game/scene/gamedialog/activityAndNote/getWay2Dialog"
            local wayTb = {}
            wayTb = acLhdkVoApi:getAcCfg("getActive")
            local td = getWay2Dialog:new()
            local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_nqct_lb9"), width = 540, height = 730, dataTb={acType="lhdk", wayTb=wayTb}}
            td:init(params)
        end

    end
    local btnR = G_addBtn(self.bgLayer, self.layerNum, ccp(10, topBtnY), "", "ac_lhdk_btnReward.png", "ac_lhdk_btnReward.png", btnFun, {anchorCcp=ccp(0, 0.5), childNum=3, tag=1})
    local btnAdd = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-10, topBtnY), "", "ac_lhdk_btnAdd.png", "ac_lhdk_btnAdd.png", btnFun, {anchorCcp=ccp(1, 0.5), childNum=3, tag=2})

    -- 代币数量
    self:refreshItemNode()

    -- 积分展示
    self:refreshScore()

    -- 主体部分
    self:refreshMainContent()
end

function acLhdkTab1:refreshItemNode()
    local nodeX = G_SW-60
    local nodeY = G_SH-270

    if self.itemNode and tolua.cast(self.itemNode, "ccNode") then
        self.itemNode:removeFromParentAndCleanup(true)
        self.itemNode = true
    end
    
    local itemNode = CCNode:create()
    self.itemNode = itemNode
    self.bgLayer:addChild(itemNode, 3)

    local nodeW = 0
    local itemCfg = acLhdkVoApi:getAcCfg("acProp")
    local itemInfo = FormatItem(itemCfg)[1]
    local ownNum = acLhdkVoApi:getAcItemNum(itemInfo.key)

    -- 拥有数量
    local ownStr = "x"..FormatNumber(ownNum)
    local ownNumLb = G_addLb(itemNode, ccp(0, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=1})
    nodeW = nodeW + G_getW(ownNumLb)

    -- 代币图标
    local iconSize = 40
    local upgradeItemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    upgradeItemIcon:setTouchPriority(-(self.layerNum-1)*20-4)
    upgradeItemIcon:setAnchorPoint(ccp(1, 0.5))
    upgradeItemIcon:setPosition(ccp(0 - G_getW(ownNumLb), 0))
    itemNode:addChild(upgradeItemIcon, 1)
    nodeW = nodeW + iconSize

    itemNode:setContentSize(CCSizeMake(nodeW,1))
    itemNode:setPosition(ccp(nodeX, nodeY))
end

function acLhdkTab1:refreshScore()
    if self.scoreBg and tolua.cast(self.scoreBg, "LuaCCSprite") then
        self.scoreBg:removeFromParentAndCleanup(true)
        self.scoreBg = nil
    end
    local scoreBg = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-115), "ac_lhdk_scoreBg.png", {anchorCcp=ccp(0.5, 1), childNum=3})
    self.scoreBg = scoreBg

    local pkInfoL, pkInfoR = acLhdkVoApi:getPKInfo()

    local serverName_left, serverName_right=acLhdkVoApi:getServerNames()
    local scoreLeft = pkInfoL and pkInfoL[4] or 0 -- 分数
    local scoreRight = pkInfoR and pkInfoR[4] or 0
    local allWinLeft = pkInfoL[3] -- 连胜次数
    local allWinRight = pkInfoR[3]

    local nameY = G_getH(scoreBg) - 23
    local nameXInterval = 195
    local scoreY = G_getH(scoreBg) - 30
    local scoreXInterval = 55
    local winY = G_getH(scoreBg) - 56
    local winX1Interval = 115
    local winX2Interval = 170
    local centerX = G_getW(scoreBg)/2

    -- 服的名字
    local nameLeft = G_addWrapLb(scoreBg, ccp(centerX-nameXInterval, nameY), serverName_left, G_getLS(20,16), 180, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=ccc3(32,54,100)})
    local nameRight = G_addWrapLb(scoreBg, ccp(centerX+nameXInterval, nameY), serverName_right, G_getLS(20,16), 180, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=ccc3(32,54,100)})
    -- 积分值
    local scoreLeft = G_addLb(scoreBg, ccp(centerX-scoreXInterval, scoreY), scoreLeft, G_getLS(24, 20), {anchorCcp=ccp(0.5, 0.5)})
    local scoreRight = G_addLb(scoreBg, ccp(centerX+scoreXInterval, scoreY), scoreRight, G_getLS(24, 20), {anchorCcp=ccp(0.5, 0.5)})
    -- 输赢计数
    local winNumLeft = G_addLb(scoreBg, ccp(centerX-winX1Interval, winY), getlocal("ac_lhdk_lbWinAndLose", {pkInfoL[1], pkInfoL[2]}), G_getLS(18, 14), {anchorCcp=ccp(1, 0.5)})
    local winNumRight = G_addLb(scoreBg, ccp(centerX+winX1Interval, winY), getlocal("ac_lhdk_lbWinAndLose", {pkInfoR[1], pkInfoR[2]}), G_getLS(18, 14), {anchorCcp=ccp(0, 0.5)})
    -- 连胜次数
    local lbY = G_getLS(winY, winY-G_getH(winNumLeft)/2)
    local lbAnchY = G_getLS(0.5, 1)
    if allWinLeft > 0 then
        G_addWrapLb(scoreBg, ccp(G_getLS(centerX-winX2Interval, winNumLeft:getPositionX()), lbY), getlocal("ac_lhdk_lbWinContinue", {allWinLeft}), G_getLS(18,14), 110, {anchorCcp=ccp(1, lbAnchY), childNum=1, lbType="right"})
    end

    if allWinRight > 0 then
        G_addWrapLb(scoreBg, ccp(G_getLS(centerX+winX2Interval, winNumRight:getPositionY()), lbY), getlocal("ac_lhdk_lbWinContinue", {allWinRight}), G_getLS(18,14), 110, {anchorCcp=ccp(0, lbAnchY), childNum=1, lbType="left"})
    end
end

function acLhdkTab1:refreshMainContent(checkShowFlag)
    -- if self.mainBg and tolua.cast(self.mainBg, "LuaCCScale9Sprite") then
    --     self.mainBg:removeFromParentAndCleanup(true)
    --     self.mainBg = nil
    -- end
    local mainBg = G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,1), childNum=2} )
    mainBg:setOpacity(0)
    self.mainBg = mainBg

    -- 足球的阴影
    local ballShadowSp = G_addSp(self.mainBg, ccp(G_SW*0.5, G_SH-800), "ac_lhdk_fooballShadow.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    self.ballShadowSp = ballShadowSp
    -- 足球
    local ballSp = G_addSp(self.mainBg, ccp(G_SW*0.5, G_SH-755), "ac_lhdk_fooball.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    self.ballSp = ballSp
    -- 力度值展示
    self:updatePowerInfo()
    -- 准备守门那个
    local defenseRoleSp = G_addSp(self.mainBg, ccp(G_SW*0.5, self.rolePosY), "ac_lhdk_defenseRole1.png", {anchorCcp=ccp(0.5, 0), childNum=1})
    self.defenseRoleSp = defenseRoleSp
    -- 躺着那个
    local defenseRoleSp11 = G_addSp(self.mainBg, ccp(G_SW*0.5, self.rolePosY), "ac_lhdk_defenseRole3.png", {anchorCcp=ccp(1, 0), childNum=1, opacity=0})
    self.defenseRoleSp11 = defenseRoleSp11
    local defenseRoleSp12 = G_addSp(self.mainBg, ccp(G_SW*0.5, self.rolePosY), "ac_lhdk_defenseRole3_2.png", {anchorCcp=ccp(0, 0), childNum=1, opacity=0})
    self.defenseRoleSp12 = defenseRoleSp12
    -- 抱球那个
    local defenseRoleSp2 = G_addSp(self.mainBg, ccp(G_SW*0.5, self.rolePosY), "ac_lhdk_defenseRole2.png", {anchorCcp=ccp(0.5, 0), childNum=1, opacity=0})
    self.defenseRoleSp2 = defenseRoleSp2

    -- 射门的箭头
    self.arrTop = G_addSp(self.mainBg, ccp(0, 0), "ac_lhdk_arrTop.png", {anchorCcp=ccp(0.5, 0), childNum=3})
    self.arrBot = G_addSp(self.mainBg, ccp(0, 0), "ac_lhdk_arrBot.png", {anchorCcp=ccp(0.5, 1), childNum=3})
    -- 虚影足球
    self.ballShadow = G_addSp(self.mainBg, ccp(0, 0), "ac_lhdk_ballShadow.png", {anchorCcp=ccp(0.5, 1), childNum=3})
    -- 瞄准点
    self.shootPointY = G_SH-398
    self.shootPointY1 = G_SH - 523
    self.shootPoint = G_addSp(self.mainBg, ccp(0, 0), "ac_lhdk_anchor.png", {anchorCcp=ccp(0.5, 0), childNum=3})
    self:resetArrAndBallPos()

    -- 足球拖拽事件处理
    self.minTouchx,self.maxTouchx=50,G_VisibleSizeWidth - 50
    self.minTouchy,self.maxTouchy=0,G_VisibleSizeHeight-695
    local touchLayer=CCLayer:create()
    self.bgLayer:addChild(touchLayer,2)
    touchLayer:setBSwallowsTouches(false)
    touchLayer:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end
    touchLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,false)
    touchLayer:setTouchPriority(-(self.layerNum-1)*20-3)
end

-- 重置箭头以及虚影足球的位置
function acLhdkTab1:resetArrAndBallPos()
    self.arrTop:setPosition(ccp(self.ballSp:getPositionX(), self.ballSp:getPositionY()))
    self.arrBot:setPosition(ccp(self.ballSp:getPositionX(), self.ballSp:getPositionY()))
    self.ballShadow:setPosition(ccp(self.ballSp:getPositionX(), self.ballSp:getPositionY()))
    self.shootPoint:setPosition(self.ballSp:getPositionX(), self.shootPoint:getPositionY())
    self.arrTop:setOpacity(0)
    self.arrBot:setOpacity(0)
    self.ballShadow:setOpacity(0)
    self.shootPoint:setOpacity(0)
    self.defenseRoleSp:setPosition(ccp(G_SW*0.5, self.rolePosY))
end

function acLhdkTab1:isTouchInArea(x,y)
	if (y>=self.minTouchy and y<=self.maxTouchy) and (x >= self.minTouchx and x <= self.maxTouchx) then
		return true
	end
	return false
end

function acLhdkTab1:touchEvent(fn,x,y,touch)
	if fn=="began" then
		if self.touchEnable==false then
			return false
		end
		table.insert(self.touchArr,touch)
		if SizeOfTable(self.touchArr)>1 or self:isTouchInArea(x, y) == false then
			self.touchArr={}
			return false
		end
		self.startPos=ccp(x,y)

        self.arrTop:setOpacity(255)
        self.arrBot:setOpacity(255)
        self.ballShadow:setOpacity(255)
        self.shootPoint:setOpacity(255)

        -- 移除助力次数展示的部分
        if self.powerBg and tolua.cast(self.powerBg, "LuaCCSprite") then
            self.powerBg:removeFromParentAndCleanup(true)
            self.powerBg = nil
        end

		return true
	elseif fn=="moved" then
        if self:isTouchInArea(x,y)==true then
            self.ballShadow:setPosition(ccp(x, y))
            -- 绿色瞄准点的位置
            local ballMoveDisX = x - self.ballSp:getPositionX()
            local ballMoveDisY = self.ballSp:getPositionY() - y + 190
            self.shootPoint:setPositionX(self.ballSp:getPositionX() - ballMoveDisX)
            if self.ballSp:getPositionY() + ballMoveDisY > self.shootPointY then
                self.shootPoint:setPositionY(self.shootPointY)
            elseif self.ballSp:getPositionY() + ballMoveDisY < self.shootPointY1 then
                self.shootPoint:setPositionY(self.shootPointY1)
            else
                self.shootPoint:setPositionY(self.ballSp:getPositionY() + ballMoveDisY)
            end
            -- 箭头旋转角度
            local rotationTop = G_getAngleByPos(ccp(x, y), ccp(self.shootPoint:getPositionX(), self.shootPoint:getPositionY()))
            self.arrTop:setRotation((90-rotationTop))
            self.arrBot:setRotation((90-rotationTop))
            -- 下部分箭头的缩放
            local moveDis = G_getDistance(self.ballSp:getPositionX(),self.ballSp:getPositionY(),x,y)
            if moveDis > G_getH(self.arrBot) - 50 then
                self.arrBot:setScaleY(moveDis/G_getH(self.arrBot))
            end
        end

	elseif fn=="ended" then
		self.touchArr={}
        self.ballShadowSp:setOpacity(0)
        -- 射球
        local function shootFun()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            -- 道具不够
            local itemCfg = acLhdkVoApi:getAcCfg("acProp")
            local itemInfo = FormatItem(itemCfg)[1]
            local ownNum = acLhdkVoApi:getAcItemNum(itemInfo.key)
    
            if ownNum <= 0 then
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {itemInfo.name}))
                -- 重置球虚影等的临时位置
                self:resetArrAndBallPos()
                self:updatePowerInfo()
                do return end
            end
    
            local function callback(winFlag)
                -- 动画展示
                self:showShootEff(winFlag, x, y)
                -- 刷新界面
                self:updateUI()
                -- 重置球虚影等的临时位置
                self:resetArrAndBallPos()
            end
            acLhdkVoApi:shoot(callback)
            
        end
        shootFun()
	else
		self.touchArr={}
	end
end

-- 射球结果的表现
function acLhdkTab1:showShootEff(winFlag, x, y)
    local ballScaleTarget = 0.5
    -- 射门的烟雾
    G_addOneEff(self.ballSp, getCenterPoint(self.ballSp), 9, "acLhdk_shotSmokeEff_",{startIdx= 0, scale = 1, delay=0.1,isOne = true, isblend=false, anchorCcp=ccp(0.5, 0.5), isRemove=true})

    -- 人需要转动的角度
    local rotationRole = G_getAngleByPos(ccp(x, y), ccp(self.defenseRoleSp:getPositionX(), self.defenseRoleSp:getPositionY()))
    rotationRole = math.abs(rotationRole)
    local moveX = 40
    if rotationRole < 90 then
        moveX = -40
    end

    local function showRole()
        local ro
        if winFlag == true then -- 向相反的方向扑
            ro = -(180 + (180-rotationRole))
            if rotationRole == 90 then
                ro = -150
            end
        else
            ro = 180-rotationRole
        end
        self.defenseRoleSp11:setRotation(ro)

        local ro2
        if winFlag == true then -- 向相反的方向扑
            ro2 = -(180-rotationRole)
            if rotationRole == 90 then
                ro2 = 150
            end
        else
            ro2 = -rotationRole
        end

        local minRo = -120
        local maxRo = -15
        if ro2 < minRo then
            self.defenseRoleSp12:setRotation(minRo)
        elseif ro2 > maxRo then
            self.defenseRoleSp12:setRotation(maxRo)
        else
            self.defenseRoleSp12:setRotation(ro2)
        end

        local function roleMoveEndFunc()
            self.defenseRoleSp:setOpacity(0)  
            if rotationRole < 90 then
                if winFlag == true then
                    self.defenseRoleSp11:setOpacity(255)
                    self.defenseRoleSp12:setOpacity(0)
                else
                    self.defenseRoleSp11:setOpacity(0)
                    self.defenseRoleSp12:setOpacity(255)
                end
            else
                if winFlag == true then
                    self.defenseRoleSp11:setOpacity(0)
                    self.defenseRoleSp12:setOpacity(255)
                else
                    self.defenseRoleSp11:setOpacity(255)
                    self.defenseRoleSp12:setOpacity(0)
                end
            end
        end
        local roleMoveEnd = CCCallFuncN:create(roleMoveEndFunc)
        self.defenseRoleSp:runAction(G_getActionSequence({CCMoveBy:create(0.2, ccp(moveX, 0)), roleMoveEnd}))
    end

    local function showRoleEnd()
        self.defenseRoleSp11:setOpacity(0)
        self.defenseRoleSp12:setOpacity(0)
        self.defenseRoleSp11:setRotation(0)
        self.defenseRoleSp12:setRotation(0)
    end

    local callFunc = CCCallFuncN:create(showRole)
    local callFuncEnd = CCCallFuncN:create(showRoleEnd)

    local waitTime = 0.5
    if winFlag == false then
        waitTime = 0.9
    end

    if rotationRole < 90 then
        self.defenseRoleSp12:runAction(G_getActionSequence({callFunc, CCDelayTime:create(waitTime), callFuncEnd}))
    else
        self.defenseRoleSp11:runAction(G_getActionSequence({callFunc, CCDelayTime:create(waitTime), callFuncEnd}))
    end
    
    -- 球需要移动到的目的位置
    local tagPos
    if winFlag == true then
        tagPos = ccp(self.shootPoint:getPositionX(), self.shootPoint:getPositionY())
    else
        local x, y
        if rotationRole < 90 then
            x, y = G_moveXY2(self.defenseRoleSp12:getPositionX(), self.defenseRoleSp12:getPositionY(), rotationRole, G_getW(self.defenseRoleSp12)-30)
        else
            x, y = G_moveXY2(self.defenseRoleSp11:getPositionX(), self.defenseRoleSp11:getPositionY(), rotationRole, G_getW(self.defenseRoleSp11)-30)
        end
        tagPos = ccp(x, y)
    end

    local function resetBallPos()
        self.ballSp:setOpacity(255)
        self.ballSp:setPosition(ccp(G_SW*0.5, G_SH-755))
        self.ballSp:setScale(1)
        self.ballShadowSp:setOpacity(255)
        self.defenseRoleSp:setPosition(ccp(G_SW*0.5, self.rolePosY))
        self.defenseRoleSp11:setOpacity(0)
        self.defenseRoleSp12:setOpacity(0)
        self.defenseRoleSp2:setRotation(0)
        self.defenseRoleSp2:setOpacity(0)
        self.defenseRoleSp2:setPosition(G_SW/2, self.rolePosY)

        -- 助力次数刷新
        self:updatePowerInfo()
    end
    local ballSetPos = CCCallFuncN:create(resetBallPos)

    local carray=CCArray:create()
    carray:addObject(CCMoveTo:create(0.5, tagPos))
    carray:addObject(CCScaleTo:create(0.5, ballScaleTarget))
    local spawn=CCSpawn:create(carray)
    
    if winFlag == true then
        local function ballMoveEndFunc()
            self.ballSp:setOpacity(0)
            G_addOneEff(self.ballSp, getCenterPoint(self.ballSp), 4, "acLhdk_starEff_",{startIdx= 0, scale = 1, delay=0.1,isOne = true, isblend=false, anchorCcp=ccp(0.5, 0.5)})
        end
        local ballMoveEnd = CCCallFuncN:create(ballMoveEndFunc)
        local function showRoleMoveFunc()
            self.defenseRoleSp:setOpacity(255)
            self.defenseRoleSp:runAction(G_getActionSequence({CCMoveTo:create(0.5, ccp(G_SW/2, self.rolePosY)), CCDelayTime:create(0.2)}))
        end
        local showRoleMove = CCCallFuncN:create(showRoleMoveFunc)
        self.ballSp:runAction(G_getActionSequence({spawn, ballMoveEnd, showRoleMove, CCDelayTime:create(0.5), ballSetPos}))
    else
        local function receiveBallFunc()
            -- 接球的烟雾
            local function hideBallFunc()
                -- self.ballSp:setOpacity(0)
            end
            G_addOneEff(self.ballSp, getCenterPoint(self.ballSp), 4, "acLhdk_smokeEff_",{startIdx= 0, scale = 1, delay=0.1,isOne = true, isblend=false, anchorCcp=ccp(0.5, 0.5), childNum=-1, scale=1/ballScaleTarget,callBack=hideBallFunc})
        end
        local ballMoveEnd = CCCallFuncN:create(receiveBallFunc)

        -- 切换守门员角色2（抱球那个）
        local function changeRole2()
            self.defenseRoleSp2:setOpacity(255)
            self.defenseRoleSp:setOpacity(0)
            self.ballSp:setOpacity(0)

            self.defenseRoleSp2:setPositionX(self.defenseRoleSp2:getPositionX()-moveX)
        end
        local showRole2 = CCCallFuncN:create(changeRole2)
        -- 切换守门员角色1（初始状态那个）
        local function changeRole1()
            self.defenseRoleSp:setOpacity(255)
            self.defenseRoleSp2:setOpacity(0)
        end
        local showRole1 = CCCallFuncN:create(changeRole1)

        -- 抱球小人的动作
        self.defenseRoleSp2:runAction(G_getActionSequence({CCDelayTime:create(1), showRole2, CCMoveTo:create(0.3, ccp(G_SW/2, self.rolePosY)), CCDelayTime:create(0.3), showRole1}))
        -- 球的动画
        self.ballSp:runAction(G_getActionSequence({spawn, ballMoveEnd, CCDelayTime:create(0.5), CCDelayTime:create(0.6), ballSetPos}))
    end

    if winFlag == true then    
        self:showGoalEff()
    end
end
function acLhdkTab1:showGoalEff()
    if self.goalContainer and tolua.cast(self.goalContainer, "LuaCCScale9Sprite") then
        self.goalContainer:removeFromParentAndCleanup(true)
        self.goalContainer = nil
    end
    local goalContainer = G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,1), childNum=2} )
    goalContainer:setOpacity(0)
    self.goalContainer = goalContainer

    G_addOneEff(goalContainer, ccp(G_SW/2, G_SH), 50, "acLhdk_goalEff_",{startIdx= 0, scale = 1, delay=0.1,isOne = true, isblend=false, anchorCcp=ccp(0.5, 1)})

    local charY = G_SH-325
    local charPosTb= {
        ccp(205, charY),
        ccp(293, charY),
        ccp(375, charY),
        ccp(467, charY)
    }

    local effSpeed = 1/30
    -- G
    local spG = CCSprite:createWithSpriteFrameName("ac_lhdk_char1.png")
    spG:setPosition(charPosTb[1])
    spG:setAnchorPoint(ccp(0.5,0.5))
    spG:setOpacity(0)
    goalContainer:addChild(spG,1)

    local arrG = CCArray:create()
    arrG:addObject(CCDelayTime:create(7*effSpeed))
    arrG:addObject(CCFadeIn:create(3*effSpeed))
    arrG:addObject(CCDelayTime:create(20*effSpeed))
    arrG:addObject(CCFadeOut:create(5*effSpeed))
    local seqG = CCSequence:create(arrG)
    spG:runAction(seqG)

    -- O
    local spO = CCSprite:createWithSpriteFrameName("ac_lhdk_char2.png")
    spO:setPosition(charPosTb[2])
    spO:setAnchorPoint(ccp(0.5,0.5))
    spO:setOpacity(0)
    goalContainer:addChild(spO,1)

    local arrO = CCArray:create()
    arrO:addObject(CCDelayTime:create(9*effSpeed))
    arrO:addObject(CCFadeIn:create(3*effSpeed))
    arrO:addObject(CCDelayTime:create(18*effSpeed))
    arrO:addObject(CCFadeOut:create(5*effSpeed))
    local seqO = CCSequence:create(arrO)
    spO:runAction(seqO)

    -- A
    local spA = CCSprite:createWithSpriteFrameName("ac_lhdk_char3.png")
    spA:setPosition(charPosTb[3])
    spA:setAnchorPoint(ccp(0.5,0.5))
    spA:setOpacity(0)
    goalContainer:addChild(spA,1)

    local arrA = CCArray:create()
    arrA:addObject(CCDelayTime:create(11*effSpeed))
    arrA:addObject(CCFadeIn:create(3*effSpeed))
    arrA:addObject(CCDelayTime:create(16*effSpeed))
    arrA:addObject(CCFadeOut:create(5*effSpeed))
    local seqA = CCSequence:create(arrA)
    spA:runAction(seqA)

    -- L
    local spL = CCSprite:createWithSpriteFrameName("ac_lhdk_char4.png")
    spL:setPosition(charPosTb[4])
    spL:setAnchorPoint(ccp(0.5,0.5))
    spL:setOpacity(0)
    goalContainer:addChild(spL,1)

    local arrL = CCArray:create()
    arrL:addObject(CCDelayTime:create(11*effSpeed))
    arrL:addObject(CCFadeIn:create(3*effSpeed))
    arrL:addObject(CCDelayTime:create(16*effSpeed))
    arrL:addObject(CCFadeOut:create(5*effSpeed))
    local seqL = CCSequence:create(arrL)
    spL:runAction(seqL)
end

function acLhdkTab1:updatePowerInfo()
    if self.powerBg and tolua.cast(self.powerBg, "LuaCCSprite") then
        self.powerBg:removeFromParentAndCleanup(true)
        self.powerBg = nil
    end
    local powerBg = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-655), "ac_lhdk_powerBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    self.powerBg = powerBg

    local vo = acLhdkVoApi:getAcVo()

    -- 力度值
    local per = acLhdkVoApi:getAcCfg("goalRate")*100 -- 初始值
    local helpAddRate = acLhdkVoApi:getAcCfg("helpAddRate")
    local powerNum = vo.powerNum or 0
    local addRate = 0 -- 助力增加的概率
    if powerNum > 0 then
        for i = 1, #helpAddRate, 1 do
            if i <= powerNum then
                addRate = addRate + helpAddRate[i]*100
            end
        end
    end
    per = per + addRate
    local powerLb = G_addWrapLb(powerBg, ccp(15, 17), getlocal("ac_lhdk_lbPower", {per}), G_getLS(18,16), 130, {anchorCcp=ccp(0, 0), childNum=1, lbType="left"})

    -- 进度条
    local barW = 220
    AddProgramTimer(powerBg,ccp(powerLb:getPositionX()+barW/2, 8),11,12,nil,"ac_lhdk_powerBarBg.png","ac_lhdk_powerBar.png",13,1,1)
    local timerSpriteLv = powerBg:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    -- 助力点
    local helpNums = acLhdkVoApi:getAcCfg("helpNums")
    for i = 1, helpNums, 1 do
        local picX = 145 + (i-1)*30
        local picStr = "ac_lhdk_helpRole1.png"
        if i <= powerNum then
            picStr = "ac_lhdk_helpRole2.png"
        end
        G_addSp(powerBg, ccp(picX, 27), picStr, {anchorCcp=ccp(0, 0.5), childNum=1})
    end

    -- 邀请助力按钮
    local function showHelpHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function shareCallFunc(tag, object)
            base.lastSendTime=base.serverTime
            local channelType=tag or 1
            
            local sender=playerVoApi:getUid()
            local senderName=playerVoApi:getPlayerName()
    
            if allianceVoApi:isHasAlliance() == false and channelType ~= 1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_allianceshare_lab5"),28)
                do return end
            end

            local cdTime = vo.requireCD -- 请求间隔时间
            local lastRequirT = acLhdkVoApi:getLastRequireTime() -- 上次请求时间
            local lastTotalNum = acLhdkVoApi:getLastTotalShotNum() -- 上次踢球的总次数
            local curTotalNum = acLhdkVoApi:getSelfTotalShotNum() -- 已经踢球的总次数
            if (lastTotalNum == nil or lastTotalNum == curTotalNum) and lastRequirT and base.serverTime < (lastRequirT + cdTime) then
                G_showTipsDialog(getlocal("ac_lhdk_tipsInCD", {GetTimeStrForFleetSlot(lastRequirT + cdTime - base.serverTime)}))
                do return end
            end

            local chatContent = getlocal("ac_lhdk_lbRequireHelpMsg")
    
            local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
            params["lhdkShareData"] = {uid = sender, requireTime = base.serverTime, curTotalNum=curTotalNum}
            local aid=playerVoApi:getPlayerAid()
            if channelType==1 then
                chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            elseif aid then
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
            acLhdkVoApi:setLastRequireTime()
            acLhdkVoApi:setLastTotalShotNum()
        end

        acLhdkVoApi:showRequireHelpSD(self.layerNum+1, getlocal("ac_lhdk_lbRequireHelp"), shareCallFunc, 540, 280, "ac_lhdkSD_bkg.png", CCRect(270, 70, 1, 1), "ac_lhdkSD_closeBtn.png", 255)

    end
    G_addBtn(powerBg, self.layerNum, ccp(240, G_getH(powerBg)/2), "", "ac_lhdk_btnAdd.png", "ac_lhdk_btnAdd.png", showHelpHandler, {anchorCcp=ccp(0, 0.5), childNum=3, tag=1, touchNum=4})
end

function acLhdkTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        self:refreshItemNode()
        self:refreshScore()
    end
end

function acLhdkTab1:dispose()
    G_rp("public/acLhdk/acLhdkEff")
    G_rj("public/acLhdk/ac_lhdk_tab1Bkg.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

