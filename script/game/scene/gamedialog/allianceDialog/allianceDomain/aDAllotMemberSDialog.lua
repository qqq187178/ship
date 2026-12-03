--公海领地资源分配成员展示面板
aDAllotMemberSDialog=smallDialog:new()

function aDAllotMemberSDialog:new(givedList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=600
    nc.dialogWidth=600

    nc.tv = nil
    nc.memberList = nil -- 军团所有成员
    nc.memberNum = 0
    nc.givedList = givedList -- 已经分配过的成员id
    nc.allotDetail = nil--成员资源分配详细面板

    return nc
end

function aDAllotMemberSDialog:init(layerNum)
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
    
    local titleLb=GetTTFLabel(getlocal("allianceDomain_bag_allot"),26)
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

    self.memberList = allianceMemberVoApi:getMemberTab()
    if self.memberList and SizeOfTable(self.memberList) > 0 then
        if self.givedList then
            local givedNum = SizeOfTable(self.givedList)
            if givedNum>0 then
                if givedNum<allianceCity.allotPeopleMax then
                    for k,v in pairs(self.givedList) do
                        for idx,memberVo in pairs(self.memberList) do
                            if tonumber(memberVo.uid)==tonumber(v) then
                                self.memberList[idx].isGivedRes=true
                            end
                        end
                    end
                else
                    for idx,memberVo in pairs(self.memberList) do
                        self.memberList[idx].isGivedRes=true
                    end
                end
            end
        end
        self.memberNum = SizeOfTable(self.memberList)
        self:initTableView()
    end
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end


function aDAllotMemberSDialog:initTableView()
    local posY = self.dialogHeight-46 - 40
    local function click(hd,fn,idx)
    end
    local tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),click)
    tvBg:setContentSize(CCSizeMake(self.dialogWidth-4, posY))
    tvBg:ignoreAnchorPointForPosition(false)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.dialogWidth/2, 20))
    self.bgLayer:addChild(tvBg)

    posY = posY - 20
    local fontSize,fontColor = 20,ccc3(101,227,254)
    local cellW = self.dialogWidth-40
    local w = cellW / 4
    local function getX(index)
        return 20 + w * index+ w/2
    end
    local rankLabel=GetTTFLabel(getlocal("rank"),fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(getX(0),posY)
    tvBg:addChild(rankLabel)
    rankLabel:setColor(fontColor)
      
    local nameLabel=GetTTFLabel(getlocal("alliance_scene_button_member"),fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(getX(1),posY)
    tvBg:addChild(nameLabel)
    nameLabel:setColor(fontColor)
    
    local levelLabel=GetTTFLabel(getlocal("RankScene_level"),fontSize)
    levelLabel:setAnchorPoint(ccp(0.5,0.5))
    levelLabel:setPosition(getX(2),posY)
    tvBg:addChild(levelLabel)
    levelLabel:setColor(fontColor)

    posY = posY - 20

    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
    lineSp:setScaleX(cellW/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.dialogWidth/2,posY))
    tvBg:addChild(lineSp)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellW,posY-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,20))
    tvBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function aDAllotMemberSDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.memberNum
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(self.dialogWidth-40,80)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellW = self.dialogWidth-40
    local cellH = 80

    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
    lineSp:setScaleX(cellW/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(cellW/2,0))
    cell:addChild(lineSp)

    local rank = idx + 1
    local member = self.memberList[rank]
    local fontSize = 25
    local w = cellW / 4
    local function getX(index)
        return w * index+ w/2
    end
    local rankLabel=GetTTFLabel(rank,fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(getX(0),cellH/2)
    cell:addChild(rankLabel)
      
    local nameLabel=GetTTFLabel(G_getShowNameForGm(member.uid,member.name),fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(getX(1),cellH/2)
    cell:addChild(nameLabel)
    
    local levelLabel=GetTTFLabel(member.level,fontSize)
    levelLabel:setAnchorPoint(ccp(0.5,0.5))
    levelLabel:setPosition(getX(2),cellH/2)
    cell:addChild(levelLabel)

    --资源分配按钮
    local function onClickAllot(tag,object)
        PlayEffect(audioCfg.mouseClick)
        if self.allotDetail then
            self.allotDetail:close()
        end
        --todo 打开资源分配详细面板
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDAllotDetailSDialog"
        self.allotDetail=aDAllotDetailSDialog:new()
        self.allotDetail:init(self.memberList[tag],self.layerNum+1)
        self:close()
    end
    local fsiz=24
      if G_isLongLanguage()==true then
        fsiz=20
      end
    local allotItem=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",onClickAllot,rank,getlocal("allianceDomain_bag_allot"),fsiz)
    local allotBtn=CCMenu:createWithItem(allotItem)
    allotBtn:setPosition(getX(3),cellH/2)
    allotBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    cell:addChild(allotBtn)

    if member.isGivedRes==true then
        allotItem:setEnabled(false)
    end

    return cell
  elseif fn=="ccTouchBegan" then
    return true
  elseif fn=="ccTouchMoved" then
  elseif fn=="ccTouchEnded"  then
  end
end