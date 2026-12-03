-- 放大器共振 第1页 抽奖
acFdqgzDialogTab1={}

function acFdqgzDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acSuperEquipLimit_6/acSuperEquipLimit_6")
    G_ap("public/acFsjnl/acFsjnlImage1")
    nc.fastTimes = 0
    nc.runFast = nil

	return nc
end

function acFdqgzDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acFdqgzDialogTab1:initContent()
    local vo = acFdqgzVoApi:getAcVo()
    local acCfg = acFdqgzVoApi:getCfg()
    local bkgSp = G_addSp_noPlist(self.bgLayer, "public/acFdjgzBkg.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})
    self.topBgSp = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-220), "acFdqgz_banner_tab1.png", {anchorCcp=ccp(0.5,1), childNum=0})

    local st, et = acFdqgzVoApi:getActiveDate()
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH - 155), str, G_getLS(22,18), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center"})

    local paramTb = {nil,{acCfg.bigreward-1},{acCfg.spool[2], acCfg.bpool[2]},{acCfg.ranklim}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-190), 4, "acFdqgz_tab1_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    local reward = acFdqgzVoApi:getLotteryItem()
    G_addItem(self.topBgSp, self.layerNum, ccp(85, G_getH(self.topBgSp)*0.5), 100, reward, {anchorCcp=ccp(0.5,0.5),isShowNum=true, isNoBg=true})

    local getNum = acCfg.charge[2]
    local pjLv, qualityNum = acFdqgzVoApi:getAcInfo() 
    if qualityNum>=acCfg.qualim[1] then
        getNum = getNum + acCfg.qualim[2]
    end
    self.czLb = G_addWrapLb(self.topBgSp, ccp(300,G_getH(self.topBgSp)*0.5), getlocal("acFdqgz_tab1_desc", {(vo.gb or 0), acCfg.charge[1], getNum}), G_getLS(22,18), 280, {anchorCcp=ccp(0.5,0.5), childNum=5, lbType="center"})


    local posTb = {ccp(431, 544),ccp(326, 554),ccp(219, 547),ccp(120, 526),ccp(51, 451),ccp(187, 658),ccp(286, 665),ccp(386, 666),ccp(485, 655),ccp(575, 610)}
    self.fkSpTb = {}
    G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, 380), "acFdqgz_fdq.png", {anchorCcp=ccp(0.5,0.5),childNum=0})
    for i=1,10 do
        local fkSp = G_addSp(bkgSp, ccp(posTb[i].x, posTb[i].y), "acFdqgz_jsq.png", {anchorCcp=ccp(0.5,0.5),childNum=0})
        table.insert(self.fkSpTb, fkSp)
    end

    self:refreshRechargeRwdBtn()

    self:initLottery()

    base:addNeedRefresh(self)
end 

function acFdqgzDialogTab1:refreshRechargeRwdBtn()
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
        if acFdqgzVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
            do return end
        end
        if acFdqgzVoApi:getRechargeCanRewardNum() > 0 then
            local function rCallBack()
                self:refreshRechargeRwdBtn()
                self:initLotteryBtn()
                local vo = acFdqgzVoApi:getAcVo()
                local acCfg = acFdqgzVoApi:getCfg()
                local getNum = acCfg.charge[2]
                self.czLb:setString(getlocal("acFdqgz_tab1_desc", {(vo.gb or 0), acCfg.charge[1], getNum}))
                G_dadian2("ac_fdqgz_cz", 1)
            end
            acFdqgzVoApi:requestRechargeRwd(rCallBack)
        else
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(3)
        end
    end

    local vo = acFdqgzVoApi:getAcVo()
    local canDrawNum = acFdqgzVoApi:getRechargeCanRewardNum()
    local btnPic = "newUI_btn5.png"
    local btnStr = getlocal("activity_bindcontinueRecharge_recharge")
    if canDrawNum > 0 then
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("activity_fqdzz_get",{canDrawNum})
    end
    local btnItem, btnMenu = G_addBtn(self.topBgSp, self.layerNum, ccp(G_getW(self.topBgSp)-20, G_getH(self.topBgSp)*0.5), btnStr, btnPic, btnPic, clickBtnHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=5, fsize=G_getLS(20,16)})
    self.rwdBtnMenu = btnMenu
end

function acFdqgzDialogTab1:initLottery()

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
            acFdqgzVoApi:showLogSD(self.layerNum+1,self)
        elseif tag == 12 then
            acFdqgzVoApi:showRdDisplaySD(self.layerNum+1,self)
        end
    end

    G_addBtn(self.contentLayer, self.layerNum, ccp(65, G_SH-410), nil, "adj_icon_record.png","adj_icon_record.png", clickBtnHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.contentLayer, self.layerNum, ccp(65, G_SH-480), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickBtnHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), touchNum=8})

    self:initLotteryBtn()
end

function acFdqgzDialogTab1:initLotteryBtn()
    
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

        if acFdqgzVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
            do return end
        end

        local num = tag == 15 and 10 or 1
        local function rCallBack(clintres)
            if clintres then
                if self.parent and self.parent.startForbidTouch then
                    self.parent:startForbidTouch()
                end
                local function actionCallBack()
                    G_dadian2("ac_fdqgz_cj"..num, 1)
                    acFdqgzVoApi:showLotteryRwdSD(self.layerNum + 1, self, clintres)
                    if self.parent and self.parent.cancelForbidTouch then
                        self.parent:cancelForbidTouch()
                    end
                end
                self:playGetEff(actionCallBack, clintres[2])
            end
            self:initLotteryBtn()
        end
        local free = nil
        if num == 1 and acFdqgzVoApi:isFree() == true then
            free = true
        end
        local item = acFdqgzVoApi:getLotteryItem()
        if acFdqgzVoApi:getPropNum(item.key) < num and free ~= true then
            if acFdqgzVoApi:getBuyNumLeft() > 0 then
                acFdqgzVoApi:showBuyLotteryPropSD(self.layerNum+1, rCallBack)
            else
                G_showTipsDialog(getlocal("noenough_prop1"))
            end
            do return end
        end
        acFdqgzVoApi:requestLottery(rCallBack,num,free)
    end
    
    local cfg = acFdqgzVoApi:getCfg()

    local oneBtnPic, oneBtnStr = "newUI_btn7.png", getlocal("acFdqgz_lottery", {cfg.lotterytime[1]})
    if acFdqgzVoApi:isFree() == true then
        oneBtnPic = "newUI_btn10.png"
        oneBtnStr = getlocal("daily_lotto_tip_2")
    end
    local oneBtnItem = G_addBtn(self.btnLayer, self.layerNum, ccp(0,0), oneBtnStr, oneBtnPic,oneBtnPic, clickBtnHandler, {useBtn6=true, tag=14, anchorCcp=ccp(0.5,0.5), touchNum=8})
    oneBtnItem:setPosition(G_SW/4, 85)
    local tenBtnItem = G_addBtn(self.btnLayer, self.layerNum, ccp(0,0), getlocal("acFdqgz_lottery", {cfg.lotterytime[2]}), "newUI_btn8.png","newUI_btn8.png", clickBtnHandler, {useBtn6=true, tag=15, anchorCcp=ccp(0.5,0.5), touchNum=8})
    tenBtnItem:setPosition(G_SW*3/4, 85)

    local costItem = acFdqgzVoApi:getLotteryItem()
    local oneCostNumLb
    if acFdqgzVoApi:isFree() ~= true then
        local oneCostSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(oneBtnItem)-20,G_getPy(oneBtnItem)+G_getH(oneBtnItem)/2+5), 40, costItem, {anchorCcp=ccp(1,0),touchNum=6,isShowNum=false, childNum=1, isNoBg=true})
        oneCostNumLb = G_addLb(self.btnLayer, ccp(G_getPx(oneCostSp)+5,G_getPy(oneCostSp)+20), FormatNumber(acFdqgzVoApi:getPropNum(costItem.key)).."/1", 22, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=acFdqgzVoApi:getPropNum(costItem.key)<1 and G_ColorRedFlower or G_ColorWhite})
    end

    local tenCostSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(tenBtnItem)-20,G_getPy(tenBtnItem)+G_getH(tenBtnItem)/2+5), 40, costItem, {anchorCcp=ccp(1,0),touchNum=6,isShowNum=false, childNum=1, isNoBg=true})
    local tenCostNumLb = G_addLb(self.btnLayer, ccp(G_getPx(tenCostSp)+5,G_getPy(tenCostSp)+20), FormatNumber(acFdqgzVoApi:getPropNum(costItem.key)).."/10", 22, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=acFdqgzVoApi:getPropNum(costItem.key)<10 and G_ColorRedFlower or G_ColorWhite})

    if acFdqgzVoApi:getBuyNumLeft() > 0 then

        local function clickBuyBtnHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if acFdqgzVoApi:checkIsDisplayStatus() == true then
                G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
                do return end
            end
            local function rCallBack()
                self:initLotteryBtn()
            end
            acFdqgzVoApi:showBuyLotteryPropSD(self.layerNum+1,rCallBack)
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


function acFdqgzDialogTab1:playGetEff(callBack, rdTb)
    local getNum = SizeOfTable(rdTb)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:stopAllActions()
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 10)

    self.getRdSpTb = {}

    local function effOver()
        if self.getRdSpTb  then
            for k,v in pairs(self.getRdSpTb) do
                v:removeFromParentAndCleanup(true)
                v = nil
            end
        end
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:stopAllActions()
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        callBack()
    end

    local touchSp = G_addScale9Sp(self.effLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=effOver})

    local playTb = {1,2,3,4,5,6,7,8,9,10,1,2,3,4,5}
    local glowSp = G_addOneEff(self.effLayer, ccp(G_SW*0.5+10, G_SH-80-1057+411), 15, "acFdqgz_eff_glow", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), playTb=playTb, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
    glowSp:setOpacity(0)
    E_fadeIn(glowSp, 0.2)
    E_dealyFun(self.effLayer, 0.6, function()
        G_addOneEff(self.effLayer, ccp(G_SW*0.5+10, G_SH-80-1057+411), 8, "acFdqgz_eff_bigGlow", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
    end)
    E_dealyFun(self.effLayer, 1, function() E_fadeOut(glowSp, 0.5) end)

    local function rdOne(idx, isOne)
        local fkSp = self.fkSpTb[idx]
        local item = FormatItem(rdTb[isOne and 1 or idx],nil,true)[1]
        local iconW = 80
        local iconSp = G_addItem(fkSp, self.layerNum, ccp(G_getW(fkSp)*0.5,0), 100, item, {anchorCcp=ccp(0.5,0)})
        iconSp:setScale(0)
        table.insert(self.getRdSpTb, iconSp)
        E_moveTo(iconSp, ccp(G_getPx(iconSp), G_getPy(iconSp)+65), 0.3)
        E_scaleTo(iconSp, 0.7, 0.3)
        E_dealyFun(self.effLayer, 0.3, function()
            E_moveTo(iconSp, ccp(G_getPx(iconSp), G_getPy(iconSp)-20), 0.2)
            if isOne or (isOne==nil and idx==10) then
                E_dealyFun(self.effLayer, 0.3, function()
                    if self.effLayer then
                        effOver()
                    end
                end)
            end
        end)
    end
    local function playOne(idx, isOne)
        local fkSp = self.fkSpTb[idx]
        fkSp:setOpacity(0)
        local playTb = {1,2,3,4,5,6,7,8,8,8}
        G_addOneEff(fkSp, G_getC(fkSp), 10, "acFdqgz_eff_fk", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, playTb=playTb, isOne=true})
        G_addOneEff(fkSp, G_getC(fkSp), 10, "acFdqgz_eff_fkGlow", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true, callBack=function()
                fkSp:setOpacity(255)
                if self.effLayer then
                    rdOne(idx, isOne)
                end
            end})
    end
    E_dealyFun(self.effLayer, 1.3, function()
        if getNum==1 then
            playOne(math.random(1,10), true)
        else
            for i=1,getNum do
                playOne(i)
            end
        end
        
    end)

    
end

function acFdqgzDialogTab1:tick()
    
end

function acFdqgzDialogTab1:dispose()

    base:removeFromNeedRefresh(self)

    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil
    G_rp("public/acSuperEquipLimit_6/acSuperEquipLimit_6")
    G_rp("public/acFsjnl/acFsjnlImage1")
end
