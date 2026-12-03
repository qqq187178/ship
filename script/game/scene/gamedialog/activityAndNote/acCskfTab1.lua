-- 程式开发 抽奖页签
acCskfTab1=commonDialog:new()

function acCskfTab1:new(poolData, selectPool)
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.poolData = poolData
    nc.selectPool = selectPool

    G_ap("public/acXzzz/acXzzzEff")
    G_ap("public/acBsky/acBsky")
    G_ap("boatImage/newUI2/newUI_iconFlicker")

    return nc
end


function acCskfTab1:dispose()
    G_rj("public/acCskf/ac_cskf_tab1Bg.jpg")
    G_rp("public/acXzzz/acXzzzEff")
    G_rp("public/acBsky/acBsky")
    G_rp("boatImage/newUI2/newUI_iconFlicker")

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acCskfTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acCskfTab1:initTableView()
    -- 底图
    G_addSp_noPlist(self.bgLayer, "public/acCskf/ac_cskf_tab1Bg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    local sy=G_SH-195
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acCskfVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 4, "ac_cskf_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}})
    -- VIP点数展示
    local topBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-230), "ac_cskf_topBg.png", {anchorCcp=ccp(0.5, 1), childNum=5})
    self.topBg = topBg
    local vipPointBg = G_addSp(topBg, ccp(0, G_getH(topBg)-8), "ac_cskf_vipPointBg.png", {anchorCcp=ccp(0, 1), childNum=1})
    local curVipPoint = acCskfVoApi:getCurVP()
    local curRateIndex = acCskfVoApi:getRateIndex()
    local rateCfg, vpCfg = acCskfVoApi:getRateCfg(rateIndex)
    local showRate_cur
    local showRate_next
    local needVP_next
    if curRateIndex > 0 then
        showRate_cur = rateCfg[curRateIndex]
        showRate_next = rateCfg[math.min(#rateCfg, curRateIndex+1)]
        needVP_next = vpCfg[math.min(#rateCfg, curRateIndex+1)]
    else
        showRate_cur = 1
        showRate_next = rateCfg[1]
        needVP_next = vpCfg[1]
    end
    self.vipLb = G_addLb(vipPointBg, ccp(20, G_getH(vipPointBg)/2), getlocal("ac_cskf_lbVipPoint", {curVipPoint}), G_getLS(22,18), {anchorCcp=ccp(0, 0.5)})
    -- self.topDesc = G_addWrapLb(self.topBg, ccp(G_SW-10, vipPointBg:getPositionY()-G_getH(vipPointBg)/2), getlocal("ac_cskf_lbDesc", {showRate_cur, showRate_next}), G_getLS(18,16), 400, {anchorCcp=ccp(1, 0.5),lbType="right", childNum=2})
    -- 团结礼包
    if base.tjlb ~= 0 then
        local function jumpFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local btn_tjlb,btn_tjlbMenu = G_addBtn(topBg, self.layerNum, ccp(G_getW(topBg) - 60, 65), "", "tjlb_enterIcon.png", "tjlb_enterIcon.png", jumpFunc, {anchorCcp=ccp(0.5, 0.5),childNum = 1})
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb)/2, G_getH(btn_tjlb)/2+15), 9, "ac_xzzz_tjlbEff", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
        local lbBg = G_addSp(btn_tjlb, ccp(G_getW(btn_tjlb)/2, 27), "ac_cskf_lbBg.png", {anchorCcp=ccp(0.5, 1), childNum=2, noTouch=true})
        G_addLb(lbBg, getCenterPoint(lbBg), getlocal("activity_tjlb_title"), G_getLS(18, 16), {anchorCcp = ccp(0.5, 0.5),childNum=3,fColor=ccc3(255,227,122)})
    end

    -- 奖励预览
    local function showPreview()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local rCfg = acCskfVoApi:getAcCfg("showitem")
        local ptb = {}
        ptb.okBtnStr = getlocal("confirm")
        ptb.okFunc = function () end
        G_showReward5(self.layerNum+1, CCSizeMake(540, 500), "", rCfg, getlocal("ac_jjhd_award"), 4, ptb)
    end
    G_addSp(topBg, ccp(G_getW(topBg)-38, -38), "adj_icon_rewardPreview.png", {anchorCcp=ccp(1, 0.5), childNum=4, touchNum=4, layerNum=self.layerNum, callFun=showPreview})

    local btnY = 177
    -- 道具购买
    local function showGetSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:showPropBuy(true)
    end
    local btnBuyEnter = G_addBtn(self.bgLayer,self.layerNum,ccp(50, btnY),"","ac_cskf_buyEnter.png","ac_cskf_buyEnter.png",showGetSD,{anchorCcp=ccp(0.5,0.5)})
    -- 图标动画
    local drawProp = acCskfVoApi:getDrawPropInfo()
    self.iconEff = G_addSp(btnBuyEnter, getCenterPoint(btnBuyEnter), drawProp.pic, {anchorCcp=ccp(0.5, 0.5), childNum=0, noTouch=true, scale=0.6})
    local seq = G_getActionSequence({CCRotateTo:create(0.2, 3), CCRotateTo:create(0.2, -3), CCRotateTo:create(0.1, 5), CCRotateTo:create(0.1, -5), CCRotateTo:create(0.1, 3), CCRotateTo:create(0.1, -3), CCRotateTo:create(0.2, 0), CCDelayTime:create(1)})
    self.iconEff:runAction(CCRepeatForever:create(seq))
    self.btnGlow = G_addOneEff(btnBuyEnter, getCenterPoint(btnBuyEnter), 9, "ac_cskf_buyGlow", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), startIdx = 0, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    -- 抽奖记录
    local function showLog()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function getCallFunc(record)
            acCskfVoApi:showDrawRecordSD(self.layerNum+1, record)
        end

        acCskfVoApi:getDrawRecord(getCallFunc)
    end
    local btnLog = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 50, btnY), "", "adj_icon_record.png", "adj_icon_record.png", showLog, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})

    -- 抽奖按钮的部分
    self:addBottomInfo()

    -- 积分倍率进度条
    local len = #rateCfg
    local barW = 425
    local barX,barY = 17+barW/2, G_getH(topBg) - 112
    AddProgramTimer(self.topBg,ccp(barX,barY),14,15,"","ac_cskf_rateBarBg.png","ac_cskf_rateBar.png",16,1,1)

    local spaceW = barW/len
    local lbX,rateLbY,chargeLbY = barX - barW * 0.5, barY + 30,barY - 15
    local fontSize = G_getLS(18, 16)

    lbX = lbX + spaceW

    for i=1,len do
        -- 积分倍率
        local scoreLb = GetTTFLabel(getlocal("ac_nszb_rebate",{rateCfg[i]}),fontSize)
        scoreLb:setAnchorPoint(ccp(0.5,0.5))
        scoreLb:setPosition(ccp(lbX,rateLbY))
        self.topBg:addChild(scoreLb, 2)

        -- vip点数
        local chargeLb = GetTTFLabel(vpCfg[i],fontSize)
        chargeLb:setAnchorPoint(ccp(0.5,0.5))
        chargeLb:setPosition(ccp(lbX,chargeLbY))
        self.topBg:addChild(chargeLb)

        local numBgStr = "ac_cskf_rateBg0.png"
        if curVipPoint >= vpCfg[i] then
            chargeLb:setColor(ccc3(255, 227, 122))
            numBgStr = "ac_cskf_rateBg1.png"
        else
            scoreLb:setColor(ccc3(157, 157, 157))
            chargeLb:setColor(ccc3(157, 157, 157))
        end
        G_addSp(self.topBg, ccp(scoreLb:getPositionX(), scoreLb:getPositionY()-5), numBgStr, {anchorCcp=ccp(0.5, 0.5), childNum=0})

        lbX = lbX + spaceW
    end

    local per = self:getChargePercent()
    local timerSpriteLv=tolua.cast(self.topBg:getChildByTag(14),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
end

function acCskfTab1:getChargePercent()
    local curVipPoint = acCskfVoApi:getCurVP()
    local curRateIndex = acCskfVoApi:getRateIndex()
    local rateCfg, vpCfg = acCskfVoApi:getRateCfg(rateIndex)

    local percent = 0

    local len = SizeOfTable(rateCfg)
    local singlePercent = 100/len
    local charge,perCharge = 0,0
    for i=1,len do
        charge = vpCfg[i]
        if curVipPoint >= charge then
            percent = percent + singlePercent
        else
            if i == 1 then
                perCharge = 0
            else
                perCharge = vpCfg[i-1]
            end
            if curVipPoint > perCharge then
                percent = percent + singlePercent * ((curVipPoint - perCharge)/(charge - perCharge))
            end
        end
    end
    return percent
end

-- 购买道具弹板
function acCskfTab1:showPropBuy(showTips)

    local ownNum = playerVoApi:getGems()
    local price = acCskfVoApi:getAcCfg("price")

    -- 当日剩余购买次数大于零才能用钻石买
    local curBuyNum, buyLimit = acCskfVoApi:getPropBuyNum()
    if curBuyNum >= buyLimit then -- 购买次数达到上限
        if showTips == true then
            G_showTipsDialog(getlocal("ac_cskf_todayBuyLimit"))
        end
        do return end
    elseif ownNum < price then
        G_checkGem(price,"",self.layerNum+1)
        do return end
    end


    local leftN = math.max(0, buyLimit - curBuyNum)
    local cost = {u={gem=1}}
    local costFormat = FormatItem(cost)[1]
    local gainFormat = acCskfVoApi:getDrawPropInfo()
    local selectMax = math.min(leftN, math.floor(ownNum/price))

    local function refreshFunc() -- 刷新道具拥有数量
        self:updateUI()
    end

    local function selectCallBack(selectNum)
        local function buyFunc()
            acCskfVoApi:buyProp(selectNum, refreshFunc)
        end

        local tipStr = getlocal("acYcy_buyGiftPrompt", {price*selectNum, selectNum, gainFormat.name})
        G_checkGem(price*selectNum,tipStr,self.layerNum+1, buyFunc)
    end

    require "luascript/script/game/scene/gamedialog/activityAndNote/acCskfExchangeSD"
    local td = acCskfExchangeSD:new(selectCallBack, costFormat, gainFormat, price)
    local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_cskf_dailyBuy"), width = 540, height = 512, noTouch = true, selectMax=selectMax, maxCanBuyNum=leftN, cfgLimitNum=buyLimit, exchangeType="cskf", dataTb={}}
    params.btnStr = getlocal("buy")
	td:init(params)
end

-- 抽奖按钮
function acCskfTab1:addBottomInfo()
    if self.bottomBg and tolua.cast(self.bottomBg, "LuaCCScale9Sprite") then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    local bottomBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 140), {anchorCcp=ccp(0.5, 0), opacity=0, childNum=3})
    self.bottomBg = bottomBg
    local drawProp = acCskfVoApi:getDrawPropInfo()

    -- 抽奖按钮
    local function btnHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local drawItemOwnNum = acCskfVoApi:getAcItemNum(drawProp.key)
        local timesTb = acCskfVoApi:getAcCfg("lottery")
        local needNum = timesTb[1]
        if tag == 2 then
            needNum = timesTb[2]
        end
        if drawItemOwnNum < needNum then -- 道具数量不够
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {drawProp.name}))
            self:showPropBuy()
            do return end
        end

        local curNum, maxNum = mechaVoApi:getCardNumAndMax()
        if maxNum - curNum < needNum then -- 芯片数量到上限的处理
            G_showTipsDialog(getlocal("backstage37025"))
            do return end
        end

        local function drawFunc()
            local function reqCallBack(cskfData)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                    self:showDrawEff(cskfData)
                end
            end
            acCskfVoApi:draw(needNum, reqCallBack, tag)
        end
        drawFunc()
    end

    local btnY = G_is5x(25, 25)
    local ownNum = acCskfVoApi:getAcItemNum(drawProp.key)

    local timesTb = acCskfVoApi:getAcCfg("lottery")
    -- 单次抽奖按钮
    local onceBtnStr = getlocal("ac_hljf_btn", {timesTb[1]})
    local btnOnce, onceMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 - 125, btnY), onceBtnStr, "newUI_btn4.png", "newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4, tag=1, ftag=11})

    -- 多次抽奖按钮
    local btnMult, mulMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 + 125, btnY), getlocal("ac_hljf_btn", {timesTb[2]}), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4, tag=2, ftag=11})

    -- 消耗展示
    local iconSize = 40
    local timesTb = acCskfVoApi:getAcCfg("lottery")
    for i = 1, 2, 1 do
        local needNum = timesTb[i]
        local nodeY = 100
        local nodeX
        if i == 1 then
            nodeX = onceMenu:getPositionX()
        elseif i == 2 then
            nodeX = mulMenu:getPositionX()
        end
        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))


        self.bottomBg:addChild(costNode, 3)

        local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(ownNum), needNum})
        -- 代币图标
        local drawItemIcon = G_getItemIcon(drawProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
        drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        drawItemIcon:setAnchorPoint(ccp(0, 0.5))
        drawItemIcon:setPosition(ccp(nodeW, 0))
        costNode:addChild(drawItemIcon, 1)
        nodeW = nodeW + iconSize
        -- 代币拥有数量
        local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(ownNumLb)
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(nodeX, nodeY))
        if ownNum < needNum then
            ownNumLb:setColor(G_ColorRed)
        end
    end
end


-- 展示抽奖动画
function acCskfTab1:showDrawEff(cskfData)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 10)


    local function effEnd()
        if self.parent and self.parent.showRewardTips then
            self.parent:showRewardTips(cskfData.reward, cskfData.ids, cskfData.score)
        end
    
        self:updateUI()

        if self.effLayer and tolua.cast(self.effLayer, "LuaCCSprite") then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
    end
    local touchSp = G_addScale9Sp(self.effLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH-285), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=effEnd})
    local repeatNum = SizeOfTable(cskfData.reward)
    local showTb = {}
    for i=1, repeatNum, 1 do
        local showNum = cskfData.ltb[i]
        local tempTb = G_getRandomNumTb(1, 6, showNum) -- 随机出现的几个位置
        table.insert(showTb, tempTb)
    end
    -- showTb = {{1, 2, 3, 4, 5, 6}}
    local sy = -20
    local effSpeed = 1
    if repeatNum > 1 then
        effSpeed = 2
    end

    local pointPos = {
        {ccp(128, G_SH-473+sy), ccp(195, G_SH-532+sy), 43}, -- 点位置、线条位置、旋转角度、是否翻转
        {ccp(514, G_SH-473+sy), ccp(442, G_SH-532+sy), -43, true},
        {ccp(79, G_SH-647+sy), ccp(173, G_SH-647+sy)},
        {ccp(562, G_SH-647+sy), ccp(467, G_SH-647+sy), nil, true},
        {ccp(127, G_SH-819+sy), ccp(194, G_SH-752+sy), -44},
        {ccp(514, G_SH-819+sy), ccp(444, G_SH-752+sy), 44, true},
    }

    local function showEff(effIdx) -- 抽一次奖需要播放的一次动画
        local effNode = CCLayer:create()
        effNode:setAnchorPoint(ccp(0,0))
        effNode:setPosition(0, 0)
        self.effLayer:addChild(effNode, 10)

        -- 开始glow
        G_addOneEff(effNode, ccp(G_SW/2, G_SH-653+sy), 7, "ac_cskf_startGlow", {delay = 0.1/effSpeed, anchorCcp=ccp(0.5, 0.5), startIdx = 0, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})

        -- 背景glow
        local bgGlow = G_addOneEff(effNode, ccp(G_SW/2, G_SH-653+sy), 9, "ac_cskf_bgGlow", {delay = 0.1/effSpeed, anchorCcp=ccp(0.5, 0.5), startIdx = 0, childNum=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, scale=2.0})
        bgGlow:setOpacity(0)
        bgGlow:runAction(G_getActionSequence({CCFadeIn:create(0.5)}))
        -- 点亮的过程
        local pointTb = showTb[effIdx]
        local delay = 0.5/effSpeed
        for i = 1, #pointTb, 1 do
            -- 线条出现
            local lineAppearSp = G_addSp(effNode, pointPos[pointTb[i]][2], "ac_cskf_lineAppear0.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
            G_setBlendFunc(lineAppearSp, GL_SRC_ALPHA, GL_ONE)
            lineAppearSp:setVisible(false)

            local actionSeq = G_getImageSequenceAnimate("ac_cskf_lineAppear", 0, 9, 0.1/effSpeed)
            local function showAppear()
                lineAppearSp:setVisible(true)
            end
            local function hideAppear()
                lineAppearSp:setVisible(false)
            end
            lineAppearSp:runAction(G_getActionSequence({CCDelayTime:create(delay), CCCallFunc:create(showAppear), actionSeq, CCCallFunc:create(hideAppear)}))
            -- 线条循环
            local lineRepeat = G_addSp(effNode, pointPos[pointTb[i]][2], "ac_cskf_lineRepeat0.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true})
            lineRepeat:setVisible(false)
            G_setBlendFunc(lineRepeat, GL_SRC_ALPHA, GL_ONE)
            local action2Seq_1 = G_getImageSequenceAnimate("ac_cskf_lineAppear", 0, 4, 0.1/effSpeed)

            local action2Seq_2 = G_getImageSequenceAnimate("ac_cskf_lineAppear", 5, 9, 0.1/effSpeed)
            local fadeOut = CCFadeOut:create(0.5/effSpeed)
            local spawn = G_getActionSpawn({action2Seq_2, fadeOut})
            local function showRepeat()
                lineRepeat:setVisible(true)
            end
            lineRepeat:runAction(G_getActionSequence({CCDelayTime:create(delay+(1/effSpeed)), CCCallFunc:create(showRepeat), actionSeq, spawn}))

            if pointPos[pointTb[i]][3] then
                lineAppearSp:setRotation(pointPos[pointTb[i]][3])
                lineRepeat:setRotation(pointPos[pointTb[i]][3])
            end
            if pointPos[pointTb[i]][4] == true then
                lineAppearSp:setFlipX(true)
                lineRepeat:setFlipX(true)
            end
            -- 圆圈循环
            local function singleAniEnd()
                if effIdx == #showTb then -- 单次动画结束回调
                    effEnd()
                else
                    if effNode then
                        effNode:removeFromParentAndCleanup(true)
                        effNode = true
                    end
                    showEff(effIdx+1)
                end
            end
            local circleSp = G_addOneEff(effNode, pointPos[pointTb[i]][1], 9, "ac_cskf_pointGlow", {anchorCcp=ccp(0.5, 0.5),delay=0.1/effSpeed,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
            circleSp:setOpacity(0)
            local actionTb = {CCDelayTime:create(delay+(1.3/effSpeed)), CCFadeIn:create(0.2/effSpeed)}
            if i == #pointTb then
                table.insert(actionTb, CCDelayTime:create(1/effSpeed))
                table.insert(actionTb, CCCallFunc:create(singleAniEnd))
            end
            circleSp:runAction(G_getActionSequence(actionTb))

            delay = delay + (0.5/effSpeed)
        end
    end
    showEff(1)
end

function acCskfTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- 按钮部分
        self:addBottomInfo()
        -- 刷新购买按钮上的特效
        local curBuyNum, buyLimit = acCskfVoApi:getPropBuyNum()
        if curBuyNum >= buyLimit then -- 购买次数达到上限
            self.iconEff:setVisible(false)
            self.btnGlow:setVisible(false)
        end
    end
end