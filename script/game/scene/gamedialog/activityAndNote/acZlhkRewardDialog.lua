acZlhkRewardDialog = smallDialog:new()

function acZlhkRewardDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.rankType = nil -- 1 个人 2 军团  
    nc.rankList = nil--排行奖励配置(只显示，不做修改)
    return nc
end

function acZlhkRewardDialog:init(layerNum,rankType)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    
    self.rankType=rankType
    self.rankList = acZlhkVoApi:getRankListCfg(rankType)

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    self.bgLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgSize = CCSizeMake(580, 500)

    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    
    -- 背景遮罩
    local function closeFun()
        -- self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), closeFun);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    local titleLb = GetTTFLabel(self.rankType == 1 and getlocal("allianceDomain_war_reward_2") or getlocal("allianceDomain_war_reward_1"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgSize.width / 2, self.bgSize.height - 23))
    
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width,self.bgSize.height-135),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)

    local function sureFun()
        if callback then
            callback(self.six)
        end
        self:close()
    end
    local btnItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("confirm"),25)
    btnItem:setAnchorPoint(ccp(0.5,0))
    btnItem:setScale(0.8)
    local btnMenu=CCMenu:createWithItem(btnItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(self.bgSize.width*0.5,10))
    self.bgLayer:addChild(btnMenu)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(self.bgSize.width,(G_VisibleSizeHeight- self.bgSize.height)*0.5+50))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.bgSize.width/2,self.bgSize.height - 50)
    topForbidSp:setVisible(false)
    -- topForbidSp:setOpacity(180)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(self.bgSize.width,(G_VisibleSizeHeight- self.bgSize.height)*0.5+80))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.bgSize.width/2,80)
    bottomForbidSp:setVisible(false)
    -- bottomForbidSp:setOpacity(180)
    self.bgLayer:addChild(bottomForbidSp)
end

function acZlhkRewardDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    if self.rankList then
        return SizeOfTable(self.rankList)
    end
    return 0
  elseif fn=="tableCellSizeForIndex" then
    if self.rankList and self.rankList[idx+1] then
        local reward = FormatItem(self.rankList[idx+1].r,false,true)
        return  CCSizeMake(self.bgSize.width,math.ceil(SizeOfTable(reward)/2) * 100 + 50)
    end
    return  CCSizeMake(self.bgSize.width,0)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    if self.rankList and self.rankList[idx+1] then
        local reward = FormatItem(self.rankList[idx+1].r,false,true)
        local cellH = math.ceil(SizeOfTable(reward)/2) * 100 + 50

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acFqdzz_rank_list_bg.png", CCRect(12, 12, 96, 96), function () end)
        backSprie:setContentSize(CCSizeMake(self.bgSize.width - 20, cellH - 8))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setPosition(ccp(10, cellH*0.5))
        cell:addChild(backSprie)

        if(idx + 1 < 4)then
            local titleBg = CCSprite:createWithSpriteFrameName("acFqdzz_rank_title_bg" .. idx + 1 .. ".png")
            titleBg:setAnchorPoint(ccp(0, 1))
            titleBg:setPosition(ccp(0, backSprie:getContentSize().height))
            backSprie:addChild(titleBg)
        end
        
        local rankArea = acZlhkVoApi:getRankAreaByIndex(self.rankType,idx+1)
        if rankArea then
            local rankLb
            if rankArea[1] == rankArea[2] then
                rankLb = GetTTFLabelWrap(getlocal("rankOne",{rankArea[1]}),G_getLS(20,18),CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            else
                rankLb = GetTTFLabelWrap(getlocal("rankTwo",{rankArea[1],rankArea[2]}),G_getLS(20,18),CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            end
            rankLb:setAnchorPoint(ccp(0,0.5))
            rankLb:setPosition(ccp(20,backSprie:getContentSize().height - 22))
            backSprie:addChild(rankLb)
        end
        
        -- 检查tableview是否滑动
        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        local iconX,iconY = 60,cellH-54 - 40
        local spaceH = G_getLS(35,45)
        local index = 1
        for k,v in pairs(reward) do
            local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum+1,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(iconX,iconY)
            cell:addChild(icon)

            if v.type=="p" then
                G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-3)--宝箱
            end

            local nameLb=GetTTFLabelWrap(v.name,G_getLS(18,16),CCSize(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(iconX + 45,iconY + spaceH))
            cell:addChild(nameLb)

            local numLb=GetTTFLabel("x"..FormatNumber(v.num),G_getLS(18,16))
            numLb:setAnchorPoint(ccp(0,0))
            numLb:setPosition(ccp(nameLb:getPositionX(),iconY - spaceH))
            cell:addChild(numLb)

            if index % 2 == 0 then
                iconX = 60
                iconY = iconY - 100
            else
                iconX = self.bgSize.width * 0.5 + 40
            end
            index = index + 1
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

function acZlhkRewardDialog:dispose()
    self.rankType = nil
    self.rankList = nil
end
