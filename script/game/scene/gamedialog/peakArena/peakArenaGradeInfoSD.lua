
-- 巅峰竞技场 段位晋级介绍
peakArenaGradeInfoSD=smallDialog:new()
function peakArenaGradeInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 520
    nc.dialogHeight = 775

    return nc
end

function peakArenaGradeInfoSD:init(layerNum,parent,closeCallBack)

    self.layerNum = layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleLb = GetTTFLabel(getlocal("peakArena_gradeShow"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSize(self.dialogWidth-4,385))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(self.dialogWidth/2,self.dialogHeight-55)
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local cellWidth = bgWidth
    local cellHeight = 75
    local dataList = peakArenaVoApi:getUpgradeOpponentList()
    local cellNum = SizeOfTable(peakArenaCfg.main.section)
    
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1

            local backSprite = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
            backSprite:setAnchorPoint(ccp(0.5,0.5))
            backSprite:setPosition(cellWidth/2,cellHeight/2)
            cell:addChild(backSprite)

            local gradeSp = CCSprite:createWithSpriteFrameName(peakArenaVoApi:getGradePic(index))
            gradeSp:setAnchorPoint(ccp(0.5,0.5))
            gradeSp:setPosition(70,backSprite:getContentSize().height/2)
            gradeSp:setScale(70/gradeSp:getContentSize().height)
            backSprite:addChild(gradeSp)

            local gradeInfoStr = nil
            if index==1 then
                gradeInfoStr = getlocal("peakArena_gradeUpMax")
            else
                gradeInfoStr = getlocal("peakArena_gradeUpNeedRank",{peakArenaVoApi:getGradeUpgradeNeed(index)})
            end
            local gradeInfoLb = GetTTFLabelWrap(gradeInfoStr,G_getLS(20,16),CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            gradeInfoLb:setAnchorPoint(ccp(0,0.5))
            gradeInfoLb:setPosition(gradeSp:getPositionX()+gradeSp:getContentSize().width/2+30,gradeSp:getPositionY())
            backSprite:addChild(gradeInfoLb)
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,contentBg:getContentSize().height-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    contentBg:addChild(listTv)

    local gradeTitleBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
    gradeTitleBg:setAnchorPoint(ccp(0,1))
    gradeTitleBg:setPosition(8,contentBg:getPositionY()-contentBg:getContentSize().height-10)
    self.bgLayer:addChild(gradeTitleBg)

    local myGrade = peakArenaVoApi:getMyGrade()
    if myGrade==0 then
        myGrade = 5
    end
    local gradeTitleLb = GetTTFLabelWrap(getlocal("peakArena_gradeUpTitle",{peakArenaVoApi:getGradeStr(myGrade)}),G_getLS(20,18),CCSizeMake(gradeTitleBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    gradeTitleLb:setAnchorPoint(ccp(0,0.5))
    gradeTitleLb:setPosition(20,gradeTitleBg:getContentSize().height/2)
    gradeTitleBg:addChild(gradeTitleLb)

    local myGradeSp = CCSprite:createWithSpriteFrameName(peakArenaVoApi:getGradePic(myGrade))
    myGradeSp:setAnchorPoint(ccp(0.5,0.5))
    myGradeSp:setPosition(75,gradeTitleBg:getPositionY()-gradeTitleBg:getContentSize().height-70)
    self.bgLayer:addChild(myGradeSp)

    if peakArenaVoApi:checkMyGradeMax()==true then

        local conditionFontLb = GetTTFLabelWrap(getlocal("peakArena_gradeUpMaxPrompt"),G_getLS(20,18),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        conditionFontLb:setAnchorPoint(ccp(0,0.5))
        conditionFontLb:setPosition(myGradeSp:getPositionX()+myGradeSp:getContentSize().width/2+20,myGradeSp:getPositionY())
        self.bgLayer:addChild(conditionFontLb)

    else
        local conditionFontLb = GetTTFLabelWrap(getlocal("peakArena_conditionFont"),G_getLS(20,18),CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        conditionFontLb:setAnchorPoint(ccp(0,0.5))
        conditionFontLb:setPosition(myGradeSp:getPositionX()+myGradeSp:getContentSize().width/2+20,myGradeSp:getPositionY()+40)
        self.bgLayer:addChild(conditionFontLb)

        local needRank = peakArenaCfg.main.upgradeNeed[peakArenaVoApi:getMyGrade()] or peakArenaCfg.main.upgradeNeed[5]
        local conditionLb = GetTTFLabelWrap(getlocal("peakArena_condition",{peakArenaVoApi:getGradeStr(myGrade),needRank}),G_getLS(20,18),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        conditionLb:setAnchorPoint(ccp(0,0.5))
        conditionLb:setPosition(conditionFontLb:getPositionX()+conditionFontLb:getContentSize().width,conditionFontLb:getPositionY())
        if peakArenaVoApi:getMyRank()>0 and needRank>=peakArenaVoApi:getMyRank() then
            conditionLb:setColor(G_ColorEquipGreen)
        else
            conditionLb:setColor(G_ColorRedFlower)
        end
        self.bgLayer:addChild(conditionLb)

        local gradeUpFontLb = GetTTFLabelWrap(getlocal("peakArena_gradeUpFont"),G_getLS(20,18),CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        gradeUpFontLb:setAnchorPoint(ccp(0,0.5))
        gradeUpFontLb:setPosition(conditionFontLb:getPositionX(),myGradeSp:getPositionY()-30)
        self.bgLayer:addChild(gradeUpFontLb)

        local gradeUpDescLb = GetTTFLabelWrap(getlocal("peakArena_gradeUp"),G_getLS(20,18),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        gradeUpDescLb:setAnchorPoint(ccp(0,0.5))
        gradeUpDescLb:setPosition(conditionLb:getPositionX(),gradeUpFontLb:getPositionY())
        gradeUpDescLb:setColor(G_weakWarningColor)
        self.bgLayer:addChild(gradeUpDescLb)

    end

    local myGradeRankBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
    myGradeRankBg:setAnchorPoint(ccp(0,1))
    myGradeRankBg:setPosition(gradeTitleBg:getPositionX(),gradeTitleBg:getPositionY()-180)
    self.bgLayer:addChild(myGradeRankBg)

    local myGradeRankLb = GetTTFLabelWrap(getlocal("peakArena_myGrade",{peakArenaVoApi:getGradeAndRank(peakArenaVoApi:getMyGrade(),peakArenaVoApi:getMyRank())}),G_getLS(20,18),CCSizeMake(myGradeRankBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    myGradeRankLb:setAnchorPoint(ccp(0,0.5))
    myGradeRankLb:setPosition(gradeTitleLb:getPositionX(),myGradeRankBg:getContentSize().height/2)
    myGradeRankBg:addChild(myGradeRankLb)

    local function upgradeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
        if peakArenaVoApi:getMyGrade()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_upgradePrompt"),28)
            do return end
        end
        if peakArenaVoApi:checkPeakStatus1(1)==false then
            do return end
        end
        if peakArenaVoApi:checkPeakStatus2(3)==false then
            do return end
        end
        if peakArenaVoApi:getGradeUpgradeNeed(peakArenaVoApi:getMyGrade())<peakArenaVoApi:getMyRank() then
            do return end
        end
        peakArenaVoApi:showUpgradeSmallDialog(layerNum)
    end
    local upgradeItem = GetButtonItem6("peakArena_btn.png",upgradeHandler,getlocal("killRace_Grade_change_1"),G_getLS(20,16))
    upgradeItem:setAnchorPoint(ccp(0.5,0.5))
    upgradeItem:setPosition(self.dialogWidth/2,35)
    if peakArenaVoApi:getMyGrade()<=0 then
        upgradeItem:setEnabled(false)
    end
    if peakArenaVoApi:getGradeUpgradeNeed(peakArenaVoApi:getMyGrade())<peakArenaVoApi:getMyRank() then
        upgradeItem:setEnabled(false)
    end
    if peakArenaVoApi:checkMyGradeMax()==true then
        upgradeItem:setVisible(false)
    end

    local operatorBtn=CCMenu:createWithItem(upgradeItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(operatorBtn,2)

    local gradeUpBottomLb = GetTTFLabelWrap(getlocal("peakArena_gradeUpReward"),G_getLS(20,16),CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    gradeUpBottomLb:setAnchorPoint(ccp(0.5,0))
    gradeUpBottomLb:setPosition(self.dialogWidth/2,upgradeItem:getPositionY()+upgradeItem:getContentSize().height/2+15)
    gradeUpBottomLb:setColor(G_weakWarningColor)
    self.bgLayer:addChild(gradeUpBottomLb)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function peakArenaGradeInfoSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end




