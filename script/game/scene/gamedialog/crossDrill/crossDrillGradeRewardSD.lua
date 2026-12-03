
-- 跨服军演 段位奖励介绍
crossDrillGradeRewardSD=smallDialog:new()
function crossDrillGradeRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 550

    return nc
end

function crossDrillGradeRewardSD:init(layerNum,parent,closeCallBack)

    self.layerNum = layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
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
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setPosition(self.dialogWidth-closeBtnItem:getContentSize().width/2-12,self.dialogHeight-closeBtnItem:getContentSize().height/2-10)
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleLb = GetTTFLabel(getlocal("crossDrill_gradeReward"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    local topContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),function()end)
    topContentBg:setContentSize(CCSize(self.dialogWidth-10,60))
    topContentBg:setAnchorPoint(ccp(0.5,1))
    topContentBg:setPosition(self.dialogWidth/2,self.dialogHeight-55)
    self.bgLayer:addChild(topContentBg)

    local topDescLb = GetTTFLabelWrap(getlocal("crossDrill_gradeRewardDesc"),G_getLS(20,16),CCSizeMake(topContentBg:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0.5,0.5))
    topDescLb:setPosition(getCenterPoint(topContentBg))
    topContentBg:addChild(topDescLb)

    local myRankLb = GetTTFLabel(getlocal("shanBattle_myRank",{""}),G_getLS(20,16))
    myRankLb:setAnchorPoint(ccp(0,1))
    myRankLb:setPosition(15,topContentBg:getPositionY()-topContentBg:getContentSize().height-10)
    self.bgLayer:addChild(myRankLb)

    local noMyRankFlag = crossDrillVoApi:checkStatus(0,true)

    if noMyRankFlag ~= true then
        local myGradeSp = CCSprite:createWithSpriteFrameName(crossDrillVoApi:getGradeIconPic(crossDrillVoApi:getMyGrade()))
        myGradeSp:setAnchorPoint(ccp(0,0.5))
        myGradeSp:setPosition(myRankLb:getPositionX()+myRankLb:getContentSize().width+5,myRankLb:getPositionY()-myRankLb:getContentSize().height/2)
        myGradeSp:setScale(40/myGradeSp:getContentSize().height)
        self.bgLayer:addChild(myGradeSp)

        local myRankLb1 = GetTTFLabel(crossDrillVoApi:getMyRankStr(),G_getLS(20,16))
        myRankLb1:setAnchorPoint(ccp(0,0.5))
        myRankLb1:setPosition(myGradeSp:getPositionX()+myGradeSp:getContentSize().width*myGradeSp:getScale()+5,myGradeSp:getPositionY())
        self.bgLayer:addChild(myRankLb1)
    else
        local noRankLb = GetTTFLabel(getlocal("email_zanwu"),G_getLS(20,16))
        noRankLb:setAnchorPoint(ccp(0,0.5))
        noRankLb:setPosition(myRankLb:getPositionX()+myRankLb:getContentSize().width+5,myRankLb:getPositionY()-myRankLb:getContentSize().height/2)
        self.bgLayer:addChild(noRankLb)
    end

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSize(self.dialogWidth-10,myRankLb:getPositionY()-myRankLb:getContentSize().height-10-20))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(self.dialogWidth/2,myRankLb:getPositionY()-myRankLb:getContentSize().height-10)
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local cellWidth = bgWidth
    local cellHeight = 130
    local gradeRankList = crossDrillVoApi:getConfig("section")
    local cellNum = SizeOfTable(gradeRankList)
    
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

            local startRank = gradeRankList[index][1]
            local endRank = index < (#gradeRankList) and gradeRankList[index][2] or getlocal("crossDrill_peopleMax")

            local cellPic, titlePic = "newUI_bkg9.png", "newUI_titleBkg3.png"
            if noMyRankFlag ~= true then
                if index < cellNum then
                    if crossDrillVoApi:getMyRank() >= startRank and crossDrillVoApi:getMyRankStr() <= endRank then
                        cellPic = "crossDrill_rwdCell.png"
                        titlePic = "newUI_titleBkg3.png"
                    end
                else
                    if crossDrillVoApi:getMyRank() >= startRank then
                        cellPic = "crossDrill_rwdCell.png"
                        titlePic = "crossDrill_rwdCellTitle.png"
                    end
                end
            end

            local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName(cellPic,CCRect(2,2,1,1),function()end)
            backSprite:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
            backSprite:setAnchorPoint(ccp(0.5,0.5))
            backSprite:setPosition(cellWidth/2,cellHeight/2)
            cell:addChild(backSprite)

            local titleBgSp = CCSprite:createWithSpriteFrameName(titlePic)
            titleBgSp:setAnchorPoint(ccp(0.5,1))
            titleBgSp:setPosition(cellWidth/2,backSprite:getContentSize().height)
            backSprite:addChild(titleBgSp)

            local gradeSp = CCSprite:createWithSpriteFrameName(crossDrillVoApi:getGradeIconPic(index))
            gradeSp:setAnchorPoint(ccp(1,0.5))
            gradeSp:setPosition(95,titleBgSp:getContentSize().height/2)
            gradeSp:setScale(40/gradeSp:getContentSize().height)
            titleBgSp:addChild(gradeSp)

            local titleStr = nil
            if index < cellNum then
                titleStr = getlocal("rankTwo",{startRank,endRank})
            else
                titleStr = getlocal("crossDrill_gradeRewardRankStr",{startRank})
            end
            local gradeTitleLb = GetTTFLabel(titleStr,G_getLS(20,16))
            gradeTitleLb:setAnchorPoint(ccp(0,0.5))
            gradeTitleLb:setPosition(100,gradeSp:getPositionY())
            titleBgSp:addChild(gradeTitleLb)

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable() == true and listTv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end

            local rewardTb = crossDrillVoApi:getGradeRewardCfg(index)
            local rewardNum = SizeOfTable(rewardTb)
            local posXTb = G_getIconSequencePosx(2,(backSprite:getContentSize().width-50)/rewardNum,backSprite:getContentSize().width/2,rewardNum)
            local posY = (titleBgSp:getPositionY() - titleBgSp:getContentSize().height)/2
            for k, v in pairs(rewardTb) do
                local cellIdx = k
                local cellData = v
                local hideNum = true
                local iconSp = G_getItemIcon(cellData,70,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,(cellData.num>0),70,20,hideNum,true)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(posXTb[k],posY)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                backSprite:addChild(iconSp)
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,contentBg:getContentSize().height-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    contentBg:addChild(listTv)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function crossDrillGradeRewardSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end




