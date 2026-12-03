-- 程式开发 商店页签
acCskfTab2=commonDialog:new()

function acCskfTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
	self.tabTb={}
	self.tabIndex = 1

    G_ap("public/acDouble112021/acDouble112021_2")
    G_ap("public/acDouble112022/acDouble112022Img")

    return nc
end

function acCskfTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.chooseIdx = nil
    
    self:initTableView()

    return self.bgLayer
end

function acCskfTab2:initTableView()
    self.shopData = acCskfVoApi:getAcCfg("shopList")
    self.shopProp = acCskfVoApi:getShopPropInfo()
    -- 背景图
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acCskf/ac_cskf_tab2Bg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    self.bannerBg = bannerBg
    -- 页签按钮底
    G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, bannerBg:getPositionY()-G_getH(bannerBg)), "ac_double112022_btnBg.png", CCRect(15, 5, 1, 1), CCSizeMake(G_SW, 73), {anchorCcp=ccp(0.5, 1), chilNum=0})

    local sy=G_SH-195
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acCskfVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 4, "ac_cskf_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}, touchNum=7})

    local routeSp = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-327), "ac_cskf_tab2Glow.png", {anchorCcp=ccp(0.5, 0.5), childNum=0, noTouch=true}) -- 电路glow
    routeSp:setOpacity(0)
    self.routeSp = routeSp
    -- 顶部内容
    self:initTopContent()

    -- 积分数量展示
    self:refreshItemNode()

    -- 商品信息
    local tvY = 10
    self.tvH = G_SH - 753 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, self.tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(5)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	self.bgLayer:addChild(self.tv,1)

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, tvY+self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acCskfTab2:initTopContent()
    if self.topBg and tolua.cast(self.topBg, "LuaCCScale9Sprite") then
        self.topBg:removeFromParentAndCleanup(true)
        self.topBg = nil
    end

    local topBg = G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 755), {anchorCcp=ccp(0, 1), opacity=0, childNum=3})
    self.topBg = topBg

    -- 循环glow
    G_addOneEff(topBg, ccp(G_SW/2, G_getH(topBg)-600), 9, "ac_cskf_repeat", {anchorCcp=ccp(0.5, 0),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})


    local bgH = G_getH(topBg)

    local vo = acCskfVoApi:getAcVo()

    local curBuyInfo = vo.otb or {}
    local curBuyNum = #curBuyInfo
    local formatBuyInfo = acCskfVoApi:getBuyInfo_SP()
    local chooseSpTb = {}
    self.chooseIdx = nil

    -- 选项展示
    local Oitem = acCskfVoApi:getAcCfg("Oitem")
    local showPos = {ccp(90, bgH-454), ccp(229, bgH-340), ccp(406, bgH-340), ccp(543, bgH-454)}
    local oNum = 4 -- 可选商品的总数量
    for i = 1, oNum, 1 do
        local itemBg = G_addSp(topBg, showPos[i], "ac_cskf_programBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})

        -- 道具图标
        local iconW = 80
        local rewardData = FormatItem(Oitem[i].r)[1]
        local pic, picScale = G_getItemIcon(rewardData,iconW,true,self.layerNum)
        pic:setTouchPriority(-(self.layerNum-1)*20-7)
        pic:setAnchorPoint(ccp(0.5, 0.5))
        pic:setPosition(ccp(G_getW(itemBg)/2, G_getH(itemBg)/2))
        itemBg:addChild(pic,1)

        if rewardData.type == "p" then
            G_showPropDetail2(rewardData.key,pic, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 8)
        end
        G_addLb(itemBg, ccp(pic:getPositionX()+iconW/2-5, pic:getPositionY()-iconW/2+5), "x"..rewardData.num, 20, {anchorCcp=ccp(1, 0), childNum=2})

        if formatBuyInfo["s"..i] == 1 then -- 已经买过了
            local maskBg = G_addScale9Sp(itemBg, ccp(pic:getPositionX(), pic:getPositionY()), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5,0.5), childNum=3})
            G_addWrapLb(maskBg, getCenterPoint(maskBg), getlocal("ac_cskf_hasBuy"), G_getLS(18,16), iconW-5, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=2, fColor=G_ColorRed})
        else
            -- 勾选框
            local function selectFunc(a, b, tag)
                if tag == chooseIdx then -- 取消选中
                    -- self.chooseIdx = nil
                else 
                    self.chooseIdx = tag
                end

                for ii = 1, oNum, 1 do
                    if chooseSpTb[ii] then
                        chooseSpTb[ii]:setVisible(self.chooseIdx == ii)
                    end
                end
            end
            local touchSp = G_addScale9Sp(itemBg, ccp(pic:getPositionX(), 15), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=selectFunc, layerNum=self.layerNum, tag=i, touchNum=9, childNum=3})
            G_addSp(touchSp, getCenterPoint(touchSp), "newUI_check1_1.png", {anchorCcp=ccp(0.5, 0.5)})

            chooseSpTb[i] = G_addSp(touchSp, getCenterPoint(touchSp), "newUI_check1_2.png", {anchorCcp=ccp(0.5, 0.5)})            
            chooseSpTb[i]:setVisible(self.chooseIdx == i)
        end
    end

    local ownPropNum = acCskfVoApi:getAcItemNum(self.shopProp.key)
    local price = acCskfVoApi:getAcCfg("Orange")[math.min(curBuyNum+1, oNum)] -- 代币消耗数量
    -- 按钮
    local function btnHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.chooseIdx == nil then
            G_showTipsDialog(getlocal("ac_concharge_lab4"))
            do return end
        elseif ownPropNum < price then
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {self.shopProp.name}))
            do return end
        else -- 购买
            local function buyCallBack(cskfData)
                -- 特效
                self:showBuyEff(self.chooseIdx, cskfData)
            end
            acCskfVoApi:buyItem_SP(self.chooseIdx, buyCallBack)
        end
    end
    local btnDev = G_addBtn(topBg, self.layerNum, ccp(G_SW/2, 55), getlocal("ac_cskf_btnDev"), "ac_cskf_btnDev.png", "ac_cskf_btnDev.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=3, lbTag=111, fsize=G_getLS(30,24), touchNum=9})
    local btnLb = tolua.cast(btnDev:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(110, 44, 0))
        btnLb:setPositionY(G_getH(btnDev)/2+12)
    end

    if curBuyNum >= oNum then -- 卖光了
        btnLb:setPositionY(G_getH(btnDev)/2)
        btnLb:setString(getlocal("soldOut"))
        btnDev:setEnabled(false)
    else
        -- 消耗展示
        local nodeY = G_getH(btnDev)/2-15
        local nodeW = 0
        local coinW = 40
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btnDev:addChild(costNode, 4)

        -- 代币图标
        local coinPic = self.shopProp.pic
        local coinSp = G_addSp(costNode, ccp(nodeW, 0), coinPic, {anchorCcp=ccp(0, 0.5), childNum=1})
        coinSp:setScale(coinW/G_getW(coinSp))
        nodeW = nodeW + coinW

        local priceLb = G_addLb(costNode, ccp(nodeW, 0), price, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(priceLb)
        if ownPropNum < price then
            priceLb:setColor(G_ColorRed)
        end
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(btnDev)/2, nodeY))
    end

end

function acCskfTab2:showBuyEff(buyIdx, cskfData)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 10)

    local function effEnd()
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            self:refreshItemNode()
            self:initTopContent()
        end

        if cskfData and cskfData.reward then
            FormatItem2(cskfData.reward, true, true)
        end

        if self.effLayer and tolua.cast(self.effLayer, "LuaCCSprite") then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
    end
    local touchSp = G_addScale9Sp(self.effLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH-285), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=effEnd})
    local originPos = {
        ccp(90, G_SH-454),
        ccp(229, G_SH-340),
        ccp(406, G_SH-340),
        ccp(543, G_SH-454),
    }
    local midPos = {
        ccp(160, G_SH-542),
        ccp(320, G_SH-492),
        ccp(480, G_SH-542),
        ccp(320, G_SH-592),
    }


    -- 卡片飞入中间
    for i = 1, 4, 1 do
        local cardNode = CCNode:create()
        cardNode:setAnchorPoint(ccp(0.5, 0.5))
        cardNode:setPosition(originPos[i])
        cardNode:setContentSize(CCSizeMake(100, 100))
        self.effLayer:addChild(cardNode)

        cardNode:runAction(G_getActionSequence({CCMoveTo:create(1,ccp(320, G_SH-530)), CCDelayTime:create(0.2), CCMoveTo:create(0.3, midPos[i])}))

        local cardEffSp = G_addSp(cardNode, ccp(50, 50), "ac_cskf_cardRot0.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
        G_setBlendFunc(cardEffSp, GL_SRC_ALPHA, GL_ONE)

        local seq1 = G_getImageSequenceAnimate("ac_cskf_cardRot", 0, 9, 0.1)
        local seq2 = G_getImageSequenceAnimate("ac_cskf_cardRot", 9, 9, 0.2)
        local function hideCard()
            cardEffSp:setVisible(false)
        end
        cardEffSp:runAction(G_getActionSequence({seq1, seq2, CCCallFunc:create(hideCard)}))
    end

    local boomEffSp = G_addSp(self.effLayer, ccp(320, G_SH-530), "ac_cskf_particle0.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true}) -- 粒子溅射特效
    G_setBlendFunc(boomEffSp, GL_SRC_ALPHA, GL_ONE)
    boomEffSp:setVisible(false)
    local function showBoom()
        boomEffSp:setVisible(true)
    end
    local actionSeq = G_getImageSequenceAnimate("ac_cskf_particle", 0, 9, 0.1)
    boomEffSp:runAction(G_getActionSequence({CCDelayTime:create(1), CCCallFunc:create(showBoom), actionSeq}))
    if self.routeSp then
        self.routeSp:stopAllActions()
        self.routeSp:runAction(G_getActionSequence({CCDelayTime:create(1), CCFadeIn:create(0.3), CCFadeTo:create(0.7, 255*0.4), CCFadeTo:create(0.5, 255), CCFadeOut:create(0.5)}))
    end

    -- 卡片旋转
    local cardRotSp = G_addSp(self.effLayer, ccp(320, G_SH-542), "ac_cskf_wholeRot5.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
    G_setBlendFunc(cardRotSp, GL_SRC_ALPHA, GL_ONE)
    cardRotSp:setVisible(false)

    local function showRotWhole()
        cardRotSp:setVisible(true)
    end
    local rotSeq1 = G_getImageSequenceAnimate("ac_cskf_wholeRot", 5, 9, 0.1)
    local rotSeq2 = G_getImageSequenceAnimate("ac_cskf_wholeRot", 5, 9, 0.1)
    local rotSeq3 = G_getImageSequenceAnimate("ac_cskf_wholeRot", 5, 9, 0.1)
    local fade = CCFadeOut:create(0.5)
    local spawn = G_getActionSpawn({rotSeq3, fade})
    cardRotSp:runAction(G_getActionSequence({CCDelayTime:create(1.5), CCCallFunc:create(showRotWhole), rotSeq1, rotSeq2, spawn}))
    
    -- 选中最终卡片
    local finalCardNode = CCNode:create()
    finalCardNode:setAnchorPoint(ccp(0.5, 0.5))
    finalCardNode:setPosition(ccp(320, G_SH-592))
    finalCardNode:setContentSize(CCSizeMake(100, 100))
    self.effLayer:addChild(finalCardNode)

    finalCardNode:runAction(G_getActionSequence({CCDelayTime:create(2.5), CCMoveTo:create(1, originPos[buyIdx])}))

    local finalCardSp = G_addSp(finalCardNode, ccp(50, 50), "ac_cskf_cardRot0.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true})
    G_setBlendFunc(finalCardSp, GL_SRC_ALPHA, GL_ONE)
    finalCardSp:setVisible(false)

    local function showCard()
        finalCardSp:setVisible(true)
    end
    local cardSeq1 = G_getImageSequenceAnimate("ac_cskf_cardRot", 0, 4, 0.1)
    local cardSeq2 = G_getImageSequenceAnimate("ac_cskf_cardRot", 5, 9, 0.1)
    local fade_card = CCFadeOut:create(0.5)
    local spawn_card = G_getActionSpawn({cardSeq2, fade_card})

    finalCardSp:runAction(G_getActionSequence({CCDelayTime:create(2.5), CCCallFunc:create(showCard), cardSeq1, spawn_card}))

    local gainEffSp = G_addSp(self.effLayer, originPos[buyIdx], "ac_cskf_gainCard0.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, noTouch=true}) -- 卡片获得特效
    G_setBlendFunc(gainEffSp, GL_SRC_ALPHA, GL_ONE)
    gainEffSp:setVisible(false)
    local function showFinal()
        gainEffSp:setVisible(true)
    end

    local cardGainSeq = G_getImageSequenceAnimate("ac_cskf_gainCard", 0, 5, 0.1)
    local showEnd = CCCallFunc:create(effEnd)
    gainEffSp:runAction(G_getActionSequence({CCDelayTime:create(3), CCCallFunc:create(showFinal), cardGainSeq, showEnd}))
end

function acCskfTab2:eventHandler(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    local eachLineNum = 4
    local cellHeight = 195
    local bgW=150
    local midW=10
    local sx=G_getCenterSx(G_SW, bgW, eachLineNum, midW)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.shopData)/eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(G_SW, cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
		cell:autorelease()
		
        picName1 = "ac_double112022_itemBg.png"
        picName2 = "ac_double112022_shopBtn.png"
        picName3 = "ac_double112022_shopBtn.png"

        for i = 1, eachLineNum, 1 do
            local itemIndex = idx*eachLineNum+i
            local itemCfg = self.shopData[itemIndex]
            if itemCfg then
                local limitNum = itemCfg.limit -- 限购次数
                local curBuyNum = acCskfVoApi:getShopBuyNum(itemIndex) -- 当前购买次数
                local leftBuyNum 
                if limitNum then
                    leftBuyNum = limitNum - curBuyNum -- 剩余购买次数
                end

                -- 背景
                local itemBg = G_addSp(cell, ccp(sx+(i-1)*(bgW+midW), cellHeight), "ac_double112022_itemBg.png", {anchorCcp=ccp(0.5, 1)})

                -- 图标
                local iconW = 80
                local rewardData = FormatItem(itemCfg.r)[1]
                local pic, picScale = G_getItemIcon(rewardData,iconW,true,self.layerNum)
                pic:setTouchPriority(-(self.layerNum-1)*20-2)
                pic:setAnchorPoint(ccp(0.5, 0.5))
                pic:setPosition(ccp(G_getW(itemBg)/2, G_getH(itemBg)-75))
                itemBg:addChild(pic,1)

                if rewardData.type == "p" then
                    G_showPropDetail2(rewardData.key,pic, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
                end
                G_addLb(itemBg, ccp(pic:getPositionX()+iconW/2-5, pic:getPositionY()-iconW/2+5), "x"..rewardData.num, 20, {anchorCcp=ccp(1, 0), childNum=2})

                -- 价格 （1=纯钻石，2=纯礼券，3=钻石+礼券）
                local ownPropNum = acCskfVoApi:getAcItemNum(self.shopProp.key)
                local coinPic = self.shopProp.pic
                local price = itemCfg.num
                local lbColor = G_ColorWhite
                local coinW = 40
                local isEnough = true
                if ownPropNum < price then
                    isEnough = false
                end

                local nodeY = 20
                local nodeW = 0
                local costNode = CCNode:create()
                costNode:setAnchorPoint(ccp(0.5,0.5))
                itemBg:addChild(costNode, 4)
                if limitNum and limitNum > 0 and leftBuyNum <= 0 then -- 售罄的
                    local lbSoldOut = G_addLb(costNode, ccp(nodeW, 0), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                    nodeW = nodeW + G_getW(lbSoldOut)
                else
                    -- 代币图标
                    local coinSp = G_addSp(costNode, ccp(nodeW, 0), coinPic, {anchorCcp=ccp(0, 0.5), childNum=1})
                    coinSp:setScale(coinW/G_getW(coinSp))
                    nodeW = nodeW + coinW
    
                    -- 代币消耗数量
                    local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), price, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                    nodeW = nodeW + G_getW(ownNumLb)
                    if isEnough == false then
                        ownNumLb:setColor(G_ColorRed)
                    end
                end
                costNode:setContentSize(CCSizeMake(nodeW,1))
                costNode:setPosition(ccp(pic:getPositionX(), nodeY))

                -- 限购次数展示
                if limitNum and limitNum > 0 then
                    G_addLb(itemBg, ccp(pic:getPositionX(), 57), getlocal("ac_qgjz_lb15",{leftBuyNum,limitNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
                end

                -- 购买按钮
                local function btnHandler()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local function exchangeItem(num)

                        local totalCost = price*num
                        local function reqCallFunc()
                            self:updateUI()
                        end
                        -- 确认购买
                        local function confirmBuy()
                            acCskfVoApi:buyShopItem(itemIndex, num, reqCallFunc)
                        end

                        -- 确认提示
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmBuy,getlocal("dialog_title_prompt"),getlocal("ac_gpsj_lb13",{totalCost, rewardData.num*num, rewardData.name, self.shopProp.name}),nil,self.layerNum+1)
                    end
                    
                    local maxBuyNum
                    if leftBuyNum then
                        maxBuyNum = math.min(leftBuyNum, math.floor(ownPropNum/price))
                    else
                        maxBuyNum = math.min(50, math.floor(ownPropNum/price))
                    end
                    self:showBatchPurchaseSD(maxBuyNum, rewardData, price, self.shopProp, 0.4, itemIndex, exchangeItem)
                end
                local btnBuy = G_addBtn(itemBg, self.layerNum, ccp(pic:getPositionX(), 0), "", "ac_double112022_shopBtn.png", "ac_double112022_shopBtn.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=3})
                btnBuy:setEnabled(isEnough)

                if limitNum and limitNum > 0 and leftBuyNum <= 0 then -- 售罄的
                    btnBuy:setEnabled(false)
                end
            end
        end


        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

-- 批量购买弹板
function acCskfTab2:showBatchPurchaseSD(maxBuyNum, item, eachCost, costItem, iconScale, itemIndex, confirmCallFun)
    local function selectCallBack(selectNum)
        local totalCost = selectNum*eachCost
        confirmCallFun(selectNum, totalCost)
    end

    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("buy")
    params.width = 540
    params.height = 450
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = selectCallBack
    params.dataTb.item = item
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxBuyNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = { pic = costItem and costItem.pic or "IconGold.png", num = eachCost, scale = iconScale and iconScale or 1}
    G_showSelectNumNewSD(params)
end

function acCskfTab2:refreshItemNode()
    if self.itemBg and tolua.cast(self.itemBg, "LuaCCScale9Sprite") then
        self.itemBg:removeFromParentAndCleanup(true)
        self.itemBg = nil
    end

    local itemBg = G_addScale9Sp(self.bgLayer, ccp(30, G_SH-220), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(108, 32), {anchorCcp=ccp(0, 1), opacity=0, childNum=3})
    self.itemBg = itemBg

    local numBg = G_addSp(itemBg, ccp(20, G_getH(itemBg)/2), "ac_cskf_lbBg.png", {anchorCcp=ccp(0, 0.5), childNum=0, noTouch=true})
    local iconSize = 60

    -- 商店积分
    local shopProp = acCskfVoApi:getShopPropInfo()
    local itemSp1, iconScale = G_getItemIcon(shopProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
    itemSp1:setTouchPriority(-(self.layerNum-1)*20-7)
    itemSp1:setAnchorPoint(ccp(0.5, 0.5))
    itemSp1:setPosition(ccp(10, G_getH(itemBg)/2))
    itemBg:addChild(itemSp1, 1)

    local ownNum1 = acCskfVoApi:getAcItemNum(shopProp.key)
    local itemNumLb=G_addLb(itemBg, ccp(itemSp1:getPositionX()+iconSize/2 + 5, itemSp1:getPositionY()), "x"..FormatNumber(ownNum1), 20, {anchorCcp=ccp(0,0.5), childNum=1})
end

function acCskfTab2:updateUI(resetTvPos)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        self:refreshItemNode()
        self:initTopContent()
        if self ~= nil and self.tv ~= nil then
            if resetTvPos == true then
                self.tv:reloadData()
            else
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acCskfTab2:dispose()
    G_rp("public/acDouble112021/acDouble112021_2")
    G_rp("public/acDouble112022/acDouble112022Img")
    G_rj("public/acZbbk/ac_zbbk_tab2Banner.jpg")

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end