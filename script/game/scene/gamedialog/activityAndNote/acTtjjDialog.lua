acTtjjDialog = commonDialog:new()

function acTtjjDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil

    return nc;
end

function acTtjjDialog:initTableView()
    self:initxx()
end

function acTtjjDialog:initxx()
    self.panelLineBg:setVisible(false)
    local vo = acTtjjVoApi:getAcVo()
    -- local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    -- local messageLabel = GetTTFLabel(timeStr, G_t21)
    -- messageLabel:setAnchorPoint(ccp(0.5, 1))
    -- messageLabel:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-85)
    -- self.bgLayer:addChild(messageLabel)

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite=CCSprite:create("public/ac_ttjj_bkg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 85)
    self.bgLayer:addChild(backSprite)
    self.bkg1=backSprite

    local bkgH=backSprite:getContentSize().height
    local ffsize=G_getLS(28,20)
    local sy1=bkgH-35
    local sx2=280
    local sy2=bkgH-90
    local sx3=backSprite:getContentSize().width-5
    local sy3=110
    local sx_btn=380

    local titleLb1=GetTTFLabelWrap(getlocal("ac_ttjj_tab1"),ffsize,CCSizeMake(620,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb1:setAnchorPoint(ccp(0,0.5))
    titleLb1:setPosition(10,sy1)
    backSprite:addChild(titleLb1)

    local descLb1=GetTTFLabelWrap(getlocal("ac_ttjj_tab3"),ffsize,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0,0.5))
    descLb1:setPosition(sx2,sy2)
    backSprite:addChild(descLb1)

    local tipLb1=GetTTFLabelWrap(getlocal("ac_ttjj_tab5"),ffsize-4,CCSizeMake(360,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    tipLb1:setAnchorPoint(ccp(1,0.5))
    tipLb1:setPosition(sx3,sy3)
    backSprite:addChild(tipLb1)
    self.tipLb1=tipLb1

    local function clkFun1()
        G_goToDialog("gb",self.layerNum,true)
    end
    local btnItem1 = GetButtonItem("ac_ttjj_btn1.png", "ac_ttjj_btn2.png", "ac_ttjj_btn1.png", clkFun1, nil, getlocal("ac_ttjj_tab7"), ffsize)
    btnItem1:setAnchorPoint(ccp(0,0))
    local btnMenu1 = CCMenu:createWithItem(btnItem1);
    btnMenu1:setPosition(sx_btn,10)
    btnMenu1:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprite:addChild(btnMenu1)
    self.btn1=btnItem1

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite2=CCSprite:create("public/ac_ttjj_bkg2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite2:setAnchorPoint(ccp(0.5,1))
    backSprite2:setPosition(G_VisibleSizeWidth*0.5, backSprite:getPositionY()-backSprite:getContentSize().height-20)
    self.bgLayer:addChild(backSprite2)
    self.bkg2=backSprite2
    
    local titleLb2=GetTTFLabelWrap(getlocal("ac_ttjj_tab2",{vo.goldDayLimit}),ffsize,CCSizeMake(620,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb2:setAnchorPoint(ccp(0,0.5))
    titleLb2:setPosition(10,sy1)
    backSprite2:addChild(titleLb2)

    local descLb2=GetTTFLabelWrap(getlocal("ac_ttjj_tab4"),ffsize,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0,0.5))
    descLb2:setPosition(sx2,sy2)
    backSprite2:addChild(descLb2)

    local tipLb2=GetTTFLabelWrap(getlocal("ac_ttjj_tab6"),ffsize-4,CCSizeMake(360,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    tipLb2:setAnchorPoint(ccp(1,0.5))
    tipLb2:setPosition(sx3,sy3)
    backSprite2:addChild(tipLb2)
    self.tipLb2=tipLb2
    
    local function clkFun2()
        G_goToDialog("pp",self.layerNum,true)
    end
    local btnItem2 = GetButtonItem("ac_ttjj_btn3.png", "ac_ttjj_btn4.png", "ac_ttjj_btn3.png", clkFun2, nil, getlocal("ac_ttjj_tab8"), ffsize)
    btnItem2:setAnchorPoint(ccp(0,0))
    local btnMenu2 = CCMenu:createWithItem(btnItem2);
    btnMenu2:setPosition(sx_btn,10)
    btnMenu2:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprite2:addChild(btnMenu2)
    self.btn2=btnItem2

    self.tvH=G_getLS(60,80)
    self.tvLen=#vo.log
    -- if acTtjjVoApi:getTodayFund()>=vo.goldDayLimit then
    --     self.tvLen=self.tvLen+1
    -- end
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,backSprite2:getPositionY()-backSprite2:getContentSize().height-10-20), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(0, 20)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self:updateUI()
end

function acTtjjDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local vo=acTtjjVoApi:getAcVo()
        local cfg=vo.log[idx+1]
        local ffsize=G_getLS(25,18)

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-10, self.tvH))
        backSprie:setAnchorPoint(ccp(0.5, 0))
        backSprie:setPosition(G_VisibleSizeWidth*0.5,0)
        backSprie:setOpacity(0)
        cell:addChild(backSprie)

        -- local titleLb = GetTTFLabelWrap(getlocal("ac_hlddp_lb1"),G_getLS(25,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        -- titleLb:setAnchorPoint(ccp(0.5,0.5))
        -- titleLb:setPosition(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height*0.5)
        -- titleLb:setColor(ccc3(101,227,254))
        -- backSprie:addChild(titleLb)

        local contentStr=""
        local color=G_ColorWhite

        -- if idx==self.tvLen-1 and acTtjjVoApi:getTodayFund()>=vo.goldDayLimit then
        --     contentStr=getlocal("ac_ttjj_tab12")
        -- else
            color=G_ColorYellowPro
            local rType=cfg[3]
            local rStr=""
            if rType == 1 then 
                rStr="metal"
              elseif rType == 2 then 
                rStr="oil"
              elseif rType == 3 then 
                rStr="silicon"
              elseif rType == 4 then 
                rStr="uranium"
              elseif rType == 5 then 
                rStr="money"
              end
              rStr=getlocal(rStr)
            if cfg[2] == 0 then
                contentStr=getlocal("ac_ttjj_tab13",{rStr,vo.collectSpeed})
            else
                contentStr=getlocal("ac_ttjj_tab11",{rStr,GetTimeStr(cfg[1])})
            end

            local timeStampLabel = GetTTFLabel(G_getDataTimeStr(cfg[4]),ffsize)
            timeStampLabel:setAnchorPoint(ccp(0,1))
            timeStampLabel:setPosition(5,self.tvH-5)
            timeStampLabel:setColor(color)
            backSprie:addChild(timeStampLabel)

            local tempLabel = GetTTFLabelWrap(contentStr,ffsize,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            tempLabel:setAnchorPoint(ccp(0,1))
            tempLabel:setPosition(150, self.tvH-5)
            tempLabel:setColor(color)
            backSprie:addChild(tempLabel)

            if cfg[2]>0 then
                local oldLabel = GetTTFLabel("+ "..tostring(cfg[2]),25)
                oldLabel:setAnchorPoint(ccp(0,1))
                oldLabel:setPosition(G_VisibleSizeWidth-100, self.tvH-5)
                backSprie:addChild(oldLabel)

                local iconGold = CCSprite:createWithSpriteFrameName("IconGold.png")
                iconGold:setAnchorPoint(ccp(0,1))
                iconGold:setPosition(oldLabel:getPositionX()+oldLabel:getContentSize().width,oldLabel:getPositionY())
                backSprie:addChild(iconGold)
            end
        -- end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acTtjjDialog:resetNum()
    local vo=acTtjjVoApi:getAcVo()

    self.tv:reloadData()

    if self.numNode1 then
        self.numNode1:removeFromParentAndCleanup(true)
        self.numNode1=nil
    end
    self.numNode1=CCNode:create()
    self.numNode1:setAnchorPoint(ccp(0.5,0.5))
    self.numNode1:setPosition(300,150)
    self.bkg1:addChild(self.numNode1)

    local numStr1=playerVo.daily_fund.."/"..vo.goldAllLimit
    local numLen1=#numStr1
    for i=1,numLen1 do
        local str=string.sub(numStr1,i,i)
        if str=="/" then
            str="10"
        end
        local numSp = LuaCCSprite:createWithSpriteFrameName("ac_ttjj_num_"..str..".png",function()end)
        numSp:setAnchorPoint(ccp(0,0))
        numSp:setPosition(i*numSp:getContentSize().width,0)
        self.numNode1:addChild(numSp)
    end

    if playerVo.daily_fund>=vo.goldAllLimit then
        self.btn1:setEnabled(false)
        self.tipLb1:setString(getlocal("ac_ttjj_tab5"))
    else
        self.btn1:setEnabled(true)
        self.tipLb1:setString(getlocal("ac_ttjj_tab9"))
    end

    ---------------------------------------

    if self.numNode2 then
        self.numNode2:removeFromParentAndCleanup(true)
        self.numNode2=nil
    end
    self.numNode2=CCNode:create()
    self.numNode2:setAnchorPoint(ccp(0.5,0.5))
    self.numNode2:setPosition(300,150)
    self.bkg2:addChild(self.numNode2)

    local costNum=acTtjjVoApi:getTodayFund()
    local lastNum=vo.goldDayLimit-costNum
    local numStr2=costNum.."/"..vo.goldDayLimit
    local numLen2=#numStr2
    for i=1,numLen2 do
        local str=string.sub(numStr2,i,i)
        if str=="/" then
            str="10"
        end
        local numSp = LuaCCSprite:createWithSpriteFrameName("ac_ttjj_num_"..str..".png",function()end)
        numSp:setAnchorPoint(ccp(0,0))
        numSp:setPosition(i*numSp:getContentSize().width,0)
        self.numNode2:addChild(numSp)
    end

    if costNum>=vo.goldDayLimit then
        self.btn2:setEnabled(false)
        self.tipLb2:setString(getlocal("ac_ttjj_tab6"))
    else
        self.btn2:setEnabled(true)
        self.tipLb2:setString(getlocal("ac_ttjj_tab10",{lastNum}))
    end
end

function acTtjjDialog:updateUI()
    self:resetNum()
end

function acTtjjDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

