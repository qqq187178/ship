acAliencampsiteTab1=commonDialog:new()

function acAliencampsiteTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_addFlickerPlist()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/boomEffect.plist")
    return nc
end 

function acAliencampsiteTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.sxTb={ccp(298,419),ccp(647.5,393),ccp(682.5,179),ccp(640,-34.5),ccp(299.5,-57),ccp(-28,-34.5),ccp(-89.5,179),ccp(-47.5,392)}
    self.endTb={ccp(302,336),ccp(511.5,300),ccp(536.5,176),ccp(514,52.5),ccp(303.5,30),ccp(116,52.5),ccp(64.5,176),ccp(116.5,299)}
    self.fireTb={ccp(16,16),ccp(30,32),ccp(30,15),ccp(30,10),ccp(18,14),ccp(88,14),ccp(128,20),ccp(90,40)}
    self:initView()
    return self.bgLayer
end

function acAliencampsiteTab1:initView()
    self:initShenHe()
    self:initInfo()
    self:initRewardShow()
    self:initTrainBtns()
    self:initMid()
    self:updateUI()
end

function acAliencampsiteTab1:initMid()
    local sy=140
    if G_isIphone5()==true or G_isIphoneX() == true then
        sy=200
    end
    local function callBack(...)
        return self:eventHandler2(...)
      end
      local hd= LuaEventHandler:createHandler(callBack)
      local tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600,363),nil)
      tv2:setAnchorPoint(ccp(0,0))
      tv2:setPosition(ccp(20,sy))
      tv2:setMaxDisToBottomOrTop(120)
      self.bgLayer:addChild(tv2)
end

function acAliencampsiteTab1:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(600,363)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg =CCSprite:create("public/aliencampsiteBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)  
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setPosition(ccp(0,0))
    cell:addChild(bkg)
    self.bkg=bkg

    local function rewardRecordsHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end
    local recordBtn=GetButtonItem("aliencampsite_history.png","aliencampsite_history.png","aliencampsite_history.png",rewardRecordsHandler,11,nil,nil)
    recordBtn:setScale(0.8)
    local recordMenu=CCMenu:createWithItem(recordBtn)
    recordMenu:setAnchorPoint(ccp(0,1))
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    recordMenu:setPosition(ccp(50,bkg:getContentSize().height-50))
    cell:addChild(recordMenu,2)
    local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),20,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(recordBtn:getContentSize().width*recordBtn:getScale()/2,5)
    recordLb:setScale(1/recordBtn:getScale())
    recordBtn:addChild(recordLb)

    self.boatTb={}
    for i=1,8 do
        local boatSp=CCSprite:createWithSpriteFrameName("aliencampsite_boat"..i..".png")
        boatSp:setAnchorPoint(ccp(0.5,0.5))
        boatSp:setPosition(self.sxTb[i])
        cell:addChild(boatSp)
        table.insert(self.boatTb,boatSp)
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

function acAliencampsiteTab1:initInfo()
    local scale1=0.9
    local scale2=1.1
    if G_isIphone5()==true or G_isIphoneX() == true then
        scale1=1
        scale2=1
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create("public/acArmorStrengTitleBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setScaleY(scale1)
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(backSprie)

    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setScale(backSprie:getContentSize().width/lineSp:getContentSize().width)
    lineSp:setScaleY(scale2)
    lineSp:setPosition(ccp(backSprie:getContentSize().width/2,0))
    backSprie:addChild(lineSp)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),25)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setScaleY(scale2)
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(backSprie:getContentSize().width*0.5, backSprie:getContentSize().height-10))
    backSprie:addChild(timeTime,3)
    local vo = acAliencampsiteVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,25)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setScaleY(scale2)
      timeLb:setPosition(timeTime:getPositionX(), backSprie:getContentSize().height-40)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-60,90),getlocal("ac_aliencampsite_desc_tab1"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setScaleY(scale2)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    menuItemDesc:setScaleY(scale2)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(backSprie:getContentSize().width - 50, backSprie:getContentSize().height - 35))
    backSprie:addChild(menuDesc,1)
end

function acAliencampsiteTab1:initRewardShow()
    local addH=0
    if G_isIphone5()==true or G_isIphoneX() == true then
        addH=35
    end
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("openYear_top_bkg.png",CCRect(25,25,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,130+addH))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(30,G_VisibleSizeHeight-330-120-addH*2))
    self.bgLayer:addChild(backSprie)

    self.showList=FormatItem(acAliencampsiteVoApi:getAcVo().showList,nil,true)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(backSprie:getContentSize().width-20,75+addH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(10,0))
    self.tv:setMaxDisToBottomOrTop(120)
    backSprie:addChild(self.tv,2)

    local blueBgSp=CCSprite:createWithSpriteFrameName("openYear_title_bkg.png")
    blueBgSp:setAnchorPoint(ccp(0.5,1))
    backSprie:addChild(blueBgSp)
    blueBgSp:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height-5))

    local awardLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),25)
    awardLb:setAnchorPoint(ccp(0.5,0.5))
    awardLb:setPosition(ccp(blueBgSp:getContentSize().width*0.5,blueBgSp:getContentSize().height*0.5))
    awardLb:setColor(G_ColorYellowPro)
    blueBgSp:addChild(awardLb)
end

function acAliencampsiteTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local shehe_rewardData
            local shehe_reward
            if base.harmonyversion==1 then
                shehe_rewardData = G_getShenHeAward(acAliencampsiteVoApi.name)
                shehe_reward = FormatItem(shehe_rewardData)[1]
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[3] and v[3]==1 then
                    desc=self.logStr1
                  else
                    desc=self.logStr2
                  end
                  reward={}
                  if v[4] then
                      table.insert(reward,FormatItem(v[4][1])[1])
                  end
                  for m,n in pairs(v[2]) do
                      local rewardInfo=FormatItem(n)[1]
                      if base.harmonyversion==1 and rewardInfo.key==shehe_reward.key then
                          rewardInfo.index=999
                      end
                      table.insert(reward,rewardInfo)
                  end
                  local function sortFunc2(a,b)
                        if a and b and a.index and b.index then
                            return tonumber(a.index)>tonumber(b.index)
                        end
                  end
                  table.sort(reward,sortFunc2)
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
    socketHelper:aliencampsite_pillagelog(callback)
end

function acAliencampsiteTab1:eventHandler(handler,fn,idx,cel)
    local cellHeght=70
    local iconScale=0.45
    if G_isIphone5()==true or G_isIphoneX() == true then
        cellHeght=95
        iconScale=0.45
    end
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.showList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(cellHeght+5,cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local flashNum=acAliencampsiteVoApi:getAcVo().flickTb[idx+1]
    local award = self.showList[idx+1]
    local icon
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon=G_getItemIcon(award,cellHeght-5,true,self.layerNum,checkTvScroll,self.tv)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,2)
    cell:addChild(icon)
    G_addRectFlicker2(icon,1/iconScale,1/iconScale,flashNum,"b",nil,10)

    local numLabel=GetTTFLabel("x"..award.num,25)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(icon:getContentSize().width-10,-5)
    icon:addChild(numLabel,1)
    numLabel:setScale(1/iconScale)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acAliencampsiteTab1:initTrainBtns()
    local vo=acAliencampsiteVoApi:getAcVo()
    local size=25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage() ~="tw" then
        size=size-5
    end

    local strSize=25
    if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage() =="in" then
        strSize=22
    end
    local function onceTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(1)
    end
    local oneTrainBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onceTrainHandler,nil,self.btnLab1,strSize,11)
    oneTrainBtn:setAnchorPoint(ccp(0.5,0))
    local oneTrainMenu=CCMenu:createWithItem(oneTrainBtn)
    oneTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.25,35))
    self.bgLayer:addChild(oneTrainMenu)
    self.oneTrainBtn=oneTrainBtn

    local oneCostNode=CCNode:create()
    oneCostNode:setAnchorPoint(ccp(0.5,0))
    oneTrainBtn:addChild(oneCostNode)
    self.oneCostNode=oneCostNode
    local oneCostLb=GetTTFLabel(vo.cost1,25)
    oneCostLb:setAnchorPoint(ccp(0,0))
    oneCostLb:setColor(G_ColorYellowPro)
    oneCostNode:addChild(oneCostLb)
    self.oneCostLb=oneCostLb
    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0))
    oneCostNode:addChild(oneGemsSp)
    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
    oneCostLb:setPosition(ccp(0,0))
    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width+8,0))
    oneCostNode:setPosition(ccp(oneTrainBtn:getContentSize().width/2,oneTrainBtn:getContentSize().height))

    local function tenTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(2)
    end
    local tenTrainBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",tenTrainHandler,nil,self.btnLab2,strSize,11)
    tenTrainBtn:setAnchorPoint(ccp(0.5,0))
    local tenTrainMenu=CCMenu:createWithItem(tenTrainBtn)
    tenTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tenTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.75,35))
    self.bgLayer:addChild(tenTrainMenu)
    self.tenTrainBtn=tenTrainBtn

    local tenCostNode=CCNode:create()
    tenCostNode:setAnchorPoint(ccp(0.5,0))
    tenTrainBtn:addChild(tenCostNode)
    local tenCostLb=GetTTFLabel(vo.cost2,25)
    tenCostLb:setAnchorPoint(ccp(0,0))
    tenCostLb:setColor(G_ColorYellowPro)
    tenCostNode:addChild(tenCostLb)
    self.tenCostLb=tenCostLb
    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0))
    tenCostNode:addChild(tenGemsSp)
    local lbWidth=tenCostLb:getContentSize().width+tenGemsSp:getContentSize().width
    tenCostNode:setContentSize(CCSizeMake(lbWidth,1))
    tenCostLb:setPosition(ccp(0,0))
    tenGemsSp:setPosition(ccp(tenCostLb:getContentSize().width,0))
    tenCostNode:setPosition(ccp(tenTrainBtn:getContentSize().width/2,tenTrainBtn:getContentSize().height))
end

function acAliencampsiteTab1:trainHandler(trainType)
    local cost
    local vo=acAliencampsiteVoApi:getAcVo()
    local isFree=acAliencampsiteVoApi:isFree()
    if tonumber(trainType)==1 then
        cost=vo.cost1
    elseif tonumber(trainType)==2 then
        cost=vo.cost2
    end

    if playerVoApi:getGems()<cost and isFree==false then
        GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
        return
    end
    local chouNum=1
    if trainType==2 then
        chouNum=5
    end
    local freeNum=0
    if isFree==true then
        freeNum=1
    end
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then 
              local content={}
                if isFree==false then
                    local playerGem=playerVoApi:getGems()
                    playerGem=playerGem - cost
                    playerVoApi:setGems(playerGem)
                  end

              local bottomStr=""
              if base.harmonyversion==1 and sData.data.aliencampsite and sData.data.aliencampsite.hReward then
                  local rd=FormatItem(sData.data.aliencampsite.hReward[1])[1]
                  G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                  bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
              end

              if sData.data.aliencampsite.reward then
                  for k,v in pairs(sData.data.aliencampsite.reward) do
                    local awardTb=FormatItem(v) or {}
                    local reward=awardTb[1]
                    table.insert(content,{award=reward})
                    G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
              end
                local vo=acAliencampsiteVoApi:getAcVo()
                if vo and vo.t then
                    vo.t=G_getWeeTs(base.serverTime)
                end  
                self:updateUI()
                  self.content=content
                  self.bottomStr=bottomStr
                  self:startEffs(chouNum)
              end
        else
            self:removeForbidLayer()
        end
    end
    
    self:addForbidLayer()
    socketHelper:aliencampsite_pillage(freeNum,chouNum,callback)
end

function acAliencampsiteTab1:flyAward()
    local len=SizeOfTable(self.content)
    self.flyIconTb={}
    for i=1,len do
        local randomX=math.random(-30,30)
        local function callFun()
            self.flyIconTb[i]:setVisible(false)
        end
        local function callFun2()
            self:overEffs()
        end
        local function callFun3()
            self.flyIconTb[i]:setVisible(true)
        end
        local award=self.content[i].award
        local icon=G_getItemIcon(award,30,true,self.layerNum)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setVisible(false)
        icon:setPosition(self.bkg:getContentSize().width*0.5+randomX,self.bkg:getContentSize().height*0.5+30)
        self.bkg:addChild(icon)
        local delayTime = CCDelayTime:create(0.3*i)
        local effectCallBack = CCCallFunc:create(callFun)
        local effectCallBack2 = CCCallFunc:create(callFun2)
        local effectCallBack3 = CCCallFunc:create(callFun3)
        local mvTo=CCMoveTo:create(0.5,ccp(icon:getPositionX(),icon:getPositionY()+100))
        local acArr = CCArray:create()
        acArr:addObject(delayTime)
        acArr:addObject(effectCallBack3)
        acArr:addObject(mvTo)
        acArr:addObject(effectCallBack)
        if i==len then
            acArr:addObject(effectCallBack2)
        end
        local seq = CCSequence:create(acArr)
        icon:runAction(seq)
        table.insert(self.flyIconTb,icon)
    end
    for k,v in pairs(self.flyIconTb) do
    end
end

function acAliencampsiteTab1:startEffs(totalNum)
    local function callFun2()
        self.bombSpTb={}
        for k=1,5 do
            local bombSp = CCSprite:createWithSpriteFrameName("story_bomb_1.png")
            bombSp:setOpacity(0)
            bombSp:setAnchorPoint(ccp(0.5,0.5))
            local posX = self.bkg:getContentSize().width*0.5+(k-3)*20*(k%2)-3
            local posY = self.bkg:getContentSize().height*0.5+30*(k%2)-10
            bombSp:setPosition(ccp(posX,posY))
            self.bkg:addChild(bombSp,4)
            local pzArr = CCArray:create()
            for k=1,16 do
                local nameStr="story_bomb_"..k..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.05)
            local animate=CCAnimate:create(animation)
            local function flyCallFunHandler() 
                self:flyAward()
            end
            local delayTime = CCDelayTime:create(0.15*(k-1))
            local fadeIn = CCFadeIn:create(0.1)
            local fadeOut = CCFadeOut:create(0.1)
            local function PlayEffectFunc()
                -- 播放爆炸音效
                PlayEffect(audioCfg.story_bomb)
            end
            local effectCallBack = CCCallFunc:create(PlayEffectFunc)
            local acArr_bomb = CCArray:create()
            acArr_bomb:addObject(delayTime)
            acArr_bomb:addObject(fadeIn)
            acArr_bomb:addObject(effectCallBack)
            acArr_bomb:addObject(animate)
            acArr_bomb:addObject(fadeOut)

            if k==5 then
                local callBack_over = CCCallFunc:create(flyCallFunHandler)
                acArr_bomb:addObject(callBack_over)
            end
            local seq_bomb = CCSequence:create(acArr_bomb)
            bombSp:runAction(seq_bomb)
            table.insert(self.bombSpTb,bombSp)
        end
    end
    local showIdxTb={}
    if trainType==1 then
        showIdxTb={ math.random(1,8) }
    else
        local randomTb={1,2,3,4,5,6,7,8}
        for i=1,5 do
            local randomIdx=math.random(1,SizeOfTable(randomTb))
            table.insert(showIdxTb,randomTb[randomIdx])
            table.remove(randomTb,randomIdx)
        end
    end

    self.tankFireSpTb={}
    local function oneHandler(ranIdx,i)
        local dt=i*0.2
        local boatSp=self.boatTb[ranIdx]
        local mvTo=CCMoveTo:create(1+dt,self.endTb[ranIdx])
        local acArr=CCArray:create()
        acArr:addObject(mvTo)
        local seq=CCSequence:create(acArr)
        boatSp:runAction(seq)

        local function callFire()
            callFun2()
        end
        local function callFire2()
            self.tankFireSpTb[i]:setOpacity(255)
        end
        local function callFire3()
            self.tankFireSpTb[i]:setOpacity(0)
        end
        local tankFireSp=CCSprite:createWithSpriteFrameName("fire4_1.png")
        tankFireSp:setAnchorPoint(ccp(0.5,0.5))
        tankFireSp:setOpacity(0)
        local sx=self.fireTb[ranIdx].x
        local sy=boatSp:getContentSize().height-self.fireTb[ranIdx].y
        tankFireSp:setPosition(ccp(sx,sy))
        boatSp:addChild(tankFireSp,4)
        local fireArr=CCArray:create()
        for kk=1,7 do
           local nameStr="fire4_"..kk..".png"
           local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
           fireArr:addObject(frame)
        end
        local animation_fire=CCAnimation:createWithSpriteFrames(fireArr)
        animation_fire:setDelayPerUnit(0.05)
        local animate_fire=CCAnimate:create(animation_fire)
        local acArr_fire = CCArray:create()
        local delayTime = CCDelayTime:create(1+dt)
        local callback_fire2 = CCCallFunc:create(callFire2)
        acArr_fire:addObject(delayTime)
        acArr_fire:addObject(callback_fire2)
        acArr_fire:addObject(animate_fire)
        local callback_fire3 = CCCallFunc:create(callFire3)
        acArr_fire:addObject(callback_fire3)

        if i==totalNum then
            local callback_fire = CCCallFunc:create(callFire)
            acArr_fire:addObject(callback_fire)
        end
        local seq_fire = CCSequence:create(acArr_fire)
        tankFireSp:runAction(seq_fire)
        table.insert(self.tankFireSpTb,tankFireSp)
    end

    for i=1,totalNum do
        oneHandler(showIdxTb[i],i)
    end
end

function acAliencampsiteTab1:overEffs()
    if self.tankFireSpTb then
        for w,s in pairs(self.tankFireSpTb) do
            if s then
                s:stopAllActions()
                s:removeFromParentAndCleanup(true)
                s=nil
            end
        end
        self.tankFireSpTb=nil
    end
    if self.boatTb then
        for m,n in pairs(self.boatTb) do
            if n then
                n:stopAllActions()
                n:setPosition(self.sxTb[m])
            end
        end
    end
    if self.bombSpTb then
        for k,v in pairs(self.bombSpTb) do
            if v then
                v:stopAllActions()
                v:removeFromParentAndCleanup(true)
                v=nil
            end
        end
        self.bombSpTb=nil
    end

    if self.flyIconTb then
        for a,b in pairs(self.flyIconTb) do
            if b then
                b:stopAllActions()
                b:removeFromParentAndCleanup(true)
                b=nil
            end
        end
        self.flyIconTb=nil
    end
    
    self:removeForbidLayer()
    self:showReward()
end

function acAliencampsiteTab1:showReward()
    if self.content and SizeOfTable(self.content)>0 then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
        acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),self.content,nil,true,self.layerNum+1,function()end,true,true,nil,true,nil,nil,nil,nil,nil,nil,nil,nil,nil,self.bottomStr)
    end
    -- G_showRewardTip(self.content,true,false,self.bottomStr)
end

function acAliencampsiteTab1:addForbidLayer()
    local function touch()
        self:overEffs()
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,20);
    else
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    end
end

function acAliencampsiteTab1:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999,0))
    end
end

function acAliencampsiteTab1:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acAliencampsiteVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.btnLab2=getlocal("sh_active_Tankjianianhua_btnLab",{5})
        self.shenheLb=getlocal("sh_aliencampsite_tip",{reward.name})
        self.logStr1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.logStr2=getlocal("sh_active_Tankjianianhua_btnLab",{5})
        self.tabStr={"","\n",getlocal("sh_ac_aliencampsite_tab1_info4"),"\n",getlocal("sh_ac_aliencampsite_tab1_info3",{reward.name}),"\n",getlocal("sh_ac_aliencampsite_tab1_info2",{reward.name}),"\n",getlocal("sh_ac_aliencampsite_tab1_info1",{reward.name})}

        local shenHedescLb=GetTTFLabel(self.shenheLb,25)
        local sy=140
        if(G_isIphone5() or G_isIphoneX())then
            sy=150
        end
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,sy))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,8)
    else
        self.btnLab1=getlocal("ac_aliencampsite_tab1_btn1",{1})
        self.btnLab2=getlocal("ac_aliencampsite_tab1_btn2",{10})
        self.logStr1=getlocal("ac_aliencampsite_tab1_btn1",{1})
        self.logStr2=getlocal("ac_aliencampsite_tab1_btn2",{10})
        self.shenheLb=""
        self.tabStr={"",getlocal("ac_aliencampsite_tab1_info3"),"\n",getlocal("ac_aliencampsite_tab1_info2"),"\n",getlocal("ac_aliencampsite_tab1_info1")}
    end
end

function acAliencampsiteTab1:fastTick()
end

function acAliencampsiteTab1:updateUI()
    self.isPlaying=false
    if self.oneTrainBtn and self.tenTrainBtn then
        if acAliencampsiteVoApi:isFree() then
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
        else
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
            if self.oneCostNode then
                self.oneCostNode:setVisible(true)
            end
            self.tenTrainBtn:setEnabled(true)
        end
    end
    
end

function acAliencampsiteTab1:dispose()
    G_removeFlickerPlist()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end