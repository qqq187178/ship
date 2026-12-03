-- 远海侦查 活动主界面
acYhzcDialog=commonDialog:new()

function acYhzcDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acYhzc/acYhzcImages")
    G_ap("public/infoStation")

    return nc
end

function acYhzcDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    if self.closeBtnItem then
        self.closeBtnItem:setOpacity(0)
    end

    self.touchArr={}
    self.bkgH = 1136+708
    self.planeOldY = self.bkgH - 180
    local function refreshFunc()
        self:initContent()
    end
    acYhzcVoApi:requestInitData(refreshFunc)
end

function acYhzcDialog:addMoveEff(parent, scale, oldPos, justMove)
    -- 尾气
    if justMove == true then
    else
        G_addOneEff(parent, ccp(G_getW(parent)/2, G_getH(parent) - 30), 9, "ac_yhzc_smokeEff_",{delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},startIdx=0,anchorCcp=ccp(0.5, 0),scale=1/0.6*scale})
    end

    -- 浮动动画
    local posx,posy_old = oldPos.x, oldPos.y
    local tagPosY = posy_old + 3
    local delay=CCDelayTime:create(math.random()*4+4)
    local moveto = CCMoveTo:create(1.0,ccp(posx,tagPosY))
    local moveback = CCMoveTo:create(1.0,ccp(posx,posy_old))
    local moveArr = CCArray:create()
    moveArr:addObject(delay)
    moveArr:addObject(moveto)
    moveArr:addObject(moveback)
    local moveSeq = CCSequence:create(moveArr)
    parent:runAction(CCRepeatForever:create(moveSeq))
end

function acYhzcDialog:initContent()
    self.touchScene = CCLayer:create()
    self.touchScene:setAnchorPoint(ccp(0,0))
    self.touchScene:setContentSize(CCSizeMake(G_SW,G_SH))
    self.touchScene:setPosition(0, 0)
    self.bgLayer:addChild(self.touchScene, 1)

    self.titleLabel:setVisible(false)
    self.boxList = acYhzcVoApi:getAcCfg("rewardList") -- 箱子配置
    self.maxPoint = self.boxList[#self.boxList].Points
    self.barBeginY = G_SH-100
    self.contentOldY = G_SH
    -- 退出按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-44, G_SH-44), "", "ac_yhzc_btnExit.png", "ac_yhzc_btnExit.png", closeFunc, {anchorCcp=ccp(0.5,0.5), touchNum=5, childNum=3})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-44, G_SH-128), 3, "ac_yhzc_info",{touchNum=5, childNum=3})
    -- 边上的进度条
    self.barW = 555
    local proY = self.barBeginY-self.barW/2
    local proX = 32

    local curPoint = acYhzcVoApi:getCurScore()
    local per = math.min(1, curPoint/self.maxPoint)
    AddProgramTimer(self.bgLayer,ccp(proX,proY),11,22,"","ac_yhzc_proBg.png","ac_yhzc_pro.png",33,nil,nil,nil,nil,3)
    local proBg = tolua.cast(self.bgLayer:getChildByTag(33),"CCSprite")
    self.pro = tolua.cast(self.bgLayer:getChildByTag(11),"CCProgressTimer")
    self.pro:setPercentage(per*100)
    proBg:setRotation(90)
    self.pro:setRotation(90)
    local proScale = self.barW/G_getW(proBg)
    proBg:setScaleX(proScale)
    self.pro:setScaleX(proScale)

    local tvY = 10
    local tvBgH = G_SH-740
    local tvH = tvBgH - 30
    self.tvBgH = tvBgH

    local numBgY = self.barBeginY-self.barW*per
    self.scoreNumBg = G_addSp(self.bgLayer, ccp(81, numBgY), "ac_yhzc_scoreBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
    self.scoreNumLb = G_addLb(self.scoreNumBg, getCenterPoint(self.scoreNumBg), curPoint, 20, {anchorCcp=ccp(0.5,0.5), childNum=2})
    self.planeSp = G_addSp(self.scoreNumBg, ccp(G_getW(self.scoreNumBg)/2-49, G_getH(self.scoreNumBg)/2), "ac_yhzc_planeIcon.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.3})
    self:addMoveEff(self.planeSp, 0.6, ccp(self.planeSp:getPositionX(), self.planeSp:getPositionY()))
    -- 渐变条
    G_addSp(self.bgLayer, ccp(0, tvBgH), "ac_yhzc_bg1.png", {anchorCcp=ccp(0, 0), childNum=2})

    -- 活动时间
    local timeBg = G_addSp(self.bgLayer, ccp(0, tvBgH+3), "ac_yhzc_timeBg.png", {anchorCcp=ccp(0, 0), childNum=3})
    local timeStr = acYhzcVoApi:getTimeStr()
    G_addLb(timeBg, ccp(11, G_getH(timeBg)/2), timeStr, G_getLS(20,18), {anchorCcp=ccp(0,0.5), fColor=ccc3(227, 139, 105)})

    -- 底下的任务展示区域
    local taskTvBg = G_addScale9Sp(self.bgLayer, ccp(0,0), "infoStation_bkg6.png", CCRect(320, 25, 1, 1), CCSizeMake(G_SW, tvBgH), {anchorCcp=ccp(0,0), childNum=2, touchNum=4, layerNum=self.layerNum})   
    self.allTaskList = acYhzcVoApi:getAllTaskInfo() -- 任务数据
    self.cellH = 125
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(taskTvBg, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, self.cellH, #self.allTaskList, {childNum = 3, touchNum=7})

    -- 没有任务数据的提示
    self.noDataLb = G_addLb(taskTvBg, getCenterPoint(taskTvBg), getlocal("ac_yhzc_lbNoTask"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=4})
    if #self.allTaskList > 0 then
        self.noDataLb:setVisible(false)
    else
        self.noDataLb:setVisible(true)
    end

    -- 上部分的触摸区域
    self.clayer = CCLayer:create()
    self.clayer:setVisible(true)
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,false)
    self.clayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.clayer:setPosition(0,0)
    self.touchScene:addChild(self.clayer)

    -- 用来做动画的一个燃油图标
    for i = 1, 3, 1 do
        self["oilSp"..i] = G_addSp(self.bgLayer, ccp(999, 0), "commonPropIcon_yhzc_p1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, scale=0.7})
    end

    self:addMapContent(nil, nil, true)
end

-- stayPos 停在原来的位置  needMove 领任务奖励的时候  toInitPos 初始化界面的时候
function acYhzcDialog:addMapContent(stayPos, needMove, toInitPos)
    if self.contentBg and tolua.cast(self.contentBg, "LuaCCScale9Sprite") then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    local contentBg = G_addScale9Sp(self.touchScene, ccp(G_SW*0.5, G_SH), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(G_SW, self.bkgH), {anchorCcp=ccp(0.5, 1), childNum=0, opacity=180})
    self.contentBg = contentBg

    local seaBkg1 = G_addSp_noPlist(contentBg, "public/acPlaneGame/acPlaneGameFightBKg1.jpg", ccp(G_getW(contentBg)*0.5, G_getH(contentBg)), {anchorCcp=ccp(0.5, 1), childNum=0})
    local seaBkg2 = G_addSp_noPlist(contentBg, "public/acYhzc/ac_yhzc_mainBkgBot.jpg", ccp(G_getW(contentBg)*0.5, seaBkg1:getPositionY()-G_getH(seaBkg1)), {anchorCcp=ccp(0.5,1), childNum=0})

    -- 当前的积分值
    local scoreV = acYhzcVoApi:getCurScore()
    local bkgH = G_getH(contentBg)
    local bkgW = G_getW(contentBg)
    local boxNum = SizeOfTable(self.boxList)

    -- 第一个可以领取的奖励箱子
    local firstShowBox = acYhzcVoApi:getFirstShowGiftId()

    -- 大飞机
    local planeScale = 0.6
    local planeSpBig = G_addSp(contentBg, ccp(G_getW(contentBg)/2, self.planeOldY), "ac_yhzc_planeIcon.png", {anchorCcp=ccp(0.5, 0), childNum=4, scale=planeScale})
    G_addOneEff(planeSpBig, ccp(G_getW(planeSpBig)/2, G_getH(planeSpBig) - 30), 9, "ac_yhzc_smokeEff_",{delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},startIdx=0,anchorCcp=ccp(0.5, 0),scale=1/0.6})
    -- 奖励箱子
    local boxBeginY = self.bkgH - 200
    local seatAddY = 0
    local contentBgInitY = 0
    for j = 1, boxNum, 1 do
        -- 是不是领过奖励了
        local boxCfg = acYhzcVoApi:getGiftCfg(j)
        local hasGotFlag = acYhzcVoApi:checkHasGetReward(j)
        -- 箱子底座的位置
        local leftN = j%6
        local seatX
        if leftN > 1 and leftN < 4 then
            seatX = 112 + (leftN-1)*165
        elseif leftN == 4 then
            seatX = bkgW-65
        elseif leftN == 5 then
            seatX = bkgW-202
        elseif leftN == 0 then
            seatX = bkgW-380
        elseif leftN == 1 then
            seatX = 102
        end
        local seatY = boxBeginY - seatAddY

        if toInitPos == true then
            if scoreV == boxCfg.Points or (j == boxNum and scoreV > acYhzcVoApi:getAcCfg("sumPoints")) then
                planeSpBig:setPosition(ccp(planeSpBig:getPositionX(), seatY))
                self.planeOldY = seatY
            end
            if j == firstShowBox then
                local initY = math.min(G_SH + contentBgInitY, self.bkgH + self.tvBgH)
                self.contentBg:setPositionY(initY)
                self.contentOldY = initY
            end
        else
            if scoreV == boxCfg.Points or (j == boxNum and scoreV > acYhzcVoApi:getAcCfg("sumPoints")) then
                local needTPlane = math.abs(seatY - self.planeOldY)/300
                local function planeMoveEnd()
                    self.planeOldY = seatY
    
                    self:addMoveEff(planeSpBig, 1, ccp(G_getW(contentBg)/2, planeSpBig:getPositionY()), true)
                end
                planeSpBig:runAction(G_getActionSequence({CCMoveTo:create(needTPlane, ccp(planeSpBig:getPositionX(), seatY)), CCCallFuncN:create(planeMoveEnd)}))    
            end
        end

        -- 背景的移动
        if scoreV == boxCfg.Points or (j == boxNum and scoreV > acYhzcVoApi:getAcCfg("sumPoints")) then
            if stayPos == true then
                self.contentBg:setPositionY(self.contentOldY)
            elseif toInitPos == true then
            -- elseif needMove == true and ((self.bkgH + self.tvBgH - (G_SH + seatAddY)) <= 0) then
            --     self.contentBg:setPositionY(self.bkgH + self.tvBgH)
            --     self.contentOldY = self.bkgH + self.tvBgH
            else
                if self.contentOldY then
                    self.contentBg:setPositionY(self.contentOldY)
                end

                local bgY = math.min(G_SH + seatAddY, self.bkgH + self.tvBgH)
                local needTime = math.abs(bgY-self.contentBg:getPositionY())/300
                local function moveCallFunc()
                    self.contentOldY = bgY
                end
                self.contentBg:runAction(G_getActionSequence({CCMoveTo:create(needTime, ccp(self.contentBg:getPositionX(), bgY)), CCCallFuncN:create(moveCallFunc)}))
            end

        end

        local isBigR = (j%5 == 0 or j == 21)
        isBigR = self.boxList[j].redbox == 1
        local seatPic = "ac_yhzc_boxCommon.png"
        local boxPic = "ac_yhzc_box1.png"
        local boxLightPic = "ac_yhzc_lightB.png"
        if hasGotFlag == true then -- 领过奖励了
            seatPic = "ac_yhzc_boxGot.png"
            if isBigR == true then
                boxPic = "ac_yhzc_box2_open.png"
            else
                boxPic = "ac_yhzc_box1_open.png"
            end
        else
            if isBigR == true then
                seatPic = "ac_yhzc_boxSeat.png"
                boxPic = "ac_yhzc_box2.png"
                boxLightPic = "ac_yhzc_lightY.png"
            end
        end
        local seatSp = G_addSp(contentBg, ccp(seatX, seatY), seatPic, {anchorCcp=ccp(0.5, 0.5), childNum=2})
        self:addMoveEff(seatSp, nil, ccp(seatX, seatY), true)
        -- 箱子图标
        local function boxTouch(a, b, tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function boxGetCall()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:updateUI(true)
                end
            end
            acYhzcVoApi:showGiftBuySD(self.layerNum+1, tag, boxGetCall)
        end
        local boxSp = G_addSp(seatSp, ccp(G_getW(seatSp)/2, 35), boxPic, {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=2, layerNum=self.layerNum, callFun=boxTouch, tag=j})

        -- 箱子表面的光
        local lightSp = G_addSp(boxSp, ccp(G_getW(boxSp)/2, -18), boxLightPic, {anchorCcp=ccp(0.5, 0), childNum=1})
        -- and acYhzcVoApi:checkHasGiftReward(j) == true 
        if firstShowBox == j and acYhzcVoApi:checkHasGetReward(j) == false then
            lightSp:setOpacity(255)
        else
            lightSp:setOpacity(0)
        end

        -- 积分值展示
        local scoreBg = G_addSp(contentBg, ccp(seatX, seatY-25), "ac_yhzc_scoreBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        local scoreb = G_addLb(scoreBg, getCenterPoint(scoreBg), boxCfg.Points, 20, {anchorCcp=ccp(0.5,0.5), childNum=2})

        -- 宝箱路线
        local linePic = "ac_yhzc_line"..(leftN-1).."Bg.png"
        local lineBg = "ac_yhzc_line"..(leftN-1)..".png"
        local lineAnchor = ccp(1, 0)
        if leftN == 0 then
            linePic = "ac_yhzc_line"..(5).."Bg.png"
            lineBg = "ac_yhzc_line"..(5)..".png"
        end
        if leftN > 1 and leftN <= 4 then
        else
            lineAnchor = ccp(0, 0)
        end
        local lineBg = G_addSp(contentBg, ccp(seatX, seatY), lineBg, {anchorCcp=lineAnchor, childNum=0})
        local lineSp = G_addSp(lineBg, getCenterPoint(lineBg), linePic, {anchorCcp=ccp(0.5, 0.5)})
        if j == 1 then
            lineBg:setOpacity(0)
            lineSp:setOpacity(0)
        else
            if boxCfg.Points <= scoreV then -- 已经到达的进度
                lineSp:setOpacity(255)
            else
                lineSp:setOpacity(0)
            end
        end

        if leftN == 2 then
            seatAddY = seatAddY + 40
        elseif leftN == 3 then
            seatAddY = seatAddY + 67
        elseif leftN == 4 then
            seatAddY = seatAddY + 93
        elseif leftN == 5 then
            seatAddY = seatAddY + 40
        elseif leftN == 0 then
            seatAddY = seatAddY + 109
        elseif leftN == 1 then
            seatAddY = seatAddY + 109
        end

        if j <= firstShowBox then
            contentBgInitY = seatAddY
        end
    end
end

function acYhzcDialog:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.cfg
    local info=allInfo.info
    local realIdx=allInfo.realIdx
    
    local maxNum=cfg.value -- 每次完成任务需要的进度
    local curNum=math.min(maxNum, info[1]) -- 总进度
    local finishNum = math.min(info[2], cfg.limittimes) -- 完成次数
    local taskStatus, canGetRTime = acYhzcVoApi:getTaskAwardState(realIdx) -- 0 未完成 1 可领取但是没领取 2 完成了

    if canGetRTime > 0 or taskStatus == 2 then
        curNum = maxNum
    else
        curNum = info[1]%maxNum
    end

    local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, cellH), "newUI_taskBg2.png", CCRect(470,35,1,105), CCSizeMake(G_SW-20,cellH-5), {anchorCcp=ccp(0.5, 1), chilNum=1, touchNum=1, layerNum=self.layerNum, opacity=255} )
    local bkgW=G_getW(backSprite)
    local cellBkgH=G_getH(backSprite)

    local nameLbY = cellBkgH-5
    local taskName=G_getTaskName(cfg.tasktype,{curNum,maxNum})
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(G_getW(backSprite)-200, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    taskNameLb:setPosition(20, nameLbY)
    taskNameLb:setAnchorPoint(ccp(0, 1))
    backSprite:addChild(taskNameLb)

    local award = FormatItem(cfg.reward, nil, true)
    local itemW= 70
    local oilX
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], itemW, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(10 + (j - 1) * 80, 10))
        backSprite:addChild(icon)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 6)
        end
        if award[j].type == "yhzc" and award[j].key == "p1" then
            oilX = icon:getPositionX() + itemW/2
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 1 then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
        if canGetRTime > 1 then
            btnStr = getlocal("ac_redbagback_lb5", {canGetRTime})
        end
    elseif taskStatus == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    elseif taskStatus == 0 and cfg.tasktype == "dl2" then
        btnStr = getlocal("local_war_incomplete")
    end

    local function listBtnCallback(tag, object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 动画测试代码 --
        -- local recordPoint = self.tv:getRecordPoint()
        -- local oilBeginY = recordPoint.y+#self.allTaskList*cellH-idx*cellH-75
        -- local oilFlyBeginPos = ccp(oilX, oilBeginY)
        -- self:updateUI(true, oilFlyBeginPos)
        -- do return end
        -- 动画测试代码 --

        if taskStatus == 0 then
            G_goToDialog(cfg.tasktype, self.layerNum + 1, true)
        elseif taskStatus == 1 then
            local recordPoint = self.tv:getRecordPoint()
            local oilBeginY = recordPoint.y+#self.allTaskList*cellH-idx*cellH-75
            local oilFlyBeginPos = ccp(oilX, oilBeginY)

            local function refreshFunc()
                self:updateUI(false, oilFlyBeginPos, true)
            end
            acYhzcVoApi:getTaskReward(realIdx, refreshFunc)
        end
    
    end
    local btnPosX = G_getW(backSprite) - 20
    local btnPosY = 15
    local btnItem
    local btnPic1,btnPic2 = "newUI_btn5.png", "newUI_btn5.png"
    if taskStatus == 0 then
    else
        btnPic1,btnPic2 = "newUI_btn6.png","newUI_btn6.png"
    end
    local btnItem, btnMenu = G_addBtn(backSprite, self.layerNum, ccp(btnPosX, btnPosY), "", btnPic1,btnPic2, listBtnCallback, {anchorCcp=ccp(1,0), touchNum=5, childNum=1,tag=idx+1})
    local btnLabel = G_addLb(backSprite, ccp(btnPosX-G_getW(btnItem)/2, btnPosY + G_getH(btnItem)/2), btnStr, G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    
    if taskStatus == 2 or (taskStatus == 0 and cfg.type == "dl2") then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end

    local finishStr = getlocal("ac_hdlz_lb1",{finishNum, cfg.limittimes})
    local finishNumLb = G_addWrapLb(backSprite, ccp(bkgW-20,nameLbY), finishStr, G_getLS(20,18), 160,{anchorCcp=ccp(1, 1),lbType="right"})

end

function acYhzcDialog:touchEvent(fn,x,y,touch)
	if fn=="began" then
		if self.touchEnable==false then
			return false
		end
		table.insert(self.touchArr,touch)
		if SizeOfTable(self.touchArr)>1 then
			self.touchArr={}
			return false
		end
        self.beginY = y
		return true
	elseif fn=="moved" then
        local maxY = self.bkgH + self.tvBgH
        local minY = G_SH
        
        local moveInterval = y - self.beginY
        local targetY = self.contentBg:getPositionY() + moveInterval
        if targetY >= maxY or targetY < minY then
            do return end
        end
        self.contentBg:setPositionY(targetY)

	elseif fn=="ended" then
		self.touchArr={}
        self.contentOldY = self.contentBg:getPositionY()
	else
		self.touchArr={}
	end
end

function acYhzcDialog:isTouchInArea(x,y)
	if (y>=self.minTouchy and y<=self.maxTouchy) then
		return true
	end
	return false
end

function acYhzcDialog:tick()
    local vo = acYhzcVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
end

function acYhzcDialog:updateUI(stayPos, oilFlyBeginPos, needMove)
    local acVo = acYhzcVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if self ~= nil and self.tv ~= nil then
            self.allTaskList = acYhzcVoApi:getAllTaskInfo()

            if #self.allTaskList <= 0 then
                self.noDataLb:setVisible(true)
            end

            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end

        -- 地图刷新
        self:addMapContent(stayPos, needMove)

        -- 进度条
        local curPoint = acYhzcVoApi:getCurScore()
        local per = math.min(1, curPoint/self.maxPoint)

        local function refreshBar()
            if self.pro and tolua.cast(self.bgLayer:getChildByTag(11),"CCProgressTimer") then
                self.pro:setPercentage(per*100)
            end
        end
        local numBgY = self.barBeginY-self.barW*per
        -- 刷新积分值以及小飞机的位置
        local function refreshLeftScore()
            self.scoreNumBg:setPositionY(numBgY)
            self.scoreNumLb:setString(curPoint)
            refreshBar()
        end
        -- 燃油图标飞上去的动画
        if oilFlyBeginPos then

            local deTimeTb = {0.1, 0.3, 0.2}
            local delay = 0
            for i = 1, 3, 1 do
                if self["oilSp"..i] and tolua.cast(self["oilSp"..i], "LuaCCSprite") then
                    self["oilSp"..i]:setPosition(ccp(oilFlyBeginPos.x, oilFlyBeginPos.y))
                    local function moveCallFunc() -- 小飞机移动
                        self["oilSp"..i]:setPosition(ccp(999, 0))
                        self["oilSp"..i]:setScale(0.7)
                        self["oilSp"..i]:setRotation(0)
                        self["oilSp"..i]:setOpacity(255)
        
                        -- 左侧小飞机身上的动画
                        if i == 3 then
                            local function oilMoveEnd()
                                self.scoreNumBg:runAction(G_getActionSequence({CCMoveTo:create(0.2, ccp(self.scoreNumBg:getPositionX(), numBgY)), CCCallFuncN:create(refreshBar)}))
                                self.scoreNumLb:setString(curPoint)
                            end
                            G_addOneEff(self.planeSp, getCenterPoint(self.planeSp), 12, "ac_yhzc_oilEff_",{delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},startIdx=5,anchorCcp=ccp(0.5, 0.5),scale=1/0.3, isOne=true, callBack=oilMoveEnd})
                        end
                    end
        
                    local arrOil = CCArray:create()
                    arrOil:addObject(CCMoveTo:create(0.5, ccp(30, numBgY)))
                    arrOil:addObject(CCScaleTo:create(0.5, 0.5))
                    arrOil:addObject(CCRotateTo:create(0.5, 270))
                    local spwanAnim = CCSpawn:create(arrOil)
                    self["oilSp"..i]:runAction(G_getActionSequence({CCDelayTime:create(delay), spwanAnim, CCCallFuncN:create(moveCallFunc)}))
                    delay = delay + deTimeTb[i]
                end
            end
        else
            refreshLeftScore()
        end
    end
end

function acYhzcDialog:dispose()
    G_rj("public/acPlaneGame/acPlaneGameFightBKg1.jpg")
    G_rj("public/acYhzc/ac_yhzc_mainBkgBot.jpg")
    G_rp("public/acYhzc/acYhzcImages")
    G_rp("public/infoStation")
    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

