-- 王者之争 科技 能源炉
kingBattleTechDialogTab2={}
function kingBattleTechDialogTab2:new(techType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.techType = techType

    G_ap("public/kingBattle/kingBattleImage5")
	return nc
end

function kingBattleTechDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
    base:addNeedRefresh(self)
    kingBattleVoApi:setHeaterTipFlag()
	return self.bgLayer
end

function kingBattleTechDialogTab2:initTabLayer()
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/kingBattle/kingBattle_banner4.png", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})
    G_addScale9Sp(self.bgLayer, ccp(0, G_SH-76), "kingBattle_topBlack.png", CCRect(0, 0, 40, 194), CCSizeMake(G_SW, 194), {anchorCcp=ccp(0,1), childNum=0}) 

    local posY = G_SH-175
    local st = kingBattleVoApi:getMatchSt()
    local dateCfg = kingBattleVoApi:getTechCfg("produceOpenLimit")
    local dateStr = G_getDateStr(st+(dateCfg[1]-1)*kingBattleVoApi:getOneDayTimes()) .. " ~ " .. G_getDateStr(st+dateCfg[2]*kingBattleVoApi:getOneDayTimes())
    local dateLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,posY), dateStr, 22, 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="top"})
    self:initContent()
end

function kingBattleTechDialogTab2:initContent()

    self.contentBg = CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW, G_SH))
    self.contentBg:setPosition(0, 0)
    self.bgLayer:addChild(self.contentBg)

    local limitBg = G_addSp(self.contentBg, ccp(G_SW/2, G_SH-215), "newUI_label_blackBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    limitBg:setScaleX(2)
    local limitCur, limitMax = kingBattleVoApi:getHeaterLimit()
    self.limitLb = G_addWrapLb(self.contentBg, ccp(G_getPx(limitBg),G_getPy(limitBg)), getlocal("kingBattle_heaterLimit",{limitCur, limitMax}), G_getLS(20,16), G_getW(limitBg)*2, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    self.statusLb = G_addWrapLb(self.contentBg, ccp(G_SW/2,G_SH-G_is5x(300,215)-70), getlocal("kingBattle_heaterStatus"..kingBattleVoApi:getHeaterStatus()), G_getLS(28,24), G_SW-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    self.barWidth = 485
    local barPosY = G_getPy(self.statusLb)-70
    self.scheduleBar = AddProgramTimer(self.contentBg,ccp(G_SW/2, barPosY),211,222,nil,"newUI_proBkg4.png","newUI_pro4.png",233,self.barWidth/274,nil,nil,nil,3)
    self.scheduleBar:setPercentage(0)
    G_addWrapLb(self.contentBg, ccp(G_SW/2-self.barWidth/2,barPosY+15), getlocal("kingBattle_heaterSchedule"), G_getLS(20,16), 250, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
    self.scheduleLb = G_addWrapLb(self.contentBg, ccp(G_SW/2+self.barWidth/2,barPosY+15), " ", G_getLS(20,16), 200, {anchorCcp=ccp(1,0), childNum=1, lbType="right", lbTypeV="bottom"})
    self.leftTimeLb = G_addWrapLb(self.contentBg, ccp(G_SW/2,barPosY-15), " ", G_getLS(20,16), 450, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
    -- 条特效
    -- self.barFireEffSp = G_addOneEff(self.contentBg, ccp(G_SW/2-self.barWidth/2, barPosY), 30, "kingBattle_barFire", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.03, anchorCcp=ccp(0.025, 0.45), childNum=5})
    -- self.barFireEffSp:setScaleY(1.85)
    -- self.barFireEffSp:setVisible(false)
    -- -- 点特效
    -- self.barLightEffSp = G_addOneEff(self.contentBg, ccp(G_SW/2-self.barWidth, barPosY), 30, "kingBattle_barLight", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.65, 0.48), childNum=6})
    -- self.barLightEffSp:setFlipX(true)
    -- self.barLightEffSp:setVisible(false)

    local function clickGetHandler()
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
        end
        kingBattleVoApi:requestHeaterGet(rCallBack)
    end
    self.getItem = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), getlocal("kingBattle_heaterGet"), "kingBattle_btn6.png","kingBattle_btn6.png", clickGetHandler, {fsize=G_getLS(22,18), useBtn6=true, anchorCcp=ccp(0.5,1), touchNum=6, childNum=3})
    self.getItem:setPosition(G_SW/2, G_getPy(self.leftTimeLb)-G_getH(self.leftTimeLb)-40)

    local propItem = FormatItem(kingBattleVoApi:getTechCfg("getUnit"),nil,true)[1]
    if propItem then
        self.canColletItemSp = G_addItem(self.contentBg, self.layerNum, ccp(G_getPx(self.getItem)-15,G_getPy(self.getItem)+5), 34, propItem, {isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0)})
        self.canColletNumLb = G_addWrapLb(self.contentBg, ccp(G_getPx(self.canColletItemSp)+5,G_getPy(self.canColletItemSp)+17), kingBattleVoApi:getHeaterSchedule(), 20, 150, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    end

    self:refreshSchedule()
    self:initProduceSlider() 
end

function kingBattleTechDialogTab2:initProduceSlider()
    local bottomBg = G_addScale9Sp(self.contentBg, ccp(G_SW/2,G_is5x(120,60)), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW-40, 300), {anchorCcp=ccp(0.5,0), childNum=3})
    local bgWidth, bgHeight = G_getW(bottomBg), G_getH(bottomBg)
    local titleBg = G_addSp(bottomBg, ccp(bgWidth/2, bgHeight), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2,G_getH(titleBg)/2), getlocal("kingBattle_heaterProduceTitle"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local promptTimeLb = G_addWrapLb(bottomBg, ccp(bgWidth/2, 75), " ", G_getLS(20,16), 500, {anchorCcp=ccp(0.5, 0), childNum=1, lbType="center", lbTypeV="bottom"})

    local resNumLbTb = {}
    local resNumEnough = true
    local resItemTb = FormatItem(kingBattleVoApi:getTechCfg("resUnit"),nil,true)
    local resNum = #resItemTb
    local resPosXTb = G_getIconSequencePosx(2,(bgWidth-20)/resNum,bgWidth/2,resNum)
    local itemWidth = 40
    for k,v in pairs(resItemTb) do
        local resItem = G_addItem(bottomBg, self.layerNum, ccp(resPosXTb[k]-15,bgHeight-160), itemWidth, v, {isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0.5)})
        local resNumLb = G_addWrapLb(bottomBg, ccp(resPosXTb[k]-11, G_getPy(resItem)), "x"..FormatNumber(0), 18, 65, {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", lbTypeV="center"})
        resNumLbTb[k] = resNumLb
    end

    local selectNum = 0
    self.minNum,self.maxNum,self.perNum = kingBattleVoApi:getHeaterPutInMinMaxPer()

    local function refreshResCostNumFunc(num)
        resNumEnough = true
        for k,v in pairs(resItemTb) do
            if G_isNull(resNumLbTb[k]) == false then
                resNumLbTb[k]:setString("x"..FormatNumber(v.num * num))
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
    slider:setTouchPriority(-(self.layerNum+1)*20-6)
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
    addSp:setPosition(bgWidth-80,slider:getPositionY())
    bottomBg:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    minusSp:setPosition(80,addSp:getPositionY())
    bottomBg:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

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
        local function rCallBack()
            G_showTipsDialog(getlocal("kingBattle_heaterProducePrompt1"))
            self:refreshSlider()
            self:refreshSchedule()
        end
        kingBattleVoApi:requestHeaterProduce(rCallBack,selectNum)
    end
    btnItem = GetButtonItem6("kingBattle_btn4.png",confirm,getlocal("kingBattle_heaterProduce"),G_getLS(22,18))
    btnItem:setAnchorPoint(ccp(0.5,0))
    btnItem:setPosition(bgWidth/2,15)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    bottomBg:addChild(btnMenu)
end

function kingBattleTechDialogTab2:refreshSchedule()
    if kingBattleVoApi:getHeaterStatus() >= 1 then
        local leftTime, timePercente = kingBattleVoApi:getHeaterLeftTime()
        if G_isNull(self.scheduleBar) == false then
            self.scheduleBar:setPercentage(timePercente*100)
        end
        if G_isNull(self.scheduleLb) == false then
            local cur, max = kingBattleVoApi:getHeaterSchedule()
            self.scheduleLb:setString(getlocal("ac_redbagback_lb3",{cur, max}))
        end
        if G_isNull(self.leftTimeLb) == false then
            if leftTime > 0 then
                self.leftTimeLb:setString(getlocal("kingBattle_heaterLeftTime",{G_formatActiveDate(leftTime)}))
            else
                self.leftTimeLb:setString("")
            end
        end
        if G_isNull(self.barFireEffSp) == false then
            local width = self.barWidth*timePercente
            if width > self.barWidth then
                width = self.barWidth
            end
            self.barFireEffSp:setScaleX(width/G_getW(self.barFireEffSp))
            self.barFireEffSp:setVisible(true)
            if G_isNull(self.barLightEffSp) == false then
                self.barLightEffSp:setPositionX((G_SW-self.barWidth)/2+width)
                self.barLightEffSp:setVisible(true)
            end
        end
    else
        if G_isNull(self.scheduleBar) == false then
            self.scheduleBar:setPercentage(0)
        end
        if G_isNull(self.scheduleLb) == false then
            self.scheduleLb:setString(" ")
        end
        if G_isNull(self.leftTimeLb) == false then
            self.leftTimeLb:setString(" ")
        end
        if G_isNull(self.barFireEffSp) == false then
            self.barFireEffSp:setVisible(false)
        end
        if G_isNull(self.barLightEffSp) == false then
            self.barLightEffSp:setVisible(false)
        end
    end
    if G_isNull(self.canColletNumLb) == false then
        local num = kingBattleVoApi:getHeaterSchedule()
        if num > 0 then
            self.canColletItemSp:setVisible(true)
            self.canColletNumLb:setVisible(true)
            self.canColletNumLb:setString(num)
        else
            self.canColletItemSp:setVisible(false)
            self.canColletNumLb:setVisible(false)
        end
    end
    if G_isNull(self.statusLb) == false then
        self.statusLb:setString(getlocal("kingBattle_heaterStatus"..kingBattleVoApi:getHeaterStatus()))
    end

    if G_isNull(self.limitLb) == false then
        local limitCur, limitMax = kingBattleVoApi:getHeaterLimit()
        self.limitLb:setString(getlocal("kingBattle_heaterLimit",{limitCur, limitMax}))
    end
end

function kingBattleTechDialogTab2:refreshSlider()
    if self.parent and self.parent:checkCanRefresh() == true then
        self.minNum,self.maxNum,self.perNum = kingBattleVoApi:getHeaterPutInMinMaxPer()
        self.slider:setValue(self.minNum)
        self.slider:setMaximumValue(self.maxNum)
        if G_isNull(self.lbNum) == false then
            self.lbNum:setString(self.minNum.."/"..self.maxNum)
        end
    end
end

function kingBattleTechDialogTab2:tick()
    if self.parent and self.parent:checkCanRefresh() == true then
        self:refreshSchedule()
    end
end

function kingBattleTechDialogTab2:dispose()
    base:removeFromNeedRefresh(self)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/kingBattle/kingBattleImage5")
end
