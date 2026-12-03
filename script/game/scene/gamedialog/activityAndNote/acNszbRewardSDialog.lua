--女神装备奖励小面板
acNszbRewardSDialog=smallDialog:new()

function acNszbRewardSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.showReward = nil
    self.cellHTb = {}
    self.singleNum = 4
    self.lineH = 210
    return nc
end

--showReward 需要显示的奖励
function acNszbRewardSDialog:init(titleStr,desStr,showReward,costNum,btnStr,btnCallBack,btnEnabled,layerNum)
    self.showReward =  showReward
    self.layerNum=layerNum

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=540,400
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local nameLb=GetTTFLabelWrap(titleStr,G_t2,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    nameLb:setPosition(bgWidth * 0.5,bgHeight-23)
    self.bgLayer:addChild(nameLb)
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(bgWidth-closeBtnItem:getContentSize().width,bgHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tvHeight = bgHeight - 56

    local descLb=GetTTFLabelWrap(desStr,20,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(bgWidth * 0.5,tvHeight)
    self.bgLayer:addChild(descLb)
    descLb:setColor(G_orangeBtnColor)

    tvHeight = tvHeight - descLb:getContentSize().height - 10

    local costIcon = CCSprite:createWithSpriteFrameName("acNszb_pointIcon.png")
    local costNumLb = GetTTFLabel(tostring(costNum),G_getLS(20,18))
    costIcon:setScale(60/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
    costIcon:setAnchorPoint(ccp(0,0.5))
    costIcon:setPosition(ccp(bgWidth*0.5 - (60 + costNumLb:getContentSize().width) *0.5,90))
    self.bgLayer:addChild(costIcon)

    costNumLb:setAnchorPoint(ccp(0,0.5))
    costNumLb:setPosition(ccp(costIcon:getPositionX()+60,costIcon:getPositionY()))
    self.bgLayer:addChild(costNumLb)

    if acNszbVoApi:getPointNum() < costNum then
        costNumLb:setColor(G_ColorRed)
    end 
 

    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(bgWidth-4,tvHeight-120))
    tvBg:setPosition(ccp(bgWidth * 0.5,120))
    self.bgLayer:addChild(tvBg)
    
    local function tvCallBack(...)
        return self:tvEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,tvHeight-120),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,120))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    --移动按钮
    local function doHandler()
        PlayEffect(audioCfg.mouseClick)
        if btnCallBack then
            btnCallBack()
            self:close()
        end
    end
    local doItem=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",doHandler,nil,btnStr,G_getLS(20,18))
    local doMenu=CCMenu:createWithItem(doItem)
    doMenu:setPosition(ccp(bgWidth*0.5,35))
    doMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(doMenu)
    doItem:setEnabled(btnEnabled)

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acNszbRewardSDialog:tvEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local cellH = 0
        if self.showReward and SizeOfTable(self.showReward) > 0 then
            local lines = math.ceil(SizeOfTable(self.showReward)/self.singleNum)
            cellH = self.lineH*lines
        end
        return  CCSizeMake(self.bgLayer:getContentSize().width,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.showReward and SizeOfTable(self.showReward) > 0 then
            local len = SizeOfTable(self.showReward)
            local lines = math.ceil(len/self.singleNum)
            local cellH = self.lineH * lines

            local startX,startY = (self.bgLayer:getContentSize().width - 120 * math.min(self.singleNum,len))/2 + 60,cellH - self.lineH/2
            local iconX,iconY = startX,startY
            for i=1,len do
                local rewardIcon = G_getItemIcon(self.showReward[i],80,true,self.layerNum,nil,nil,nil,nil,nil,nil,100)
                rewardIcon:setPosition(ccp(iconX,iconY))
                cell:addChild(rewardIcon)
                rewardIcon:setTouchPriority(-(self.layerNum-1)*20-2)

                if self.showReward[i].num then
                    local numLb = GetTTFLabel("x"..FormatNumber(self.showReward[i].num),20)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setPosition(iconX+40,iconY-45)
                    cell:addChild(numLb)
                end

                if i % self.singleNum == 0 then
                    iconX = startX
                    iconY = iconY - self.lineH
                else
                    iconX = iconX + 120
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acNszbRewardSDialog:dispose()
    self.showReward = nil
    self.cellHTb = nil
    self.tv=nil
    self.singleNum = nil
    self.lineH = nil
end


