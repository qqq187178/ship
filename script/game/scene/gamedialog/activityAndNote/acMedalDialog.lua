acMedalDialog=commonDialog:new()

function acMedalDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.boxs = {}
    self.boxLbs = {}
    self.boxMasks={}
    self.award={}

    return nc;

end

function acMedalDialog:initTableView()
    local function MedalRefreshCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        print_r(sData,"MedalRefreshCallback")
        if ret==true then
            local acVo=acMedalVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.medal)
            self:initMedalDialog()
            self:initTableView1()
        end
    end
    socketHelper:medal_refresh(MedalRefreshCallback)
end

function acMedalDialog:initMedalDialog()
    self.panelLineBg:setVisible(false)
    self.todayIdx = acMedalVoApi:getTodayIdx()
    local acVo=acMedalVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create("public/acArmorStrengTitleBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setScaleY(185/backSprie:getContentSize().height)
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 85))
    self.bgLayer:addChild(backSprie)

    local bgLine = CCSprite:createWithSpriteFrameName("acMedal_line.png")
    bgLine:setScaleX(600/bgLine:getContentSize().width)
    bgLine:setPosition(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight - 268)
    self.bgLayer:addChild(bgLine)

    local acVo=acMedalVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,G_t15)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-105))
    self.bgLayer:addChild(messageLabel)
    
    local zn=acVo.discount*10
    if G_getCurChoseLanguage()=="ko" then
        zn=100-acVo.discount*100
    end
    local desTv,desLabel=G_LabelTableView(CCSizeMake(430,120),getlocal("activity_medal_desc",{zn}),20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(100,G_VisibleSizeHeight-250))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(254,246,206))

    print(bagVoApi:getItemNumId(19))
    local midDescLb = GetTTFLabel(getlocal("activity_medal_mid_desc",{bagVoApi:getItemNumId(19)}),G_t4)
    midDescLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-300-yPosOffset/2)
    midDescLb:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(midDescLb)
    self.midDescLb = midDescLb

    local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg.png")
    titleBkg2:setAnchorPoint(ccp(0.5,0.5))
    titleBkg2:setPosition(ccp(G_VisibleSizeWidth*0.5,70))
    self.bgLayer:addChild(titleBkg2)

    local bottomDescLb = GetTTFLabel(getlocal("activity_medal_bottom_desc"),20)
    bottomDescLb:setPosition(G_VisibleSizeWidth/2,70)
    bottomDescLb:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(bottomDescLb)
end

function acMedalDialog:updateUI()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()== true then
        yPosOffset=1136-960
    end
    local acVo=acMedalVoApi:getAcVo()
    
    if(self.tv)then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if(self.midDescLb)then
        self.midDescLb:setString(getlocal("activity_medal_mid_desc",{bagVoApi:getItemNumId(19)}))
    end
end

function acMedalDialog:initTableView1()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600,G_VisibleSizeHeight-355-110),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(20,115-yPosOffset/2))
    self.tv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.tv)
end

function acMedalDialog:eventHandler(handler,fn,idx,cel)
    local rect = CCSizeMake(600,190)
    if(idx==1)then
        rect = CCSizeMake(600,290)
    end
    if fn=="numberOfCellsInTableView" then
        return 2
    elseif fn=="tableCellSizeForIndex" then
        return rect
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acRedbagback_bkg.png",CCRect(55,61,1,1),function () end)
        backSprie:setContentSize(CCSizeMake(rect.width,rect.height-20))
        backSprie:setPosition(ccp(0,rect.height/2))
        backSprie:setAnchorPoint(ccp(0,0.5))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)    
        cell:addChild(backSprie,1)

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local acVo=acMedalVoApi:getAcVo()
        local data = acVo.changeList[idx+1]
        local award=FormatItem(data.reward,nil,true)
        for j=1,#award do
            local icon,iconScale=G_getItemIcon(award[j],100,true,self.layerNum,checkTvScroll,_,_,_,_,_,_,_,true)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(38,80+110*(j-1)))
            backSprie:addChild(icon)

            local numLabel=GetTTFLabel("x"..FormatNumber(acMedalVoApi:getNeedNum(idx+1,1)[j]),20/iconScale)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,5)
            icon:addChild(numLabel,1)

            if(award[j].type=="p" and acMedalVoApi:getNeedNum(idx+1,1)[j]>bagVoApi:getItemNumId(award[j].id))then
                numLabel:setColor(G_ColorRed)
            else
                numLabel:setColor(ccc3(255,255,255))
            end
        end

        local arrow = CCSprite:createWithSpriteFrameName("acMedal_arrow.png")
        arrow:setAnchorPoint(ccp(0.5,0.5))
        arrow:setPosition(ccp(190,rect.height/2-15))
        backSprie:addChild(arrow)

        local gets=FormatItem(data.gets,nil,true)
        local icon,iconScale=G_getItemIcon(gets[1],100,true,self.layerNum,checkTvScroll,_,_,_,_,_,_,_,true)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(230,rect.height/2-15))
        backSprie:addChild(icon)

        local numLabel=GetTTFLabel("x"..FormatNumber(gets[1].num),20/iconScale)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-10,5)
        icon:addChild(numLabel,1)

        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            local function callback()
                self:updateUI()
            end

            for k,v in pairs(award) do
                -- print_r(v)
                if v.type=="u" and v.key and v.key=="gem" or v.key=="gems" then
                    local function buyGems()
                        G_closeAllCommonDialog()
                        vipVoApi:showRechargeDialog(self.layerNum+1)
                        return
                    end

                    if acMedalVoApi:getNeedNum(idx+1,1)[k]>playerVoApi:getGems() then
                        local num=acMedalVoApi:getNeedNum(idx+1,1)[k]-playerVoApi:getGems()
                        local smallD=smallDialog:new()
                        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{acMedalVoApi:getNeedNum(idx+1,1)[k],playerVo.gems,num}),nil,self.layerNum+1)
                        return
                    end
                end

                if v.type=="p" then
                    if v.id and tonumber(v.id) then
                        if(acMedalVoApi:getNeedNum(idx+1,1)[k]>bagVoApi:getItemNumId(v.id))then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_medal_not_enough"),30)
                            return
                        end
                    end
                end
            end
            
            if(acVo.num[acMedalVoApi:getTodayIdx()][idx+1]>=data.changeLimit)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_medal_notice",{data.changeLimit}),30)
                return
            end

            local td = acMedalSmallDialog:new()
            td:init(self.layerNum+1,idx+1,callback)
        end
        local btnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",listBtnCallback,nil,getlocal("activity_loversDay_tab2"),G_t8)
        btnItem:setScaleX(120/btnItem:getContentSize().width)
        btnItem:setScaleY(60/btnItem:getContentSize().height)
        local btnMenu=CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(505,rect.height/2-35))
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5);
        backSprie:addChild(btnMenu)

        -- print(acMedalVoApi:getTodayIdx())
        local str = acVo.num[acMedalVoApi:getTodayIdx()][idx+1].."/"..data.changeLimit
        local numLabel=GetTTFLabel(str,20)
        numLabel:setAnchorPoint(ccp(0.5,0.5))
        numLabel:setPosition(505,rect.height/2+15)
        backSprie:addChild(numLabel,1)
        if(acVo.num[acMedalVoApi:getTodayIdx()][idx+1]>=data.changeLimit)then
            numLabel:setColor(G_ColorRed)
        else
            numLabel:setColor(ccc3(255,255,255))
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acMedalDialog:tick()
    if acMedalVoApi:isEnd()==true then
        self:close()
        do return end
    end

    if(self.todayIdx~=acMedalVoApi:getTodayIdx())then
        self.todayIdx=acMedalVoApi:getTodayIdx()
        self:updateUI()
    end
end
function acMedalDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

-------------------------------------------------------------------
acMedalSmallDialog=smallDialog:new()

function acMedalSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acMedalSmallDialog:init(layerNum,idx,callback)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchHander)
    self.dialogLayer=CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(580,450)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    --------------------------------------------------

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local acVo=acMedalVoApi:getAcVo()
    local data = acVo.changeList[idx]
    local award=FormatItem(data.reward,nil,true)
    local lbNeed={}
    for j=1,#award do
        local icon,iconScale=G_getItemIcon(award[j],100,true,self.layerNum,checkTvScroll,_,_,_,_,_,_,_,true)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(64+116-116*(j-1),visibleSizeHeight-126))
        self.bgLayer:addChild(icon)
        if(#award==1)then
            icon:setPositionX(64)
        end

        local numLabel=GetTTFLabel("x"..FormatNumber(award[j].num),20/iconScale)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-10,5)
        icon:addChild(numLabel,1)
        lbNeed[j]=numLabel
    end

    local arrow = CCSprite:createWithSpriteFrameName("acMedal_arrow.png")
    arrow:setAnchorPoint(ccp(1,0.5))
    arrow:setPosition(ccp(370,visibleSizeHeight-126))
    self.bgLayer:addChild(arrow)
    if(#award==1)then
        arrow:setPositionX(visibleSizeWidth/2+arrow:getContentSize().width/2)
    end

    local gets=FormatItem(data.gets,nil,true)
    local icon,iconScale=G_getItemIcon(gets[1],100,true,self.layerNum,checkTvScroll,_,_,_,_,_,_,_,true)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0.5))
    icon:setPosition(ccp(415,visibleSizeHeight-126))
    self.bgLayer:addChild(icon)

    local numLabel=GetTTFLabel("x"..FormatNumber(gets[1].num),20/iconScale)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(icon:getContentSize().width-10,5)
    icon:addChild(numLabel,1)

    local midDescLb = GetTTFLabel(getlocal("activity_medal_small_dialog_desc"),20)
    midDescLb:setPosition(visibleSizeWidth/2,visibleSizeHeight-215)
    midDescLb:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(midDescLb)

    --------------------------------------------------
    local maxSlider = data.changeLimit - acVo.num[acMedalVoApi:getTodayIdx()][idx]
    local haveNum,itemIdx = 0,1
    for k,v in pairs(award) do
        if v.type=="p" then
            haveNum = bagVoApi:getItemNumId(v.id)
            itemIdx = k
        end
    end
    -- 计算当前拥有初级勋章个数能购买多少个中级勋章
    local curMax = 0
    for i=1,maxSlider do
        -- print(acMedalVoApi:getNeedNum(idx,i)[itemIdx],haveNum,idx)
        if(acMedalVoApi:getNeedNum(idx,i)[itemIdx]<=haveNum)then
            curMax = i
        else
            break
        end
    end
    if(curMax<maxSlider)then
        maxSlider = curMax
    end

    local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
    bgSp:setAnchorPoint(ccp(0.5,0.5));
    bgSp:setPosition(480+(570/2-63)+20,visibleSizeHeight-270);
    self.bgLayer:addChild(bgSp,1);

    local m_numLb=GetTTFLabel(" ",20)
    m_numLb:setPosition(480+20,visibleSizeHeight-270);
    self.bgLayer:addChild(m_numLb,2);

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        m_numLb:setString(count)
        for i=1,#award do
            lbNeed[i]:setString("x"..acMedalVoApi:getNeedNum(idx,count)[i])
        end
        numLabel:setString("x"..count*gets[1].num)
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-4);
    slider:setIsSallow(true);
    slider:setMinimumValue(1.0);
    slider:setMaximumValue(maxSlider);
    slider:setValue(1);
    slider:setPosition(ccp(220,visibleSizeHeight-270))
    slider:setTag(99)
    self.bgLayer:addChild(slider,2)
    m_numLb:setString(math.floor(slider:getValue()))
  
    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
  
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
  
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(ccp(70-35,visibleSizeHeight-270))
    self.bgLayer:addChild(minusSp,1)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-4);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(405,visibleSizeHeight-270))
    self.bgLayer:addChild(addSp,1)
    addSp:setTouchPriority(-(self.layerNum-1)*20-4);

    --------------------------------------------------

    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        local function medalExchangeCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            print_r(sData,"medalExchangeCallback")
            if ret==true then
                acVo:updateSpecialData(sData.data.medal)

                local reward = FormatItem(sData.data.medal.reward,nil,true)
                for k,v in pairs(reward) do
                    G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                end
                G_showRewardTip(reward)

                local reward = FormatItem(sData.data.medal.cost,nil,true)
                for k,v in pairs(reward) do
                    if v.type=="u" then
                        if v.key and v.key=="gem" or v.key=="gems" then
                            playerVoApi:setValue("gems",playerVo["gems"]-tonumber(v.num))
                        end
                    elseif v.type=="p" then
                        if v.id and tonumber(v.id) then
                            if propCfg and propCfg["p"..v.id] and propCfg["p"..v.id].notAddBag and propCfg["p"..v.id].notAddBag==1 then
                            else
                                bagVoApi:useItemNumId(tonumber(v.id),tonumber(v.num))
                            end
                        end
                    end
                end

                callback()
                self:close()
            end
        end

        local award=FormatItem(data.reward,nil,true)
        for k,v in pairs(award) do
            if v.type=="u" and v.key and v.key=="gem" or v.key=="gems" then
                local function buyGems()
                    G_closeAllCommonDialog()
                    self:close()
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                    return
                end

                if acMedalVoApi:getNeedNum(idx,math.floor(slider:getValue()))[k]>playerVoApi:getGems() then
                    local num=acMedalVoApi:getNeedNum(idx,math.floor(slider:getValue()))[k]-playerVoApi:getGems()
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{acMedalVoApi:getNeedNum(idx,math.floor(slider:getValue()))[k],playerVo.gems,num}),nil,self.layerNum+1)
                    return
                end
            end
        end
        socketHelper:medal_exchange(idx,math.floor(slider:getValue()),medalExchangeCallback)
    end
    local btnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",listBtnCallback,nil,getlocal("activity_loversDay_tab2"),G_t8)
    -- btnItem:setScaleX(170/btnItem:getContentSize().width)
    -- btnItem:setScaleY(63/btnItem:getContentSize().height)
    local btnMenu=CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-360))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5);
    self.bgLayer:addChild(btnMenu)
end