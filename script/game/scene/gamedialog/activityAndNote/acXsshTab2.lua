-- 下水试航 页签二：礼包
acXsshTab2=commonDialog:new()

function acXsshTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.selectGiftIdx = 1


    G_ap("public/acXssh/acXsshEff2")
    G_ap("public/acXssh/acXsshEff3")

    return nc
end


function acXsshTab2:dispose()

    G_rp("public/acXssh/acXsshEff2")
    G_rp("public/acXssh/acXsshEff3")
    G_rj("public/acXssh/ac_xssh_bkg2.jpg")

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acXsshTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acXsshTab2:initTableView()
    -- 底图
    G_addSp_noPlist(self.bgLayer, "public/acXssh/ac_xssh_bkg2.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})

    local sy=G_SH-185
    local fontSize = G_getLS(20, 18)
    local giftCfg = acXsshVoApi:getAcCfg("activebox")
    self.giftCfg = giftCfg

    -- 活动时间
    local timeStr1 = ""
    local vo=acXsshVoApi:getAcVo()
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	end

    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})

    -- i
    local rankCfg = acXsshVoApi:getAcCfg("ranking")
    local rankNeed = rankCfg[#rankCfg].need1
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 31, sy), 3, "ac_xssh_info", {childNum=1, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {rankNeed}}})

    -- 上边的页签按钮
    local tvH = 120
    local tvX = 25
    self.cellHight = 115
    self.tvW = G_SW - tvX*2
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, G_SH-320))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,1)
    -- 箭头
    local function arrowSwitch(a, b, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local toIdx
        if tag == 11 then
            toIdx = self.selectGiftIdx - 1
        else
            toIdx = self.selectGiftIdx + 1
        end
        if toIdx < 1 or toIdx > #self.giftCfg then
        else
            self.selectGiftIdx = toIdx

            self:updateUI()
        end
    end
    -- local arrY = G_SH-558
    -- local lArrow = G_addSp(self.bgLayer, ccp(30, arrY), "newUI_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, touchNum=5, callFun=arrowSwitch, tag=11})
    -- lArrow:setFlipX(true)
    -- local rArrow = G_addSp(self.bgLayer, ccp(G_SW-30, arrY), "newUI_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, touchNum=5, callFun=arrowSwitch, tag=22})
    -- -- 左右的奖励红点
    -- self.lRed = G_addSp(lArrow, ccp(20, G_getH(lArrow)-5), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5),childNum=3,noTouch=true})
    -- self.rRed = G_addSp(rArrow, ccp(G_getW(rArrow)-20, G_getH(rArrow)-5), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5),childNum=3,noTouch=true})

    self:refreshRedPoint()

end

function acXsshTab2:eventHandler(handler,fn,idx,cel)
    local itemWidth = 80
    local cellW = 120

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.giftCfg)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(cellW,115)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local itemIndex = idx + 1
        if self.giftCfg[itemIndex] then
            local function switchGift(a, b, tag)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                self.selectGiftIdx = tag

                self:updateUI()

            end

            -- 图标
            local iconBgPic = "ac_xssh_tab.png"
            if self.selectGiftIdx == itemIndex then
                iconBgPic = "ac_xssh_tabDown.png"
            end
            local iconBg = G_addSp(cell, ccp(cellW/2, 0), iconBgPic, {anchorCcp=ccp(0.5, 0), childNum=1, layerNum=self.layerNum, touchNum=3, tag=itemIndex, callFun=switchGift})
            local tabIcon = G_addSp(iconBg, ccp(G_getW(iconBg)/2, 65), "ac_xssh_giftTab"..itemIndex..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})

            -- 红点
            local rFlag = acXsshVoApi:getGiftRewardFlag(itemIndex)
            local rp = G_addSp(tabIcon, ccp(95, 75), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5),childNum=3,noTouch=true})
            rp:setVisible(rFlag == 0 and acXsshVoApi:isRewardTime() == false)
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

function acXsshTab2:refreshRedPoint()
    -- self.lRed:setVisible(false)
    -- self.rRed:setVisible(false)
    do return end
    local giftTb = acXsshVoApi:getGiftCfg()
    local gNum = #giftTb
    local curPage = self.selectGiftIdx
    local nextPage = curPage + 1
    local prePage = curPage - 1
    if self.lRed and G_isNull(self.lRed) == false then
        if prePage < 1 then
            self.lRed:setVisible(false)
        else
            self.lRed:setVisible(acXsshVoApi:getGiftRewardFlag(prePage) == 0)
        end
    end
    if self.rRed and G_isNull(self.rRed) == false then
        if nextPage > gNum then
            self.rRed:setVisible(false)
        else
            self.rRed:setVisible(acXsshVoApi:getGiftRewardFlag(nextPage) == 0)
        end
    end
end

-- 宝箱奖励展示
function acXsshTab2:addBottomInfo()
    if self.bottomLayer and G_isNull(self.bottomLayer, "CCLayer")==false then
        self.bottomLayer:removeFromParentAndCleanup(true)
        self.bottomLayer = nil
    end
    self.bottomLayer = CCLayer:create()
    self.bottomLayer:setPosition(ccp(0, 0))
    self.bottomLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.bottomLayer, 2)

    local selectGiftCfg = acXsshVoApi:getGiftCfg(self.selectGiftIdx)

    -- 宝箱展示图
    local showSp = G_addSp(self.bottomLayer, ccp(G_SW/2, G_SH-680), "ac_xssh_gift"..self.selectGiftIdx..".png", {anchorCcp=ccp(0.5, 0), childNum=1, noTouch=true})
    -- 宝箱特效
    local showColorIndex = math.min(self.selectGiftIdx, 5)
    local glowUpSp = G_addSp(self.bottomLayer, ccp(G_SW/2, G_SH-568), "ac_xssh_glow"..showColorIndex..".png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
    glowUpSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeTo:create(0.5, 255*0.4), CCFadeTo:create(0.5, 255)})))

    G_addOneEff(self.bottomLayer, ccp(G_SW/2, G_SH-580), 9, "ac_xssh_giftEff"..showColorIndex.."_", {startIdx=0,scale=1,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}, noTouch=true,childNum=0,anchorCcp=ccp(0.5, 0.5)})
    
    -- 具体奖励
    local rewardBg = G_addSp(self.bottomLayer, ccp(G_SW/2, G_SH-868), "ac_xssh_itemBg.png", {anchorCcp=ccp(0.5, 0), childNum=1, noTouch=true})
    local rTb = FormatItem(selectGiftCfg.r, nil, true)
    local itemW = 80
    local itemInterval = 20
    local beginX = (G_getW(rewardBg) - (itemW+itemInterval)*#rTb + itemInterval)/2 + itemW/2
    for k, v in pairs(rTb) do
        G_addItem(rewardBg, self.layerNum, ccp(beginX+(k-1)*(itemW+itemInterval), G_getH(rewardBg)/2), itemW, v, {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, showFdj=true})
    end
    -- 礼包标题
    local giftTitleBg = G_addSp(self.bottomLayer, ccp(G_SW, G_SH-417), "ac_xssh_gemTxtBg.png", {anchorCcp=ccp(1, 0), childNum=1, noTouch=true})
    G_addWrapLb(giftTitleBg, ccp(G_getW(giftTitleBg)-30, G_getH(giftTitleBg)/2), getlocal("ac_xssh_gift"..self.selectGiftIdx), G_getLS(50, 40), 550, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right",fColor=ccc3(255, 252, 180)})
    -- 礼包价值
    local valueBg = G_addSp(self.bottomLayer, ccp(G_SW, giftTitleBg:getPositionY()-3), "ac_xssh_valueBg.png", {anchorCcp=ccp(1, 1), childNum=1, noTouch=true})
    local lbDesc = G_addLb(valueBg, ccp(G_getW(valueBg)-90, G_getH(valueBg)/2), getlocal("ac_double112019_spGift_price1"), G_getLS(18,16), {anchorCcp=ccp(1, 0.5)})
    local goldIcon = G_addSp(valueBg, ccp(lbDesc:getPositionX(), lbDesc:getPositionY()), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1, noTouch=true})
    local lbNum = G_addLb(valueBg, ccp(goldIcon:getPositionX()+G_getW(goldIcon), goldIcon:getPositionY()), selectGiftCfg.show, G_getLS(18,16), {anchorCcp=ccp(0, 0.5), fColor=ccc3(255, 252, 180)})
    -- 购买按钮
    local btnY = G_SH-925
    local buyType = selectGiftCfg.weight -- （1免费  2钻石  3直购）
    local rFlag, curBuyNum = acXsshVoApi:getGiftRewardFlag(self.selectGiftIdx) -- 是否有可领取的奖励（0 可领奖 -1 没买 -2 已买完），当前已经购买的次数
    local btnStr = ""
    local btnPic = "ac_xssh_giftBuy.png"
    if rFlag == 0 then
        btnPic = "ac_xssh_giftBuy.png"
        btnStr = getlocal("daily_scene_get")
        if buyType == 3 then
            btnStr = getlocal("daily_lotto_tip_2")
        end
    elseif rFlag == -2 then
        btnStr = getlocal("soldOut")
        if buyType == 3 then
            btnStr = getlocal("activity_hadReward")
        end
    elseif rFlag == -1 then
        if buyType == 1 then -- 直购类型
            local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
            local moneyNum = RMBTb[selectGiftCfg.rechargeCN].rmb
            local payCfg=G_getPayCfg("platCfgStoreCfg")
            local mType=payCfg.moneyType[GetMoneyName()]
            if G_isZhCN() == false then
                moneyNum=G_getMoney_new(selectGiftCfg.rechargeGER)
            end
            btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
        end
    end

    local function buyFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acXsshVoApi:isRewardTime(true) == true then
            do return end
        end

        local function reqCallBack()
            self:updateUI()
        end

        if buyType == 1 then
            if rFlag == 0 then -- 领奖
                acXsshVoApi:getZGReward(self.selectGiftIdx, reqCallBack)
            else -- 购买
                local priceCN = selectGiftCfg.rechargeCN
                local priceDE = selectGiftCfg.rechargeGER
                local parStr=(zgmatchCfg.xssh+priceCN-1).."_"..self.selectGiftIdx
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
                        socketHelper:jzpy_testPay(parStr,callBack)
                    ----- 直购测试接口 --------
                else
                    if G_isGermony() == true then
                        parStr=(zgmatchCfg.xssh+priceDE-1).."_"..self.selectGiftIdx
                        G_goZeroPay(priceDE,parStr,self.layerNum+1)
                    else
                        vipVoApi:gotoRecharge_forZeroPay(priceCN, parStr)
                    end
                    G_closeAllCommonDialog()
                end
            end
        else
            local costGem = selectGiftCfg.dim or 0 -- 需要钻石的数量
            local function realBuy()
                acXsshVoApi:buy_gemGift(self.selectGiftIdx, reqCallBack, costGem)
            end
            if costGem > 0 then
                G_checkGem(costGem,getlocal("ac_jhxg_lb4",{costGem}),self.layerNum+1,realBuy)
            else
                realBuy()
            end
        end
    end

    local btnBuy = G_addBtn(self.bottomLayer,self.layerNum,ccp(G_SW/2, btnY),btnStr,btnPic,btnPic,buyFunc,{anchorCcp=ccp(0.5,0.5),lbTag=111})
    local btnLb = tolua.cast(btnBuy:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(74, 38, 0))
        btnLb:setPositionY(34)
    end
    if rFlag == -2 then
        btnBuy:setEnabled(false)
    end
    if selectGiftCfg.lim then -- 限购次数
        local buyLimit = selectGiftCfg.lim
        local lbStr = getlocal("ac_xssh_acLimit", {math.max(buyLimit-curBuyNum, 0), buyLimit})
        if selectGiftCfg.reset == 1 then
            lbStr = getlocal("ac_xssh_dailyLimit", {math.max(buyLimit-curBuyNum, 0), buyLimit})
        end
        G_addLb(btnBuy, ccp(G_getW(btnBuy)/2, G_getH(btnBuy)+20), lbStr, G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    end
    if rFlag == -1 then
        if buyType == 2 then -- 钻石购买
            local needGemCount = selectGiftCfg.dim -- 需要钻石的数量
            local ownGemCount = playerVoApi:getGems()
            local gemNeedNode = CCNode:create()
            gemNeedNode:setAnchorPoint(ccp(0.5, 0.5))
            btnBuy:addChild(gemNeedNode, 2)
            gemNeedNode:setPosition(ccp(G_getW(btnBuy)/2, 34))
    
            local nodeW = 0
            local iconSize = 40
            local gemIcon = G_addSp(gemNeedNode, ccp(0, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
            gemIcon:setScale(iconSize/G_getH(gemIcon))
        
            nodeW = nodeW + iconSize
            local numLb = G_addLb(gemNeedNode, ccp(nodeW, 0), needGemCount, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
            nodeW = nodeW + G_getW(numLb)
            gemNeedNode:setContentSize(CCSizeMake(nodeW,1))
            -- 字体颜色
            if ownGemCount >= needGemCount then
                numLb:setColor(ccc3(74, 38, 0))
            else
                numLb:setColor(G_ColorRed)
            end
        elseif buyType == 1 then -- 直购
            -- VIP点数
            local vipPic = G_addSp(btnBuy, ccp(btnBuy:getContentSize().width + 10, G_getH(btnBuy)/2), "vipPoint.png",{scale=0.5, anchorCcp=ccp(0, 0.5)})
            local vpNum = selectGiftCfg.vipPointGem
            if G_isZhCN() == false then
            else
                vpNum = selectGiftCfg.vipPointCN
            end
            G_addLb(vipPic, ccp(G_getW(vipPic) + 10, G_getH(vipPic)/2), vpNum, 40, {fColor=ccc3(255, 227, 122)})

        end
    end
end

function acXsshTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end

        self:addBottomInfo()
    end
end

function acXsshTab2:tick()
    local vo=acXsshVoApi:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
        if acXsshVoApi:isToday() == false then -- 重置每日限购箱子的购买次数
            local giftTb = acXsshVoApi:getGiftCfg()
            for k, v in pairs(giftTb) do
                if v.reset == 1 and vo.buy then
                    vo.buy[k] = {0, 0}
                end
            end
        end
    end
end