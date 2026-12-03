

acFightRankDialog=commonDialog:new()

function acFightRankDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum

    self.desTab = nil
    self.desLayer = nil
    self.rankTab = nil
    self.rankLayer = nil

    self.getTimes = 0

    return nc
end

function acFightRankDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-300)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-300)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end 
         index=index+1
    end
end
--设置对话框里的tableView
function acFightRankDialog:initTableView()

  if self.panelLineBg then
    self.panelLineBg:removeAllChildrenWithCleanup(true)
  end

  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprie=CCSprite:create("public/activite_top_bkg5.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-80))
  self.bgLayer:addChild(backSprie)

  local imgSp=G_addSp(backSprie, ccp(0,0), "acFightRank_img1.png", {anchorCcp=ccp(0,0)})
  G_addOneEff(imgSp, ccp(G_getW(imgSp)*0.5-25, G_getH(imgSp)*0.5-10), 10, "acfightRank_eff" ,{delay=0.1, scale=1.25, isblend=true})

  self.imgSp2=G_addSp(backSprie, ccp(0,0), "acfightRank_sg.png", {anchorCcp=ccp(1,0), scale=2, childNum=20})
  local function moveFun()
      self.imgSp2:setPosition(0,0)
  end
  local mvTo=CCMoveTo:create(3,ccp(G_SW+G_getW(self.imgSp2),0))
  local callFunc=CCCallFunc:create(moveFun)
  local seq=CCSequence:createWithTwoActions(mvTo,callFunc)
  self.imgSp2:runAction(CCRepeatForever:create(seq))


  -- local function touch(tag,object)
  --     local td=smallDialog:new()
  --     local tabStr = {"\n",getlocal("activity_personalCheckPoint_rule3"),"\n",getlocal("activity_personalCheckPoint_rule2"),"\n", getlocal("activity_personalCheckPoint_rule1"),"\n"}
  --     local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,nil)
  --     sceneGame:addChild(dialog,self.layerNum+1)
  -- end

  -- local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  -- menuItemDesc:setAnchorPoint(ccp(1,0.5))
  -- menuItemDesc:setScale(0.8)
  -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
  -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  -- menuDesc:setPosition(ccp(G_SW - 28, backSprie:getContentSize().height-50))
  -- backSprie:addChild(menuDesc)

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),20)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp((G_VisibleSizeWidth - 20)*0.7, 200))
  backSprie:addChild(acLabel)
  -- acLabel:setColor(G_ColorYellowPro)

  local acVo = acFightRankVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,20)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(ccp((G_VisibleSizeWidth - 20)*0.7, 172))
  backSprie:addChild(messageLabel)
  

  local descBkg=G_addScale9Sp(backSprie, ccp(280, 5), "acPersonnalCzheckPoint_descBkg.png", CCRect(100, 60, 1, 1), CCSizeMake(353, 136), {anchorCcp=ccp(0,0)} )

  local desLabel = GetTTFLabelWrap(getlocal("activity_fightRank_des"),20,CCSizeMake(G_getW(descBkg)-10, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(5, G_getH(descBkg)*0.5))
  descBkg:addChild(desLabel)
    
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setVisible(false)

    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acFightRankDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return 4

   elseif fn=="tableCellSizeForIndex" then
       local tmpSize =CCSizeMake(400,180)
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end



--点击tab页签 idx:索引
function acFightRankDialog:tabClick(idx)
    if newGuidMgr:isNewGuiding() then --新手引导
      do
          return
      end
    end
    PlayEffect(audioCfg.mouseClick)
    -- if idx == 1 then
    --   local willReturn = false
    --   if willReturn == true then
    --     do
    --       self:tabClickColor(0) 
    --       return
    --     end
    --   end
    -- end

    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            -- self:doUserHandler()            
         else
            v:setEnabled(true)
         end
    end
    
    if idx==1 then

        if self.rankLayer==nil then
            self.rankTab=acFightRankTab2:new()
            self.rankLayer=self.rankTab:init(self.layerNum)
            self.bgLayer:addChild(self.rankLayer)
        else
            self.rankLayer:setVisible(true)
        end
        
        
        if self.desLayer ~= nil then
            self.desLayer:setVisible(false)
            self.desLayer:setPosition(ccp(10000,0))
        end
        
        self.rankLayer:setPosition(ccp(0,0))
            
    elseif idx==0 then
            
        if self.rankLayer~=nil then
            self.rankLayer:setPosition(ccp(999333,0))
            self.rankLayer:setVisible(false)
        end
        
        if self.desLayer==nil then
            self.desTab=acFightRankTab1:new()
            self.desLayer=self.desTab:init(self.layerNum)
            self.bgLayer:addChild(self.desLayer)
        else
             self.desLayer:setVisible(true)
        end

        self.desLayer:setPosition(ccp(0,0))
    end
end


function acFightRankDialog:tick()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
  if acFightRankVoApi:getRankEndTime() < base.serverTime then
    do
      return
    end
  end

  if acFightRankVoApi.lastSt + 300 < base.serverTime and self.getTimes <= 2 then

      local function getList(fn,data)
        local ret,sData=base:checkServerData(data)

        if ret==true then
           PlayEffect(audioCfg.mouseClick)

           if sData ~= nil then
              acFightRankVoApi:updateRankList(sData, true)
              acFightRankVoApi:setLastSt()
              self.getTimes = 0
              self:update()
           end
          
        end
      end
      self.getTimes = self.getTimes + 1
      if self.getTimes > 2 then
        self.getTimes = 0
        acFightRankVoApi:setLastSt()
      end

      local startIndex = 1
      local endIndex = 20
      if acFightRankVoApi.isMore == false then
        endIndex = 30
      end
      socketHelper:getFightRankList(startIndex,endIndex,getList)

  end
end


function acFightRankDialog:update()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
  local acVo = acFightRankVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    else -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      if self.desTab ~= nil then
         self.desTab:updateRewardBtn() -- 更新领奖按钮
      end

      if self.rankTab ~= nil and self.rankTab.tv ~= nil then
         self.rankTab.tv:reloadData()
      end
    end
  end 
end

function acFightRankDialog:dispose()
    if self.desTab~=nil then
        self.desTab:dispose()
    end
    if self.rankTab~=nil then
        self.rankTab:dispose()
    end
    self.desTab = nil
    self.desLayer = nil
    self.rankTab = nil
    self.rankLayer = nil
    self.layerNum = nil
    self.getTimes = 0
    self=nil
end