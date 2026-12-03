-- 活动 地心挖掘
acDxwjDialog=commonDialog:new()

function acDxwjDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.refreshTs = base.serverTime
    nc.callFunc = callFunc
    G_ap("public/acDxwj/acDxwjImages")
    G_ap("public/acBsky/acBsky")

    return nc
end

function acDxwjDialog:dispose()
    G_rp("public/acBsky/acBsky")
    G_rp("public/acDxwj/acDxwjImages")
    G_rj("public/acDxwj/ac_dxwj_mainBg.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acDxwjDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    local vo = acDxwjVoApi:getAcVo()
    -- baner
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/acDxwj/ac_dxwj_mainBg.png", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    self.bannerH = G_getH(bannerSp)
    self.costProp = acDxwjVoApi:getCostProp()
    self.boxY = G_SH-742
    self.stonePosTb = {ccp(85, G_SH-715), ccp(240, G_SH-715), ccp(395, G_SH-715), ccp(550, G_SH-715)}


    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})
    -- 时间、i
    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.et)
    local timeLabel = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH - 110), getlocal("activity_timeLabel")..": "..timeStr,20,{anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 35, timeLabel:getPositionY()), 5, "ac_dxwj_info",{touchNum=4, childNum=2, paramTb={{}, {}, {}, {acDxwjVoApi:getAcCfg("apoints")}}, scale=0.8})

    -- 能量值
    local energyBg = G_addSp(bannerSp, ccp(0, self.bannerH - 60), "ac_dxwj_eNumBg.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    local energyNum = acDxwjVoApi:getCurScore()
    self.energyLb = G_addLb(energyBg, ccp(51, G_getH(energyBg)/2), getlocal("ac_dxwj_lb_energy", {energyNum}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=ccc3(183, 247, 255)})
    
    -- 进度箱子
    local function showPro()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function getCallBack()
            local hasBoxR = acDxwjVoApi:checkHasSchReward()
            if G_checkCanRrefreshAfterRequest(self) == true then
                local hasReward = acDxwjVoApi:checkHasSchReward()
                self.boxRed:setVisible(hasReward)
            end
        end

        self:showProBox(getCallBack)
    end
    local nextBoxNeedEnergy,  maxNeed = acDxwjVoApi:getNextBoxNeedEnergy()
    local energyBox = G_addSp(bannerSp, ccp(53, energyBg:getPositionY()-123), "ac_dxwj_proBox.png", {anchorCcp=ccp(0.5, 0), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=showPro})
    self.boxRed = G_addSp(energyBox,ccp(83, 71),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    local hasR = acDxwjVoApi:checkHasSchReward()
    self.boxRed:setVisible(hasR)
    self.energyProLb = G_addLb(energyBox, ccp(G_getW(energyBox)/2, 11), getlocal("ac_redbagback_lb3", {math.min(maxNeed, energyNum), nextBoxNeedEnergy}), 18, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    -- 买钥匙
    local function btnFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 买钥匙
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        elseif tag == 2 then -- 奖励预览
            acDxwjVoApi:showRewardDialog(self.layerNum+1)
        elseif tag == 3 then -- 抽奖记录
            acDxwjVoApi:showDrawLog(self.layerNum+1)
        end
    end
    if base.tjlb ~= 0 then
        local btnBuy = G_addBtn(bannerSp, self.layerNum, ccp(60, self.bannerH-428), "", "ac_dxwj_btnBuy.png", "ac_dxwj_btnBuy.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=1})
        G_addWrapLb(btnBuy, ccp(G_getW(btnBuy)/2, 13), getlocal("ac_dxwj_lb_buy"), G_getLS(18, 16), G_getW(btnBuy), {anchorCcp=ccp(0.5, 0.5),lbType="center"})    
    end

    local rightBtnX = G_getW(bannerSp) - 42
    local beginY = self.bannerH - 110
    -- 奖励预览
    local btnPre, menuPre = G_addBtn(bannerSp, self.layerNum, ccp(rightBtnX, beginY), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=2})
    -- 抽奖记录
    G_addBtn(bannerSp, self.layerNum, ccp(rightBtnX, beginY - 82), "", "adj_icon_record.png", "adj_icon_record.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=3})

    -- 凿子道具数量
    local pNumBg = G_addSp(bannerSp, ccp(G_getW(bannerSp)/2, self.bannerH-535), "ac_dxwj_numBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local pNum = acDxwjVoApi:getPropNum(self.costProp.key)
    self.pNumLb = G_addLb(pNumBg, getCenterPoint(pNumBg), pNum,20,{anchorCcp=ccp(0.5,0.5), childNum=2, fColor=G_ColorGreenNew})
    G_addItem(pNumBg,self.layerNum,ccp(0, G_getH(pNumBg)/2),40,self.costProp,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5),childNum=3})
    -- 箱子
    local maxBoxNum = acDxwjVoApi:getAcCfg("boxNum")
    for i = 1, maxBoxNum, 1 do
        self:addBoxContent(i)
    end
    self:refreshBtn()
end

function acDxwjDialog:showProBox(refreshFunc)
    G_ap("public/acLzjs/acLzjsImages")
    local touchBg
    local function removeBg()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        touchBg:removeFromParentAndCleanup(true)
        touchBg = nil

        G_rp("public/acLzjs/acLzjsImages")
        G_rj("public/acDxwj/ac_dxwj_energyBg.png")
    end
    touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, touchNum=7, callFun=removeBg, opacity=180})

    -- 进度条背景
    local barBg = G_addSp_noPlist(touchBg, "public/acDxwj/ac_dxwj_energyBg.png", ccp(G_SW*0.5, G_SH*0.5), {anchorCcp=ccp(0.5, 0.5), childNum=0, layerNum=self.layerNum, touchNum=8})

    -- 进度条
    local schCfg = acDxwjVoApi:getAcCfg("heart")
    local stageNum = #schCfg
    local energyValue = acDxwjVoApi:getCurScore()
    local minValue,maxValue = 0, schCfg[stageNum].num

    local function gerNexNum(i)
        if i < 1 then
            return 0
        end
        return schCfg[i].num
    end
     
    local function getPer()
        local pW=100/stageNum
        local per=0
        for i=1,stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if energyValue>=curNum then
                per=per+pW
            else
                per=per+(energyValue-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local percent = getPer()
    if energyValue >= maxValue then
        percent = 1
    elseif energyValue > minValue then
        percent = percent/100
    end
     
    local barX,barY = G_getW(barBg)/2, G_getH(barBg) - 98
    local barScaleX = 1.0
    local barName1 = "ac_dxwj_proBg.png"
    local barName2 = "ac_dxwj_pro.png"
    AddProgramTimer(barBg,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local rechargeBar = tolua.cast(barBg:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)

    local barBkg = barBg:getChildByTag(13)
     
    local function showRewardFun(p1, p2, tag)
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {schCfg[tag].r}, getlocal("ac_jjhd_award"))
    end
    
    local eachBoxInterval = G_getW(barBkg)/stageNum
    local nodeY = barY - 40

    local boxNodeTb = {}
    local function refreshBoxNode(i)
        if boxNodeTb[i] and G_isNull(boxNodeTb[i]) == false then
            boxNodeTb[i]:removeFromParentAndCleanup(true)
            boxNodeTb[i] = nil
        end

        local nodeX = (i - 1) * eachBoxInterval + eachBoxInterval + 23
        local nodeW = 50

        local tempNode = CCNode:create()
        tempNode:setAnchorPoint(ccp(0.5, 0.5))
        tempNode:setPosition(ccp(nodeX, nodeY))
        tempNode:setContentSize(CCSizeMake(50, 1))


        local singleCfg = schCfg[i]
        local need = singleCfg.num
        -- 某个进度奖励的领取状态 
        local status = acDxwjVoApi:getBoxStatus(i) -- 0 进度不够 1 可领取 2 已领取
     
        local boxPic="ac_lzjs_box.png"
        if status == 2 then
            boxPic="ac_lzjs_boxOpend.png" 
        end

        -- 领取充值进度奖励
        local function drawFun(p1, p2, tag)
            local function getCallback(fn, data)
                if G_checkCanRrefreshAfterRequest(self) == true then
                    if refreshFunc then
                        refreshFunc()
                    end

                    refreshBoxNode(tag)

                    local pNum = acDxwjVoApi:getPropNum(self.costProp.key)
                    -- 道具数量
                    if self.pNumLb and G_isNull(self.pNumLb) == false then
                        self.pNumLb:setString(pNum)
                    end
                    self:updateUI()

                end
            end
            acDxwjVoApi:scoreReward(tag, getCallback)
        end
     
        local btn = nil
        if need > energyValue or status == 2 then
            btn = G_addSp(tempNode, ccp(nodeW/2, 0), boxPic, {anchorCcp=ccp(0.5, 0.5), callFun = showRewardFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum=9, scale=0.65})
        else
            btn = G_addSp(tempNode, ccp(nodeW/2, 0), boxPic, {anchorCcp=ccp(0.5, 0.5), callFun = drawFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum=9, scale=0.65})
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp:setAnchorPoint(ccp(0.5,0.5))
	        lightSp:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp, -2)
            lightSp:setScale(0.5)

            local lightSp2 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp2:setAnchorPoint(ccp(0.5,0.5))
	        lightSp2:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp2, -1)
            lightSp2:setScale(0.5)
            local rotate = CCRotateBy:create(2, 360)
            lightSp2:runAction(CCRepeatForever:create(rotate))
        end

        -- 需要数量
        local numLb = G_addLb(tempNode, ccp(nodeW/2, 70), need, 18, {fColor=fColor, anchorCcp=ccp(0.5,0.5), childNum = 6})
        numLb:setColor(need > energyValue and ccc3(145, 142, 137) or ccc3(251, 231, 126))

        -- dot
        G_addSp(tempNode, ccp(nodeW/2, 43), status == 0 and "ac_dxwj_dot0.png" or "ac_dxwj_dot1.png", {anchorCcp=ccp(0.5, 0.5)})

        barBg:addChild(tempNode, 2)
        boxNodeTb[i] = tempNode
    end
    for i=1, stageNum do -- 充值进度
        refreshBoxNode(i)
    end
end

function acDxwjDialog:addBoxContent(i)
    if self["boxNode"..i] and G_isNull(self["boxNode"..i]) == false then
		self["boxNode"..i]:removeFromParentAndCleanup(true)
		self["boxNode"..i] = nil
	end
	self["boxNode"..i] = CCNode:create()
	self["boxNode"..i]:setAnchorPoint(ccp(0.5,0.5))
    self["boxNode"..i]:setPosition(ccp(G_SW/2, G_SH/2))
    self["boxNode"..i]:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self["boxNode"..i], 4)

    local boxInfo = acDxwjVoApi:getBoxData()

    local ownPNum = acDxwjVoApi:getPropNum(self.costProp.key)

    local bgX = self.stonePosTb[i].x
    local fadeOutList = {}
    local boxBg
    local maxBoxNum = acDxwjVoApi:getAcCfg("boxNum")
    local btnRemove
    local btnOpen, openMenu
    local function refreshFunc()
        local bInfo = acDxwjVoApi:getBoxData()
        local own = acDxwjVoApi:getPropNum(self.costProp.key)
        self:refreshEnergy()
        for idx = 1, maxBoxNum, 1 do
            if idx ~= i and self["boxPNumLb"..idx] and bInfo[idx] and next(bInfo[idx]) then
                local cost = bInfo[idx].cost
                self["boxPNumLb"..idx]:setColor(own < cost and G_ColorRed or G_ColorWhite)
            end
        end
        local function removeNode()
            if self["boxNode"..i] and G_isNull(self["boxNode"..i]) == false then
                self["boxNode"..i]:removeFromParentAndCleanup(true)
                self["boxNode"..i] = nil
            end
            self:addBoxContent(i)
        end

        for k, v in pairs(fadeOutList) do
            local seq = {CCDelayTime:create(0.2), CCFadeOut:create(0.8)}
            if k == #fadeOutList then
                table.insert(seq, CCCallFunc:create(removeNode))
            end
            v:runAction(G_getActionSequence(seq))
        end

        local playTb={9,8,7,6,5,4,3,2,1,0}
        G_addOneEff(self["boxNode"..i], ccp(bgX, self.boxY), 10, "ac_dxwj_effShow", {childNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE},playTb=playTb,delay=0.1,isOne=true})
    end

    -- 箱子操作
    local function removeBox(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local boxIndex = tag - 1000
        
        local function onConfirm()
            if btnRemove then
                btnRemove:setEnabled(false)
            end
            if btnOpen then
                btnOpen:setEnabled(false)
            end

            acDxwjVoApi:openRewardBox(nil, boxIndex, refreshFunc)
        end
        local tipStr = getlocal("ac_dxwj_tips_removeBox")
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
    end

    local function openBox(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local o = acDxwjVoApi:getPropNum(self.costProp.key)
        local costPNum = boxInfo[tag].cost
        if o < costPNum then
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {self.costProp.name}))
            do return end
        end

        acDxwjVoApi:openRewardBox(1, tag, refreshFunc)
    end


    if boxInfo[i] and next(boxInfo[i]) then
        local info = boxInfo[i]
        -- 箱子背景
        local bid = info.b
        boxBg = G_addSp(self["boxNode"..i], ccp(bgX, self.boxY), "ac_dxwj_boxBg_"..bid..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
        table.insert(fadeOutList, boxBg)
        -- 折扣比例
        local discount = info.dis
        local disBg = G_addSp(boxBg, ccp(-2, G_getH(boxBg)+2), "ac_dxwj_rateBg.png", {anchorCcp=ccp(0, 1), childNum=3, noTouch=true})
        local disLb = G_addLb(disBg, ccp(7, G_getH(disBg)/2), getlocal("ac_ghost_lb3", {discount*100}), 18, {anchorCcp=ccp(0,0.5), childNum=1})

        table.insert(fadeOutList, disBg)
        table.insert(fadeOutList, disLb)
        -- 道具图标、名字
        local propInfo = FormatItem(info.c)[1]
        local iconWidth = 80
        local itemIcon,scale,numLabel,iconBg = G_addItem(boxBg,self.layerNum,ccp(G_getW(boxBg)/2, G_getH(boxBg)-75),iconWidth,propInfo,{isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=1})
        -- local nameLb = G_addWrapLb(boxBg, ccp(G_getW(boxBg)/2, itemIcon:getPositionY()-iconWidth/2-5), propInfo.name, G_getLS(16, 16), G_getW(boxBg), {anchorCcp=ccp(0.5, 1), childNum=2,lbType="center"})
        table.insert(fadeOutList, itemIcon)
        table.insert(fadeOutList, iconBg)
        -- table.insert(fadeOutList, nameLb)
        -- 开启
        btnOpen, openMenu = G_addBtn(boxBg, self.layerNum, ccp(G_getW(boxBg)/2, 27), "", "ac_dxwj_btn.png", "ac_dxwj_btn.png", openBox, {anchorCcp=ccp(0.5, 0.5), touchNum=5, tag=i})

        local needNum = info.cost
        local nodeW = 0
        local iconSize = 40
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btnOpen:addChild(costNode, 3)

        local costItemIcon = G_getItemIcon(self.costProp, iconSize, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
        costItemIcon:setAnchorPoint(ccp(0, 0.5))
        costItemIcon:setPosition(ccp(nodeW, 0))
        costNode:addChild(costItemIcon, 1)
        nodeW = nodeW + iconSize
        local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), needNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(ownNumLb)

        if ownPNum < needNum then
            ownNumLb:setColor(G_ColorRed)
        end
        self["boxPNumLb"..i] = ownNumLb
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(btnOpen)/2, G_getH(btnOpen)/2))

        table.insert(fadeOutList, btnOpen)
        table.insert(fadeOutList, costItemIcon)
        table.insert(fadeOutList, ownNumLb)
        -- 删除
        btnRemove = G_addBtn(boxBg, self.layerNum, ccp(G_getW(boxBg), G_getH(boxBg)+2), "", "ac_dxwj_boxRemove.png", "ac_dxwj_boxRemove.png", removeBox, {anchorCcp=ccp(1, 1), touchNum=5, tag=1000+i, childNum=4})
        table.insert(fadeOutList, btnRemove)
    else -- 空位置
        local boxBg = G_addSp(self["boxNode"..i], ccp(bgX, self.boxY), "ac_dxwj_boxBg0.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
        local lbBg = G_addSp(boxBg, getCenterPoint(boxBg), "newUI_label_blackBg1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})
        G_addWrapLb(lbBg, getCenterPoint(lbBg), getlocal("kingBattle_scheduleWait"), G_getLS(18, 16), G_getW(boxBg), {anchorCcp=ccp(0.5, 0.5),lbType="center"})
    end


    -- local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=boxOperate})

end

function acDxwjDialog:refreshBtn()
	if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.btnNode:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self.btnNode, 4)

    local drawTimes = acDxwjVoApi:getDrawTime()
    local btnY = G_is5x(198, 70)
    local function drawFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local num = drawTimes[tag]
        local costItem, freeLeft = acDxwjVoApi:getDrawCost(num)
        -- 当前拥有的没开的箱子个数
        local unOpenBoxInfo = acDxwjVoApi:getBoxData()
        local curBoxNum = acDxwjVoApi:getUnopenBoxNum()

        local function drawCallBack(retData)
            if costItem and costItem.num > 0 then
                playerVoApi:setGems(playerVoApi:getGems() - costItem.num)
            end
            self:refreshEnergy()
            -- 抽奖动画
            self:showDrawEff(unOpenBoxInfo, retData)
        end

        local function realDraw(free, time)
            acDxwjVoApi:draw(free, time, drawCallBack)
        end

        local function drawFunc()
            if num == 1 and freeLeft > 0 then
                realDraw(1, num)
                do return end
            end
    
            local function confirmFunc()
                realDraw(nil, num)
            end
            local tipStr = getlocal("ac_bsjzzz_lb17", {costItem.num})
            G_checkGem(costItem.num,tipStr,self.layerNum+1, confirmFunc)
        end

        if curBoxNum >= acDxwjVoApi:getAcCfg("boxNum") then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),drawFunc,getlocal("dialog_title_prompt"),getlocal("ac_dxwj_tips_boxFull"),nil,self.layerNum+1)
        else
            drawFunc()
        end
    end
    for i = 1, 2, 1 do
        local time = drawTimes[i]
        local btnX = i == 1 and (G_SW/2 - 113) or (G_SW/2 + 113)
        local btnPic = i == 1 and "newUI_btn4.png" or "newUI_btn5.png"
        local cost, free = acDxwjVoApi:getDrawCost(time)
        local ownNum = playerVoApi:getGems()
        local iconSize = 35

        local btnDraw = G_addBtn(self.btnNode, self.layerNum, ccp(btnX, btnY), getlocal("ac_dxwj_lb_draw", {time}), btnPic, btnPic, drawFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=i})

        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btnDraw:addChild(costNode, 3)

        if free > 0 and i == 1 then
            local lbFree = G_addLb(costNode, ccp(nodeW, 0), getlocal("daily_lotto_tip_2"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
            nodeW = nodeW + G_getW(lbFree)
        else
            local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(ownNum), cost.num})
            -- 代币图标
            local drawItemIcon = G_getItemIcon(cost, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
            drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            drawItemIcon:setAnchorPoint(ccp(0, 0.5))
            drawItemIcon:setPosition(ccp(nodeW, 0))
            costNode:addChild(drawItemIcon, 1)
            nodeW = nodeW + iconSize
            -- 代币拥有数量
            local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + G_getW(ownNumLb)

            if ownNum < cost.num then
                ownNumLb:setColor(G_ColorRed)
            end
        end
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(btnDraw)/2, 70))

    end

end

function acDxwjDialog:showRewardTips(rData)
    if self.rewardLayer and G_isNull(self.rewardLayer) == false then
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
    self.rewardLayer = CCLayer:create()
    self.rewardLayer:setAnchorPoint(ccp(0,0))
    self.rewardLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.rewardLayer, 12)

    local function bgTouch()
        if self.rewardLayer and G_isNull(self.rewardLayer) == false then
            self.rewardLayer:removeFromParentAndCleanup(true)
            self.rewardLayer = nil
        end
        self:updateUI()
    end
    local effBg = G_addScale9Sp(self.rewardLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=165, touchNum=8, layerNum=self.layerNum, callFun=bgTouch})

    local rBg = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    local bw=G_getW(rBg)
    local bh=G_getH(rBg)

    local sx=G_SW*0.5
    local sy=bh-25
    G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(32,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10, fColor=ccc3(255, 252, 223)})

    local rNum = SizeOfTable(rData)
    local iconW=100
    local iconBeginY=bh-150
    local iconInterval=10
    local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)
    local eachLineNum = 5
    local interVertical = 10

    if rNum > 5 then
        iconW = 80
        iconInterval = 30
        iconBeginY=bh-105

        interVertical = 40
        sxIcon=G_getCenterSx(bw, iconW, 5, iconInterval)
    end

    for k, v in pairs(rData) do
        local showIcon, iconScale = G_getItemIcon(v, iconW, true, self.layerNum, nil, nil, nil, nil, nil, true)
        showIcon:setAnchorPoint(ccp(0.5, 0.5))
        local iconX = sxIcon+(k-1)*(iconW+iconInterval)
        local iconY = iconBeginY
        if rNum > 5 then
            local numRemainder = k%eachLineNum
            local numQuotient = math.ceil(k/eachLineNum)
            if numRemainder == 0 then
                numRemainder = 5
            end
            iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
            iconY = iconBeginY - (numQuotient - 1) * (interVertical+iconW)
        end
        showIcon:setPosition(ccp(iconX, iconY))
        showIcon:setTouchPriority(-(self.layerNum-1)*20-9)        
        rBg:addChild(showIcon, 1)
    end

    G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
end

function acDxwjDialog:showDrawEff(boxData, sData)
    local rData = sData.reward

    local showTb = {} -- 需要展示箱子的空位置
    for i = 1, 4, 1 do
        if boxData[i] == nil or next(boxData[i]) == nil then
            table.insert(showTb, i)
        end
    end
    local beginShowIdx = 1

    local rewards = {}
    for k, v in pairs(rData) do
        if v[1] and next(v[1]) then
            table.insert(rewards, FormatItem(v[1])[1])
        end
    end
    FormatItem2(rewards, true, false, nil, nil, nil, true)

    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 11)

    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        self:showRewardTips(rewards)
    end
    local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0, touchNum=8, layerNum=self.layerNum, callFun=bgTouch})

    -- 挖掘glow
    local showDelay = 0
    for k, v in pairs(rData) do
        local rCommon = FormatItem(v[1])[1]
        local bid
        if v[2] and next(v[2]) then
            bid = v[2][1].b
        end
        -- 普通道具的动画
        local digGlowSp1 = G_addSp(effBg, ccp(G_SW/2, G_SH - 375), "ac_dxwj_effGlow0.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
        digGlowSp1:setVisible(false)
        G_setBlendFunc(digGlowSp1, GL_SRC_ALPHA, GL_ONE)

        local function showDigGlow1()
            digGlowSp1:setVisible(true)
        end
        local function removeDigGlow1()
            if digGlowSp1 then
                digGlowSp1:removeFromParentAndCleanup(true)
                digGlowSp1 = nil
            end
        end
        local function showRewardIcon()
            local iconSp = G_addSp(effBg, ccp(G_SW/2, G_SH - 400), rCommon.pic, {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
            iconSp:setOpacity(0)
            iconSp:setScale(0)
            local showSpawn = G_getActionSpawn({CCMoveTo:create(0.3,ccp(G_SW/2, G_SH - 360)), CCFadeIn:create(0.3), CCScaleTo:create(0.3, 1)})
            local function removeIcon()
                iconSp:removeFromParentAndCleanup(true)
                iconSp = nil

                if bid == nil and k == #rData then
                    bgTouch()
                end
            end
            iconSp:runAction(G_getActionSequence({showSpawn, CCMoveTo:create(0.4, ccp(G_SW/2, G_SH - 375)), CCFadeOut:create(0.5), CCCallFunc:create(removeIcon)}))
        end

        local showSeq1 = G_getImageSequenceAnimate("ac_dxwj_effGlow",0,7,0.1)
        local showSeq2 = G_getImageSequenceAnimate("ac_dxwj_effGlow",8,11,0.1)

        digGlowSp1:runAction(G_getActionSequence({CCDelayTime:create(showDelay), CCCallFunc:create(showDigGlow1), showSeq1, CCCallFunc:create(showRewardIcon), showSeq2, CCCallFunc:create(removeDigGlow1)}))

        if bid and beginShowIdx <= #showTb then -- 箱子奖励
            local digGlowSp2 = G_addSp(effBg, ccp(G_SW/2, G_SH - 375), "ac_dxwj_effGlow0.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
            digGlowSp2:setVisible(false)
            G_setBlendFunc(digGlowSp2, GL_SRC_ALPHA, GL_ONE)
            local function showDigGlow2()
                digGlowSp2:setVisible(true)
            end
            local function removeDigGlow2()
                if digGlowSp2 then
                    digGlowSp2:removeFromParentAndCleanup(true)
                    digGlowSp2 = nil
                end
            end
            local function showBoxItem()
                local boxFrame
                -- 添加道具图标
                local function addPropIcon()
                    self:addBoxContent(showTb[beginShowIdx])
                    boxFrame:removeFromParentAndCleanup(true)
                    beginShowIdx = beginShowIdx + 1
            
                    if k == #rData then
                        bgTouch()
                    end
                end
                -- 道具框渐显
                boxFrame = G_addSp(effBg, ccp(self.stonePosTb[showTb[beginShowIdx]].x, self.boxY), "ac_dxwj_boxBg_"..bid..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
                boxFrame:setOpacity(0)
                boxFrame:runAction(G_getActionSequence({CCFadeIn:create(0.6), CCCallFunc:create(addPropIcon)}))
                -- 出现动画
                G_addOneEff(effBg,ccp(boxFrame:getPositionX(), boxFrame:getPositionY()),9,"ac_dxwj_effShow",{blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=2,startIdx=0,isblend=true,delay=0.1,isOne=true})
            end
            local function showStone()
                local stoneSp = G_addSp(effBg, ccp(G_SW/2, G_SH - 400), "ac_dxwj_stone.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
                stoneSp:setOpacity(0)
                stoneSp:setScale(0)
                local showSpawn = G_getActionSpawn({CCMoveTo:create(0.3,ccp(G_SW/2, G_SH - 360)), CCFadeIn:create(0.3), CCScaleTo:create(0.3, 1)})
                local function removeStone()
                    stoneSp:removeFromParentAndCleanup(true)
                    stoneSp = nil

                    showBoxItem()
                end
                stoneSp:runAction(G_getActionSequence({showSpawn, CCMoveTo:create(0.1, ccp(G_SW/2, G_SH - 360)), CCMoveTo:create(0.5, self.stonePosTb[showTb[beginShowIdx]]), CCCallFunc:create(removeStone)}))
            end
            local showSeq3 = G_getImageSequenceAnimate("ac_dxwj_effGlow",0,7,0.1)
            local showSeq4 = G_getImageSequenceAnimate("ac_dxwj_effGlow",8,11,0.1)
    
            digGlowSp2:runAction(G_getActionSequence({CCDelayTime:create(showDelay+1.2), CCCallFunc:create(showDigGlow2), showSeq3, CCCallFunc:create(showStone), showSeq4, CCCallFunc:create(removeDigGlow2)}))
    
        end
        showDelay = showDelay + (bid == nil and 1.2 or 3.1)
    end
end

function acDxwjDialog:tick()
    local acVo = acDxwjVoApi:getAcVo()
    if acVo == nil or activityVoApi:isStart(acVo) == false then
        self:close()
        do return end
    end

    -- 跨天刷新
    if acDxwjVoApi:isToday() == false and G_isToday(self.refreshTs) == false then
        self:refreshBtn()
        self.refreshTs = base.serverTime
    end
end

function acDxwjDialog:refreshEnergy()
    local energyNum = acDxwjVoApi:getCurScore()
    local hasReward = acDxwjVoApi:checkHasSchReward()
    local nextNeed,  max = acDxwjVoApi:getNextBoxNeedEnergy()
    local pNum = acDxwjVoApi:getPropNum(self.costProp.key)

    if G_checkCanRrefreshAfterRequest(self) == true then
        -- 能量总值
        if self.energyLb and G_isNull(self.energyLb) == false then
            self.energyLb:setString(getlocal("ac_dxwj_lb_energy", {energyNum}))
        end
        -- 箱子按钮上的能量进度、红点
        if self.boxRed and G_isNull(self.boxRed) == false then
            self.boxRed:setVisible(hasReward)
        end
        if self.energyProLb and G_isNull(self.energyProLb) == false then
            self.energyProLb:setString(getlocal("ac_redbagback_lb3", {math.min(max, energyNum), nextNeed}))
        end
        -- 道具数量
        if self.pNumLb and G_isNull(self.pNumLb) == false then
            self.pNumLb:setString(pNum)
        end
        -- 抽奖按钮
        self:refreshBtn()
    end

end

function acDxwjDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        -- 宝箱节点
        local maxBoxNum = acDxwjVoApi:getAcCfg("boxNum")
        for i = 1, maxBoxNum, 1 do
            if self["boxNode"..i] and G_isNull(self["boxNode"..i]) == false then
                self["boxNode"..i]:stopAllActions()
            end
            self:addBoxContent(i)
        end
    end
end