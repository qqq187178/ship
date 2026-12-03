-- 异星转换器 页签一：抽奖
acYxzhqTab1=commonDialog:new()

function acYxzhqTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acYxzhqTab1:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acYxzhqTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.botBtnY = G_SH-(G_SH-265.5)

    -- banner
    self.topBg = G_addSp_noPlist(self.bgLayer, "public/acYxzhq/acYxzhq_bkg1.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    local sy=G_SH-185

    -- 活动时间
    local vo=acYxzhqVoApi:getAcVo()
    local timeStr1 = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." "..timeStr1, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 35, sy), 3, "ac_yxzhq_info", {childNum=1, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {rankNeed}}})

    local function btnFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 奖励预览
            acYxzhqVoApi:showRewardDialog(self.layerNum+1)
        elseif tag == 2 then -- 抽奖记录
            acYxzhqVoApi:showDrawLog(self.layerNum+1)
        elseif tag == 3 then -- 特权按钮
            local function callBack() -- 领特权奖励之后的回调
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                    local flag, rFlag = acYxzhqVoApi:getPriUnlockFlag()
                    self.redPoint_pri:setVisible(flag==1 and rFlag == 0)
                    self:refreshBtnNode()
                end
            end
            acYxzhqVoApi:showPriDialog(self.layerNum+1, callBack)
        end
    end
    local btnY = G_SH-255
    -- 奖励预览
    G_addBtn(self.bgLayer, self.layerNum, ccp(42, btnY), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2, tag=1})
    -- 抽奖记录
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-42, btnY), "", "adj_icon_record.png", "adj_icon_record.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2, tag=2})
    -- 直购
    local btnPri = G_addBtn(self.bgLayer, self.layerNum, ccp(45, self.botBtnY), "", "ac_yxzhq_btnPri.png", "ac_yxzhq_btnPri.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2, tag=3})
    self.redPoint_pri = G_addSp(btnPri,ccp(G_getW(btnPri)-5, G_getH(btnPri)-5),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=6})
    local flag, rFlag = acYxzhqVoApi:getPriUnlockFlag()
    self.redPoint_pri:setVisible(flag==1 and rFlag == 0)

    self:initTableView()

    return self.bgLayer
end

function acYxzhqTab1:initTableView()
    -- 展示的异星武器
    local showPos = {
        ccp(534.5, 757.5), ccp(391.5, 822.5), ccp(248.5, 822.5), ccp(105.5, 757.5), ccp(527.5, 562.5), ccp(396.5, 628.5), ccp(245.5, 628.5), ccp(114.5, 562.5)
    }
    local showFormat = FormatItem(acYxzhqVoApi:getAcCfg("show"), nil, true)
    local iconW = 70
    for k, v in pairs(showFormat) do
        local wBg = G_addSp(self.bgLayer, ccp(showPos[k].x, G_SH - (1136-showPos[k].y)), "ac_yxzhq_weaponBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=5})
        local wIcon = G_addItem(wBg, self.layerNum, getCenterPoint(wBg), iconW, v, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=false, isNoBg=true})

        local movePos = ccp(showPos[k].x, G_SH - (1136-showPos[k].y) + 5)
        wBg:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(math.random(10, 50)*0.01), CCMoveTo:create(0.5, movePos),CCMoveTo:create(0.5, ccp(showPos[k].x, G_SH - (1136-showPos[k].y)))})))
    end

    self.tenSelectFlag = acYxzhqVoApi:getMulFlag() -- 0 没勾选 1 勾选了
    self.drawTimeCfg = acYxzhqVoApi:getAcCfg("stime")
    self.drawCostOne = acYxzhqVoApi:getDrawCostt()

    if self.tenSelectFlag == 2 then -- 判断道具够不够
        local costFormat = FormatItem(self.drawCostOne, nil, true, self.drawTimeCfg[2])

        local isEnough = true
        local function getNumCallBack(numTb)
            for k, v in pairs(numTb) do
                if v < costFormat[k].num then
                    isEnough = false
                    do break end
                end
            end
        end
        G_getModuleNumByItemId(costFormat,getNumCallBack)

        if isEnough == false then
            self.tenSelectFlag = 1
        end
    end

    -- 抽奖按钮
    self:refreshBtnNode()

end

function acYxzhqTab1:refreshBtnNode()
    if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.btnNode:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self.btnNode, 4)

    local btnX = 320.5

    -- 十倍勾选框的勾选状态
    local function selectFunc(a, b, tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local tempFlag
        if self.tenSelectFlag == 1 then
            tempFlag = 2
        elseif self.tenSelectFlag == 2 then
            tempFlag = 1
        end
        self.tenSelectFlag = tempFlag

        acYxzhqVoApi:setMulFlag(tempFlag)

        self:refreshBtnNode()
    end
    local touchSp = G_addSp(self.btnNode, ccp(462, self.botBtnY), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), callFun=selectFunc, layerNum=self.layerNum, touchNum=3, childNum=2, scale=0.8})
    if self.tenSelectFlag == 2 then -- 选中的
        G_addSp(touchSp, getCenterPoint(touchSp), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5)})
        touchSp:setOpacity(0)
    else
        touchSp:setOpacity(255)         
    end
    local descLb = G_addLb(self.btnNode, ccp(touchSp:getPositionX()+25, self.botBtnY), getlocal("ac_xyzhq_lb_selDesc", {self.drawTimeCfg[2]}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
    -- 抽奖按钮
    local function drawFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local num = self.drawTimeCfg[self.tenSelectFlag]
        local costFormat = FormatItem(self.drawCostOne, nil, true, num)
        local leftDrawNum = acYxzhqVoApi:getLeftDrawNum()
        if leftDrawNum < num then -- 剩余抽奖次数不足
            G_showTipsDialog(getlocal("ac_yxzhq_tips_noTime"))
            do return end
        end

        local isEnough = true
        local itemIdx
        local function getNumCallBack(numTb)
            for k, v in pairs(numTb) do
                if v < costFormat[k].num then
                    isEnough = false
                    itemIdx = k
                    do break end
                end
            end
        end
        G_getModuleNumByItemId(costFormat,getNumCallBack)

        if isEnough == false and itemIdx then
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {costFormat[itemIdx].name}))
            do return end
        end

        local function drawCallBack(retData)
            -- 更新道具数量
            for k, v in pairs(costFormat) do
                if v.num > 0 then
                    G_addPlayerAward(v.type,v.key,v.id,(-1)*v.num)
                end
            end


            local function effEndFunc()
                -- 抽奖结果展示
                self:showRewardPanel(retData)
    
                self:refreshBtnNode()
            end
            
            self:showDrawEff(retData, effEndFunc)
        end

        local function realDraw(time)
            acYxzhqVoApi:draw(time, drawCallBack)
        end

        -- 消耗提示        
        -- local function confirmFunc()
        --     realDraw(nil, num)
        -- end
        -- local tipStr = getlocal("ac_bsjzzz_lb17", {costItem.num})
        -- G_checkGem(costItem.num,tipStr,self.layerNum+1, confirmFunc)
        realDraw(num)

    end
    local btnDraw = G_addBtn(self.btnNode, self.layerNum, ccp(btnX, self.botBtnY), getlocal("ac_xyzhq_lb_btnDraw"), "ac_yxzhq_btnChange.png", "ac_yxzhq_btnChange.png", drawFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3, ftag=111})
    local shadowSp = G_addSp(self.btnNode, ccp(btnX+5.5, self.botBtnY-47.5), "ac_yxzhq_btnShadow.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    local btnLb = tolua.cast(btnDraw:getChildByTag(111),"CCLabelTTF")
    btnLb:setColor(ccc3(66, 26, 0))

    -- 抽奖消耗
    local drawNum = self.drawTimeCfg[self.tenSelectFlag]
    local costData = FormatItem(self.drawCostOne, nil, true, drawNum)

    local nodeW = 0
    local costNode = CCNode:create()
    costNode:setAnchorPoint(ccp(0.5,0.5))
    btnDraw:addChild(costNode, 3)
    local iw = 40

    local function getNumCallBack(numTb)
        for k, v in pairs(numTb) do
            local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(v), costData[k].num})
            local costItemIcon = G_addItem(costNode, self.layerNum, ccp(nodeW, 0), iw, costData[k], {anchorCcp=ccp(0,0.5),touchNum=2,isNoBg=true})
            nodeW = nodeW + iw +5
            local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + G_getW(ownNumLb) + (k < #costData and 10 or 0)
            if v < costData[k].num then
                ownNumLb:setColor(G_ColorRed)
            end
        end
    end
    G_getModuleNumByItemId(costData,getNumCallBack)


    costNode:setContentSize(CCSizeMake(nodeW,1))
    costNode:setPosition(ccp(G_getW(btnDraw)/2, 100))

    -- 剩余抽奖次数
    local lNum, total = acYxzhqVoApi:getLeftDrawNum()
    G_addLb(btnDraw, ccp(G_getW(btnDraw)/2, -25), getlocal("ac_xyzhq_lb_leftNum1", {lNum, total}), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=ccc3(227, 139, 105)})
end

function acYxzhqTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        self:refreshBtnNode()
        if self.redPoint_pri and G_isNull(self.redPoint_pri) == false then
            local flag, rFlag = acYxzhqVoApi:getPriUnlockFlag()
            self.redPoint_pri:setVisible(flag==1 and rFlag == 0)
        end
    end
end

function acYxzhqTab1:showRewardPanel(retData)
    local drawInfo = retData.clintres
    -- 奖励
    local rewards = {}
    for k, v in pairs(drawInfo[2]) do
        if next(v) then
            table.insert(rewards, FormatItem(v)[1])
        end
    end

    FormatItem2(rewards, true, false, nil, nil, nil, true)
    local drawNum = #drawInfo[2]

    if self.drawBkg then
        self.drawBkg:removeFromParentAndCleanup(true)
        self.drawBkg = nil
    end
    self.drawBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=30, layerNum=self.layerNum, touchNum=10, callFun=function()
            if self.drawBkg then
                self.drawBkg:removeFromParentAndCleanup(true)
                self.drawBkg = nil
            end
        end})
    local iw = 100
    local iconInterval = 20
    local tempRNum = math.min(5, #rewards)

    local rBg = G_addSp(self.drawBkg, ccp(G_SW*0.5, G_SH*0.5+168), "ac_jlby_bkg4.png", {anchorCcp=ccp(0.5, 0.5), childNum=0})
    local rTilteLb = G_addLb(rBg, ccp(G_getW(rBg)*0.5, G_getH(rBg)-92), getlocal("ac_xyzhq_lb_drawResult"), G_getLS(30,20), {anchorCcp=ccp(0.5, 0.5)})
    local beginX = drawNum == 1 and G_SW*0.5 or ((G_getW(rBg) - (iw+iconInterval)*tempRNum + iconInterval)/2 + iw/2)

    for i = 1, #rewards, 1 do
        local iconX = beginX + (i-1)%tempRNum * (iconInterval+iw)
        local iconY = i > 5 and G_getH(rBg)-285 or G_getH(rBg)-170
        if drawNum <= 1 then
            iconY = G_getH(rBg)-220
        end
        G_addItem(rBg, self.layerNum, ccp(iconX, iconY), iw, rewards[i], {anchorCcp=ccp(0.5,0.5),touchNum=2,isShowNum=true})
    end
end

-- 抽奖动画
function acYxzhqTab1:showDrawEff(retData, effEndCallBack)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 4)

    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        if effEndCallBack then
            effEndCallBack()
        end
    end
    -- 光圈
    local circleSp = G_addSp(self.effLayer, ccp(G_SW/2, G_SH - 465), "ac_yxzhqEff_circle.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
    G_setBlendFunc(circleSp, GL_SRC_ALPHA, GL_ONE)
    circleSp:setOpacity(0)
    circleSp:setScale(0.39)    
    circleSp:runAction(G_getActionSequence({G_getActionSpawn({CCScaleTo:create(0.5, 0.69), CCFadeIn:create(0.5)}), G_getActionSpawn({CCScaleTo:create(0.5, 1), CCFadeOut:create(0.5)}), CCCallFunc:create(bgTouch)}))
    -- 特效
    G_addOneEff(self.effLayer, ccp(G_SW/2, G_SH - 568), 9, "ac_yxzhqEff_glow", {delay = 0.1, isOne=true, childNum = 1, startIdx = 0, scale = 1, blendInfo = {GL_SRC_ALPHA,GL_ONE}})

    local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0, touchNum=8, layerNum=self.layerNum, callFun=bgTouch})
end

function acYxzhqTab1:updateUI()
    local acVo = activityVoApi:getActivityVo("yxzhq")
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            self:refreshBtnNode()
        end
    end
end

function acYxzhqTab1:tick()
    local vo=activityVoApi:getActivityVo("yxzhq")
	if vo and activityVoApi:isStart(vo) == true then

    end
end
