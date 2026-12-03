-- 孤岛巡游 抽奖
acGdxyTab2=commonDialog:new()

function acGdxyTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    nc.curCellIdx = nil
    G_ap("public/acXzzz/acXzzzEff") -- 珍宝箱

    return nc
end

function acGdxyTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acGdxyTab2:initTableView()
    local drawProp = acGdxyVoApi:getCostProp()
    self.acCfg = acGdxyVoApi:getAcCfg()
    self.costProp = drawProp
    -- banner
    G_addSp_noPlist(self.bgLayer, "public/acGdxy/acGdxy_tab2Bg.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 活动时间
    local fontSize = G_getLS(20, 16)
    local timeStr1, timeStr2 = acGdxyVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-170), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=4, fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, G_getPy(timeLabel1)-G_getH(timeLabel1)-3), timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=4})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-180), 3, "ac_gdxy_tab2Info_", {childNum=5, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}}})
    -- 团结礼包
    if base.tjlb ~= 0 then
        local function jumpFunc()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local btn_tjlb, btn_tjlbMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(45, G_SH-210), "",
            "tjlb_enterIcon.png", "tjlb_enterIcon.png", jumpFunc, {
                anchorCcp = ccp(0.5, 0.5),
                childNum = 1
            })
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb) / 2, G_getH(btn_tjlb) / 2 + 15), 9,
            "ac_xzzz_tjlbEff", {
                anchorCcp = ccp(0.5, 0.5),
                delay = 0.1,
                startIdx = 0,
                blendInfo = {GL_SRC_ALPHA, GL_ONE},
                scale = 1
            })
        local lbBg = G_addSp(btn_tjlb, ccp(G_getW(btn_tjlb) / 2, 27), "common_tjlb_lbBg.png", {
            anchorCcp = ccp(0.5, 1),
            childNum = 2,
            noTouch = true
        })
        G_addLb(lbBg, getCenterPoint(lbBg), getlocal("activity_tjlb_title"), G_getLS(18, 16), {
            anchorCcp = ccp(0.5, 0.5),
            childNum = 3,
            fColor11 = ccc3(255, 227, 122)
        })
    end
    -- 进度条
    self:refreshTopBar()

    -- 抽奖部分

    -- 抽奖按钮
    self:refreshBtn()

    -- 跳过动画
    local jumpNodeY = 40
    local nodeW = 0
    local jumpNode = CCNode:create()
    jumpNode:setAnchorPoint(ccp(0.5, 0.5))

    local jumpBg = G_addSp(jumpNode, ccp(0, 0), "newUI_check_1.png", {anchorCcp=ccp(0,0.5), childNum=2})
    local flagStr = acGdxyVoApi:getJumpEffFlag()
    if flagStr == "1" then
        self.selectFlag = "1"
    else
        self.selectFlag = "0"
    end
    local function selectFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local curStatus = self.selectFlag == "0" and "1" or "0"
        if self.jumpSp and tolua.cast(self.jumpSp, "LuaCCSprite") then
            self.jumpSp:setVisible(curStatus == "1")
        end
        jumpBg:setOpacity(curStatus == "1" and 0 or 255)
        self.selectFlag = curStatus

        acGdxyVoApi:setJumpEffFlag(curStatus)
    end
    self.jumpSp = G_addSp(jumpBg, getCenterPoint(jumpBg), "newUI_check_2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=2, layerNum=self.layerNum, callFun=selectFunc})
    self.jumpSp:setVisible(self.selectFlag == "1")
    jumpBg:setOpacity(self.selectFlag == "1" and 0 or 255)
    nodeW = nodeW + G_getW(jumpBg) + 10
    -- 文字
    local descLb = G_addLb(jumpNode, ccp(nodeW, 0), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(24, 20), {anchorCcp=ccp(0,0.5), fColor=ccc3(204, 204, 204), childNum=1})
    nodeW = nodeW + G_getW(descLb)
    local descTxtBg = G_addSp(descLb, getCenterPoint(descLb), "newUI_txtBg2.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, touchNum=2})

    jumpNode:setContentSize(CCSizeMake(nodeW,1))
    jumpNode:setPosition(ccp(G_SW/2, jumpNodeY))
    self.bgLayer:addChild(jumpNode, 4)
    -- 抽奖记录、概率公示
    local btnY = 112
    local function btnFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 抽奖记录
            local function callback(log)
                acGdxyVoApi:showLogSD(log, self.layerNum+1)
            end
            acGdxyVoApi:requestLog(callback)
        elseif tag == 2 then -- 概率公示
            G_showLotteryPercentSD({layerNum=self.layerNum+1, parent=self.parent, propList=acGdxyVoApi:getLotteryPercentList()})
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(43, btnY), "", "adj_icon_record.png", "adj_icon_record.png", btnFunc, {tag=1, anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2})
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-43, btnY), "", "newUI_btn24.png", "newUI_btn24.png", btnFunc, {tag=2, anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2})

    -- 奖励展示
    self.gridPosCfg = {
        {129, 700}, {256, 700}, {383, 700}, {510, 700},
        {510, 570}, {510, 441}, {510, 311}, {383, 311},
        {256, 311}, {129, 311}, {129, 441}, {129, 570}
    }
    for k, v in pairs(self.gridPosCfg) do
        local y = v[2]
        v[2] = G_SH - (1136-y)
    end

    self:initBottom()
end


function acGdxyTab2:initBottom()
    if G_isNull(self.bottomNode) == false then
        self.bottomNode:removeFromParentAndCleanup(true)
        self.bottomNode = nil
    end
    
    self.bottomNode = CCNode:create()
    self.bottomNode:setAnchorPoint(ccp(0.5, 0.5))
    self.bottomNode:setPosition(G_SW/2, G_SH/2)
    self.bottomNode:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.bottomNode, 2)

    local rwdTb = FormatItem(self.acCfg.p1, nil, true)
    for rIdx, reward in pairs(rwdTb) do
        local pos = ccp(self.gridPosCfg[rIdx][1], self.gridPosCfg[rIdx][2])

        -- 奖励图标
        local rBg = G_addSp(self.bottomNode, pos, "ac_gdxy_itemBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=100+rIdx})
        if refreshChoose == true or (reward.type == "gdxy" and reward.key == "p3") then
            local rCfg = acGdxyVoApi:getAcCfg("chooseList")

            local cInfo = acGdxyVoApi:getChooseR()
            local function changeR()
                local function callBack()
                    self:initBottom()
                    self:refreshBtn()
                end
                acGdxyVoApi:showSelectRewardSD(self.layerNum+1,callBack)
            end
            local plusBtn = G_addSp(rBg, getCenterPoint(rBg), "newUI_plusBtn3.png", {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=5, layerNum=self.layerNum, callFun=changeR})
            if cInfo then
                plusBtn:setOpacity(0)
                local rInfo = FormatItem(rCfg[cInfo[1]], nil, true)[cInfo[2]]
                G_addItem(rBg, self.layerNum, getCenterPoint(rBg), 100, rInfo, {anchorCcp=ccp(0.5, 0.5), touchNum=3, isShowNum=true, childNum=2})

                -- 更换角标
                G_addSp(rBg, ccp(20, G_getH(rBg)-20), "newUI_replaceFlag.png", {touchNum=5, layerNum=self.layerNum, callFun=changeR, anchorCcp=ccp(0.5, 0.5), scale=2, childNum=4})
            else
            end
        else
            G_addItem(rBg, self.layerNum, getCenterPoint(rBg), 100, reward, {anchorCcp=ccp(0.5, 0.5), touchNum=3, isShowNum=true, childNum=2})
        end

        local borderSp = G_addSp(rBg, getCenterPoint(rBg), "ac_gdxy_effGlow2_0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, tag=22})
        G_setBlendFunc(borderSp, GL_SRC_ALPHA, GL_ONE)
        borderSp:setVisible(false)
    end
end

function acGdxyTab2:refreshBtn()
	if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.btnNode:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self.btnNode, 4)

    local drawTimes = {1, 5}
    local btnY = 105
    local function drawFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local chooseInfo = acGdxyVoApi:getChooseR()
        if chooseInfo and chooseInfo[1] then
        else
            G_showTipsDialog(getlocal("ac_concharge_lab4"))
            do return end
        end

        -- local hasR = false
        -- local lnTb = acXycVoApi:getRewardLeftData() -- 剩余奖励数量

        -- for k, v in pairs(lnTb) do
        --     if v > 0 then
        --         hasR = true
        --         do break end
        --     end
        -- end
        -- if hasR == false then
        --     G_showTipsDialog(getlocal("ac_xyc_tips_hasGot"))
        --     do return end
        -- end

        local num = drawTimes[tag]
        local function drawCallBack(actionData, retData)
            if self.selectFlag == "1" then
                if retData.reward then
                    FormatItem2(retData.reward, true, true)
                end
            else
                -- if retData.reward then
                --     FormatItem2(retData.reward, true, true)
                -- end
                self:actionHandler(actionData)
            end

            self:refreshBtn()
        end
        acGdxyVoApi:lottery(num, drawCallBack)
    end
    for i = 1, 2, 1 do
        local time = drawTimes[i]
        local btnX = i == 1 and (G_SW/2 - 110) or (G_SW/2 + 110)
        local btnPic = i == 1 and "newUI_btn4.png" or "newUI_btn5.png"
        local ownNum = acGdxyVoApi:getCostPropOwnNum()
        local iconSize = 40

        local btnDraw = G_addBtn(self.btnNode, self.layerNum, ccp(btnX, btnY), getlocal("ac_gdxy_lb_draw", {time}), btnPic, btnPic, drawFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=i, lbTag=111})
        local btnLb = tolua.cast(btnDraw:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setPositionY(29)
        end

        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btnDraw:addChild(costNode, 3)

        local costNum = acGdxyVoApi:getCostPropNum(i)

        local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(ownNum), costNum})
        -- 代币图标
        local drawItemIcon = G_getItemIcon(self.costProp, iconSize, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
        drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        drawItemIcon:setAnchorPoint(ccp(0, 0.5))
        drawItemIcon:setPosition(ccp(nodeW, 0))
        costNode:addChild(drawItemIcon, 1)
        nodeW = nodeW + iconSize + 5
        -- 代币拥有数量
        local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(ownNumLb)
        if ownNum < costNum then
            ownNumLb:setColor(G_ColorRed)
            btnDraw:setEnabled(false)
        end
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(btnDraw)/2-8, 70))
    end
end

function acGdxyTab2:actionHandler(actionData)

    if actionData == nil or SizeOfTable(actionData) == 0 then
        do return end
    end
    
    self.parent:startForbidTouch()

    local cfgRwdNum = SizeOfTable(FormatItem(acGdxyVoApi:getAcCfg("p1"), nil, true))

    self.actionQueue = {}
    local cur = 1
    for k, v in pairs(actionData) do
        local num, rwd = 0, v[2]
        if k == 1 then -- 第一轮多转一圈
            num = v[1] + cfgRwdNum
        else
            -- if cur < v[1] then
            --     num = v[1] - cur
            -- else
            --     num = v[1] + cfgRwdNum - cur
            -- end
            num = v[1] + cfgRwdNum - cur
        end
        table.insert(self.actionQueue, {num, rwd})
        cur = v[1]
    end

    if #self.actionQueue > 0 then
        self:playAction()
    end

end

function acGdxyTab2:playAction()
    
    if self.actionQueue == nil or self.actionQueue[1] == nil then
        self.curCellIdx = nil
        self.parent:cancelForbidTouch()
        do return end
    end

    if G_isNull(self.bottomNode) == true then
        self.parent:cancelForbidTouch()
        do return end
    end

    local data = G_clone(self.actionQueue[1])
    table.remove(self.actionQueue, 1)

    local theLastFlag = false
    if #self.actionQueue <= 0 then
        theLastFlag = true
    end

    local num, rwdCfg = data[1], data[2]
    local rwdMaxNum = SizeOfTable(FormatItem(acGdxyVoApi:getAcCfg("p1"), nil, true))

    if self.curCellIdx == nil then
        self.curCellIdx = 0
    end
    
    local flag = true
    for i=1, num, 1 do
        local cellIdx = (self.curCellIdx + i - 1) % rwdMaxNum + 1
        local cellBgSp = tolua.cast(self.bottomNode:getChildByTag(100+cellIdx), "CCSprite")
        if cellBgSp ~= nil then

            flag = false

            G_addOneEff(cellBgSp, ccp(G_getW(cellBgSp)/2, G_getH(cellBgSp)/2), 7, "ac_gdxy_effGlow1_", {delay = 0.1, startIdx=0, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, delayTime1=0.1+(i-1)*0.1, fadeInTime=0.01})

            if i == num then
                local borderSp = tolua.cast(cellBgSp:getChildByTag(22), "CCSprite")
                if borderSp ~= nil then
                    local function showBorder()
                        borderSp:setVisible(true)
                    end

                    local delay1 = CCDelayTime:create(0.1+(i-1)*0.1)
                    local seq1 = G_getImageSequenceAnimate("ac_gdxy_effGlow2_", 0, 7, 0.1)
                    local function endCallBack()
                        if G_isNull(borderSp) == false then
                            borderSp:setVisible(false)
                        end
                        FormatItem2(rwdCfg, true, true)
                        if i == num then
                            self.curCellIdx = self.curCellIdx + num
                            self:playAction()
                            if theLastFlag == true then
                                self.parent:cancelForbidTouch()
                            end
                        end
                    end
                    local seq = G_getActionSequence({delay1, CCCallFunc:create(showBorder), seq1, CCCallFunc:create(endCallBack)})
                    borderSp:runAction(seq)
                end
            end
        end
    end

    if flag == true then
        self.parent:cancelForbidTouch()
    end

end

function acGdxyTab2:refreshTopBar()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    if self ~= nil and self.barNode ~= nil then
		self.barNode:removeFromParentAndCleanup(true)
		self.barNode = nil
	end

	self.barNode = CCNode:create()
	self.barNode:setPosition(0,0)
    self.barNode:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self.barNode, 2)

    local nodeList = {}
    local acVo = acGdxyVoApi:getAcVo()
    local progList = acGdxyVoApi:getAcCfg("progList")
    for k, v in pairs(progList) do
        if v.r["gdxy"] then
            table.insert(nodeList, v)
        end
    end

    local stageNum = #nodeList
    local curScore = acGdxyVoApi:getCurScore()
    local minScore,maxScore = 0, nodeList[stageNum].n

    local function gerNexNum(i)
        if i < 1 then
            return 0
        end
        return nodeList[i].n
    end
     
    local function getPer()
        local pW=100/stageNum
        local per=0
        for i=1,stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if curScore>=curNum then
                per=per+pW
            else
                per=per+(curScore-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local percent = getPer()
    if curScore >= maxScore then
        percent = 1
    elseif curScore > minScore then
        percent = percent/100
    end
     
    local barX,barY = G_SW/2, G_SH-280
    local barScaleX = 0.53
    local barName1 = "ac_gdxy_barBg.png"
    local barName2 = "ac_gdxy_bar.png"
    AddProgramTimer(self.barNode,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local rechargeBar = tolua.cast(self.barNode:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)

    -- 积分值
    local cfg = acGdxyVoApi:getAcCfg()
    local proItem = FormatItem(cfg.pp)[1]
    local scoreBg = G_addSp(self.barNode, ccp(158, barY+5), "ac_gdxy_scoreBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5, scale=0.8})
    local sp = G_addItem(scoreBg, self.layerNum, getCenterPoint(scoreBg), 60, proItem, {anchorCcp=ccp(0.5, 0.5), touchNum=3, isShowNum=false, childNum=1, isNoBg=true})
    local lbBg = G_addSp(scoreBg, ccp(G_getW(scoreBg)/2, -5), "ac_gdxy_lbBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=4})
    local pNumLb = G_addLb(lbBg, getCenterPoint(lbBg), curScore, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})

    -- 节点
    for k, v in pairs(nodeList) do
        local px = k == 1 and 320 or 485
        local sp = G_addSp(self.barNode, ccp(px, barY), "ac_gdxy_node"..k..".png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
        local lb = G_addLb(self.barNode, ccp(px, barY-30), v.n, 18, {anchorCcp=ccp(0.5, 0.5), childNum=4})

        local function showInfo(a, b, tag)
            self:showInfo(getlocal("ac_gdxy_lb_unlock"..tag), tag)
        end
        G_addScale9Sp(sp, getCenterPoint(sp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(sp), G_getH(sp)), {anchorCcp=ccp(0.5, 0.5), tag=k, callFun = showInfo, childNum=2, opacity=0, layerNum = self.layerNum,touchNum=6})
    end
end

function acGdxyTab2:showInfo(descStr, idx)
    if self ~= nil and self.infoNode ~= nil then
        self.infoNode:stopAllActions()
		self.infoNode:removeFromParentAndCleanup(true)
		self.infoNode = nil
	end
    local cfg = acGdxyVoApi:getAcCfg()
    local newLayerNum = self.layerNum + 2

	self.infoNode = CCNode:create()
    self.infoNode:setAnchorPoint(ccp(0.5, 0.5))
	self.infoNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.infoNode:setContentSize(CCSizeMake(G_SW, G_SH))
	sceneGame:addChild(self.infoNode, newLayerNum)

    local function close()
        if self ~= nil and self.infoNode ~= nil then
            self.infoNode:stopAllActions()
            self.infoNode:removeFromParentAndCleanup(true)
            self.infoNode = nil
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(newLayerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(100)
    touchDialogBg:setPosition(ccp(0,0))
    touchDialogBg:setAnchorPoint(ccp(0,0))
    self.infoNode:addChild(touchDialogBg,1)

    local function touchFunc()
        
    end
    local infoBg = G_addSp(self.infoNode, ccp(idx==1 and 240 or 395, G_SH-260), "ac_gdxy_InfoBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, callFun=touchFunc,layerNum=newLayerNum, touchNum=3})
    G_addWrapLb(infoBg, getCenterPoint(infoBg), descStr, G_getLS(18,16), G_getW(infoBg)-5, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})
end

function acGdxyTab2:updateUI()
    local acVo = acGdxyVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        self:refreshTopBar()
        self:refreshBtn()
    end
end

function acGdxyTab2:dispose()
    G_rp("public/acXzzz/acXzzzEff")
    G_rj("public/acGdxy/acGdxy_tab2Bg.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
