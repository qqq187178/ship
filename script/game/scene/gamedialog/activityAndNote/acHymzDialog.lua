-- 活动 鸿运满载 主界面
acHymzDialog=commonDialog:new()

function acHymzDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.curCellIdx = nil

    G_ap("public/acHymz/acHymzImage1")
    return nc
end

function acHymzDialog:initContent()
    
    G_addSp_noPlist(self.bgLayer, "public/acHymz/acHymz_bkg_1.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {nil,{(acHymzVoApi:getCfg("maxDisc")*100)}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-110), 3, "acHymz_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    local st1, et1 = acHymzVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-110+2), getlocal("activity_timeLabel"), G_getLS(20,18), 400, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-110-2), activityVoApi:getActivityTimeStr(st1, et1), G_getLS(20,18), 400, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", isBold=true})

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            acHymzVoApi:showLogSD(self.layerNum+1,self)
        elseif tag == 12 then
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
    end

    local logBtnItem, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "adj_icon_record.png", "adj_icon_record.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), tag=11})
    logBtnItem:setPosition(60, G_getLS(120,60)+20)

    local tjlbBtnItem = GetButtonItem6("tjlb_enterIcon.png",btnHandler)
    tjlbBtnItem:setPosition(G_SW-60, G_getPy(logBtnItem))
    btnMenu:addChild(tjlbBtnItem)
    tjlbBtnItem:setTag(12)

    self:initTop()
    self:initBottom()
    self:initBtn()
end

function acHymzDialog:initTop(showAction)

    if G_isNull(self.topNode) == false then
        self.topNode:removeFromParentAndCleanup(true)
        self.topNode = nil
    end
    
    self.topNode = CCNode:create()
    self.topNode:setPosition(G_SW/2, G_SH-135)
    self.bgLayer:addChild(self.topNode, 1)

    local topBgSp = G_addSp(self.topNode, ccp(0, 0), "acHymz_topBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    G_addWrapLb(topBgSp, ccp(G_getW(topBgSp)/2, G_getH(topBgSp)-45), getlocal("ac_nzcx_tab1"), G_getLS(22,18), 350, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local saleSp = G_addSp(topBgSp, ccp(29, G_getH(topBgSp)-62), "acHymz_saleBg.png", {noTouch=true, anchorCcp=ccp(0,0), childNum=1})

    self.saleLb = G_addLb(saleSp, ccp(40, 32), getlocal("acHymz_sale1"), 20, {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.saleLb:setRotation(-15)

    if showAction == true then
        G_addOneEff(saleSp, ccp(G_getW(saleSp)/2, G_getH(saleSp)/2), 8, "acHymz_eff_bomb", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
    end

    local selectNum = 3
    local fixRwdTb = FormatItem(acHymzVoApi:getCfg("rewardList"), nil, true)
    local rwdNum = selectNum + #fixRwdTb
    local posXTb = G_getIconSequencePosx(2, 110, G_getW(topBgSp)/2, rwdNum)
    
    local function selectRwdHandler(p1,p2,tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local idx = tag - 100
        acHymzVoApi:showSelectRwdSD(self.layerNum+1,self,idx)
    end

    for i = 1, rwdNum, 1 do
        if i <= selectNum then
            local rwdItem = acHymzVoApi:getGiftSelectRwd(i)
            if rwdItem == nil then -- 未选择
                local selectBgSp = G_addTouchSprite(topBgSp, ccp(posXTb[i], G_getH(topBgSp)-120), "acHymz_selectBg2.png", {tag=100+i, layerNum=self.layerNum, callFun=selectRwdHandler, anchorCcp=ccp(0.5,0.5), childNum=1})

                G_addSp(selectBgSp, ccp(G_getW(selectBgSp)/2, G_getH(selectBgSp)/2), "newUI_plusBtn3.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})
            else
                G_addItem(topBgSp, self.layerNum, ccp(posXTb[i], G_getH(topBgSp)-120), 80, rwdItem, {anchorCcp=ccp(0.5,0.5),touchNum=1, isShowNum=true, childNum=1})

                G_addSp(topBgSp, ccp(posXTb[i]-40+5, G_getH(topBgSp)-120+40-5), "newUI_replaceFlag.png", {layerNum=self.layerNum, touchNum=6, tag=100+i, anchorCcp=ccp(0.5,0.5), childNum=2, scale=1.5, callFun=selectRwdHandler})
            end
        else
            local rwdItem = fixRwdTb[i-selectNum]
            G_addItem(topBgSp, self.layerNum, ccp(posXTb[i], G_getH(topBgSp)-120), 80, rwdItem, {anchorCcp=ccp(0.5,0.5),touchNum=6, isShowNum=true, childNum=1})
        end

    end

    local function btnHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acHymzVoApi:checkHadSelectRwd() == false then
            G_showTipsDialog(getlocal("acHymz_lotteryTip1"))
            do return end
        end

        local price = acHymzVoApi:getVoData("giftPrice")
        if playerVoApi:getGems() < price then
            GemsNotEnoughDialog(nil,nil,price-playerVoApi:getGems(),self.layerNum+2,price)
            do return end
        end

        local function confirm()
            local function rCallBack()
                self:initTop()
                self:initBottom()
            end
            acHymzVoApi:requestBuyGift(rCallBack)
        end

        local saleNum = acHymzVoApi:getVoData("sale") or 0
        local tipStr = saleNum > 0 and getlocal("acHymz_lotteryTip4",{acHymzVoApi:getVoData("giftPrice")}) or getlocal("acHymz_lotteryTip3")
        G_showSureAndCancle2(self.layerNum+1,tipStr,confirm)
    end

    local bookBtnItem = G_addBtn(topBgSp, self.layerNum, ccp(0, 0), nil, "newUI_btn4.png", "newUI_btn4.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5)})
    bookBtnItem:setPosition(G_getW(topBgSp)/2, 55)

    local iconSp2 = G_addSp(bookBtnItem, ccp(G_getW(bookBtnItem)/2-30, G_getH(bookBtnItem)/2), "IconGold.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})

    local priceLb2 = G_addLb(bookBtnItem, ccp(G_getPx(iconSp2)+20, G_getPy(iconSp2)), acHymzVoApi:getVoData("giftPrice"), 20, {anchorCcp=ccp(0,0.5), childNum=1})

    local saleNum = acHymzVoApi:getVoData("sale") or 0
    if saleNum > 0 then
        local iconSp1 = G_addSp(topBgSp, ccp(G_getW(topBgSp)/2-180, G_getPy(bookBtnItem)), "IconGold.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})

        local priceLb1 = G_addLb(topBgSp, ccp(G_getPx(iconSp1)+20, G_getPy(iconSp1)), acHymzVoApi:getCfg("initCost"), 20, {anchorCcp=ccp(0,0.5), childNum=1})

        G_addSp(topBgSp, ccp(G_getPx(priceLb1)+G_getW(priceLb1)/2, G_getPy(priceLb1)), "acHymz_redLine.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})

        self.saleLb:setString("-"..(saleNum*100).."%")
    end
    
end

function acHymzDialog:initBottom()
    
    if G_isNull(self.bottomNode) == false then
        self.bottomNode:removeFromParentAndCleanup(true)
        self.bottomNode = nil
    end
    
    self.bottomNode = CCNode:create()
    self.bottomNode:setPosition(G_SW/2, G_SH-390)
    self.bgLayer:addChild(self.bottomNode, 2)

    self:initSaleBar()

    local bgSp = G_addSp(self.bottomNode, ccp(0, 0), "acHymz_bottomBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1, tag=11})

    local sx, sy = 67, 112
    local xDiff, yDiff = 122, 134
    local posTb = {ccp(sx, sy), ccp(sx+xDiff, sy), ccp(sx+2*xDiff, sy), ccp(sx+3*xDiff, sy), ccp(sx+4*xDiff, sy), ccp(sx+4*xDiff, sy+yDiff), ccp(sx+4*xDiff, sy+2*yDiff), ccp(sx+3*xDiff, sy+2*yDiff), ccp(sx+2*xDiff, sy+2*yDiff), ccp(sx+xDiff, sy+2*yDiff), ccp(sx, sy+2*yDiff), ccp(sx, sy+yDiff),}

    local rwdTb = FormatItem(acHymzVoApi:getCfg("pool"), nil, true)
    for k, v in pairs(rwdTb) do
        
        local cellBgSp = G_addSp(bgSp, ccp(posTb[k].x, G_getH(bgSp)-posTb[k].y), "acHymz_rwdBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=100+k})

        G_addItem(cellBgSp, self.layerNum, ccp(G_getW(cellBgSp)/2, G_getH(cellBgSp)/2), 100, v, {anchorCcp=ccp(0.5,0.5),touchNum=3,childNum=1,showFdj=true,isNoBg=false,isShowNum=true})

        local borderSp = G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2, G_getH(cellBgSp)/2), "acHymz_eff_border.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, tag=22})
        G_setBlendFunc(borderSp, GL_SRC_ALPHA, GL_ONE)
        borderSp:setVisible(false)
    end
    
    -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acHymzVoApi:getJumpFlag()
        local setValue
        if temp == nil or temp == "" or tonumber(temp) == 0 then
            setValue = 1
            showSp1:setVisible(false)
            showSp2:setVisible(true)
        else
            setValue = 0
            showSp1:setVisible(true)
            showSp2:setVisible(false)
        end
        acHymzVoApi:setJumpFlag(setValue)
    end
    local touchBg = G_addSp(bgSp, ccp(G_getW(bgSp)/2, 160), "newUI_label_blackBg.png", {touchNum=6, layerNum=self.layerNum, callFun=jumpTouch, anchorCcp=ccp(0.5, 0.5), childNum=3})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_checkBg_1.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_checkFlag_1.png", {noTouch=true,anchorCcp=ccp(0.455, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=3})

    local jumpFlag = acHymzVoApi:getJumpFlag()
    showSp2:setVisible(tonumber(jumpFlag) == 1)

end

function acHymzDialog:initSaleBar()

    if G_isNull(self.bottomNode) == true then
        do return end
    end
    
    if G_isNull(self.saleBarSp) == false then
        self.saleBarSp:removeFromParentAndCleanup(true)
        self.saleBarSp = nil
    end

    local cur, max, percent = acHymzVoApi:getSaleSchedule()
    
    local percentStr = (cur*100).."%".." / "..(max*100).."%"

    self.saleBarSp = AddProgramTimer(self.bottomNode, ccp(30, 0-27), 101, 102, percentStr, "acHymz_barBg.png", "acHymz_bar.png", 103,nil,nil,nil,nil,4)
    self.saleBarSp:setPercentage(percent*100)

    G_addWrapLb(self.saleBarSp, ccp(-15,G_getH(self.saleBarSp)/2), getlocal("acHymz_saleSchedule"), G_getLS(20,16), 120, {anchorCcp=ccp(1,0.5), childNum=5, lbType="right", lbTypeV="center", isBold=true})
    
    local function showInfo()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cfg1 = acHymzVoApi:getCfg("randDisc")
        local cfg2 = acHymzVoApi:getCfg("maxDisc")
        G_addSmallTips(self.saleBarSp, ccp(G_getW(self.saleBarSp)+15-G_getLS(200, 300), G_getH(self.saleBarSp)/2), getlocal("acHymz_saleScheduleDesc",{(cfg1[1]*100),(cfg1[2]*100),(cfg2*100)}), self.layerNum+1, G_getLS(200, 300))
    end
    G_addSp(self.saleBarSp, ccp(G_getW(self.saleBarSp)+15, G_getH(self.saleBarSp)/2), "newUI_info_btn1.png", {layerNum=self.layerNum, touchNum=6, callFun=showInfo, anchorCcp=ccp(0,0.5), childNum=5})

end

function acHymzDialog:initBtn()

    if G_isNull(self.btnNode) == false then
        self.btnNode:removeFromParentAndCleanup(true)
        self.btnNode = nil
    end
    
    self.btnNode = CCNode:create()
    self.btnNode:setPosition(0, 0)
    self.bgLayer:addChild(self.btnNode, 1)

    local lotteryNumTb = acHymzVoApi:getCfg("drawTime")
    local costItem = FormatItem(acHymzVoApi:getCfg("drawProp"), nil, true)[1]

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acHymzVoApi:checkHadSelectRwd() == false then
            G_showTipsDialog(getlocal("acHymz_lotteryTip1"))
            do return end
        end

        local lotteryIdx = tag - 10
        local num = lotteryNumTb[lotteryIdx]

        if acHymzVoApi:getPropNum(costItem.key) < num then
            if num == 1 and acHymzVoApi:checkHasFree() == true then
            else
                G_showTipsDialog(getlocal("crazytank_material_notenough",{costItem.name}))
                do return end
            end
        end

        local function rCallBack(actionData)
            if self:checkCanRefresh() == true then
                if actionData then
                    local jumpFlag = acHymzVoApi:getJumpFlag()
                    if tonumber(jumpFlag) == 1 then
                        local tmp = {}
                        for k, v in pairs(actionData) do
                            local vv = FormatItem(v[2], nil, true)[1]
                            table.insert(tmp, vv)
                        end
                        FormatItem2(tmp, true, true, nil, self.bottomNode, nil, true)
                    else
                        self:actionHandler(actionData)
                    end
                end
                self:initTop(true)
                self:initSaleBar()
                -- 刷新道具信息
                self:initBtn()
            end
        end
        acHymzVoApi:requestLottery(rCallBack, lotteryIdx)
    end

    local btnStr = getlocal("acHymz_btn1",{lotteryNumTb[1]})
    local btnLbColor = G_ColorWhite
    if acHymzVoApi:checkHasFree() == true then
        btnStr = getlocal("daily_lotto_tip_2")
        btnLbColor = G_ColorEquipGreen
    end

    -- 1次
    local btnItem1, btnMenu, btnLb1 = G_addBtn(self.btnNode, self.layerNum, ccp(0, 0), btnStr, "acHymz_btn1.png", "acHdsg_btn1.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    btnItem1:setPosition(G_SW/2-95, G_getLS(120, 60))
    btnLb1:setColor(btnLbColor)


    if costItem and acHymzVoApi:checkHasFree() == false then

        local hasNum = acHymzVoApi:getPropNum(costItem.key)
        local needNum = costItem.num * lotteryNumTb[1]

        local propNumBgSp1 = G_addSp(btnItem1, ccp(G_getW(btnItem1)/2, G_getH(btnItem1)+10), "acHymz_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp1, self.layerNum, ccp(15,G_getH(propNumBgSp1)/2), 40, costItem, {anchorCcp=ccp(1,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp1, ccp(0, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), 100, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end

        local function showGetWay()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if acHymzVoApi:getCfg("buyLimit") - acHymzVoApi:getCostItemBuyNum() > 0 then
                local function buyCallBack()
                    G_showTipsDialog(getlocal("ac_hhjj_lb14"))
                    self:initBtn()
                end
                acHymzVoApi:showBuyPropSD(self.layerNum+1, buyCallBack)
            else
                G_showTipsDialog(getlocal("activity_limitdiscount_upMax"))
            end
        end
        G_addSp(propNumBgSp1, ccp(G_getW(propNumBgSp1)-2, G_getPy(iconSp)), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=showGetWay, anchorCcp=ccp(0,0.5), childNum=1})
    end

    -- 10次
    local btnItem2, btnLb2 = GetButtonItem6("acHymz_btn2.png",btnHandler,getlocal("acHymz_btn1",{lotteryNumTb[2]}),G_getLS(20,16),37)
    btnItem2:setPosition(G_SW/2+95, G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)

    if costItem then

        local hasNum = acHymzVoApi:getPropNum(costItem.key)
        local needNum = costItem.num * lotteryNumTb[2]

        local propNumBgSp2 = G_addSp(btnItem2, ccp(G_getW(btnItem2)/2, G_getH(btnItem2)+10), "acHymz_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp2, self.layerNum, ccp(15,G_getH(propNumBgSp2)/2), 40, costItem, {anchorCcp=ccp(1,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp2, ccp(0, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), 18, 100, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end

        local function showGetWay()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if acHymzVoApi:getCfg("buyLimit") - acHymzVoApi:getCostItemBuyNum() > 0 then
                local function buyCallBack()
                    G_showTipsDialog(getlocal("ac_hhjj_lb14"))
                    self:initBtn()
                end
                acHymzVoApi:showBuyPropSD(self.layerNum+1, buyCallBack)
            else
                G_showTipsDialog(getlocal("activity_limitdiscount_upMax"))
            end
        end
        G_addSp(propNumBgSp2, ccp(G_getW(propNumBgSp2)-2, G_getPy(iconSp)), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=showGetWay, anchorCcp=ccp(0,0.5), childNum=1})
    end
end

function acHymzDialog:playAction()
    
    if self.actionQueue == nil or self.actionQueue[1] == nil then
        self.curCellIdx = nil
        self:cancelForbidTouch()
        do return end
    end

    if G_isNull(self.bottomNode) == true then
        self:cancelForbidTouch()
        do return end
    end

    local data = G_clone(self.actionQueue[1])
    table.remove(self.actionQueue, 1)

    local theLastFlag = false
    if #self.actionQueue <= 0 then
        theLastFlag = true
    end

    local num, rwdCfg = data[1], data[2]
    local rwdMaxNum = SizeOfTable(FormatItem(acHymzVoApi:getCfg("pool"), nil, true))

    local bgSp = tolua.cast(self.bottomNode:getChildByTag(11), "CCSprite")
    if bgSp == nil then
        self:cancelForbidTouch()
        do return end
    end

    if self.curCellIdx == nil then
        self.curCellIdx = 0
    end
    
    local flag = true
    for i=1, num, 1 do
        local cellIdx = (self.curCellIdx + i - 1) % rwdMaxNum + 1
        local cellBgSp = tolua.cast(bgSp:getChildByTag(100+cellIdx), "CCSprite")
        if cellBgSp ~= nil then

            flag = false

            G_addOneEff(cellBgSp, ccp(G_getW(cellBgSp)/2, G_getH(cellBgSp)/2), 5, "acHymz_eff_light", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, delayTime1=0.1+(i-1)*0.1, fadeInTime=0.01})

            if i == num then
                local borderSp = tolua.cast(cellBgSp:getChildByTag(22), "CCSprite")
                if borderSp ~= nil then
                    borderSp:setVisible(true)
                    borderSp:setOpacity(0)

                    local delay1 = CCDelayTime:create(0.1+(i-1)*0.1)
                    local fade1 = CCFadeTo:create(0.2, 255)
                    local fade2 = CCFadeTo:create(0.2, 0)
                    local fade3 = CCFadeTo:create(0.2, 255)
                    local fade4 = CCFadeTo:create(0.2, 0)
                    local function endCallBack()
                        if G_isNull(borderSp) == false then
                            borderSp:setVisible(false)
                        end
                        FormatItem2(rwdCfg, true, true)
                        if i == num then
                            self.curCellIdx = self.curCellIdx + num
                            self:playAction()
                            if theLastFlag == true then
                                self:cancelForbidTouch()
                            end
                        end
                    end
                    local endFunc = CCCallFunc:create(endCallBack)
                    local seq = G_getActionSequence({delay1, fade1, fade2, fade3, fade4, endFunc})
                    borderSp:runAction(seq)
                end
            end
        end
    end

    if flag == true then
        self:cancelForbidTouch()
    end

end

function acHymzDialog:actionHandler(actionData)

    if actionData == nil or SizeOfTable(actionData) == 0 then
        do return end
    end
    
    self:startForbidTouch()

    local cfgRwdNum = SizeOfTable(FormatItem(acHymzVoApi:getCfg("pool"), nil, true))

    self.actionQueue = {}
    local cur = 1
    for k, v in pairs(actionData) do
        local num, rwd = 0, v[2]
        if k == 1 then -- 第一轮多转一圈
            num = v[1] + cfgRwdNum
        else
            if cur < v[1] then
                num = v[1] - cur
            else
                num = v[1] + cfgRwdNum - cur
            end
        end
        table.insert(self.actionQueue, {num, rwd})
        cur = v[1]
    end

    if #self.actionQueue > 0 then
        self:playAction()
    end

end

function acHymzDialog:initTableView()
    self.panelLineBg:setVisible(false)
    
    local function rCallBack()
        self:initContent()
    end
    acHymzVoApi:requestGet(rCallBack)
end

function acHymzDialog:dispose()
    -- base:removeFromNeedRefresh(self)

    G_rp("public/acHymz/acHymzImage1")
end