acCpemRankDialog ={}
function acCpemRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acCpemRankDialog:show(bgLayer,layerNum)
    self.bgLayer=bgLayer
    self.layerNum=layerNum
    local function getRawardCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.cpem then
            acCpemVoApi:updata(sData.data.cpem)
            self:init()
        end
    end
    socketHelper:cpem_damagerank(getRawardCallback)
end

function acCpemRankDialog:init()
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

    self.bkgW=550
    local bkgH=600
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary3_big_bg.png",CCRect(304, 80, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setContentSize(CCSizeMake(self.bkgW, bkgH))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-25)
    self.bgLayer:addChild(backSprie,20)
    self.bkg=backSprie

    local function close()
        self:close()
    end
    local closeBtnItem = GetButtonItem("acAnniversary3_exit1.png","acAnniversary3_exit2.png","acAnniversary3_exit2.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-36)
    closeBtn:setPosition(self.bkgW-35,bkgH-5)
    backSprie:addChild(closeBtn,30)

    local titleLb=GetTTFLabel(getlocal("ac_jewelfactory_tab2"),G_getLS(25,20))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bkgW/2,bkgH-23))
    backSprie:addChild(titleLb)

    local vo=acCpemVoApi:getAcVo()

    local descLb = GetTTFLabelWrap(getlocal("ac_cpem_lab7"),G_getLS(22,18),CCSizeMake(520, 0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(self.bkgW*0.5,bkgH-80))
    backSprie:addChild(descLb)

    local sy=bkgH-120
    self.cellLen=SizeOfTable(vo.list)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,sy),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-30)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,21))
    self.tv:setMaxDisToBottomOrTop(120)
    backSprie:addChild(self.tv)
end

function acCpemRankDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,120)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local bkgH=120
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
    bkg:setContentSize(CCSizeMake(self.bkgW-20,bkgH))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setPosition(ccp(10,0))
    bkg:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(bkg)
    local bkgCenterY=bkgH*0.5

    local vo=acCpemVoApi:getAcVo()
    local cfg=vo.list[idx+1]
    local playerPhotoId=cfg[3]
    local playerName=cfg[2]
    local hitNum=cfg[4]
    local attNum=cfg[5]

    if (idx+1)<=3 then
        local titleBkg2 = CCSprite:createWithSpriteFrameName("top"..(idx+1)..".png")
        titleBkg2:setAnchorPoint(ccp(0, 0.5))
        titleBkg2:setPosition(ccp(0, bkgCenterY))
        bkg:addChild(titleBkg2)
    else
        local rankLb=GetTTFLabel(idx+1,30)
        rankLb:setAnchorPoint(ccp(0.5, 0.5))
        rankLb:setPosition(ccp(30, bkgCenterY))
        bkg:addChild(rankLb)
    end

    local scale=0.6
    local playerSp = playerVoApi:getPlayerPhotoSpById(playerPhotoId)
    playerSp:setAnchorPoint(ccp(0,0.5))
    playerSp:setScale(scale)
    playerSp:setPosition(ccp(80,bkgCenterY))
    bkg:addChild(playerSp)

    local playerNameLb = GetTTFLabel(playerName,G_getLS(25,16))
    playerNameLb:setAnchorPoint(ccp(0,1))
    playerNameLb:setColor(ccc3(101,227,254))
    playerNameLb:setPosition(ccp(playerSp:getPositionX()+playerSp:getContentSize().width*scale+5,bkgH-10))
    bkg:addChild(playerNameLb)

    local hitLb = GetTTFLabelWrap(getlocal("ac_cpem_lab11",{hitNum}),G_getLS(22,18),CCSizeMake(170, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    hitLb:setAnchorPoint(ccp(0,0))
    hitLb:setPosition(ccp(playerNameLb:getPositionX(),10))
    bkg:addChild(hitLb)

    local attLb = GetTTFLabelWrap(getlocal("ac_cpem_lab8",{attNum}),G_getLS(22,18),CCSizeMake(170, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    attLb:setAnchorPoint(ccp(0,0))
    attLb:setPosition(ccp(hitLb:getPositionX()+180,10))
    bkg:addChild(attLb)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acCpemRankDialog:close()
    if self.bkg then
        self.bkg:removeFromParentAndCleanup(true)
        self.bkg=nil
    end
    if self.maskBkg then
        self.maskBkg:removeFromParentAndCleanup(true)
        self.maskBkg=nil
    end
end