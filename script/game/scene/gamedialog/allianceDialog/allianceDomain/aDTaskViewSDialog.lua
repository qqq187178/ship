--公海领地军团任务查看小面板（展示每个军团成员的完成量）
aDTaskViewSDialog=smallDialog:new()

function aDTaskViewSDialog:new(memberList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=600
    self.dialogWidth=600

    self.tv = nil
    self.memberList = memberList
    return nc
end

function aDTaskViewSDialog:init(layerNum)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("allianceDomain_task_view"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    if self.memberList and SizeOfTable(self.memberList) > 0 then
        self:initTableView()
    end

    local descLb=GetTTFLabelWrap(getlocal("allianceDomain_task_memberPer"),20,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setColor(ccc3(227,139,105))
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(self.dialogWidth/2,20)
    dialogBg:addChild(descLb)
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end


function aDTaskViewSDialog:initTableView()
    local fontSize,fontColor = 20,ccc3(101,227,254)
    local cellW = self.dialogWidth-40
    local posY = self.dialogHeight-46
    local w = cellW / 3
    local function getX(index)
        return 20 + w * index+ w/2
    end

    local function click(hd,fn,idx)
    end
    local tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),click)
    tvBg:setContentSize(CCSizeMake(self.dialogWidth-4, posY - 40))
    tvBg:ignoreAnchorPointForPosition(false)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.dialogWidth/2, 40))
    self.bgLayer:addChild(tvBg)

    posY = posY - 20

    local rankLabel=GetTTFLabel(getlocal("rank"),fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(getX(0),posY)
    self.bgLayer:addChild(rankLabel)
    rankLabel:setColor(fontColor)
      
    local nameLabel=GetTTFLabel(getlocal("alliance_scene_button_member"),fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(getX(1),posY)
    self.bgLayer:addChild(nameLabel)
    nameLabel:setColor(fontColor)
    
    local doPerLabel=GetTTFLabel(getlocal("allianceDomain_task_doPercent"),fontSize)
    doPerLabel:setAnchorPoint(ccp(0.5,0.5))
    doPerLabel:setPosition(getX(2),posY)
    self.bgLayer:addChild(doPerLabel)
    doPerLabel:setColor(fontColor)

    posY = posY - 20

    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
    lineSp:setScaleX(self.dialogWidth/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.dialogWidth/2,posY))
    self.bgLayer:addChild(lineSp)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellW,posY - 40),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,40))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function aDTaskViewSDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.memberList)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.dialogWidth-40,80)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellW = self.dialogWidth-40
    local cellH = 80

    -- if idx == 0 then
    --   local lineSp1=CCSprite:createWithSpriteFrameName("aD_line.png")
    --   lineSp1:setScaleX(self.dialogWidth/lineSp1:getContentSize().width)
    --   lineSp1:setPosition(ccp(self.dialogWidth/2,cellH))
    --   cell:addChild(lineSp1)
    -- end

    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
    lineSp:setScaleX(self.dialogWidth/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.dialogWidth/2,0))
    cell:addChild(lineSp)

    local fontSize,fontColor = 20,ccc3(211,211,211)
    local rank = idx + 1
    local member = self.memberList[rank]
    local w = cellW / 3
    local function getX(index)
        return w * index+ w/2
    end
    local rankLabel=GetTTFLabel(rank,fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(getX(0),cellH/2)
    cell:addChild(rankLabel)
    rankLabel:setColor(fontColor)
      
    local nameLabel=GetTTFLabel(member[2],fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(getX(1),cellH/2)
    cell:addChild(nameLabel)
    nameLabel:setColor(fontColor)
    
    local doPerLabel=GetTTFLabel(member[3].."%",fontSize)
    doPerLabel:setAnchorPoint(ccp(0.5,0.5))
    doPerLabel:setPosition(getX(2),cellH/2)
    cell:addChild(doPerLabel)
    doPerLabel:setColor(fontColor)

    return cell
  elseif fn=="ccTouchBegan" then
    return true
  elseif fn=="ccTouchMoved" then
  elseif fn=="ccTouchEnded"  then
  end
end

function aDTaskViewSDialog:dispose()
    self.dialogHeight=nil
    self.dialogWidth=nil

    self.tv = nil
    self.memberList = nil
    self = nil
end