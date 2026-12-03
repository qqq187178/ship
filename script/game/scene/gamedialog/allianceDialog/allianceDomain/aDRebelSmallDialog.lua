--公海领地军团内成员捕获海盗排名面板
aDRebelSmallDialog=smallDialog:new()

function aDRebelSmallDialog:new(memberList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=600
    self.dialogWidth=600

    self.tv = nil
    self.memberList = memberList
    return nc
end

function aDRebelSmallDialog:init(layerNum)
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
    
    local titleLb=GetTTFLabel(getlocal("allianceDomain_main_rebel_personRank"),26)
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

    self:initTableView()
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function aDRebelSmallDialog:getMyRank()
    if self.memberList then
        for k,v in pairs(self.memberList) do
            if tonumber(v[2]) == playerVoApi:getUid() then
                return v[1]
            end
        end

    end
    return nil
end

function aDRebelSmallDialog:initTableView()
    local fontSize,fontColor = 20,ccc3(101,227,254)
    local cellW = self.dialogWidth-40
    local posY = self.dialogHeight-46 - 20
    local w = cellW / 4
    local function getX(index)
        return 20 + w * index+ w/2
    end
    local rankLabel=GetTTFLabel(getlocal("rank"),fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(getX(0),posY)
    self.bgLayer:addChild(rankLabel)
    rankLabel:setColor(fontColor)
      
    local allianceLabel=GetTTFLabel(getlocal("alliance_list_scene_alliance_name"),fontSize)
    allianceLabel:setAnchorPoint(ccp(0.5,0.5))
    allianceLabel:setPosition(getX(1),posY)
    self.bgLayer:addChild(allianceLabel)
    allianceLabel:setColor(fontColor)
    
    local nameLabel=GetTTFLabel(getlocal("allianceDomain_main_rebel_personName"),fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(getX(2),posY)
    self.bgLayer:addChild(nameLabel)
    nameLabel:setColor(fontColor)

    local killNumLabel=GetTTFLabel(getlocal("allianceDomain_main_killNum"),fontSize)
    killNumLabel:setAnchorPoint(ccp(0.5,0.5))
    killNumLabel:setPosition(getX(3),posY)
    self.bgLayer:addChild(killNumLabel)
    killNumLabel:setColor(fontColor)
    
    local myRank = self:getMyRank()
    local myRankLabel=GetTTFLabel(getlocal("allianceDomain_main_rebel_myRank",{myRank and myRank or getlocal("dimensionalWar_out_of_rank")}),fontSize)
    myRankLabel:setAnchorPoint(ccp(0,0.5))
    myRankLabel:setPosition(20,30)
    self.bgLayer:addChild(myRankLabel)
    myRankLabel:setColor(fontColor)
    
    posY = posY - 20
    local function click(hd,fn,idx)
    end
    local tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),click)
    tvBg:setContentSize(CCSizeMake(self.dialogWidth-4, posY - 60))
    tvBg:ignoreAnchorPointForPosition(false)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.dialogWidth/2, 60))
    self.bgLayer:addChild(tvBg)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellW,posY-60),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,60))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self.noRebelList = GetTTFLabelWrap(getlocal("alliance_info_content"),fontSize,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRebelList:setAnchorPoint(ccp(0.5,0.5))
    self.noRebelList:setPosition(ccp(self.dialogWidth/2, 60 + (posY  - 60)/2))
    self.bgLayer:addChild(self.noRebelList)
    if self.memberList and SizeOfTable(self.memberList) > 0 then
        self.noRebelList:setVisible(false)
    end
end

function aDRebelSmallDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.memberList)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.dialogWidth-40,80)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellW = self.dialogWidth-40
    local cellH = 80

    if idx == 0 then
      local lineSp1=CCSprite:createWithSpriteFrameName("aD_line.png")
      lineSp1:setScaleX(self.dialogWidth/lineSp1:getContentSize().width)
      lineSp1:setPosition(ccp(self.dialogWidth/2,cellH))
      cell:addChild(lineSp1)
    end

    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
    lineSp:setScaleX(self.dialogWidth/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.dialogWidth/2,0))
    cell:addChild(lineSp)

    
    local member = self.memberList[idx + 1]
    local rank = member[1]
    local fontSize,fontColor = 20,ccc3(211,211,211)
    local w = cellW / 4
    local function getX(index)
        return w * index+ w/2
    end
    local rankLabel=GetTTFLabel(rank,fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(getX(0),cellH/2)
    cell:addChild(rankLabel)
    rankLabel:setColor(fontColor)
      
    local nameLabel=GetTTFLabel(member[5],fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(getX(1),cellH/2)
    cell:addChild(nameLabel)
    nameLabel:setColor(fontColor)
    
    local personLabel=GetTTFLabel(member[3],fontSize)
    personLabel:setAnchorPoint(ccp(0.5,0.5))
    personLabel:setPosition(getX(2),cellH/2)
    cell:addChild(personLabel)
    personLabel:setColor(fontColor)

    local killNumLabel=GetTTFLabel(member[6],fontSize)
    killNumLabel:setAnchorPoint(ccp(0.5,0.5))
    killNumLabel:setPosition(getX(3),cellH/2)
    cell:addChild(killNumLabel)
    killNumLabel:setColor(fontColor)

    return cell
  elseif fn=="ccTouchBegan" then
    return true
  elseif fn=="ccTouchMoved" then
  elseif fn=="ccTouchEnded"  then
  end
end