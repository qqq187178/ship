-- 礼花工坊 主界面
acLhgfDialog=commonDialog:new()

function acLhgfDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc = callFunc

    G_ap("public/acLhgf/acLhgfImages")
    G_ap("public/acLhgf/acLhgfEff")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    
    return nc
end

function acLhgfDialog:dispose()
    G_rp("public/acLhgf/acLhgfImages")
    G_rp("public/acLhgf/acLhgfEff")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
    G_rj("public/acLhgf/ac_lhgf_contentBkg.jpg")
    G_rj("public/acLhgf/ac_lhgf_mainBanner.png")
    if self.callFunc then
        self.callFunc()
    end
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acLhgfDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    local vo = acLhgfVoApi:getAcVo()

    local subFacCfg = acLhgfVoApi:getAcCfg("branch")
    local subFacNum = #subFacCfg
    self.subFacCfg = acLhgfVoApi:getAcCfg("branch")
    self.subFacNum = subFacNum

    local contentBg = G_addSp_noPlist(self.bgLayer, "public/acLhgf/ac_lhgf_contentBkg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    local bgW, bgH = G_getW(contentBg), G_getH(contentBg)
    self.contentBg = contentBg
    -- banner
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/acLhgf/ac_lhgf_mainBanner.png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.bannerSp = bannerSp
    -- 奖励框
    G_addScale9Sp(bannerSp, ccp(335, 120), "ac_lhgf_txtBg7.png", CCRect(30, 30, 2, 2), CCSizeMake(315, 221), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    -- 活动时间
    local time1 = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-92), " ",20,{anchorCcp=ccp(0.5,1), childNum=6})
    self.acTimeLb1 = time1
    local timeStr1 = getlocal("activity_timeLabel").." "..activityVoApi:getActivityTimeStr(vo.st,vo.et-86400)
    if vo and acLhgfVoApi:isRewardTime() == true then
        timeStr1 = getlocal("allianceDomain_war_status_4").." "..activityVoApi:getActivityTimeStr(vo.et-86400+1, vo.et)
    end
    self.acTimeLb1:setString(timeStr1)
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 30, time1:getPositionY()-G_getH(time1)/2), 5, "ac_lhgf_info", {childNum=6, anchorCcp=ccp(0.5, 0.5), paramTb={nil, nil, {acLhgfVoApi:getAcCfg("mtime"), acLhgfVoApi:getAcCfg("minu")}}})

    local mainBuildSp
    local function showMainInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 总工坊信息
        local function upLvCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                -- 大工坊升级动画
                if mainBuildSp then
                    G_addOneEff(mainBuildSp, ccp(G_getW(mainBuildSp)/2, G_getH(mainBuildSp)/2), 9, "ac_lhgf_mainUpEff", {delay = 0.1, isOne=true, anchorCcp=ccp(0.5, 0.5), childNum=4, startIdx = 0,scale=1/0.88, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                end
                self:updateUI()
            end
        end
        acLhgfVoApi:showMainFactoryUp(self.layerNum+1, upLvCallBack)
    end
    local showBuildPic = acLhgfVoApi:getMainBuildPic()
    mainBuildSp = G_addSp(bannerSp, ccp(110, 135), showBuildPic, {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=showMainInfo, scale=0.88})
    self:refreshTopInfo()

    -- 小工坊
    self.subFacShowInfo = {
        f1={nodePos=ccp(135, bgH-400), showIcon="ac_lhgf_material1.png", numBgY=-50, numColor=ccc3(255, 247, 207), touchSpPos=ccp(135, bgH-445), touchSize=CCSizeMake(200, 150)},
        f2={nodePos=ccp(84, bgH-660), showIcon="ac_lhgf_material2.png", numBgY=-72, numColor=ccc3(212, 229, 255), touchSpPos=ccp(100, bgH-760), touchSize=CCSizeMake(200, 280)},
        f3={nodePos=ccp(317, bgH-512), showIcon="ac_lhgf_material3.png", numBgY=-80, numColor=ccc3(255, 255, 255), touchSpPos=ccp(320, bgH-575), touchSize=CCSizeMake(240, 240)},
        f4={nodePos=ccp(548, bgH-672), showIcon="ac_lhgf_material4.png", numBgY=-70, numColor=ccc3(255, 247, 207), touchSpPos=ccp(bgW-100, bgH-760), touchSize=CCSizeMake(200, 280)},
        f5={nodePos=ccp(472, bgH-405), showIcon="ac_lhgf_material5.png", numBgY=-45, numColor=ccc3(223, 211, 254), touchSpPos=ccp(bgW-130, bgH-445), touchSize=CCSizeMake(260, 150)},
    }
    self:addSubFactory()

    -- 特权
    local curPriIdx, rFlag = acLhgfVoApi:getMaxUnlockPri()
    local priEffSp = G_addOneEff(contentBg, ccp(G_getW(contentBg)/2, G_getH(contentBg)-805), 9, "ac_lhgf_subUpEff", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, startIdx = 0,scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    priEffSp:setVisible(curPriIdx<2)
    local redSp
    local function showPri()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function getCallBack()
            if redSp and G_isNull(redSp) == false then
                local maxPriIdx, getFlag = acLhgfVoApi:getMaxUnlockPri()
                redSp:setVisible(maxPriIdx == 2 and getFlag ==0)
            end
        end
        acLhgfVoApi:showChargeDialog(self.layerNum+1, getCallBack)
    end
    local priTouchSp = G_addScale9Sp(contentBg, ccp(bgW/2, bgH-815), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(160, 120), {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=showPri, opacity=0})
    local priLb = G_addLb(contentBg,ccp(bgW/2, bgH-850), getlocal("ac_lhgf_lbPri"), G_getLS(20, 18),{anchorCcp=ccp(0.5, 0.5), childNum=2})
    local priLbBg = G_addScale9Sp(priLb, getCenterPoint(priLb), "ac_lhgf_txtBg3.png", CCRect(71, 22, 2, 2), CCSizeMake(math.max(G_getW(priLb)+40, 143), 44), {anchorCcp=ccp(0.5, 0.5), childNum=-1})
    local redSp = G_addSp(priLbBg, ccp(G_getW(priLbBg)-10, G_getH(priLbBg)-10), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), scale=1, noTouch=true})
    redSp:setVisible(curPriIdx == 2 and rFlag ==0)
end

function acLhgfDialog:refreshTopInfo()
    if self.topNode and G_isNull(self.topNode) == false then
        self.topNode:removeFromParentAndCleanup(true)
        self.topNode = nil
    end
    local nodeW, nodeH = G_getW(self.bannerSp), G_getH(self.bannerSp)
    self.topNode = CCNode:create()
    self.topNode:setAnchorPoint(ccp(0.5, 0))
    self.topNode:setPosition(ccp(G_getW(self.bannerSp)/2, 0))
    self.topNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bannerSp:addChild(self.topNode, 3)

    -- 工坊等级
    local curMainLv = acLhgfVoApi:getMainLv()
    local lbBg = G_addSp(self.topNode, ccp(0, nodeH-56), "ac_lhgf_txtBg6.png", {anchorCcp=ccp(0,0.5), childNum=1})
    local lvLb = G_addLb(self.topNode,ccp(10, lbBg:getPositionY()), getlocal("ac_lhgf_lbMainName", {curMainLv}), G_getLS(22, 20),{anchorCcp=ccp(0, 0.5), childNum=2, fColor=ccc3(255, 247, 191)})
    
    local mainRedPoint = G_addSp(self.topNode, ccp(lvLb:getPositionX()+G_getW(lvLb)+15, lvLb:getPositionY()+G_getH(lvLb)/2), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true})
    local canUp = acLhgfVoApi:checkMainCanUp()
    mainRedPoint:setVisible(canUp)
    -- 生产速率
    local function showRateDetail()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acLhgfVoApi:showTotalRateSD(self.layerNum+1)
    end
    local speedBg = G_addSp(self.topNode, ccp(0, nodeH-283), "ac_lhgf_txtBg2.png", {anchorCcp=ccp(0,0.5), childNum=1, touchNum=4, layerNum=self.layerNum, callFun=showRateDetail})
    local totalRate = acLhgfVoApi:getTotalRate()

    local mIcon = G_addSp(speedBg, ccp(60, G_getH(speedBg)/2), acLhgfVoApi:getCoinPic(), {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true, scale=0.4})
    G_addLb(speedBg,ccp(80, mIcon:getPositionY()), getlocal("ac_lhgf_lbRate", {totalRate*60}), G_getLS(20, 18),{anchorCcp=ccp(0, 0.5), childNum=2})
    local mainLvCfg = acLhgfVoApi:getAcCfg("headquarter")
    local maxLv = #mainLvCfg
    
    local showRTb = {}
    -- 当前等级奖励
    local r1_common
    local r1_vip
    if curMainLv > 0 then
        r1_common = curMainLv > 0 and FormatItem(mainLvCfg[curMainLv].reward1, nil, true) or {}
        r1_vip = curMainLv > 0 and FormatItem(mainLvCfg[curMainLv].reward2, nil, true) or {}
    end
    table.insert(showRTb, {r1_common, r1_vip})
    -- 下一等级奖励
    if curMainLv < maxLv then
        local r2_common = FormatItem(mainLvCfg[curMainLv+1].reward1, nil, true)
        local r2_vip = FormatItem(mainLvCfg[curMainLv+1].reward2, nil, true)
        table.insert(showRTb, {r2_common, r2_vip})
    end

    local beginY = nodeH - 80
    local iconW = 60
    local descX = 197
    local vipFlag = acLhgfVoApi:getMaxUnlockPri() -- 特权解锁状态

    local function getLvReward(a, b, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function getCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshTopInfo()
            end
        end
        local method = nil
        if tag and tag == 1 then
            method = tag
        end
        acLhgfVoApi:getLvReward({curMainLv}, method, getCallBack)
    end

    -- 当前等级奖励领取状态 -- 0 条件不够 1 可领取 2 已领取
    local rGetFlag = acLhgfVoApi:getLvRewardFlag(curMainLv)
    for k, v in pairs(showRTb) do
        if v and next(v) then
            local descStr = k == 1 and getlocal("current_level_2") or getlocal("nextLevelStr")
            local descLb = G_addLb(self.topNode,ccp(descX, beginY), descStr, G_getLS(20, 18),{anchorCcp=ccp(0, 1), childNum=2})
            local iconY = descLb:getPositionY()-55
            -- 普通奖励
            local iconX1 = (150 - SizeOfTable(v[1])*(iconW+8) + 8)/2 + 185 + iconW/2
    
            for k1, v1 in pairs(v[1]) do
                local icon1 = G_addItem(self.topNode, self.layerNum, ccp(iconX1 + (k1-1)*(iconW+8), iconY), iconW, v1, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3,numSize=17})
                if k == 1 then
                    if rGetFlag[1] == 2 then -- 已经领过
                        local txtBg = G_addScale9Sp(self.topNode, ccp(icon1:getPositionX(), icon1:getPositionY()), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=4, opacity=180})
                        local checkSp = G_addSp(txtBg, ccp(G_getW(txtBg)/2, G_getH(txtBg)/2), "newUI_checkFlag_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
                    elseif rGetFlag[1] == 1 then
                        G_addRectFlicker3(self.topNode,5,iconW,iconW,ccp(icon1:getPositionX(), icon1:getPositionY()),3)
                    end
                end
            end
    
            -- 特权奖励
            local iconX2 = (155 - SizeOfTable(v[2])*(iconW+8) + 8)/2 + 335
    
            for k2, v2 in pairs(v[2]) do
                local icon2 = G_addItem(self.topNode, self.layerNum, ccp(iconX2 + (k2-1)*(iconW+8) + iconW/2, iconY), iconW, v2, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3,numSize=17})
                -- 光圈
                G_addSp(self.topNode, ccp(icon2:getPositionX(), icon2:getPositionY()), "ac_lhgf_frame1.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=iconW/100})
    
                -- 当前等级奖励领取状态标识
                if vipFlag > 0 then
                    if k == 1 then
                        if rGetFlag[2] == 2 then  -- 已经领过
                            local txtBg = G_addScale9Sp(self.topNode, ccp(icon2:getPositionX(), icon2:getPositionY()), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=4, opacity=180})
                            local checkSp = G_addSp(txtBg, ccp(G_getW(txtBg)/2, G_getH(txtBg)/2), "newUI_checkFlag_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
                        elseif rGetFlag[2] == 1 then
                            G_addRectFlicker3(self.topNode,5,iconW,iconW,ccp(icon2:getPositionX(), icon2:getPositionY()),3)
                        end
                    end
                else
                    local maskSp = G_addScale9Sp(self.topNode, ccp(icon2:getPositionX(), icon2:getPositionY()), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=4, opacity=180})
                    G_addSp(maskSp, getCenterPoint(maskSp), "newUI_lock2.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
                end
    
            end
            -- 线
            local lineSp = G_addSp(self.topNode, ccp(335, iconY), "ac_lhgf_line.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
            lineSp:setScaleY(60/G_getH(lineSp))
            -- 当前等级奖励领取状态标识
            if k == 1 then
                if v[1] and SizeOfTable(v[1]) > 0 then
                    if rGetFlag[1] == 1 then
                        -- 领奖
                        local touchSp1 = G_addScale9Sp(self.topNode, ccp(iconX1, beginY-55), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake((iconW+8)*SizeOfTable(v[1])-8, 60), {anchorCcp=ccp(0, 0.5), layerNum=self.layerNum, touchNum=6, callFun=getLvReward, opacity=0})
                    end
                else
                    G_addLb(self.topNode,ccp(262, iconY), getlocal("alliance_info_content"), G_getLS(20, 18),{anchorCcp=ccp(0.5, 0.5), childNum=2})
                end
    
                if v[2] and SizeOfTable(v[2]) > 0 then
                    if rGetFlag[2] == 1 then
                        -- 领奖
                        local touchSp2 = G_addScale9Sp(self.topNode, ccp(iconX2, beginY-55), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake((iconW+8)*SizeOfTable(v[2])-8, 60), {anchorCcp=ccp(0, 0.5), layerNum=self.layerNum, touchNum=6, callFun=getLvReward, tag=1, opacity=0})
                    end
                else
                    G_addLb(self.topNode,ccp(410, iconY), getlocal("alliance_info_content"), G_getLS(20, 18),{anchorCcp=ccp(0.5, 0.5), childNum=2})
                end
            end
            beginY = beginY - 100
        end
    end

    -- 大奖展示
    local superR, showLv
    local startIdx = math.max(1, curMainLv)
    for i = startIdx, maxLv, 1 do
        local tempCfg = mainLvCfg[i]
        if i >= maxLv then
            if tempCfg.show == 1 then
                superR = FormatItem(mainLvCfg[i].reward1, nil, true)[1]
                showLv = i
                do break end
            end
        else
            if i > curMainLv and tempCfg.show == 1 then
                superR = FormatItem(mainLvCfg[i].reward1, nil, true)[1]
                showLv = i
                do break end
            end
        end
    end
    local itemIconX = nodeW-73
    if superR then
        local itemIcon = G_addItem(self.topNode, self.layerNum, ccp(itemIconX, nodeH-170), 100, superR, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3})
        local lvBg = G_addSp(self.topNode, ccp(itemIcon:getPositionX(), itemIcon:getPositionY()+75), "ac_lhgf_txtBg1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})
        local lvDesc = G_addWrapLb(lvBg, getCenterPoint(lvBg), getlocal("ac_lhgf_lbLvDesc", {showLv}), G_getLS(20,16), G_getW(lvBg), {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", childNum=1})
    end

    -- 奖励查看按钮
    local function showRewardDetail()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 等级奖励详情
        local function getCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshTopInfo()
            end
        end
        acLhgfVoApi:showMainFactoryRewardSD(self.layerNum+1, getCallBack)
    end
    local btnPreview = G_addBtn(self.topNode, self.layerNum, ccp(itemIconX, 40), getlocal("alliance_list_check_info"), "ac_lhgf_btn1.png", "ac_lhgf_btn1.png", showRewardDetail, {touchNum=4, anchorCcp=ccp(0.5, 0.5), childNum=1, ftag=111, fsize=G_getLS(18, 16)})
    local btnLb = tolua.cast(btnPreview:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(255, 252, 207))
    end
end

function acLhgfDialog:addSubFactory()
    local function showSubLvUp(a, b, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function upGradeCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:updateUI()
            end
        end
        acLhgfVoApi:showSubFacUpSD(self.layerNum+1, tag, upGradeCallBack)
    end
    for i = 1, self.subFacNum, 1 do
        local touchPos = self.subFacShowInfo["f"..i].touchSpPos
        local touchSize = self.subFacShowInfo["f"..i].touchSize
        local touchSp = G_addScale9Sp(self.contentBg, touchPos, "BlackAlphaBg.png", CCRect(9, 9, 2, 2), touchSize, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=3, callFun=showSubLvUp, opacity=0, tag=i})
        self:createSubNode(i)
    end
end

function acLhgfDialog:createSubNode(fIdx)
    if self["subFacNode"..fIdx] and G_isNull(self["subFacNode"..fIdx]) == false then
        self["subFacNode"..fIdx]:removeFromParentAndCleanup(true)
        self["subFacNode"..fIdx] = nil
    end
    
    local showCfg = self.subFacShowInfo["f"..fIdx]
    local nodeW = 76
    local tempNode = CCNode:create()
    tempNode:setPosition(showCfg.nodePos)
    tempNode:setAnchorPoint(ccp(0.5, 0))
    tempNode:setContentSize(CCSizeMake(76, 89))

    -- 气泡
    local rewardStatus, per = acLhgfVoApi:getSubFactoryStatus(fIdx)
    self["nodeStatus"..fIdx] = rewardStatus
    local bubblePic = "ac_lhgf_bubble"..(rewardStatus == 2 and 2 or 0)..".png"
    local moneyPic = rewardStatus == 0 and "ac_lhgf_money1.png" or "ac_lhgf_money2.png"
    
    local function getReward(a, b, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if rewardStatus == 0 then
            G_showTipsDialog(getlocal("ac_lhgf_tips_collectNoEnough",{acLhgfVoApi:getAcCfg("minu")}))
            do return end
        end

        local function getCallBack()
            -- 飘奖励动画
            G_addOneEff(self.bgLayer, ccp(showCfg.nodePos.x-5, self.contentBg:getPositionY()-G_getH(self.contentBg)+showCfg.nodePos.y-40), 9, "ac_lhgf_getEff", {delay = 0.1, isOne=true, anchorCcp=ccp(0.5, 0), childNum=4, startIdx = 0,scale=1, isblend=false})

            self:createSubNode(tag)
        end

        acLhgfVoApi:getSubFacReward(tag, getCallBack)
    end
    local bubbleSp = G_addSp(tempNode, ccp(nodeW/2, 0), bubblePic, {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, tag=fIdx, touchNum=4, callFun=getReward})
    -- 进度条
    local barX,barY = nodeW/2, 51
    if rewardStatus ~= 2 then
        local barName1 = "ac_lhgf_barBg.png"
        local barName2 = "ac_lhgf_bar.png"
        if rewardStatus == 1 then
            barName1 = "ac_lhgf_bar.png"
            barName2 = "ac_lhgf_bar2.png"
        end
        AddProgramTimer(tempNode,ccp(barX,barY),11,12,nil,barName1,barName2,13,1,1,nil,nil, 2)
        local bubbleBar = tolua.cast(tempNode:getChildByTag(11),"CCProgressTimer")
        local barBkg = tempNode:getChildByTag(13)

        bubbleBar:setPercentage(per*100)
        bubbleBar:setRotation(-90)
        barBkg:setRotation(-90)
    end
    -- 图标、特效
    local moneySp = G_addSp(tempNode, ccp(bubbleSp:getPositionX(), bubbleSp:getPositionY()), moneyPic, {anchorCcp=ccp(0.5,0), childNum=3})
    if rewardStatus ~= 0 then
        G_addOneEff(tempNode, ccp(bubbleSp:getPositionX(), 51), 9, "ac_lhgf_bubble"..rewardStatus.."Eff", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=4, startIdx = 0,scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    -- 生产指标
    local num = acLhgfVoApi:getSubQuotaValue(fIdx)
    local quotaBg = G_addSp(bubbleSp, ccp(G_getW(bubbleSp)/2, showCfg.numBgY), "ac_lhgf_txtBg5.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    
    local iconSp = G_addSp(quotaBg, ccp(36, G_getH(quotaBg)/2), showCfg.showIcon, {anchorCcp=ccp(1,0.5), childNum=1, scale=0.55})
    G_addLb(quotaBg, ccp(iconSp:getPositionX()+10, iconSp:getPositionY()), num, G_getLS(20, 18),{anchorCcp=ccp(0, 0.5), childNum=2, fColor=showCfg.numColor})

    self["subFacNode"..fIdx] = tempNode
    self.contentBg:addChild(self["subFacNode"..fIdx], 3)
end

function acLhgfDialog:tick()
    -- 刷新时间
    local vo = acLhgfVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end

    if acLhgfVoApi:isRewardTime() == true then
        local timeStr1 = getlocal("allianceDomain_war_status_4").." "..activityVoApi:getActivityTimeStr(vo.et-86400+1, vo.et)
        if G_isNull(self.acTimeLb1) == false then
            self.acTimeLb1:setString(timeStr1)
        end
    end

    -- 刷新小工坊气泡状态
    for i = 1, self.subFacNum, 1 do
        local newStatus, per = acLhgfVoApi:getSubFactoryStatus(i)
        if self["subFacNode"..i] and self["subFacNode"..i]:getChildByTag(11) then
            local bubbleBar = tolua.cast(self["subFacNode"..i]:getChildByTag(11),"CCProgressTimer")
            bubbleBar:setPercentage(per*100)
        end

        if self["nodeStatus"..i] and newStatus ~= self["nodeStatus"..i] then
            self:createSubNode(i)
        end
    end
end

function acLhgfDialog:updateUI()
    self:refreshTopInfo()

    for i = 1, self.subFacNum, 1 do
        self:createSubNode(i)
    end
end