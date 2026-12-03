function smallDialog:showAllianceRewardsDialog(bgSrc,size,fullRect,inRect,data,callback,istouch,isuseami,layerNum)
	local sd=smallDialog:new()
  	sd:initAllianceRewardsDialog(bgSrc,size,fullRect,inRect,data,callback,istouch,isuseami,layerNum)
end

function smallDialog:initAllianceRewardsDialog(bgSrc,size,fullRect,inRect,data,callback,istouch,isuseami,layerNum)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function nilFun()
    end
    if baseAdd==nil then
        baseAdd=0
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,nilFun)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local spriteTitle = CCSprite:createWithSpriteFrameName("ShapeTank.png");
    spriteTitle:setAnchorPoint(ccp(0.5,0.5));
    spriteTitle:setPosition(ccp(self.bgSize.width/2,self.bgSize.height+20))
    self.bgLayer:addChild(spriteTitle,2)
    local spriteTitle1 = CCSprite:createWithSpriteFrameName("ShapeGift.png");
    spriteTitle1:setAnchorPoint(ccp(0.5,0.5));
    spriteTitle1:setPosition(ccp(self.bgSize.width/2,self.bgSize.height+20))
    self.bgLayer:addChild(spriteTitle1,2)
    local spriteShapeAperture = CCSprite:createWithSpriteFrameName("ShapeAperture.png");
    spriteShapeAperture:setAnchorPoint(ccp(0.5,0.5));
    spriteShapeAperture:setPosition(ccp(self.bgSize.width/2,self.bgSize.height+20))
    self.bgLayer:addChild(spriteShapeAperture,1)

    if data==nil then
        do return end
    end

    -- local titleLb=GetTTFLabel(getlocal("activity_chunjiepansheng_getReward"),30)
    local titleLb=GetTTFLabelWrap(getlocal("activity_chunjiepansheng_getReward"),30,CCSize(size.width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    titleLb:setAnchorPoint(ccp(0.5,1))
    titleLb:setColor(G_ColorYellowPro)
    titleLb:setPosition(ccp(size.width/2,size.height-40))
    self.bgLayer:addChild(titleLb,3)
    local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
    lineSp:setAnchorPoint(ccp(0.5,1))
    lineSp:setScaleX(size.width/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(size.width/2,titleLb:getPositionY()-titleLb:getContentSize().height/2-20))
    self.bgLayer:addChild(lineSp)

    local posX=20
    local wordSpace=10
    local textW=size.width-posX
    local textSize=25
    -- local customCountLb=GetTTFLabel(getlocal("alliance_custom_reward").."："..data.customNum,25)
    local customCountLb=GetTTFLabelWrap(getlocal("alliance_custom_reward").."："..data.customNum,textSize,CCSize(textW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    customCountLb:setAnchorPoint(ccp(0,1))
    customCountLb:setPosition(ccp(posX,titleLb:getPositionY()-titleLb:getContentSize().height-20))
    self.bgLayer:addChild(customCountLb)

    -- local bCountLb=GetTTFLabel(getlocal("alliance_boss_rewardbox").."："..data.bcount,textSize)
    local bCountLb=GetTTFLabelWrap(getlocal("alliance_boss_rewardbox").."："..data.bossCount,textSize,CCSize(textW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    bCountLb:setAnchorPoint(ccp(0,1))
    bCountLb:setPosition(ccp(posX,customCountLb:getPositionY()-customCountLb:getContentSize().height-wordSpace))
    self.bgLayer:addChild(bCountLb)

    -- local donateCountLb=GetTTFLabel(getlocal("my_alliance_donate").."："..data.curDonate,textSize)
    local donateCountLb=GetTTFLabelWrap(getlocal("my_alliance_donate").."："..data.curDonate.." - "..data.costDonate,textSize,CCSize(textW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    donateCountLb:setAnchorPoint(ccp(0,1))
    donateCountLb:setPosition(ccp(posX,bCountLb:getPositionY()-bCountLb:getContentSize().height-wordSpace))
    self.bgLayer:addChild(donateCountLb)
    -- local costDonateLb=GetTTFLabel(" - "..data.costDonate,textSize)
    -- costDonateLb:setAnchorPoint(ccp(0,1))
    -- costDonateLb:setPosition(ccp(donateCountLb:getPositionX()+donateCountLb:getContentSize().width,donateCountLb:getPositionY()))
    -- costDonateLb:setColor(G_ColorRed)
    -- self.bgLayer:addChild(costDonateLb)

    -- local rewardLb=GetTTFLabel(getlocal("alliance_rewardlist_pro").."：",textSize)
    local rewardLb=GetTTFLabelWrap(getlocal("alliance_rewardlist_pro").."：",textSize,CCSize(textW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    rewardLb:setAnchorPoint(ccp(0,1))
    rewardLb:setPosition(ccp(posX,donateCountLb:getPositionY()-donateCountLb:getContentSize().height-wordSpace))
    self.bgLayer:addChild(rewardLb)

    local cellWidth=self.bgLayer:getContentSize().width-60
    local cellHeight=140
    local tvHeight=200
    local capInSet=CCRect(20, 20, 10, 10)
    local rewardMainSP=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,nilFun)
    rewardMainSP:setContentSize(CCSizeMake(cellWidth+20,tvHeight+20))
    rewardMainSP:setAnchorPoint(ccp(0.5,1))
    rewardMainSP:setPosition(size.width/2,rewardLb:getPositionY()-rewardLb:getContentSize().height-wordSpace)
    self.bgLayer:addChild(rewardMainSP)

    local rewardCount=SizeOfTable(data.rewardTab)
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return rewardCount
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local rewardItem=data.rewardTab[idx+1]
            if rewardItem and rewardItem.name and rewardItem.num then
                local icon,scale=G_getItemIcon(rewardItem,100,true,layerNum)
                if icon then
                    icon:setAnchorPoint(ccp(0,0.5))
                    icon:setPosition(10,cellHeight/2)
                    icon:setIsSallow(false)
                    cell:addChild(icon,1)
                    
                    local iconWidth=icon:getContentSize().width*icon:getScaleX()
                    local iconHeight=icon:getContentSize().height*icon:getScaleY()
                    local nameLable = GetTTFLabelWrap(rewardItem.name,textSize,CCSize(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    nameLable:setAnchorPoint(ccp(0,0))
                    nameLable:setPosition(ccp(icon:getPositionX()+iconWidth+10,icon:getPositionY()+10))
                    cell:addChild(nameLable,1)

                    local numLable = GetTTFLabel("x "..rewardItem.num,textSize)
                    numLable:setAnchorPoint(ccp(0,1))
                    numLable:setPosition(ccp(icon:getPositionX()+iconWidth+10,icon:getPositionY()-10))
                    cell:addChild(numLable,1)
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then

        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,10))
    rewardMainSP:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    if tonumber(data.remainbcount)>0 then
        local tipLb = GetTTFLabelWrap(getlocal("alliance_bossreward_remain",{data.remainbcount}),textSize,CCSize(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        tipLb:setAnchorPoint(ccp(0.5,1))
        tipLb:setColor(G_ColorRed)
        tipLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,rewardMainSP:getPositionY()-rewardMainSP:getContentSize().height-10))
        self.bgLayer:addChild(tipLb)
    end
    local function confirmHandler()
        self:close()
    end
    local sureBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",confirmHandler,1,getlocal("ok"),textSize,11)
    local sureMenu=CCMenu:createWithItem(sureBtn)
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3)
    self.bgLayer:addChild(sureMenu)

    self:show()
    local function touchDialog()
        if self.isTouch~=nil and self.isTouch==true then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
      
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    sceneGame:addChild(self.dialogLayer,layerNum)
    return self.dialogLayer
end