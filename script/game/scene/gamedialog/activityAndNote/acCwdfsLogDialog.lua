acCwdfsLogDialog = smallDialog:new()

function acCwdfsLogDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acCwdfsLogDialog:init(layerNum,callback,logTb)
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
    local titleLb = GetTTFLabel(getlocal("ac_Gqlh_log"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setColor(G_ColorWhite)
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    self.tvW=self.bgSize.width-10
    self.tvH=80--G_getLS(80,120)
    self.tvLen=#logTb
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.bgSize.height-150),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,90)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)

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

function acCwdfsLogDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acCwdfsVoApi:getAcVo()
    local cfg=self.logTb[idx+1]

    local itemBg = G_addSp(cell, ccp(self.tvW/2, self.tvH/2), "acCwdfs_scoreCell.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local ctime=G_getDataTimeStr(cfg[1])--时间
    local cnum=cfg[2]-- 本次充能数量
    local ccount=cfg[3]-- 充能次数
    local cid=cfg[4]-- 充能id
    local cdouble=cfg[5]-- 翻倍次数
    local ctotal=cfg[6]-- 此id累计充能数量
    local info=vo.acCfg.powerList[cid]
    local proNum=math.floor((cnum/info.maxPower)*1000)/10
    local cname=FormatItem(info.reward)[1].name
    local cstr=""

    if ctotal<info.maxPower then
        cstr=getlocal("ac_cwdfs_lab3",{ccount, cname, proNum, ctime, cdouble})
    else
        cstr=getlocal("ac_cwdfs_lab4",{ccount, cname, ctime})
    end
    local lb2=GetTTFLabelWrap(cstr,G_getLS(19,15),CCSizeMake(508-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lb2:setAnchorPoint(ccp(0,0.5))
    lb2:setPosition(15,self.tvH*0.5)
    cell:addChild(lb2,2)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acCwdfsLogDialog:dispose()
end