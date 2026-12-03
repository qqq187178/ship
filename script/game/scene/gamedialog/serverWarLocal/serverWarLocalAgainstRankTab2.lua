serverWarLocalAgainstRankTab2 = {}

function serverWarLocalAgainstRankTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer=nil
    self.layerNum=nil
    self.cellheight1=85
    return nc
end

function serverWarLocalAgainstRankTab2:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self:initLayer()
    return self.bgLayer
end

function serverWarLocalAgainstRankTab2:initLayer()
    local hi=G_VisibleSize.height-305+120-10
    local tlbSize=25
    if G_getCurChoseLanguage~="cn" and G_getCurChoseLanguage~="tw" then
        tlbSize = 23
    end
    local tLb1 = GetTTFLabel(getlocal("alliance_scene_rank"),tlbSize)
    tLb1:setAnchorPoint(ccp(0,0.5))
    tLb1:setPosition(ccp(70,hi))
    self.bgLayer:addChild(tLb1,2)
    tLb1:setColor(G_ColorServerLocalBlue)

    local tLb2 = GetTTFLabel(getlocal("alliance_scene_button_info_name"),tlbSize)
    tLb2:setAnchorPoint(ccp(0,0.5))
    tLb2:setPosition(ccp(210,hi))
    self.bgLayer:addChild(tLb2,2)
    tLb2:setColor(G_ColorServerLocalBlue)

    local tLb3 = GetTTFLabel(getlocal("city_info_power"),tlbSize)
    tLb3:setAnchorPoint(ccp(0,0.5))
    tLb3:setPosition(ccp(375,hi))
    self.bgLayer:addChild(tLb3,2)
    tLb3:setColor(G_ColorServerLocalBlue)

    local tLb4 = GetTTFLabel(getlocal("serverwar_point"),tlbSize)
    tLb4:setAnchorPoint(ccp(0.5,0.5))
    tLb4:setPosition(ccp(540,hi))
    self.bgLayer:addChild(tLb4,2)
    tLb4:setColor(G_ColorServerLocalBlue)

    -- 标题背景
    local titleBgSp=CCSprite:createWithSpriteFrameName("swl_header_bg.png")
    titleBgSp:setAnchorPoint(ccp(0.5,0.5))
    titleBgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,hi))
    titleBgSp:setScaleX((self.bgLayer:getContentSize().width-20)/titleBgSp:getContentSize().width)
    self.bgLayer:addChild(titleBgSp,1)

    local desLb = GetTTFLabelWrap(getlocal("serverWarLocal_armyRank_des"),tlbSize+1,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    desLb:setAnchorPoint(ccp(0,0.5))
    desLb:setPosition(CCPointMake(40,80))
    desLb:setColor(G_ColorServerLocalBlue)
    self.bgLayer:addChild(desLb)

    local function touchInfoItem(idx)
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      local tabStr = {}
      local tabColor = {}
      tabStr = {"\n",getlocal("serverWarLocal_help_content8"),"\n"}
      tabColor = {nil, nil, nil}
      local td=smallDialog:new()
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
      sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touchInfoItem,11,nil,nil)
    local infoMenu=CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(ccp(560,80))
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoMenu)

    self.noRankLb=GetTTFLabelWrap(getlocal("serverWarLocal_noData"),30,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRankLb:setAnchorPoint(ccp(0.5,0.5))
    self.noRankLb:setColor(G_ColorServerLocalBlue)
    self.noRankLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
    self.bgLayer:addChild(self.noRankLb)
    self.noRankLb:setVisible(false)

     self.rankList=self:getRankList()

    if SizeOfTable(self.rankList)==0 then
      self.noRankLb:setVisible(true)
    elseif tonumber(self.rankList[1][5])==0 then
      self.noRankLb:setVisible(true)
    else
      self:initTableView()
    end

     


end

function serverWarLocalAgainstRankTab2:initTableView()
    local function callBack1(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack1)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSize.height-380+120-100+10),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30+100))
    self.bgLayer:addChild(self.tv,3)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function serverWarLocalAgainstRankTab2:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then      
        return SizeOfTable(self.rankList)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgLayer:getContentSize().width-50,self.cellheight1)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backsprite=CCSprite:createWithSpriteFrameName("newRankSelfItemBg.png")
        backsprite:setAnchorPoint(ccp(0.5,0.5))
        backsprite:setPosition(ccp((self.bgLayer:getContentSize().width-60)/2,self.cellheight1/2))
        backsprite:setScaleX((self.bgLayer:getContentSize().width-60)/backsprite:getContentSize().width)
        backsprite:setScaleY((self.cellheight1-5)/backsprite:getContentSize().height)
        cell:addChild(backsprite,1)

        local tlbSize=23
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            tlbSize = 20
        end
        if idx<3 then
            local rankSp =CCSprite:createWithSpriteFrameName("top" .. idx+1 .. ".png")
            rankSp:setPosition(ccp(60,self.cellheight1/2))
            cell:addChild(rankSp,2)
        else
            local tLb1 = GetTTFLabel(idx+1,tlbSize)
            tLb1:setPosition(ccp(65,self.cellheight1/2))
            cell:addChild(tLb1,2)
        end

        local fid = tonumber(Split(self.rankList[idx+1][1],"-")[1])
        local nameStr = GetServerNameByID(fid) .. "-" .. self.rankList[idx+1][2]

        local tLb2 = GetTTFLabelWrap(nameStr,tlbSize,CCSizeMake(190,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        tLb2:setPosition(ccp(210,self.cellheight1/2))
        cell:addChild(tLb2,2)

        local fightNum=FormatNumber(tonumber(self.rankList[idx+1][4] or 0))
        local tLb3 = GetTTFLabel(fightNum,tlbSize)
        tLb3:setPosition(ccp(373,self.cellheight1/2))
        cell:addChild(tLb3,2)

        local pointNum=FormatNumber(self.rankList[idx+1][5])
        local tLb4 = GetTTFLabel(pointNum,tlbSize)
        tLb4:setPosition(ccp(510,self.cellheight1/2))
        cell:addChild(tLb4,2)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    elseif fn=="ccScrollEnable" then
        return 1
    end
end

function serverWarLocalAgainstRankTab2:getRankList()
    local rankList=serverWarLocalVoApi:getAllianceRankList()
    return rankList
end

function serverWarLocalAgainstRankTab2:tick()
end


function serverWarLocalAgainstRankTab2:refresh()
end

function serverWarLocalAgainstRankTab2:dispose()
    self.bgLayer=nil
    self.layerNum=nil
    self.tv=nil
    self.cellheight1=nil
end

