-- 活动仿生聚能炉 第1页 抽奖
acFsjnlDialogTab1={}

function acFsjnlDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acFsjnl/acFsjnlImage2")

    nc.fastTimes = 0
    nc.runFast = nil

	return nc
end

function acFsjnlDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acFsjnlDialogTab1:initContent()
	
    G_addSp_noPlist(self.bgLayer, "public/acFsjnl/acFsjnl_bkg_1.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    self.topBgSp = G_addSp_noPlist(self.bgLayer, "public/acFsjnl/acFsjnl_banner_index.png", ccp(G_SW/2,G_SH-160), {noTouch=true,anchorCcp=ccp(0.5,1), childNum=0})

    local rechargeDescStr =  getlocal("acFsjnl_rechargeDesc",{acFsjnlVoApi:getCfg("mincoin")[1],acFsjnlVoApi:getCfg("mincoin")[2],acFsjnlVoApi:getCfg("charge")[1],acFsjnlVoApi:getCfg("charge")[2]})
    G_addLabelView(self.topBgSp, self.layerNum, ccp(20, 37), CCSizeMake(320, 120), rechargeDescStr, {fontsize=G_getLS(20,16), lbType="left", verticalTextAlignment=kCCVerticalTextAlignmentCenter, touchNum=8, fColor=G_subTitleColor})

    local paramTb = {nil,nil,{acFsjnlVoApi:getCfg("need")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 4, "acFsjnl_tab1_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    local st, et = acFsjnlVoApi:getActiveDate()
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addWrapLb(self.topBgSp, ccp(G_getW(self.topBgSp)/2,G_getH(self.topBgSp)-10), str, G_getLS(22,18), 450, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top"})

    G_addSp(self.bgLayer, ccp(G_SW/2,0), "acSuperEquipLimit_bottom.png", {anchorCcp=ccp(0.5,0),childNum=0})

    self:refreshRechargeRwdBtn()

    self:initLottery()

    base:addNeedRefresh(self)
end

function acFsjnlDialogTab1:refreshRechargeRwdBtn()
    if G_isNull(self.rwdBtnMenu) == false then
        self.rwdBtnMenu:removeFromParentAndCleanup(true)
        self.rwdBtnMenu = nil
    end

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if acFsjnlVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
            do return end
        end
        if acFsjnlVoApi:getRechargeCanRewardNum() > 0 then
            local function rCallBack()
                self:refreshRechargeRwdBtn()
                self:initLotteryBtn()
            end
            acFsjnlVoApi:requestRechargeRwd(rCallBack)
        else
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(3)
        end
    end

    local btnPic = "newUI_btn5.png"
    local btnStr = getlocal("activity_bindcontinueRecharge_recharge")
    if acFsjnlVoApi:getRechargeCanRewardNum() > 0 then
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("activity_fqdzz_get",{acFsjnlVoApi:getRechargeCanRewardNum()})
    end
    local btnItem, btnMenu = G_addBtn(self.topBgSp, self.layerNum, ccp(G_getW(self.topBgSp)-20, 95), btnStr, btnPic, btnPic, clickBtnHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=8, scale = 0.8, fsize=G_getLS(20,16)})
    self.rwdBtnMenu = btnMenu
end

function acFsjnlDialogTab1:initLottery()

    if G_isNull(self.contentLayer) == false then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end

    self.contentLayer = CCLayer:create()
    self.contentLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.contentLayer,1)

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            acFsjnlVoApi:showLogSD(self.layerNum+1,self)
        elseif tag == 12 then
            acFsjnlVoApi:showRwdDisplaySD(self.layerNum+1,self)
        end
    end

    G_addBtn(self.contentLayer, self.layerNum, ccp(65, G_SH-410), nil, "adj_icon_record.png","adj_icon_record.png", clickBtnHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.contentLayer, self.layerNum, ccp(G_SW-65, G_SH-410), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickBtnHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), touchNum=8})

    self:initLotteryActionSp()
    self:initLotteryBtn()
    self:refreshEnergyPercent()
end

function acFsjnlDialogTab1:initLotteryBtn()
    
    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end

    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.btnLayer:setPosition(0, 0)
    self.contentLayer:addChild(self.btnLayer,1)

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acFsjnlVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
            do return end
        end

        local curPercent, curScore = acFsjnlVoApi:getEnergyPercent()
        local function rCallBack(clintres)
            if clintres then
                if self.parent and self.parent.startForbidTouch then
                    self.parent:startForbidTouch()
                end
                local function actionCallBack()
                    self:refreshEnergyPercent()
                    acFsjnlVoApi:showLotteryRwdSD(self.layerNum + 1, self, clintres)
                    if self.parent and self.parent.cancelForbidTouch then
                        self.parent:cancelForbidTouch()
                    end
                end
                local isFull = (curScore + (clintres[3] or 0)) >= 100
                self:showLotteryActionHandler(actionCallBack, isFull)
            end
            self:initLotteryBtn()
        end
        local num = tag == 15 and 10 or 1
        local free = nil
        if num == 1 and acFsjnlVoApi:checkHasFree() == true then
            free = true
        end
        local item = acFsjnlVoApi:getLotteryItem()
        if acFsjnlVoApi:getPropNum(item.key) < num and free ~= true then
            if acFsjnlVoApi:getBuyNumLeft() > 0 then
                acFsjnlVoApi:showBuyLotteryPropSD(self.layerNum+1, rCallBack)
            else
                G_showTipsDialog(getlocal("noenough_prop1"))
            end
            do return end
        end
        acFsjnlVoApi:requestLottery(rCallBack,num,free)
    end
    
    local oneBtnPic, oneBtnStr = "newUI_btn7.png", getlocal("acFsjnl_lottery_1")
    if acFsjnlVoApi:checkHasFree() == true then
        oneBtnPic = "newUI_btn10.png"
        oneBtnStr = getlocal("daily_lotto_tip_2")
    end
    local oneBtnItem = G_addBtn(self.btnLayer, self.layerNum, ccp(0,0), oneBtnStr, oneBtnPic,oneBtnPic, clickBtnHandler, {useBtn6=true, tag=14, anchorCcp=ccp(0.5,0.5), touchNum=8})
    oneBtnItem:setPosition(G_SW/4, 85)
    local tenBtnItem = G_addBtn(self.btnLayer, self.layerNum, ccp(0,0), getlocal("acFsjnl_lottery_2"), "newUI_btn8.png","newUI_btn8.png", clickBtnHandler, {useBtn6=true, tag=15, anchorCcp=ccp(0.5,0.5), touchNum=8})
    tenBtnItem:setPosition(G_SW*3/4, 85)

    local costItem = acFsjnlVoApi:getLotteryItem()
    local oneCostNumLb
    if acFsjnlVoApi:checkHasFree() ~= true then
        local oneCostSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(oneBtnItem)-20,G_getPy(oneBtnItem)+G_getH(oneBtnItem)/2+5), 40, costItem, {anchorCcp=ccp(1,0),touchNum=6,isShowNum=false, childNum=1, isNoBg=true})
        oneCostNumLb = G_addLb(self.btnLayer, ccp(G_getPx(oneCostSp)+5,G_getPy(oneCostSp)+20), FormatNumber(acFsjnlVoApi:getPropNum(costItem.key)).."/1", 22, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=acFsjnlVoApi:getPropNum(costItem.key)<1 and G_ColorRedFlower or G_ColorWhite})
    end

    local tenCostSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(tenBtnItem)-20,G_getPy(tenBtnItem)+G_getH(tenBtnItem)/2+5), 40, costItem, {anchorCcp=ccp(1,0),touchNum=6,isShowNum=false, childNum=1, isNoBg=true})
    local tenCostNumLb = G_addLb(self.btnLayer, ccp(G_getPx(tenCostSp)+5,G_getPy(tenCostSp)+20), FormatNumber(acFsjnlVoApi:getPropNum(costItem.key)).."/10", 22, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=acFsjnlVoApi:getPropNum(costItem.key)<10 and G_ColorRedFlower or G_ColorWhite})

    if acFsjnlVoApi:getBuyNumLeft() > 0 then

        local function clickBuyBtnHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if acFsjnlVoApi:checkIsDisplayStatus() == true then
                G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
                do return end
            end
            local function rCallBack()
                self:initLotteryBtn()
            end
            acFsjnlVoApi:showBuyLotteryPropSD(self.layerNum+1,rCallBack)
        end

        self.buyBtnItem2, self.buyBtnMenu = G_addBtn(self.btnLayer, self.layerNum, ccp(0, 0), nil, "newUI_plusBtn.png","newUI_plusBtn.png", clickBuyBtnHandler, {useBtn6=true, anchorCcp=ccp(0,0.5), touchNum=8})
        self.buyBtnItem2:setPosition(G_getPx(tenCostNumLb)+G_getW(tenCostNumLb)+5, G_getPy(tenCostNumLb))
        
        if oneCostNumLb then
            self.buyBtnItem1 = GetButtonItem6("newUI_plusBtn.png",clickBuyBtnHandler)
            self.buyBtnItem1:setAnchorPoint(ccp(0,0.5))
            self.buyBtnItem1:setPosition(G_getPx(oneCostNumLb)+G_getW(oneCostNumLb)+5, G_getPy(oneCostNumLb))
            self.buyBtnMenu:addChild(self.buyBtnItem1)
        end
    end
end

function acFsjnlDialogTab1:initLotteryActionSp()

    if G_isNull(self.contentLayer) == true then
        do return end
    end

    self.energyBoxSp = G_addSp(self.contentLayer, ccp(G_SW/2,G_SH-610), "acFsjnl_energy_box.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})

    self.effPosX = 340
    self.effPosY = G_getPy(self.energyBoxSp)
    local acitonLayer = CCLayer:create()
    acitonLayer:setContentSize(CCSizeMake(0,0))
    acitonLayer:setAnchorPoint(ccp(0,0))
    acitonLayer:setPosition(0,0)

    local energyBgSp = G_addSp(acitonLayer, ccp(self.effPosX,self.effPosY), "acFsjnl_energy_bg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    G_setBlendFunc(energyBgSp, GL_SRC_ALPHA, GL_ONE)

    local waterEffSp = G_addOneEff(acitonLayer, ccp(self.effPosX,self.effPosY), 10, "acFsjnl_waterEff_", {anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})

    self.stencilSize = CCSizeMake(100,240)
    -- 添加遮罩层
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_SW,G_SH))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,0)
    self.stencil=CCDrawNode:getAPolygon(self.stencilSize,1,1)
    self.stencil:setAnchorPoint(ccp(0,0))
    self.stencil:setPosition(self.effPosX-self.stencilSize.width/2,self.effPosY-self.stencilSize.height*1.5)
    clipper:setStencil(self.stencil) --遮罩
    clipper:addChild(acitonLayer)
    self.contentLayer:addChild(clipper,2)

    self.waterUpSp = G_addOneEff(self.contentLayer, ccp(self.effPosX,self.effPosY-self.stencilSize.height/2), 10, "acFsjnl_waterUp_", {delay=0.1,childNum=9,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})

    self.energyPercentBgSp = G_addSp(self.contentLayer, ccp(G_getPx(self.energyBoxSp)-G_getW(self.energyBoxSp)/2+220,self.effPosY-self.stencilSize.height/2), "acFsjnl_percent_bg.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=15})
    self.energyPercentLb = G_addWrapLb(self.energyPercentBgSp, ccp(40,G_getH(self.energyPercentBgSp)/2), " ", 22, 65, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="center"})
end

function acFsjnlDialogTab1:refreshEnergyPercent(percent)
    if self.parent and self.parent:checkCanRefresh() == true then
        
        local curPercent = percent or acFsjnlVoApi:getEnergyPercent()
        if self.stencil then
            local startPosY = self.effPosY - self.stencilSize.height*1.5
            local height = self.stencilSize.height * curPercent
            self.stencil:setPositionY(startPosY+height)
        end
        
        if G_isNull(self.energyPercentBgSp) == false then
            local startPosY = self.effPosY - self.stencilSize.height*0.5
            local height = self.stencilSize.height * curPercent
            self.energyPercentBgSp:setPositionY(startPosY+height)
        end

        if G_isNull(self.waterUpSp) == false then
            local startPosY = self.effPosY - self.stencilSize.height*0.5
            local height = self.stencilSize.height * curPercent
            self.waterUpSp:setPositionY(startPosY+height)
        end

        if G_isNull(self.energyPercentLb) == false then
            self.energyPercentLb:setString((curPercent * 100) .. "%")
        end
    end
end

function acFsjnlDialogTab1:showLotteryActionHandler(callBack, toFull)
    if toFull == true then
        local function acCallBack()
            local function fullCallBack()
                self:refreshEnergyPercent(0)
                local curPercent = acFsjnlVoApi:getEnergyPercent()
                self:showLotteryAction(callBack, curPercent)
            end
            self:showWaterFullAction(fullCallBack)
        end
        self:showLotteryAction(acCallBack, 1)
    else
        local curPercent = acFsjnlVoApi:getEnergyPercent()
        self:showLotteryAction(callBack, curPercent)
    end
end

function acFsjnlDialogTab1:showLotteryAction(callBack, curPercent)
    if self.parent and self.parent:checkCanRefresh() == true and G_isNull(self.waterUpSp) == false then

        if self.stencil then
            local x = G_getPx(self.stencil)
            local y = self.effPosY - self.stencilSize.height * 1.5 + self.stencilSize.height * curPercent
            local move = CCMoveTo:create(1, ccp(x, y))
            self.stencil:runAction(move)
        end

        if G_isNull(self.waterUpSp) == false then
            local x = G_getPx(self.waterUpSp)
            local y = self.effPosY - self.stencilSize.height * 0.5 + self.stencilSize.height * curPercent
            local move = CCMoveTo:create(1, ccp(x, y))
            self.waterUpSp:runAction(move)
        end

        if G_isNull(self.energyPercentBgSp) == false then
            local x = G_getPx(self.energyPercentBgSp)
            local y = self.effPosY - self.stencilSize.height * 0.5 + self.stencilSize.height * curPercent
            local move = CCMoveTo:create(1, ccp(x, y))
            local function endCallBack()
                self.runFast = nil
                if G_isNull(self.energyPercentLb) == false then
                    self.energyPercentLb:setString((curPercent * 100) .. "%")
                end
                if callBack then
                    callBack()
                end
            end
            local acFunc = CCCallFunc:create(endCallBack)
            self.energyPercentBgSp:runAction(G_getActionSequence({move, acFunc}))
            self.runFast = true
        end
    else
        if callBack then
            callBack()
        end
    end
end

function acFsjnlDialogTab1:showWaterFullAction(callBack)
    if self.parent and self.parent:checkCanRefresh() == true and G_isNull(self.contentLayer) == false then

        if G_isNull(self.waterPopSp) == true then
            self.waterPopSp = G_addSp(self.contentLayer, ccp(self.effPosX,self.effPosY), "acFsjnl_waterPop_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=9})
            G_setBlendFunc(self.waterPopSp, GL_SRC_ALPHA, GL_ONE)
        end

        if G_isNull(self.waterFullSp) == true then
            self.waterFullSp = G_addSp(self.contentLayer, ccp(self.effPosX,self.effPosY), "acFsjnl_waterFull_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=9})
            G_setBlendFunc(self.waterFullSp, GL_SRC_ALPHA, GL_ONE)
        end

        self.waterPopSp:setOpacity(0)
            
        local popAni = G_getImageSequenceAnimate("acFsjnl_waterPop_",1,10,0.1,false)
        local popAc = CCRepeat:create(popAni, 2)
        self.waterPopSp:runAction(popAc)

        local popFade1 = CCFadeIn:create(0.5)
        local popDelay = CCDelayTime:create(1)
        local popFade2 = CCFadeOut:create(0.5)
        local popSeq = G_getActionSequence({popFade1, popDelay, popFade2})
        self.waterPopSp:runAction(popSeq)

        local fullAni = G_getImageSequenceAnimate("acFsjnl_waterFull_",1,11,0.1,false)
        local fullDelay1 = CCDelayTime:create(0.5)
        local fullDelay2 = CCDelayTime:create(0.5)
        local function endCallBack()
            if callBack then
                callBack()
            end
        end
        local endFunc = CCCallFunc:create(endCallBack)
        local fullSeq = G_getActionSequence({fullDelay1, fullAni, fullDelay2, endFunc})
        self.waterFullSp:runAction(fullSeq)
    end
end

function acFsjnlDialogTab1:tick()
    
end

function acFsjnlDialogTab1:fastTick()

    if self.runFast ~= true then
        do return end
    end

    if self.fastTimes % 10 ~= 0 then -- 10帧刷新一次
        self.fastTimes = self.fastTimes + 1
        do return end
    end

    if self.parent and self.parent:checkCanRefresh() == true then
        if G_isNull(self.energyPercentBgSp) == false then
            local startY = self.effPosY - self.stencilSize.height * 0.5
            local maxY = self.effPosY + self.stencilSize.height * 0.5
            local diffY = G_getPy(self.energyPercentBgSp) - startY
            local percent = diffY / self.stencilSize.height
            if G_isNull(self.energyPercentLb) == false then
                self.energyPercentLb:setString(math.floor(percent * 100) .. "%")
            end
        end
    end
end

function acFsjnlDialogTab1:dispose()

    base:removeFromNeedRefresh(self)

    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acFsjnl/acFsjnl_bkg_1.jpg")
    G_rj("public/acFsjnl/acFsjnl_banner_index.png")
    G_rp("public/acFsjnl/acFsjnlImage2")
end
