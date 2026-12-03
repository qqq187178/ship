acJhxgTab1 = commonDialog:new()

function acJhxgTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    
    return nc
end

function acJhxgTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acJhxgTab1:initTableView()
    local vo = acJhxgVoApi:getAcVo()
    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprite:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,109))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(160 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65+40), getlocal("ac_jhxg_desc1"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275-40))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    self.bkgH=G_getLS(300,320)
    self.bkgW=591

    self:updateUI()
end

function acJhxgTab1:initTopBkg()
    if self.bkg_top then
        self.bkg_top:removeFromParentAndCleanup(true)
        self.bkg_top = nil
    end
    local vo=acJhxgVoApi:getAcVo()
    
    local bkg_top = LuaCCScale9Sprite:createWithSpriteFrameName("acJhxg_bkg1.png", CCRect(15, 20, 1, 10), function()end)
    bkg_top:setContentSize(CCSizeMake(self.bkgW, self.bkgH))
    bkg_top:setAnchorPoint(ccp(0.5, 1))
    bkg_top:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-320)
    self.bgLayer:addChild(bkg_top)
    if G_isIphone5()==true or G_isIphoneX()==true then
        bkg_top:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-390)
    end
    bkg_top:setScale(G_getLS(1,0.95))

    
    local desLb_top = GetTTFLabelWrap(getlocal("ac_jhxg_tab1_title1",vo.energyBack), G_getLS(22,18),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    desLb_top:setAnchorPoint(ccp(0.5, 0.5))
    desLb_top:setPosition(self.bkgW*0.5,self.bkgH-G_getLS(35,40))
    bkg_top:addChild(desLb_top)

    local tickSp_top = CCSprite:createWithSpriteFrameName("acJhxg_item.png")
    tickSp_top:setAnchorPoint(ccp(0.5, 0.5))
    tickSp_top:setScale(1.5)
    tickSp_top:setPosition(self.bkgW*0.5,self.bkgH*0.5)
    bkg_top:addChild(tickSp_top)

    AddProgramTimer(bkg_top, ccp(220, 35), 101, 102, "100/100", "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(bkg_top:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(bkg_top:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(50)
    timerSprite:setScaleX(395 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(35 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(395 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(35 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (395 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (35 / timerSprite:getContentSize().height))

    local maxCostNum=tonumber(vo.energyBack[1])
    local curCostNum=tonumber(vo.en[1])-tonumber(vo.en[2]*maxCostNum)
    local showCostNum=curCostNum%maxCostNum
    local drawNum=math.floor(curCostNum/maxCostNum)
    timerSprite:setPercentage( showCostNum/maxCostNum*100 )
    timerLabel:setString(showCostNum.."/"..maxCostNum)

    local limitNum=tonumber(vo.energyBack[3])
    local lastNum=limitNum-tonumber(vo.en[2])
    local limitLb = GetTTFLabel(lastNum.."/"..limitNum, 22)
    limitLb:setAnchorPoint(ccp(0.5, 0.5))
    limitLb:setPosition(500,100)
    bkg_top:addChild(limitLb)
    
    local btnStr = getlocal("ac_jhxg_tab1_btn1")
    local btnEnabled = true
    local btnPic = "newUI_btn5.png"
    if lastNum<1 then
        btnEnabled = false
        btnStr = getlocal("ac_anniversary2_btn_got")
    elseif curCostNum>=maxCostNum then
        --draw
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("ac_allianceshare_lab4",{drawNum})
    else
        --cost
        btnStr = getlocal(getlocal("ac_jhxg_tab1_btn1"))
    end

    local function costFun()
        local limitNum=tonumber(vo.energyBack[3])
        local lastNum=limitNum-tonumber(vo.en[2])
        local maxCostNum=tonumber(vo.energyBack[1])
        local curCostNum=tonumber(vo.en[1])-tonumber(vo.en[2]*maxCostNum)
        local drawNum=math.floor(curCostNum/maxCostNum)
        if lastNum<1 then
        elseif curCostNum>=maxCostNum then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jhxg then
                    acJhxgVoApi:updata(sData.data.jhxg)
                    FormatItem2(sData.data.jhxg.reward,true,true)
                    self:daDian(1,drawNum)
                    self:updateUI()
                end
            end
            socketHelper:jhxg_reward(1,drawNum,realSwitchSubTab)
        else
            G_closeAllCommonDialog()
        end
    end
    local btn_top = G_addBtn(bkg_top, self.layerNum, ccp(500, 55), btnStr, btnPic, btnPic, costFun, {childNum=2, touchNum=2, anchorCcp=ccp(0.5, 0.5)})
    btn_top:setEnabled(btnEnabled)

    self.bkg_top = bkg_top
end

function acJhxgTab1:initBotBkg()
    if self.bkg_bottom then
        self.bkg_bottom:removeFromParentAndCleanup(true)
        self.bkg_bottom = nil
    end
    local vo=acJhxgVoApi:getAcVo()
    
    local bkg_bottom = LuaCCScale9Sprite:createWithSpriteFrameName("acJhxg_bkg2.png", CCRect(15, 20, 10, 10), function()end)
    bkg_bottom:setContentSize(CCSizeMake(self.bkgW, self.bkgH))
    bkg_bottom:setAnchorPoint(ccp(0.5, 0))
    bkg_bottom:setPosition(G_VisibleSizeWidth*0.5, 30)
    self.bgLayer:addChild(bkg_bottom)
    if G_isIphone5()==true or G_isIphoneX()==true then
        bkg_bottom:setPosition(G_VisibleSizeWidth*0.5, 90)
    end
    bkg_bottom:setScale(G_getLS(1,0.95))
    
    local desLb_bottom = GetTTFLabelWrap(getlocal("ac_jhxg_tab1_title2",vo.rechargeNum), G_getLS(22,18),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    desLb_bottom:setAnchorPoint(ccp(0.5, 0.5))
    desLb_bottom:setPosition(self.bkgW*0.5,self.bkgH-G_getLS(35,40))
    bkg_bottom:addChild(desLb_bottom)

    local tickSp_bottom = CCSprite:createWithSpriteFrameName("acJhxg_item.png")
    tickSp_bottom:setAnchorPoint(ccp(0.5, 0.5))
    tickSp_bottom:setScale(1.5)
    tickSp_bottom:setPosition(self.bkgW*0.5,self.bkgH*0.5)
    bkg_bottom:addChild(tickSp_bottom)

    AddProgramTimer(bkg_bottom, ccp(220, 35), 101, 102, "100/100", "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(bkg_bottom:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(bkg_bottom:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(50)
    timerSprite:setScaleX(395 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(35 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(395 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(35 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (395 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (35 / timerSprite:getContentSize().height))

    local maxPayNum=tonumber(vo.rechargeNum[1])
    local curPayNum=tonumber(vo.ch[1])-tonumber(vo.ch[2]*maxPayNum)
    local showPayNum=curPayNum%maxPayNum
    local drawNum=math.floor(curPayNum/maxPayNum)
    timerSprite:setPercentage( showPayNum/maxPayNum*100 )
    timerLabel:setString(showPayNum.."/"..maxPayNum)

    local btnStr = getlocal("ac_jhxg_tab1_btn2")
    local btnPic = "newUI_btn5.png"
    if curPayNum>=maxPayNum then
        --draw
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("ac_allianceshare_lab4",{drawNum})
    else
        --Pay
        btnStr = getlocal("ac_jhxg_tab1_btn2")
    end

    local function payFun()
        local maxCostNum=tonumber(vo.rechargeNum[1])
        local curCostNum=tonumber(vo.ch[1])-tonumber(vo.ch[2]*maxCostNum)
        local showCostNum=curCostNum%maxCostNum
        local drawNum=math.floor(curCostNum/maxCostNum)
        timerSprite:setPercentage( showCostNum/maxCostNum*100 )
        timerLabel:setString(showCostNum.."/"..maxCostNum)

        if curCostNum>=maxCostNum then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jhxg then
                    acJhxgVoApi:updata(sData.data.jhxg)
                    FormatItem2(sData.data.jhxg.reward,true,true)
                    self:daDian(2,drawNum)
                    self:updateUI()
                end
            end
            socketHelper:jhxg_reward(2,drawNum,realSwitchSubTab)
        else
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end

    local btn_bottom = G_addBtn(bkg_bottom, self.layerNum, ccp(500, 55), btnStr, btnPic, btnPic, payFun, {childNum=2, touchNum=2, anchorCcp=ccp(0.5, 0.5)})

    self.bkg_bottom = bkg_bottom
end


function acJhxgTab1:updateUI()
    if self and self.bgLayer then
        self:initTopBkg()
        self:initBotBkg()
    end
end

-- 领取体力刷新券的次数。（ac_junhuoxiangou_1）
-- 领取充值刷新券的次数。（ac_ junhuoxiangou_2）

function acJhxgTab1:daDian(type,num)
    local events={}
    local oneKey="ac_junhuoxiangou_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acJhxgTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
