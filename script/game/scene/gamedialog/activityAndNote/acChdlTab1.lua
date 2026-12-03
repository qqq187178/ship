acChdlTab1 ={}
function acChdlTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acChdlTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initShenHe()
    self:initTableView()
    self:updateUI()
    return self.bgLayer
end

function acChdlTab1:initTableView()
    local vo = acChdlVoApi:getAcVo()
    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160))
    backSprite:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 120))
    self.bgLayer:addChild(backSprite,10)

    local backSprit2 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprit2:setAnchorPoint(ccp(0.5, 1))
    backSprit2:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160))
    backSprit2:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 120))
    self.bgLayer:addChild(backSprit2,10)
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel,10)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("ac_chdl_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv,10)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, self.tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 200 + 10))
    self.bgLayer:addChild(menuDesc,10)

    -------------------------------------------

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBkg =CCSprite:create("public/acChdlbkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if G_isIphone5() or G_isIphoneX() then
        jpgBkg:setScaleY(1.3)
    end
    jpgBkg:setAnchorPoint(ccp(0.5,1))
    jpgBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-280))
    self.bgLayer:addChild(jpgBkg)
    self.jpgBkg=jpgBkg

    local function clickBoxHandler()
        local award=vo.rewardTb.pool1
        local award2=vo.rewardTb.pool2
        local award3=vo.rewardTb.pool3
        local titleStr=self.btnLab1
        local titleStr2=self.btnLab2
        local titleStr3=self.btnLab3
        G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"",nil,nil,titleStr2,award2,titleStr3,award3)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acGoodsproce_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(60, G_VisibleSizeHeight - 350)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.6)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20, CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(60, G_VisibleSizeHeight - 350))
    
    -- 添加抽奖记录
    local function clickLogHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("ac_common_log.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.6)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 350)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 350))
    -------------------------------------------------------------------

    local btnS=22
    if base.harmonyversion==1 then
        btnS=16
    end
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(G_VisibleSizeWidth*0.2, 125))
    
    local oneCostLb = GetTTFLabel(tostring(vo.cost1[1]), 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(oneGemsSp:getPositionX(), oneGemsSp:getPositionY()))
    self.oneCostLb = oneCostLb
    
    local function oneCost()
        self:clkBtn(1)
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, self.btnLab1, btnS, 31)
    oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    oneCostBtn:setScale(0.9)
    self.oneCostBtn = oneCostBtn
    local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    oneCostMenu:setPosition(ccp(oneGemsSp:getPositionX(), 75))
    self.bgLayer:addChild(oneCostMenu)

    -----

    local twoGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    twoGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(twoGemsSp)
    twoGemsSp:setPosition(ccp(G_VisibleSizeWidth*0.5, oneGemsSp:getPositionY()))
    
    local twoCostLb = GetTTFLabel(tostring(vo.cost1[2]), 22)
    twoCostLb:setAnchorPoint(ccp(0, 0.5))
    twoCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(twoCostLb)
    twoCostLb:setPosition(ccp(twoGemsSp:getPositionX(), oneGemsSp:getPositionY()))
    self.twoCostLb = twoCostLb

    local function twoCost()
        self:clkBtn(2)
    end
    local twoCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", twoCost, 6, self.btnLab2, btnS, 32)
    twoCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    twoCostBtn:setScale(0.9)
    self.twoCostBtn = twoCostBtn
    local twoCostMenu = CCMenu:createWithItem(twoCostBtn)
    twoCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    twoCostMenu:setPosition(ccp(twoGemsSp:getPositionX(), 75))
    self.bgLayer:addChild(twoCostMenu)
    
    ----

    local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(G_VisibleSizeWidth*0.8, oneGemsSp:getPositionY()))
    
    local tenCostLb = GetTTFLabel(tostring(vo.cost1[3]), 22)
    tenCostLb:setAnchorPoint(ccp(0, 0.5))
    tenCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(tenGemsSp:getPositionX(), oneGemsSp:getPositionY()))
    self.tenCostLb = tenCostLb
    
    local function multiCost()
        self:clkBtn(3)
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, self.btnLab3, btnS, 33)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(tenGemsSp:getPositionX(), 75))
    self.bgLayer:addChild(multiCostMenu)

    -------checkBox

    local modeLb = GetTTFLabel(getlocal("ac_chdl_lb5"), 20)
    modeLb:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(modeLb)
    modeLb:setPosition(ccp(G_VisibleSizeWidth-30, 210))

    local checkSp = CCSprite:createWithSpriteFrameName("acGoodsproce_check.png")
    checkSp:setScale(0.8)
    checkSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(checkSp, 1)
    checkSp:setPosition(ccp(modeLb:getPositionX()-modeLb:getContentSize().width, modeLb:getPositionY()))
    
    self.isMulti=false
    local function checkCallback()
        local isFree=acChdlVoApi:isFree()
        if isFree then
            self.isMulti = false
            checkSp:setVisible(false)
            return
        end
        if(self.isMulti == true)then
            self.isMulti = false
            checkSp:setVisible(false)
        else
            self.isMulti = true
            checkSp:setVisible(true)
        end
        self:updateUI()
    end
    local checkUnSp = LuaCCSprite:createWithSpriteFrameName("acGoodsproce_checkUn.png", checkCallback)
    checkUnSp:setScale(0.8)
    checkUnSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(checkUnSp)
    checkUnSp:setPosition(ccp(checkSp:getPositionX(),checkSp:getPositionY()))
    checkUnSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    
    if(self.isMulti == true)then
        checkSp:setVisible(true)
    else
        checkSp:setVisible(false)
    end

    self:initEffs()
end

function acChdlTab1:addForbidLayer()
    local function touch()
        self:overEffs()
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setAnchorPoint(ccp(0,0))
        self.forbidLayer:setPosition(0,0)
        self.bgLayer:addChild(self.forbidLayer,20);
    else
        self.forbidLayer:setPosition(0,0)
    end
end

function acChdlTab1:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999,0))
    end
end

function acChdlTab1:initEffs()
    local ccNode=CCNode:create()
    self.effNode=ccNode
    self.zhuaSy=568
    if G_isIphone5() or G_isIphoneX() then
        self.zhuaSy=668
    end
    --单次
    self.wawaSp=CCNode:create()
    self.wawaSp:setScale(0.8)
    self.wawaSp:setAnchorPoint(ccp(0.5,1))
    self.wawaSp:setPosition(G_VisibleSizeWidth*0.5,self.zhuaSy)
    ccNode:addChild(self.wawaSp)

    local wlineSp=CCSprite:createWithSpriteFrameName("wawa_zhua2.png")
    wlineSp:setAnchorPoint(ccp(0.5,1))
    self.wawaSp:addChild(wlineSp)
    self.wlineSp=wlineSp

    local handSp=CCSprite:createWithSpriteFrameName("wawa_zhua3.png")
    handSp:setAnchorPoint(ccp(0.5,1))
    self.wawaSp:addChild(handSp)
    self.handSp=handSp

    local wlzSp=CCSprite:createWithSpriteFrameName("wawa_zhua4.png")
    wlzSp:setAnchorPoint(ccp(0.70,1))
    wlzSp:setPosition(ccp(5,self.handSp:getContentSize().height-62))
    self.handSp:addChild(wlzSp)
    self.wlzSp=wlzSp

    local wrzSp=CCSprite:createWithSpriteFrameName("wawa_zhua4.png")
    wrzSp:setFlipX(true)
    wrzSp:setAnchorPoint(ccp(0.29,1))
    wrzSp:setPosition(ccp(71,wlzSp:getPositionY()))
    self.handSp:addChild(wrzSp)
    self.wrzSp=wrzSp

    --多次
    self.wawaSp_big=CCNode:create()
    self.wawaSp_big:setPosition(self.wawaSp:getPositionX(),self.wawaSp:getPositionY())
    self.wawaSp_big:setAnchorPoint(ccp(0.5,1))
    self.wawaSp_big:setScale(0.8)
    ccNode:addChild(self.wawaSp_big)

    local wlineSp_big=CCSprite:createWithSpriteFrameName("wawa_big_zhua2.png")
    wlineSp_big:setAnchorPoint(ccp(0.5,1))
    self.wawaSp_big:addChild(wlineSp_big)
    self.wlineSp_big=wlineSp_big

    local handSp_big=CCSprite:createWithSpriteFrameName("wawa_big_zhua3.png")
    handSp_big:setAnchorPoint(ccp(0.5,1))
    self.wawaSp_big:addChild(handSp_big)
    self.handSp_big=handSp_big

    local handSp_big2=CCSprite:createWithSpriteFrameName("wawa_big_zhua3.png")
    handSp_big2:setAnchorPoint(ccp(0,0))
    handSp_big:addChild(handSp_big2,2)

    local wlzSp_big=CCSprite:createWithSpriteFrameName("wawa_big_zhua5.png")
    wlzSp_big:setAnchorPoint(ccp(0.65,1))
    wlzSp_big:setPosition(ccp(18,self.handSp_big:getContentSize().height-62))
    self.handSp_big:addChild(wlzSp_big,1)
    self.wlzSp_big=wlzSp_big

    local wrzSp_big=CCSprite:createWithSpriteFrameName("wawa_big_zhua5.png")
    wrzSp_big:setFlipX(true)
    wrzSp_big:setAnchorPoint(ccp(0.35,1))
    wrzSp_big:setPosition(ccp(75,wlzSp_big:getPositionY()))
    self.handSp_big:addChild(wrzSp_big,1)
    self.wrzSp_big=wrzSp_big

    local wlzSp_big2=CCSprite:createWithSpriteFrameName("wawa_big_zhua4.png")
    wlzSp_big2:setAnchorPoint(ccp(0.65,1))
    wlzSp_big2:setPosition(ccp(35,self.handSp_big:getContentSize().height-77))
    self.handSp_big:addChild(wlzSp_big2,1)
    self.wlzSp_big2=wlzSp_big2

    local wrzSp_big2=CCSprite:createWithSpriteFrameName("wawa_big_zhua4.png")
    wrzSp_big2:setFlipX(true)
    wrzSp_big2:setAnchorPoint(ccp(0.35,1))
    wrzSp_big2:setPosition(ccp(58,wlzSp_big2:getPositionY()))
    self.handSp_big:addChild(wrzSp_big2,1)
    self.wrzSp_big2=wrzSp_big2

    -------------------------------------------

    self.effSpTb={}
    local postTb={ccp(298, 165.5),ccp(106, 166.5),ccp(150.5, 283),ccp(289, 232),ccp(413, 284),
                    ccp(327, 128),ccp(105.5, 20),ccp(229.5, 61.5),ccp(428.5, 142),ccp(483, 86.5)}
    for k,v in pairs(postTb) do
        local effSp = LuaCCSprite:createWithSpriteFrameName("ac_chdl_img"..k..".png", function()end)
        effSp:setAnchorPoint(ccp(0.5, 0.5))
        effSp:setPosition(postTb[k])
        ccNode:addChild(effSp)
        self.effSpTb[k]=effSp
    end
    self.bgLayer:addChild(ccNode)
    ccNode:setAnchorPoint(ccp(0.5,1))
    if G_isIphone5() or G_isIphoneX() then
        ccNode:setPosition(20,self.jpgBkg:getPositionY()-550)
    else
        ccNode:setPosition(20,self.jpgBkg:getPositionY()-450)
    end
end

function acChdlTab1:playEffs(num)
    self:addForbidLayer()

    local postTb={ccp(298, 165.5),ccp(106, 166.5),ccp(150.5, 283),ccp(289, 232),ccp(413, 284),
                    ccp(327, 128),ccp(105.5, 20),ccp(229.5, 61.5),ccp(428.5, 142),ccp(483, 86.5)}
    for k,v in pairs(postTb) do
        local effSp = self.effSpTb[k]
        effSp:setPosition(postTb[k])
        effSp:setOpacity(255)
        effSp:setScale(1)
    end

    local randomNum=math.random(1,10)
    local randomSp=self.effSpTb[randomNum]
    self.randomSp=randomSp
    local sx=randomSp:getPositionX()
    local moveToY=-(self.zhuaSy-randomSp:getPositionY()+self.wlineSp:getContentSize().height)
    local scaleY=randomSp:getPositionY()
    self.wawaSp:setPosition(sx,self.zhuaSy)
    self.wawaSp_big:setPosition(sx,self.zhuaSy)

    local isOne=num==1
    local dt=0
    -- print("下拉")
    dt=self:move_ud(dt,isOne,moveToY,scaleY)
    -- print("抓")
    dt=self:zhua(dt,isOne)
    -- print("上提")
    dt=self:move_du(dt,isOne,moveToY)

    local acArr=CCArray:create()
    local function callback1()
        self:overEffs()
    end
    local callFunc1=CCCallFunc:create(callback1)
    local delay = CCDelayTime:create(dt)
    acArr:addObject(delay)
    acArr:addObject(callFunc1)
    local seq=CCSequence:create(acArr)
    self.effNode:runAction(seq)
end

function acChdlTab1:overEffs()
    if self and self.effNode then
        self.effNode:stopAllActions()
    end
    if self and self.randomSp then
        self.randomSp:stopAllActions()
        self.randomSp:setOpacity(0)
    end
    if self.handSp then 
        self.handSp:stopAllActions()
        self.handSp:setPosition(0,0)
    end
    if self.handSp_big then 
        self.handSp_big:stopAllActions()
        self.handSp_big:setPosition(0,0)
    end
    if self.handSp_big2 then 
        self.handSp_big2:stopAllActions()
        self.handSp_big2:setPosition(0,0)
    end
    if self.wlineSp then 
        self.wlineSp:stopAllActions()
        self.wlineSp:setScaleY(1)
    end
    if self.wlineSp_big then 
        self.wlineSp_big:stopAllActions()
        self.wlineSp_big:setScaleY(1)
    end
    if self.wlzSp and self.handSp then 
        self.wlzSp:stopAllActions()
        self.wlzSp:setPosition(ccp(5,self.handSp:getContentSize().height-62))
    end
     if self.wlzSp_big and self.handSp_big then 
        self.wlzSp_big:stopAllActions()
        self.wlzSp_big:setPosition(ccp(18,self.handSp_big:getContentSize().height-62))
    end
     if self.wlzSp_big2 and self.handSp_big then 
        self.wlzSp_big2:stopAllActions()
        self.wlzSp_big2:setPosition(ccp(35,self.handSp_big:getContentSize().height-77))
    end
    if self.wrzSp and self.wlzSp then 
        self.wrzSp:stopAllActions()
        self.wrzSp:setPosition(ccp(71,self.wlzSp:getPositionY()))
    end
    if self.wrzSp_big and self.wlzSp_big then 
        self.wrzSp_big:stopAllActions()
        self.wrzSp_big:setPosition(ccp(75,self.wlzSp_big:getPositionY()))
    end
    if self.wrzSp_big2 and self.wlzSp_big2 then 
        self.wrzSp_big2:stopAllActions()
        self.wrzSp_big2:setPosition(ccp(58,self.wlzSp_big2:getPositionY()))
    end

    self:removeForbidLayer()

    FormatItem2(self.showRewardTb,true,true)
end

function acChdlTab1:initShenHe()
    local vo=acChdlVoApi:getAcVo()
    if base.harmonyversion==1 then
        local cfg=base.harmoneyCfg
        local reward=cfg.default.reward
        local rdCfg=cfg[acChdlVoApi.name]
        local rd1,rd2,rd3
        if rdCfg then
            rd1=rdCfg.reward
            rd2=rdCfg.spreward
            rd3=rdCfg.spreward2
        end

        local rdName1 = FormatItem(rd1)[1].name
        local rdName2 = FormatItem(rd2)[1].name
        local rdName3 = FormatItem(rd3)[1].name
        self.btnLab1=getlocal("sh_ac_chdl_btn1",{rdName1})
        self.btnLab2=getlocal("sh_ac_chdl_btn1",{rdName2})
        self.btnLab3=getlocal("sh_ac_chdl_btn1",{rdName3})
        self.tabStr = {"\n",getlocal("sh_ac_chdl_info3"),"\n",getlocal("sh_ac_chdl_info2",{rdName2}),"\n",getlocal("sh_ac_chdl_info1"),"\n"}

        local shenheLb=getlocal("sh_ac_chdl_desc",{reward.name})
        local sy=150
        if G_isIphone5() == false and G_isIphoneX() == false then
            sy=135
        end
        local shenHedescLb=GetTTFLabel(shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,sy))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        
    else
        self.btnLab1=getlocal("ac_chdl_btn1")
        self.btnLab2=getlocal("ac_chdl_btn2")
        self.btnLab3=getlocal("ac_chdl_btn3")
        self.tabStr = {"\n",getlocal("ac_chdl_tab1_info3"),"\n",getlocal("ac_chdl_tab1_info2"),"\n",getlocal("ac_chdl_tab1_info1"),"\n"}
        
    end
end

function acChdlTab1:clkBtn(idx)
    if G_checkClickEnable() == false then
        do
            return
        end
    else
        base.setWaitTime = G_getCurDeviceMillTime()
    end
    PlayEffect(audioCfg.mouseClick)
    

    local vo = acChdlVoApi:getAcVo()
    local isFree=acChdlVoApi:isFree()
    
    local function buyGems()
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum + 1)
    end

    local costNum=tonumber(vo.cost1[idx])
    if self.isMulti==true then
        costNum=tonumber(vo.cost2[idx])
    end
    
    local function touchBuy()
        local num=self.isMulti==true and 10 or 1
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.chdl then
                acChdlVoApi:updata(sData.data.chdl)

                if isFree==false then
                    local diffGems = playerVoApi:getGems()-costNum
                    playerVoApi:setValue("gems",diffGems)
                end

                self.showRewardTb=G_clone(sData.data.chdl.reward)
                if base.harmonyversion==1  and sData.data.chdl.hReward then
                    table.insert(self.showRewardTb,sData.data.chdl.hReward[1])
                end
                self:updateUI()
                self:playEffs(num)
            end
        end
        if isFree==true then
            self:daDian(10)
        else
            self:daDian( idx+(num==10 and 3 or 0) )
        end
        
        socketHelper:chdl_lottery(isFree==true and 1 or 0,num,idx,realSwitchSubTab)
    end
    
    if idx~=2 and isFree == true then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
        do return end
    end
    
    if playerVo.gems < costNum and isFree==false then
        local num = costNum - playerVo.gems
        local smallD = smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {costNum, playerVo.gems, num}), nil, self.layerNum + 1)
    else
        touchBuy()
    end
end

function acChdlTab1:updateUI()
    if self and self.bgLayer and self.twoCostBtn then
        local vo=acChdlVoApi:getAcVo()
        local isFree=acChdlVoApi:isFree()
        if isFree then
            tolua.cast(self.twoCostBtn:getChildByTag(32),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
        else
            tolua.cast(self.twoCostBtn:getChildByTag(32),"CCLabelTTF"):setString(self.btnLab2)
        end
        if self.isMulti == true then
            self.oneCostLb:setString(vo.cost2[1])
            self.twoCostLb:setString(vo.cost2[2])
            self.tenCostLb:setString(vo.cost2[3])
        else
            self.oneCostLb:setString(vo.cost1[1])
            self.twoCostLb:setString(vo.cost1[2])
            self.tenCostLb:setString(vo.cost1[3])
        end
    end
end

function acChdlTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[5]==1 then
                    desc=self.btnLab1
                  elseif v[5]==2 then
                    desc=self.btnLab2
                  else
                    desc=self.btnLab3
                  end
                  desc=desc..getlocal("activity_newyearseve_prompt1_1",{v[3]})
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                end
                  for m,n in pairs(v[2]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:chdl_getReportLog(callback)
end

function acChdlTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acChdlTab1:move_ud(delayTime,isOne,moveToY,scaleY)
    local totalT=1
    local totalH=self.zhuaSy-scaleY
    local SCALE_Y=totalH/self.wlineSp:getContentSize().height

    local function callFun()
        local mvTo_ud1=CCMoveTo:create(totalT,ccp(self.handSp:getPositionX(),moveToY))
        local acArr_ud2=CCArray:create()
        acArr_ud2:addObject(mvTo_ud1)
        local seq_ud2=CCSequence:create(acArr_ud2)
        if isOne==true then
            self.handSp:runAction(seq_ud2)
        else
            self.handSp_big:runAction(seq_ud2)
        end
        
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local acDelay = CCDelayTime:create(delayTime)
    local scale_ud1 = CCScaleTo:create(totalT,1,SCALE_Y)
    local acArr_ud1 = CCArray:create()
    acArr_ud1:addObject(acDelay)
    acArr_ud1:addObject(acCallFunc)
    acArr_ud1:addObject(scale_ud1)
    local seq_ud1=CCSequence:create(acArr_ud1)
    if isOne==true then
        self.wlineSp:runAction(seq_ud1)
    else
        self.wlineSp_big:runAction(seq_ud1)
    end

    return delayTime+totalT
end

function acChdlTab1:zhua(delayTime,isOne)
    local totalT=0.3
    local addT=0.2

    local acDelay1 = CCDelayTime:create(delayTime)
    local rotate1 = CCRotateBy:create(totalT,90)
    local reverseBy1 = rotate1:reverse()
    local acArr1 = CCArray:create()
    acArr1:addObject(acDelay1)
    acArr1:addObject(rotate1)
    acArr1:addObject(reverseBy1)
    local seq1=CCSequence:create(acArr1)
    if isOne==true then
        self.wlzSp:runAction(seq1)
    else
        self.wlzSp_big:runAction(seq1)
    end

    local acDelay2 = CCDelayTime:create(delayTime)
    local rotate2 = CCRotateBy:create(totalT,-90)
    local reverseBy2 = rotate2:reverse()
    local acArr2 = CCArray:create()
    acArr2:addObject(acDelay2)
    acArr2:addObject(rotate2)
    acArr2:addObject(reverseBy2)
    local seq2=CCSequence:create(acArr2)
    if isOne==true then
        self.wrzSp:runAction(seq2)
    else
        self.wrzSp_big:runAction(seq2)
    end

    local acDelay3 = CCDelayTime:create(delayTime)
    local rotate3 = CCRotateBy:create(totalT+addT,90)
    local reverseBy3 = rotate3:reverse()
    local acArr3 = CCArray:create()
    acArr3:addObject(acDelay3)
    acArr3:addObject(rotate3)
    acArr3:addObject(reverseBy3)
    local seq3=CCSequence:create(acArr3)
    if isOne==false then
        self.wlzSp_big2:runAction(seq3)
    end

    local acDelay4 = CCDelayTime:create(delayTime)
    local rotate4 = CCRotateBy:create(totalT+addT,-90)
    local reverseBy4 = rotate4:reverse()
    local acArr4 = CCArray:create()
    acArr4:addObject(acDelay4)
    acArr4:addObject(rotate4)
    acArr4:addObject(reverseBy4)
    local seq4=CCSequence:create(acArr4)
    if isOne==false then
        self.wrzSp_big2:runAction(seq4)
    end

    return delayTime+totalT*2+addT
end

function acChdlTab1:move_du(delayTime,isOne,moveToY)
    local totalT=1
    local function callFun()
        local mvTo_ud1=CCMoveTo:create(totalT,ccp(self.handSp:getPositionX(),0))
        local acArr_ud2=CCArray:create()
        acArr_ud2:addObject(mvTo_ud1)
        local seq_ud2=CCSequence:create(acArr_ud2)
        if isOne==true then
            self.handSp:runAction(seq_ud2)
        else
            self.handSp_big:runAction(seq_ud2)
        end

        ----------------------

        local moveToRY=self.zhuaSy
        self.randomSp:setScale(0.6)
        local mvTo_random=CCMoveTo:create(totalT+0.16,ccp(self.randomSp:getPositionX(),moveToRY))
        local acArr_random=CCArray:create()
        acArr_random:addObject(mvTo_random)
        local seq_random=CCSequence:create(acArr_random)
        self.randomSp:runAction(seq_random)
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local acDelay = CCDelayTime:create(delayTime)
    local scale_ud1 = CCScaleTo:create(totalT,1,1)
    local acArr_ud1 = CCArray:create()
    acArr_ud1:addObject(acDelay)
    acArr_ud1:addObject(acCallFunc)
    acArr_ud1:addObject(scale_ud1)
    local seq_ud1=CCSequence:create(acArr_ud1)
    if isOne==true then
        self.wlineSp:runAction(seq_ud1)
    else
        self.wlineSp_big:runAction(seq_ud1)
    end

    return delayTime+totalT
end

function acChdlTab1:daDian(type)
    local events={}
    local oneKey="ac_canhaidalao_"..type
    events[oneKey]={type=2,value=1}
    G_dadian(events)
end