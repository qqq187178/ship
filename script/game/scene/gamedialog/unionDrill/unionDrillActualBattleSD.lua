-- 联合军演 实时战况
unionDrillActualBattleSD=smallDialog:new()
function unionDrillActualBattleSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 536
    nc.dialogHeight = 750
    nc.leftTimeTb = {}

    return nc
end

function unionDrillActualBattleSD:init(layerNum)

    self.layerNum=layerNum
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266, 60, 1, 1),function()end)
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
        return self:close()
    end
    local closeBtnItem
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(self.dialogWidth-closeBtnItem:getContentSize().width-12,self.dialogHeight-closeBtnItem:getContentSize().height-10)
    dialogBg:addChild(self.closeBtn)
    
    local fontSize = G_getLS(25,22)
    local titleStr = getlocal("unionDrill_actualBtn")
    local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height/2-10))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorWhite)
    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    G_addSp(dialogBg, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "unionDrill_infoBkg.png", {anchorCcp=ccp(0.5, 1), childNum=0})

    local difficult = unionDrillVoApi:getFubenDifficultLv()
    local signSp = CCSprite:createWithSpriteFrameName("unionDrill_taskDiff"..difficult..".png")
    signSp:setAnchorPoint(ccp(0,0.5))
    signSp:setPosition(20,self.dialogHeight-90)
    signSp:setScale(50/signSp:getContentSize().height)
    dialogBg:addChild(signSp)

    local diffLb = GetTTFLabelWrap(getlocal("alienWeapon_explore_diff")..getlocal("unionDrill_diff"..difficult),G_t4,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    diffLb:setAnchorPoint(ccp(0,0.5))
    diffLb:setPosition(signSp:getPositionX()+signSp:getContentSize().width*signSp:getScale()+10,signSp:getPositionY())
    diffLb:setColor(G_tenderPropColor[difficult])
    dialogBg:addChild(diffLb)

    self.targetLb = GetTTFLabelWrap(getlocal("unionDrill_winTarget",{unionDrillVoApi:getFubenNpcNum()-unionDrillVoApi:getFubenAlive(),unionDrillVoApi:getFubenNpcNum()}),G_t5,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.targetLb:setAnchorPoint(ccp(0,1))
    self.targetLb:setPosition(diffLb:getPositionX(),signSp:getPositionY()-signSp:getContentSize().height*signSp:getScale()/2-10)
    self.targetLb:setColor(ccc3(180,180,180))
    dialogBg:addChild(self.targetLb)

    self.warTimeLb = GetTTFLabelWrap(getlocal("unionDrill_warTime")..GetTimeStrForFleetSlot(unionDrillVoApi:getFubenEndTime()-base.serverTime),G_t5,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.warTimeLb:setAnchorPoint(ccp(0,1))
    self.warTimeLb:setPosition(diffLb:getPositionX(),self.targetLb:getPositionY()-self.targetLb:getContentSize().height-10)
    self.warTimeLb:setColor(ccc3(180,180,180))
    dialogBg:addChild(self.warTimeLb)

    local posY = self.warTimeLb:getPositionY()-self.warTimeLb:getContentSize().height-20
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-10,posY-15))
    blackBg:setPosition(self.dialogWidth/2,posY)
    dialogBg:addChild(blackBg)

    self:refreshTv()

    self.cellWidth = 524
    self.cellHeight = 160
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,blackBg:getContentSize().height-12),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(2,6))
    blackBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    base:addNeedRefresh(self)
end

function unionDrillActualBattleSD:refreshTv()
    self.troopList = unionDrillVoApi:getAllTroopQueue(true)
    self.troopNum = #self.troopList

    self.leftTimeTb = {}

    if self.tv then
        self.pauseTick = true
        local recordPoint=self.queueTv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        self.pauseTick = false
    end
end

function unionDrillActualBattleSD:tick()
    if self.pauseTick==true then
        do return end
    end
    if self.warTimeLb then
        local time = unionDrillVoApi:getFubenEndTime()
        if time>0 then
            self.warTimeLb:setString(getlocal("unionDrill_warTime")..GetTimeStrForFleetSlot(time-base.serverTime))
        end
    end
    if self.targetLb then
        self.targetLb:setString(getlocal("unionDrill_winTarget",{unionDrillVoApi:getFubenNpcNum()-unionDrillVoApi:getFubenAlive(),unionDrillVoApi:getFubenNpcNum()}))
    end
    for k,v in pairs(self.leftTimeTb) do
        if self.pauseTick==true then
            do return end
        end
        local cellData = self.troopList[k]
        if cellData then
            v:setString(GetTimeStrForFleetSlot(cellData.t2-base.serverTime))
        end
    end
end

function unionDrillActualBattleSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.troopNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx+1
        local cellData = self.troopList[cellIdx]

        local cellPic = unionDrillVoApi:checkIslandIsNpc(cellData.attacker)==true and "unionDrill_infoCellBkg_blue.png" or "unionDrill_infoCellBkg_red.png"
        local backSprie = G_addSp(cell, ccp(self.cellWidth*0.5, self.cellHeight), cellPic, {anchorCcp=ccp(0.5, 1), childNum=0})

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local diffBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
        diffBg:setAnchorPoint(ccp(0.5,1))
        diffBg:setPosition(bgWidth/2,bgHeight)
        backSprie:addChild(diffBg)

        local troopType = unionDrillVoApi:checkIslandIsNpc(cellData.attacker)==true and 2 or 1
        local troopTypeLb = GetTTFLabelWrap(getlocal("unionDrill_troopType"..troopType),G_t5,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        troopTypeLb:setAnchorPoint(ccp(0,0.5))
        troopTypeLb:setPosition(25,diffBg:getContentSize().height/2)
        if troopType==1 then
            troopTypeLb:setColor(G_subTitleColor)
        else
            troopTypeLb:setColor(G_PropertyColor22)
        end
        diffBg:addChild(troopTypeLb)

        local leftTimeLb = GetTTFLabelWrap(GetTimeStrForFleetSlot(cellData.t2-base.serverTime),G_t5,CCSizeMake(150,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
        leftTimeLb:setAnchorPoint(ccp(1,0.5))
        leftTimeLb:setPosition(diffBg:getContentSize().width-25,diffBg:getContentSize().height/2)
        diffBg:addChild(leftTimeLb)
        self.leftTimeTb[cellIdx] = leftTimeLb

        local leftKey = cellData.attacker
        local rightKey = cellData.targetid
        if troopType==2 then
            leftKey = cellData.targetid
            rightKey = cellData.attacker
        end

        local posX = 30
        local headWidth = 80
        local posY = bgHeight/2-10

        local function addPlayerIcon(islandKey,tmpPosX)

            local infoVo = unionDrillVoApi:getMemberData(islandKey)

            local userName = infoVo[2]
            local userHeadPic = infoVo[5]
            local userHeadBorder = infoVo[6]
            local userHeadAdd = infoVo[7]

            local posTb = {ccp(tmpPosX+headWidth/2,posY),ccp(tmpPosX,posY+headWidth/2)}
            local photoSp = playerVoApi:getPlayerPhotoSpGroup2(userHeadPic,{userHeadBorder,userHeadAdd},nil,nil,nil,"unionDrill_picBoxBg.png")
            photoSp:setScale(headWidth/photoSp:getContentSize().height)
            photoSp:setAnchorPoint(ccp(0.5,0.5))
            photoSp:setPosition(posTb[1].x,posTb[1].y)
            backSprie:addChild(photoSp,2)
            
            local nameLb = GetTTFLabelWrap(userName,20,CCSizeMake(150,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0.5,1))
            nameLb:setPosition(photoSp:getPositionX(),photoSp:getPositionY()-headWidth/2)
            backSprie:addChild(nameLb,2)
        end

        local function addNpcIcon(islandKey,tmpPosX)

            local infoVo = unionDrillVoApi:getMemberData(islandKey) 

            local npcPic = unionDrillVoApi:getIslandPic(islandKey)
            local npcPicSp = CCSprite:createWithSpriteFrameName(npcPic)
            npcPicSp:setAnchorPoint(ccp(0.5,0.5))
            npcPicSp:setScale(headWidth/npcPicSp:getContentSize().height)
            npcPicSp:setPosition(tmpPosX,posY)
            backSprie:addChild(npcPicSp,2)
            
            local nameLb = GetTTFLabelWrap(unionDrillVoApi:getNpcName(islandKey,infoVo[2]),20,CCSizeMake(150,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0.5,1))
            nameLb:setPosition(npcPicSp:getPositionX(),npcPicSp:getPositionY()-headWidth/2)
            backSprie:addChild(nameLb,2)
        end

        if unionDrillVoApi:checkIslandIsNpc(leftKey)==true then
            addNpcIcon(leftKey,posX+headWidth/2)
        else
            addPlayerIcon(leftKey,posX)
        end

        if unionDrillVoApi:checkIslandIsNpc(rightKey)==true then
            addNpcIcon(rightKey,bgWidth-posX-headWidth/2)
        else
            addPlayerIcon(rightKey,bgWidth-posX-headWidth)
        end

        local index = 2
        local arrowSpTb = {}
        -- 中间箭头
        for k=1,3 do
            local arrowSp = CCSprite:createWithSpriteFrameName("unionDrill_"..troopType.."Arrow"..(k%2)..".png")
            arrowSp:setAnchorPoint(ccp(0.5,0.5))
            arrowSp:setPosition(bgWidth/2+(k-2)*arrowSp:getContentSize().width,posY-10)
            backSprie:addChild(arrowSp,2)
            table.insert(arrowSpTb,arrowSp)

            if k==index then
                
            end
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

function unionDrillActualBattleSD:dispose()

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
end




