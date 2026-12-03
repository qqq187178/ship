-- 王者之争 科技 能源炉小界面
kingBattleTechEnergySD=newSmallDialog:new()
function kingBattleTechEnergySD:new(techType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.techType = techType

    G_ap("public/kingBattle/kingBattleImage5")
    G_ap("public/kingBattle/kingBattleImage6")
	return nc
end

function kingBattleTechEnergySD:initContent(layerNum,parent)

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    if G_isNull(self.closeBtnItem) == false then
        self.closeBtnItem:setPositionY(self.dialogHeight-350)
    end

    local posY = 25
    local st = kingBattleVoApi:getMatchSt()
    local dateCfg = kingBattleVoApi:getTechCfg("produceOpenLimit")
    local dateStr = G_getDateStr(st+(dateCfg[1]-1)*kingBattleVoApi:getOneDayTimes()) .. " ~ " .. G_getDateStr(st+dateCfg[2]*kingBattleVoApi:getOneDayTimes())
    local dateLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2,posY), dateStr, G_getLS(22,18), 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

	self:initTabLayer()

    base:addNeedRefresh(self)
end

function kingBattleTechEnergySD:initTabLayer()

    self.contentBg = CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.contentBg:setPosition(0, 0)
    self.bgLayer:addChild(self.contentBg)

    local limitBg = G_addSp(self.contentBg, ccp(self.dialogWidth, self.dialogHeight-425), "newUI_label_blackBg.png", {noTouch=true, anchorCcp=ccp(1, 0), childNum=10})
    local limitCur, limitMax = kingBattleVoApi:getHeaterLimit()
    self.limitLb = G_addWrapLb(limitBg, getCenterPoint(limitBg), getlocal("kingBattle_heaterLimit",{limitCur, limitMax}), G_getLS(20,16), G_getW(limitBg), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    self:refreshSchedule()
    self:initProduceSlider() 
    self:refreshReward()
end

function kingBattleTechEnergySD:initProduceSlider()
    local bottomBg = G_addScale9Sp(self.contentBg, ccp(self.dialogWidth/2,self.dialogHeight-430), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(self.dialogWidth-15, 225), {anchorCcp=ccp(0.5,1), childNum=3})
    local bgWidth, bgHeight = G_getW(bottomBg), G_getH(bottomBg)
    local titleBg = G_addSp(bottomBg, ccp(bgWidth/2, bgHeight), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2,G_getH(titleBg)/2), getlocal("kingBattle_heaterProduceTitle"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local promptTimeLb = G_addWrapLb(bottomBg, ccp(bgWidth/2, -10), " ", G_getLS(20,16), 500, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="top"})

    local resNumLbTb = {}
    local resNumEnough = true
    local resItemTb = FormatItem(kingBattleVoApi:getTechCfg("resUnit"),nil,true)
    local resNum = #resItemTb
    local resPosXTb = G_getIconSequencePosx(2,bgWidth/resNum,bgWidth/2,resNum)
    local itemWidth = 70
    for k,v in pairs(resItemTb) do
        local resItem = G_addItem(bottomBg, self.layerNum, ccp(resPosXTb[k],bgHeight-170), itemWidth, v, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5)})
        local resNumLb = G_addWrapLb(bottomBg, ccp(resPosXTb[k], G_getPy(resItem)-itemWidth/2+10), FormatNumber(0), 20, 65, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="top"})
        resNumLbTb[k] = resNumLb
    end

    local selectNum = 0
    self.minNum,self.maxNum,self.perNum = kingBattleVoApi:getHeaterPutInMinMaxPer()

    local function refreshResCostNumFunc(num)
        resNumEnough = true
        for k,v in pairs(resItemTb) do
            if G_isNull(resNumLbTb[k]) == false then
                resNumLbTb[k]:setString(FormatNumber(v.num * num))
                local has = eliteShipVoApi:getResNumNow(v.key)
                if has < v.num * num then
                    resNumEnough = false
                    resNumLbTb[k]:setColor(G_ColorRedFlower)
                else
                    resNumLbTb[k]:setColor(G_ColorWhite)
                end
            end
        end
        if G_isNull(promptTimeLb) == false then
            local needTime = kingBattleVoApi:getHeaterProduceTime(num)
            if needTime > 0 then
                promptTimeLb:setString(getlocal("kingBattle_heaterProduceTimePrompt",{G_formatActiveDate(needTime)}))
            else
                promptTimeLb:setString(" ")
            end
        end
    end

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())*self.perNum
            if self.lbNum then
                self.lbNum:setString(selectNum.."/"..self.maxNum)
            end
            refreshResCostNumFunc(selectNum)
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(self.minNum)
    self.slider=slider

    slider:setMaximumValue(self.maxNum)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2, bgHeight-105)
    slider:setScaleX(350/G_getW(slider))
    slider:setTag(99)
    bottomBg:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= self.maxNum then
            self.slider:setValue(slider:getValue()+self.perNum)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= self.minNum then
            self.slider:setValue(slider:getValue()-self.perNum)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(0.5,0.5))
    addSp:setPosition(bgWidth-45,slider:getPositionY())
    bottomBg:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    minusSp:setPosition(45,addSp:getPositionY())
    bottomBg:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-6)

    slider:setValue(self.minNum)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.minNum and valueNum <= self.maxNum then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(self.maxNum)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(bgWidth/2,slider:getPositionY()+48)
    bottomBg:addChild(numBg,3)

    local propItem = FormatItem(kingBattleVoApi:getTechCfg("getUnit"),nil,true)[1]
    if propItem then
        G_addItem(numBg, self.layerNum, ccp(-15,G_getH(numBg)/2), G_getH(numBg), propItem, {isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0.5)})
    end

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..self.maxNum,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    local btnItem
    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if selectNum <= 0 then
            G_showTipsDialog(getlocal("ac_siren_shoRd_lb12"))
            do return end
        end
        if resNumEnough ~= true then
            G_showTipsDialog(getlocal("kingBattle_heaterProducePrompt2"))
            do return end
        end

        local limitCur, limitMax = kingBattleVoApi:getHeaterLimit()
        if selectNum and limitCur and limitMax and (limitCur + selectNum) > limitMax then
            G_showTipsDialog(getlocal("backstage35043"))
            do return end
        end

        local function rCallBack()
            G_showTipsDialog(getlocal("kingBattle_heaterProducePrompt1"))
            self:refreshSlider()
            self:refreshSchedule()
            self:refreshFireEff()
        end
        kingBattleVoApi:requestHeaterProduce(rCallBack,selectNum)
    end
    btnItem = GetButtonItem6("kingBattle_btn4.png",confirm,getlocal("kingBattle_heaterProduce"),G_getLS(22,18))
    btnItem:setAnchorPoint(ccp(0.5,0))
    btnItem:setPosition(bgWidth/2,50)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu)
end

function kingBattleTechEnergySD:refreshSchedule()
    -- if kingBattleVoApi:getHeaterStatus() >= 1 then
    --     local leftTime, timePercente = kingBattleVoApi:getHeaterLeftTime()
    --     if G_isNull(self.scheduleBar) == false then
    --         self.scheduleBar:setPercentage(timePercente*100)
    --     end
    --     if G_isNull(self.scheduleLb) == false then
    --         local cur, max = kingBattleVoApi:getHeaterSchedule()
    --         self.scheduleLb:setString(getlocal("ac_redbagback_lb3",{cur, max}))
    --     end
    --     if G_isNull(self.leftTimeLb) == false then
    --         if leftTime > 0 then
    --             self.leftTimeLb:setString(getlocal("kingBattle_heaterLeftTime",{G_formatActiveDate(leftTime)}))
    --         else
    --             self.leftTimeLb:setString("")
    --         end
    --     end
    --     if G_isNull(self.barFireEffSp) == false then
    --         local width = self.barWidth*timePercente
    --         if width > self.barWidth then
    --             width = self.barWidth
    --         end
    --         self.barFireEffSp:setScaleX(width/G_getW(self.barFireEffSp))
    --         self.barFireEffSp:setVisible(true)
    --         if G_isNull(self.barLightEffSp) == false then
    --             self.barLightEffSp:setPositionX((G_SW-self.barWidth)/2+width)
    --             self.barLightEffSp:setVisible(true)
    --         end
    --     end
    -- else
    --     if G_isNull(self.scheduleBar) == false then
    --         self.scheduleBar:setPercentage(0)
    --     end
    --     if G_isNull(self.scheduleLb) == false then
    --         self.scheduleLb:setString(" ")
    --     end
    --     if G_isNull(self.leftTimeLb) == false then
    --         self.leftTimeLb:setString(" ")
    --     end
    --     if G_isNull(self.barFireEffSp) == false then
    --         self.barFireEffSp:setVisible(false)
    --     end
    --     if G_isNull(self.barLightEffSp) == false then
    --         self.barLightEffSp:setVisible(false)
    --     end
    -- end
    -- if G_isNull(self.canColletNumLb) == false then
    --     local num = kingBattleVoApi:getHeaterSchedule()
    --     if num > 0 then
    --         self.canColletItemSp:setVisible(true)
    --         self.canColletNumLb:setVisible(true)
    --         self.canColletNumLb:setString(num)
    --     else
    --         self.canColletItemSp:setVisible(false)
    --         self.canColletNumLb:setVisible(false)
    --     end
    -- end
    -- if G_isNull(self.statusLb) == false then
    --     self.statusLb:setString(getlocal("kingBattle_heaterStatus"..kingBattleVoApi:getHeaterStatus()))
    -- end

    if G_isNull(self.limitLb) == false then
        local limitCur, limitMax = kingBattleVoApi:getHeaterLimit()
        self.limitLb:setString(getlocal("kingBattle_heaterLimit",{limitCur, limitMax}))
    end
end

function kingBattleTechEnergySD:refreshSlider()
    if self:checkLayerValid() == true then
        self.minNum,self.maxNum,self.perNum = kingBattleVoApi:getHeaterPutInMinMaxPer()
        self.slider:setValue(self.minNum)
        self.slider:setMaximumValue(self.maxNum)
        if G_isNull(self.lbNum) == false then
            self.lbNum:setString(self.minNum.."/"..self.maxNum)
        end
    end
end

function kingBattleTechEnergySD:refreshFireEff()
    if kingBattleVoApi:getHeaterStatus() > 0 then -- 显示燃烧特效
        if G_isNull(self.fireEffSp) == true then
            self.fireEffSp = G_addOneEff(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-250), 10, "kingBattle_techEnergy_eff2_", {delay = 0.1, scale = 2, childNum=1, anchorCcp=ccp(0.5, 0.5), repeatForever=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        end
    else
        if G_isNull(self.fireEffSp) == false then
            self.fireEffSp:removeFromParentAndCleanup(true)
            self.fireEffSp = nil
        end
    end
end

function kingBattleTechEnergySD:refreshReward()
    if self:checkLayerValid() == true then

        self:refreshFireEff()

        local curNum = kingBattleVoApi:getHeaterSchedule()
        local propItem = FormatItem(kingBattleVoApi:getTechCfg("getUnit"),nil,true)[1]
        if curNum > 0 then
            if G_isNull(self.rewardIcon) == true then
                
                local function clickRewardHandler()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local canGetNum = kingBattleVoApi:getHeaterSchedule()
                    if canGetNum < 1 then
                        G_showTipsDialog(getlocal("kingBattle_heaterProducePrompt3"))
                        do return end
                    end
                    local function rCallBack()
                        self:refreshSlider()
                        self:refreshSchedule()
                        local function actionCallBack()
                            self:refreshReward()
                        end
                        self:showRewardAction(actionCallBack)
                    end
                    kingBattleVoApi:requestHeaterGet(rCallBack)
                end

                self.rewardIcon = G_addOneEff(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-255), 20, "kingBattle_techEnergy_eff1_", {delay = 0.1, scale = 1, childNum=20, anchorCcp=ccp(0.5, 0.5), repeatForever=true, isblend=false})
                local touchSp = G_addSp(self.rewardIcon, getCenterPoint(self.rewardIcon), propItem.pic, {layerNum=self.layerNum, touchNum=8, callFun=clickRewardHandler, anchorCcp=ccp(0.5, 0.5), childNum=20})
                touchSp:setVisible(false)
            end
        else
            if G_isNull(self.rewardIcon) == false then
                self.rewardIcon:removeFromParentAndCleanup(true)
                self.rewardIcon = nil
            end
        end
    end
end

function kingBattleTechEnergySD:showRewardAction(cb)

    if G_isNull(self.rewardIcon) == false then
        
        self.showRewardActionFlag = true

        local forbidSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight/2), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=3, layerNum=self.layerNum, touchNum=9})
        forbidSp:setVisible(false)

        self.rewardIcon:stopAllActions()

        local yDiff = (G_SH - G_getH(self.bgLayer))/2

        local x, y = G_getPx(self.rewardIcon), G_getPy(self.rewardIcon)

        local arr = CCArray:create()
        local bezier1 = ccBezierConfig()
        bezier1.controlPoint_1 = ccp(x, y)
        bezier1.controlPoint_2 =ccp(x + 100, y + 60)
        bezier1.endPosition = ccp(x + 100, 0-yDiff-G_getH(self.rewardIcon)/2)
        
        local dt = math.random() * 0.4
        arr:addObject(CCDelayTime:create(dt))
        arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.6, bezier1)))
        arr:addObject(CCFadeOut:create(0.01))
        arr:addObject(CCCallFunc:create(function (...)
            forbidSp:removeFromParentAndCleanup(true)
            forbidSp = nil
            if cb then
                cb()
            end
            self.showRewardActionFlag = nil
        end))
        self.rewardIcon:runAction(CCSequence:create(arr))
    end

end

function kingBattleTechEnergySD:tick()
    if self:checkLayerValid() == true then
        self:refreshSchedule()
        if self.showRewardActionFlag ~= true then
            self:refreshReward()
        end
    end
end

function kingBattleTechEnergySD:dispose()
    base:removeFromNeedRefresh(self)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/kingBattle/kingBattleImage5")
    G_rp("public/kingBattle/kingBattleImage6")
end
