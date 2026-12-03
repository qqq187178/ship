acUnitepowerRedBagDialog=smallDialog:new()

function acUnitepowerRedBagDialog:new(layerNum)
	local nc={}
	setmetatable(nc,self)
	self.__index= self
	self.layerNum=layerNum

    if G_isPressedPkg()==false then
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
	return nc
end

function acUnitepowerRedBagDialog:init(chatId,playerId,curPro,maxPro,playerName,goldNum,infoTb,isDraw,pic,aid,bid)
  	self.bgLayer=CCLayer:create()
  	self.isTouch=true
      self.isUseAmi=true
      self.infoTb=infoTb
      self.goldNum=goldNum
      self.dialogLayer=CCLayer:create()

      local function tfun()
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              -- return true
          else
              do return end
          end
          self:close()
      end
  	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tfun);
  	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
  	local rect=CCSizeMake(640,G_VisibleSizeHeight)
  	touchDialogBg:setContentSize(rect)
  	touchDialogBg:setOpacity(180)
  	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
  	self.dialogLayer:addChild(touchDialogBg);

  	local dialogBg = LuaCCSprite:createWithSpriteFrameName("ac_unitepowe_bkg.png",function()end)
  	dialogBg:setPosition(getCenterPoint(self.dialogLayer))
  	self.bgLayer=dialogBg
      self.bgSize=CCSizeMake(dialogBg:getContentSize().width,dialogBg:getContentSize().height)
  	self.bgLayer:setContentSize(self.bgSize)
  	self.dialogLayer:addChild(self.bgLayer,1)
  	-- self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
  	self.dialogLayer:setBSwallowsTouches(true)
      dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)

  	local bkgW=dialogBg:getContentSize().width
  	local bkgH=dialogBg:getContentSize().height

    local isDrap = false
    for k,v in pairs(self.infoTb) do
      if v[1] == playerVoApi:getUid() then
        isDrap = true
      end
    end

    if isDrap then
        G_addLb(dialogBg, ccp(bkgW*0.5, bkgH-50), getlocal("acUnitepower_rob_success"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    end

    local picX = 60
    local picY = bkgH-90
    local params = {}
    params.posX = picX
    params.headWidth = 80
    params.posY = picY
    params.parent = dialogBg
    params.pic = pic or 201
    params.border = aid or ""
    params.add = bid or ""
    G_addPhotoCommon(params)

    G_addLb(dialogBg, ccp(picX+90, picY-20), playerName, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorBlue})
    G_addLb(dialogBg, ccp(picX+90, picY-55), getlocal("acUnitepower_rob_last", {maxPro-curPro}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

    local sy = picY - 95
    G_addScale9Sp(dialogBg, ccp(bkgW*0.5, sy), "ac_unitepowe_titleBkg.png", CCRect(11, 11, 1, 1), CCSizeMake(bkgW-30, 35), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addScale9Sp(dialogBg, ccp(bkgW*0.5, sy), "ac_unitepowe_listBkg.png", CCRect(11, 11, 1, 1), CCSizeMake(bkgW-30, sy-36), {anchorCcp=ccp(0.5,1), childNum=1})

    local tvH=sy-40-36
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bkgW-10,tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)
	
  	return self.dialogLayer
end

 function acUnitepowerRedBagDialog:eventHandler(handler,fn,idx,cel)
 	local cellH=60
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.infoTb)
  elseif fn=="tableCellSizeForIndex" then
  	local bkgW=self.bgLayer:getContentSize().width
  	local tmpSize=CCSizeMake(bkgW-60, cellH)
    return tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local bkgW=self.bgLayer:getContentSize().width
    local smallBkg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(1,1,1,1),function()end)
    smallBkg:setContentSize(CCSizeMake(bkgW-60,cellH-5))
    smallBkg:setAnchorPoint(ccp(0.5,0))
    smallBkg:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,5))
    smallBkg:setOpacity(0)
    cell:addChild(smallBkg)

    G_addSp(smallBkg, ccp(G_getW(smallBkg)*0.5, 0), "ac_unitepowe_line.png", {anchorCcp=ccp(0.5,0)})

    local fsize=20
    local addX=20
    local info=self.infoTb[idx+1]
    local my=cellH*0.5
    if G_isLongLanguage() then
        fsize=14
        addX=0
    end

    local lb_playerName=GetTTFLabel(info[2],fsize)
    lb_playerName:setAnchorPoint(ccp(0.5, 0.5))
    lb_playerName:setPosition(ccp(80, my))
    smallBkg:addChild(lb_playerName)

    G_addLb(smallBkg, ccp(G_getW(smallBkg)-80, G_getH(smallBkg)*0.5), getlocal("ac_allianceshare_lab8")..info[3], G_getLS(20,18), {anchorCcp=ccp(1,0.5)})
    G_addSp(smallBkg, ccp(G_getW(smallBkg)-20, G_getH(smallBkg)*0.5), "acup_quan.png", {anchorCcp=ccp(1,0.5), scale=0.5})

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end


function acUnitepowerRedBagDialog:dispose()
end

