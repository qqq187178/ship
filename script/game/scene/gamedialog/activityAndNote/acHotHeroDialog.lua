acHotHeroDialog=commonDialog:new()

function acHotHeroDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.lastTime = 0

    self.boxSpTb={}
    self.lightEffTb={}
    self.lightSpTb={}
    self.lbBgTb={}
    self.hasRewardLbTb={}
    return nc
end

function acHotHeroDialog:doUserHandler()
    self:showActivityBg(100)
    self:initShenHe()
end

function acHotHeroDialog:initTableView()
  local labBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acHotHero_topBkg.png",CCRect(20, 20, 10, 10),function()end)
  labBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,180))
  labBkg:setAnchorPoint(ccp(0,1))
  labBkg:setPosition(ccp(30,G_VisibleSizeHeight-90))
  self.bgLayer:addChild(labBkg)

  local function showInfo()
    local tabColor={nil,nil,nil,nil,nil}
    PlayEffect(audioCfg.mouseClick)
    local td=smallDialog:new()
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,tabColor,nil,nil,true)
    sceneGame:addChild(dialog,self.layerNum+1)
  end
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,nil,nil,0)
  menuItemDesc:setScale(0.9)
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
  menuDesc:setPosition(ccp(G_VisibleSizeWidth - 100, G_VisibleSizeHeight-150))
  self.bgLayer:addChild(menuDesc)

  local titileH = G_VisibleSizeHeight - 90
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),25)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setPosition(ccp(G_VisibleSizeWidth*0.5, titileH - 25))
  self.bgLayer:addChild(timeTime,3)
  local vo = acHotHeroVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      self.timeLb=GetTTFLabel(timeStr,25)
      self.timeLb:setAnchorPoint(ccp(0.5,1))
      self.timeLb:setPosition(G_VisibleSizeWidth*0.5, titileH - 55)
      self.bgLayer:addChild(self.timeLb,3)
      self.timeLb:setColor(G_ColorYellowPro)
  end

  local heroId1 = acHotHeroVoApi:getHeroIdList()[1]
  local heroName1=getlocal(heroListCfg[heroId1].heroName)
  local heroId2 = acHotHeroVoApi:getHeroIdList()[2]
  local heroName2=getlocal(heroListCfg[heroId2].heroName)
  local desLabel = G_LabelTableView(CCSizeMake(560,80),getlocal("activity_hotHero_desc",{heroName1,heroName2}),22,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,1))
  desLabel:setPosition(ccp(40, titileH-172))
  self.bgLayer:addChild(desLabel,5)

  self.selectIdx = 1

  self:initButton()
  self:initBox()
  self:initHero()
  self:refresh()
end

function acHotHeroDialog:initHero()
  local labBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acHotHero_heroBkg2.png",CCRect(207, 50, 10, 10),function()end)
  labBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,200))
  labBkg:setAnchorPoint(ccp(0.5,1))
  labBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-500))
  self.bgLayer:addChild(labBkg)
  self.labBkg = labBkg

  local labBkg2=LuaCCScale9Sprite:createWithSpriteFrameName("acHotHero_heroBkg2.png",CCRect(207, 50, 10, 10),function()end)
  labBkg2:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,200))
  labBkg2:setAnchorPoint(ccp(0.5,1))
  labBkg2:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-500))
  labBkg2:setScaleX(-1)
  self.bgLayer:addChild(labBkg2)
  self.labBkg2 = labBkg2
  self.labBkg2:setVisible(false)

  self.nameLab = GetTTFLabel("",25)
  self.nameLab:setAnchorPoint(ccp(0.5,1))
  self.nameLab:setPosition(ccp(labBkg:getPositionX(), labBkg:getPositionY()-40))
  self.bgLayer:addChild(self.nameLab,3)

  local heroId = acHotHeroVoApi:getHeroIdList()[self.selectIdx]
  local heroDesc=getlocal(heroListCfg[heroId].heroDes)
  local tv, desLabel = G_LabelTableView(CCSizeMake(labBkg:getContentSize().width-30,labBkg:getContentSize().height-90),heroDesc,22,kCCTextAlignmentLeft)
  tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  tv:setMaxDisToBottomOrTop(70)
  tv:setAnchorPoint(ccp(0,0))
  tv:setPosition(ccp(labBkg:getPositionX()-labBkg:getContentSize().width*0.5+15,labBkg:getPositionY()-labBkg:getContentSize().height+10))
  self.bgLayer:addChild(tv,5)
  self.desLabel = desLabel

  local heroBkg=LuaCCSprite:createWithSpriteFrameName("acHotHero_heroBkg.png",function()end)
  heroBkg:setAnchorPoint(ccp(0.5,0))
  heroBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-500))
  self.bgLayer:addChild(heroBkg)

  local heroEff = CCParticleSystemQuad:create("public/collectionclick.plist")
  heroEff:setPositionType(kCCPositionTypeGrouped)
  heroEff:setAnchorPoint(ccp(0.5,0.5))
  heroEff:setPosition(ccp(heroBkg:getContentSize().width*0.3,heroBkg:getContentSize().height*0.5+10))
  heroBkg:addChild(heroEff,2)

  local heroIdTb=acHotHeroVoApi:getHeroIdList()
  local heroList=heroVoApi:getHeroList()
  local heroId1=heroIdTb[1]
  local heroId2=heroIdTb[2]
  local heroLevel1=1
  local heroLevel2=1
  local smallS=0.4
  local bigS=0.7

  for k,v in pairs(heroList) do
    if v.hid==heroId1 then
      heroLevel1=v.productOrder
    end
    if v.hid==heroId2 then
      heroLevel2=v.productOrder
    end
  end

  local function callBkg(selectIdx) 
    local scale1
    local scale2
    local time=0.5

    self.selectIdx=selectIdx
    if selectIdx==1 then
      scale1=bigS
      scale2=smallS
    else
      scale1=smallS
      scale2=bigS
    end

    local ccScaleTo1 = CCScaleTo:create(time,scale1)
    local acArr=CCArray:create()
    acArr:addObject(ccScaleTo1)
    local seq=CCSequence:create(acArr)
    self.leftHeroIcon:runAction(seq)

    local ccScaleTo2 = CCScaleTo:create(time,scale2)
    local acArr2=CCArray:create()
    acArr2:addObject(ccScaleTo2)
    local seq2=CCSequence:create(acArr2)
    self.rightHeroIcon:runAction(seq2)

    self:refresh()
  end

  local function callBkg1()
    if self.selectIdx==1 then
      do return end
    end
    self.leftHeroIcon:stopAllActions()
    self.rightHeroIcon:stopAllActions()

    self.leftHeroIcon:setScale(smallS)
    self.rightHeroIcon:setScale(bigS)

    self.leftMask:setVisible(false)
    self.rightMask:setVisible(true)

    self.labBkg:setVisible(true)
    self.labBkg2:setVisible(false)

    heroEff:setPosition(ccp(heroBkg:getContentSize().width*0.3,heroBkg:getContentSize().height*0.5+10))
    callBkg(1)
  end

  local function callbkg2()
    if self.selectIdx==2 then
      do return end
    end
    self.leftHeroIcon:stopAllActions()
    self.rightHeroIcon:stopAllActions()

    self.leftHeroIcon:setScale(bigS)
    self.rightHeroIcon:setScale(smallS)

    self.leftMask:setVisible(true)
    self.rightMask:setVisible(false)

    self.labBkg:setVisible(false)
    self.labBkg2:setVisible(true)

    heroEff:setPosition(ccp(heroBkg:getContentSize().width*0.7,heroBkg:getContentSize().height*0.5+10))
    callBkg(2)
  end

  self.leftHeroIcon=heroVoApi:getHeroIcon(heroId1,heroLevel1,true,callBkg1)
  self.leftHeroIcon:setAnchorPoint(ccp(0.5,0.5))
  self.leftHeroIcon:setTouchPriority(-(self.layerNum-1)*20-3)
  self.leftHeroIcon:setScale(bigS)
  self.leftHeroIcon:setPosition(ccp(heroBkg:getContentSize().width*0.3,heroBkg:getContentSize().height*0.5+10))
  heroBkg:addChild(self.leftHeroIcon)

  self.leftMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
  self.leftMask:setOpacity(255)
  self.leftMask:setContentSize(self.leftHeroIcon:getContentSize())
  self.leftMask:setPosition(getCenterPoint(self.leftHeroIcon))
  self.leftHeroIcon:addChild(self.leftMask,5)
  self.leftMask:setVisible(false)

  self.rightHeroIcon=heroVoApi:getHeroIcon(heroId2,heroLevel2,true,callbkg2)
  self.rightHeroIcon:setAnchorPoint(ccp(0.5,0.5))
  self.rightHeroIcon:setTouchPriority(-(self.layerNum-1)*20-3)
  self.rightHeroIcon:setScale(smallS)
  self.rightHeroIcon:setPosition(ccp(heroBkg:getContentSize().width*0.7,heroBkg:getContentSize().height*0.5+10))
  heroBkg:addChild(self.rightHeroIcon)

  self.rightMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
  self.rightMask:setOpacity(255)
  self.rightMask:setContentSize(self.rightHeroIcon:getContentSize())
  self.rightMask:setPosition(getCenterPoint(self.rightHeroIcon))
  self.rightHeroIcon:addChild(self.rightMask,5)
end

function acHotHeroDialog:initButton()
  local function callFun(tag)
    self:recordHandler(tag)
  end
  local rewardInfoItem = GetButtonItem("acHotHero_history.png","acHotHero_history.png","acHotHero_history.png",callFun,11,nil,nil)
  local rewardInfoBtn = CCMenu:createWithItem(rewardInfoItem)
  rewardInfoItem:setAnchorPoint(ccp(0,0))
  rewardInfoBtn:setPosition(ccp(20,G_VisibleSizeHeight-420))
  rewardInfoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
  self.bgLayer:addChild(rewardInfoBtn,6)
  rewardInfoItem:setScale(0.8)

  local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),22,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  recordLb:setAnchorPoint(ccp(0.5,1))
  recordLb:setPosition(rewardInfoItem:getContentSize().width*rewardInfoItem:getScale()/2,-5)
  recordLb:setScale(1/rewardInfoItem:getScale())
  rewardInfoItem:addChild(recordLb)


  local oneCost = acHotHeroVoApi:getCost1()
  local tenCost = acHotHeroVoApi:getCost2()
  local function callFun(tag)
    self:trainHandler(tag)
  end

  --显示奖励预览
  local function touchReward()
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"
      local bigRewardsCfg= self.selectIdx==1 and acHotHeroVoApi:getShowList1() or acHotHeroVoApi:getShowList2()
      local award = FormatItem(bigRewardsCfg,nil, true)
      local sd=acNationalDayAwardDialog:new()
      sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),award)
  end

  local awardBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",touchReward,nil,"",25,11)
  awardBtn:setAnchorPoint(ccp(1,0))
  local awardMenu=CCMenu:createWithItem(awardBtn)
  awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
  awardMenu:setPosition(ccp(G_VisibleSizeWidth-20,rewardInfoBtn:getPositionY()-10))
  self.bgLayer:addChild(awardMenu,6)
  awardBtn:setScale(0.6)

  local giftSize=20
  if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
    giftSize=16
  end
  local lastLb=GetTTFLabel(getlocal("local_war_help_title9"),giftSize)
  lastLb:setAnchorPoint(ccp(0.5,0))
  lastLb:setPosition(ccp(awardMenu:getPositionX()-awardBtn:getContentSize().width*0.5+20,awardMenu:getPositionY()-20))
  self.bgLayer:addChild(lastLb)

  self.freeBtn =GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callFun,30,getlocal("daily_lotto_tip_2"),25)
  self.freeBtn:setAnchorPoint(ccp(0.5,0.5))
  self.freeBtnMenu=CCMenu:createWithItem(self.freeBtn)
  self.freeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*0.25,60))
  self.freeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
  self.bgLayer:addChild(self.freeBtnMenu,2)  
--------
  self.talkBtn1 =GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",callFun,31,self.btnLab1,25)
  self.talkBtn1:setAnchorPoint(ccp(0.5,0.5))
  self.talkBtn1Menu=CCMenu:createWithItem(self.talkBtn1)
  self.talkBtn1Menu:setPosition(ccp(self.bgLayer:getContentSize().width*0.25,60))
  self.talkBtn1Menu:setTouchPriority(-(self.layerNum-1)*20-4)
  self.bgLayer:addChild(self.talkBtn1Menu)  

  self.oneCostStr = GetTTFLabel(oneCost,25)
  self.oneCostStr:setAnchorPoint(ccp(1,0))
  self.talkBtn1:addChild(self.oneCostStr)
  self.oneCostStr:setColor(G_ColorYellowPro)

  self.gemIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
  self.gemIcon1:setAnchorPoint(ccp(0,0))
  self.talkBtn1:addChild(self.gemIcon1,1)

  self.talkBtn2 =GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",callFun,40,self.btnLab2,25);
  self.talkBtn2:setAnchorPoint(ccp(0.5,0.5))
  self.talkBtn2Menu=CCMenu:createWithItem(self.talkBtn2)
  self.talkBtn2Menu:setPosition(ccp(self.bgLayer:getContentSize().width*0.75,60))
  self.talkBtn2Menu:setTouchPriority(-(self.layerNum-1)*20-4)
  self.bgLayer:addChild(self.talkBtn2Menu)

  self.tenCostStr = GetTTFLabel(tenCost,25)
  self.tenCostStr:setAnchorPoint(ccp(1,0))
  self.talkBtn2:addChild(self.tenCostStr)
  self.tenCostStr:setColor(G_ColorYellowPro)

  self.gemIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
  self.gemIcon2:setAnchorPoint(ccp(0,0))
  self.talkBtn2:addChild(self.gemIcon2,1)
end

function acHotHeroDialog:refresh()
  local heroId = acHotHeroVoApi:getHeroIdList()[self.selectIdx]
  local heroName=getlocal(heroListCfg[heroId].heroName)
  local heroDesc=getlocal(heroListCfg[heroId].heroDes)
  self.nameLab:setString(heroName)
  self.desLabel:setString(heroDesc)

  local goldNum1 = acHotHeroVoApi:getCost1()
  local goldNum2 = acHotHeroVoApi:getCost2()
  local haveCost = playerVoApi:getGems()

  if acHotHeroVoApi:isFree()==true then
    self.freeBtn:setVisible(true)
    self.talkBtn1:setEnabled(false)
    self.talkBtn2:setEnabled(false)
    self.oneCostStr:setPosition(ccp(self.talkBtn1:getContentSize().width*0.5-5,self.talkBtn1:getContentSize().height*0.5-250))
    self.gemIcon1:setPosition(ccp(self.talkBtn1:getContentSize().width*0.5+5,self.talkBtn1:getContentSize().height*0.5-250))
    self.tenCostStr:setPosition(ccp(self.talkBtn2:getContentSize().width*0.5-5,self.talkBtn2:getContentSize().height*0.5-250))
    self.gemIcon2:setPosition(ccp(self.talkBtn2:getContentSize().width*0.5+5,self.talkBtn2:getContentSize().height*0.5-250))
  else
    self.freeBtn:setVisible(false)
    self.talkBtn1:setEnabled(true)
    self.talkBtn2:setEnabled(true)
    self.oneCostStr:setPosition(ccp(self.talkBtn1:getContentSize().width*0.5+5,self.talkBtn1:getContentSize().height*0.5+35))
    self.gemIcon1:setPosition(ccp(self.talkBtn1:getContentSize().width*0.5+5,self.talkBtn1:getContentSize().height*0.5+35))
    self.tenCostStr:setPosition(ccp(self.talkBtn2:getContentSize().width*0.5+5,self.talkBtn2:getContentSize().height*0.5+35))
    self.gemIcon2:setPosition(ccp(self.talkBtn2:getContentSize().width*0.5+5,self.talkBtn2:getContentSize().height*0.5+35))

    if haveCost<goldNum1 then
      self.oneCostStr:setColor(G_ColorRed)
    else
      self.oneCostStr:setColor(G_ColorYellowPro)
    end
    if haveCost<goldNum2 then
      self.tenCostStr:setColor(G_ColorRed)
    else
      self.tenCostStr:setColor(G_ColorYellowPro)
    end
  end

  local needLuck=acHotHeroVoApi:getBoxScore()
  local acPoint=acHotHeroVoApi:getCurScore()
  local totalNum = needLuck[SizeOfTable(needLuck)]
  local per=acPoint/totalNum*100

  local timerSpriteLv=self.bgLayer:getChildByTag(11)
  timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
  timerSpriteLv:setPercentage(per)
  local timerSpriteBg=self.bgLayer:getChildByTag(13)
  timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

  local totalWidth=timerSpriteBg:getContentSize().width
  local totalHeight=timerSpriteBg:getContentSize().height

  self.curNumLab:setString(acPoint)

  -- 每一段进度值
  for k,v in pairs(needLuck) do
    local sx = v/totalNum*totalWidth

    if self.lightEffTb[k] then
      self.lightEffTb[k]:removeFromParentAndCleanup(true)
      self.lightEffTb[k]=nil
    end
    if self.lightSpTb[k] then
      self.lightSpTb[k]:removeFromParentAndCleanup(true)
      self.lightSpTb[k]=nil
    end
    if self.lbBgTb[k] then
      self.lbBgTb[k]:removeFromParentAndCleanup(true)
      self.lbBgTb[k]=nil
    end
    if self.hasRewardLbTb[k] then
      self.hasRewardLbTb[k]:removeFromParentAndCleanup(true)
      self.hasRewardLbTb[k]=nil
    end
    if self.boxSpTb[k] then
      self.boxSpTb[k]:setRotation(0)
      self.boxSpTb[k]:stopAllActions()
    end

    local flag=acHotHeroVoApi:getBoxState(k)
    
    if flag==2 then
      self.lightEffTb[k] = CCParticleSystemQuad:create("public/btnParticle/lotteryLightParticle.plist")
      self.lightEffTb[k]:setPositionType(kCCPositionTypeGrouped)
      self.lightEffTb[k]:setPosition(ccp(sx,totalHeight+45))
      self.lightEffTb[k]:setScale(1)
      timerSpriteLv:addChild(self.lightEffTb[k])

      self.lightSpTb[k] = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
      self.lightSpTb[k]:setPosition(sx,totalHeight+45)
      timerSpriteLv:addChild(self.lightSpTb[k])
      self.lightSpTb[k]:setScale(0.5)

      local time = 0.1--0.07
      local rotate1=CCRotateTo:create(time, 30)
      local rotate2=CCRotateTo:create(time, -30)
      local rotate3=CCRotateTo:create(time, 20)
      local rotate4=CCRotateTo:create(time, -20)
      local rotate5=CCRotateTo:create(time, 0)
      local delay=CCDelayTime:create(1)
      local acArr=CCArray:create()
      acArr:addObject(rotate1)
      acArr:addObject(rotate2)
      acArr:addObject(rotate3)
      acArr:addObject(rotate4)
      acArr:addObject(rotate5)
      acArr:addObject(delay)
      local seq=CCSequence:create(acArr)
      local repeatForever=CCRepeatForever:create(seq)
      self.boxSpTb[k]:runAction(repeatForever)
    elseif flag==3 then
      self.lbBgTb[k]=LuaCCScale9Sprite:createWithSpriteFrameName("acHotHero_box_draw_bkg.png",CCRect(20, 20, 1, 1),function ()end)
      self.lbBgTb[k]:setPosition(sx,totalHeight+45)
      timerSpriteLv:addChild(self.lbBgTb[k],4)
      self.lbBgTb[k]:setScale(1.2)

      local gsize = 20
      if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        gsize = 16
      end
      if G_getCurChoseLanguage()=="in" then
          gsize = 13
      end

      self.hasRewardLbTb[k]=GetTTFLabel(getlocal("activity_hadReward"),gsize)
      self.hasRewardLbTb[k]:setPosition(sx,totalHeight+45)
      timerSpriteLv:addChild(self.hasRewardLbTb[k],5)
    end

  end
end

function acHotHeroDialog:trainHandler(tag)
  local isFree=0
  local num=1
  if tag == 30 then
    isFree =1
  elseif tag ==31 then
  elseif tag ==40 then
    num=10
  end

  local cost
  if num==1 then
      cost=acHotHeroVoApi:getCost1()
  elseif num==10 then
      cost=acHotHeroVoApi:getCost2()
  end
  if cost==nil then
      do return end
  end
  if playerVoApi:getGems()<cost and isFree==0 then
      GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
      return
  end
  local function callback(fn,data)
      local oldHeroList=heroVoApi:getHeroList()
      local ret,sData=base:checkServerData(data)
      if ret==true and sData.data then 
          local getPointNum = 0
          if sData and sData.data and sData.data.hothero and sData.data.hothero.hotPoints then 
            getPointNum = sData.data.hothero.hotPoints-acHotHeroVoApi:getCurScore()
          end
          self:addForbidLayer(nil)

          if (isFree==0 and num==1) or num==10 then
              playerVoApi:setValue("gems",playerVoApi:getGems()-cost)
          end
          local content={}
          local msgContent={}
          local heroExistStr=""

          -- sData.data.hothero={}
          -- sData.data.hothero.hReward={{p={p965=1}}}
          local bottomStr=""
          if base.harmonyversion==1 and sData.data.hothero and sData.data.hothero.hReward then
              local rd=FormatItem(sData.data.hothero.hReward[1])[1]
              G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
              bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
          end

          if sData.data.reward then
              local attData={}
              local oldHeroList=heroVoApi:getHeroList()
              for k,v in pairs(sData.data.reward) do
                  local awardTb=FormatItem(v) or {}
                  local reward=awardTb[1]
                  table.insert(content,{award=reward,point=0,index=k})
                  local existStr=""
                  local showStr=""
                  local color=G_ColorWhite
                  if reward.type=="h" and reward.eType=="h" then
                      local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(reward,oldHeroList)
                      if heroIsExist==true then
                          if heroVoApi:heroHonorIsOpen()==true and  heroVoApi:getIsHonored(reward.key)==true then
                              existStr=","..getlocal("hero_honor_recruit_honored_hero",{addNum})
                              if addNum and addNum>0 then
                                  local pid=heroCfg.getSkillItem
                                  local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                  bagVoApi:addBag(id,addNum)
                              end
                          else
                              if newProductOrder then
                                  existStr=","..getlocal("hero_breakthrough_desc",{newProductOrder})
                              else
                                  existStr=","..getlocal("alreadyHasDesc",{addNum})
                              end
                          end
                          heroExistStr=getlocal("congratulationsGet",{reward.name})..existStr
                      elseif heroIsExist==false then
                          local vo=heroVo:new()
                          vo.hid=reward.key
                          vo.level=1
                          vo.points=0
                          vo.productOrder=reward.num
                          vo.skill={}
                          table.insert(oldHeroList,vo)
                          heroVoApi:getNewHeroChat(reward.key)
                          if vo.productOrder and vo.productOrder>=2 then
                              local star=heroVoApi:getHeroStars(vo.productOrder)
                              local name=heroVoApi:getHeroName(vo.hid)
                              local message={key="activity_mjpy_notice",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_hotHero_title"),star,name}}
                              chatVoApi:sendSystemMessage(message)
                          end
                      end
                      showStr=getlocal("congratulationsGet",{reward.name})..existStr
                      color=G_ColorYellowPro
                  else
                      local addStr=""
                      showStr=getlocal("congratulationsGet",{addStr..reward.name .. "*" .. reward.num})
                  end
                  table.insert(msgContent,{showStr,color})
                  G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
              end
              
              if num==1 then
                local freeFlag=acHotHeroVoApi:isFree()
                local cost=0
                if freeFlag==false then
                    cost=acHotHeroVoApi:getCost1()
                end
                local function callback()
                   self:trainHandler(31)
                end
                local dialogH=550
                local addDesc=getlocal("activity_hotHero_getPoint",{getPointNum})
                if heroExistStr and heroExistStr~="" then
                    dialogH=dialogH+80
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,dialogH),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),bottomStr,heroExistStr,content,false,self.layerNum+1,addDesc,getlocal("confirm"),nil,self.btnLab1,callback,cost)
            elseif num==10 then
                if content and SizeOfTable(content)>0 then
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                    acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),"",content,nil,true,self.layerNum+1,function()end,true,true,nil,nil,nil,msgContent,nil,nil,nil,nil,nil,nil,nil,bottomStr)
                end  
            end
            self:removeForbidLayer()
          end

          if sData and sData.data and sData.data.hothero then 
            acHotHeroVoApi:updateSpecialData(sData.data.hothero)
            self:refresh()
          end
      end
  end
  socketHelper:acHotHeroSend(isFree,num,self.selectIdx,callback)
end

function acHotHeroDialog:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[3] and v[3]==1 then
                    desc=getlocal("commonRecruit")
                  else
                    desc=getlocal("eliteRecruit")
                  end
                  reward={}
                  for m,n in pairs(v[2]) do
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:acHotHeroGetLog(callback)
end

function acHotHeroDialog:initBox()
  local posY=260
  if G_isIphone5()==false and G_isIphoneX() == false then
    posY=180
  end
  local needLuck=acHotHeroVoApi:getBoxScore()
  local acPoint=acHotHeroVoApi:getCurScore()
  local totalNum = needLuck[SizeOfTable(needLuck)]
  local per=acPoint/totalNum*100

  AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth*0.5,posY),11,12,"","acHotHero_progress_bkg.png","acHotHero_progress.png",13,1,1)
  local timerSpriteLv=self.bgLayer:getChildByTag(11)
  timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
  timerSpriteLv:setPercentage(per)
  local timerSpriteBg=self.bgLayer:getChildByTag(13)
  timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

  local totalWidth=timerSpriteBg:getContentSize().width
  local totalHeight=timerSpriteBg:getContentSize().height

  local startBkg=CCSprite:createWithSpriteFrameName("acHotHero_progress_cur_bkg.png")
  startBkg:setScale(1.2)
  self.bgLayer:addChild(startBkg,2)
  startBkg:setPosition(60,posY)

  self.curNumLab=GetTTFLabel(acPoint,20)
  self.curNumLab:setAnchorPoint(ccp(0.5,0.5))
  self.curNumLab:setScale(0.8)
  self.curNumLab:setPosition(startBkg:getContentSize().width*0.5,startBkg:getContentSize().height*0.5)
  startBkg:addChild(self.curNumLab,2)

  local function nilFunc()
  end
  self.boxSpTb={}
  self.lightEffTb={}
  self.lightSpTb={}
  self.lbBgTb={}
  self.hasRewardLbTb={}
  -- 每一段进度值
  for k,v in pairs(needLuck) do
    local sx = v/totalNum*totalWidth
    local keDuSp=LuaCCSprite:createWithSpriteFrameName("acHotHero_progress_kedu.png",nilFunc)
    keDuSp:setPosition(sx,12)
    timerSpriteLv:addChild(keDuSp,3)

    local keDuLb=GetTTFLabel(v,22)
    keDuLb:setAnchorPoint(ccp(0.5,1))
    keDuLb:setPosition(sx,0)
    timerSpriteLv:addChild(keDuLb)

    local function clickBoxHandler( ... )
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)

      local titleStr=getlocal("activity_hotHero_box_name" .. k)
      -- flag 1 未达成 2 可领取 3 已领取
      local flag=acHotHeroVoApi:getBoxState(k)
      if flag~=2 then
        local reward={acHotHeroVoApi:boxAward()[k].reward}
        local titleColor=G_ColorWhite
        
        local desStr=getlocal("activity_openyear_allreward_des")

        require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearSmallDialog"
        local height=540
        local tvHeight=250
        local rewardTb=FormatItem(reward[1])
        if SizeOfTable(rewardTb)<5 then
          height=height-125
          tvHeight=125
        end
        acOpenyearSmallDialog:showOpenyearRewardDialog("TankInforPanel.png",CCSizeMake(550,height),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,reward,titleStr,desStr,tvHeight,titleColor)
      else
        local function refreshFunc(fn,data)
          local ret,sData = base:checkServerData(data)
          if ret==true then
            local content={}
            local msgContent={}
            local heroExistStr=""
            if sData and sData.data and sData.data.hothero then 
              acHotHeroVoApi:updateSpecialData(sData.data.hothero)
              self:refresh()
            end
            if sData and sData.data and sData.data.reward then
              local attData={}
              local oldHeroList=heroVoApi:getHeroList()
              for k,v in pairs(sData.data.reward) do
                local awardTb=FormatItem(v) or {}
                local reward=awardTb[1]
                table.insert(content,{award=reward,point=0,index=k})
                local existStr=""
                local showStr=""
                local color=G_ColorWhite
                if reward.type=="h" and reward.eType=="h" then
                    local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(reward,oldHeroList)
                    if heroIsExist==true then
                        if heroVoApi:heroHonorIsOpen()==true and  heroVoApi:getIsHonored(reward.key)==true then
                            existStr=","..getlocal("hero_honor_recruit_honored_hero",{addNum})
                            if addNum and addNum>0 then
                                local pid=heroCfg.getSkillItem
                                local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                bagVoApi:addBag(id,addNum)
                            end
                        else
                            if newProductOrder then
                                existStr=","..getlocal("hero_breakthrough_desc",{newProductOrder})
                            else
                                existStr=","..getlocal("alreadyHasDesc",{addNum})
                            end
                        end
                        heroExistStr=getlocal("congratulationsGet",{reward.name})..existStr
                    elseif heroIsExist==false then
                        local vo=heroVo:new()
                        vo.hid=reward.key
                        vo.level=1
                        vo.points=0
                        vo.productOrder=reward.num
                        vo.skill={}
                        table.insert(oldHeroList,vo)
                        -- heroVoApi:getNewHeroChat(reward.key)
                        if vo.productOrder and vo.productOrder>=2 then
                            local star=heroVoApi:getHeroStars(vo.productOrder)
                            local name=heroVoApi:getHeroName(vo.hid)
                            local message={key="activity_mjpy_notice",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_hotHero_title"),star,name}}
                            chatVoApi:sendSystemMessage(message)
                        end
                    end
                    showStr=getlocal("congratulationsGet",{reward.name})..existStr
                    color=G_ColorYellowPro
                else
                    local addStr=""
                    showStr=getlocal("congratulationsGet",{addStr..reward.name .. "*" .. reward.num})
                end
                table.insert(msgContent,{showStr,color})
                G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
            end
            
            local dialogH=500
            local addDesc=""
            local rewardPromptStr=""
            if heroExistStr and heroExistStr~="" then
                dialogH=dialogH+80
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,dialogH),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),rewardPromptStr,heroExistStr,content,false,self.layerNum+1,addDesc,getlocal("confirm"),nil,nil,nil,nil,true,false)
            end
          end
          self:refresh()
        end
        local tid=k
        socketHelper:acHotHeroOpenBox(tid,refreshFunc)
      end
    end

    self.boxSpTb[k]=LuaCCSprite:createWithSpriteFrameName("acHotHero_progress_box.png",clickBoxHandler)
    self.boxSpTb[k]:setTouchPriority(-(self.layerNum-1)*20-2)
    self.boxSpTb[k]:setPosition(sx,totalHeight+45)
    timerSpriteLv:addChild(self.boxSpTb[k],3)
    -- self.boxSpTb[k]:setScale(0.8)

  end
end

function acHotHeroDialog:addForbidLayer(touchCallBack)
    local function touch()
       if touchCallBack then
            touchCallBack()
       end
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    end
end

function acHotHeroDialog:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acHotHeroVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_hotHero_shenHeDesc",{reward.name})
        -- local cost=acJunshijiangtanVoApi:getOneCost(self.flag)
        self.tabStr={"\n",getlocal("sh_activity_hotHero_info5"),getlocal("sh_activity_hotHero_info4"),getlocal("sh_activity_hotHero_info3"),getlocal("sh_activity_hotHero_info2"),getlocal("sh_activity_hotHero_info1",{reward.name}),"\n"};
        -- self.descStr=getlocal("sh_activity_junshijiangtan_desc",{reward.name})

        self.shenHedescLb=GetTTFLabel(self.shenheLb,25)
        self.shenHedescLb:setAnchorPoint(ccp(0.5,0))
        self.shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,120))
        self.shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(self.shenHedescLb)
    else
        self.btnLab1=getlocal("activity_huoxianmingjiang_btnOne")
        self.btnLab2=getlocal("activity_huoxianmingjiang_btnTen")
        self.shenheLb=""
        self.tabStr={"\n",getlocal("activity_hotHero_info4"),getlocal("activity_hotHero_info3"),getlocal("activity_hotHero_info2"),getlocal("activity_hotHero_info1"),"\n"};
        -- self.descStr=getlocal("activity_junshijiangtan_desc")
    end
end

function acHotHeroDialog:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:removeFromParentAndCleanup(true)
        self.forbidLayer=nil
    end
end

function acHotHeroDialog:tick()
    local vo=acHotHeroVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end

function acHotHeroDialog:dispose()
  self=nil
end





