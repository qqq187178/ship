-- 战舰清理 页签一：抽奖
acZjqlTab1=commonDialog:new()

function acZjqlTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.refreshTs = base.serverTime

    G_ap("public/acJlby")
    G_ap("public/acBsky/acBsky")

    return nc
end


function acZjqlTab1:dispose()
    G_rp("public/acJlby")
    G_rp("public/acBsky/acBsky")

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acZjqlTab1:showRewardPanel(retData)
    local drawInfo = retData.clintres
    -- 奖励
    local rewards = {}
    for k, v in pairs(drawInfo[2]) do
        if next(v) then
            table.insert(rewards, FormatItem(v)[1])
        end
    end
    local drawNum = #drawInfo[2]

    FormatItem2(rewards, true, false, nil, nil, nil, true)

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
    local rTilteLb = G_addLb(rBg, ccp(G_getW(rBg)*0.5, G_getH(rBg)-92), getlocal("ac_zjql_lb_draw",{drawNum}), G_getLS(30,20), {anchorCcp=ccp(0.5, 0.5)})
    local beginX = drawNum == 1 and G_SW*0.5 or ((G_getW(rBg) - (iw+iconInterval)*tempRNum + iconInterval)/2 + iw/2)

    for i = 1, #rewards, 1 do
        local iconX = beginX + (i-1)%tempRNum * (iconInterval+iw)
        local iconY = i > 5 and G_getH(rBg)-285 or G_getH(rBg)-170
        if drawNum <= 1 then
            iconY = G_getH(rBg)-220
        end
        G_addItem(rBg, self.layerNum, ccp(iconX, iconY), iw, rewards[i], {anchorCcp=ccp(0.5,0.5),touchNum=2,isShowNum=true})
    end

    -- 四种进度
    local schBg = G_addSp(self.drawBkg, ccp(G_SW*0.5, rBg:getPositionY()-165), "ac_jlby_bkg5.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    G_addLb(schBg, ccp(G_getW(schBg)*0.5, G_getH(schBg)-34), getlocal("ac_zjql_lb_result"), G_getLS(22, 20), {anchorCcp=ccp(0.5, 0.5)})
    local shipTypeTb = {1, 2, 4, 8}
    local schAddTb = drawInfo[3]
    local temp = {}
    local showNum = 0
    for i = 1, #schAddTb, 1 do
        if schAddTb[i] > 0 then
            local oneData = {}
            oneData.shipType = shipTypeTb[i]
            oneData.addNum = schAddTb[i]
            table.insert(temp, oneData)
        end
    end

    local schIconW = 120
    local schIconInterval = 10
    local numBx = (G_getW(schBg) - (schIconW+schIconInterval)*(#temp) + schIconInterval)/2 + schIconW/2
    local schIconY = G_getH(schBg) - 112
    for i = 1, #temp, 1 do
        local info = temp[i]
        local shipType = info.shipType
        local addNum = info.addNum
        local showIcon = G_addSp(schBg, ccp(numBx+(schIconW+schIconInterval)*(i-1), schIconY), "ac_zjql_showShip_"..shipType..".png", {anchorCcp=ccp(0.5, 0.5), childNum=0})
        G_addLb(schBg, ccp(showIcon:getPositionX(), schIconY-G_getH(showIcon)/2-15), getlocal("sample_build_des_07_d98", {addNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
    end
end

function acZjqlTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acZjqlTab1:initTableView()
    self.botBtnY = G_SH-920
    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/acZjql/ac_zjql_mainBg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    -- 时间、i
    local sy=G_SH-185
    local fontSize = G_getLS(20, 18)

    local timeStr1 = ""
    local vo=acZjqlVoApi:getAcVo()
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
    G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..": "..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5),childNum=1})
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 31, sy), 3, "ac_zjql_info", {childNum=1, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {}}})

    local shipShowTb = {
        {shipType = 1, shipPos = ccp(120, G_SH-295), arrowPos=ccp(242, G_SH-420), lineEffRotation=270, perLbPos=ccp(254, G_SH-438)},
        {shipType = 2, shipPos = ccp(G_SW-120, G_SH-295), arrowPos=ccp(G_SW-242, G_SH-420), perLbPos=ccp(G_SW-260, G_SH-438)},
        {shipType = 4, shipPos = ccp(120, G_SH-695), arrowPos=ccp(243, G_SH-575), lineEffRotation=180, perLbPos=ccp(254, G_SH-557)},
        {shipType = 8, shipPos = ccp(G_SW-120, G_SH-695), arrowPos=ccp(G_SW-242, G_SH-575), lineEffRotation=90, perLbPos=ccp(G_SW-260, G_SH-557)},
    }
    self.shipShowTb = shipShowTb
    for i = 1, #self.shipShowTb, 1 do
        -- 船图标
        G_addSp(self.bgLayer, self.shipShowTb[i].shipPos, "ac_zjql_mainShip"..(self.shipShowTb[i].shipType)..".png", {anchorCcp=ccp(0.5, 0.5), childNum=5, noTouch=true})
        -- 箭头
        G_addSp(self.bgLayer, self.shipShowTb[i].arrowPos, "ac_zjql_arrow_"..i..".png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true})
    end

    self.proPos = ccp(G_SW/2, G_SH-496)

    -- 当前完成的抽奖进度轮数
    local sch, needValue, totalFinishNum = acZjqlVoApi:getShipSchedule()
    self.oldFinishNum = totalFinishNum
    -- 奖励预览
    local function btnFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
    
        if tag == 1 then -- 奖励预览
            acZjqlVoApi:showRewardDialog(self.layerNum+1)
        elseif tag == 2 then -- 抽奖记录
            acZjqlVoApi:showDrawLog(self.layerNum+1)
        end
    end
    
    G_addBtn(self.bgLayer, self.layerNum, ccp(42, G_SH-215), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=1})
    G_addBtn(self.bgLayer, self.layerNum, ccp(42, self.botBtnY), "", "adj_icon_record.png", "adj_icon_record.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=2})

    self:refreshBtn()
end

-- 战舰展示
function acZjqlTab1:refreshShipInfo()
    if self.shipLayer and G_isNull(self.shipLayer, "CCLayer")==false then
        self.shipLayer:removeFromParentAndCleanup(true)
        self.shipLayer = nil
    end
    self.shipLayer = CCLayer:create()
    self.shipLayer:setPosition(ccp(0, 0))
    self.shipLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.shipLayer, 2)


    local sch, needValue = acZjqlVoApi:getShipSchedule()
    for i = 1, #self.shipShowTb, 1 do
        -- 清理进度
        G_addLb(self.shipLayer, ccp(self.shipShowTb[i].shipPos.x, self.shipShowTb[i].shipPos.y - 96), getlocal("ac_redbagback_lb3", {sch[i], needValue}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
        G_addLb(self.shipLayer, self.shipShowTb[i].perLbPos, getlocal("ac_ghost_lb3", {math.min(100, math.floor(sch[i]/needValue*100))}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
        
        -- 进度条
        local showPer = math.min((sch[i]/needValue) * 100*0.25, 25) -- 四分之一的圆，最大就是25
        local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_zjql_proBar_"..i..".png"));

        loadingProgress:setType(kCCProgressTimerTypeRadial);
        loadingProgress:setPercentage(showPer);
        loadingProgress:setAnchorPoint(ccp(0.5,0.5));
        loadingProgress:setPosition(self.proPos)
        self.shipLayer:addChild(loadingProgress, 2)
    
        if i == 1 then
            loadingProgress:setRotation(-90)
        elseif i == 3 then
            loadingProgress:setRotation(-180)
        elseif i == 4 then
            loadingProgress:setRotation(90)
        end
    end

    local function getSchReward()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local hasSchR = acZjqlVoApi:checkHasSchReward()
        if hasSchR then
            local function getCallBack(sData)
                if sData.reward then
                    self:showSchRewardPanel(sData.reward)
                end
            end
            acZjqlVoApi:getSchReward(getCallBack)
        end
    end
    local loadingBg = G_addSp(self.shipLayer, self.proPos, "ac_zjql_proBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3, layerNum=self.layerNum, callFun=getSchReward})

    local hasSchR = acZjqlVoApi:checkHasSchReward()
    if hasSchR then
        self:showSchRewardEff()
    else
        self:removeSchRewardEff()
    end
end

function acZjqlTab1:showSchRewardEff()
    self.schREffLayer = self.bgLayer:getChildByTag(1000)
    if self.schREffLayer and G_isNull(self.schREffLayer) == false then
        do return end
    else
        self.schREffLayer = CCLayer:create()
        self.schREffLayer:setAnchorPoint(ccp(0,0))
        self.schREffLayer:setPosition(0, 0)
        self.schREffLayer:setTag(1000)
        self.bgLayer:addChild(self.schREffLayer, 3)
        for i = 1, 4, 1 do
            local shipType = self.shipShowTb[i].shipType
    
            local function showCircleEff()
                local circleEffSp = G_addSp(self.schREffLayer, self.proPos,"ac_zjql_glow"..i.."_0.png",{anchorCcp=ccp(0.5, 0.5),noTouch=true,childNum=1})
                local lineEffSp = G_addSp(self.schREffLayer, self.proPos,"ac_zjql_glow"..i.."_0.png",{anchorCcp=ccp(0.5, 0.5),noTouch=true,childNum=1})
                if self.shipShowTb[i].lineEffRotation then
                    lineEffSp:setRotation(self.shipShowTb[i].lineEffRotation)
                end
                G_setBlendFunc(circleEffSp, GL_SRC_ALPHA, GL_ONE)
                G_setBlendFunc(lineEffSp, GL_SRC_ALPHA, GL_ONE)
    
                local function showCircle()
                    circleEffSp:setOpacity(255)
                end
                local function hideCircle()
                    circleEffSp:setOpacity(0)
                end
                -- 扇形动画
                local seq1 = G_getImageSequenceAnimate("ac_zjql_glow"..i.."_",0,9,0.1)
                circleEffSp:runAction(CCRepeatForever:create(G_getActionSequence({CCCallFunc:create(showCircle), seq1, CCCallFunc:create(hideCircle), CCDelayTime:create(0.5)})))
    
                -- 线条动画
                local function showLine()
                    lineEffSp:setOpacity(255)
                end
                local function hideLine()
                    lineEffSp:setOpacity(0)
                end
                local seq2 = G_getImageSequenceAnimate("ac_zjql_lineEff_",0,9,0.1)
                lineEffSp:runAction(CCRepeatForever:create(G_getActionSequence({CCCallFunc:create(showLine), seq2, CCCallFunc:create(hideLine), CCDelayTime:create(0.5)})))
            end
            showCircleEff()
        end
    end
end

function acZjqlTab1:removeSchRewardEff()
    if self.schREffLayer and G_isNull(self.schREffLayer) == false then
        self.schREffLayer:removeFromParentAndCleanup(true)
        self.schREffLayer = nil
    end
end

-- 进度奖励领取结果展示
function acZjqlTab1:showSchRewardPanel(reward)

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

    local rData = FormatItem(reward, nil, true)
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

function acZjqlTab1:refreshBtn()
	if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.btnNode:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self.btnNode, 4)

    local drawTimes = acZjqlVoApi:getDrawTime()
    local btnY = self.botBtnY
    local function drawFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local num = drawTimes[tag]
        local costItem, freeLeft = acZjqlVoApi:getDrawCost(num)
        local function drawCallBack(retData)
            self:removeSchRewardEff()
            
            if costItem and costItem.num > 0 then
                playerVoApi:setGems(playerVoApi:getGems() - costItem.num)
            end

            local function effEndFunc()
                self:refreshShipInfo()
                -- 抽奖结果展示
                self:showRewardPanel(retData)
    
                self:refreshBtn()

                local sch, needValue, totalFinishNum = acZjqlVoApi:getShipSchedule()
                self.oldFinishNum = totalFinishNum
            end
            -- effEndFunc()
            self:showDrawEff(retData, effEndFunc)
        end

        local function realDraw(free, time)
            acZjqlVoApi:draw(free, time, drawCallBack)
        end

        local function drawCallFunc()
            if num == 1 and freeLeft > 0 then
                realDraw(true, num)
                do return end
            end
    
            local function confirmFunc()
                realDraw(nil, num)
            end
            local tipStr = getlocal("ac_bsjzzz_lb17", {costItem.num})
            G_checkGem(costItem.num,tipStr,self.layerNum+1, confirmFunc)
        end
        drawCallFunc()
    end
    for i = 1, 2, 1 do
        local time = drawTimes[i]
        local btnX = i == 1 and (G_SW/2 - 105) or (G_SW/2 + 105)
        local btnPic = i == 1 and "newUI_btn4.png" or "newUI_btn5.png"
        local cost, free = acZjqlVoApi:getDrawCost(time)
        local ownNum = playerVoApi:getGems()
        local iconSize = 35

        local btnDraw = G_addBtn(self.btnNode, self.layerNum, ccp(btnX, btnY), getlocal("ac_zjql_lb_draw", {time}), btnPic, btnPic, drawFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=i})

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
            local drawItemIcon = G_getItemIcon(cost, iconSize, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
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

-- 抽奖动画
function acZjqlTab1:showDrawEff(retData, effEndCallBack)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 4)

    for i = 1, 4, 1 do
        local brushSp = self.bgLayer:getChildByTag(100+i)
        if brushSp and G_isNull(brushSp) == false then
            brushSp:removeFromParentAndCleanup(true)
            brushSp = nil
        end
    end

    local sch, needValue, totalFinishNum = acZjqlVoApi:getShipSchedule()
    
    local drawInfo = retData.clintres
    -- 四种进度
    local shipTypeTb = {1, 2, 4, 8}
    local schAddTb = drawInfo[3]
    local temp = {}
    local showNum = 0
    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        if effEndCallBack then
            effEndCallBack()
        end
        for i = 1, 4, 1 do
            local brushSp = self.bgLayer:getChildByTag(100+i)
            if brushSp and G_isNull(brushSp) == false then
                brushSp:removeFromParentAndCleanup(true)
                brushSp = nil
            end
        end
    end
    for i = 1, #schAddTb, 1 do
        local oneData = {}
        oneData.shipType = shipTypeTb[i]
        oneData.addNum = schAddTb[i]
        oneData.posIndex = i

        table.insert(temp, oneData)
    end
    for i = 1, #temp, 1 do
        local info = temp[i]
        local shipType = info.shipType
        local addNum = info.addNum
        local posIndex = info.posIndex

        local function showCircleEff()
            -- 扇形动画
            G_addOneEff(self.effLayer, self.proPos, 9, "ac_zjql_glow"..posIndex.."_", {delay = 0.1, scale=1, childNum=1, startIdx = 0,blendInfo={GL_SRC_ALPHA, GL_ONE},isOne=true, callBack=bgTouch})
        
            -- 线条动画
            if self.oldFinishNum and self.oldFinishNum ~= totalFinishNum then
                local effSp = G_addOneEff(self.effLayer, self.proPos, 9, "ac_zjql_lineEff_", {delay = 0.1, scale=1, childNum=1, startIdx = 0,blendInfo={GL_SRC_ALPHA, GL_ONE},isOne=true})
                if self.shipShowTb[posIndex].lineEffRotation then
                    effSp:setRotation(self.shipShowTb[posIndex].lineEffRotation)
                end
            end
        end
        -- 刷子动画
        if addNum > 0 then
            local brushSp = G_addOneEff(self.bgLayer, self.shipShowTb[posIndex].shipPos, 14, "ac_zjql_brushEff_", {delay = 0.1, scale=1, childNum=6, startIdx = 0, tag=100+i,isblend=false,isOne=true,callBack=showCircleEff})
        elseif (self.oldFinishNum and self.oldFinishNum ~= totalFinishNum) then
            showCircleEff()
        end
    end

    local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0, touchNum=8, layerNum=self.layerNum, callFun=bgTouch})

end

function acZjqlTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        local sch, needValue, totalFinishNum = acZjqlVoApi:getShipSchedule()
        self.oldFinishNum = totalFinishNum

        self:refreshShipInfo()
    end
end

function acZjqlTab1:tick()
    local acVo=activityVoApi:getActivityVo("zjql")
    if acVo == nil or activityVoApi:isStart(acVo) == false then
        do return end
    end

    -- 跨天刷新
    if acZjqlVoApi:isToday() == false and G_isToday(self.refreshTs) == false then
        self:refreshBtn()
        self.refreshTs = base.serverTime
    end
end