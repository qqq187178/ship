
-- 爬塔关卡 小关卡界面
towerMissionStageDialog=commonDialog:new()

function towerMissionStageDialog:new(id,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mapDirection = 1
    nc.layerWidth = 0
    nc.layerHeight = 0
    nc.boundingBoxWidth = 0
    nc.boundingBoxHeight = 0

    nc.chapterId = id
    nc.parent = parent

    nc.stageSpList = nil

    return nc
end

function towerMissionStageDialog:initTableView()

    self.panelLineBg:setVisible(false)

    self.bgLayer:setOpacity(0)

    if self.closeBtn then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtnItem = nil
        self.closeBtn = nil

        self.titleLabel:removeFromParentAndCleanup(true)
        self.titleLabel = nil

        local function close()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)   
            return self:closeForSelf()
        end

        self.closeBtnItem = GetButtonItem9("towerMission_close1.png","towerMission_close2.png",nil,close)
        self.closeBtnItem:setAnchorPoint(ccp(1,1))
        self.closeBtnItem:setPosition(G_VisibleSizeWidth, G_VisibleSizeHeight) 

        self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
        self.closeBtn:setPosition(0,0)
        self.bgLayer:addChild(self.closeBtn,11)

        local closeBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("towerMission_black2.png",CCRect(24,24,2,2),function()end)
        closeBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.closeBtnItem:getContentSize().height))
        closeBgSp:setAnchorPoint(ccp(0.5,1))
        closeBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight)
        self.bgLayer:addChild(closeBgSp, 10)

        self.titleLabel = GetTTFLabelWrap(towerMissionVoApi:getChapterName(self.chapterId),G_getLS(24, 20),CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        self.titleLabel:setPosition(getCenterPoint(closeBgSp))
        closeBgSp:addChild(self.titleLabel)
    end

    local function tmpHandler(...)
       return self:clayerTouchEvent(...)
    end

    self.clayer=CCLayer:create()
    self.clayer:setPosition(0,0)
    self.clayer:setTouchEnabled(true)
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.bgLayer:addChild(self.clayer,2)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    self.sceneSp=CCSprite:create("public/towerMission/towerMission_stageMap"..self.chapterId..".jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.sceneSp:setAnchorPoint(ccp(0, 0))
    self.sceneSp:setPosition(0, 0)
    self.clayer:addChild(self.sceneSp)

    self.layerWidth = self.layerWidth + self.sceneSp:getContentSize().width
    self.layerHeight = self.layerHeight + self.sceneSp:getContentSize().height
    self.boundingBoxWidth = self.boundingBoxWidth + self.sceneSp:getContentSize().width
    self.boundingBoxHeight = self.boundingBoxHeight + self.sceneSp:getContentSize().height

    self.scheduleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("towerMission_bar_border.png",CCRect(24,24,2,2),function()end)
    self.scheduleBgSp:setContentSize(CCSizeMake(470,150))
    self.scheduleBgSp:setAnchorPoint(ccp(0.5,0))
    self.scheduleBgSp:setPosition(G_VisibleSizeWidth/2,15)
    self.scheduleBgSp:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.scheduleBgSp, 10)

    self.stageOkNumLb, self.okScheduleBar = towerMissionVoApi:addChapterScheduleContent(self.scheduleBgSp, self, self.layerNum, self.scheduleBgSp:getContentSize().width/2, self.scheduleBgSp:getContentSize().height - 20, 30)
    self.okScheduleBar:setPercentage(towerMissionVoApi:getChapterStageOkNum(self.chapterId)/towerMissionVoApi:getMaxStageNum()*100)

    self:initContent()
end

function towerMissionStageDialog:initContent()

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(self.layerWidth,self.layerHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.contentBg:setOpacity(0)
    self.sceneSp:addChild(self.contentBg,1)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    self.cursorSp = CCSprite:createWithSpriteFrameName("towerMission_cursor.png")
    self.cursorSp:setPosition(-9999,-9999)
    self.contentBg:addChild(self.cursorSp, 4)

    local function clickStageHandler(p1, p2, tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.isMoved==true then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        local stageId = tag - 100
        towerMissionVoApi:showBattleDialog(self.layerNum+1,self.chapterId,stageId,self)
    end

    self.stageSpList = {}
    self.lineSpList = {}

    for stageId = 1, towerMissionVoApi:getMaxStageNum(), 1 do
        self:refreshStageSp(stageId,clickStageHandler)
        if stageId > 1 then
            self:refreshStageLineSp(stageId)
        end
    end

    self:focusCurStage()
end

function towerMissionStageDialog:refreshCursorSp(stageId, fleetSp)
    if towerMissionVoApi:getStageStatus(self.chapterId, stageId - 1) == 2 and towerMissionVoApi:getStageStatus(self.chapterId, stageId) < 2 then
        self.cursorSp:setPosition(fleetSp:getPositionX(), fleetSp:getPositionY())
        self.curStageId = stageId
    end
    if towerMissionVoApi:getStageStatus(self.chapterId, stageId) == 1 then
        if fleetSp.idxLb then
            fleetSp.idxLb:setVisible(false)
        end
    else
        if fleetSp.idxLb then
            fleetSp.idxLb:setVisible(true)
        end
    end
end

function towerMissionStageDialog:getFleetPos(stageId)
    local eid = towerMissionVoApi:getStageIdByChapter(self.chapterId, stageId, true)
    local fleetPos = towerMissionVoApi:getMissionCfg(eid, "pos")
    return fleetPos[1], fleetPos[2]
end

function towerMissionStageDialog:refreshStageSp(stageId,clickStageHandler)
    if self.stageSpList[stageId] == nil then
        local fleetSp = LuaCCSprite:createWithSpriteFrameName(towerMissionVoApi:getStagePic(self.chapterId, stageId), clickStageHandler)
        local posX, posY = self:getFleetPos(stageId)
        fleetSp:setPosition(posX, posY)
        fleetSp:setTag(100 + stageId)
        fleetSp:setTouchPriority(-(self.layerNum-1)*20-4)
        fleetSp:setIsSallow(false)
        self.contentBg:addChild(fleetSp, 5)

        self.stageSpList[stageId] = fleetSp

        local flagSp = CCSprite:createWithSpriteFrameName(towerMissionVoApi:getStageFlagPic(self.chapterId, stageId))
        flagSp:setAnchorPoint(ccp(0.5, 0))
        flagSp:setPosition(fleetSp:getContentSize().width/2,fleetSp:getContentSize().height/2+10)
        fleetSp:addChild(flagSp)

        local idxLb = G_addLb(flagSp, ccp(flagSp:getContentSize().width/2,flagSp:getContentSize().height - 5), stageId, 22, {anchorCcp=ccp(0.5, 1)})

        fleetSp.flagSp = flagSp
        fleetSp.idxLb = idxLb

        self:refreshCursorSp(stageId, fleetSp)
    else
        local fleetSp = self.stageSpList[stageId]
        if tolua.cast(fleetSp, "LuaCCSprite") then
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(towerMissionVoApi:getStagePic(self.chapterId, stageId))
            fleetSp:setDisplayFrame(frame)

            self:refreshCursorSp(stageId, fleetSp)

            local flagSp = fleetSp.flagSp
            if flagSp and tolua.cast(flagSp, "CCSprite") then
                local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(towerMissionVoApi:getStageFlagPic(self.chapterId, stageId))
                flagSp:setDisplayFrame(frame1)
            end
        end
    end
end

function towerMissionStageDialog:refreshBottomContent()
    self.stageOkNumLb:setString(getlocal("towerMission_stageOkNum",{towerMissionVoApi:getChapterStageOkNum(self.chapterId)}))
    self.okScheduleBar:setPercentage(towerMissionVoApi:getChapterStageOkNum(self.chapterId)/towerMissionVoApi:getMaxStageNum()*100)
    for k = 1, 2 do
        local sp = tolua.cast(self.scheduleBgSp:getChildByTag(k + 1000), "LuaCCSprite")
        if sp then
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("towerMission_box"..k.."_"..towerMissionVoApi:getChapterRewardBoxStatus(self.chapterId,k)..".png")
            sp:setDisplayFrame(frame)
        end
    end
end

function towerMissionStageDialog:getLinePos(stageId)
    local eid = towerMissionVoApi:getStageIdByChapter(self.chapterId, stageId, true)
    local pos = towerMissionVoApi:getMissionCfg(eid, "lpos")
    return pos[1], pos[2]
end

function towerMissionStageDialog:getLineRadius(stageId)
    local eid = towerMissionVoApi:getStageIdByChapter(self.chapterId, stageId, true)
    return towerMissionVoApi:getMissionCfg(eid, "rad")
end

function towerMissionStageDialog:refreshStageLineSp(stageId)
    if stageId > 1 then
        if self.lineSpList[stageId] == nil then
            local lineSp = CCSprite:createWithSpriteFrameName("towerMission_line"..towerMissionVoApi:getLineStatus(self.chapterId, stageId)..".png")
            local posX, posY = self:getLinePos(stageId)
            lineSp:setPosition(posX, posY)
            lineSp:setRotation(self:getLineRadius(stageId))
            self.contentBg:addChild(lineSp, 2)

            self.lineSpList[stageId] = lineSp
        else
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("towerMission_line"..towerMissionVoApi:getLineStatus(self.chapterId, stageId)..".png")
            self.lineSpList[stageId]:setDisplayFrame(frame)
        end
    end
end

function towerMissionStageDialog:refreshStageLineSpAll()
    for stageId = 1, towerMissionVoApi:getMaxStageNum(), 1 do
        if stageId > 1 then
            self:refreshStageLineSp(stageId)
        end
    end
end

function towerMissionStageDialog:focusCurStage()
    if self.curStageId and self.stageSpList and self.stageSpList[self.curStageId] then
        local curStagePosY = self.stageSpList[self.curStageId]:getPositionY()
        self.clayer:setPosition(self.clayer:getPositionX(), self.layerHeight / 2 - 50 - curStagePosY)
        self:checkBound()
    end
end

function towerMissionStageDialog:clayerTouchEvent(fn,x,y,touch)
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if fn=="began" then
        if self.touchEnable==false or self.bgLayer:isVisible()==false then
            return 0
        end
        self.isMoved=false
        if tolua.cast(touch,"CCTouch") then
            self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            return 1
        end
        return 0
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        -- 拖拽屏幕
        if (math.abs(moveDisPos.y)+math.abs(moveDisPos.x))<20 then
            self.isMoved=false
            do return end
        end
        local tmpPos
        if self.mapDirection==0 then
            tmpPos=ccpAdd(ccp(self.clayer:getPosition()),ccp(moveDisPos.x,0))
        else
            tmpPos=ccpAdd(ccp(self.clayer:getPosition()),ccp(0,moveDisPos.y))
        end
        self.clayer:setPosition(tmpPos)
        self:checkBound()
        self.isMoving=true
        self.firstOldPos=curPos
    elseif fn=="ended" then
        if self.touchEnable==false then
            do return end
        end
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        if self.isMoving==true then
            self.isMoving=false
        end
    end
end

-- 检查滑动边缘，防止地图出界
function towerMissionStageDialog:checkBound(pos)
    local tmpPos
    if pos==nil then
        tmpPos= ccp(self.clayer:getPosition())
    else
        tmpPos=pos
    end
    if self.mapDirection==0 then
        if tmpPos.x>0 then
            tmpPos.x=0
        elseif tmpPos.x<(G_VisibleSize.width-self.boundingBoxWidth) then
            tmpPos.x=G_VisibleSize.width-self.boundingBoxWidth
        end
    else
        if tmpPos.y>0 then
            tmpPos.y=0
        elseif tmpPos.y<(G_VisibleSize.height-self.boundingBoxHeight) then
            tmpPos.y=G_VisibleSize.height-self.boundingBoxHeight
        end
    end
    if pos==nil then
        self.clayer:setPosition(tmpPos)
    else
        return tmpPos
    end
end

function towerMissionStageDialog:closeForSelf()
    if self and self.parent and self.parent.refreshChapterDisplayStatus then
        self.parent:refreshChapterDisplayStatus(self.chapterId)
        self.parent:refreshChapterDisplayStatus(self.chapterId + 1)
    end
    self:close()
end

function towerMissionStageDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

end
