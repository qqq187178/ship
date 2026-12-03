acGejptTab2 = commonDialog:new()

function acGejptTab2:new(gotoTabFunc)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    self.gotoTabFunc = gotoTabFunc
    
    return nc
end

function acGejptTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    self:initTableView()
    
    self:updateUI()
    return self.bgLayer
end

function acGejptTab2:initView()
    local acVo = acGejptVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    if(acVo.appear == 2)then
        local function bgClick(...)
        end
        local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
        -- backSprite:setContentSize(CCSizeMake(590, 130))
        backSprite:setAnchorPoint(ccp(0.5, 1))
        backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160 - 10))
        backSprite:setScaleY(120 / backSprite:getContentSize().height)
        self.bgLayer:addChild(backSprite)
    elseif(acVo.appear == 1)then
        G_addSp_noPlist(self.bgLayer, "public/acGejpt/ac_gejpt_botBg.png", ccp(G_SW/2, 0), {anchorCcp=ccp(0.5,0), childNum=0})
    end

    -- 活动时间
    local acVo = acGejptVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local fsize = 20
    local timeLb1 = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 175), getlocal("activity_timeLabel"), fsize, {anchorCcp=ccp(0.5, 0.5), fColor=G_subTitleColor})
    local timeLb2 = G_addLb(self.bgLayer, ccp(G_getPx(timeLb1), G_getPy(timeLb1)-G_getH(timeLb1)/2-5), timeStr, fsize, {anchorCcp=ccp(0.5, 1)})
    
    -- 描述
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 50), getlocal("activity_v" .. acVo.appear .. "_gejpt_tab2_desc"), 20, kCCTextAlignmentCenter)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 300))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(255, 227, 122))
    desLabel:setFontSize(20)
    
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, G_SH-195), 4, "activity_v" .. acVo.appear .. "_gejpt_tab2_notice",{childNum=3,touchNum=5,anchorCcp=ccp(0.5,0.5)})
    
    ----------------------------------------------
    local midTitleBg = G_addSp_noPlist(self.bgLayer, "public/acGejpt/ac_gejpt_titleBg.png", ccp(G_SW/2, G_SH-347), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addLb(midTitleBg, ccp(G_getW(midTitleBg)/2, G_getH(midTitleBg)-28), getlocal("activity_v" .. acVo.appear .. "_gejpt_tab2_mid_desc"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    local function clickBoxHandler()
        G_showReward(acVo.puzzleGift, self.layerNum + 1, CCSizeMake(600, 650), true,_,getlocal("activity_openyear_allreward_des"))
    end
    local boxSp = G_addSp(self.bgLayer, ccp(20, G_SH-430), "acGejpt_box.png", {anchorCcp=ccp(0,0.5), childNum=1, layerNum=self.layerNum, touchNum=2, callFun=clickBoxHandler})
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20, CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    awardLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(G_getPx(boxSp)+70, G_getPy(boxSp)))
    
    
    local function boxClickHandler(object, name, tag)
        local index = tag - 1000
        if(acVo.gejptNums[index] < 1)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notenoughprop"), 30)
            return
        end
        
        if(allianceVoApi:isHasAlliance() == false)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_unitepower_tab1_lb5"), 30)
            return
        end
        
        if(acVo.exflag == false)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_v" .. acVo.appear .. "_gejpt_tab2_notice"), 30)
            return
        end
        
        local function buyCallback(useNum)
            local function getRewardCallback(fn, serverdata)
                local ret, sData = base:checkServerData(serverdata)
                if ret == true then
                    acVo:updateSpecialData(sData.data.gejpt)
                    -- FormatItem2(sData.data.gejpt.reward, true, true)
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("serverwar_get_point")..sData.data.gejpt.getscore, 30)
                    acGejptVoApi:daDian(#acVo.signList + #acVo.taskList1 + #acVo.taskList2 + index, useNum)
                    self:updateUI()
                end
            end
            socketHelper:gejpt_exscore(index, useNum, getRewardCallback)
        end
        
        local td = acGejptSmallDialog:new()
        local params = {layerNum = self.layerNum + 1, titleStr = "", width = 540, height = 592, noTouch=true, itemIdx=index, buyCallback=buyCallback, windowType=1, maxBuyNum=acVo.gejptNums[index]}
        td:init(params)
    end
    
    local startPosX = 223
    local startPosY = G_VisibleSizeHeight - 655
    local interval = 193
    local curIndex = 1
    for i = 1, 2 do
        for j = 1, 3 do
            local pic = LuaCCSprite:createWithSpriteFrameName("acGejpt_pic" .. curIndex .. "_" .. acVo.appear .. ".png", boxClickHandler)
            pic:setAnchorPoint(ccp(1, 0))
            pic:setPosition(ccp(startPosX + interval * (j - 1), startPosY - interval * (i - 1)))
            pic:setTag(1000 + curIndex)
            pic:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            self.bgLayer:addChild(pic)
            
            local picLb = GetTTFLabel("x" .. acVo.gejptNums[curIndex], 20)
            picLb:setAnchorPoint(ccp(1, 0))
            picLb:setPosition(ccp(startPosX + interval * (j - 1) - 2, startPosY - interval * (i - 1) + 2))
            self.bgLayer:addChild(picLb, 1)
            if(self.picLbs == nil)then self.picLbs = {} end
            self.picLbs[curIndex] = picLb
            
            local picLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
            picLbBg:setAnchorPoint(ccp(1, 0))
            picLbBg:setPosition(ccp(startPosX + interval * (j - 1) - 2, startPosY - interval * (i - 1) + 2))
            self.bgLayer:addChild(picLbBg)
            picLbBg:setContentSize(CCSizeMake(picLb:getContentSize().width + 5, 20))
            
            curIndex = curIndex + 1
        end
    end
    ----------------------------------------------

    local btnY = G_is5x(120, 80)
    local bottomLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, btnY+120), getlocal("activity_v" .. acVo.appear .. "_gejpt_tab2_bottom_desc"), G_getLS(20,16), G_SW-60, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=1, fColor=ccc3(227, 139, 105)})
    
    local function leftBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        self.gotoTabFunc()
    end
    local leftBtnBtn = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", leftBtnCallback, 8, getlocal("activity_v" .. acVo.appear .. "_gejpt_tab2_btn_left"), 22, 9)
    leftBtnBtn:setAnchorPoint(ccp(0.5, 0.5))
    self.leftBtnBtn = leftBtnBtn
    local leftBtnMenu = CCMenu:createWithItem(leftBtnBtn)
    leftBtnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    leftBtnMenu:setPosition(ccp(G_SW/2-110, btnY))
    self.bgLayer:addChild(leftBtnMenu)
    
    local numLb = GetTTFLabel(getlocal("activity_v1_gejpt_tab3_gLimit", {acVo.gLimit, acVo.giftLimit}), G_t5)
    numLb:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(numLb, 1)
    numLb:setPosition(ccp(G_SW-20, G_SH-430))
    self.numLb = numLb
    
    local function rightBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        if(acVo.gLimit >= acVo.giftLimit)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage26006"), 30)
            return
        end
        
        for i = 1, 6 do
            if(acVo.gejptNums[i] < 1)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notenoughprop"), 30)
                return
            end
        end
        
        -- 统计数量
        local montageNum = -1
        for i = 1, 6 do
            if(acVo.gejptNums[i] < montageNum or montageNum < 0)then
                montageNum = acVo.gejptNums[i]
            end
        end
        
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "gejpt_montage")
            if ret == true then
                acVo:updateSpecialData(sData.data.gejpt)
                FormatItem2(sData.data.gejpt.reward, true, true)
                acGejptVoApi:daDian(#acVo.signList + #acVo.taskList1 + #acVo.taskList2 + #acVo.puzzleItem * 3 + 1, montageNum)
                self:updateUI()
            end
        end
        socketHelper:gejpt_montage(getRewardCallback)
    end
    local rightBtnBtn = GetButtonItem("newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", rightBtnCallback, 8, getlocal("activity_v" .. acVo.appear .. "_gejpt_tab2_btn_right"), 22, 9)
    rightBtnBtn:setAnchorPoint(ccp(0.5, 0.5))
    self.rightBtnBtn = rightBtnBtn
    local rightBtnMenu = CCMenu:createWithItem(rightBtnBtn)
    rightBtnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    rightBtnMenu:setPosition(ccp(G_SW/2+110, btnY))
    self.bgLayer:addChild(rightBtnMenu)
    
    self:updateUI()
end

function acGejptTab2:updateUI()
    local acVo = acGejptVoApi:getAcVo()
    
    for i = 1, #acVo.gejptNums do
        self.picLbs[i]:setString("x" .. acVo.gejptNums[i])
    end

    self.numLb:setString(getlocal("activity_v1_gejpt_tab3_gLimit", {acVo.gLimit, acVo.giftLimit}))
end

function acGejptTab2:tick()
end

function acGejptTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

--------------------------------------------------
acGejptSmallDialog = newSmallDialog:new()

function acGejptSmallDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acGejptSmallDialog:initOtherParams(params)
    if params and params.itemIdx then
        self.itemIdx = params.itemIdx
    end

    if params and params.buyCallback then
        self.buyCallback = params.buyCallback
    end

    if params and params.maxBuyNum then
        self.maxBuyNum = params.maxBuyNum
    end

    if params and params.windowType then
        self.windowType = params.windowType
    end
end


function acGejptSmallDialog:initContent()
    local layerNum = self.layerNum
    local idx = self.itemIdx
    local max = self.maxBuyNum
    local windowType = self.windowType


    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    
    --------------------------------------------------
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    local acVo = acGejptVoApi:getAcVo()
    
    local titleLb = GetTTFLabel(getlocal("activity_v" .. acVo.appear .. "_gejpt_small_title"..windowType), 20)
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 28)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    
    local cfg = {gejpt = {{gejpt_a1 = 1, index = 1}, {gejpt_a2 = 1, index = 2}, {gejpt_a3 = 1, index = 3}, {gejpt_a4 = 1, index = 4}, {gejpt_a5 = 1, index = 5}, {gejpt_a6 = 1, index = 6}}}
    local award = FormatItem(cfg, nil, true)
    local icon, iconScale = G_getItemIcon(award[idx], 100, true, self.layerNum, checkTvScroll, _, _, _, _, _, _, _, true)
    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    icon:setAnchorPoint(ccp(0.5, 0.5))
    icon:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 138))
    self.bgLayer:addChild(icon)
    
    local numLabel = GetTTFLabel("x"..FormatNumber(award[idx].num), 20 / iconScale)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(icon:getContentSize().width - 10, 5)
    icon:addChild(numLabel, 1)
    
    local nameLb = GetTTFLabel(award[idx].name, 20)
    nameLb:setPosition(self.dialogWidth / 2, G_getPy(icon)-85)
    nameLb:setAnchorPoint(ccp(0.5, 0.5))
    nameLb:setColor(ccc3(227, 139, 105))
    self.bgLayer:addChild(nameLb)
    
    local descBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 250), "acGejpt_descBg.png", CCRect(30,30,1,1), CCSizeMake(self.dialogWidth-16,88), {anchorCcp=ccp(0.5,0), chilNum=1} )
    
    local midDescLb = GetTTFLabelWrap(getlocal(award[idx].desc), 20, CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    midDescLb:setPosition(getCenterPoint(descBg))
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    descBg:addChild(midDescLb)
    
    
    local rightCostLb
    local goldStr = ""
    if(windowType == 2)then
        rightCostLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, 95), acVo.getScore[idx], 22, {anchorCcp=ccp(0, 0.5)})
        -- 钻石图标
        G_addSp(self.bgLayer, ccp(self.dialogWidth/2, 95), "IconGold.png", {anchorCcp=ccp(1, 0.5)})
    else
        goldStr = "serverwar_reward_desc2"
        rightCostLb = GetTTFLabel(getlocal(goldStr, {acVo.getScore[idx] * 1}), 22)
        rightCostLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(rightCostLb)
        rightCostLb:setPosition(ccp(self.dialogWidth/2, 95))
    end
    
    --------------------------------------------------
    local barY = 164
    local maxSlider = max
    
    local bgSp = CCSprite:createWithSpriteFrameName("newUI_bkg14.png");
    bgSp:setAnchorPoint(ccp(0.5, 0.5));
    bgSp:setPosition(self.dialogWidth/2, barY+50);
    self.bgLayer:addChild(bgSp, 1);
    
    local m_numLb = GetTTFLabel(" ", 20)
    m_numLb:setPosition(getCenterPoint(bgSp));
    bgSp:addChild(m_numLb, 2);
    
    local function sliderTouch(handler, object)
        local count = math.floor(object:getValue())
        m_numLb:setString(count)
        numLabel:setString("x" .. count)
        if (windowType == 2) then
            rightCostLb:setString(acVo.getScore[idx] * count)
        else
            rightCostLb:setString(getlocal(goldStr, {acVo.getScore[idx] * count}))
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg, spPr, spPr1, sliderTouch);
    slider:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    slider:setIsSallow(true);
    slider:setMinimumValue(1.0);
    slider:setMaximumValue(maxSlider);
    slider:setValue(1);
    slider:setPosition(ccp(self.dialogWidth/2, barY))
    slider:setTag(99)
    self.bgLayer:addChild(slider, 2)
    m_numLb:setString(math.floor(slider:getValue()))
    
    local function touchAdd()
        slider:setValue(slider:getValue() + 1);
    end
    
    local function touchMinus()
        if slider:getValue() - 1 > 0 then
            slider:setValue(slider:getValue() - 1);
        end
    end
    
    local minusSp = LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png", touchMinus)
    minusSp:setPosition(ccp(73, barY))
    self.bgLayer:addChild(minusSp, 1)
    minusSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    
    local addSp = LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png", touchAdd)
    addSp:setPosition(ccp(self.dialogWidth-73, barY))
    self.bgLayer:addChild(addSp, 1)
    addSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    
    --------------------------------------------------
    function btnCallback(...)
        self:close()
        if self.buyCallback then
            self.buyCallback(math.floor(slider:getValue()))
        end
    end
    local btnStr = getlocal("confirm")
    if windowType ~= 1 then
        btnStr = getlocal("buy")
    end
    local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, btnStr, G_t8)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(self.dialogWidth / 2, 55))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
end
