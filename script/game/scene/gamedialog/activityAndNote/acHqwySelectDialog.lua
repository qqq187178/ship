acHqwySelectDialog = smallDialog:new()

function acHqwySelectDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.heroIconTb = {}
    return nc
end

function acHqwySelectDialog:init(layerNum)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 600)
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
    local titleLb = GetTTFLabel(getlocal("ac_hqwy_lab7"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local vo=acHqwyVoApi:getAcVo()
    local cfg=vo.acCfg
    self.tvW=self.bgSize.width-10
    self.tvH=(#cfg.specialAward)*160

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.bgSize.height-160),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,90)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)

    local function sureFun()
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("confirm"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,10))
    self.bgLayer:addChild(btn2)

    local nilFunc = function()
      
    end
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(self.bgSize.width,90+(G_SH-self.bgSize.height/2))
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,90))
    touchDialogBg1:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(self.bgSize.width,60+(G_SH-self.bgSize.height/2))
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,self.bgSize.height-60))
    touchDialogBg2:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg2,1);
    
end

function acHqwySelectDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acHqwyVoApi:getAcVo()
    local cfg=vo.acCfg

    local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
    itemBg:setContentSize(CCSizeMake(self.tvW,self.tvH))
    itemBg:setAnchorPoint(ccp(0, 1))
    itemBg:setPosition(10, self.tvH)
    cell:addChild(itemBg)

    local minH=0
    for k,v in pairs(cfg.specialAward) do
        local itemTb=FormatItem(v[1].reward,nil,true)
        local jfNum=v[1].point

        local bgH=155
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(self.tvW-20,bgH))
        itemBg:setAnchorPoint(ccp(0, 1))
        itemBg:setOpacity(0)
        itemBg:setPosition(10, self.tvH-minH)
        cell:addChild(itemBg)
        minH=minH+bgH
        
        local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
        titleBg:setPosition(0, itemBg:getContentSize().height - 5)
        titleBg:setAnchorPoint(ccp(0, 1))
        itemBg:addChild(titleBg)

        local descLb = GetTTFLabelWrap(getlocal("ac_hqwy_lab5",{jfNum}), G_getLS(25,18), CCSizeMake(self.tvW-40, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0, 0.5))
        descLb:setPosition(15, titleBg:getContentSize().height*0.5)
        titleBg:addChild(descLb)

        local itemW1=80
        local len1=#itemTb
        for i=1,len1 do
            local sx=20+90*(i-1)
            local sy=20
            local heroIcon = G_getItemIcon(itemTb[i],itemW1,true,self.layerNum+1,nil,nil,nil,nil,nil,true)
            heroIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            heroIcon:setAnchorPoint(ccp(0,0))
            heroIcon:setPosition(sx,sy)
            itemBg:addChild(heroIcon)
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
