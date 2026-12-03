acUnitepowerRankDialog ={}
function acUnitepowerRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

     G_ap("public/seaDrillWar/seaDrillWar")
     G_ap("public/acBbw/acBbwImages2021")
    return nc;
end

function acUnitepowerRankDialog:show(bgLayer,layerNum)
    self.bgLayer=bgLayer
    self.layerNum=layerNum
    local function getRawardCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.unitepower then
            acUnitepowerVoApi:updata(sData.data.unitepower)
            self:init()
        end
    end
    socketHelper:unitepower_rbrank(getRawardCallback)
end

function acUnitepowerRankDialog:init()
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

    self.bkgW=620
    local bkgH=600
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function () end)
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setContentSize(CCSizeMake(self.bkgW, bkgH))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-25)
    self.bgLayer:addChild(backSprie,20)
    self.bkg=backSprie

    local function close()
        self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-36)
    closeBtn:setPosition(self.bkgW - 40,bkgH - 40)
    backSprie:addChild(closeBtn,30)

    local titleLb=GetTTFLabel(getlocal("ac_jewelfactory_tab2"),G_getLS(25,20))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bkgW/2,bkgH-23))
    backSprie:addChild(titleLb)

    local vo=acUnitepowerVoApi:getAcVo()

    local descLb = GetTTFLabelWrap(getlocal("ac_unitepower_tab2_lb7"),G_getLS(22,18),CCSizeMake(520, 0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(self.bkgW*0.5,bkgH-80))
    backSprie:addChild(descLb)

    local sy=bkgH-120
    self.cellLen=SizeOfTable(vo.rank)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,sy),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-30)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,21))
    self.tv:setMaxDisToBottomOrTop(120)
    backSprie:addChild(self.tv)
end

function acUnitepowerRankDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.bkgW,110)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellIdx = idx+1
    local vo=acUnitepowerVoApi:getAcVo()
    local cfg=vo.rank[idx+1]
    local playerPhotoId=cfg[2]
    local playerName=cfg[3]
    local num1=cfg[5]
    local num2=cfg[6]
    local num3=cfg[7]
    local num_total=cfg[8]
    local bid=cfg[9]
    local aid=cfg[10]

    local bkgH=110
    local bkg = G_addSp(cell, ccp(self.bkgW*0.5, bkgH), "ac_bbw_rank_bkg4.png", {anchorCcp=ccp(0.5, 1), childNum=1, scale=0.95})

    if cellIdx < 4 then
        G_addSp(bkg,ccp(0,bkgH/2),"seaDrillWar_rank"..cellIdx..".png",{anchorCcp=ccp(0,0.5), childNum=1})
    else
        G_addLb(bkg, ccp(60-17, bkgH/2), cellIdx, 30, {anchorCcp=ccp(0.5,0.5), childNum=1, isBold=true})
    end

    local params = {}
    params.headWidth = 60
    params.posX = 120
    params.posY = bkgH/2
    params.parent = bkg
    params.pic = playerPhotoId
    params.border = bid
    params.add = aid
    G_addPhotoCommon(params,true)

    local playerNameLb = G_addWrapLb(bkg, ccp(160, G_getH(bkg)/2), playerName, G_getLS(20,16), 120, {anchorCcp=ccp(0,0.5), fColor=G_ColorBlue})

    local sc=0.5
    local tsy=bkgH*0.45
    local tSp1 = LuaCCSprite:createWithSpriteFrameName("acup_redSp2.png",function()end)
    tSp1:setAnchorPoint(ccp(0,0.5))
    tSp1:setPosition(ccp(playerNameLb:getPositionX()+130,tsy))
    bkg:addChild(tSp1)
    tSp1:setScale(sc)

    local tlb1 = GetTTFLabel(num1,25)
    tlb1:setAnchorPoint(ccp(0.5,0.5))
    tlb1:setPosition(ccp(tSp1:getContentSize().width*0.5,tSp1:getContentSize().height*0.4))
    tSp1:addChild(tlb1)
    tlb1:setScale(1/sc)

    local tSp2 = LuaCCSprite:createWithSpriteFrameName("acup_redSp3.png",function()end)
    tSp2:setAnchorPoint(ccp(0,0.5))
    tSp2:setPosition(ccp(tSp1:getPositionX()+75,tsy))
    bkg:addChild(tSp2)
    tSp2:setScale(sc)

    local tlb2 = GetTTFLabel(num2,25)
    tlb2:setAnchorPoint(ccp(0.5,0.5))
    tlb2:setPosition(ccp(tSp2:getContentSize().width*0.5,tSp2:getContentSize().height*0.4))
    tSp2:addChild(tlb2)
    tlb2:setScale(1/sc)

    local tSp3 = LuaCCSprite:createWithSpriteFrameName("acup_redSp1.png",function()end)
    tSp3:setAnchorPoint(ccp(0,0.5))
    tSp3:setPosition(ccp(tSp2:getPositionX()+75,tsy))
    bkg:addChild(tSp3)
    tSp3:setScale(sc)

    local tlb3 = GetTTFLabel(num3,25)
    tlb3:setAnchorPoint(ccp(0.5,0.5))
    tlb3:setPosition(ccp(tSp3:getContentSize().width*0.5,tSp3:getContentSize().height*0.4))
    tSp3:addChild(tlb3)
    tlb3:setScale(1/sc)

    local tlb_t1 = GetTTFLabel(getlocal("ac_unitepower_tab2_lb6"),G_getLS(20,18))
    tlb_t1:setAnchorPoint(ccp(0.5,0.5))
    tlb_t1:setPosition(ccp(tSp3:getPositionX()+110,bkgH*0.6))
    bkg:addChild(tlb_t1)

    local tlb_t2 = GetTTFLabel(num_total,22)
    tlb_t2:setAnchorPoint(ccp(0.5,0.5))
    tlb_t2:setPosition(ccp(tlb_t1:getPositionX(),bkgH*0.35))
    bkg:addChild(tlb_t2)
    tlb_t2:setColor(ccc3(243,209,92))
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acUnitepowerRankDialog:close()
    G_rp("public/seaDrillWar/seaDrillWar")
    G_rp("public/acBbw/acBbwImages2021")
    if self.bkg then
        self.bkg:removeFromParentAndCleanup(true)
        self.bkg=nil
    end
    if self.maskBkg then
        self.maskBkg:removeFromParentAndCleanup(true)
        self.maskBkg=nil
    end
end