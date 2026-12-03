acSmpmLogDialog = smallDialog:new()

function acSmpmLogDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acSmpmLogDialog:init(layerNum,callback,logTb)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    self.logTb=logTb

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 450)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_Gqlh_log"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40

    local vo=acSmpmVoApi:getAcVo()

    self.tvLen=#logTb
    self.tvH=G_getLS(80,12)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(visibleSizeWidth,280), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(0, 120))
    self.tv:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(self.tv)

    local function sureFun()
        if self.callback then
            self.callback(self.curBuyNum)
        end
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("confirm"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,35))
    self.bgLayer:addChild(btn2)
    
end

function acSmpmLogDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local vo=acSmpmVoApi:getAcVo()
        local info=self.logTb[idx+1]
        local cfg=vo.acCfg.auctionList[info[2]]
        local itemName=FormatItem(cfg.r)[1].name

        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(self.bgSize.width-20, self.tvH-5))
        itemBg:setPosition(10, self.tvH)
        itemBg:setAnchorPoint(ccp(0, 1))
        cell:addChild(itemBg)

        local fSize=G_getLS(22,18)
        local itemName=FormatItem(cfg.r)[1].name
        local timeStr=G_getDataTimeStr(info[1])
        local rankLb = GetTTFLabelWrap(getlocal("ac_smpm_lb28",{itemName,info[3],timeStr}) or idx,fSize,CCSizeMake(itemBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        rankLb:setPosition(10, self.tvH*0.5)
        rankLb:setAnchorPoint(ccp(0, 0.5))
        itemBg:addChild(rankLb)

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end
