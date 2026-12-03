acCollectTab1=commonDialog:new()

function acCollectTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_addFlickerPlist()
    return nc
end 

function acCollectTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    -- self.isPlaying=false
    self.posTb={ccp(66.5,261.5),ccp(202.5,328.5),ccp(140.5,173.5),ccp(261.5,225.5),ccp(353.5,283.5),ccp(542.5,229.5),ccp(428.5,166.5),ccp(485.5,321.5)}
    for k,v in pairs(self.posTb) do
        v.y=v.y-20
    end
    self:initView()
    return self.bgLayer
end

function acCollectTab1:initView()
    self.posY=G_VisibleSizeHeight - 160
    self:initShenHe()
    self:initMid()
    self:initInfo()
    self:initRewardShow()
    self:initTrainBtns()
    self:updataShenHe()
    self:updateUI()
end

function acCollectTab1:initMid()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create("public/acCollectBkg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2,140))
    self.bgLayer:addChild(backSprie)
    self.bkgSp=backSprie

    local paoSp=CCSprite:createWithSpriteFrameName("acCollect_pao1.png")
    paoSp:setAnchorPoint(ccp(0.5,0))
    paoSp:setOpacity(0)
    paoSp:setPosition(ccp(backSprie:getContentSize().width*0.5,0))
    backSprie:addChild(paoSp,10)
    self.paoSp=paoSp

    local paoSp1=CCSprite:createWithSpriteFrameName("acCollect_pao1.png")
    paoSp1:setAnchorPoint(ccp(0.5,0))
    paoSp1:setPosition(ccp(paoSp:getContentSize().width*0.5,0))
    paoSp:addChild(paoSp1,3)

    local paoSp2=CCSprite:createWithSpriteFrameName("acCollect_pao2.png")
    paoSp2:setAnchorPoint(ccp(0.5,0))
    paoSp2:setPosition(ccp(paoSp:getContentSize().width*0.5,paoSp:getContentSize().height-10))
    paoSp:addChild(paoSp2,2)
    self.paoSp2=paoSp2

    local fireSp=CCSprite:createWithSpriteFrameName("acCollect_fire.png")
    fireSp:setAnchorPoint(ccp(0.5,0))
    paoSp:addChild(fireSp,1)
    self.fireSp=fireSp

    self.boxSpTb={}
    for i=1,8 do
        local boxSp=acCollectBox:new()
        boxSp:init(backSprie,self.posTb[i],self.layerNum)
        boxSp:addFuDongEff()
        self.boxSpTb[i]=boxSp
    end

end

function acCollectTab1:initInfo()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, self.posY))
    self.bgLayer:addChild(backSprie)

    self.posY=backSprie:getPositionY()-backSprie:getContentSize().height

    -- local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    -- lineSp:setScale(backSprie:getContentSize().width/lineSp:getContentSize().width)
    -- lineSp:setPosition(ccp(backSprie:getContentSize().width/2,0))
    -- backSprie:addChild(lineSp)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acCollectVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_collect_desc_tab1"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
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
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)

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
    local recordBtn=GetButtonItem("acCollect_history.png","acCollect_history.png","acCollect_history.png",rewardRecordsHandler,11,nil,nil)
    recordBtn:setScale(0.6)
    local recordMenu=CCMenu:createWithItem(recordBtn)
    recordMenu:setAnchorPoint(ccp(0,1))
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    recordMenu:setPosition(ccp(60,G_VisibleSizeHeight-470))
    self.bgLayer:addChild(recordMenu)
    local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),20,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(recordBtn:getContentSize().width*recordBtn:getScale()/2+10,5)
    recordLb:setScale(1/recordBtn:getScale())
    recordBtn:addChild(recordLb)
end

function acCollectTab1:initRewardShow()
    local awardLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),25)
    awardLb:setAnchorPoint(ccp(0.5,1))
    awardLb:setPosition(ccp(G_VisibleSizeWidth*0.5,self.posY))
    awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-70,100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(35,awardLb:getPositionY()-130))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,100))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(self.tv:getPositionX()-5,self.tv:getPositionY()))
    self.bgLayer:addChild(backSprie)

    local acVo = acCollectVoApi:getAcVo()
    local tNum=acVo.curSJ
    local collectLb=GetTTFLabel(getlocal("ac_collect_tab2_tips",{tNum}),25)
    collectLb:setAnchorPoint(ccp(1,1))
    collectLb:setPosition(ccp(G_VisibleSizeWidth-30,backSprie:getPositionY()-10))
    collectLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(collectLb)
    self.collectLb=collectLb
end

function acCollectTab1:recordHandler()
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
                    desc=self.logStr1
                  else
                    desc=self.logStr2
                  end
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                end
                  for m,n in pairs(v[2]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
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
    socketHelper:collect_getReportLogd(callback)
end

function acCollectTab1:eventHandler(handler,fn,idx,cel)
  local showList=FormatItem(acCollectVoApi:getAcVo().showList,nil,true)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(showList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(80,90)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local flashNum=acCollectVoApi:getAcVo().flickTb[idx+1]
    local award = showList[idx+1]
    local icon,iconScale
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,80,true,self.layerNum,checkTvScroll)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,0)
    cell:addChild(icon)
    G_addRectFlicker2(icon,1/iconScale,1/iconScale,flashNum,"b",nil,10)

    local numLabel=GetTTFLabelWrap("x"..FormatNumber(award.num),20/iconScale,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(icon:getContentSize().width-10,5)
    icon:addChild(numLabel,1)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acCollectTab1:initTrainBtns()
    local vo=acCollectVoApi:getAcVo()
    local size=25
    local addY=0
    if base.harmonyversion==1 then
        size=20
        addY=10
    end
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage() ~="tw" then
        size=size-4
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
    self.oneTrainMenu=oneTrainMenu

    local oneCostNode=CCNode:create()
    oneCostNode:setAnchorPoint(ccp(0.5,0))
    oneTrainBtn:addChild(oneCostNode)
    self.oneCostNode=oneCostNode
    local oneCostLb=GetTTFLabel(vo.cost1,25)
    oneCostLb:setAnchorPoint(ccp(0,0))
    oneCostLb:setColor(G_ColorYellowPro)
    oneCostNode:addChild(oneCostLb)
    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0))
    oneCostNode:addChild(oneGemsSp)
    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
    oneCostLb:setPosition(ccp(0,0))
    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width,0))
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
    self.tenTrainMenu=tenTrainMenu

    local tenCostNode=CCNode:create()
    tenCostNode:setAnchorPoint(ccp(0.5,0))
    tenTrainBtn:addChild(tenCostNode)
    local tenCostLb=GetTTFLabel(vo.cost2,25)
    tenCostLb:setAnchorPoint(ccp(0,0))
    tenCostLb:setColor(G_ColorYellowPro)
    tenCostNode:addChild(tenCostLb)
    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0))
    tenCostNode:addChild(tenGemsSp)
    local lbWidth=tenCostLb:getContentSize().width+tenGemsSp:getContentSize().width
    tenCostNode:setContentSize(CCSizeMake(lbWidth,1))
    tenCostLb:setPosition(ccp(0,0))
    tenGemsSp:setPosition(ccp(tenCostLb:getContentSize().width,0))
    tenCostNode:setPosition(ccp(tenTrainBtn:getContentSize().width/2,tenTrainBtn:getContentSize().height))
end

function acCollectTab1:trainHandler(trainType)
    local cost
    local vo=acCollectVoApi:getAcVo()
    local isFree=acCollectVoApi:isFree()
    if tonumber(trainType)==1 then
        cost=vo.cost1
    elseif tonumber(trainType)==2 then
        cost=vo.cost2
    end
    if playerVoApi:getGems()<cost and isFree==false then
        GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
        return
    end
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then 
              local content={}
              local msgContent={}
              local heroExistStr=""

              if isFree==false then
                local playerGem=playerVoApi:getGems()
                playerGem=playerGem - cost
                playerVoApi:setGems(playerGem)
              end

              if base.harmonyversion==1 and sData.data.collect and sData.data.collect.hReward then
                  local rd=FormatItem(sData.data.collect.hReward[1])[1]
                  -- table.insert(content,rd)
                  table.insert(content,{award=rd})
                  G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
              end

              local vo=acCollectVoApi:getAcVo()
              self.curSJ=vo.curSJ
                if sData.data.collect then
                    acCollectVoApi:updata(sData.data.collect)
                end
                self.curSJ=(self.curSJ-vo.curSJ)*-1

              local getIdxTb={}
              local rewardTb1=sData.data.collect.reward1
              local rewardTb2=sData.data.collect.reward2
              if rewardTb1 and rewardTb2 then
                  for k,v in pairs(rewardTb2) do
                    if v==1 then
                        local awardTb=FormatItem(rewardTb1[k]) or {}
                        -- local awardTb=FormatItem({p={p88=1,index=1}})
                        local reward=awardTb[1]
                        -- table.insert(content,reward)
                        table.insert(content,{award=reward})
                        G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
                        table.insert(getIdxTb,k)
                    end
              end

                if isFree==true then      
                    local vo=acCollectVoApi:getAcVo()
                    if vo and vo.t then
                        vo.t=G_getWeeTs(base.serverTime)
                    end
                end    
                  
                  self.content=content
                  self.allReward=rewardTb1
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
                  self.idxTb=G_clone(getIdxTb)
                  self.showIdxTb=G_clone(showIdxTb)
                  self:startEffs(getIdxTb,showIdxTb,true)
              end
        else
            self:removeForbidLayer()
        end
    end
    local chouNum=1
    if trainType==2 then
        chouNum=5
    end
    local freeNum=0
    if isFree==true then
        freeNum=1
    end
    self:addForbidLayer()
    socketHelper:collect_getreward(freeNum,chouNum,callback)
end


function acCollectTab1:addForbidLayer()
    local function touch()
        if self.idxTb and SizeOfTable(self.idxTb)>0 then
        else
            do return end
        end

        for k,v in pairs(self.boxSpTb) do
            v:clean()
        end
        self:overEffs()
        for k,v in pairs(self.idxTb) do
            self:showAwardEff(self.idxTb[k],self.showIdxTb[k],function()end)
        end
        self:showAllAwardEff()
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    else
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    end
end

function acCollectTab1:showAwardEff(idx,showIdx,callFun)
    self.boxSpTb[showIdx]:showAward(self.allReward[idx],callFun)
end

function acCollectTab1:showAllAwardEff()
    for k,v in pairs(self.boxSpTb) do
        v:showAward2(self.allReward[k])
    end
end

function acCollectTab1:startEffs(idxTb,showIdxTb,isClean)
    if isClean then
        for k,v in pairs(self.boxSpTb) do
            v:clean()
        end
    end

    if SizeOfTable(idxTb)>0 then
        -- self.isPlaying=true
        -- self:removeBoxSpEff()

        local function callFun()
            local function callFun3()
                self:showAllAwardEff()
                self:overEffs()
            end
            self.fireSp:setPosition(ccp(self.paoSp:getContentSize().width*0.5,self.paoSp:getContentSize().height))
            self.fireSp:setVisible(false) 
            if SizeOfTable(idxTb)>1 then
                self:showAwardEff(idxTb[1],showIdxTb[1],function()end)
            else
                self:showAwardEff(idxTb[1],showIdxTb[1],callFun3)
            end
            table.remove(idxTb,1)
            table.remove(showIdxTb,1)
            if SizeOfTable(idxTb)>0 then
                self:startEffs(idxTb,showIdxTb,false)
            end
        end
        local acCallFunc = CCCallFunc:create(callFun)

        local dealyTime=0.5
        local paoSp2PosY=self.paoSp2:getPositionY()
        --移动到制定位置
        local endX=self.posTb[showIdxTb[1]].x
        local mvTo=CCMoveTo:create(dealyTime,ccp(endX,self.paoSp:getPositionY()))
        local acArr=CCArray:create()
        acArr:addObject(mvTo)
        local seq=CCSequence:create(acArr)
        self.paoSp:runAction(seq)
        --炮管收缩
        local acDelay2 = CCDelayTime:create(dealyTime)
        local mvTo2=CCMoveTo:create(0.02,ccp(self.paoSp2:getPositionX(),paoSp2PosY-10))
        local acArr2=CCArray:create()
        acArr2:addObject(acDelay2)
        acArr2:addObject(mvTo2)
        local seq2=CCSequence:create(acArr2)
        self.paoSp2:runAction(seq2)
        dealyTime=dealyTime+0.2
        --火力输出
        local function callFun2()
            self.fireSp:setVisible(true)
        end
        local acCallFunc2 = CCCallFunc:create(callFun2)
        local acDelay4 = CCDelayTime:create(dealyTime)
        local mvTo4=CCMoveTo:create(0.2,ccp(self.fireSp:getPositionX(),self.posTb[showIdxTb[1]].y))
        local acArr4=CCArray:create()
        acArr4:addObject(acDelay4)
        acArr4:addObject(acCallFunc2)
        acArr4:addObject(mvTo4)
        acArr4:addObject(acCallFunc)
        local seq4=CCSequence:create(acArr4)
        self.fireSp:runAction(seq4)
        --炮管伸出
        local acDelay3 = CCDelayTime:create(dealyTime)
        local mvTo3=CCMoveTo:create(0.02,ccp(self.paoSp2:getPositionX(),paoSp2PosY))
        local acArr3=CCArray:create()
        acArr3:addObject(acDelay3)
        acArr3:addObject(mvTo3)
        local seq3=CCSequence:create(acArr3)
        self.paoSp2:runAction(seq3)
    end
end

function acCollectTab1:overEffs()
    self.paoSp:stopAllActions()
    self.paoSp2:stopAllActions()
    self.fireSp:stopAllActions()

    -- self.isPlaying=false
    self:removeForbidLayer()
    self:updateUI()
    self:showAward(self.content)
end

function acCollectTab1:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999,0))
    end
end

function acCollectTab1:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acCollectVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.btnLab2=getlocal("sh_active_Tankjianianhua_btnLab",{5})
        self.shenheLb=getlocal("sh_collect_tip",{reward.name})
        self.logStr1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.logStr2=getlocal("sh_active_Tankjianianhua_btnLab",{5})
        self.tabStr={"",getlocal("sh_ac_collect_tab1_info5"),"\n",getlocal("sh_ac_collect_tab1_info4"),"\n",getlocal("sh_ac_collect_tab1_info3",{reward.name}),"\n",getlocal("sh_ac_collect_tab1_info2",{reward.name}),"\n",getlocal("sh_ac_collect_tab1_info1",{reward.name})}
       
        local shenHedescLb=GetTTFLabelWrap(self.shenheLb,25,CCSize(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        shenHedescLb:setAnchorPoint(ccp(0,0))
        shenHedescLb:setPosition(ccp(25,60))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb)
    else
        self.btnLab1=getlocal("ac_collect_tab1_btn1")
        self.btnLab2=getlocal("ac_collect_tab1_btn2")
        self.logStr1=getlocal("ac_collect_tab1_btn1")
        self.logStr2=getlocal("ac_collect_tab1_btn2")
        self.shenheLb=""
        self.tabStr={"",getlocal("ac_collect_tab1_info4"),"\n",getlocal("ac_collect_tab1_info3"),"\n",getlocal("ac_collect_tab1_info2"),"\n",getlocal("ac_collect_tab1_info1")}
    end
end

function acCollectTab1:updataShenHe()
    if base.harmonyversion==1 then
        self.oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
        self.tenTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.8,35))
    else
        self.oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.25,35))
        self.tenTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.75,35))
    end    
end

function acCollectTab1:tick()
    if acCollectVoApi:isToday()==false then
        if self.oneTrainBtn and self.tenTrainBtn then
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
            local vo=acCollectVoApi:getAcVo()
            if vo and vo.t then
                vo.t=G_getWeeTs(base.serverTime)
            end
        end
    end
end

function acCollectTab1:updateUI()
    local acVo = acCollectVoApi:getAcVo()
    local tNum=acVo.curSJ
    self.collectLb:setString(getlocal("ac_collect_tab2_tips",{tNum}))

    if self.oneTrainBtn and self.tenTrainBtn then
        if acCollectVoApi:isToday()==false then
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

    self.paoSp:setPosition(ccp(self.bkgSp:getContentSize().width*0.5,0))
    self.paoSp2:setPosition(ccp(self.paoSp:getContentSize().width*0.5,self.paoSp:getContentSize().height-10))
    self.fireSp:setPosition(ccp(self.paoSp:getContentSize().width*0.5,self.paoSp:getContentSize().height))
    self.fireSp:setVisible(false)
end

function acCollectTab1:showAward(item)
    local tips=getlocal("ac_collect_tab1_tips",{self.curSJ})
    -- G_showRewardTip(item,true,nil,tips)

    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),item,nil,true,self.layerNum+1,nil,true,true,nil,true,nil,nil,nil,nil,nil,nil,nil,nil,nil,tips)
end

function acCollectTab1:dispose()
    G_removeFlickerPlist()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end