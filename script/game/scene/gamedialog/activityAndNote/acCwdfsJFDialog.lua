acCwdfsJFDialog = smallDialog:new()

function acCwdfsJFDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acCwdfsJFDialog:init(layerNum,callback,logTb)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    self.logTb=logTb

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(530, 600)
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
    local titleLb = GetTTFLabel(getlocal("ac_cwdfs_lab5"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setColor(G_ColorWhite)
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    self.tvW=self.bgSize.width-10
    self.tvH=80
    self.tvLen=#logTb
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.bgSize.height-200),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(5,90)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)

    local lb1=GetTTFLabel(getlocal("ac_cwdfs_lab6"),G_getLS(22,16))
    lb1:setAnchorPoint(ccp(0.5,0.5))
    lb1:setPosition(150,self.bgSize.height-80)
    self.bgLayer:addChild(lb1)

    local lb2=GetTTFLabel(getlocal("ac_cwdfs_lab7"),G_getLS(22,16))
    lb2:setAnchorPoint(ccp(1,0.5))
    lb2:setPosition(500,lb1:getPositionY())
    self.bgLayer:addChild(lb2)

    local function sureFun()
        if self.callback then
            self.callback(self.k1,self.k2)
        end
        self:close()
    end
    local btnItem2=GetButtonItem6("newUI_btn5.png",sureFun,getlocal("confirm"),G_getLS(20,16),2)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,20))
    self.bgLayer:addChild(btn2)
    
end

function acCwdfsJFDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local itemBg = G_addSp(cell, ccp(self.tvW/2, self.tvH/2), "acCwdfs_scoreCell.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local vo=acCwdfsVoApi:getAcVo()
    local cfg=self.logTb[idx+1]
    local info=vo.task[idx+1]
    local maxNum=cfg.reward.cwdfs.cwdfs_a1
    local addStr=getlocal("ac_cwdfs_lab8",{maxNum})
    local taskName=G_getTaskName(cfg.type, {FormatNumber(info[1]%cfg.num),FormatNumber(cfg.num)}, addStr)

    local lb2=GetTTFLabel(getlocal("ac_allianceshare_lab11",{info[2],cfg.pointLimit}),G_getLS(20,16))
    lb2:setAnchorPoint(ccp(1,0.5))
    lb2:setPosition(itemBg:getContentSize().width-15,itemBg:getContentSize().height*0.5)
    itemBg:addChild(lb2)

    local lb1=GetTTFLabelWrap(taskName,G_getLS(20,16),CCSizeMake(lb2:getPositionX()-lb2:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lb1:setAnchorPoint(ccp(0,0.5))
    lb1:setPosition(15,itemBg:getContentSize().height*0.5)
    itemBg:addChild(lb1)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acCwdfsJFDialog:dispose()
end