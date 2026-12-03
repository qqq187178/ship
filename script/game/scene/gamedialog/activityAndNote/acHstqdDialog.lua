-- 回收特遣队 活动主界面
acHstqdDialog=commonDialog:new()

function acHstqdDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acHstqd/acHstqdImages")
    G_ap("public/acHstqd/acHstqdImages2")
    G_ap("public/acHstqd/acHstqdImages3")
    

    nc.cellBgTb = {}

    nc.testFlag = 1

    return nc
end

function acHstqdDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bkgW = 640*4
    self.bgY = G_is5x(0, -150)
    self.bgH = 980
    self.bgNum = 4
    self.totalCellNum = acHstqdVoApi:getTotalCellNum()
    self.contentOldX = 0
    self.maxBgX = 0
    self.minBgX = 0 - self.bkgW + G_SW

    -- 活动时间
    local timeLbY = G_SH-100
    local timeStr = acHstqdVoApi:getTimeStr()
    G_addLb(self.bgLayer, ccp(G_SW/2, timeLbY), timeStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, timeLbY), 4, "ac_hstqd_info",{touchNum=6, childNum=3, paramTb={{}, {acHstqdVoApi:getAcCfg("originMaxstep")}}})

    local btnY = G_SH-300
    local function btnFunc(tag, object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then
            self:showSelectFunc()
        elseif tag == 2 then
            acHstqdVoApi:showRPreviewSD(self.layerNum+1)
        end
    end
    -- 选择节点奖励
    local btnSelect = G_addBtn(self.bgLayer, self.layerNum, ccp(15, btnY), "", "ac_hstqd_boxIcon.png", "ac_hstqd_boxIcon.png", btnFunc, {anchorCcp=ccp(0, 0.5), touchNum=5, childNum=3, tag=1})
    local btnLb1 = G_addWrapLb(btnSelect, ccp(G_getW(btnSelect)/2, 0), getlocal("ac_hstqd_btnBox"), G_getLS(20,18), G_getW(btnSelect)+10,{anchorCcp=ccp(0.5, 1),lbType="center"})

    -- 奖励预览部分（放大镜）
    local btnPre, preMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-10, btnY), "", "ac_hstqd_mirror.png", "ac_hstqd_mirror.png", btnFunc, {anchorCcp=ccp(1, 0.5), touchNum=5, childNum=3, tag=2})
    -- 回收进度
    self.schLb = G_addLb(self.bgLayer, ccp(preMenu:getPositionX()-G_getW(btnPre)-10, btnY), "", G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=3})

    self.touchArr={}
    self.cellTb = {}
    self.bkgH = 1136+708
    local function refreshFunc()
        self.oldPosIndex = acHstqdVoApi:getCurPos() -- 初始位置
        self:initContent()
        self:refreshTopContent()
        self:refreshCostNode()
    end
    acHstqdVoApi:requestInitData(refreshFunc)
end

-- 格子位置
function acHstqdDialog:getNodePos(index)
    local sx = 0
    local sx1 = 640
    local sx2 = 640*2
    local sx3 = 640*3
    local cellPosCfg = { -- 格子位置的配置
        -- 第一部分  1 ~ 25
        ccp(47.5+sx, 735.5),
        ccp(105.5+sx, 700.5),
        ccp(164.5+sx, 734.5),
        ccp(223.5+sx, 701.5),
        ccp(223.5+sx, 633.5),
        ccp(164.5+sx, 600.5),
        ccp(105.5+sx, 566.5),
        ccp(105.5+sx, 497.5),
        ccp(163.5+sx, 463.5),
        ccp(222.5+sx, 498.5),
        ccp(281.5+sx, 531.5),
        ccp(340.5+sx, 566.5),
        ccp(340.5+sx, 634.5),
        ccp(340.5+sx, 702.5),
        ccp(398.5+sx, 735.5),
        ccp(457.5+sx, 702.5),
        ccp(457.5+sx, 635.5),
        ccp(457.5+sx, 567.5),
        ccp(457.5+sx, 499.5),
        ccp(398.5+sx, 465.5),
        ccp(397.5+sx, 397.5),
        ccp(455.5+sx, 364.5),
        ccp(513.5+sx, 397.5),
        ccp(572.5+sx, 431.5),
        ccp(630.5+sx, 465.5),
        -- 第二部分 26 ~ 50
        ccp(51.5+sx1, 499.5),
        ccp(51.5+sx1, 567.5),
        ccp(51.5+sx1, 635.5),
        ccp(109.5+sx1, 669.5),
        ccp(168.5+sx1, 636.5),
        ccp(226.5+sx1, 601.5),
        ccp(226.5+sx1, 534.5),
        ccp(168.5+sx1, 499.5),
        ccp(167.5+sx1, 432.5),
        ccp(109.5+sx1, 398.5),
        ccp(108.5+sx1, 330.5),
        ccp(167.5+sx1, 295.5),
        ccp(226.5+sx1, 331.5),
        ccp(285.5+sx1, 296.5),
        ccp(344.5+sx1, 330.5),
        ccp(344.5+sx1, 399.5),
        ccp(403.5+sx1, 432.5),
        ccp(461.5+sx1, 398.5),
        ccp(520.5+sx1, 431.5),
        ccp(578.5+sx1, 398.5),
        ccp(578.5+sx1, 330.5),
        ccp(520.5+sx1, 296.5),
        ccp(520.5+sx1, 228.5),
        ccp(578.5+sx1, 195.5),
        ccp(636.5+sx1, 230.5),
        -- 第三部分 51 ~ 77
        ccp(55.5+sx2, 263.5),
        ccp(113.5+sx2, 297.5),
        ccp(172.5+sx2, 263.5),
        ccp(231.5+sx2, 229.5),
        ccp(289.5+sx2, 263.5),
        ccp(290.5+sx2, 330.5),
        ccp(231.5+sx2, 365.5),
        ccp(231.5+sx2, 432.5),
        ccp(290.5+sx2, 466.5),
        ccp(290.5+sx2, 533.5),
        ccp(231.5+sx2, 568.5),
        ccp(231.5+sx2, 635.5),
        ccp(231.5+sx2, 703.5),
        ccp(290.5+sx2, 738.5),
        ccp(348.5+sx2, 702.5),
        ccp(407.5+sx2, 667.5),
        ccp(466.5+sx2, 634.5),
        ccp(465.5+sx2, 567.5),
        ccp(407.5+sx2, 532.5),
        ccp(407.5+sx2, 466.5),
        ccp(407.5+sx2, 398.5),
        ccp(465.5+sx2, 364.5),
        ccp(524.5+sx2, 398.5),
        ccp(524.5+sx2, 466.5),
        ccp(583.5+sx2, 500.5),
        ccp(582.5+sx2, 566.5),
        ccp(641.5+sx2, 601.5),
        -- 第四部分 78 ~ 100
        ccp(59.5+sx3, 634.5),
        ccp(118.5+sx3, 601.5),
        ccp(118.5+sx3, 533.5),
        ccp(60.5+sx3, 499.5),
        ccp(59.5+sx3, 430.5),
        ccp(117.5+sx3, 397.5),
        ccp(176.5+sx3, 432.5),
        ccp(235.5+sx3, 397.5),
        ccp(294.5+sx3, 432.5),
        ccp(353.5+sx3, 466.5),
        ccp(352.5+sx3, 534.5),
        ccp(294.5+sx3, 568.5),
        ccp(235.5+sx3, 601.5),
        ccp(235.5+sx3, 668.5),
        ccp(236.5+sx3, 736.5),
        ccp(294.5+sx3, 770.5),
        ccp(353.5+sx3, 736.5),
        ccp(411.5+sx3, 769.5),
        ccp(469.5+sx3, 735.5),
        ccp(469.5+sx3, 668.5),
        ccp(470.5+sx3, 601.5),
        ccp(529.5+sx3, 567.5),
        ccp(529.5+sx3, 487.5),
    }
    if index then
        return cellPosCfg[index]
    else
        return cellPosCfg
    end
end

-- 获取镜头应该停留的位置
function acHstqdDialog:getFocusX(posIndex, moveFlag)
    local stayPos
    if posIndex then
        stayPos = posIndex
    else
        stayPos = acHstqdVoApi:getCurPos()
    end

    local posCfg = self:getNodePos(stayPos)
    local bgX
    if posCfg then
        bgX = 0 - posCfg.x + G_SW/2
    else
        bgX = 0
    end
    if bgX >= self.maxBgX then
        bgX = self.maxBgX
    elseif bgX <= self.minBgX then
        bgX = self.minBgX
    end
    if moveFlag == true then
        self.contentBg:setPositionX(bgX)
        self.contentOldX = bgX
    end
    return bgX
end

-- 更新某一个格子 posIndex 下一个需要到达的位置
function acHstqdDialog:addCellContent(posIndex, bgParent, numParent, showOriginBg, isNewRound)
    local posCfg = self:getNodePos(posIndex)
    if not(posCfg) then
        do return end
    end

    local cellBg = self.cellBgTb[posIndex]
    if cellBg and tolua.cast(cellBg, "LuaCCSprite") then
        cellBg:removeFromParentAndCleanup(true)
    end

    local nowPos = acHstqdVoApi:getCurPos() -- 当前所在位置
    local cellCfg = acHstqdVoApi:getRewardByPosId(posIndex) -- 格子配置
    
    -- 格子背景
    local cellBgStr = "ac_hstqd_gotCell.png" -- 已经走过的
    local numPic = "ac_hstqd_gotNum"
    local numScale = 0.5
    if posIndex > nowPos or showOriginBg == true then -- 没到的
        if cellCfg.assignbox == 1 or posIndex == self.totalCellNum then -- 可以选奖励的||最后一个奖励
            cellBgStr = "ac_hstqd_numBgYellow.png"
            numPic = "ac_hstqd_numY"
        else -- 普通的
            cellBgStr = "ac_hstqd_numBgBlue.png"
            numPic = "ac_hstqd_numB"
        end
    end

    if isNewRound == true then
        cellBgStr = "ac_hstqd_gotCell.png" -- 已经走过的
        numPic = "ac_hstqd_gotNum"
    end

    local bgScale = 1
    if posIndex == self.totalCellNum then
        bgScale = 1.3
    end

    cellBg = G_addSp(bgParent, posCfg, cellBgStr, {anchorCcp=ccp(0.5, 0.5), childNum=3, layerNum=self.layerNum, touchNum=1, scale=bgScale})
    -- 数字
    local sx = posCfg.x + G_getW(cellBg)/2*bgScale - 17
    local numSpY = posCfg.y - G_getH(cellBg)/2*bgScale + 15
    local len = string.len(posIndex)
    local j = 1
    for i=len,1,-1 do
        local picStr=numPic..string.sub(posIndex, i, i)..".png"
        local spTag = posIndex*100+j
        local numSp = numParent:getChildByTag(spTag)
        if numSp and tolua.cast(numSp, "LuaCCSprite") then
            numSp:removeFromParentAndCleanup(true)
            numSp = nil
        end
        numSp=G_addSp(numParent, ccp(sx,numSpY), picStr, {anchorCcp=ccp(1,0.5), childNum=3, tag=spTag})
        numSp:setScale(numScale)
        sx = numSp:getPositionX()-G_getW(numSp)*numScale

        j = j + 1
    end
end

-- 特权以及循环任务展示的部分
function acHstqdDialog:refreshTopContent(showUnlockEff)
    if self.topBg and tolua.cast(self.topBg, "LuaCCSprite") then
        self.topBg:removeFromParentAndCleanup(true)
        self.topBg = nil
    end
    self.topBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-120), "ac_hstqd_topBg.png", {anchorCcp=ccp(0.5, 1), childNum=3, layerNum=self.layerNum, touchNum=5})

    -- 格子进度刷新
    local curStep = acHstqdVoApi:getCurPos()
    self.schLb:setString(getlocal("ac_hstqd_lbSch", {curStep, self.totalCellNum}))

    -- 循环任务
    local rTime, tCfg, curSch = acHstqdVoApi:getTaskRNum()
    if tCfg then
        local taskBg = G_addScale9Sp(self.topBg, ccp(0, G_getH(self.topBg)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(455, G_getH(self.topBg)), {anchorCcp=ccp(0, 0.5), childNum=1, opacity=0})
        -- 任务奖励
        local tr = FormatItem(tCfg.reward)[1]
        local iconW = 100
        local iconSp, iconScale = G_getItemIcon(tr,iconW,true,self.layerNum)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
        iconSp:setAnchorPoint(ccp(0, 0.5))
        iconSp:setPosition(ccp(10, G_getH(taskBg)/2))
        taskBg:addChild(iconSp, 1)

        local numlb = G_addLb(taskBg, ccp(iconSp:getPositionX()+iconW-5, iconSp:getPositionY()-iconW/2+5), "x"..tr.num, 18, {anchorCcp=ccp(1, 0), childNum=2})
        -- 任务名字
        -- local showSch = 0
        -- if rTime > 0 then
        --     showSch = tCfg.value
        -- else
        --     showSch = curSch%tCfg.value
        -- end
        local showSch = curSch
        local nameStr = G_getTaskName(tCfg.tasktype,{showSch, tCfg.value})
        local nameLbX = iconSp:getPositionX()+iconW+15
        local nameW = G_getW(taskBg) - nameLbX - 5
        local nameLb = G_addWrapLb(taskBg, ccp(nameLbX, iconSp:getPositionY()+iconW/2-20), nameStr, G_getLS(20,18), nameW,{anchorCcp=ccp(0, 0.5),lbType="left"})
        -- 奖励领取按钮
        local function getRFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function reqCallBack()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:updateUI()
                end
            end
            acHstqdVoApi:getTReward(reqCallBack, rTime)
        end
        local btnStr = getlocal("daily_scene_get")
        if rTime > 0 then
            btnStr = getlocal("ac_redbagback_lb5", {rTime})
        end
        local btnR = G_addBtn(taskBg, self.layerNum, ccp(nameLb:getPositionX(), 15), btnStr, "newUI_btn5.png", "newUI_btn5.png", getRFunc, {anchorCcp=ccp(0,0), touchNum=6})
        if rTime <= 0 then
            btnR:setEnabled(false)
        end
    end
    
    -- 解锁特权入口
    local function showPriSD()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function confirmCallBack(priIndex)
            if priIndex == 2 then
                local optionalCellList2 = acHstqdVoApi:getAcCfg("optionalCellList2") -- 会升级的奖励格子列表
                for k, v in pairs(optionalCellList2) do
                    self:refreshRewardData(v[1])
                end
            end

            self:refreshTopContent(true)
            self:refreshCostNode()
        end
        acHstqdVoApi:showPrivilegeSD(self.layerNum+1, confirmCallBack)
    end
    local privilegeEnter = G_addSp(self.topBg, ccp(G_getW(self.topBg)-83, G_getH(self.topBg)/2+4), "ac_hstqd_priBox.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, childNum=1, touchNum=6, callFun=showPriSD})
    if showUnlockEff == true then
        G_addOneEff(privilegeEnter, getCenterPoint(privilegeEnter),10,"ac_hstqd_priEff",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    -- 特效
    G_addLb(privilegeEnter, ccp(G_getW(privilegeEnter)/2, -17), getlocal("unlock_privilege"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=1})
    
    local canActiveFlag = acHstqdVoApi:checkCanActive()
    -- 都解锁了
    if acHstqdVoApi:checkPriUnlcok(1) == true and acHstqdVoApi:checkPriUnlcok(2) == true then
    else -- 有没解锁的
        G_addSp(privilegeEnter, getCenterPoint(privilegeEnter), "ac_hstqd_lock.png", {anchorCcp=ccp(0.5, 0.5), scale=1})
        if canActiveFlag == true then -- 可解锁的红点提示
            G_addSp(privilegeEnter, ccp(G_getW(privilegeEnter), G_getH(privilegeEnter)), "newNumBg.png", {anchorCcp=ccp(1, 1), scale=1})
        end
    end
end

function acHstqdDialog:showMoveEff(hstqdData)
    -- 奖励提示
    if hstqdData and hstqdData.reward then
        FormatItem2(hstqdData.reward, true, true)
    end

    -- 刷新界面
    local newPos = hstqdData.curidx -- 新的需要停留位置
    self:updateUI(newPos)

    if self.btnDraw then
        self.btnDraw:setEnabled(true)
    end
end

-- 跳格子的部分 isNewRound -- 新一轮
function acHstqdDialog:jumpCell(sData, isNewRound)
    local targetIndex = sData.curidx
    if self.btnDraw then
        self.btnDraw:setEnabled(false)
    end

    local nextPosIndex = self.oldPosIndex + 1
    local resetFlag = false
    if nextPosIndex > self.totalCellNum then
        nextPosIndex = 1
        resetFlag = true
    end

    if resetFlag == true then
        -- 奖励格子
        for i = 1, self.totalCellNum, 1 do
            self:addCellContent(i, self.imgBatchNode, self.imgBatchNode2, true)
        end

        self.contentBg:setPositionX(0)
        self.contentOldX = self.contentBg:getPositionX()
    end

    local targetPos = self:getNodePos(nextPosIndex)
    if nextPosIndex == targetIndex then -- 跳跃结束
        local function moveEndFun()
            self:addCellContent(nextPosIndex, self.imgBatchNode, self.imgBatchNode2, nil, isNewRound)
            self.oldPosIndex = nextPosIndex

            self:showMoveEff(sData)
        end
        local mvTo=CCMoveTo:create(0.1, ccp(targetPos.x, targetPos.y + 40))
        local mvTo1=CCMoveTo:create(0.5, targetPos)
        local callFunc=CCCallFunc:create(moveEndFun)
        local seq=G_getActionSequence({mvTo, mvTo1, callFunc})
        self.jumpSp:runAction(seq)
    else
        local function moveEndFun()
            self:addCellContent(nextPosIndex, self.imgBatchNode, self.imgBatchNode2, nil, isNewRound)
            self.oldPosIndex = nextPosIndex
            
            self:jumpCell(sData, isNewRound)
        end
        local mvTo=CCMoveTo:create(0.1, ccp(targetPos.x, targetPos.y + 40))
        local mvTo1=CCMoveTo:create(0.5, targetPos)
        local callFunc=CCCallFunc:create(moveEndFun)
        local seq=G_getActionSequence({mvTo, mvTo1, callFunc})
        self.jumpSp:runAction(seq)
    end
end

-- 结果展示的部分
function acHstqdDialog:showDrawEnd(hstqdData)
    if self.resultBg and tolua.cast(self.resultBg, "LuaCCScale9Sprite") then
        self.resultBg:removeFromParentAndCleanup(true)
        self.resultBg = nil
    end

    local function bgTouch()
        if self.resultBg and tolua.cast(self.resultBg, "LuaCCScale9Sprite") then
            self.resultBg:removeFromParentAndCleanup(true)
            self.resultBg = nil
        end

        local nowX = self.contentBg:getPositionX()
        local contentNeedShowX = self:getFocusX(nil, false)
        if self.totalCellNum - self.oldPosIndex <= 5 then
        else
            if math.abs(nowX-contentNeedShowX) > G_SW/2 then
                self:getFocusX(nil, true)
            elseif nowX > contentNeedShowX and (nowX - contentNeedShowX) < G_SW/2 then
                self:getFocusX(nil, true)
            end
        end

        -- 动画
        local isNewRound = false
        if hstqdData.curidx < self.oldPosIndex then
            isNewRound = true
        end
        self:jumpCell(hstqdData, isNewRound)
    end
    local resultBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=4, layerNum=self.layerNum, touchNum=7, opacity=180, callFun=bgTouch})
    self.resultBg = resultBg

    -- 数字背景
    local numBg = G_addSp(resultBg, getCenterPoint(resultBg), "ac_hstqd_numResultBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local numSp = G_addSp(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2 + 20), "ac_hstqd_numResult"..tostring(hstqdData.step)..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    numSp:setOpacity(0)

    -- 滚动特效
    local function overFun()
        -- 数字动画
        numSp:setOpacity(255)
        numSp:runAction(G_getActionSequence({CCMoveTo:create(0.3, ccp(G_getW(numBg)/2, G_getH(numBg)/2-5)), CCMoveTo:create(0.4, ccp(G_getW(numBg)/2, G_getH(numBg)/2)), CCDelayTime:create(0.3), CCCallFunc:create(bgTouch)}))

        -- 定格动画
        G_addOneEff(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), 12, "ac_hstqd_numStopEff", {delay = 1/10, childNum=2, isOne=true, startIdx=6, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    -- 当前可以投掷的最大步数
    local oldStepNum = acHstqdVoApi:getAcCfg("originMaxstep")
    local showMax = oldStepNum -- 3
    local maxPicNum = 11
    if acHstqdVoApi:checkPriUnlcok(1) == true then -- 4
        showMax = oldStepNum + acHstqdVoApi:getAcCfg("privilege1")
        maxPicNum = 14
    elseif acHstqdVoApi:checkPriUnlcok(2) == true then -- 5
        showMax = oldStepNum + acHstqdVoApi:getAcCfg("privilege2")[1]
        maxPicNum = 17
    end
    local effSpPic = "ac_hstqd_roll"..showMax.."Eff"
    local rollEffSp = G_addOneEff(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), maxPicNum, effSpPic, {delay = 1/30, childNum=1, isOne=true, callBack=overFun, startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}})
end

-- 消耗道具提示的部分
function acHstqdDialog:refreshCostNode()
    if self.itemBg and tolua.cast(self.itemBg, "LuaCCScale9Sprite") then
        self.itemBg:removeFromParentAndCleanup(true)
        self.itemBg = nil
    end
    local itemBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 10), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(170, 100), {anchorCcp=ccp(0.5, 0), childNum=3, layerNum=self.layerNum, touchNum=5, opacity=0})
    self.itemBg = itemBg

    local leftFreeNum = acHstqdVoApi:getFreeDrawTime() -- 免费次数
    local itemInfo = acHstqdVoApi:getDrawPropInfo() -- 抽奖代币
    local ownNum = acHstqdVoApi:getAcItemNum(itemInfo.key) -- 道具拥有数量

    -- 消耗展示
    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5,0.5))
    self.itemNode = itemNode
    itemBg:addChild(itemNode, 3)

    local nodeW = 0
    local iconSize = 40
    if leftFreeNum > 0 then -- 有免费次数
        local lbFree = G_addLb(itemNode, ccp(nodeW, 0), getlocal("daily_lotto_tip_2"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1,fColor=G_ColorGreenNew})
        nodeW = nodeW + G_getW(lbFree)
    elseif ownNum > 0 then -- 有道具
        -- 代币图标
        local drawItemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-5)
        drawItemIcon:setAnchorPoint(ccp(0, 0.5))
        drawItemIcon:setPosition(ccp(nodeW, 0))
        itemNode:addChild(drawItemIcon, 1)
        nodeW = nodeW + iconSize

        -- 代币拥有数量
        local ownStr = "x"..(1)
        local ownNumLb = G_addLb(itemNode, ccp(iconSize, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(ownNumLb)
    elseif leftFreeNum <= 0 then -- 消耗钻石
        G_addSp(itemNode, ccp(nodeW, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + iconSize

        -- 消耗钻石数量
        local costNum = acHstqdVoApi:getAcCfg("costnum")
        local costNumLb = G_addLb(itemNode, ccp(iconSize, 0), costNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(costNumLb)
    end  

    itemNode:setContentSize(CCSizeMake(nodeW,1))
    itemNode:setPosition(ccp(G_getW(itemBg)/2, 70))

    local btnStr = getlocal("ac_hstqd_btnCollect")
    -- if leftFreeNum > 0 then
    --     btnStr = getlocal("daily_lotto_tip_2")
    -- end

    local function drawFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local curRIndex = acHstqdVoApi:getCurSelectRIndex() -- 当前选择的奖励
        if curRIndex == nil then -- 先选择奖励
            self:showSelectFunc()
        else
            local gemCostNum = 0
            if ownNum > 0 or leftFreeNum > 0 then -- 消耗抽奖道具||消耗免费次数
            else -- 消耗钻石
                gemCostNum = acHstqdVoApi:getAcCfg("costnum")
            end
            local function drawFunc()
                local function drawCallFunc(hstqdData)
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        -- 结果过展示
                        local sData = hstqdData
                        if sData then
                            self:showDrawEnd(sData)
                        else
                            self:updateUI()
                        end
                    end
                end
                acHstqdVoApi:random(drawCallFunc, gemCostNum)
            end
            if gemCostNum > 0 then
                G_checkGem(gemCostNum, getlocal("ac_hstqd_tipsCostGem",{gemCostNum}),self.layerNum,drawFunc)
            else
                drawFunc()
            end            
        end
    end
    local btnDraw = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), btnStr, "newUI_btn5.png", "newUI_btn5.png", drawFunc, {anchorCcp=ccp(0.5, 0), touchNum=6, childNum=3})
    self.btnDraw = btnDraw
end

-- 格子地图
function acHstqdDialog:initContent()
    self.rList = acHstqdVoApi:getAcCfg("rewardList") -- 奖励格子配置

    local touchSceneH = G_SH - 280
    self.touchScene = CCLayer:create()
    self.touchScene:setAnchorPoint(ccp(0,0))
    self.touchScene:setContentSize(CCSizeMake(G_SW,touchSceneH))
    self.touchScene:setPosition(0, 0)
    self.bgLayer:addChild(self.touchScene, 1)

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

    self:addMapContent()
end

-- 格子地图
function acHstqdDialog:addMapContent()
    local contentBg = G_addScale9Sp(self.touchScene, ccp(0, self.bgY), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(self.bkgW, self.bgH), {anchorCcp=ccp(0, 0), childNum=0, opacity=0})
    self.contentBg = contentBg

    self:getFocusX(nil, true)

    -- 图标背景
    self.imgBatchNode = CCSpriteBatchNode:create("public/acHstqd/acHstqdImages.pvr.ccz")
    self.contentBg:addChild(self.imgBatchNode,1)

    -- 右下角数字
    self.imgBatchNode2 = CCSpriteBatchNode:create("public/acHstqd/acHstqdImages3.pvr.ccz")
    self.contentBg:addChild(self.imgBatchNode2,3)

    -- 跳跃的角色 todo
    self.jumpSp = G_addSp(self.contentBg, ccp(-100, 0), "ac_hstqd_jumpRole.png", {anchorCcp=ccp(0.5, 0), childNum=4})
    
    local bgBeginX = 0
    local bkgTb = {}
    for i = 1, self.bgNum, 1 do
        local bkg = G_addSp_noPlist(contentBg, "public/acHstqd/ac_hstqd_map"..i..".jpg", ccp(bgBeginX, G_getH(contentBg)), {anchorCcp=ccp(0, 1), childNum=0})
        bgBeginX = bgBeginX + G_getW(bkg)
        bkgTb[i] = bkg
    end

    -- 奖励格子
    for i = 1, self.totalCellNum, 1 do
        self:addCellContent(i, self.imgBatchNode, self.imgBatchNode2)

        -- 奖励图标
        local posCfg = self:getNodePos(i)
        if posCfg then
            self:refreshRewardData(i)

            local nowPos = acHstqdVoApi:getCurPos()
            if i == nowPos then
                self.jumpSp:setPosition(posCfg)
            end
        end
    end
end

-- 更新格子上的奖励
function acHstqdDialog:refreshRewardData(cellIndex)
    if cellIndex and self.contentBg and tolua.cast(self.contentBg, "LuaCCScale9Sprite") then
        local itemIcon = self.contentBg:getChildByTag(cellIndex)
        if itemIcon then
            itemIcon:removeFromParentAndCleanup(true)
            itemIcon = nil
        end
        local posCfg = self:getNodePos(cellIndex)
        local priTb = acHstqdVoApi:getPriUnlockTb()
        local pri2UnlockFlag = priTb[2]-- 特权解锁状态

        local propInfo = acHstqdVoApi:getRInfo(cellIndex, true)
        local bgScale = 1
        if cellIndex == self.totalCellNum then
            bgScale = 1.3
        end
        local cellCfg = acHstqdVoApi:getRewardByPosId(cellIndex)

        local curRIndex = acHstqdVoApi:getCurSelectRIndex() -- 当前选择的奖励
        if propInfo.type == "hstqd" and cellCfg.assignbox == 1 and curRIndex == nil then -- 没选奖励的
            local function showSelect()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
        
                self:showSelectFunc()
            end
            G_addSp(self.contentBg, posCfg, "commonPropIcon_hstqd_p3.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, childNum=2, touchNum=3, callFun=showSelect, tag=cellIndex, scale=0.45*bgScale})
        else
            local iconW = 45*bgScale
            local itemIcon, iconScale = G_getItemIcon(propInfo, iconW, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemIcon:setAnchorPoint(ccp(0.5, 0.5))
            itemIcon:setPosition(posCfg)
            itemIcon:setTag(cellIndex)
            self.contentBg:addChild(itemIcon, 2)
    
            if propInfo.type == "p" then
                -- G_showPropDetail2(propInfo.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
            end
            -- 奖励数量
            -- local numlb = G_addLb(cellBg, ccp(itemIcon:getPositionX()+iconW/2-5, itemIcon:getPositionY()-iconW/2+5), "x"..propInfo.num, 18, {anchorCcp=ccp(1, 0), childNum=2})    
        end
    end
end

function acHstqdDialog:touchEvent(fn,x,y,touch)
    local oldY = self.contentBg:getPositionY()
    if fn=="began" then
        if self.touchEnable==false or self.firstOldPos~=nil then
            return 0
        end
        self.isMoved=false
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        if (math.abs(moveDisPos.y)+math.abs(moveDisPos.x))<15 then
            self.isMoved=false
            do return end
        end
        self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x),(curPos.y-self.firstOldPos.y)*3)
        local tmpPos=ccpAdd(ccp(self.contentBg:getPosition()),moveDisPos)
        self.contentBg:setPosition(ccp(tmpPos.x,oldY))
        self:checkBound()
        self.firstOldPos=curPos
        self.isMoving=true
    elseif fn=="ended" then
        if self.touchEnable==false then
            do
                return
            end
        end
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        if self.isMoving==true then

            self.isMoving=false
            local tmpToPos=ccpAdd(ccp(self.contentBg:getPosition()),self.autoMoveAddPos)
            tmpToPos=self:checkBound(tmpToPos)

            local ccmoveTo=CCMoveTo:create(0.15,ccp(tmpToPos.x, oldY))
            local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            self.contentBg:runAction(cceaseOut)
        else

        end
        self.firstOldPos = nil
    end
end

-- 选择奖励
function acHstqdDialog:showSelectFunc()
    local function selectCallBack(itemIdx)
        G_showTipsDialog(getlocal("ac_hhjj_lb4"))
        self:updateUI(nil, true)
    end
    acHstqdVoApi:showRewardSelectSD(self.layerNum+1, selectCallBack)
end

function acHstqdDialog:checkBound(pos)
    local tmpPos
    if pos==nil then
        tmpPos= ccp(self.contentBg:getPosition())
    else
        tmpPos=pos
    end
    if tmpPos.x>self.maxBgX then
        tmpPos.x=self.maxBgX
    elseif tmpPos.x<self.minBgX then
        tmpPos.x=self.minBgX
    end
    if pos==nil then
        self.contentBg:setPositionX(tmpPos.x)
    else
        return tmpPos
    end
end

function acHstqdDialog:tick()
    local vo = acHstqdVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
end

function acHstqdDialog:updateUI(newPos, refreshR)
    local acVo = acHstqdVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        self:refreshTopContent()
        self:refreshCostNode()
        if newPos then
            for i = self.oldPosIndex+1, newPos, 1 do
                self:addCellContent(i, self.imgBatchNode, self.imgBatchNode2)
            end
        end

        if refreshR == true then
            for i = 1, self.totalCellNum, 1 do
                self:refreshRewardData(i)
            end
        end

        self.oldPosIndex = acHstqdVoApi:getCurPos()
    end
end

function acHstqdDialog:dispose()
    G_rp("public/acHstqd/acHstqdImages")
    G_rp("public/acHstqd/acHstqdImages2")
    G_rp("public/acHstqd/acHstqdImages3")
    
    if self.bgNum then
        for i = 1, self.bgNum, 1 do
            G_rj("public/acHstqd/ac_hstqd_map"..i..".jpg")
        end
    end

    self.layerNum = nil
    self.cellBgTb = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

