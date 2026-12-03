-- 活动擦拭神像 第1页 抽奖
acCssxDialogTab1={}

function acCssxDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.fastTimes = 0
    nc.runFast = nil

	return nc
end

function acCssxDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acCssxDialogTab1:initContent()
	
    G_addSp_noPlist(self.bgLayer, "public/acCssx/acCssx_bkg_v1.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 5, "ac_cssx_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    local st, et = acCssxVoApi:getActiveDate()
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-160-10), str, G_getLS(22,18), 450, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top"})

    self:initLottery()

    base:addNeedRefresh(self)
end

function acCssxDialogTab1:initLottery()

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
            acCssxVoApi:showLogSD(self.layerNum+1,self)
        elseif tag == 12 then
            acCssxVoApi:showRwdDisplaySD(self.layerNum+1,self)
        elseif tag == 13 then
            local costGems = acCssxVoApi:getCfg("refGem")
            local function confirm()
                local function rCallBack()
                    G_showTipsDialog(getlocal("ac_jhsr_lb7"))
                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                    self:initRole()
                    self:initLotteryBtn()
                end
                acCssxVoApi:requestRefreshRole(rCallBack)
            end
            if costGems and costGems > playerVoApi:getGems() then
                GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+2,costGems)
            else
                G_showSureAndCancle2(self.layerNum+1,getlocal("ac_cssx_prompt1",{costGems}),confirm)
            end
        end
    end

    local btnItem1, btnMene = G_addBtn(self.contentLayer, self.layerNum, ccp(0, 0), nil, "adj_icon_record.png","adj_icon_record.png", clickBtnHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=8})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(G_SW-50, 280)

    local btnItem2 = GetButtonItem6("adj_icon_rewardPreview.png",clickBtnHandler)
    btnMene:addChild(btnItem2)
    btnItem2:setTag(12)
    btnItem2:setPosition(G_SW-50, 200)

    local btnItem3 = GetButtonItem6("acCssx_exchange.png",clickBtnHandler)
    btnMene:addChild(btnItem3)
    btnItem3:setTag(13)
    btnItem3:setPosition(60, 200)

    self:initRole()
    self:initLotteryBtn()
end

function acCssxDialogTab1:initRole()

    if G_isNull(self.contentLayer) == true then
        do return end
    end

    if G_isNull(self.roleLayer) == false then
        self.roleLayer:removeFromParentAndCleanup(true)
        self.roleLayer = nil
    end
    
    self.roleLayer = CCLayer:create()
    self.roleLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.roleLayer:setPosition(0, 0)
    self.contentLayer:addChild(self.roleLayer,1)

    local rolePosTb = {ccp(122, 766),ccp(306, 771),ccp(483, 766),ccp(85, 503),ccp(238, 547),ccp(391, 503),ccp(544, 546)}
    local shadowPosTb = {nil,nil,nil,ccp(88.5, 311.5),ccp(241.5, 354.5),ccp(394.5, 311.5),ccp(548.5, 354.5)}
    local roleNum = acCssxVoApi:getCfg("maxNum")
    for i = 1, roleNum, 1 do
        local roleData = acCssxVoApi:getRoleData(i)
        if roleData then
            local pos = rolePosTb[i]
            G_addSp(self.roleLayer, ccp(pos.x,G_SH-(1136-pos.y)), "acCssx_role"..roleData.rType.."_"..roleData.status..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, tag=10+i})
            local shadowPos = shadowPosTb[i]
            if shadowPos then
                G_addSp(self.roleLayer, ccp(shadowPos.x,G_SH-(1136-shadowPos.y)), "acCssx_shadow.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1})
            end
        end
    end
end

function acCssxDialogTab1:showAction(targetIdx, cb)
    
    if G_isNull(self.roleLayer) == true then
        do return end
    end

    local roleSp = tolua.cast(self.roleLayer:getChildByTag(10+targetIdx), "CCSprite")
    if roleSp then
        G_addOneEff(roleSp, ccp(G_getW(roleSp)*0.5, G_getH(roleSp)*0.5), 15, "acCssx_action_", {delay = 0.1, scale = 1, childNum=3, isblend=false, isOne=true})
        G_addOneEff(roleSp, ccp(G_getW(roleSp)*0.5, G_getH(roleSp)*0.5), 10, "acCssx_lightEff_", {delay = 0.1, scale = 1, childNum=2, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, delayTime1=0.5, isOne=true})

        local lightSp = G_addSp(roleSp, ccp(G_getW(roleSp)*0.5, G_getH(roleSp)*0.5), "acCssx_light.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE},})

        local acDelay = CCDelayTime:create(1)
        local acFade1 = CCFadeTo:create(0.5, 255)
        local acFade2 = CCFadeTo:create(0.5, 0)
        local function cbHander()
            if G_isNull(lightSp) == false then
                lightSp:removeFromParentAndCleanup(true)
                lightSp = nil
            end
            if cb then
                cb()
            end
        end
        local acFunc = CCCallFunc:create(cbHander)
        local seq = G_getActionSequence({ acDelay, acFade1, acFade2, acFunc })
        lightSp:runAction(seq)
    end
end

function acCssxDialogTab1:initLotteryBtn()
    
    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end

    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.btnLayer:setPosition(0, 0)
    self.contentLayer:addChild(self.btnLayer,1)

    local costItem = acCssxVoApi:getLotteryItem()

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 15 and acCssxVoApi:checkHasFree() == true then
            G_showTipsDialog(getlocal("ac_cssx_prompt2"))
            do return end
        end

        local isAll = tag == 15 and 1 or nil
        local roleIdxTb = acCssxVoApi:getNotLotteryRoleIdx(acCssxVoApi:getVoData("role"))

        local costPropNum = isAll == 1 and acCssxVoApi:getAllLotteryNeedPropNum() or 1
        local propEnough = costPropNum <= acCssxVoApi:getPropNum(costItem.key)
        if tag == 14 and acCssxVoApi:checkHasFree() == true then
        elseif propEnough == false then
            G_showTipsDialog(getlocal("noenough_prop1"))
            do return end
        end

        local function rCallBack(targetIdx, reward)
            local function actionCallBack()
                self:initRole()
                self:initLotteryBtn()
                if reward then
				    FormatItem2(reward, true, true)
			    end
            end
            if isAll == 1 then
                for k, v in pairs(roleIdxTb) do
                    if k == #roleIdxTb then
                        self:showAction(v, actionCallBack)
                    else
                        self:showAction(v)
                    end
                end
            elseif targetIdx ~= 0 then
                self:showAction(targetIdx, actionCallBack)
            else
                self:initRole()
                self:initLotteryBtn()
                if reward then
				    FormatItem2(reward, true, true)
			    end
            end
        end

        local isFree = nil
        if tag == 14 and acCssxVoApi:checkHasFree() == true then
            isFree = 1
        end
        acCssxVoApi:requestLottery(rCallBack,isAll,isFree)
    end
    
    local oneBtnPic, oneBtnStr = "newUI_btn7.png", getlocal("ac_cssx_lotteryBtn1")
    if acCssxVoApi:checkHasFree() == true then
        oneBtnPic = "newUI_btn10.png"
        oneBtnStr = getlocal("daily_lotto_tip_2")
    end
    local oneBtnItem = G_addBtn(self.btnLayer, self.layerNum, ccp(0,0), oneBtnStr, oneBtnPic,oneBtnPic, clickBtnHandler, {useBtn6=true, tag=14, anchorCcp=ccp(0.5,0.5), touchNum=8})
    oneBtnItem:setPosition(G_SW/4, 85)
    local allBtnItem = G_addBtn(self.btnLayer, self.layerNum, ccp(0,0), getlocal("ac_cssx_lotteryBtn2"), "newUI_btn8.png","newUI_btn8.png", clickBtnHandler, {useBtn6=true, tag=15, anchorCcp=ccp(0.5,0.5), touchNum=8})
    allBtnItem:setPosition(G_SW*3/4, 85)

    local oneCostNumLb
    if acCssxVoApi:checkHasFree() ~= true then
        local oneCostSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(oneBtnItem)-20,G_getPy(oneBtnItem)+G_getH(oneBtnItem)/2+5), 40, costItem, {anchorCcp=ccp(1,0),touchNum=6,isShowNum=false, childNum=1, isNoBg=true})
        oneCostNumLb = G_addLb(self.btnLayer, ccp(G_getPx(oneCostSp)+5,G_getPy(oneCostSp)+20), FormatNumber(acCssxVoApi:getPropNum(costItem.key)).."/1", 22, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=acCssxVoApi:getPropNum(costItem.key)<1 and G_ColorRedFlower or G_ColorWhite})
    end

    local needPropNum = acCssxVoApi:getAllLotteryNeedPropNum()
    local allCostSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(allBtnItem)-20,G_getPy(allBtnItem)+G_getH(allBtnItem)/2+5), 40, costItem, {anchorCcp=ccp(1,0),touchNum=6,isShowNum=false, childNum=1, isNoBg=true})
    local tenCostNumLb = G_addLb(self.btnLayer, ccp(G_getPx(allCostSp)+5,G_getPy(allCostSp)+20), FormatNumber(acCssxVoApi:getPropNum(costItem.key)).."/"..needPropNum, 22, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=acCssxVoApi:getPropNum(costItem.key)<needPropNum and G_ColorRedFlower or G_ColorWhite})
end

function acCssxDialogTab1:tick()
    
end

function acCssxDialogTab1:dispose()

    base:removeFromNeedRefresh(self)

    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acCssx/acCssx_bkg_v1.jpg")
end
