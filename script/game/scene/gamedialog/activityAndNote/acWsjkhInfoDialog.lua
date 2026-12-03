acWsjkhInfoDialog=newSmallDialog:new()

function acWsjkhInfoDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index= self
    self.layerNum=layerNum

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
    return nc
end

function acWsjkhInfoDialog:initContent()
    local vo=acWsjkhVoApi:getAcVo()
    self.infoTb=vo.tab2_info
    local tvH=self.dialogHeight-125
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)

    local mx = 30
    local my = self.dialogHeight-60
    local lb_rank=GetTTFLabel(getlocal("rank"),20)
    lb_rank:setAnchorPoint(ccp(0.5, 1))
    lb_rank:setPosition(ccp(75, my))
    self.bgLayer:addChild(lb_rank)

    local lb_name=GetTTFLabel(getlocal("ac_wsjkh_tab2_lab4"),20)
    lb_name:setAnchorPoint(ccp(0.5, 1))
    lb_name:setPosition(ccp(245, my))
    self.bgLayer:addChild(lb_name)

    local lb_jifen=GetTTFLabel(getlocal("ac_wsjkh_tab2_lab5"),20)
    lb_jifen:setAnchorPoint(ccp(0.5, 1))
    lb_jifen:setPosition(ccp(440, my))
    self.bgLayer:addChild(lb_jifen)

    self:updateUI()
end

 function acWsjkhInfoDialog:eventHandler(handler,fn,idx,cel)
 	local cellH=70
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.infoTb)
  elseif fn=="tableCellSizeForIndex" then
  	local tmpSize=CCSizeMake(self.dialogWidth, cellH)
    return tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local bkgW=self.bgLayer:getContentSize().width
    local smallBkg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(14, 14, 1, 1),function()end)
    smallBkg:setContentSize(CCSizeMake(self.dialogWidth-10,cellH))
    smallBkg:setAnchorPoint(ccp(0.5, 1))
    smallBkg:setPosition(ccp(self.dialogWidth*0.5, cellH))
    cell:addChild(smallBkg)

    if idx%2 == 0 then
        smallBkg:setOpacity(255)
    end

    local fsize=20
    local addX=20
    local info=self.infoTb[idx+1]
    local my=cellH*0.5
    if G_isLongLanguage() then
        fsize=14
        addX=0
    end

    local lb_idx=GetTTFLabel(idx+1,fsize)
    lb_idx:setAnchorPoint(ccp(0.5, 0.5))
    lb_idx:setPosition(ccp(74, my))
    smallBkg:addChild(lb_idx)

    local lb_playerName=GetTTFLabel(info[2],fsize)
    lb_playerName:setAnchorPoint(ccp(0.5, 0.5))
    lb_playerName:setPosition(ccp(245, my))
    smallBkg:addChild(lb_playerName)

    local lb_desc=GetTTFLabel(info[3],fsize)
    lb_desc:setAnchorPoint(ccp(0.5, 0.5))
    lb_desc:setPosition(ccp(440, my))
    smallBkg:addChild(lb_desc)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acWsjkhInfoDialog:updateUI(curPro,maxPro)
    if self.tv then
		self.tv:reloadData()
    end
end

function acWsjkhInfoDialog:dispose()
end

