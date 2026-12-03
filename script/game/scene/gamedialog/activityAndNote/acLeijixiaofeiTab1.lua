acLeijixiaofeiTab1={}

function acLeijixiaofeiTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.lastTime = 0
    self.layerNum=0
    return nc
end

function acLeijixiaofeiTab1:init(layerNum)
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()

    self:initTableView()
    return self.bgLayer
end

function acLeijixiaofeiTab1:initTableView()

  local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
  touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
  local rect=CCSizeMake(640,G_VisibleSizeHeight-360)
  touchDialogBg:setContentSize(rect)
  touchDialogBg:setOpacity(200)
  touchDialogBg:setAnchorPoint(ccp(0,0))
  touchDialogBg:setPosition(ccp(0,0))
  self.bgLayer:addChild(touchDialogBg,10)
  self.touchDialogBg=touchDialogBg
  touchDialogBg:setVisible(false)

  local fsize = 30
  if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
    fsize=22
  end
  
  local endLab = GetTTFLabel(getlocal("activity_banzhangshilian_time_end"),fsize)
  endLab:setAnchorPoint(ccp(0.5,0.5))
  endLab:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
  touchDialogBg:addChild(endLab)
  -- endLab:setColor(G_ColorYellowPro)

	local titileH = G_VisibleSizeHeight - 100
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,titileH - 290),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,30))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
  self.tv:setMaxDisToBottomOrTop(120)

  local function touch()
    end
    local capInSet = CCRect(20, 20, 10, 10)
    local descBg =LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",capInSet,touch)
    descBg:setContentSize(CCSizeMake(580,180))
    descBg:setAnchorPoint(ccp(0.5,0))
    descBg:setTouchPriority(-(self.layerNum-1) * 20 - 5)
    descBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height- 350))
    self.bgLayer:addChild(descBg)

   local timeSize = G_getLS(23,18)
   local timeShowWidth = G_getLS(0,30)
   local offX=90
   
    local timeTitle = GetTTFLabel(getlocal("activity_timeLabel"),timeSize)
    timeTitle:setAnchorPoint(ccp(0,1))
	timeTitle:setPosition(ccp(110-offX, 170))
	descBg:addChild(timeTitle)
	timeTitle:setColor(G_ColorGreen)

	local timeLabel = GetTTFLabelWrap(acLeijixiaofeiVoApi:getTimeStr(),timeSize,CCSizeMake(descBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	timeLabel:setAnchorPoint(ccp(0.5,1))
	timeLabel:setPosition(ccp(descBg:getContentSize().width/2+50+timeShowWidth,170))
	descBg:addChild(timeLabel)

    local rewardTimeTitle = GetTTFLabel(getlocal("recRewardTime"),timeSize)
    rewardTimeTitle:setAnchorPoint(ccp(0,1))
    rewardTimeTitle:setPosition(ccp(110-offX, 135))
    descBg:addChild(rewardTimeTitle)
    rewardTimeTitle:setColor(G_ColorYellowPro)

    local rechargeTimeLabel = GetTTFLabelWrap(acLeijixiaofeiVoApi:getRewardTimeStr(),timeSize,CCSizeMake(descBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rechargeTimeLabel:setAnchorPoint(ccp(0.5,1))
    rechargeTimeLabel:setPosition(ccp(descBg:getContentSize().width/2+50+timeShowWidth,135))
    descBg:addChild(rechargeTimeLabel)
    self.descLb2=rechargeTimeLabel

	local desTv, desLabel = G_LabelTableView(CCSizeMake(descBg:getContentSize().width-20, 90),getlocal("activity_leijixiaofei_desc"),25,kCCTextAlignmentLeft)
 	descBg:addChild(desTv)
    desTv:setPosition(ccp(10,10))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    desTv:setMaxDisToBottomOrTop(100)

    local function touch(tag,object)
    	PlayEffect(audioCfg.mouseClick)
    	local tabStr = {}
    	local tabColor = {}
    	tabStr = {"\n",getlocal("activity_leijixiaofei_tab1_tip4"),"\n",getlocal("activity_leijixiaofei_tab1_tip3"),"\n",getlocal("activity_leijixiaofei_tab1_tip2"),"\n",getlocal("activity_leijixiaofei_tab1_tip1"),"\n"}
    	tabColor = {nil, nil, nil, nil, nil,nil, nil}
    	local td=smallDialog:new()
    	local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
    	sceneGame:addChild(dialog,self.layerNum+1)

    end

    local menuItemDesc = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.8)
  	local menuDesc=CCMenu:createWithItem(menuItemDesc)
  	menuDesc:setTouchPriority(-(self.layerNum-1)*20-6)
  	menuDesc:setPosition(ccp(descBg:getContentSize().width-20, descBg:getContentSize().height-10))
  	descBg:addChild(menuDesc)
end

function acLeijixiaofeiTab1:eventHandler(handler,fn,idx,cel)
	local cfgs = acLeijixiaofeiVoApi:getAcCfg()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(cfgs.r2)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 60,190)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,180))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(20,10))
    cell:addChild(backSprie)

    local cellW = G_VisibleSizeWidth - 60
    local sy = backSprie:getContentSize().height-37
    local function nilFunc( ... )
    end
    local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(30, 22, 1, 1),nilFunc)
    subTitleSp:setContentSize(CCSizeMake(380,44))
    subTitleSp:setAnchorPoint(ccp(0,0))
    subTitleSp:setPosition(ccp(20,sy))
    cell:addChild(subTitleSp)
    subTitleSp:setVisible(false)

    local gsize = 25
    if G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ar" then
        gsize = 20
    elseif G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="fr" then
      gsize = 16
    end
    local curN = acLeijixiaofeiVoApi:getScore()
    local cy = sy + subTitleSp:getContentSize().height*0.5
    local targetNum = acLeijixiaofeiVoApi:getTargetNumByIdx(idx+1)
    local titleLabel = GetTTFLabel(getlocal("activity_leijixiaofei_sub_title",{curN.."/"..targetNum}),gsize)
    titleLabel:setAnchorPoint(ccp(0,0.5))
    titleLabel:setPosition(ccp(35,cy-10))
    cell:addChild(titleLabel)

    -- local curN = acLeijixiaofeiVoApi:getNumByIdx(idx+1)
    -- local maxN = targetNum
    -- local labC
    -- if(curN >= maxN) then
    --   labC = G_ColorGreenNew
    -- else
    --   labC = G_ColorRed
    -- end

    -- local proLab=GetTTFLabel(getlocal("activity_jinjiezhuangbei_2"),gsize)
    -- proLab:setAnchorPoint(ccp(0,0.5))
    -- proLab:setPosition(cellW-proLab:getContentSize().width, cy)
    -- cell:addChild(proLab)
    -- proLab:setColor(labC)

    -- local proLab2=GetTTFLabel(curN.."/"..maxN,25)
    -- proLab2:setAnchorPoint(ccp(0,0.5))
    -- proLab2:setPosition(cellW-proLab2:getContentSize().width, cy)
    -- cell:addChild(proLab2)
    -- proLab2:setColor(labC)

    -- local proLab3=GetTTFLabel(getlocal("activity_jinjiezhuangbei_1"),gsize)
    -- proLab3:setAnchorPoint(ccp(1,0.5))
    -- proLab3:setPosition(cellW-proLab2:getContentSize().width - 10, cy)
    -- cell:addChild(proLab3)
    local hadReward = acLeijixiaofeiVoApi:getNumByIdx(idx+1)
    local canReward = curN>=targetNum and acLeijixiaofeiVoApi:acIsStop()==false
    local endY = 35
    if hadReward ~= nil then
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(0.5,0))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width - 80,endY))
      backSprie:addChild(rightIcon)
      -- proLab:setVisible(true)
      -- proLab2:setVisible(false)
      -- proLab3:setVisible(false)
    else
      -- proLab:setVisible(false)
      -- proLab2:setVisible(true)
      -- proLab3:setVisible(true)
      if canReward == true then 
        local function rewardHandler(tag,object)
          -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          -- else
          --   return false
          -- end
          PlayEffect(audioCfg.mouseClick)
          self:getReward(tag)
        end   
        self.rewardBtn=GetButtonItem("TaskBtnGet.png","TaskBtnGet_Down.png","TaskBtnGet_Down.png",rewardHandler,idx + 1,nil,nil)
        self.rewardBtn:setAnchorPoint(ccp(0.5,0))
        local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
        rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 80,endY))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(rewardMenu)
      else  
        self.goBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",function()end,idx + 1,getlocal("superEquipLimit_tab1_drawBtn"),25)
        self.goBtn:setAnchorPoint(ccp(0.5,0))
        self.goBtn:setEnabled(false)
        self.goBtn:setScale(0.8)
        local goMenu=CCMenu:createWithItem(self.goBtn)
        goMenu:setPosition(ccp(backSprie:getContentSize().width - 80,endY))
        goMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(goMenu)
      end
    end

    local curRewardList = FormatItem(cfgs.r2[idx+1],true)
    local rewardVd = self:initRewarListDialog(curRewardList,idx+1);
    rewardVd:setAnchorPoint(ccp(0,0))
    rewardVd:setPosition(ccp(20,20))
    cell:addChild(rewardVd)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acLeijixiaofeiTab1:initRewarListDialog(curRewardList,index)
    local function touch()
        
    end
    local sw = 420
    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(42, 26, 10, 10),touch)
    rewardBg:setContentSize(CCSizeMake(sw,110))
    -- rewardBg:setVisible(false)
    rewardBg:setPosition(ccp(0,0))
    rewardBg:setAnchorPoint(ccp(0,0))
    local function callBack2(handler,fn,idx,cell)
        return self:eventHandler2(handler,fn,idx,cell,curRewardList,index)
    end
    -- self.layerNum=self.layerNum+1
    local hd2= LuaEventHandler:createHandler(callBack2)
    local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(sw-10,125),nil)
    tv:setAnchorPoint(ccp(0,1))
    tv:setPosition(ccp(8,-5))
    rewardBg:addChild(tv,self.layerNum)
    self.tv2=tv
    if SizeOfTable(curRewardList)>=4 then
      tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    end

    -- self.layerNum=self.layerNum+1
    return rewardBg
end

function acLeijixiaofeiTab1:eventHandler2(handler,fn,idx,cel,curRewardList,index)

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)+1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(90,120)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if idx==0 then
          local function chooseAnyLargeAward( object,fn,tag )
              if G_checkClickEnable()==false then
                    do
                        return
                    end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end
              PlayEffect(audioCfg.mouseClick)
             local function needRefresh()
                  self:refresh()
             end 
             local td = acLeijixiaofeiSmallDialog:new(tag)
             local dialog = td:init("PanelHeaderPopup.png",self.layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(480,500),getlocal("activity_customLottery_RewardRecode"),needRefresh)
             dialog:setTag(667)
             sceneGame:addChild(dialog,self.layerNum+1)      
          end

          local largeAwardIcon 
          local aIdx=acLeijixiaofeiVoApi:getBig()[index]
          local hadReward = acLeijixiaofeiVoApi:getNumByIdx(index)
          if hadReward~=nil then
            aIdx=hadReward
          end
          
          local freshIcon = CCSprite:createWithSpriteFrameName("freshIcon.png")
          freshIcon:setAnchorPoint(ccp(1,1))
          

          if aIdx then
            local award = FormatItem(acLeijixiaofeiVoApi:getAcCfg().r1[index][aIdx],true)[1]
            largeAwardIcon = acLeijixiaofeiVoApi:getItemIcon(award,nil,true,self.layerNum,chooseAnyLargeAward)
            local numLabel=GetTTFLabel("x"..FormatNumber(award.num),25)
            numLabel:setAnchorPoint(ccp(0,0))
            numLabel:setPosition(8,8)
            largeAwardIcon:addChild(numLabel,1)
            -- numLabel:setScale(1/90)

            if freshIcon then
              freshIcon:setScale(1.5)
              freshIcon:setPosition(ccp(largeAwardIcon:getContentSize().width,largeAwardIcon:getContentSize().height))
              largeAwardIcon:addChild(freshIcon)
            end
          else
              largeAwardIcon = LuaCCSprite:createWithSpriteFrameName("unKnowIcon.png",chooseAnyLargeAward)
              if freshIcon then
                freshIcon:setPosition(ccp(largeAwardIcon:getContentSize().width,largeAwardIcon:getContentSize().height))
                largeAwardIcon:addChild(freshIcon)
              end
          end
          -- largeAwardIcon:ignoreAnchorPointForPosition(false)
          largeAwardIcon:setScale(80/largeAwardIcon:getContentSize().width)
          largeAwardIcon:setAnchorPoint(ccp(0,0))
          largeAwardIcon:setPosition(ccp(10,10))
          largeAwardIcon:setIsSallow(false)
          largeAwardIcon:setTouchPriority(-(self.layerNum-1)*20-1)
          cell:addChild(largeAwardIcon)
          largeAwardIcon:setTag(index)

        else
          local rewardItem = curRewardList[idx]
          if rewardItem then 
              local function showTip()
                  if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
                    return true
                  else
                    return false
                  end
              end
              local iconSize=80
              local iconSp,iconSl= G_getItemIcon(rewardItem,nil,true,self.layerNum,showTip)
              iconSp:setAnchorPoint(ccp(0,0))
              iconSp:setPosition(ccp(10,10))
              iconSp:setTouchPriority(-(self.layerNum-1)*20-1)
              cell:addChild(iconSp)
              iconSp:setScale(iconSize/iconSp:getContentSize().width)

              local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),20)
              numLb:setPosition(ccp(iconSp:getContentSize().width-8,4));
              numLb:setAnchorPoint(ccp(1,0));
              numLb:setScale(1/iconSl*1.2)
              iconSp:addChild(numLb)
          end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

function acLeijixiaofeiTab1:getReward(idx)
  -- if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function getRewardCallback(fn,data)
      local ret,sData=base:checkServerData(data)
      if ret==true then
        if sData.data and sData.data.leijixiaofei then
            acLeijixiaofeiVoApi:updateData(sData.data.leijixiaofei)
        end
        local cfg = sData.data.reward
        if cfg and cfg then
          local award=FormatItem(cfg,true)
          for k,v in pairs(award) do
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
          end
          G_showRewardTip(award,true)
          self:refresh()
        end
      end
    end
    local indexs=acLeijixiaofeiVoApi:getBig()[idx]
    if indexs==nil then
      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("awardNoChoose"),28)
    else
      socketHelper:leijixiaofei(2,idx,indexs,getRewardCallback)
    end
  -- end
end

function acLeijixiaofeiTab1:refresh()
  local acVo = acLeijixiaofeiVoApi:getAcVo()
  if acVo ~= nil then
    if self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      local recordPoint = self.tv:getRecordPoint()
      self.tv:reloadData()
      self.tv:recoverToRecordPoint(recordPoint)
    end
    if acLeijixiaofeiVoApi:acIsStop()==true then
      self.touchDialogBg:setVisible(true)
      self.touchDialogBg:setAnchorPoint(ccp(0,0))
    else
      self.touchDialogBg:setVisible(false)
      self.touchDialogBg:setAnchorPoint(ccp(9999,0))
    end
  end
end





