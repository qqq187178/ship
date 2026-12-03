-- 活动 海钓时光 第2页 
acHdsgDialogTab2={}

function acHdsgDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.pointerAngle = 0

	return nc
end

function acHdsgDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    self.verStr = ""
    local acVo = acHdsgVoApi:getAcVo()
    if acVo and acVo.version > 1 then
        self.verStr = "_v"..acVo.version
        self.acVersion = acVo.version
    end

	self:initContent()

	return self.bgLayer
end

function acHdsgDialogTab2:initContent()
	
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/acHdsg/acHdsg_bkg2"..self.verStr..".jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    self.lightTb = {}
    local lightPosTb = {ccp(68,304), ccp(85,278), ccp(552,277), ccp(571,304)}
    if self.acVersion == 2 then
        lightPosTb = {ccp(75,315), ccp(95,290), ccp(555,288), ccp(575,315)}
    end
    for k, v in pairs(lightPosTb) do
        local pointLightSp = G_addSp(bgSp, ccp(v.x,G_getH(bgSp)-v.y), "acHdsg_table_light.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})
        table.insert(self.lightTb, pointLightSp)
        pointLightSp:setVisible(false)

        if k > 2 then
            pointLightSp:setFlipX(true)
        end
    end

    local function lightStartAction(sp)
        if G_isNull(sp) == false then
            local acFadeIn = CCFadeIn:create(0.5)
            local acFadeOut = CCFadeOut:create(0.5)
            local acSeq = CCSequence:createWithTwoActions(acFadeIn, acFadeOut)
            sp:runAction(CCRepeatForever:create(acSeq))
        end
    end

    lightStartAction(self.lightTb[1])
    lightStartAction(self.lightTb[3])

    local acDelay = CCDelayTime:create(0.5)
    local acFunc = CCCallFunc:create(function()
        lightStartAction(self.lightTb[2])
        lightStartAction(self.lightTb[4])
    end)
    local acSeq = CCSequence:createWithTwoActions(acDelay, acFunc)
    bgSp:runAction(acSeq)

    local paramTb = {}
    local infoStr = "ac_hdsg_lotteryInfo"
    if self.acVersion == 2 then
        infoStr = "ac_hdsg_lotteryInfo_v2_"
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 2, infoStr, {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    local vo = acHdsgVoApi:getAcVo()
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-160-10), str, G_getLS(20,18), 450, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", isBold=true})

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            acHdsgVoApi:showLogSD(self.layerNum+1,self)
        end
    end

    local btnItem1, btnMene = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "adj_icon_record.png","adj_icon_record.png", clickBtnHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=8})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(55, G_SH-257)

    self:initTurnTable()
    self:initBtn()

    -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acHdsgVoApi:getJumpFlag()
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
        acHdsgVoApi:setJumpFlag(setValue)
    end
    local posY = G_SH-772
    local fishX, fishY = G_SW/2, G_SH-482
    if self.acVersion == 2 then
        posY = G_SH-784
        fishX, fishY = G_SW/2 + 5, G_SH-493
    end
    local touchBg = G_addSp(self.drawLayer, ccp(G_SW/2, posY), "newUI_label_blackBg.png", {touchNum=6, layerNum=self.layerNum, callFun=jumpTouch, anchorCcp=ccp(0.5, 0.5), childNum=3})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_checkBg_1.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_checkFlag_1.png", {noTouch=true,anchorCcp=ccp(0.455, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(18, 18), {anchorCcp=ccp(0,0.5), childNum=3})
    local jumpFlag = acHdsgVoApi:getJumpFlag()
    showSp2:setVisible(tonumber(jumpFlag) == 1)

    local pointFishSp = G_addSp(self.bgLayer, ccp(fishX, fishY), "acHdsg_table_fish"..self.verStr..".png", {noTouch=true,anchorCcp=ccp(0.5, 0.5), childNum=10})

    local acRotate1 = CCRotateTo:create(0.5, 15)
    local acRotate2 = CCRotateTo:create(1, -15)
    local acRotate3 = CCRotateTo:create(0.5, 0)
    local seq = G_getActionSequence({acRotate1, acRotate2, acRotate3})
    pointFishSp:runAction(CCRepeatForever:create(seq))

end

function acHdsgDialogTab2:initTurnTable()
    
    if G_isNull(self.drawLayer) == false then
        self.drawLayer:removeFromParentAndCleanup(true)
        self.drawLayer = nil
    end

    self.drawLayer = CCLayer:create()
    self.drawLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.drawLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.drawLayer, 1)

    local bgY = G_SH-485
    if self.acVersion == 2 then
        bgY = G_SH-495
    end
    local drawBg = G_addScale9Sp(self.drawLayer, ccp(G_SW/2-5, bgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(470, 470), {anchorCcp=ccp(0.5, 0.5), opacity=0, tag=31})
    local centrePos = ccp(G_getW(drawBg)/2, G_getH(drawBg)/2)

    local iconSize = 70
    self.rInfo = FormatItem(acHdsgVoApi:getCfg("pool"), nil, true)
    self.rNum = #self.rInfo
    local per = 360/self.rNum
    for i = 1, self.rNum, 1 do

        local angle1 = (i - 1) * per
        local angle2 = i * per
        local angleShow = angle1 + (angle2-angle1)/2

        local startPos = ccp(G_getW(drawBg)-iconSize, G_getH(drawBg)/2)
        local radius = G_getW(drawBg)/2-startPos.x
        local x, y = G_moveXY2(startPos.x, startPos.y, -1*angleShow, radius)
        local iconX = x - (G_getW(drawBg)/2-iconSize)

        -- 道具展示
        local rInfo = self.rInfo[i]
        local icon, iconScale = G_addItem(drawBg,self.layerNum,ccp(iconX, y),iconSize,rInfo,{anchorCcp=ccp(0.5,0.5),touchNum=3,childNum=12,showFdj=true,isNoBg=true,isShowNum=true, tag=10+i})
    end
    -- 指针
    local pointerPos = ccp(G_getW(drawBg)/2+5, G_getH(drawBg)/2+4)
    if self.acVersion == 2 then
        pointerPos = ccp(G_getW(drawBg)/2+10, G_getH(drawBg)/2)
    end

    local pointerSp = G_addSp(drawBg, pointerPos, "acHdsg_table_point"..self.verStr..".png", {anchorCcp=ccp(0.5, 0.5), childNum=13})
    pointerSp:setRotation(self.pointerAngle)
    self.pointerSp = pointerSp

    -- 停留的区域
    -- self.staySp = G_addSp(drawBg, centrePos, "vipDaily_light.png", {anchorCcp=ccp(0, 0), childNum=1})
    -- self.staySp:setVisible(false)
end

-- 每个区域对应的角度范围
function acHdsgDialogTab2:getAreaInfo()
    local areaTb = {}
    local per = 360/self.rNum
    for i = 1, self.rNum, 1 do
        local temp = i*per - 90 - 15
        if temp < 0 then
            temp = 360+(i*per - 90 - 15)
        end

        areaTb["pos_"..i] = {idx=i, angle = temp}
    end
    return areaTb
end

function acHdsgDialogTab2:playDrawEff(clientR)

    if G_isNull(self.drawLayer) == true then
        do return end
    end

    if self and self.parent and self.parent.startForbidTouch then
        self.parent:startForbidTouch()
    end

    if self.lightTb then
        for k, v in pairs(self.lightTb) do
            if G_isNull(v) == false then
                v:setVisible(true)
            end
        end
    end

    -- 抽奖指针停留的角度
    local angleInfo = {}
    local areaTb = self:getAreaInfo()
    local pointerCount = 0
    local angleTb = {} -- 每一次要转的角度
    local rInfo = {}
    local areaIdxTb = {}
    if clientR then
        for k, v in pairs(clientR) do
            local areaIndex = v[1]
            if areaTb["pos_"..areaIndex] then
                local aInfo = areaTb["pos_"..areaIndex]
                local stayAngle = aInfo.angle -- 箭头应该停留的角度
                table.insert(areaIdxTb, areaIndex)
                table.insert(angleTb, stayAngle)
            end

            if v[2] then
                table.insert(rInfo, FormatItem(v[2])[1])
            end
        end
    end

    local function resetPointerPos()
        local endAngle = angleTb[#angleTb]
        if self.pointerSp then
            self.pointerSp:setRotation(endAngle)
            self.pointerAngle = endAngle
        end
    end

    local function showRTips()
        resetPointerPos()
        if next(rInfo) then
            FormatItem2(rInfo, false, true, nil, nil, nil, true)
        end
    end

    local jumpFlag = acHdsgVoApi:getJumpFlag()
    if tonumber(jumpFlag) == 1 then
        showRTips()
        if self.lightTb then
            for k, v in pairs(self.lightTb) do
                if G_isNull(v) == false then
                    v:setVisible(false)
                end
            end
        end
        if self and self.parent and self.parent.startForbidTouch then
            self.parent:cancelForbidTouch()
        end
        do return end
    end

    local lightSp, glow1, glow2, maskBg
    local function rotateEnd()

        if self.pointerSp then
            self.pointerSp:stopAllActions()
        end

        showRTips()

        if lightSp then
            lightSp:stopAllActions()
            lightSp:removeFromParentAndCleanup(true)
            lightSp = nil
        end

        if maskBg then
            maskBg:removeFromParentAndCleanup(true)
            maskBg = nil
        end

        if self.lightTb then
            for k, v in pairs(self.lightTb) do
                if G_isNull(v) == false then
                    v:setVisible(false)
                end
            end
        end

        if self and self.parent and self.parent.startForbidTouch then
            self.parent:cancelForbidTouch()
        end
    end

    local i = 1
    local turnNum = #angleTb
    local function turnFunc()
        if i <= turnNum then

            local actionTb = {}
            local endAngle = angleTb[i]
            local r = self.pointerAngle
            local temp = endAngle - r
            local addValue = 0
            if temp <= 0 then
                addValue = math.max(360, math.ceil((r-endAngle)/360)*360) 
            end
            endAngle = angleTb[i] + addValue
    
            local function showStaySp()

            end
            local function hideStaySp()
    
                self.pointerSp:setRotation(endAngle)
                self.pointerAngle = angleTb[i]

                self:showRewardIconEffect(areaIdxTb[i])

                i = i + 1
                turnFunc(i)
            end
            
            local time = 1
            local addAngle = 360*2
            if turnNum == 10 then
                if i ~= 1 then
                    time = 0.5
                    addAngle = 360
                end
            end
            table.insert(actionTb, CCRotateBy:create(time, endAngle-r+addAngle))
            table.insert(actionTb, CCCallFunc:create(showStaySp))
            table.insert(actionTb, CCDelayTime:create(0.5))
            table.insert(actionTb, CCCallFunc:create(hideStaySp))

            local seq = G_getActionSequence(actionTb)
            self.pointerSp:runAction(seq)
        else
            rotateEnd()
        end
    end
    turnFunc(i)

end

-- 抽奖按钮
function acHdsgDialogTab2:initBtn()
    
    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end
    
    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.btnLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.btnLayer, 1)

    local btnPosY = G_is5x(100,40)

    -- 助力道具
    local costItem = acHdsgVoApi:getPropItemByCfgKey("dcp")

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function rCallBack(clintres)
            if self and self.parent and self.parent:checkCanRefresh() == true then
                self:playDrawEff(clintres)
            end
            -- 刷新道具信息
            self:initBtn()
        end
        local num = tag == 11 and 1 or 10
        if acHdsgVoApi:getPropNum(costItem.key) < (num * costItem.num) then
            G_showTipsDialog(getlocal("crazytank_material_notenough",{costItem.name}))
            do return end
        end
        acHdsgVoApi:requestLottery(rCallBack, num)
    end

    -- 转1次
    local btnItem1, btnMenu, btnLb1 = G_addBtn(self.btnLayer, self.layerNum, ccp(0, 0), getlocal("ac_cszx_dc"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    btnItem1:setPosition(G_SW/2-130, btnPosY)

    if costItem then

        local hasNum = acHdsgVoApi:getPropNum(costItem.key)
        local needNum = costItem.num

        local propNumBgSp1 = G_addSp(btnItem1, ccp(G_getW(btnItem1)/2, G_getH(btnItem1)+10), "acHdsg_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp1, self.layerNum, ccp(0,G_getH(propNumBgSp1)/2), 40, costItem, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp1, ccp(G_getW(propNumBgSp1)/2, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end
    end

    -- 转10次
    local btnItem2, btnLb2 = GetButtonItem6("newUI_btn4.png",btnHandler,getlocal("ac_cszx_slc"),G_getLS(20,16),37)
    btnItem2:setPosition(G_SW/2+130, G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)

    if costItem then

        local hasNum = acHdsgVoApi:getPropNum(costItem.key)
        local needNum = costItem.num * 10

        local propNumBgSp2 = G_addSp(btnItem2, ccp(G_getW(btnItem2)/2, G_getH(btnItem2)+10), "acHdsg_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp2, self.layerNum, ccp(0,G_getH(propNumBgSp2)/2), 40, costItem, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp2, ccp(G_getW(propNumBgSp2)/2, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end
    end
end

function acHdsgDialogTab2:showRewardIconEffect(i)
    if G_isNull(self.drawLayer) == true then
        do return end
    end

    local drawBg = tolua.cast(self.drawLayer:getChildByTag(31), "CCScale9Sprite")
    if drawBg then
        local iconSp = tolua.cast(drawBg:getChildByTag(10+i), "CCSprite")
        if iconSp then
            G_addOneEff(drawBg, ccp(G_getPx(iconSp), G_getPy(iconSp)), 5, "acHdsg_lotteryEff_", {delay = 0.1, scale = 1.1, anchorCcp=ccp(0.5, 0.5), childNum=13, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end
    end
end

function acHdsgDialogTab2:tick()
    
end

function acHdsgDialogTab2:dispose()

    -- base:removeFromNeedRefresh(self)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acHdsg/acHdsg_bkg2.jpg")
end
