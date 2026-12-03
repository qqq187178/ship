acHglxRankDialog ={}
function acHglxRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acHglxRankDialog:show(bgLayer,layerNum)
    self.bgLayer=bgLayer
    self.layerNum=layerNum
    local function getRawardCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hglx then
            acHglxVoApi:updateData(sData.data.hglx)
            self.rank=sData.data.hglx.rank
            self:init()
        end
    end
    socketHelper:hglx_rank(1, getRawardCallback)
end

function acHglxRankDialog:init()
    local vo=acHglxVoApi:getAcVo()
    local uiVersion = acHglxVoApi:getUiVersion()
    local function touchFun()
        self:close()
    end
    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchFun)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg,20)
    maskBkg:setTouchPriority(-(self.layerNum-1)*20-23)
    maskBkg:setIsSallow(true)
    self.maskBkg=maskBkg

    self.bkgW=600
    local bkgH=760
    local backSprie
    if uiVersion == 2 then
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newYear_panel.png",CCRect(304, 80,2,1),function () end)
    elseif uiVersion == 3 then
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    else
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary3_big_bg.png",CCRect(304, 80,2,1),function () end)
    end
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setContentSize(CCSizeMake(self.bkgW, bkgH))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-25)
    self.bgLayer:addChild(backSprie,20)
    self.bkg=backSprie

    local function cfun()
        self:close()
    end
    local cBtnItem
    local cBtnX,cBtnY
    if uiVersion == 2 then
        cBtnItem = GetButtonItem6("newYear_close.png",cfun)
        cBtnX,cBtnY = self.bkgW-15,bkgH-9
    elseif uiVersion == 3 then
        cBtnItem = GetButtonItem6("newUI_closeBtn.png",cfun)
        cBtnX,cBtnY = self.bkgW-15,bkgH-9

    else
        cBtnItem=GetButtonItem("acAnniversary3_exit1.png","acAnniversary3_exit2.png","acAnniversary3_exit2.png",cfun)
        cBtnX,cBtnY = self.bkgW-35,bkgH-5
    end
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(cBtnX,cBtnY)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-26)
    backSprie:addChild(cBtn,2)

    local tlb = GetTTFLabel(getlocal("ac_hglx_lb5"),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,bkgH-8))
    self.bkg:addChild(tlb)
    if uiVersion == 2 then
        tlb:setColor(G_orangeBtnColor)
    end

    local sy=bkgH-90
    self.cellLen=SizeOfTable(self.rank)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,sy),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-30)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,21))
    -- self.tv:setMaxDisToBottomOrTop(120)
    backSprie:addChild(self.tv)
end

function acHglxRankDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,125)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local uiVersion = acHglxVoApi:getUiVersion()

    local bkgH=120
    local bkg
    if uiVersion == 2 then
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("newYear_bar4.png", CCRect(31, 29, 1, 1),function () end)
    elseif uiVersion == 3 then
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_jtb2.png", CCRect(0, 0, 0, 0),function () end)
    else
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(20, 20, 10, 10),function () end)
    end
    bkg:setContentSize(CCSizeMake(self.bkgW-20,bkgH))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setPosition(ccp(10,5))
    bkg:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(bkg)

    local vo=acHglxVoApi:getAcVo()
    local cfg=self.rank[idx+1]

    if (idx+1)<=3 then
        local titleBkg2 = CCSprite:createWithSpriteFrameName("top"..(idx+1)..".png")
        titleBkg2:setAnchorPoint(ccp(0.5, 0.5))
        titleBkg2:setPosition(50, bkgH*0.5)
        bkg:addChild(titleBkg2)
    else
        local rankLb=GetTTFLabel(idx+1,30)
        rankLb:setAnchorPoint(ccp(0.5, 0.5))
        rankLb:setPosition(50, bkgH*0.5)
        bkg:addChild(rankLb)
    end

    local playerSp = playerVoApi:getPlayerPhotoSpGroup(cfg[5],{cfg[6],cfg[7]},"Icon_BG.png")
    playerSp:setAnchorPoint(ccp(0,0.5))
    -- playerSp:setScale(0.8)
    playerSp:setPosition(100, bkgH*0.5)
    bkg:addChild(playerSp)

    local playerNameLb = GetTTFLabel(cfg[1],G_getLS(25,20))
    playerNameLb:setAnchorPoint(ccp(0,1))
    playerNameLb:setPosition(200, bkgH-25)
    bkg:addChild(playerNameLb)
    if uiVersion == 2 then
        playerNameLb:setColor(G_PropertyColor23)
    else
        playerNameLb:setColor(G_ColorYellowPro)
    end

    local xxStr=getlocal("ac_hglx_lb10",{cfg[2]})..'  '..getlocal("ac_hglx_lb21",{cfg[3]})
    local xxlb = GetTTFLabel(xxStr,G_getLS(22,16))
    xxlb:setAnchorPoint(ccp(0,0))
    xxlb:setPosition(200, 25)
    bkg:addChild(xxlb)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acHglxRankDialog:close()
    if self.bkg then
        self.bkg:removeFromParentAndCleanup(true)
        self.bkg=nil
    end
    if self.maskBkg then
        self.maskBkg:removeFromParentAndCleanup(true)
        self.maskBkg=nil
    end
end