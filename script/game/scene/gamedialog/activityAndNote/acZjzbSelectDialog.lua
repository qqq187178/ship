acZjzbSelectDialog = smallDialog:new()

function acZjzbSelectDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.heroIconTb = {}
    return nc
end

function acZjzbSelectDialog:init(layerNum,callback,cfg)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    self.cfg=cfg
    self.six=1

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 500)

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
    local titleLb = GetTTFLabel(getlocal("ac_concharge_lab2"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    self.tvH=self.bgSize.height-50-100
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(visibleSizeWidth,self.bgSize.height-80),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,10)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)


    local function sureFun()
        if callback then
            callback(self.six)
        end
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("confirm"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    btnItem2:setScale(0.8)
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,5))
    self.bgLayer:addChild(btn2)
end

function acZjzbSelectDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bgLayer:getContentSize().width,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acZjzbVoApi:getAcVo()
    local cfg=self.cfg
    local rdTb=FormatItem(cfg,true,true)

    local posTb={
                    ccp(120,self.tvH-60), ccp(290,self.tvH-60), ccp(460,self.tvH-60), 
                    ccp(120,self.tvH-200), ccp(290,self.tvH-200), ccp(460,self.tvH-200), 
                }
    local function selectHandler(tag)
        self.six=tag
        self:updateUI()
    end
    for k,v in pairs(rdTb) do
        local item=v
        icon,iconScale=G_getItemIcon(item,100,true,self.layerNum+1,selectHandler,nil,nil,nil,k,true)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(posTb[k])
        cell:addChild(icon)

        if self.six==k then
            local selSp=CCSprite:createWithSpriteFrameName("ac_yhhz_kuang.png")
            selSp:setAnchorPoint(ccp(0.5,0.5))
            selSp:setScale(1.5)
            selSp:setPosition(posTb[k])
            cell:addChild(selSp,2)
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

function acZjzbSelectDialog:updateUI()
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end
