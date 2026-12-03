acJbtbDialog=commonDialog:new()

function acJbtbDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.topBgY = nil
    self.rechargeBg = nil--充值领奖条
    self.refreshItem = nil--刷新/开始按钮
    self.refreshTimesLb = nil--剩余刷新次数
    self.cardSpTb = {}
    self.cardSpAwardTb = {}
    self.cardPosSizeTb = {}
    self.fontSize = G_getLS(20,18)
    self.selectedCard = nil
    self.acEndCardIndex = nil
    self.acFlag = 0--是否正在执行动画
    self.acEndFlag = 0--是否正在终止动画,防止重复终止
    self.waitToOpen = 0--是否等待打开牌面
    self.appear = nil
    return nc
end

function acJbtbDialog:initTableView()
    self.panelLineBg:setVisible(false)

    self.appear = acJbtbVoApi:getAppear()
    local function clickBg()
        self:endActions()
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg=LuaCCSprite:createWithFileName("public/acjbtb/acjbtb_bg_v"..self.appear..".jpg",clickBg)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5,1))
    bg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-85)
    self.bgLayer:addChild(bg,1)
    bg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)

    local bgCircle=CCSprite:createWithSpriteFrameName("acjbtb_circle_v"..self.appear..".png")
    bgCircle:setAnchorPoint(ccp(0.5,0.5))
    bgCircle:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bgCircle,3)
    bgCircle:setTag(222)

    local bottomH = bg:getPositionY() - bg:getContentSize().height
    if bottomH > 20 then
        local addSp = LuaCCScale9Sprite:createWithSpriteFrameName("acjbtb_addBg_v"..self.appear..".png", CCRect(3, 2, 1, 1), clickBg)
        addSp:setAnchorPoint(ccp(0.5, 0))
        addSp:setPosition(ccp(G_VisibleSizeWidth*0.5, 20))
        self.bgLayer:addChild(addSp,2)
        addSp:setContentSize(CCSizeMake(bg:getContentSize().width, bottomH-20))
        addSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    end

    self.topBgY = bg:getPositionY() - 185
    
    local timeLabelX,timeLabelY = 196,bg:getPositionY() - 25
    local desTvW,desTvH,desTvY = 360,90,bg:getPositionY() - 170
    if self.appear == 2 then
        timeLabelY = timeLabelY - 5
        desTvH = desTvH + 20
        desTvY = desTvY - 20
    elseif self.appear == 3 then
        timeLabelX = 174
        timeLabelY = timeLabelY + 10
        desTvW = 300
        desTvH = desTvH - 20
        desTvY = desTvY + 30
        self.topBgY = self.topBgY + 10
    end

    local timeLabel = GetTTFLabel(getlocal("activity_timeLabel"), self.fontSize)
    timeLabel:setAnchorPoint(ccp(0.5, 1))
    timeLabel:setPosition(ccp(timeLabelX,timeLabelY))
    self.bgLayer:addChild(timeLabel,4)
    timeLabel:setColor(G_littleBtnColor)

    local timeLabel2 = GetTTFLabel(acJbtbVoApi:getTimeStr(), self.fontSize)
    timeLabel2:setAnchorPoint(ccp(0.5, 1))
    timeLabel2:setPosition(ccp(timeLabelX, timeLabel:getPositionY() - timeLabel:getContentSize().height-5))
    self.bgLayer:addChild(timeLabel2,5)
    timeLabel2:setColor(G_littleBtnColor)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(desTvW, desTvH), getlocal("acjbtb_desc_v"..self.appear), self.fontSize, kCCTextAlignmentLeft,G_littleBtnColor)
    self.bgLayer:addChild(desTv,6)
    desTv:setPosition(ccp(25, desTvY))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(10)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ",getlocal("acjbtb_info_2",{acJbtbVoApi:getFreeActCfg()}), " ",getlocal("acjbtb_info_1",{acJbtbVoApi:getFreeRefreshCfg(),acJbtbVoApi:getRefreshLimitCfg()}), " "}
        local vo = acJbtbVoApi:getAcVo()
        if vo and vo.acCfg and vo.acCfg.isShow and vo.acCfg.isShow == 1 then
            tabStr = {" ",getlocal("acjbtb_info_3"), " ",getlocal("acjbtb_info_2",{acJbtbVoApi:getFreeActCfg()}), " ",getlocal("acjbtb_info_1",{acJbtbVoApi:getFreeRefreshCfg(),acJbtbVoApi:getRefreshLimitCfg()}), " "}
        end

        local tabColor = {}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 1))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 45, timeLabelY))
    self.bgLayer:addChild(menuDesc,7)

    local function callBack()
        self:updateRecharge()
        self:showContent()
        self:updateUI()
    end
    acJbtbVoApi:refreshData(callBack)
end

function acJbtbDialog:showContent()
    local posY
    if self.rechargeBg then
        posY = self.rechargeBg:getPositionY()
    else
        posY = self.topBgY
    end
    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                -- print_r(sData, "getReportLog")
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acjbtb_no_history"), 30)
                    do return end
                end

                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        desc = getlocal("acjbtb_history_desc", {v[2],v[3]})
                        reward = FormatItem(v[4])
                        local colorTb = {nil, G_ColorYellowPro, nil}
                        table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                    end
                end
                local function sortFunc(a, b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time) > tonumber(b.time)
                    end
                end
                table.sort(record, sortFunc)
                local recordCount = SizeOfTable(record)
                if recordCount == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acjbtb_no_history"), 30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("acjbtb_history_title"), record, false, self.layerNum + 1, confirmHandler, true, 10)
            end
        end
        socketHelper:jbtb_getLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acjbtb_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    logSp:setAnchorPoint(ccp(0.5, 0.5))
    logSp:setPosition(G_VisibleSizeWidth - 60, posY-50)
    self.bgLayer:addChild(logSp,8)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), self.fontSize)
    logLb:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(logLb,9)
    logLb:setPosition(ccp(logSp:getPositionX(), logSp:getPositionY()-logSp:getContentSize().height*0.5))
    
    local cardSpace = 130
    local startY = 50
    local cardScale = 0.8
    local btnY = 60
    if G_isIphone5()==true or G_isIphoneX() == true then
        cardSpace = 170
        cardScale = 1
        posY = 120 + (posY - 120) * 0.5 + cardSpace * 1.5 - 50
        btnY = 80
    else
        if self.rechargeBg then
            cardSpace = 126
        end
        posY = 130 + cardSpace * 3
    end

    local bgCircle = tolua.cast(self.bgLayer:getChildByTag(222),"CCSprite")
    if bgCircle then
        bgCircle:setPositionY(posY-cardSpace * 1.5)
        bgCircle:setScale((cardSpace*3+100)/bgCircle:getContentSize().width)
    end

    local titleSpace = G_VisibleSizeWidth* 0.5 - 20
    local lotteryCostTitle = GetTTFLabel(getlocal("acjbtb_lottery_cost"),self.fontSize)
    if lotteryCostTitle:getContentSize().width > titleSpace then
        lotteryCostTitle = GetTTFLabelWrap(getlocal("acjbtb_lottery_cost"),self.fontSize,CCSizeMake(titleSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    end
    lotteryCostTitle:setAnchorPoint(ccp(0,0.5))
    lotteryCostTitle:setPosition(ccp(G_VisibleSizeWidth*0.5 - lotteryCostTitle:getContentSize().width,posY+lotteryCostTitle:getContentSize().height * 0.5 + 10))
    self.bgLayer:addChild(lotteryCostTitle,10)
    lotteryCostTitle:setTag(330)
    lotteryCostTitle:setVisible(false)

    local costPosX = G_VisibleSizeWidth*0.5
    local ticketSp = CCSprite:createWithSpriteFrameName("acjbtb_p_a1.png")
    ticketSp:setAnchorPoint(ccp(0,0.5))
    ticketSp:setScale(0.6)
    ticketSp:setPosition(ccp(costPosX,lotteryCostTitle:getPositionY()))
    self.bgLayer:addChild(ticketSp,11)
    ticketSp:setTag(331)
    ticketSp:setVisible(false)

    local ticketLb=GetTTFLabel("",self.fontSize)
    ticketLb:setAnchorPoint(ccp(0,0.5))
    ticketLb:setPosition(ccp(ticketSp:getPositionX()+ticketSp:getContentSize().width*0.6,lotteryCostTitle:getPositionY()))
    self.bgLayer:addChild(ticketLb,12)
    ticketLb:setTag(332)
    ticketLb:setVisible(false)

    costPosX = ticketLb:getPositionX()+ticketLb:getContentSize().width
    local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setAnchorPoint(ccp(0,0.5))
    goldSp:setPosition(ccp(costPosX,lotteryCostTitle:getPositionY()))
    self.bgLayer:addChild(goldSp,13)
    goldSp:setTag(333)
    goldSp:setVisible(false)

    local goldLb=GetTTFLabel("",self.fontSize)
    goldLb:setAnchorPoint(ccp(0,0.5))
    goldLb:setPosition(ccp(goldSp:getPositionX()+goldSp:getContentSize().width,lotteryCostTitle:getPositionY()))
    self.bgLayer:addChild(goldLb,14)
    goldLb:setTag(334)
    goldLb:setVisible(false)

    self.startLb = GetTTFLabelWrap("",G_getLS(30,22),CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.startLb:setAnchorPoint(ccp(0.5,0))
    self.startLb:setPosition(ccp(G_VisibleSizeWidth*0.5,lotteryCostTitle:getPositionY()+lotteryCostTitle:getContentSize().height * 0.5+10))
    self.bgLayer:addChild(self.startLb,15)
    self.startLb:setColor(ccc3(222,204,255))
    self.startLb:setVisible(false)

    for i=0,2 do
        for j=1,3 do
            self:showCard(i * 3 + j,G_VisibleSizeWidth * 0.5 - cardSpace + (j-1) * cardSpace,posY - cardSpace * 0.5 - i * cardSpace,cardScale)
        end
    end

    local function rewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acJbtbVoApi:showRewardDialog(self.layerNum+1)
    end
    local rewardItem = GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",rewardHandler,nil,getlocal("super_weapon_challenge_reward_preview"),G_t7)
    rewardItem:setAnchorPoint(ccp(0.5,0.5))
    local rewardBtn=CCMenu:createWithItem(rewardItem)
    rewardBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    rewardBtn:setPosition(160,btnY)
    self.bgLayer:addChild(rewardBtn,16)

    -- 剩余购买刷新次数
    self.refreshTimesLb=GetTTFLabelWrap("",self.fontSize,CCSizeMake(310,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.refreshTimesLb:setAnchorPoint(ccp(0.5,0))
    self.refreshTimesLb:setPosition(ccp(G_VisibleSizeWidth-160,btnY+40))
    self.bgLayer:addChild(self.refreshTimesLb,17)
    self.refreshTimesLb:setVisible(false)

    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.acFlag == 1 or self.acEndFlag == 1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acjbtb_more_tip"),30)
            do return end
        end        
        if acJbtbVoApi:checkIfWaitToStart() == true then
            self.refreshItem:setEnabled(false)
            local function goStartBack(ret)
                if ret == true then
                    self:cardAction(nil,0)
                end
                self:updateRefreshBtn()
                self:updateUI()
            end
            acJbtbVoApi:goStart(goStartBack)
        else
            local num,cost = acJbtbVoApi:getLastRefreshNumAndCost()
            local function refreshPoolBack(ret)
                if ret == true then
                    if cost > 0 then
                        G_dadian2("ac_jbtb_gem",cost)
                    end
                    self:cardAction(nil,0)--先关闭
                    self.waitToOpen = 1
                    self:tick()
                else
                    self:updateRefreshBtn()
                end
            end
            local function sureToRefresh()
                if cost > 0 and cost>playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost,nil)
                    do return end
                end
                acJbtbVoApi:refreshPool(cost,refreshPoolBack)
            end

            local function toRefresh()
                if num > 0 then
                    if cost > 0 then
                        local smallD=smallDialog:new()
                        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToRefresh,getlocal("dialog_title_prompt"),getlocal("acjbtb_refresh_prompt",{tonumber(cost)}),nil,self.layerNum+1)
                    else
                        sureToRefresh()
                    end
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acjbtb_refresh_noNum",{acJbtbVoApi:getRefreshLimitCfg()}),30)
                end
            end
            if acJbtbVoApi:checkIfInitedPool() == false or acJbtbVoApi:checkIfLotteryed() == true then
                toRefresh()
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),toRefresh,getlocal("dialog_title_prompt"),getlocal("acjbtb_refresh_noLottery"),nil,self.layerNum+1)
            end
        end
    end
    local btnStr,btnEnabled
    if acJbtbVoApi:checkIfWaitToStart() == true then
        btnStr = getlocal("acjbtb_btn_start")
        btnEnabled = true
    else
        btnStr = getlocal("dailyTaskFlush")
        local num = acJbtbVoApi:getLastRefreshNumAndCost()
        self.refreshTimesLb:setString(getlocal("alien_shop_buy_refresh_times",{num}))
        if num > 0 then
            btnEnabled = true
            self.refreshTimesLb:setColor(G_ColorWhite)
        else
            btnEnabled = false
            self.refreshTimesLb:setColor(G_ColorRed)
        end
        self.refreshTimesLb:setVisible(true)
        if acJbtbVoApi:checkIfInitedPool() == true then
            if acJbtbVoApi:checkIfCanLottery() == true then
                self.startLb:setString(getlocal("acjbtb_lotteryTip_v"..self.appear))
            else
                self.startLb:setString(getlocal("acjbtb_refreshTip"))
            end
        else
            self.startLb:setString(getlocal("acjbtb_initRefresh"))
        end
        self.startLb:setVisible(true)
    end
    self.refreshItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",btnClick,1,btnStr,G_t7,11)
    self.refreshItem:setAnchorPoint(ccp(0.5,0.5))
    self.refreshItem:setEnabled(btnEnabled)
    local refreshBtn=CCMenu:createWithItem(self.refreshItem)
    refreshBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    refreshBtn:setPosition(G_VisibleSizeWidth-160,btnY)
    self.bgLayer:addChild(refreshBtn,18)
end

function acJbtbDialog:showCard(showIndex,cardx,cardy,cardScale)
    local function clickCard(hd,fn,idx)
        self:clickCardToLottery(idx-100)
    end
    local reward,bigType = acJbtbVoApi:getCardRewardForShowByIndex(showIndex)
    local cardSp
    local iconSize,showNum = 90,true
    if reward then
        cardSp = CCSprite:createWithSpriteFrameName("acjbtb_card_v"..self.appear.."_0.png")
        if reward.type == "jbtb" and reward.key == "double" then
            iconSize = cardSp:getContentSize().width
            showNum = false
        end
        local icon = G_getItemIcon(reward,iconSize,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-8)
        icon:setPosition(getCenterPoint(cardSp))
        cardSp:addChild(icon,1)
        G_showPropDetail2(reward.key,icon,nil,nil,self.layerNum,nil,0,reward.type,-(self.layerNum-1)*20-9)
        if showNum == true then
            local numLb=GetTTFLabel("x"..FormatNumber(reward.num),self.fontSize)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(icon:getPositionX()+35,icon:getPositionY()-35)
            cardSp:addChild(numLb,2)
        end
        if bigType and bigType == 1 then
            local bigIcon = CCSprite:createWithSpriteFrameName("acjbtb_bigReward.png")
            bigIcon:setAnchorPoint(ccp(0.5,0.5))
            bigIcon:setPosition(ccp(cardSp:getContentSize().width-30,cardSp:getContentSize().height-35))
            cardSp:addChild(bigIcon,3)
        end
        self.cardSpAwardTb[showIndex] = cardSp
        self.cardSpTb[showIndex] = nil
    else
        cardSp = LuaCCSprite:createWithSpriteFrameName("acjbtb_card_v"..self.appear.."_1.png",clickCard)
        cardSp:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
        self.cardSpTb[showIndex] = cardSp
        self.cardSpAwardTb[showIndex] = nil
    end
    cardSp:setScale(cardScale)
    cardSp:setAnchorPoint(ccp(0.5,0.5))
    cardSp:setPosition(ccp(cardx,cardy))
    self.bgLayer:addChild(cardSp,20)
    cardSp:setTag(100+showIndex)
    self.cardPosSizeTb[showIndex] = {x=cardx,y=cardy,s=cardScale}
end

function acJbtbDialog:updateRecharge()
    if self.rechargeBg then
        self.rechargeBg:removeFromParentAndCleanup(true)
        self.rechargeBg = nil
    end
    local vo = acJbtbVoApi:getAcVo()
    if vo and vo.acCfg and vo.acCfg.isShow and vo.acCfg.isShow == 1 then
        local leftSpace,rightSpace = 100,160

        local function nilFunc()
        end
        local bgW,bgH = G_VisibleSizeWidth-20,0
        local lastNum = 0--剩余未领奖钻石
        local getNum = 0--可领取奖励数量
        local hadNum = 0--已领取奖励次数
        if vo.rechargeTb and SizeOfTable(vo.rechargeTb) > 1 then
            lastNum = tonumber(vo.rechargeTb[1])
            if vo.rechargeTb[2] then
                hadNum = tonumber(vo.rechargeTb[2])
                lastNum = lastNum - hadNum * vo.acCfg.rechargeNum
            end
            lastNum = math.max(0,lastNum)
            if lastNum >= vo.acCfg.rechargeNum then
                getNum = math.floor(lastNum/vo.acCfg.rechargeNum)
            end
            getNum = math.min(getNum,vo.acCfg.itemLimit - hadNum)
        end
        local hadNumLb = GetTTFLabelWrap(getlocal("ac_yurenjie_lab16",{hadNum,vo.acCfg.itemLimit}),self.fontSize,CCSizeMake(bgW-leftSpace-rightSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        local descLb = GetTTFLabelWrap(getlocal("acjbtb_recharge_desc",{vo.acCfg.rechargeNum,lastNum}),self.fontSize,CCSizeMake(bgW-leftSpace-rightSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        bgH = math.max(descLb:getContentSize().height + hadNumLb:getContentSize().height +40,leftSpace)
        self.rechargeBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
        self.rechargeBg:setContentSize(CCSizeMake(bgW,bgH))
        self.rechargeBg:setAnchorPoint(ccp(0.5,0))
        self.bgLayer:addChild(self.rechargeBg,19)
        self.rechargeBg:setPosition(ccp(G_VisibleSizeWidth*0.5,self.topBgY-bgH))

        local addBg = CCSprite:createWithSpriteFrameName("acjbtb_rewardBg_v"..self.appear..".jpg")
        if addBg then
            addBg:setAnchorPoint(ccp(0.5,0.5))
            addBg:setPosition(ccp(bgW*0.5,bgH*0.5))
            self.rechargeBg:addChild(addBg)
            addBg:setScaleX(bgW/addBg:getContentSize().width)
            addBg:setScaleY(bgH/addBg:getContentSize().height)
        end

        local getItem = FormatItem(vo.acCfg.rechargeGet)[1]
        local icon=G_getItemIcon(getItem,leftSpace-20,true,self.layerNum,nil,nil,nil,nil,nil,true)
        icon:setTouchPriority(-(self.layerNum-1)*20-6)
        icon:setPosition(ccp(leftSpace*0.5,bgH*0.5))
        self.rechargeBg:addChild(icon)

        hadNumLb:setAnchorPoint(ccp(0,1))
        self.rechargeBg:addChild(hadNumLb)
        hadNumLb:setPosition(ccp(leftSpace,bgH-20))

        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(ccp(leftSpace,(bgH-20-hadNumLb:getContentSize().height)*0.5))
        self.rechargeBg:addChild(descLb)
        -- descLb:setColor(titleColor)

        local function getRewardBack( ... )
            self:updateRecharge()
            self:updateUI()
        end
        local function rewardHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            acJbtbVoApi:getReward(getNum,getRewardBack)
        end   

        local getNumLb = GetTTFLabelWrap(getlocal("activity_fqdzz_get",{getNum}),self.fontSize,CCSizeMake(rightSpace,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)

        local rewardBtn=GetButtonItem("common_sy2_btn.png","common_sy2_btnDown.png","common_sy2_btnDown.png",rewardHandler,11,getlocal("daily_scene_get"),self.fontSize)
        rewardBtn:setAnchorPoint(ccp(0.5,0))
        local rewardMenu=CCMenu:createWithItem(rewardBtn)
        rewardMenu:setPosition(ccp(bgW - rightSpace*0.5,(bgH-getNumLb:getContentSize().height-rewardBtn:getContentSize().height-5)*0.5))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-7)
        self.rechargeBg:addChild(rewardMenu)

        getNumLb:setAnchorPoint(ccp(0.5,0))
        self.rechargeBg:addChild(getNumLb)
        getNumLb:setPosition(ccp(rewardMenu:getPositionX(),rewardMenu:getPositionY()+rewardBtn:getContentSize().height+5))

        if getNum >0 then 
            rewardBtn:setEnabled(true)
            getNumLb:setColor(G_ownedColor)
        else
            rewardBtn:setEnabled(false)
            getNumLb:setColor(G_notOwnedColor)
        end
    end
end

function acJbtbDialog:updateRefreshBtn()
    if self.refreshItem then
        local btnStr,btnEnabled
        if acJbtbVoApi:checkIfWaitToStart() == true then
            btnStr = getlocal("acjbtb_btn_start")
            btnEnabled = true
            self.refreshTimesLb:setVisible(false)
            self.startLb:setVisible(false)
        else
            btnStr = getlocal("dailyTaskFlush")
            local num = acJbtbVoApi:getLastRefreshNumAndCost()
            self.refreshTimesLb:setString(getlocal("alien_shop_buy_refresh_times",{num}))
            if num > 0 then
                btnEnabled = true
                self.refreshTimesLb:setColor(G_ColorWhite)
            else
                btnEnabled = false
                self.refreshTimesLb:setColor(G_ColorRed)
            end
            self.refreshTimesLb:setVisible(true)
            if acJbtbVoApi:checkIfInitedPool() == true then
                if acJbtbVoApi:checkIfCanLottery() == true then
                    self.startLb:setString(getlocal("acjbtb_lotteryTip_v"..self.appear))
                else
                    self.startLb:setString(getlocal("acjbtb_refreshTip"))
                end
            else
                self.startLb:setString(getlocal("acjbtb_initRefresh"))
            end
            self.startLb:setVisible(true)
        end
        local btnLb = tolua.cast(self.refreshItem:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setString(btnStr)
        end
        self.refreshItem:setEnabled(btnEnabled)
    end
end

function acJbtbDialog:updateUI()
    if self and self.bgLayer then
        local goldNum,ticketData = acJbtbVoApi:getLotteryCost()--本次抽奖需要消耗的劵和钻石数量
        local lotteryCostTitle = tolua.cast(self.bgLayer:getChildByTag(330),"CCLabelTTF")
        local ticketSp = tolua.cast(self.bgLayer:getChildByTag(331),"CCSprite")
        local ticketLb = tolua.cast(self.bgLayer:getChildByTag(332),"CCLabelTTF")
        local goldSp = tolua.cast(self.bgLayer:getChildByTag(333),"CCSprite")
        local goldLb = tolua.cast(self.bgLayer:getChildByTag(334),"CCLabelTTF")
        if acJbtbVoApi:checkIfCanLottery() == true then
            lotteryCostTitle:setVisible(true)
            local totalW = lotteryCostTitle:getContentSize().width
            if ticketData then
                ticketSp:setVisible(true)
                ticketLb:setString(ticketData[1].."/"..ticketData[2])
                ticketLb:setVisible(true)
                totalW = totalW + ticketSp:getContentSize().width*0.6+ticketLb:getContentSize().width
            end
            if goldNum then
                goldSp:setVisible(true)
                goldLb:setString("x"..goldNum)
                goldLb:setVisible(true)
                totalW = totalW + goldSp:getContentSize().width+goldLb:getContentSize().width
            end
            local addSpace = 0
            if G_VisibleSizeHeight < 1000 then
                addSpace = 50
            end
            lotteryCostTitle:setPositionX((G_VisibleSizeWidth-totalW)*0.5-addSpace)
            if ticketData then
                ticketSp:setPositionX(lotteryCostTitle:getPositionX() +lotteryCostTitle:getContentSize().width)
                ticketLb:setPositionX(ticketSp:getPositionX() + ticketSp:getContentSize().width*0.6)
                goldSp:setPositionX(ticketLb:getPositionX()+ticketLb:getContentSize().width)
            else
                goldSp:setPositionX(lotteryCostTitle:getPositionX() +lotteryCostTitle:getContentSize().width)
            end
            goldLb:setPositionX(goldSp:getPositionX()+goldSp:getContentSize().width)
        else
            lotteryCostTitle:setVisible(false)
            ticketSp:setVisible(false)
            ticketLb:setVisible(false)
            goldSp:setVisible(false)
            goldLb:setVisible(false)
        end
    end
end

--翻牌特效
function acJbtbDialog:turnCard(cardSp,cardIndex)
    local card2Xx,card2yy = self.cardPosSizeTb[cardIndex]["x"],self.cardPosSizeTb[cardIndex]["y"]
    
    local bhgySp = CCSprite:createWithSpriteFrameName("acjbtb_bhgy.png")
    bhgySp:setOpacity(0)
    bhgySp:setPosition(ccp(card2Xx,card2yy))
    self.bgLayer:addChild(bhgySp,19)

    local acArr=CCArray:create()
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy+3)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy-3)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy+3)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy-3)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy+3)))
    acArr:addObject(CCMoveTo:create(0.05,ccp(card2Xx,card2yy)))
    cardSp:runAction(CCSequence:create(acArr))


    local function onFlipHandler()
        if self.acFlag == 0 then
            do return end
        end
        if cardSp and cardSp:getParent() then
            cardSp:removeFromParentAndCleanup(true)
            self.cardSpTb[cardIndex]=nil

            local reward,bigType = acJbtbVoApi:getCardRewardForShowByIndex(cardIndex)
            local iconSize,showNum = 90,true
            local cardSp2 = CCSprite:createWithSpriteFrameName("acjbtb_card_v"..self.appear.."_0.png")
            if reward.type == "jbtb" and reward.key == "double" then
                iconSize = cardSp:getContentSize().width
                showNum = false
            end
            local icon = G_getItemIcon(reward,iconSize,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-8)
            icon:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(icon,1)
            -- icon:setFlipX(true)
            G_showPropDetail2(reward.key,icon,nil,nil,self.layerNum,nil,0,reward.type,-(self.layerNum-1)*20-9)
            if showNum == true then
                local numLb=GetTTFLabel("x"..FormatNumber(reward.num),self.fontSize)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(icon:getPositionX() + 35,icon:getPositionY()-35)
                cardSp2:addChild(numLb,2)
                -- numLb:setFlipX(true)
            end
            if bigType and bigType == 1 then
                local bigIcon = CCSprite:createWithSpriteFrameName("acjbtb_bigReward.png")
                bigIcon:setAnchorPoint(ccp(0.5,0.5))
                bigIcon:setPosition(ccp(cardSp2:getContentSize().width - 30,cardSp2:getContentSize().height-35))
                cardSp2:addChild(bigIcon,5)
                -- bigIcon:setFlipX(true)
            end
            
            local zmglSp = CCSprite:createWithSpriteFrameName("acjbtb_zmgl.png")
            zmglSp:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(zmglSp,3)

            local glqSp = CCSprite:createWithSpriteFrameName("acjbtb_glq.png")
            glqSp:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(glqSp,3)
            glqSp:setOpacity(0)

            local liziSp = CCSprite:createWithSpriteFrameName("acjbtb_lizi_11.png")
            liziSp:setPosition(ccp(cardSp:getContentSize().width*0.5-8, cardSp:getContentSize().height*0.5-3))
            cardSp2:addChild(liziSp,3)
            liziSp:setOpacity(0)
            liziSp:setScale(1.25)

            local hgSp = CCSprite:createWithSpriteFrameName("acjbtb_hg.png")
            hgSp:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(hgSp,3)
            hgSp:setOpacity(0)

            local bdSp = CCSprite:createWithSpriteFrameName("acjbtb_bd.png")
            bdSp:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(bdSp,3)
            bdSp:setOpacity(0)

            local ksq11 = CCSprite:createWithSpriteFrameName("acjbtb_ksq1.png")
            ksq11:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(ksq11,3)
            ksq11:setOpacity(0)

            local ksq12 = CCSprite:createWithSpriteFrameName("acjbtb_ksq1.png")
            ksq12:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(ksq12,3)
            ksq12:setOpacity(0)

            local ksq2 = CCSprite:createWithSpriteFrameName("acjbtb_ksq2.png")
            ksq2:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(ksq2,3)
            ksq2:setOpacity(0)
            
            local gcBackSp1 = CCSprite:createWithSpriteFrameName("acjbtb_gc.png")
            gcBackSp1:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(gcBackSp1,-1)
            gcBackSp1:setOpacity(0)

            local gcBackSp2 = CCSprite:createWithSpriteFrameName("acjbtb_gc.png")
            gcBackSp2:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(gcBackSp2,-1)
            gcBackSp2:setOpacity(0)

            local bhgySp = CCSprite:createWithSpriteFrameName("acjbtb_bhgy.png")
            bhgySp:setOpacity(0)
            bhgySp:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(bhgySp,-1)

            cardSp2:setTag(100+cardIndex)
            cardSp2:setScale(self.cardPosSizeTb[cardIndex]["s"])
            self.cardSpAwardTb[cardIndex]=cardSp2
            cardSp2:setPosition(ccp(card2Xx,card2yy))
            self.bgLayer:addChild(cardSp2,20)
            -- cardSp2:setFlipX(true)
            cardSp2:setScaleX(0.1)
            cardSp2:setScaleY(1.5)

            local function endAllAc()
                if self.acFlag == 0 then
                    do return end
                end
                if zmglSp then
                    zmglSp:stopAllActions()
                    zmglSp:removeFromParentAndCleanup(true)
                    zmglSp = nil
                end
                if glqSp then
                    glqSp:stopAllActions()
                    glqSp:removeFromParentAndCleanup(true)
                    glqSp = nil
                end

                if hgSp then
                    hgSp:stopAllActions()
                    hgSp:removeFromParentAndCleanup(true)
                    hgSp = nil
                end

                if bdSp then
                    bdSp:stopAllActions()
                    bdSp:removeFromParentAndCleanup(true)
                    bdSp = nil
                end

                if ksq11 then
                    ksq11:stopAllActions()
                    ksq11:removeFromParentAndCleanup(true)
                    ksq11 = nil
                end

                if ksq12 then
                    ksq12:stopAllActions()
                    ksq12:removeFromParentAndCleanup(true)
                    ksq12 = nil
                end

                if ksq2 then
                    ksq2:stopAllActions()
                    ksq2:removeFromParentAndCleanup(true)
                    ksq2 = nil
                end

                if gcBackSp1 then
                    gcBackSp1:stopAllActions()
                    gcBackSp1:removeFromParentAndCleanup(true)
                    gcBackSp1 = nil
                end

                if gcBackSp2 then
                    gcBackSp2:stopAllActions()
                    gcBackSp2:removeFromParentAndCleanup(true)
                    gcBackSp2 = nil
                end
                
                if bhgySp then
                    bhgySp:stopAllActions()
                    bhgySp:removeFromParentAndCleanup(true)
                    bhgySp = nil
                end
                if self.acEndCardIndex and self.acEndCardIndex == cardIndex then
                    self.acFlag = 0
                end
            end
            
            local function onFlipHandler2()
                if self.acFlag == 0 then
                    do return end
                end
                if zmglSp then
                    zmglSp:runAction(CCFadeTo:create(0.4,0))
                end
            end
            local callFunc=CCCallFuncN:create(onFlipHandler2)
            local acArr = CCArray:create()
            acArr:addObject(CCScaleTo:create(0.133,1,1))
            acArr:addObject(CCScaleTo:create(0.033,0.75,0.75))
            acArr:addObject(CCScaleTo:create(0.07,1.1,1.1))
            acArr:addObject(CCScaleTo:create(0.1,1,1))
            acArr:addObject(callFunc)
            cardSp2:runAction(CCSequence:create(acArr))


            local function glqShow()
                if self.acFlag == 0 then
                    do return end
                end
                glqSp:setOpacity(255)

                hgSp:setScale(5)
                hgSp:setScale(9)
                hgSp:setOpacity(255)
                hgSp:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.033,3),CCScaleTo:create(0.133,1,0)))

                bdSp:setOpacity(255)
                bdSp:setScale(2.5)
                bdSp:runAction(CCScaleTo:create(0.1,0))

               
                ksq11:setOpacity(255)
                ksq11:setScale(0.8)
                local acArr11=CCArray:create()
                acArr11:addObject(CCScaleTo:create(0.07,2))
                acArr11:addObject(CCSequence:createWithTwoActions(CCDelayTime:create(0.033),CCFadeTo:create(0.07,0)))
                ksq11:runAction(CCSpawn:create(acArr11))


                ksq12:setOpacity(255)
                local acArr12=CCArray:create()
                acArr12:addObject(CCScaleTo:create(0.1,1.1))
                acArr12:addObject(CCSequence:createWithTwoActions(CCDelayTime:create(0.07),CCFadeTo:create(0.03,0)))
                ksq12:runAction(CCSpawn:create(acArr12))

                ksq2:setOpacity(255)
                ksq2:setScale(1.2)
                local acArr2=CCArray:create()
                acArr2:addObject(CCScaleTo:create(0.2,1.4))
                acArr2:addObject(CCSequence:createWithTwoActions(CCDelayTime:create(0.1),CCFadeTo:create(0.1,0)))
                ksq2:runAction(CCSpawn:create(acArr2))


                gcBackSp1:setOpacity(255)
                local seq1 = CCSequence:createWithTwoActions(CCDelayTime:create(1.4),CCFadeTo:create(0.1,0))
                gcBackSp1:runAction(CCSpawn:createWithTwoActions(CCRotateTo:create(1.5,15),seq1))

                gcBackSp2:setOpacity(255)
                gcBackSp2:setRotation(180)
                local seq2 = CCSequence:createWithTwoActions(CCDelayTime:create(1.4),CCFadeTo:create(0.1,0))
                gcBackSp2:runAction(CCSequence:createWithTwoActions(CCSpawn:createWithTwoActions(CCRotateTo:create(1.5,165),seq2),CCCallFuncN:create(endAllAc)))

                bhgySp:setOpacity(255)
                bhgySp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.5),CCFadeTo:create(0.1,0)))
            end

            local function glqHide()
                if self.acFlag == 0 then
                    do return end
                end
                glqSp:runAction(CCFadeTo:create(0.5,0))

                liziSp:setOpacity(255)
                local liziArr = CCArray:create()
                for kk = 1, 11 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acjbtb_lizi_"..kk..".png")
                    if frame then
                        liziArr:addObject(frame)
                    end
                end
                local animation = CCAnimation:createWithSpriteFrames(liziArr)
                animation:setDelayPerUnit(0.07)
                liziSp:runAction(CCAnimate:create(animation))
            end

            local acArr=CCArray:create()
            acArr:addObject(CCDelayTime:create(0.133))
            acArr:addObject(CCCallFuncN:create(glqShow))
            acArr:addObject(CCDelayTime:create(1))
            acArr:addObject(CCCallFuncN:create(glqHide))
            glqSp:runAction(CCSequence:create(acArr))
        end
    end

    local function bhgyEnd()
        if bhgySp then
            bhgySp:stopAllActions()
            bhgySp:removeFromParentAndCleanup(true)
            bhgySp = nil
        end
        if self.acFlag == 0 then
            do return end
        end
        if cardSp and cardSp:getParent() then
            cardSp:stopAllActions()
            cardSp:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.1333,0.1,1.5),CCCallFuncN:create(onFlipHandler)))
        end
    end

    bhgySp:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.5,255),CCCallFunc:create(bhgyEnd)))
end

--可单点打开或关闭，可全部打开 全部关闭  cardIndex  牌编号  cardFlag 牌状态  0关闭 1打开
function acJbtbDialog:cardAction(cardIndex,cardFlag)
    if cardIndex then
        if (cardFlag == 1 and self.cardSpTb[cardIndex]) then
            self.acEndCardIndex = cardIndex
            self.acFlag = 1
            local reward,bigType = acJbtbVoApi:getCardRewardForShowByIndex(cardIndex)
            -- print("~~~~~~reward: ", bigType)
            -- G_dayin(reward)
            if reward and bigType >= 0 then
                if bigType > 0 then 
                    self:turnCard(self.cardSpTb[cardIndex],cardIndex)
                else
                    self:cardAction1(self.cardSpTb[cardIndex],cardIndex,0.15)
                end
            end
            do return end
        end
    else
        local lastIndex
        for i=1,9 do
            if (cardFlag == 0 and self.cardSpAwardTb[i]) or (cardFlag == 1 and self.cardSpTb[i]) then
                lastIndex = i
            end
        end
        if lastIndex then
            self.acEndCardIndex = lastIndex
            self.acFlag = 1
        else
            --没有需要执行的动画
            do return end
        end
    end
    for k=1,9 do
        if cardIndex == nil or cardIndex == k then
            local cardSp1=self.cardSpTb[k]
            local cardSp2 = self.cardSpAwardTb[k]
            if cardSp1 and cardFlag == 1 then
                self:cardAction1(cardSp1,k)
            elseif cardSp2 and cardFlag == 0 then
                self:cardAction2(cardSp2,k)
            end
        end             
    end
end

function acJbtbDialog:cardAction1(cardSp,cardIndex,acTime)
    if self.acFlag == 0 then
        do return end
    end
    if acTime == nil then
        acTime = 0.3
    end
    local function onFlipHandler()
        if self.acFlag == 0 then
            do return end
        end
        if cardSp and cardSp:getParent() then
            cardSp:stopAllActions()
            cardSp:removeFromParentAndCleanup(true)
            self.cardSpTb[cardIndex]=nil

            local reward,bigType = acJbtbVoApi:getCardRewardForShowByIndex(cardIndex)
            local iconSize,showNum = 90,true
            local cardSp2 = CCSprite:createWithSpriteFrameName("acjbtb_card_v"..self.appear.."_0.png")
            if reward.type == "jbtb" and reward.key == "double" then
                iconSize = cardSp:getContentSize().width
                showNum = false
            end
            local icon = G_getItemIcon(reward,iconSize,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-8)
            icon:setPosition(getCenterPoint(cardSp2))
            cardSp2:addChild(icon,1)
            icon:setFlipX(true)
            G_showPropDetail2(reward.key,icon,nil,nil,self.layerNum,nil,0,reward.type,-(self.layerNum-1)*20-9)
            if showNum == true then
                local numLb=GetTTFLabel("x"..FormatNumber(reward.num),self.fontSize)
                numLb:setAnchorPoint(ccp(0,0))
                numLb:setPosition(icon:getPositionX() - 35,icon:getPositionY()-35)
                cardSp2:addChild(numLb,2)
                numLb:setFlipX(true)
            end
            if bigType and bigType == 1 then
                local bigIcon = CCSprite:createWithSpriteFrameName("acjbtb_bigReward.png")
                bigIcon:setAnchorPoint(ccp(0.5,0.5))
                bigIcon:setPosition(ccp(30,cardSp2:getContentSize().height-35))
                cardSp2:addChild(bigIcon,3)
                bigIcon:setFlipX(true)
            end
            cardSp2:setTag(100+cardIndex)
            cardSp2:setScale(self.cardPosSizeTb[cardIndex]["s"])
            self.cardSpAwardTb[cardIndex]=cardSp2
            local card2Xx,card2yy = self.cardPosSizeTb[cardIndex]["x"],self.cardPosSizeTb[cardIndex]["y"]
            cardSp2:setPosition(ccp(card2Xx,card2yy))
            self.bgLayer:addChild(cardSp2,20)
            cardSp2:setFlipX(true)
            
            local function onFlipHandler2()
                if self.acFlag == 0 then
                    do return end
                end
                if self.acEndCardIndex and self.acEndCardIndex == cardIndex then
                    self.acFlag = 0
                end
            end
            local callFunc=CCCallFuncN:create(onFlipHandler2)
            local orbitCamera=CCOrbitCamera:create(acTime,1,0,90,90,0,0)
            local acArr=CCArray:create()
            acArr:addObject(orbitCamera)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            cardSp2:runAction(seq)
        end
    end
    -- print("in cardSp1~~~~~")
    local callFunc=CCCallFuncN:create(onFlipHandler)
    --旋转的时间，起始半径，半径差，起始z角，旋转z角差，起始x角，旋转x角差
    local angleDiff=12
    local angleDiffZ=90
    local orbitCamera=CCOrbitCamera:create(acTime,1,0,0,angleDiffZ,0,0)
    local acArr=CCArray:create()
    acArr:addObject(orbitCamera)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    cardSp:runAction(seq)
end

function acJbtbDialog:cardAction2(cardSp,cardIndex,acTime)
    if self.acFlag == 0 then
        do return end
    end
    if acTime == nil then
        acTime = 0.3
    end
    local function onFlipHandler21()
        if self.acFlag == 0 then
            do return end
        end
        if cardSp and cardSp:getParent() then
            cardSp:stopAllActions()
            cardSp:removeFromParentAndCleanup(true)
            self.cardSpAwardTb[cardIndex]=nil
        
            local function clickCard(hd,fn,idx)
                self:clickCardToLottery(idx-100)
            end
            local cardSp1=LuaCCSprite:createWithSpriteFrameName("acjbtb_card_v"..self.appear.."_1.png",clickCard)
            cardSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
            cardSp1:setTag(100+cardIndex)
            self.cardSpTb[cardIndex] = cardSp1
            cardSp1:setScale(self.cardPosSizeTb[cardIndex]["s"])
            local card2Xx,card2yy = self.cardPosSizeTb[cardIndex]["x"],self.cardPosSizeTb[cardIndex]["y"]
            cardSp1:setPosition(ccp(card2Xx,card2yy))
            self.bgLayer:addChild(cardSp1,20)                                 

            local function onFlipHandler222()
                if self.acFlag == 0 then
                    do return end
                end
                if self.acEndCardIndex and self.acEndCardIndex == cardIndex then
                    self.acFlag = 0
                end
            end
            local callFunc=CCCallFuncN:create(onFlipHandler222)
            local angleDiff=12
            local angleDiffZ=90
            -- if cardIndex==1 then
            --     angleDiffZ=angleDiffZ-angleDiff
            -- elseif cardIndex==2 then
            -- elseif cardIndex==3 then
            --     angleDiffZ=angleDiffZ+angleDiff
            -- end
            local orbitCamera2=CCOrbitCamera:create(acTime,1,0,0,angleDiffZ,0,0)
            
            local orbitCameraReverse2 = orbitCamera2:reverse()
            local acArr=CCArray:create()
            acArr:addObject(orbitCameraReverse2)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            cardSp1:runAction(seq)
        end
    end
    -- print("in cardSp2~~~~~")
    local callFunc=CCCallFuncN:create(onFlipHandler21)
    --旋转的时间，起始半径，半径差，起始z角，旋转z角差，起始x角，旋转x角差
    local orbitCamera2=CCOrbitCamera:create(acTime,1,0,90,90,0,0)
    local orbitCameraReverse2 = orbitCamera2:reverse()
    local acArr=CCArray:create()
    acArr:addObject(orbitCameraReverse2)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    cardSp:runAction(seq)
end

function acJbtbDialog:clickCardToLottery(cardIndex)
    if G_checkClickEnable()==false then
        do
            return
        end
    else
        base.setWaitTime=G_getCurDeviceMillTime()
    end
    PlayEffect(audioCfg.mouseClick)
    if self.acFlag == 1 then
        self:endActions()
        do return end
    end
    if self.selectedCard == nil then
        if acJbtbVoApi:checkIfCanLottery() == false then
            do return end
        end
        local goldNum,ticketData = acJbtbVoApi:getLotteryCost()--本次抽奖需要消耗的劵和钻石数量
        if goldNum and goldNum > 0 and goldNum>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,goldNum-playerVoApi:getGems(),self.layerNum+1,goldNum,nil)
            do return end
        end

        local function onRequestEnd(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.jbtb then
                acJbtbVoApi:updata(sData.data.jbtb)
                if goldNum and goldNum > 0 then
                    playerVoApi:setGems(playerVoApi:getGems()-goldNum)
                end
                if sData.data.jbtb.r then
                    local award=FormatItem(sData.data.jbtb.r) or {}
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num,false,true)
                    end
                    G_showRewardTip(award)
                end
                self:cardAction(self.selectedCard,1)
                self:updateUI()
                if goldNum and goldNum > 0 then
                    G_dadian2("ac_jbtb_lottery",1)
                    G_dadian2("ac_jbtb_gem",goldNum)
                end
            end
            self.selectedCard = nil
        end
        local function sureToLottery()
            self.selectedCard = cardIndex
            socketHelper:jbtb_lottery(cardIndex,onRequestEnd)
        end
        if goldNum and goldNum > 0 then
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToLottery,getlocal("dialog_title_prompt"),getlocal("acjbtb_lottery_prompt",{tonumber(goldNum)}),nil,self.layerNum+1)
        else
            sureToLottery()
        end
    end
end

function acJbtbDialog:tick()
    if acJbtbVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self.waitToOpen == 1 and self.acFlag == 0 and self.acEndFlag == 0 then
        self.waitToOpen = 0
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acjbtb_refresh_success"),30)
        --点击刷新后先将牌都翻转至背面，待请求回来后再翻开，若请求回来时牌还未全部翻至背面则强制翻转
        self:cardAction(nil,1)--后打开
        self:updateRefreshBtn()
        self:updateUI()
    end
end

function acJbtbDialog:endActions()
    if self.acFlag == 1 and self.acEndFlag == 0 then
        self.acEndFlag = 1
        self.acFlag = 0
        if self.cardSpTb then
            for k,v in pairs(self.cardSpTb) do
                if v and v:getParent() then
                    v:stopAllActions()
                    v:removeFromParentAndCleanup(true)
                    v=nil
                end
            end
            self.cardSpTb = {}
        end
        if self.cardSpAwardTb then
            for k,v in pairs(self.cardSpAwardTb) do
                if v and v:getParent() then
                    v:stopAllActions()
                    v:removeFromParentAndCleanup(true)
                    v=nil
                end
            end
            self.cardSpAwardTb = {}
        end
        for i=1,9 do
            self:showCard(i,self.cardPosSizeTb[i]["x"],self.cardPosSizeTb[i]["y"],self.cardPosSizeTb[i]["s"])
        end
        self.acEndFlag = 0
    end
end

function acJbtbDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.layerNum=nil
    self.topBgY = nil
    self.rechargeBg = nil--充值领奖条
    self.refreshItem = nil--刷新/开始按钮
    self.refreshTimesLb = nil--剩余刷新次数
    self.cardSpTb = nil
    self.cardSpAwardTb = nil
    self.cardPosSizeTb = nil
    self.fontSize = nil
    self.selectedCard = nil
    self.acEndCardIndex = nil
    self.acFlag = nil--是否正在执行动画
    self.acEndFlag = nil
    self.waitToOpen = nil--是否等待打开牌面
    self.appear = nil
end
