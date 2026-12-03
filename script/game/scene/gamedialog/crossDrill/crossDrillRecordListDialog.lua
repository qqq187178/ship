-- 跨服军演 战报列表
crossDrillRecordListDialog=commonDialog:new()

function crossDrillRecordListDialog:new(recordList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tvData = recordList

    G_ap("public/crossDrill/crossDrillImage1")
    return nc
end

function crossDrillRecordListDialog:initTableView()
    self.panelLineBg:setVisible(false)
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    self:initContent()
end

function crossDrillRecordListDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(ccp(0,0))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = 110
    self.tvNum = SizeOfTable(self.tvData)
    local posY1,posY2 = G_VisibleSizeHeight-100, 15
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,posY1-posY2),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,posY2)
    self.contentBg:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(50)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function crossDrillRecordListDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.tvData[idx + 1]
        if cellData  then

            local rid = cellData[1]
            local enemyInfo = cellData[2]
            local attackerWin = cellData[3]
            local rankChange = cellData[4]
            local attackerUid = cellData[5]
            local battleDate = cellData[6]
            local isAttacker = G_checkIsSameNumber(playerVoApi:getUid(),attackerUid)
            local isWin = isAttacker == true and attackerWin or (1 - attackerWin)

            local function clickCellHandler()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function showResultHandler(troopData)
                        local resultData = {bresult={}}
                        resultData.bresult.br = {}
                        for k, v in pairs(troopData.round) do
                            resultData.bresult.br[k] = isAttacker == true and v or (1 - v)
                        end
                        resultData.bresult.win = isWin
                        resultData.bresult.id = rid
                        resultData.allTroop = isAttacker == true and { troopData.atroops, troopData.dtroops } or { troopData.dtroops, troopData.atroops }
                        crossDrillVoApi:showBattleResultSmallDialog(self.layerNum+1,self,nil,resultData,true)
                    end
                    crossDrillVoApi:requestRecordTroopData(showResultHandler,rid)
                end
            end

            local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("crossDrill_recordCell"..(isAttacker == true and isWin or (1 - isWin))..".png",CCRect(2, 2, 2, 2),clickCellHandler)
            backSprite:setPosition(self.cellWidth/2,self.cellHeight/2)
            backSprite:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(backSprite)

            local bgWidth = backSprite:getContentSize().width
            local bgHeight = backSprite:getContentSize().height

            local rankChangeLb = GetTTFLabelWrap(rankChange,22,CCSizeMake(60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
            rankChangeLb:setPosition(52,bgHeight/2+3)
            if rankChange > 0 then
                rankChangeLb:setColor(G_PropertyColor18)
            end
            backSprite:addChild(rankChangeLb)

            local changeArrowSp = CCSprite:createWithSpriteFrameName("crossDrill_arrow"..(isAttacker == true and 1 or 0)..".png")
            changeArrowSp:setAnchorPoint(ccp(0,0.5))
            changeArrowSp:setPosition(rankChangeLb:getPositionX()+rankChangeLb:getContentSize().width/2+5,rankChangeLb:getPositionY())
            backSprite:addChild(changeArrowSp)
            
            local params = {}
            params.posX = 125
            params.headWidth = 90
            params.posY = bgHeight/2+params.headWidth/2
            params.parent = backSprite
            params.pic = enemyInfo[4]
            params.border = enemyInfo[5]
            params.add = enemyInfo[6]
            G_addPhotoCommon(params)

            local nameLb = GetTTFLabelWrap(crossDrillVoApi:getChallengerName(enemyInfo[3],enemyInfo[2],enemyInfo[1]),G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(params.posX+params.headWidth+10,params.posY-5)
            backSprite:addChild(nameLb)

            local powerIcon = CCSprite:createWithSpriteFrameName("crossDrill_fightIcon.png")
            powerIcon:setAnchorPoint(ccp(0,0))
            powerIcon:setPosition(nameLb:getPositionX()+10,params.posY-params.headWidth+5)
            powerIcon:setScale(30/powerIcon:getContentSize().height)
            backSprite:addChild(powerIcon)

            local powerLb = GetTTFLabel(FormatNumber(enemyInfo[8]),G_t5)
            powerLb:setAnchorPoint(ccp(0,0.5))
            powerLb:setPosition(powerIcon:getPositionX()+powerIcon:getContentSize().width*powerIcon:getScale()+5,powerIcon:getPositionY()+powerIcon:getContentSize().height*powerIcon:getScale()/2)
            backSprite:addChild(powerLb)

            local dateLb = GetTTFLabelWrap(G_getDataTimeStr(battleDate, false,false),G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
            dateLb:setAnchorPoint(ccp(1,1))
            dateLb:setPosition(bgWidth-25,nameLb:getPositionY())
            backSprite:addChild(dateLb)

            local gotoSp = CCSprite:createWithSpriteFrameName("crossDrill_detail.png")
            gotoSp:setAnchorPoint(ccp(1,0.5))
            gotoSp:setPosition(dateLb:getPositionX(),powerLb:getPositionY())
            backSprite:addChild(gotoSp)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function crossDrillRecordListDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil 

    G_rp("public/crossDrill/crossDrillImage1")
end
