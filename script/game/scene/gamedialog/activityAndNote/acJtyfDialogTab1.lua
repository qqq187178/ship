-- 活动 军团研发 第1页 
acJtyfDialogTab1={}

function acJtyfDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.selectGoodIdx = nil

    G_ap("public/acJtyf/acJtyfEffImage1")
	return nc
end

function acJtyfDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acJtyfDialogTab1:initContent()

    G_addSp_noPlist(self.bgLayer, "public/acJtyf/acJtyf_bkg_1.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local propItem = FormatItem(acJtyfVoApi:getCfg("cProp"))[1]
    local paramTb = {nil,{propItem.name}}
    local infoItem = G_addInfoBtn(self.bgLayer, self.layerNum, ccp(0,0), 3, "ac_jtyf_tab1Info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5, labelCanScroll=true})
    infoItem:setPosition(G_SW-20, G_SH-190)

    local st1, et1 = acJtyfVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-170), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_acDateColor1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)-G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acJtyfVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_getPy(activeTimeLb) - G_getH(activeTimeLb) - 3), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=G_acDateColor2, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            acJtyfVoApi:showRwdDisplaySD(self.layerNum+1,self.parent)
        elseif tag == 12 then
            acJtyfVoApi:showLogSD(self.layerNum+1,self.parent)
        elseif tag == 13 then
            G_showLotteryPercentSD({layerNum=self.layerNum+1, parent=self.parent, propList=acJtyfVoApi:getLotteryPercentList()})
        end
    end

    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", btnHandler, {useBtn6=true, touchNum=6, childNum=5, anchorCcp=ccp(0.5,0.5), tag=11})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(G_SW-45, G_getLS(210,100))

    local btnItem2 = GetButtonItem6("adj_icon_record.png",btnHandler)
    btnItem2:setPosition(45, G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)

    local btnItem3 = GetButtonItem6("newUI_btn24.png",btnHandler)
    btnItem3:setPosition(45, G_SH-260)
    btnMenu:addChild(btnItem3)
    btnItem3:setTag(13)

    -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acJtyfVoApi:getJumpFlag()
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
        acJtyfVoApi:setJumpFlag(setValue)
    end
    local posY = G_getPy(btnItem1) - 65
    local touchBg = G_addSp(self.bgLayer, ccp(G_SW/2, posY), "newUI_label_blackBg.png", {touchNum=6, layerNum=self.layerNum, callFun=jumpTouch, anchorCcp=ccp(0.5, 0.5), childNum=3})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_checkBg_1.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_checkFlag_1.png", {noTouch=true,anchorCcp=ccp(0.455, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(18, 18), {anchorCcp=ccp(0,0.5), childNum=3})
    local jumpFlag = acJtyfVoApi:getJumpFlag()
    showSp2:setVisible(tonumber(jumpFlag) == 1)

    self:initBtn()
    self:initGoodReward()
end

function acJtyfDialogTab1:initBtn()
    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end
    
    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.btnLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.btnLayer, 1)

    local btnPosY = G_getLS(210, 90)

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acJtyfVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("acOver"))
            do return end
        end

        local num = tag == 11 and 1 or 5
        local isFree = nil
        if num == 1 and acJtyfVoApi:checkHasFree() == true then
            isFree = true
        end

        local function rCallBack(clintres)
            if self and self.parent and self.parent:checkCanRefresh() == true then
                self.parent:startForbidTouch()
                if isFree ~= true then
                    local costGems = tag == 11 and acJtyfVoApi:getCfg("gem") or acJtyfVoApi:getCfg("fGem")
                    playerVoApi:setGems(playerVoApi:getGems() - costGems)
                end
                local function actionCb()
                    if clintres then
                        FormatItem2(clintres, true, true)
                    end
                    self:initBtn()
                    self.parent:cancelForbidTouch()
                end
                self:playLotteryEffect(tag-10, actionCb)
            end
        end
        acJtyfVoApi:requestLottery(rCallBack,num,isFree)
    end

    local btnPic = "newUI_btn5.png"
    local btnStr = getlocal("ac_jtyf_lotteryBtn",{1})
    if acJtyfVoApi:checkHasFree() == true then
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("daily_lotto_tip_2")
    end

    -- 转1次
    local btnItem1, btnMenu, btnLb1 = G_addBtn(self.btnLayer, self.layerNum, ccp(0, 0), btnStr, btnPic, btnPic, btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    btnItem1:setPosition(G_SW/2-110, btnPosY)

    local hasNum = playerVoApi:getGems()
    local needNum1 = acJtyfVoApi:getCfg("gem")

    if acJtyfVoApi:checkHasFree() == false then
        local iconSp1 = G_addSp(self.btnLayer, ccp(G_getPx(btnItem1)-45, G_getPy(btnItem1)+G_getH(btnItem1)/2+15), "IconGold.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        local numLb1 = G_addLb(self.btnLayer, ccp(G_getPx(iconSp1)+22, G_getPy(iconSp1)), getlocal("ac_redbagback_lb3",{FormatNumber(hasNum),needNum1}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

        if hasNum >= needNum1 then
            numLb1:setColor(G_ColorEquipGreen)
        else
            numLb1:setColor(G_ColorRedFlower)
        end
    end

    -- 转5次
    local btnItem2, btnLb2 = GetButtonItem6("newUI_btn4.png",btnHandler,getlocal("ac_jtyf_lotteryBtn",{5}),G_getLS(20,16),37)
    btnItem2:setPosition(G_SW/2+110, G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)

    local needNum2 = acJtyfVoApi:getCfg("fGem")

    local iconSp2 = G_addSp(self.btnLayer, ccp(G_getPx(btnItem2)-45, G_getPy(btnItem2)+G_getH(btnItem2)/2+15), "IconGold.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local numLb2 = G_addLb(self.btnLayer, ccp(G_getPx(iconSp2)+22, G_getPy(iconSp2)), getlocal("ac_redbagback_lb3",{FormatNumber(hasNum),needNum2}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

    if hasNum >= needNum2 then
        numLb2:setColor(G_ColorEquipGreen)
    else
        numLb2:setColor(G_ColorRedFlower)
    end
end

function acJtyfDialogTab1:initGoodReward()
    
    if G_isNull(self.rwdNode) == false then
        self.rwdNode:removeFromParentAndCleanup(true)
        self.rwdNode = nil
    end
    
    self.rwdNode = G_addNode(self.bgLayer, ccp(0, 0), {childNum=1})

    local rwdBgSp = G_addSp(self.rwdNode, ccp(G_SW/2, G_SH-225), "acJtyf_goodRwdBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    G_addWrapLb(rwdBgSp, ccp(G_getW(rwdBgSp)/2, G_getH(rwdBgSp)-29), getlocal("ac_jtyf_goodRwd"), G_getLS(24,18), G_getW(rwdBgSp)-30, {anchorCcp=ccp(0.5,0.5), childNum=1, isBold=true, lbType="center", lbTypeV="center"})

    self.selectGoodIdx = acJtyfVoApi:getGoodSelectIdx()

    local function clickSelectHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function selectCallBack()
            self.selectGoodIdx = acJtyfVoApi:getGoodSelectIdx()
            if self.selectGoodIdx and self.selectGoodIdx > 0 then
                G_showLoginLoading()
                self:initGoodReward()
                G_cancleLoginLoading()
            else
                self.selectGoodIdx = nil
            end
        end
        acJtyfVoApi:showSelectRwdSD(self.layerNum,self.parent,self.selectGoodIdx,selectCallBack)
    end

    local selectBgSp = G_addTouchSprite(rwdBgSp, ccp(100, G_getH(rwdBgSp)-62-40), "iconBg_blue.png", {layerNum=self.layerNum, touchNum=6, callFun=clickSelectHandler, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})

    local costNum, limitNum = nil, nil
    if self.selectGoodIdx == nil then
        G_addSp(selectBgSp, ccp(G_getW(selectBgSp)/2, G_getH(selectBgSp)/2), "newUI_plusBtn3.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})
    else

        G_addSp(rwdBgSp, ccp(G_getPx(selectBgSp), G_getPy(selectBgSp)), "acJtyf_selectBorder.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})

        local cfg = acJtyfVoApi:getGoodRewardList(self.selectGoodIdx)
        if cfg then
            costNum = cfg.c
            limitNum = cfg.limit
            local propItem = FormatItem(cfg.r, nil, true)[1]
            if propItem then
                G_addItem(selectBgSp, self.layerNum, ccp(G_getW(selectBgSp)/2,G_getH(selectBgSp)/2), 100, propItem, {anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=true,childNum=1})
            end
        end

        G_addSp(rwdBgSp, ccp(G_getPx(selectBgSp)-40, G_getPy(selectBgSp)+40), "newUI_replaceFlag.png", {noTouch=true, anchorCcp=ccp(0.7,0.25), childNum=3, scale=1.25})
    end

    local function btnHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.selectGoodIdx == nil then
            G_showTipsDialog(getlocal("acJhsz_selectDesc"))
            do return end
        end
        -- 兑换道具
        local costItem = FormatItem(acJtyfVoApi:getCfg("cProp"), nil, true)[1]
        local hasNum = acJtyfVoApi:getPropNum(costItem.key)
        local needNum = costNum or 0
        if hasNum < needNum then
            G_showTipsDialog(getlocal("crazytank_material_notenough",{costItem.name}))
            do return end
        end
        if limitNum then
            local leftNum = limitNum - acJtyfVoApi:getGoodPropBuyTimes(self.selectGoodIdx)
            if leftNum <= 0 then
                G_showTipsDialog(getlocal("aw_stone_shop_no_item"))
                do return end
            end
        end
        local function rCallBack()
            G_showLoginLoading()
            self:initGoodReward()
            G_cancleLoginLoading()
        end
        acJtyfVoApi:requestExchange(rCallBack,1,self.selectGoodIdx)
    end
    local btnItem1, btnMenu, btnLb1 = G_addBtn(rwdBgSp, self.layerNum, ccp(0, 0), getlocal("activity_loversDay_tab2"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16)/0.75, scale=0.75})
    btnItem1:setPosition(280, G_getH(rwdBgSp)-108)

    -- 兑换道具
    local costItem = FormatItem(acJtyfVoApi:getCfg("cProp"), nil, true)[1]

    if costItem then
        
        local hasNum = acJtyfVoApi:getPropNum(costItem.key)
        local needNum = costNum or 0

        local iconSp = G_addItem(rwdBgSp, self.layerNum, ccp(G_getPx(btnItem1)-30,G_getPy(btnItem1)+G_getH(btnItem1)*btnItem1:getScale()/2+15), 40, costItem, {anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=false,isNoBg=true})

        self.propNumLb = G_addLb(rwdBgSp, ccp(G_getPx(iconSp)+22, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

        if hasNum >= needNum then
            self.propNumLb:setColor(G_ColorEquipGreen)
        else
            self.propNumLb:setColor(G_ColorRedFlower)
        end
    end

    if limitNum then
        local leftNum = limitNum - acJtyfVoApi:getGoodPropBuyTimes(self.selectGoodIdx)
        self.limitNumLb = G_addLb(rwdBgSp, ccp(G_getPx(btnItem1), G_getPy(btnItem1)-G_getH(btnItem1)*btnItem1:getScale()/2-2), getlocal("ac_fqzz_xiangou",{leftNum,limitNum}), G_getLS(19,16), {anchorCcp=ccp(0.5,1), childNum=1})
    end
end

function acJtyfDialogTab1:playLotteryEffect(flag,cb)

    if tonumber(acJtyfVoApi:getJumpFlag()) == 1 then
        if cb then
            cb()
        end
        do return end
    end
    
    G_addOneEff(self.bgLayer, ccp(125, G_SH-368), 10, "acJtyf_effLine1_", {delay = 0.1, scale = 1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})

    G_addOneEff(self.bgLayer, ccp(514, G_SH-350), 10, "acJtyf_effLine3_", {delay = 0.1, scale = 1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
    
    if flag == 1 then
        G_addOneEff(self.bgLayer, ccp(320, G_SH-568), 10, "acJtyf_effLight1_", {delay = 0.1, scale = 1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, delayTime1=0.39, fadeInTime=0.01, callBack=cb, isOne=true})
    elseif flag == 2 then

        G_addOneEff(self.bgLayer, ccp(125, G_SH-368), 10, "acJtyf_effLine2_", {delay = 0.1, scale = 1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, delayTime1=0.2, isOne=true})

        G_addOneEff(self.bgLayer, ccp(514, G_SH-350), 10, "acJtyf_effLine4_", {delay = 0.1, scale = 1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, delayTime1=0.2, isOne=true})

        G_addOneEff(self.bgLayer, ccp(320, G_SH-568), 10, "acJtyf_effLight2_", {delay = 0.1, scale = 1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, delayTime1=0.39, fadeInTime=0.01, callBack=cb, isOne=true})
    end
end

function acJtyfDialogTab1:tick()
    if G_isNull(self.propNumLb) == false then
        local needNum = 0
        if self.selectGoodIdx then
            local cfg = acJtyfVoApi:getGoodRewardList(self.selectGoodIdx)
            if cfg then
                needNum = cfg.c or 0
                if G_isNull(self.limitNumLb) == false and cfg.limit then
                    local leftNum = cfg.limit - acJtyfVoApi:getGoodPropBuyTimes(self.selectGoodIdx)
                    self.limitNumLb:setString(getlocal("ac_fqzz_xiangou",{leftNum, cfg.limit}))
                end
            end
        end
        -- 兑换道具
        local costItem = FormatItem(acJtyfVoApi:getCfg("cProp"), nil, true)[1]
        local hasNum = acJtyfVoApi:getPropNum(costItem.key)
        self.propNumLb:setString(getlocal("ac_redbagback_lb3",{hasNum, needNum}))
        if hasNum >= needNum then
            self.propNumLb:setColor(G_ColorEquipGreen)
        else
            self.propNumLb:setColor(G_ColorRedFlower)
        end
    end
end

function acJtyfDialogTab1:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rp("public/acJtyf/acJtyfEffImage1")
    G_rj("public/acJtyf/acJtyf_bkg_1.png")
end