acJunzipaisongForKoDialog = commonDialog:new()

function acJunzipaisongForKoDialog:new()
	local  nc = {}
	setmetatable(nc,self)
	self.__index=self

	self.isToday = nil
	self.isPlay=true
	self.iconList={}
	self.itemList={}
  self.shipSpeed = 4;
  self.endIdx = -1;
  self.flashTime = 0
  self.randomNum = 1

	return nc
end

function acJunzipaisongForKoDialog:doUserHandler()
  self:resetPanelLineBgForActivity(2,G_VisibleSizeHeight - 310,nil,true)
end

--初始化对话框面板
function acJunzipaisongForKoDialog:initTableView( )
	--base:removeFromNeedRefresh(self)
	local function touchDialog()   
    if(self.endIdx > 0) then
      local tx,ty=self.iconList[self.endIdx]:getPosition()
      local mid = G_VisibleSizeWidth*0.5
      --定位中间物品
      self.iconList[self.endIdx]:setPosition(ccp(mid, ty))
      for i=1,4,1 do
        --定位其他四个的索引
        local idx = (self.endIdx+i)%5
        if(idx == 0) then
          idx = 5
        end
        --如果第二排，索引＋5
        if(self.endIdx > 5) then
          idx = idx + 5
        end
        --设置坐标
        local targetx = mid + 170*i
        --如果超出边界
        if(targetx > 170*4+50) then
          targetx = targetx-170*4+50-170 - 50
        end
        self.iconList[idx]:setPosition(ccp(targetx, ty))
      end
      self:runOver()
    end 
  end
  self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
  self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
  local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
  self.touchDialogBg:setContentSize(rect)
  self.touchDialogBg:setOpacity(0)
  self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
  self.touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
  self.bgLayer:addChild(self.touchDialogBg,10)
	
	-----拿数据
	self.isToday = acJunzipaisongVoApi:isToday()
	localHeight=self.bgLayer:getContentSize().height*0.25-30
	-- self.panelLineBg:setVisible(false)
	local function callBack( ... )
		return self:eventHandler(...)
	end
	local hd = LuaEventHandler:createHandler(callBack)

	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,localHeight*3),nil)

	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setPosition(ccp(10,20))
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(120)

	local actTime=GetTTFLabel(getlocal("activity_timeLabel"),30)
	actTime:setPosition(ccp(self.bgLayer:getContentSize().width*0.6,self.bgLayer:getContentSize().height-130))
	actTime:setColor(G_ColorGreen)
	self.bgLayer:addChild(actTime,5)

	local acVo =acJunzipaisongVoApi:getAcVo()  ---
	if acVo ~=nil then
		local timeStr = activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
		local timeLabel=GetTTFLabel(timeStr,26)
		timeLabel:setPosition(ccp(self.bgLayer:getContentSize().width*0.6,self.bgLayer:getContentSize().height-170))
		self.bgLayer:addChild(timeLabel,5)
	end

	local function tmpFunc()
  end
  local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),tmpFunc)
  local size=CCSizeMake(self.bgLayer:getContentSize().width-40,210)
  maskSp:setContentSize(size)
  maskSp:setAnchorPoint(ccp(0.5,1))
  maskSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-95))
	maskSp:setIsSallow(true)
	maskSp:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(maskSp,4)


	-- local citySp = CCSprite:create("public/acTopBkg.png")
 --  citySp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,345))
	-- citySp:setAnchorPoint(ccp(0.5,1))
	-- citySp:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-85)
	-- self.bgLayer:addChild(citySp,1)

	local characterSp
    if platCfg.platCfgChangeGuideUI[G_curPlatName()] then
        characterSp = CCSprite:create("boatImage/guide/guide.png")
    else
        characterSp = CCSprite:createWithSpriteFrameName("GuideCharacter.png") --姑娘
    end
    -- characterSp:setScale(0.8)
    characterSp:setScale(0.8)
    characterSp:setAnchorPoint(ccp(0,1))
    characterSp:setPosition(ccp(20,self.bgLayer:getContentSize().height - 90))
    self.bgLayer:addChild(characterSp,5)

	local tabelLb = G_LabelTableView(CCSizeMake(self.bgLayer:getContentSize().width-40-characterSp:getContentSize().width,220),getlocal("activity_junzipaisong_content"),26,kCCTextAlignmentLeft)
	tabelLb:setPosition(ccp(230,self.bgLayer:getContentSize().height-355))
	tabelLb:setAnchorPoint(ccp(0,0))
	-- tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	-- tabelLb:setMaxDisToBottomOrTop(70)
	self.bgLayer:addChild(tabelLb,5)

	-- local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
 --    lineSprite:setScaleX((G_VisibleSizeWidth)/lineSprite:getContentSize().width)
 --    lineSprite:setPosition(ccp((G_VisibleSizeWidth)/2,self.bgLayer:getContentSize().height - 440))
 --    self.bgLayer:addChild(lineSprite,6)



    local oneGems=acJunzipaisongVoApi:getLotteryOnceCost()       --一次抽奖需要金币
    local tenGems = acJunzipaisongVoApi:getLotteryTenCost()

    local lbY=self.bgLayer:getContentSize().height-850
    local leftPosX=self.bgLayer:getContentSize().width/2-120
    local rightPosX=self.bgLayer:getContentSize().width/2+120
    self.goldSp1=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.goldSp1:setAnchorPoint(ccp(0,0.5))
    self.goldSp1:setPosition(ccp(leftPosX+10,lbY))
    self.bgLayer:addChild(self.goldSp1)
    self.goldSp1:setScale(1.2)

    self.gemsLabel1=GetTTFLabel(oneGems,25)
    self.gemsLabel1:setAnchorPoint(ccp(1,0.5))
    self.gemsLabel1:setPosition(ccp(leftPosX,lbY))
    self.bgLayer:addChild(self.gemsLabel1,1)

    self.goldSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.goldSp2:setAnchorPoint(ccp(0,0.5))
    self.goldSp2:setPosition(ccp(rightPosX+10,lbY))
    self.bgLayer:addChild(self.goldSp2)
    self.goldSp2:setScale(1.2)

    self.gemsLabel2=GetTTFLabel(tenGems,25)
    self.gemsLabel2:setAnchorPoint(ccp(1,0.5))
    self.gemsLabel2:setPosition(ccp(rightPosX,lbY))
    self.bgLayer:addChild(self.gemsLabel2,1)

    self:updateBtnShow()

    local iconWidth=100
    local wSpace=70
    local btnY = self.bgLayer:getContentSize().height-550
    local rewardCfg = acJunzipaisongVoApi:getCircleListCfg()

    local award = FormatItem(rewardCfg,true,true) or {}
	  if award ~= nil then
	     for m,n in pairs(award) do
	      local icon, iconScale = G_getItemIcon(n ,100, true, self.layerNum)
        local sp = CCNode:create()
        local ship = CCSprite:create("public/ship.png")
	      local numLb = GetTTFLabel("x"..n.num,25)
	      numLb:setAnchorPoint(ccp(1,0))
	      numLb:setPosition(ccp(icon:getContentSize().width-10,10))
	      icon:addChild(numLb)
	      self.iconList[n.index]=sp
	      self.itemList[n.index]=n

        ship:setAnchorPoint(ccp(0.5,0.5))
        ship:setPosition(ccp(icon:getPositionX(),-45))
	      icon:setAnchorPoint(ccp(0.5,0.5))
	        if(n.index<=5)then
	            sp:setPosition(ccp((iconWidth+wSpace)*(n.index-1) + iconWidth*0.5,btnY))
	        else
              -- icon.setPosition(ccp(10,0))
	            sp:setPosition(ccp((iconWidth+wSpace)*(n.index-7) + iconWidth*0.5,btnY-iconWidth*1.5))
	        end

        sp:addChild(ship)
        sp:addChild(icon)
	      icon:setTouchPriority(-(self.layerNum-1)*20-4)
	      self.bgLayer:addChild(sp)
	    end
	  end


  local function nilFunc()
  end
  self.halo=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),nilFunc)
  self.halo:setContentSize(CCSizeMake(100+8,100+8))
  self.halo:setAnchorPoint(ccp(0.5,0.5))
  self.halo:setTouchPriority(0)
  self.halo:setVisible(false)
  local tx,ty=self.iconList[1]:getPosition()
  self.halo:setPosition(tx,ty)
  self.bgLayer:addChild(self.halo,3)
end

function acJunzipaisongForKoDialog:updateBtnShow()

  local oneGems=acJunzipaisongVoApi:getLotteryOnceCost()      --一次抽奖需要金币
  local tenGems = acJunzipaisongVoApi:getLotteryTenCost()

  local btnY=self.bgLayer:getContentSize().height-900
  local leftPosX=self.bgLayer:getContentSize().width/2-120
  local rightPosX=self.bgLayer:getContentSize().width/2+120

  local function btnCallback(tag,object)
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end 

          PlayEffect(audioCfg.mouseClick)

          local free=0              --是否是第一次免费
          if acJunzipaisongVoApi:isToday()==true then
            free=1
          end
          local num
          local function closeCallback( ... )
          	self:close()
          end
          if tag==1 then
            if free==1 and playerVoApi:getGems()<oneGems then
              GemsNotEnoughDialog(nil,nil,oneGems-playerVoApi:getGems(),self.layerNum+1,oneGems,closeCallback)
              do return end
            end
            num=1
          elseif tag==2 then
          	if playerVoApi:getGems()<tenGems then
              GemsNotEnoughDialog(nil,nil,tenGems-playerVoApi:getGems(),self.layerNum+1,tenGems,closeCallback)
              do return end
            end
            num=10
          end
          
          local function lotteryCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data==nil then
                  do return end
                end
                local free=0              --是否是第一次免费
		        if acJunzipaisongVoApi:isToday()==true then
		           free=1
		        end
                if tag==1 then
                  if free==1 then
                    playerVoApi:setValue("gems",playerVoApi:getGems()-oneGems)
                  end
                elseif tag==2 then
                	playerVoApi:setValue("gems",playerVoApi:getGems()-tenGems)
                end

              --刷新活动数据
                local tipStr=""
                local getTank1=false
                local getTank2=false
                if sData.data["junzipaisong"] then
                  self.awardData=sData.data["junzipaisong"]["clientreward"]

                  
                  local str = ""
                  local nameStr 
                  local content = {}
                  for k,v in pairs(self.awardData) do
                    local ptype = v[1]
                    local pID = v[2]
                    local num = v[3]
                    local award = {}

                    self.lotteryPtype = ptype
                    self.lotteryPID = pID
                    self.lotteryPNum= num
                    local name,pic,desc,id,index,eType,equipId=getItem(pID,ptype)
                    -- nameStr = name
                    local award = {}
                    award={name=name,num=num,pic=pic,desc=desc,id=id,type=ptype,index=index,key=pID,eType=eType,equipId=equipId}
                    self.reward = award
                    table.insert(content,{award=award,point=0,index=award.index})
                    G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
                    if acJunzipaisongVoApi:checkIsChatByID(ptype,pID,num) ==true then
                        local message={key="activity_chatSystemMessage",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_junzipaisong_title"),award.name.." x"..award.num}}
                        chatVoApi:sendSystemMessage(message)
                	  end
                  end
                  if tag ==1  then
                  	if free == 0 then
                      acJunzipaisongVoApi:updateLastTime()
                      self.isToday=acJunzipaisongVoApi:isToday()
                      acJunzipaisongVoApi:updateShow()
                  	end
                  	self.lotteryOneBtn:setEnabled(false)
                  	self.lotteryTenBtn:setEnabled(false)
                  	self:stopRun()
                  elseif tag==2 then
                  	local function confirmHandler( ... )
                  		-- body
                  	end
                  	smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,true)
                  end
                  
                end
              end
           end
          socketHelper:activityJunzipaisongLottery(num,lotteryCallback)
          
      end
  if self.lotteryTenBtn ==nil then
  
    local tenBtnStrSize = 25
		if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="ru" then
			tenBtnStrSize = 20
		elseif G_getCurChoseLanguage() =="fr" then
			tenBtnStrSize = 22
		end
  	self.lotteryTenBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",btnCallback,2,getlocal("active_lottery_btn2"),tenBtnStrSize)
  	self.lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
	local lotteryTenMenu=CCMenu:createWithItem(self.lotteryTenBtn)
	lotteryTenMenu:setPosition(ccp(rightPosX,btnY))
	lotteryTenMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(lotteryTenMenu,2)
	self.lotteryTenBtn:setScale(0.8)
  end

  if self.lotteryOneBtn then
  	self.lotteryOneBtn:removeFromParentAndCleanup(true)
  	self.lotteryOneBtn=nil
  end
  if acJunzipaisongVoApi:isToday()==false then
    self.goldSp1:setVisible(false)
    self.gemsLabel1:setVisible(false)
    self.goldSp2:setVisible(false)
    self.gemsLabel2:setVisible(false)
    self.lotteryTenBtn:setEnabled(false)
    self.lotteryOneBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",btnCallback,1,getlocal("daily_lotto_tip_2"),25)
  else
    self.goldSp1:setVisible(true)
    self.gemsLabel1:setVisible(true)
    self.goldSp2:setVisible(true)
    self.gemsLabel2:setVisible(true)
    self.lotteryTenBtn:setEnabled(true)
    if playerVoApi:getGems()<oneGems then
    	self.gemsLabel1:setColor(G_ColorRed)
    else
    	self.gemsLabel1:setColor(G_ColorWhite)
    end

    if playerVoApi:getGems()<tenGems then
    	self.gemsLabel2:setColor(G_ColorRed)
    else
    	self.gemsLabel2:setColor(G_ColorWhite)
    end
  	self.lotteryOneBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",btnCallback,1,getlocal("activity_wheelFortune_subTitle_1"),25)
  end
  self.lotteryOneBtn:setScale(0.8)
  self.lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
  local lotteryMenu=CCMenu:createWithItem(self.lotteryOneBtn)
  lotteryMenu:setPosition(ccp(leftPosX,btnY))
  lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-4)
  self.bgLayer:addChild(lotteryMenu,2)
  
end

function acJunzipaisongForKoDialog:eventHandler( handler,fn,idx,cel )
	if fn=="numberOfCellsInTableView" then
		return 3
	elseif fn =="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-15,localHeight)
		return tmpSize
	elseif fn =="tableCellAtIndex" then
		local  cell = CCTableViewCell:new()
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

function acJunzipaisongForKoDialog:shipRun()
  if(self.isPlay == true) then
    for idx,icon in pairs(self.iconList) do
      local shipX,shipY = icon:getPosition()
      local moveToX;
      local iconW = 170
      if(idx<=5) then
        moveToX = shipX + self.shipSpeed
        if(shipX > iconW*4+50) then
          moveToX = -120;
        end
      else
        moveToX = shipX - self.shipSpeed
        if(shipX < -iconW) then
          moveToX = iconW*4;
        end
      end
      icon:setPosition(ccp(moveToX, shipY))
    end
    local randomx,randomy=self.iconList[self.randomNum]:getPosition()
    self.halo:setPosition(randomx,randomy)
  end
  --开始停止
  if(self.endIdx > 0) then
    self.halo:setVisible(true)
    self.flashTime = self.flashTime + 1
    self.shipSpeed = 2
    local tx,ty=self.iconList[self.endIdx]:getPosition()
    local mid = G_VisibleSizeWidth*0.5
    --到达目标，结束
    if tx<mid+2 and tx>mid-2 then
      self:runOver()
    end
    --移动闪光
    if self.flashTime%20 == 0 then
      local randomx = 0
      local randomy = 0
      --找到一个在屏幕内的
      while(randomx<50 or randomx>G_VisibleSizeWidth-50) do
        self.randomNum = math.random(1, 10)
        randomx,randomy=self.iconList[self.randomNum]:getPosition()
      end
      self.halo:setPosition(randomx,randomy)
    end
  end
end

function acJunzipaisongForKoDialog:runOver()
  self.isPlay = false
  local tx,ty=self.iconList[self.endIdx]:getPosition()
  self.halo:setPosition(tx,ty)
  self:playEndEffect(self.endIdx)
  self.endIdx = -1
  self.shipSpeed = 4
end

function acJunzipaisongForKoDialog:stopRun()
  self.touchDialogBg:setIsSallow(true)
  self.endIdx = 1 
    for k,v in pairs(self.itemList) do
        if self.itemList and v and self.reward and self.reward.key and v.key==self.reward.key and self.reward.num == v.num then
            self.endIdx=k
        end
    end
end

function acJunzipaisongForKoDialog:fastTick()
  self:shipRun()
end

function  acJunzipaisongForKoDialog:playEndEffect(idx)

    local bgSize=self.iconList[idx]:getContentSize()
    local item=self.itemList[idx]

    local tx,ty=self.iconList[idx]:getPosition()
    self.halo:setPosition(tx,ty)

    self.rewardIconBg = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    self.rewardIconBg:setAnchorPoint(ccp(0.5,0.5))
    local tx,ty=self.iconList[idx]:getPosition()
    self.rewardIconBg:setPosition(tx,ty)

    local rewardIcon=G_getItemIcon(item ,100, true, self.layerNum)
    rewardIcon:setAnchorPoint(ccp(0.5,0.5))
    rewardIcon:setPosition(ccp(self.rewardIconBg:getContentSize().width/2,self.rewardIconBg:getContentSize().height/2))
    self.rewardIconBg:addChild(rewardIcon)
    self.bgLayer:addChild(self.rewardIconBg,4)
    local scale=100/rewardIcon:getContentSize().width
    rewardIcon:setScale(scale)

    if self.maskSp==nil then
        local function tmpFunc()
        end
        self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
        self.maskSp:setOpacity(255)
        local size=CCSizeMake(G_VisibleSize.width,self.bgLayer:getContentSize().height-320)
        self.maskSp:setContentSize(size)
        self.maskSp:setAnchorPoint(ccp(0.5,0))
        self.maskSp:setPosition(ccp(G_VisibleSize.width/2,0))
        self.maskSp:setIsSallow(true)
        self.maskSp:setTouchPriority(-(self.layerNum-1)*20-5)
        self.bgLayer:addChild(self.maskSp,3)
    else
        self.maskSp:setVisible(true)
        self.maskSp:setPosition(ccp(G_VisibleSize.width/2,20))
    end

    if self.confirmBtn==nil then
        local function hideMask()
            if self then
                self.isPlay = true
                self.halo:setVisible(false)
                self.touchDialogBg:setIsSallow(false)
                -- self.halo:setVisible(false)
                -- self.bgLayer:removeChild(self.rewardIconBg,true)

                self.rewardIconBg:removeFromParentAndCleanup(true)
                self.rewardIconBg=nil

                if self.maskSp then
                    self.maskSp:setPosition(ccp(10000,0))
                    self.maskSp:setVisible(false)
                end
                if self.confirmBtn then
                    self.confirmBtn:setEnabled(false)
                    self.confirmBtn:setVisible(false)
                end
                -- if self.halo then
                --     self.halo:setVisible(false)
                -- end
                if self.nameLb then
                    self.nameLb:setVisible(false)
                end
                if self.itemDescLb then
                    self.itemDescLb:setVisible(false)
                end

                if self.reward then
			        local str=G_showRewardTip({self.reward},false)
			      	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
			    end
		        self:refresh()
            end
        end
        self.confirmBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",hideMask,4,getlocal("confirm"),25)
        self.confirmBtn:setAnchorPoint(ccp(0.5,0.5))
        local boxSpMenu3=CCMenu:createWithItem(self.confirmBtn)
        boxSpMenu3:setPosition(ccp(self.maskSp:getContentSize().width/2,self.maskSp:getContentSize().height/2-140))
        boxSpMenu3:setTouchPriority(-(self.layerNum-1)*20-6)
        self.maskSp:addChild(boxSpMenu3,2)

        self.confirmBtn:setEnabled(false)
        self.confirmBtn:setVisible(false)
    else
        self.confirmBtn:setEnabled(false)
        self.confirmBtn:setVisible(false)
    end

    if self.nameLb==nil then
        self.nameLb=GetTTFLabel(item.name.." x"..item.num,25)
        self.nameLb:setAnchorPoint(ccp(0.5,1))
        self.nameLb:setPosition(ccp(self.maskSp:getContentSize().width/2,self.maskSp:getContentSize().height/2+10))
        self.maskSp:addChild(self.nameLb,2)
        self.nameLb:setVisible(false)
    else
        self.nameLb:setString(item.name.." x"..item.num)
        self.nameLb:setVisible(false)
    end
    if self.itemDescLb==nil then
        local fontSize = 25 
        if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
            fontSize = 22
        elseif G_getCurChoseLanguage()=="ru" then
            fontSize = 20
        end
        self.itemDescLb=GetTTFLabelWrap(getlocal(item.desc),fontSize,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        self.itemDescLb:setAnchorPoint(ccp(0.5,0.5))
        self.itemDescLb:setPosition(ccp(self.maskSp:getContentSize().width/2,self.maskSp:getContentSize().height/2-50))
        self.maskSp:addChild(self.itemDescLb,2)
        self.itemDescLb:setVisible(false)
    else
        self.itemDescLb:setString(getlocal(item.desc))
        self.itemDescLb:setVisible(false)
    end

    local function playEndCallback()
    	
        self.touchDialogBg:setIsSallow(false) 

        if self.confirmBtn then
            self.confirmBtn:setEnabled(true)
            self.confirmBtn:setVisible(true)
        end
        
        if self.touchEnabledSp then
            self.touchEnabledSp:setVisible(false)
            self.touchEnabledSp:setPosition(ccp(10000,0))
        end
        if self.acRoulette5Dialog then
            self.acRoulette5Dialog.canClickTab=true
        end

        if self.nameLb then
            self.nameLb:setVisible(true)
        end
        if self.itemDescLb then
        	self.itemDescLb:setVisible(true)
        end
    end

    local delay1=CCDelayTime:create(0.3)
    local scale1=CCScaleTo:create(0.4,150/rewardIcon:getContentSize().width/scale)
    local scale2=CCScaleTo:create(0.4,100/rewardIcon:getContentSize().width/scale)
    -- local tx,ty=self.playBtnBg:getPosition()
    local tx,ty=self.maskSp:getPosition()
    local mvTo=CCMoveTo:create(0.3,ccp(tx,ty+self.maskSp:getContentSize().height/2+100))
    local scale3=CCScaleTo:create(0.1,200/rewardIcon:getContentSize().width/scale)
    local scale4=CCScaleTo:create(0.2,120/rewardIcon:getContentSize().width/scale)
    local delay2=CCDelayTime:create(0.2)
    local callFunc=CCCallFuncN:create(playEndCallback)
    
    local acArr=CCArray:create()
    acArr:addObject(delay1)
    -- acArr:addObject(scale1)
    -- acArr:addObject(scale2)
    acArr:addObject(mvTo)
    acArr:addObject(scale3)
    acArr:addObject(scale4)
    acArr:addObject(delay2)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.rewardIconBg:runAction(seq)
end

function acJunzipaisongForKoDialog:refresh()
  if self.lotteryOneBtn then
    self.lotteryOneBtn:setEnabled(true)
  end
  if self.lotteryTenBtn then
    self.lotteryTenBtn:setEnabled(true)
  end
  self:updateBtnShow()
end

function acJunzipaisongForKoDialog:tick()
	local istoday = acJunzipaisongVoApi:isToday()
	if istoday ~= self.isToday then
		if self then
			self:updateBtnShow()
			self.isToday = istoday
			acJunzipaisongVoApi:updateShow()
		end
	end
end

function acJunzipaisongForKoDialog:update()
  local acVo = acJunzipaisongVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    end
  end 
end
function acJunzipaisongForKoDialog:dispose( ... )
	self.isPlay = nil
	self.tv = nil
	self.isToday = nil
	self.iconList={}
	self.itemList={}
	self = nil
  CCTextureCache:sharedTextureCache():removeTextureForKey("public/ship.png")
end
