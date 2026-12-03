publicFreeGiftDialog=commonDialog:new()

function publicFreeGiftDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.note = nil
    return nc
end

--点击tab页签 idx:索引
function publicFreeGiftDialog:initTableView()
  local titleLb=GetTTFLabel(getlocal("bindText"),24)
  titleLb:setAnchorPoint(ccp(0,1))
  titleLb:setPosition(ccp(30,self.bgLayer:getContentSize().height - 110))
  self.bgLayer:addChild(titleLb)


  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, self.bgLayer:getContentSize().height - 90))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 10))

 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20, self.bgLayer:getContentSize().height - 160),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,20))
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function publicFreeGiftDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 2
  elseif fn=="tableCellSizeForIndex" then
     local tmpSize=CCSizeMake(G_VisibleSizeWidth - 40,100)--self.desH
     return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local msg = "福利1"
    local contentLabel=GetTTFLabelWrap(msg,24,CCSizeMake(G_VisibleSizeWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    contentLabel:setAnchorPoint(ccp(0,1))
    contentLabel:setPosition(ccp(10,100))
    cell:addChild(contentLabel)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function publicFreeGiftDialog:dispose()
  self.note = nil
  self=nil
end





