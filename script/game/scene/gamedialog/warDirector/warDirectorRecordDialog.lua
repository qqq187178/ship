warDirectorRecordDialog=commonDialog:new()

function warDirectorRecordDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = nil
    nc.listTv = nil
    nc.tvNum = 0

    return nc
end

function warDirectorRecordDialog:refreshList()
    self.showData = warDirectorVoApi:getChallengeRecordList()
    self.tvNum = SizeOfTable(self.showData)
end

--设置对话框里的tableView
function warDirectorRecordDialog:initTableView()

    if self.allTabs then
        for k,v in pairs(self.allTabs) do
            v:removeFromParentAndCleanup(true)
            self.allTabs[k] = nil
        end
    end
    
    self:refreshList()

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 150
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tvHeight = G_VisibleSizeHeight-105-80
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,tvHeight),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.listTv:setPosition(ccp(25,80))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,75)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,tvHeight+10))

    self.noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.noNumLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.noNumLb:setColor(G_subTitleColor)
    self.bgLayer:addChild(self.noNumLb,1)
    if self.tvNum>0 then
        self.noNumLb:setVisible(false)
    end

    local limitLb=GetTTFLabelWrap(getlocal("allianceWar2_limitNumLog",{6}),G_t4,CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    limitLb:setAnchorPoint(ccp(0.5,0.5))
    limitLb:setPosition(G_VisibleSizeWidth/2,40)
    self.bgLayer:addChild(limitLb)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function warDirectorRecordDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]
        if cellData then

            local function clickHandler(p1,p2,tag)
                PlayEffect(audioCfg.mouseClick)
                local function battleCallBack()
                    warDirectorVoApi:playRecordBattleData(cellData[1])
                end
                warDirectorVoApi:requestChallengeRecordBattle(battleCallBack,cellData[1])
            end

            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),clickHandler)
            backSprie:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight))
            backSprie:setOpacity(0)
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(0,0)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
            lineSp:setScaleX((self.tvBgWidth-6)/lineSp:getContentSize().width)
            lineSp:setAnchorPoint(ccp(0.5,0))
            lineSp:setPosition(bgWidth/2,0)
            backSprie:addChild(lineSp)

            local rid = cellData[1] -- 战报id
            local userId = cellData[2]
            local winFlag = cellData[3]==1 and cellData[3] or 2 -- 胜负
            local getPoint = cellData[4] -- 获得积分
            local recordTime = cellData[5]
            local difficult = cellData[6] or 4 -- 难度
            local killNum = cellData[7] or 0 -- 击杀

            local titleBgPic = "cell_header_orange.png"
            local winFlagPic = "SuccessHeader.png"
            if winFlag~=1 then
                titleBgPic = "cell_header_purple.png"
                winFlagPic = "LoseHeader.png"
            end
            local titleBgSp = CCSprite:createWithSpriteFrameName(titleBgPic)
            titleBgSp:setAnchorPoint(ccp(0,1))
            titleBgSp:setPosition(2,bgHeight-5)
            backSprie:addChild(titleBgSp)

            local posX = 0
            if difficult>3 then
                local diff = 4
                local num = difficult-3
                local posXTb = G_getIconSequencePosx(1,28,15,num)
                for k=1,num do
                    local diffSp = CCSprite:createWithSpriteFrameName("warDirect_challenge"..diff..".png")
                    diffSp:setAnchorPoint(ccp(0,0.5))
                    diffSp:setPosition(posXTb[k],titleBgSp:getContentSize().height/2)
                    titleBgSp:addChild(diffSp)

                    posX = diffSp:getPositionX() + diffSp:getContentSize().width + 5
                end
            else
                local diffSp = CCSprite:createWithSpriteFrameName("warDirect_challenge"..difficult..".png")
                diffSp:setAnchorPoint(ccp(0,0.5))
                diffSp:setPosition(15,titleBgSp:getContentSize().height/2)
                titleBgSp:addChild(diffSp)

                posX = diffSp:getPositionX() + diffSp:getContentSize().width + 5
            end

            local winLb = GetTTFLabelWrap(getlocal("warDirect_challengeRecordTitle",{getlocal("oceanExpedition_battle_result_"..winFlag)}),G_getLS(22,18),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            winLb:setAnchorPoint(ccp(0,0.5))
            winLb:setPosition(posX,titleBgSp:getContentSize().height/2)
            titleBgSp:addChild(winLb,1)
            
            local dateLb = GetTTFLabelWrap(G_getDateStr(recordTime,true,false),G_t5,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            dateLb:setAnchorPoint(ccp(1,0.5))
            dateLb:setPosition(bgWidth-8,titleBgSp:getPositionY()-titleBgSp:getContentSize().height/2)
            backSprie:addChild(dateLb,1)
        
            local winFlagSp = CCSprite:createWithSpriteFrameName(winFlagPic)
            winFlagSp:setAnchorPoint(ccp(0,0))
            winFlagSp:setPosition(10,25)
            winFlagSp:setScale(90/winFlagSp:getContentSize().height)
            backSprie:addChild(winFlagSp)

            local centerPosY = (titleBgSp:getPositionY()-titleBgSp:getContentSize().height)/2

            local pointLb = GetTTFLabelWrap(getlocal("warDirect_challengePoint",{"+"..getPoint}),G_getLS(G_t4,16),CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            pointLb:setAnchorPoint(ccp(0,0))
            pointLb:setPosition(winFlagSp:getPositionX()+winFlagSp:getContentSize().width*winFlagSp:getScale()+15,centerPosY+5)
            backSprie:addChild(pointLb,1)

            local killStr = killNum
            if killNum==1 then
                killStr = (killNum*100).."%%"
            elseif killNum==0 then
            else
                killStr = string.format("%.1f",killNum*100).."%%"
            end
            local killLb = GetTTFLabelWrap(getlocal("warDirect_recordKill",{killStr}),G_getLS(22,16),CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            killLb:setAnchorPoint(ccp(0,1))
            killLb:setPosition(pointLb:getPositionX(),centerPosY-5)
            backSprie:addChild(killLb,1)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function warDirectorRecordDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil   

end
