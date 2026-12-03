-- 海怪危机每日奖励宝箱奖励预览弹板
acHgwjBoxRewardPreviewDialog=smallDialog:new()

function acHgwjBoxRewardPreviewDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self    
    return nc
end

function acHgwjBoxRewardPreviewDialog:init(bgSrc, size, isuseami, layerNum, reward, btnStr, tag, sureFun)
    
    self.isUseAmi=isuseami
    self.layerNum=layerNum
    self.reward=reward or {}
    self.rewardIndex=tag

    self.cellHight = 140
    self.cellWidth = 135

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
    local titleStr = getlocal("ac_hgwj_lb5")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)
    
    local vo = acHgwjVoApi:getAcVo()
    local strSize2 = G_getLS(20,16)
    -- 描述
    local scoreRewardListTb = acHgwjVoApi:getScoreRewardList()
    local desc = GetTTFLabelWrap(getlocal("ac_hgwj_lb6",{scoreRewardListTb[self.rewardIndex].score}),strSize2+2,CCSizeMake(dialogBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    desc:setAnchorPoint(ccp(0,1))
    desc:setPosition(20,dialogBg:getContentSize().height-56)
    desc:setColor(ccc3(227,139,105))
    dialogBg:addChild(desc,2)

    local blackBgPosY = 100

    -- 底下的黑背景
    local blackBgHeight = desc:getPositionY()-10-desc:getContentSize().height-blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)

    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(blackBg:getContentSize().width-6,blackBg:getContentSize().height-5),nil)
    self.tv1:setPosition(ccp(3,5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(layerNum-1)*20-5)
    blackBg:addChild(self.tv1,1)

    -- 确定
    local function close()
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

    local function touchItem(tag,object)
        if tag == 1000 then
            close()
        end
    end
    local menuItem=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",touchItem,1000,btnStr,strSize2)
    menuItem:setEnabled(true);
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

function acHgwjBoxRewardPreviewDialog:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.reward)/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.cellWidth,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        -- 检查tableview是否滑动
        local function checkTvScroll()
            -- if self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
            --     return true
            -- else
            --     return false
            -- end
            return true
        end  

        for i=1, 4 do -- 1行放四个
            local itemIndex = idx*4+i
            local item = self.reward[itemIndex]
            local iconW = 100
            local fontSize=22
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
                fontSize=15
            end    
            if self.reward[itemIndex] then
                local item = self.reward[itemIndex]
                -- 图标
                local icon = G_getItemIcon(item,iconW,true,self.layerNum+1,checkTvScroll,self.tv1)
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(icon)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition((i - 1) * self.cellWidth + 17, self.cellHight/2)
				if item.type == "p" then
                    G_showPropDetail2(item.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                end
                
                -- 数量
                local numStr=item.num
                local numLb = GetTTFLabelWrap("x"..numStr,fontSize,CCSizeMake(icon:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                numLb:setAnchorPoint(ccp(0.5, 1))
                numLb:setPosition(ccp(icon:getContentSize().width/2, 0))
                icon:addChild(numLb,1)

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

function acHgwjBoxRewardPreviewDialog:dispose()
    self.copyRewardList=nil
end


