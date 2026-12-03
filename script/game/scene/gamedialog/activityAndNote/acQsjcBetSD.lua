-- 世界杯竞猜小界面
acQsjcBetSD=newSmallDialog:new()

function acQsjcBetSD:new(gType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bkg = "newUI_bkg2.png"
    nc.bkgRect = CCRect(266, 60, 1, 1)
    nc.closeBtnPic = "newUI_closeBtn.png"

    self.gType = gType
    return nc
end

function acQsjcBetSD:initContent()
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()
    self:initTop()
    -- 2可以下注 1竞猜成功0竞猜失败  3等待运营设置结果
    if acQsjcVoApi:getCgjCanBet() == 2 then
        self:initSlider()
    elseif acQsjcVoApi:getCgjCanBet() == 3 then
        local desc = getlocal("acsjbjc_lb_over_wait",{cfg.win[state],cfg.loose})
        local botDescLb = G_addWrapLb(self.contentBg, ccp(self.dialogWidth/2, 50), desc, G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="top", fColor=ccc3(227, 139, 105)})
    else
        local desc = getlocal("acsjbjc_lb_get_reward",{cfg.win[state],cfg.loose})
        local botDescLb = G_addWrapLb(self.contentBg, ccp(self.dialogWidth/2, 90), desc, G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="top", fColor=ccc3(227, 139, 105)})

        local getNum = acQsjcVoApi:getCountryRewardNum(self.data.coutryId)
        G_addSp(self.contentBg, ccp(260, 35), self.data.rewardPic , {anchorCcp=ccp(1,0.5), scale=0.3})
        G_addLb(self.contentBg, ccp(300,35), getNum, 20, {anchorCcp=ccp(0,0.5)})

        local canDraw = acQsjcVoApi:canRewardAC(self.gType)
        if vo and  canDraw== true then
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    if sData and sData.data.qsjc then
                        local oldNum1 = vo.win or 0
                        acQsjcVoApi:updateData(sData.data.qsjc)
                        local cNum1 = vo.win or 0
                        local reward = {p={{p8670=1,index=1}}}
                        reward.p[1].p8670 = (cNum1 - oldNum1)
                        if (cNum1 - oldNum1) > 0 then
                            FormatItem2(reward,true,true)
                        end
                        if self.data.selectCallBack then
                            self.data.selectCallBack()
                        end
                    end
                end
            end
            socketHelper:acSjbjc_betreward(2,self.gType, socketCallback)
        end
    end
end

-- 同步其它参数 重写此方法就行
function acQsjcBetSD:initOtherParams(params)
    if params.data then
        self.data = params.data
    end
end

function acQsjcBetSD:initTop()
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()
    local coutryId = self.data.coutryId


    local topBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-10), "newUI_bkg22.png", CCRect(2,2,2,2), CCSizeMake(526, 180), {opacity=50,anchorCcp=ccp(0.5,1)} )

    local posX = 100
    local nationBg = G_addSp(topBg, ccp(100,G_getH(topBg)-100), "acSjbjc_cgj_tBg1.png", {anchorCcp=ccp(0.5,0.5), opacity=0})
    local midX = G_getW(nationBg)/2
    G_addSp(nationBg, ccp(midX,G_getH(nationBg)-25-15), "acSjbjc_flag_"..coutryId..".png", {anchorCcp=ccp(0.5,1),isgray=isgray, scale=0.9})
    G_addLb(nationBg, ccp(midX,G_getH(nationBg)-120-15), getlocal("acSjbjc_cgj_nation"..coutryId), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})

    local rightBkg=G_addScale9Sp(topBg, ccp(200,G_getH(topBg)*0.5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(300, 160), {anchorCcp=ccp(0,0.5)})

    local payNumTb = acQsjcVoApi:getCountrPayNum(coutryId) or {}
    for i=1,4 do
        local payNum = payNumTb[cfg.win[i]] or 0
        local sy = G_getH(rightBkg)-25-35*(i-1)
        G_addSp(rightBkg, ccp(10, sy), self.data.rewardPic , {anchorCcp=ccp(0,0.5), scale=0.3})
        G_addLb(rightBkg, ccp(50,sy), payNum, 20, {anchorCcp=ccp(0,0.5)})
        G_addLb(rightBkg, ccp(160,sy), getlocal("acsjbjc_bl_lb", {cfg.win[i]}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})
    end

end

function acQsjcBetSD:initSlider()
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()

    local sliderBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-10-180-10), "newUI_bkg9.png", CCRect(2,2,2,2), CCSizeMake(526, 140), {anchorCcp=ccp(0.5,1)})
    local bgWidth,bgHeight = G_getW(sliderBg),G_getH(sliderBg)
    local titleBg = G_addSp(sliderBg, ccp(G_getW(sliderBg)/2, G_getH(sliderBg)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), getlocal("kingBattle_selectNum"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local selectNum = 0
    local minNum,maxNum,perNum = self.data.selectMin, self.data.selectMax, 1

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if self.lbNum then
                self.lbNum:setString(FormatNumber(math.floor(self.slider:getValue())*perNum).."/"..FormatNumber(maxNum*perNum))
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum+1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(0)
    self.slider=slider

    slider:setMaximumValue(maxNum)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2, 35)
    slider:setTag(99)
    sliderBg:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= maxNum then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= 0 then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(1,0.5))
    addSp:setPosition(bgWidth-35,slider:getPositionY())
    sliderBg:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(35,addSp:getPositionY())
    sliderBg:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= minNum and valueNum <= maxNum then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(maxNum)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = G_addScale9Sp(sliderBg, ccp(bgWidth/2,slider:getPositionY()+48), "newUI_numBkg.png", CCRect(45,15,2,2), CCSizeMake(150, 35), {childNum=3, touchNum=7, anchorCcp=ccp(0.5,0.5)})

    self.lbNum=GetTTFLabel("",18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    slider:setValue(0)

    local btnItem
    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local useNum = math.floor(self.slider:getValue())
        if useNum>0 then
            if self.data.selectCallBack then
                self.data.selectCallBack(useNum)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_bag_allot_no"),30)
        end
        
        self:close()
    end
    btnItem = GetButtonItem6("newUI_btn5.png",confirm,getlocal("confirm"),G_getLS(22,18))
    btnItem:setAnchorPoint(ccp(0.5,1))
    btnItem:setPosition(bgWidth/2,-25)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    sliderBg:addChild(btnMenu)

    local state,startTime,endTime = acQsjcVoApi:getCgjState()
    local desc = getlocal("ac_sjbjc_lb4",{cfg.win[state],cfg.loose})
    local botDescLb = G_addWrapLb(sliderBg, ccp(self.dialogWidth/2, G_getPy(btnItem)-G_getH(btnItem)-5), desc, G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="top", fColor=ccc3(227, 139, 105)})
end




