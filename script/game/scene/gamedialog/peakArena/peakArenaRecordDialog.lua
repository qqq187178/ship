-- 巅峰竞技场 挑战记录
peakArenaRecordDialog=commonDialog:new()

function peakArenaRecordDialog:new(armsType,equipPos,closeCallBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acSubscribe.plist")
    spriteController:addTexture("public/acSubscribe.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    spriteController:addPlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:addTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    
    return nc
end

function peakArenaRecordDialog:initTableView()

    self.list = peakArenaReportVoApi:getReportList()

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-95-65))

    -- local topDescBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSubscribe_tv_bkg.png",CCRect(163, 43, 1, 1),function()end)
    -- topDescBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,150))
    -- topDescBg:setAnchorPoint(ccp(0.5,1))
    -- topDescBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)
    -- self.bgLayer:addChild(topDescBg)

    -- local titleLb = GetTTFLabelWrap(getlocal("peakArena_stats"),G_getLS(22,16),CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- titleLb:setAnchorPoint(ccp(0.5,0.5))
    -- titleLb:setPosition(topDescBg:getContentSize().width/2,topDescBg:getContentSize().height-15)
    -- titleLb:setColor(G_PropertyColor23)
    -- topDescBg:addChild(titleLb)

    -- local challengeTimesLb = GetTTFLabelWrap(getlocal("peakArena_reportTimes1",{self.data.bTimes}),G_getLS(22,16),CCSizeMake(G_getLS(220,300),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    -- challengeTimesLb:setAnchorPoint(ccp(0,1))
    -- challengeTimesLb:setPosition(G_getLS(70,50),topDescBg:getContentSize().height-55)
    -- topDescBg:addChild(challengeTimesLb)

    -- local challengeWinTimesLb = GetTTFLabelWrap(getlocal("peakArena_reportTimes2",{self.data.bWinTimes}),G_getLS(22,16),CCSizeMake(G_getLS(220,300),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    -- challengeWinTimesLb:setAnchorPoint(ccp(0,1))
    -- challengeWinTimesLb:setPosition(challengeTimesLb:getPositionX(),challengeTimesLb:getPositionY()-challengeTimesLb:getContentSize().height-15)
    -- topDescBg:addChild(challengeWinTimesLb)

    -- local defenseTimesLb = GetTTFLabelWrap(getlocal("peakArena_reportTimes3",{self.data.dTimes}),G_getLS(22,16),CCSizeMake(G_getLS(220,300),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    -- defenseTimesLb:setAnchorPoint(ccp(0,1))
    -- defenseTimesLb:setPosition(topDescBg:getContentSize().width/2+G_getLS(70,50),challengeTimesLb:getPositionY())
    -- topDescBg:addChild(defenseTimesLb)

    -- local defenseWinTimesLb = GetTTFLabelWrap(getlocal("peakArena_reportTimes4",{self.data.dWinTimes}),G_getLS(22,16),CCSizeMake(G_getLS(220,300),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    -- defenseWinTimesLb:setAnchorPoint(ccp(0,1))
    -- defenseWinTimesLb:setPosition(defenseTimesLb:getPositionX(),defenseTimesLb:getPositionY()-defenseTimesLb:getContentSize().height-15)
    -- topDescBg:addChild(defenseWinTimesLb)

    local posY1,posY2 = 100,70
    self.cellWidth = G_VisibleSizeWidth-50
    self.cellHeight = 140
    self.tvNum = SizeOfTable(self.list)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(25,posY2+5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    local bottomDescLb = GetTTFLabelWrap(getlocal("activity_xinchunhongbao_repordMax",{20}),G_t15,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    bottomDescLb:setAnchorPoint(ccp(0.5,0.5))
    bottomDescLb:setPosition(G_VisibleSizeWidth/2,35)
    self.bgLayer:addChild(bottomDescLb)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-posY1)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function peakArenaRecordDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        local cellData = self.list[index]

        local function clickHandler()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function requestCallBack()
                    self.list = peakArenaReportVoApi:getReportList()
                end
                peakArenaVoApi:showReportDetailHandler(requestCallBack,self.layerNum+1,index)
            end
        end
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45, 45, 10, 10),clickHandler)
        backSprie:setContentSize(CCSizeMake(self.cellWidth-4,self.cellHeight-8))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local typeIconSp = CCSprite:createWithSpriteFrameName("peakArena_report"..cellData.rtype..".png")
        typeIconSp:setPosition(50,bgHeight/2)
        backSprie:addChild(typeIconSp)

        local changeStr,changeFlag = peakArenaVoApi:getGradeChangeStr(cellData.grade,cellData.rank)
        local changeLb = GetTTFLabelWrap(changeStr,G_getLS(22,16),CCSizeMake(185,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        changeLb:setAnchorPoint(ccp(0,0.5))
        changeLb:setPosition(typeIconSp:getPositionX()+typeIconSp:getContentSize().width/2+5,typeIconSp:getPositionY()+typeIconSp:getContentSize().height/2-8)
        if changeFlag==1 then
            changeLb:setColor(G_ColorEquipGreen)
        elseif changeFlag==2 then
            changeLb:setColor(G_ColorRedFlower)
        end
        backSprie:addChild(changeLb)

        local timeLb = GetTTFLabelWrap(G_getDateStr(cellData.time,true,false),G_getLS(22,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        timeLb:setAnchorPoint(ccp(0,0.5))
        timeLb:setPosition(changeLb:getPositionX()+changeLb:getContentSize().width+5,changeLb:getPositionY())
        backSprie:addChild(timeLb)

        local descLb = GetTTFLabelWrap(peakArenaVoApi:getRecordChallengeDesc(cellData),G_getLS(22,16),CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(changeLb:getPositionX(),typeIconSp:getPositionY()-typeIconSp:getContentSize().height/2+8)
        descLb:setColor(G_subTitleColor)
        backSprie:addChild(descLb)

        local winIconSp = CCSprite:createWithSpriteFrameName("peakArena_result"..cellData.isVictory..".png")
        winIconSp:setPosition(bgWidth-60,bgHeight/2)
        backSprie:addChild(winIconSp)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function peakArenaRecordDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function peakArenaRecordDialog:dispose()

    G_displayAllCommonDialog()
    if self.operateFlag==true and self.closeCallBack then
        self.closeCallBack()
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/acSubscribe.plist")
    spriteController:removeTexture("public/acSubscribe.png")

    spriteController:removePlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:removeTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")
end
