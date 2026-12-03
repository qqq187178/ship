-- 抵抗叛军 （军团积分宝箱奖励预览弹板）
defenceEnemyBoxRewardPreviewSD=smallDialog:new()

function defenceEnemyBoxRewardPreviewSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self    
    return nc
end

function defenceEnemyBoxRewardPreviewSD:init(bgSrc, size, isuseami, layerNum, reward, btnStr, btnEnabled, tag, sureFun)
    
    self.isUseAmi=isuseami
    self.layerNum=layerNum
    self.reward=reward or {}
    self.rewardIndex=tag
    local hasGet = defenceEnemyVoApi:checkHasDrawnBoxReward(tag) -- 自己领没领过

    self.cellHight = 100
    self.cellWidth = 100

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    -- 标题
    local titleStr = getlocal("rebelReactor_scoreBoxRewardName_"..self.rewardIndex)
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)

    -- 箱子图标
    local boxScale = 1
    local boxPic = "acDE_box_icon.png"
    if hasGet then
        boxPic = "acDE_box_iconOpen.png"
    end
    local boxIcon = G_addSp(dialogBg, ccp(55, self.bgSize.height - 90), boxPic, {childNum = 1, anchorCcp=ccp(0, 1)})
    
    -- 文字
    local strSize2 = G_getLS(20,16)
    local blackBgPosY = 90 -- 奖励背景的底部起始位置

    local descLbY = self.bgSize.height - 70
    local descLbX = boxIcon:getPositionX() + G_getW(boxIcon) * boxScale + 80
    local lbWidth = self.bgSize.width - descLbX - 10
    lbInterval = 25
    -- 个人积分值
    local myScore = defenceEnemyVoApi:getPScore()
    local pScoreLb = G_addWrapLb(dialogBg, ccp(descLbX, descLbY), getlocal("serverwar_my_point")..myScore, strSize2, lbWidth, {anchorCcp=ccp(0, 1), lbType="left", childNum=2})
    descLbY = descLbY - G_getH(pScoreLb) - lbInterval

    -- 个人积分限制
    local needPScore = defenceEnemyVoApi:getAllianceScoreRewardCfg()[self.rewardIndex].score
    local pNeedScoreLb = G_addWrapLb(dialogBg, ccp(descLbX, descLbY), getlocal("rebelReactor_lb52", {needPScore}), strSize2, lbWidth, {anchorCcp=ccp(0, 1), lbType="left", childNum=2})
    descLbY = descLbY - G_getH(pNeedScoreLb) - lbInterval

    -- 领取份数
    local hasGetNum = defenceEnemyVoApi:getHasGetBoxNum(self.rewardIndex) -- 已经领取份数
    local maxNum = defenceEnemyVoApi:getMaxGetNums()
    local leftNum = math.max(0, maxNum - hasGetNum) 
    local leftNumLb = G_addWrapLb(dialogBg, ccp(descLbX, descLbY), getlocal("rebelReactor_lb53", {leftNum, maxNum}), strSize2, lbWidth, {anchorCcp=ccp(0, 1), lbType="left", childNum=2, fColor=G_ColorGreenNew})
    descLbY = descLbY - G_getH(leftNumLb)

    -- 奖励图标下面的黑背景
    local blackBgHeight = self.bgSize.height - 90 - 210
    local blackBg = G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2, blackBgPosY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width - 4, blackBgHeight), {anchorCcp=ccp(0.5, 0), childNum=1})
    blackBg:setOpacity(180)
    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    local listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(G_getW(blackBg) - 10,self.cellHight),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(5,(blackBg:getContentSize().height-self.cellHight)/2)
    listTv:setMaxDisToBottomOrTop(80)
    self.tv = listTv
    blackBg:addChild(self.tv, 1)

    -- 领取按钮
    local function touchItem()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        if sureFun then
            sureFun()
        end
        return self:close()
    end

    local menuItem=GetButtonItem("common_sg_btn.png","common_sg_btnDown.png","common_sg_btnDown.png",touchItem,1000,btnStr,strSize2)
    menuItem:setEnabled(btnEnabled);
    local menu=CCMenu:createWithItem(menuItem);
    menu:setPosition(ccp(self.bgLayer:getContentSize().width/2,50))
    menu:setTouchPriority(-(layerNum-1)*20-7);
    self.bgLayer:addChild(menu,3)

    local function forbidClick()
    end
    local rect2 = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    self.topforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    self.topforbidSp:setPosition(0,blackBg:getPositionY()+blackBg:getContentSize().height)


    self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    self.bottomforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    self.bottomforbidSp:setAnchorPoint(ccp(0,1))
    self.bottomforbidSp:setPosition(0,blackBgPosY)
    dialogBg:addChild(self.topforbidSp)
    dialogBg:addChild(self.bottomforbidSp)
    self.bottomforbidSp:setVisible(false)
    self.topforbidSp:setVisible(false)

    self:show()
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

function defenceEnemyBoxRewardPreviewSD:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.reward)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        -- 检查tableview是否滑动
        local function checkTvScroll()
            -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            --     return true
            -- else
            --     return false
            -- end
            return true
        end

        local itemIndex = idx + 1
        if self.reward[itemIndex] then

            local item = self.reward[itemIndex]
            -- 图标
            local icon = G_getItemIcon(item,self.cellWidth - 20,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(icon, 1)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(self.cellWidth/2, self.cellHight/2 + 12)
            if item.type == "p" then
                G_showPropDetail2(item.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
            end
            
            -- 数量
            local numStr=item.num
            local numLb = GetTTFLabelWrap("x"..numStr,G_getLS(20, 18),CCSizeMake(self.cellWidth - 10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            numLb:setAnchorPoint(ccp(0.5, 0))
            numLb:setPosition(ccp(self.cellWidth/2, 0))
            cell:addChild(numLb, 2)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function defenceEnemyBoxRewardPreviewSD:dispose()
    self.layerNum = nil
    self.tv = nil
    self.layerTb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end