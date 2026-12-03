--百级成就/开启
acBaijiDialog=commonDialog:new()

function acBaijiDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum

    self.tabs   = {}
    self.layers = {}

    self.titleBg = nil
    self.timeLb = nil
    self.desTv = nil

    return nc
end

function acBaijiDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self:tabClick(self.selectedTabIndex,false)
end
--设置对话框里的tableView
function acBaijiDialog:initTableView()
end

--点击tab页签 idx:索引
function acBaijiDialog:tabClick(idx,playSound)
    if playSound ~= false then
      PlayEffect(audioCfg.mouseClick)
    end

    local function doTabClick()
      self:changeTab(idx)
    end
    if acBaijiVoApi:getRefreshFlag() == true then
      acBaijiVoApi:updateTaskData(doTabClick)
    else
      doTabClick()
    end   
end

function acBaijiDialog:changeTab(idx)
  --先隐藏再显示
    for i=1,3 do
      if self.layers[i] and i ~= idx + 1 then
          self.layers[i]:setVisible(false)
          self.layers[i]:setPosition(ccp(10000,0))
      end
    end

    if idx==0 then
        if self.layers[1] then
          self.layers[1]:setVisible(true)
        else
          self.tabs[1] = acBaijiTab1:new()
          self.layers[1]=self.tabs[1]:init(self.layerNum)
          self.bgLayer:addChild(self.layers[1])
        end
        self.layers[1]:setPosition(ccp(0,0))
        self:doUserHandler()
    elseif idx==1 then
        if self.layers[2] then
          self.layers[2]:setVisible(true)
        else
          self.tabs[2] = acBaijiTab2:new()
          self.layers[2]=self.tabs[2]:init(self.layerNum)
          self.bgLayer:addChild(self.layers[2])
        end
        self.layers[2]:setPosition(ccp(0,0))
        self:doUserHandler()
    elseif idx == 2 then
        local function showDialog()
          if self.layers[3] then
            self.layers[3]:setVisible(true)
          else
            self.tabs[3] = acBaijiTab3:new()
            self.layers[3]=self.tabs[3]:init(self.layerNum)
            self.bgLayer:addChild(self.layers[3])
          end
          self.layers[3]:setPosition(ccp(0,0))
          self:doUserHandler()
        end
        local ts = acBaijiVoApi:getRankRefreshTs()
        if ts == 0 or (ts > 0 and base.serverTime > ts + 300) then
          acBaijiVoApi:updateRankData(showDialog)
        else
          showDialog()
        end
    end
end

function acBaijiDialog:eventHandler(handler,fn,idx,cel)
  local acVo=acBaijiVoApi:getAcVo()
  local desStr = ""
  if(acVo.version==2)then
    desStr = getlocal("activity_baiji_tab"..(self.selectedTabIndex+1).."_desc_v2")
  else
    desStr = getlocal("activity_baiji_tab"..(self.selectedTabIndex+1).."_desc")
  end
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local descLb=GetTTFLabelWrap(desStr,20,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    return  CCSizeMake(G_VisibleSizeWidth-100,descLb:getContentSize().height+30)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local descLb=GetTTFLabelWrap(desStr,20,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(0,descLb:getContentSize().height+30)
    descLb:setColor(G_subTitleColor)
    cell:addChild(descLb)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acBaijiDialog:doUserHandler()
  if self.titleBg == nil then
    local function nilFun(...)--"panelItemBg.png","letterBgWrite.png"
    end
    self.titleBg =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),nilFun)
    self.titleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,150))
    self.titleBg:setAnchorPoint(ccp(0.5,1))
    self.titleBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 170))
    self.bgLayer:addChild(self.titleBg)

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr,tabColor,curV

        local acVo=acBaijiVoApi:getAcVo()
        if(acVo.version==2)then
          curV="_v2"
        else
          curV=""
        end

        if self.selectedTabIndex == 0 then
          tabStr = {"\n",getlocal("activity_baiji_tab1_info2",{acBaijiVoApi:getCostCoupons()}),"\n",getlocal("activity_baiji_tab1_info1",{acBaijiVoApi:getSignMaxNum()}),"\n"}
          tabColor = {}
        elseif self.selectedTabIndex == 1 then
          tabStr = {"\n",getlocal("activity_baiji_tab2_info2"..curV),"\n",getlocal("activity_baiji_tab2_info1"..curV),"\n"}
          tabColor = {}
        else
          local rewardTip = self:getRankRewardStr()
          tabStr = {"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("activity_baiji_tab3_info3"),getlocal("activity_baiji_tab3_info2",{acBaijiVoApi:getRankMax(),acBaijiVoApi:getRankMaxShowNum()}),getlocal("activity_baiji_tab3_info1"),"\n",getlocal("shuoming")}
          tabColor = {}
        end
        local td=smallDialog:new()
        local tipDialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(25,20),tabColor)
        sceneGame:addChild(tipDialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("acHappyday_info.png","acHappyday_info_down.png","acHappyday_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(self.titleBg:getContentSize().width - 50, self.titleBg:getContentSize().height - 35))
    self.titleBg:addChild(menuDesc)

    self.timeLb = GetTTFLabel(getlocal("activity_timeLabel")..acBaijiVoApi:getAcTimeStr(),G_getLS(24,20))
    self.timeLb:setAnchorPoint(ccp(0.5,0.5))
    self.timeLb:setPosition(ccp(self.titleBg:getContentSize().width*0.5, self.titleBg:getContentSize().height-35))
    self.titleBg:addChild(self.timeLb)
    self.timeLb:setColor(G_PropertyColor26)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.desTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-100,self.timeLb:getPositionY() - self.timeLb:getContentSize().height - 20),nil)
    self.desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.desTv:setPosition(ccp(20,10))
    self.titleBg:addChild(self.desTv)
    self.desTv:setMaxDisToBottomOrTop(120)
  else
    if self.selectedTabIndex == 2 then
      self.timeLb:setString(getlocal("activity_timeLabel")..acBaijiVoApi:getAcRankTimeStr())
    else
      self.timeLb:setString(getlocal("activity_timeLabel")..acBaijiVoApi:getAcTimeStr())
    end
  end    
  self.desTv:setViewSize(CCSizeMake(G_VisibleSizeWidth-60,self.timeLb:getPositionY() - self.timeLb:getContentSize().height - 20))
  self.desTv:reloadData()
  self:resetForbidLayer()
end

function acBaijiDialog:resetForbidLayer()
    if self and self.topforbidSp and self.bottomforbidSp then
      -- self.topforbidSp:setVisible(true)
      -- self.bottomforbidSp:setVisible(true)
      if self.selectedTabIndex == 0 then
        self.topforbidSp:setPosition(ccp(0,0))
        self.topforbidSp:setContentSize(CCSizeMake(0, 0))
        self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
      elseif self.selectedTabIndex == 1 then
        self.topforbidSp:setPosition(ccp(0,G_VisibleSizeHeight - 380))
        self.topforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 380))
        self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
      elseif self.selectedTabIndex == 2 then
        self.topforbidSp:setPosition(ccp(0,G_VisibleSizeHeight - 430))
        self.topforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 430))
        self.bottomforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 150))
      end
    end
end

function acBaijiDialog:getRankRewardStr()
    local rankToRewardCfg=acBaijiVoApi:getRankToRewardCfg()
    local rankCfg = acBaijiVoApi:getRankCfg()
    local rewardStr = ""
    for k,v in pairs(rankToRewardCfg) do
        local str
        local awardStr=""
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(rankCfg[k])
        for k,v in pairs(award) do
            local nameStr=v.name
            if k==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v.num
            else
                awardStr = awardStr..nameStr .. " x" .. v.num .. ","
            end
        end
        if rank1 == rank2 then
            str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
        else
            str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
        end
        rewardStr=rewardStr..str.."\n"
    end
    return rewardStr
end

function acBaijiDialog:tick()
    local acVo=acBaijiVoApi:getAcVo()
    if acVo and activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end

function acBaijiDialog:update()
    if self and self.tabs then
      for k,v in pairs(self.tabs) do
        if v and v.update then
          v:update()
        end
      end
    end
end

function acBaijiDialog:dispose()
    acBaijiVoApi:setRefreshFlag()
    if self.tabs then
      for k,v in pairs(self.tabs) do
        v:dispose()
      end
      self.tabs = nil
    end
    self.layers = nil
    self.layerNum = nil

    self.titleBg = nil
    self.timeLb = nil
    self.desTv = nil

    self=nil
end