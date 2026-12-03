-- 活动 火炮行军 第1页 
acHpxjDialogTab1={}

function acHpxjDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.mapSpeed = 2
    nc.gridWidth = 170
    nc.zeroPosX = 180
    nc.attackFlag = {}
    nc.actionData = nil
    nc.moveLength = 0
    nc.curGrid = acHpxjVoApi:getCurGrid()
    nc.initCurGrid = nc.curGrid
    nc.skipActionFlag = 2 -- 2=不跳过 1=跳过

    base.pauseSync = true
	return nc
end

function acHpxjDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acHpxjDialogTab1:initContent()

    local paramTb = {}
    local infoItem = G_addInfoBtn(self.bgLayer, self.layerNum, ccp(0,0), 4, "ac_hpxj_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5, labelCanScroll=true})
    infoItem:setPosition(G_SW-20, G_SH-190)

    local st1, et1 = acHpxjVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_getPy(infoItem)+2), getlocal("activity_timeLabel"), G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb),G_getPy(infoItem)-2), activityVoApi:getActivityTimeStr(st1, et1), G_getLS(22,18), G_getW(activeTimeLb), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", isBold=true})

    local descBgSp = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-260), "acHpxj_descBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})

    G_addWrapLb(descBgSp, ccp(G_getW(descBgSp)/2,G_getH(descBgSp)-45), getlocal("ac_hpxj_desc"), G_getLS(20,16), G_getW(activeTimeLb), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            G_showReward5(self.layerNum+1, CCSizeMake(530, 500), getlocal("ac_hpxj_rwd_desc1"), acHpxjVoApi:getCfg("pool"), getlocal("ac_zbjlds_rewardDisplay"), 4, {showProNum=true, bottomDesc=getlocal("ac_hpxj_rwd_desc2"), bottomDescColor=G_weakWarningColor})
        elseif tag == 12 then
            acHpxjVoApi:showLogSD(self.layerNum+1,self)
        end
    end

    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", btnHandler, {useBtn6=true, touchNum=6, childNum=5, anchorCcp=ccp(0.5,0.5), tag=11})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(40, G_getPy(descBgSp)-10)

    local btnItem2 = GetButtonItem6("adj_icon_record.png",btnHandler)
    btnItem2:setPosition(G_SW-G_getPx(btnItem1), G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)

    local checkSp
    local function clickCheckHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if G_isNull(checkSp) == false then
            self.skipActionFlag = 3 - self.skipActionFlag
            G_changeSprite(checkSp, "newUI_select"..self.skipActionFlag..".png")
        end
    end
    checkSp = G_addTouchSprite(self.bgLayer, ccp(G_SW/2-45,G_is5x(130, 60)+100), "newUI_select"..self.skipActionFlag..".png", {layerNum=self.layerNum, touchNum=6, callFun=clickCheckHandler, anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.8})

    G_addLb(self.bgLayer, ccp(G_getPx(checkSp)+25,G_getPy(checkSp)), getlocal("ac_qmngy_lb_jumpEff"), G_getLS(22,18), {anchorCcp=ccp(0,0.5), childNum=5, isBold=true})

    self:initMap()
    self:initScheduleBar()
    self:initBtn()
    self:initTank()
    self:initPlane(5)
end

function acHpxjDialogTab1:initMap()

    if G_isNull(self.mapNode) == true then
        self.mapNode = CCNode:create()
        self.mapNode:setPosition(0, 0)
        self.bgLayer:addChild(self.mapNode, 1)

        self.mapNum = 3
        for i = 1, self.mapNum, 1 do
            G_addSp_noPlist(self.mapNode, "public/acHpxj/acHpxj_bkg_1_1.png", ccp((i-1)*G_SW,G_SH-90), {noTouch=true,anchorCcp=ccp(0,1), childNum=0, tag=20000+i})
        end
        for i = 1, self.mapNum, 1 do
            G_addSp_noPlist(self.mapNode, "public/acHpxj/acHpxj_bkg_1_2.png", ccp((i-1)*G_SW,G_SH-90), {noTouch=true,anchorCcp=ccp(0,1), childNum=0, tag=10000+i})
        end

        G_addSp(self.mapNode, ccp(0, G_SH-90), "acHpxj_bgAlpha1.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=0})
        G_addSp(self.mapNode, ccp(0, 0), "acHpxj_bgAlpha2.png", {noTouch=true, anchorCcp=ccp(0,0), childNum=0})

        self.redAlphaSp = G_addSp(self.mapNode, ccp(0, G_SH-90), "acHpxj_eff_redGlow.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=0})
        self.redAlphaSp:setScaleY((G_SH-90)/G_getH(self.redAlphaSp))

        local fade1 = CCFadeTo:create(0.7, 100)
        local fade2 = CCFadeTo:create(0.7, 255)
        local seq = CCSequence:createWithTwoActions(fade1, fade2)
        local repeatFade = CCRepeatForever:create(seq)
        self.redAlphaSp:runAction(repeatFade)

        self.redAlphaSp:setVisible(false)
    end
end

function acHpxjDialogTab1:initScheduleBar(flag, p1, p2)
    
    if flag == true then
        if G_isNull(self.barNode) == false then
            self.barNode:removeFromParentAndCleanup(true)
            self.barNode = nil
        end
    end

    local status, cur, max = acHpxjVoApi:getStatusAndSchedule()

    if G_isNull(self.barNode) == true then
        self.barNode = CCNode:create()
        self.barNode:setPosition(G_SW/2, G_SH-320)
        self.bgLayer:addChild(self.barNode, 1)

        local bgSp = G_addSp(self.barNode, ccp(0, 0), "acHpxj_statusBarBg_"..status..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=0})

        local iconSp = G_addSp(bgSp, ccp(18, G_getH(bgSp)/2), "acHpxj_statusIcon_"..status..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        self.shceduleBar = AddProgramTimer(bgSp,ccp(G_getW(bgSp)/2+13,G_getH(bgSp)/2),11,12, getlocal("ac_redbagback_lb3",{cur,max}),"acHpxj_statusBarBg.png","acHpxj_statusBar_"..status..".png",13)
        self.shceduleBar:setPercentage((cur/max)*100)

        local barActionSp = G_addOneEff(self.shceduleBar, ccp(0, G_getH(self.shceduleBar)/2), 10, "acHpxj_eff_bar"..status.."_", {anchorCcp=ccp(0,0.5), delay = 0.1, scale = 1, childNum=10, tag=14, blendInfo={GL_SRC_ALPHA, GL_ONE}})

        local glowSp = G_addSp(self.shceduleBar, ccp(0, G_getH(self.shceduleBar)/2), "acHpxj_eff_barGlow.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11, tag=15})
        G_setBlendFunc(glowSp, GL_SRC_ALPHA, GL_ONE)

        barActionSp:setScaleX(cur/max)
        glowSp:setPositionX((cur/max)*G_getW(self.shceduleBar))

        self.oldStatus = status
        self.curEnergy = cur
    else
        if G_isNull(self.shceduleBar) == false then
            
            if p1 and p2 then
                status, cur = p1, p2
                if cur > max then
                    cur = max
                end
                if cur < 0 then
                    cur = 0
                end
            end
            self.shceduleBar:setPercentage((cur/max)*100)
            local lb = tolua.cast(self.shceduleBar:getChildByTag(12),"CCLabelTTF")
            if lb then
                lb:setString(getlocal("ac_redbagback_lb3",{cur,max}))
            end
            local barActionSp = tolua.cast(self.shceduleBar:getChildByTag(14),"CCSprite")
            if barActionSp then
                barActionSp:setScaleX(cur/max)
            end
            local glowSp = tolua.cast(self.shceduleBar:getChildByTag(15),"CCSprite")
            if glowSp then
                glowSp:setPositionX((cur/max)*G_getW(self.shceduleBar))
            end

            self.oldStatus = status
            self.curEnergy = cur
        end
    end

    if G_isNull(self.redAlphaSp) == false then
        if status == 2 then
            self.redAlphaSp:setVisible(true)
        else
            self.redAlphaSp:setVisible(false)
        end
    end
end

function acHpxjDialogTab1:initBtn()
    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end
    
    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.btnLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.btnLayer, 1)

    local btnPosY = G_is5x(130, 60)

    -- 抽奖道具
    local costItem = FormatItem(acHpxjVoApi:getCfg("drawProp"), nil, true)[1]

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function rCallBack(data)
            if self and self.parent and self.parent:checkCanRefresh() == true then
                if self.skipActionFlag == 1 then
                    if data.reward then
                        FormatItem2(data.reward, true, true)
                    end
                    self:refreshContent()
                else
                    -- local newStatus = acHpxjVoApi:getStatusAndSchedule()
                    -- if self.oldStatus == 2 then
                    --     self:initScheduleBar(newStatus == 1)
                    -- end
                    if data.forClient then
                        self:actionHandler(data.forClient)
                    end
                end
            end
        end
        local num = acHpxjVoApi:getCfg("drawTime")[tag - 10]
        local status, cur, max = acHpxjVoApi:getStatusAndSchedule()
        if status == 1 and acHpxjVoApi:getPropNum(costItem.key) < (num * costItem.num) then
            G_showTipsDialog(getlocal("crazytank_material_notenough",{costItem.name}))
            do return end
        elseif status == 2 and cur < num then
            G_showTipsDialog(getlocal("ac_hpxj_lotteryTip1"))
            do return end
        end
        acHpxjVoApi:requestLottery(rCallBack,num)
    end

    local function buyPropHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function buyCallBack()
            G_showTipsDialog(getlocal("ac_hhjj_lb14"))
            self:initBtn()
        end
        acHpxjVoApi:showBuyPropSD(self.layerNum+1, buyCallBack)
    end

    local status = acHpxjVoApi:getStatusAndSchedule()
    local btnPic1, btnPic2 = "newUI_btn5.png", "newUI_btn4.png"
    local btnStr = "ac_hpxj_lotteryBtn1"
    if status == 2 then
        btnPic1, btnPic2 = "acHpxj_btn1.png", "acHpxj_btn2.png"
        btnStr = "ac_hpxj_lotteryBtn2"
    end

    -- 转1次
    local btnItem1, btnMenu, btnLb1 = G_addBtn(self.btnLayer, self.layerNum, ccp(0, 0), getlocal(btnStr,{acHpxjVoApi:getCfg("drawTime")[1]}), btnPic1, btnPic1, btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    btnItem1:setPosition(G_SW/2-130, btnPosY)

    if status == 2 then
        G_addLb(self.btnLayer, ccp(G_getPx(btnItem1), G_getPy(btnItem1)+G_getH(btnItem1)/2+18), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, isBold=true, fColor=G_ColorEquipGreen})
    else
        if costItem then

            local hasNum = acHpxjVoApi:getPropNum(costItem.key)
            local needNum = costItem.num * acHpxjVoApi:getCfg("drawTime")[1]

            local iconSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(btnItem1)-65,G_getPy(btnItem1)+G_getH(btnItem1)/2+18), 40, costItem, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

            local numLb = G_addLb(self.btnLayer, ccp(G_getPx(iconSp)+45, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

            if hasNum >= needNum then
                numLb:setColor(G_ColorEquipGreen)
            else
                numLb:setColor(G_ColorRedFlower)
            end

            G_addSp(self.btnLayer, ccp(G_getPx(numLb)+G_getW(numLb)+5, G_getPy(numLb)), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=buyPropHandler, anchorCcp=ccp(0,0.5), childNum=1})
        end
    end

    -- 转10次
    local btnItem2, btnLb2 = GetButtonItem6(btnPic2,btnHandler,getlocal(btnStr,{acHpxjVoApi:getCfg("drawTime")[2]}),G_getLS(20,16),37)
    btnItem2:setPosition(G_SW/2+130, G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)

    if status == 2 then
        G_addLb(self.btnLayer, ccp(G_getPx(btnItem2), G_getPy(btnItem2)+G_getH(btnItem2)/2+18), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, isBold=true, fColor=G_ColorEquipGreen})
    else
        if costItem then

            local hasNum = acHpxjVoApi:getPropNum(costItem.key)
            local needNum = costItem.num * acHpxjVoApi:getCfg("drawTime")[2]

            local iconSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(btnItem2)-65,G_getPy(btnItem2)+G_getH(btnItem2)/2+18), 40, costItem, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

            local numLb = G_addLb(self.btnLayer, ccp(G_getPx(iconSp)+45, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

            if hasNum >= needNum then
                numLb:setColor(G_ColorEquipGreen)
            else
                numLb:setColor(G_ColorRedFlower)
            end

            G_addSp(self.btnLayer, ccp(G_getPx(numLb)+G_getW(numLb)+5, G_getPy(numLb)), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=buyPropHandler, anchorCcp=ccp(0,0.5), childNum=1})
        end
    end
end

function acHpxjDialogTab1:initTank()
    
    if G_isNull(self.tankSp) == false then
        self.tankSp:removeFromParentAndCleanup(true)
        self.tankSp = nil
    end
    
    -- self.actionLayer = CCLayer:create()
    -- self.actionLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    -- self.actionLayer:setPosition(0, 0)
    -- self.bgLayer:addChild(self.actionLayer, 1)

    self.tankSp = G_addSp(self.bgLayer, ccp(self.zeroPosX, G_SH-90-600), "acHpxj_eff_tank.png", {noTouch=true, anchorCcp=ccp(1,30/184), childNum=2})

    local fireSp = G_addSp(self.tankSp, getCenterPoint(self.tankSp), "acHpxj_eff_fire1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, tag=11})

    local dandaoSp = G_addSp(self.tankSp, ccp(98, 110), "acHpxj_eff_dandao1.png", {noTouch=true, anchorCcp=ccp(44/200,51/300), childNum=1, tag=12, opacity=0})

    local smokeSp1 = G_addOneEff(self.tankSp, ccp(59, 10), 10, "acHpxj_eff_tankSmoke", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=1, tag=13, isblend=false})
    smokeSp1:setVisible(false)
    
    local smokeSp2 = G_addOneEff(self.tankSp, ccp(59, 60), 10, "acHpxj_eff_tankSmoke", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=-1, tag=14, isblend=false})
    smokeSp2:setVisible(false)

    local lineSp = G_addOneEff(self.tankSp, ccp(G_getW(self.tankSp)+100, G_getH(self.tankSp)/3), 10, "acHpxj_eff_tankLine", {anchorCcp=ccp(0.5,0.5), delay = 0.1, scale=2, childNum=-1, tag=15, isblend=false})
    lineSp:setVisible(false)
end

function acHpxjDialogTab1:initPlane(num, flag)

    if G_isNull(self.planeNode) == false and flag == true then
        self.planeNode:removeFromParentAndCleanup(true)
        self.planeNode = nil
    end
    
    if G_isNull(self.planeNode) == true then
        self.planeNode = CCNode:create()
        self.planeNode:setPosition(self.zeroPosX, G_SH-90-360)
        self.bgLayer:addChild(self.planeNode, 1)
    end

    local startGrid = self.lastPlaneGrid or self.curGrid
    for i = 1, num, 1 do
        local grid = startGrid + i
        local sp = tolua.cast(self.planeNode:getChildByTag(100000+grid), "CCSprite")
        if sp == nil then
            local planeType = acHpxjVoApi:getGridPlaneType(grid)
            local posX = self.gridWidth + 62 + (grid - self.initCurGrid - 1) * self.gridWidth -- 需要空一个格子，坦克头顶的飞机肯定是被击毁了
            local planeSp = G_addSp(self.planeNode, ccp(posX, 20 + (2-planeType)*40), "acHpxj_plane_"..planeType..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, tag=100000+grid})

            -- print("初始化飞机 == ",grid,planeType)

            -- G_addLb(planeSp, ccp(G_getW(planeSp)/2,-10), grid, 24, {anchorCcp=ccp(0.5,1), childNum=5, isBold=true, fColor=G_ColorRedFlower})

            G_addOneEff(planeSp, ccp(115, planeType==1 and 25 or 31), 10, "acHpxj_eff_plane", {anchorCcp=ccp(0.4,0.5), delay = 0.1, childNum=-1, blendInfo={GL_SRC_ALPHA, GL_ONE}})

            self.lastPlaneGrid = grid
        end
    end
end

function acHpxjDialogTab1:tankFire(noDandao, cb)
    
    if G_isNull(self.tankSp) == true then
        do return end
    end

    local fireSp = tolua.cast(self.tankSp:getChildByTag(11), "CCSprite")
    if fireSp then
        local time = noDandao == true and 0.05 or 0.05
        local action = G_getImageSequenceAnimate("acHpxj_eff_fire",1,10,time,false)
        if noDandao == true then
            local acFunc1 = CCCallFunc:create(function()
                if cb then
                    cb()
                end
            end)
            local req = G_getActionSequence({acFunc1,action})
            fireSp:runAction(req)
            do return end
        else
            fireSp:runAction(action)
        end
    end

    local dandaoSp = tolua.cast(self.tankSp:getChildByTag(12), "CCSprite")
    if dandaoSp then
        local delay1 = CCDelayTime:create(0.2)
        local fade1 = CCFadeTo:create(0.01, 255)
        local action = G_getImageSequenceAnimate("acHpxj_eff_dandao",1,8,0.1,false)
        local acFunc1 = CCCallFunc:create(function()
            if cb then
                cb()
            end
        end)
        local acFunc2 = CCCallFunc:create(function()
            dandaoSp:setOpacity(0)
        end)
        local req = G_getActionSequence({delay1,fade1,acFunc1,action,acFunc2})
        dandaoSp:runAction(req)
    end
end

function acHpxjDialogTab1:moveAction(flag)
    
    if G_isNull(self.tankSp) == true then
        do return end
    end

    local smokeSp1 = tolua.cast(self.tankSp:getChildByTag(13), "CCSprite")
    if smokeSp1 then
        smokeSp1:setVisible(flag)
    end

    local smokeSp2 = tolua.cast(self.tankSp:getChildByTag(14), "CCSprite")
    if smokeSp2 then
        smokeSp2:setVisible(flag)
    end

    local lineSp = tolua.cast(self.tankSp:getChildByTag(15), "CCSprite")
    if lineSp then
        lineSp:setVisible(flag)
    end

end

function acHpxjDialogTab1:actionHandler(data)
    self.actionData = data
    local gridNum = #self.actionData
    -- print("gridNum === ",gridNum)
    if gridNum > 0 then
        self:initPlane(gridNum)
        self:startAction(gridNum)
    end
end

function acHpxjDialogTab1:startAction(gridNum)
    self.parent:startForbidTouch()
    self:moveAction(true)
    self.moveGridNum = gridNum
end

function acHpxjDialogTab1:stopAction()
    self:moveAction(false)
    self.moveGridNum = nil
    local function fireCb()
        self:initScheduleBar(true)
        self:initBtn()
    end
    self:checkFire(fireCb)
    self.moveLength = 0
    self.curGrid = acHpxjVoApi:getCurGrid()
    self.parent:cancelForbidTouch()
end

function acHpxjDialogTab1:refreshContent()
    self.parent:startForbidTouch()
    self.moveGridNum = nil
    self.moveLength = 0
    self.attackFlag = {}
    self.actionData = nil
    self.lastPlaneGrid = nil
    self.curGrid = acHpxjVoApi:getCurGrid()
    self.initCurGrid = self.curGrid
    self:initScheduleBar(true)
    self:initPlane(5, true)
    self:initBtn()
    self.parent:cancelForbidTouch()
end

function acHpxjDialogTab1:refreshPos()

    if self.mapPosFlag == true then
        do return end
    end

    if G_isNull(self.mapNode) == true then
        do return end
    end

    if self.moveGridNum == nil then
        do return end
    end

    if self:getMoveGrid() >= self.moveGridNum then
        self:stopAction()
        do return end
    end

    -- 检查是否开火
    self:checkFire()

    self.mapPosFlag = true

    for i=1, self.mapNum, 1 do
        local skySp = tolua.cast(self.mapNode:getChildByTag(20000 + i), "CCSprite")
        if skySp then
            -- 天空往左移动，如果x小于0，则移动到最右方
            if G_getPx(skySp) < -G_SW then
                local lastIdx = (i - 1) < 1 and self.mapNum or i - 1
                local lastSkySp = tolua.cast(self.mapNode:getChildByTag(20000 + lastIdx), "CCSprite")
                if lastSkySp then
                    skySp:setPositionX(G_getPx(lastSkySp) + G_getW(lastSkySp))
                end
            end
            skySp:setPositionX(G_getPx(skySp)-self.mapSpeed/4)
        end
        local mapSp = tolua.cast(self.mapNode:getChildByTag(10000 + i), "CCSprite")
        if mapSp then
            -- 地图往左移动，如果x小于0，则移动到最右方
            if G_getPx(mapSp) < -G_SW then
                local lastIdx = (i - 1) < 1 and self.mapNum or i - 1
                local lastMapSp = tolua.cast(self.mapNode:getChildByTag(10000 + lastIdx), "CCSprite")
                if lastMapSp then
                    mapSp:setPositionX(G_getPx(lastMapSp) + G_getW(lastMapSp))
                end
            end
            mapSp:setPositionX(G_getPx(mapSp)-self.mapSpeed/2)
        end
    end

    if G_isNull(self.planeNode) == false then
        self.planeNode:setPositionX(G_getPx(self.planeNode)-self.mapSpeed)
    end

    self.moveLength = self.moveLength + self.mapSpeed

    self.mapPosFlag = false
end

-- 此次动画中，目前走了几个格子
function acHpxjDialogTab1:getMoveGrid()
    return math.floor(self.moveLength/self.gridWidth)
end

-- 当前实时移动到哪个格子
function acHpxjDialogTab1:getRealGrid()
    return self.curGrid + self:getMoveGrid()
end

function acHpxjDialogTab1:checkFire(cb)

    local realGrid = self:getRealGrid()

    if self.attackFlag[realGrid] == 1 then
        do return end
    end

    local moveGrid = self:getMoveGrid()

    -- print("checkFire",realGrid,moveGrid)

    if self.actionData and self.actionData[moveGrid] then

        local function fireCb(planeType, planeData)
            local function hitCb()
                if planeType == 2 then
                    self.curEnergy = self.curEnergy + planeData[2]
                    self:initScheduleBar(false, 1, self.curEnergy)
                elseif planeType == 1 then
                    if planeData[2] and next(planeData[2]) ~= nil then
                        FormatItem2(planeData[2], true, true)
                    end
                    if self.oldStatus == 2 then -- 过载模式一点一点减
                        self.curEnergy = self.curEnergy - 1
                        self:initScheduleBar(false, 2, self.curEnergy)
                    end
                    if cb then
                        cb()
                    end
                end
            end
            self:hitPlane(realGrid, hitCb)
        end

        -- G_dayin(self.actionData[moveGrid])
        local planeType = acHpxjVoApi:getGridPlaneType(realGrid)
        local planeData = self.actionData[moveGrid]
        if planeType == planeData[1] then -- 前后端飞机类型一致
            if planeType == 2 and self.moveGridNum ~= nil and planeData[2] and planeData[2] > 0 then -- 运输机，并且是移动中，可以攻击
                self.attackFlag[realGrid] = 1
                local function cb()
                    fireCb(planeType, planeData)
                end
                self:tankFire(true, cb)
            elseif planeType == 1 and planeData[2] and next(planeData[2]) ~= nil then -- 战斗机，并且是静止中，可以攻击
                self.attackFlag[realGrid] = 1
                local function cb()
                    fireCb(planeType, planeData)
                end
                self:tankFire(true, cb)
            end
        end
    end
end

function acHpxjDialogTab1:hitPlane(grid, cb)
    if G_isNull(self.planeNode) == true then
        do return end
    end
    -- print("hitPlane == ",grid)
    local planeSp = tolua.cast(self.planeNode:getChildByTag(100000+grid), "CCSprite")
    if planeSp then

        local planeType = acHpxjVoApi:getGridPlaneType(grid)
        local delayTime1 = planeType == 1 and 0.2 or 0.2

        G_addOneEff(planeSp, ccp(G_getW(planeSp)/2, G_getH(planeSp)/2), 10, "acHpxj_eff_hit", {anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=10, isOne=true, delayTime1=delayTime1, isblend=false, fadeInTime=0.01})

        local delay1 = CCDelayTime:create(delayTime1)
        local fade1 = CCFadeTo:create(0.3, 0)
        local acFunc1 = CCCallFunc:create(function()
            if G_isNull(planeSp) == false then
                planeSp:setVisible(false)
            end
            if cb then
                cb()
            end
        end)
        local delay2 = CCDelayTime:create(0.5)
        local acFunc2 = CCCallFunc:create(function()
            planeSp:removeFromParentAndCleanup(true)
        end)
        local seq = G_getActionSequence({delay1, fade1, acFunc1, delay2, acFunc2})
        planeSp:runAction(seq)
    end
end

function acHpxjDialogTab1:fastTick()
    -- 移动
    self:refreshPos()
end

function acHpxjDialogTab1:dispose()

    base.pauseSync = false

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acHpxj/acHpxj_bkg_1_1.png")
    G_rj("public/acHpxj/acHpxj_bkg_1_2.png")
end