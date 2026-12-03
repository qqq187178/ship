acAliencampsiteTab1_v2=commonDialog:new()

function acAliencampsiteTab1_v2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    return nc
end 

function acAliencampsiteTab1_v2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initView()
    return self.bgLayer
end

function acAliencampsiteTab1_v2:initView()
    self:initShenHe()
    self:initMid()
    self:initInfo()
    self:initRewardShow()
    self:initTrainBtns()
    self:updateUI()
end

function acAliencampsiteTab1_v2:initMid()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg =CCSprite:create("public/aliencampsite_bkg_v2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)  
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setPosition(ccp(20,30))
    bkg:setScaleX(600/bkg:getContentSize().width)
    bkg:setScaleY((G_VisibleSizeHeight-190)/bkg:getContentSize().height)
    self.bgLayer:addChild(bkg)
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
    local recordBtn=GetButtonItem("aliencampsite_history_v2.png","aliencampsite_history_v2.png","aliencampsite_history_v2.png",rewardRecordsHandler,11,nil,nil)
    -- recordBtn:setScale(0.8)
    local recordMenu=CCMenu:createWithItem(recordBtn)
    recordMenu:setAnchorPoint(ccp(1,1))
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    recordMenu:setPosition(ccp(G_VisibleSizeWidth-65,G_VisibleSizeHeight-520))
    self.bgLayer:addChild(recordMenu,2)
    local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),20,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(recordBtn:getContentSize().width*recordBtn:getScale()/2,5)
    recordLb:setScale(1/recordBtn:getScale())
    recordBtn:addChild(recordLb)

    local centerY=G_is5x(450,350)
    local boxSp=CCSprite:createWithSpriteFrameName("aliencampsite_xxx_v2.png")
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition(G_VisibleSizeWidth*0.5,centerY)
    self.bgLayer:addChild(boxSp)
    self.boxSp=boxSp

    local moveUp = CCMoveBy:create(2,ccp(0,25))
    local moveDown = CCMoveBy:create(2,ccp(0,-25))
    local seq=CCSequence:createWithTwoActions(moveUp,moveDown)
    local repeatRotate = CCRepeatForever:create(seq)
    boxSp:runAction(repeatRotate)
end

function acAliencampsiteTab1_v2:initInfo()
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
    
    backSprie:setOpacity(0)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setScaleY(scale1)
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(backSprie)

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

    local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-40,60),getlocal("ac_aliencampsite_desc_tab1_v2"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setScaleY(scale2)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 35))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    menuItemDesc:setScaleY(scale2)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(backSprie:getContentSize().width - 50, backSprie:getContentSize().height - 35))
    backSprie:addChild(menuDesc,1)
end

function acAliencampsiteTab1_v2:initRewardShow()
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("aliencampsite_titleBkg_v2.png",CCRect(181,31,1,1),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,G_is5x(160,130)))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(30,G_VisibleSizeHeight-400-G_is5x(60,30)))
    self.bgLayer:addChild(backSprie)

    self.showList=FormatItem(acAliencampsiteVoApi:getAcVo().showList,nil,true)

    self.tv1H=G_is5x(95,70)
    self.tv1Len=SizeOfTable(self.showList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(backSprie:getContentSize().width-20,110),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(5,G_is5x(5,-25)))
    self.tv:setMaxDisToBottomOrTop(120)
    backSprie:addChild(self.tv,2)

    local awardLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),G_getLS(25,18))
    awardLb:setAnchorPoint(ccp(0.5,1))
    awardLb:setPosition(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height-10)
    awardLb:setColor(G_ColorYellowPro)
    backSprie:addChild(awardLb)
end

function acAliencampsiteTab1_v2:recordHandler()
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

function acAliencampsiteTab1_v2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tv1Len
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.tv1H+5,self.tv1H)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local award = self.showList[idx+1]
    local icon
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon=G_getItemIcon(award,self.tv1H-5,true,self.layerNum,checkTvScroll,self.tv)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,2)
    cell:addChild(icon)

    local numLabel=GetTTFLabel("x"..award.num,25)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(icon:getContentSize().width-25,0)
    cell:addChild(numLabel,10)
    -- numLabel:setScale(1)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acAliencampsiteTab1_v2:initTrainBtns()
    local vo=acAliencampsiteVoApi:getAcVo()
    local size=G_getLS(25,20)
    local strSize=G_getLS(25,20)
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

function acAliencampsiteTab1_v2:trainHandler(trainType)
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
        chouNum=10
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

              G_dadian2("ac_yxyd_v2_chou_"..chouNum,1)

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
    
    socketHelper:aliencampsite_pillage(freeNum,chouNum,callback)
end

function acAliencampsiteTab1_v2:startEffs(totalNum)
    local function xxxss()
        self:addForbidLayer()
        self:overEffs()
    end
    G_playBoomAction(self.boxSp,ccp(self.boxSp:getContentSize().width*0.5+20,self.boxSp:getContentSize().height*0.5-30),xxxss,0.5)
end

function acAliencampsiteTab1_v2:overEffs()
    
    self:removeForbidLayer()
    self:showReward()
end

function acAliencampsiteTab1_v2:showReward()
    if self.content and SizeOfTable(self.content)>0 then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
        acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),self.content,nil,true,self.layerNum+1,function()end,true,true,nil,true,nil,nil,nil,nil,nil,nil,nil,nil,nil,self.bottomStr)
    end
    -- G_showRewardTip(self.content,true,false,self.bottomStr)
end

function acAliencampsiteTab1_v2:addForbidLayer()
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

function acAliencampsiteTab1_v2:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999,0))
    end
end

function acAliencampsiteTab1_v2:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acAliencampsiteVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.btnLab2=getlocal("sh_active_Tankjianianhua_btnLab",{10})
        self.shenheLb=getlocal("sh_aliencampsite_tip_v2",{reward.name})
        self.logStr1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.logStr2=getlocal("sh_active_Tankjianianhua_btnLab",{10})
        self.tabStr={"","\n",getlocal("sh_ac_aliencampsite_tab1_info4_v2"),"\n",getlocal("sh_ac_aliencampsite_tab1_info3_v2",{reward.name}),"\n",getlocal("sh_ac_aliencampsite_tab1_info2_v2",{reward.name}),"\n",getlocal("sh_ac_aliencampsite_tab1_info1_v2",{reward.name})}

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
        self.btnLab1=getlocal("ac_aliencampsite_tab1_btn1_v2",{1})
        self.btnLab2=getlocal("ac_aliencampsite_tab1_btn2_v2",{10})
        self.logStr1=getlocal("ac_aliencampsite_tab1_btn1_v2",{1})
        self.logStr2=getlocal("ac_aliencampsite_tab1_btn2_v2",{10})
        self.shenheLb=""
        self.tabStr={"",getlocal("ac_aliencampsite_tab1_info3_v2"),"\n",getlocal("ac_aliencampsite_tab1_info2_v2"),"\n",getlocal("ac_aliencampsite_tab1_info1_v2")}
    end
end

function acAliencampsiteTab1_v2:updateUI()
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

function acAliencampsiteTab1_v2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end