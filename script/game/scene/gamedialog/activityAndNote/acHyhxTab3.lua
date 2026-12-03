acHyhxTab3 ={}
function acHyhxTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acHyhxTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.tickNum=0
    self:initTableView()
    return self.bgLayer
end

function acHyhxTab3:initTableView()
    self:initTitle()
end

function acHyhxTab3:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("ac_jtzg_lab4"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    local vo = acHyhxVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.acEt-24*3600,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_hyhx_tab3_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local rewardTip = self:getRankRewardStr()
        local tabStr={"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("ac_hyhx_tab3_info3"),"",getlocal("ac_hyhx_tab3_info2"),"",getlocal("ac_hyhx_tab3_info1",{vo.rLimit})}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(20,16))
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    -------
    local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg3.png")
    titleBkg2:setAnchorPoint(ccp(0.5,0.5))
    titleBkg2:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-355))
    self.bgLayer:addChild(titleBkg2)

    local cmSize=G_getLS(25,20)
    local vo=acHyhxVoApi:getAcVo()
    local curJFLb=GetTTFLabelWrap("",cmSize,CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    curJFLb:setAnchorPoint(ccp(0.5, 0.5))
    curJFLb:setColor(ccc3(254,246,206))
    curJFLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-355))
    self.bgLayer:addChild(curJFLb)
    self.curJFLb=curJFLb

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(25, 25, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,80))
    backSprie:setPosition(ccp(30,curJFLb:getPositionY()-30))
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(backSprie)

    local lb1=GetTTFLabelWrap(getlocal("ac_hyhx_lab1",{vo.rLimit}),cmSize,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lb1:setAnchorPoint(ccp(0, 1))
    lb1:setColor(ccc3(254,246,206))
    lb1:setPosition(ccp(10, backSprie:getContentSize().height-10))
    backSprie:addChild(lb1)

    local function onClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.hyhx then
                if vo.rt2>0 and tonumber(allianceVoApi:getSelfAlliance().role)==2 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jtzg_lab9"),30)
                end
                acHyhxVoApi:updata(sData.data.hyhx)
                FormatItem2(sData.data.hyhx.reward,true,true)
                self:updateUI()
            end
        end
        socketHelper:hyhx_rankingReward(vo.currank,realSwitchSubTab)
    end

    local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,1,getlocal("ac_anniversary2_btn_get"),25)
    buyItem:setScale(0.9)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(backSprie:getContentSize().width-10,10))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    backSprie:addChild(buyBtn)
    self.btn1=buyItem

    local statLb=GetTTFLabel("",20)
    statLb:setAnchorPoint(ccp(0,0))
    statLb:setColor(G_ColorRed)
    statLb:setPosition(10,10)
    backSprie:addChild(statLb)
    self.statLb=statLb

    --22222222
    local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg.png")
    titleBkg2:setAnchorPoint(ccp(0, 0.5))
    titleBkg2:setPosition(ccp(40, 60))
    self.bgLayer:addChild(titleBkg2)

    local lb2=GetTTFLabelWrap(getlocal("ac_zjdz_tab2_lb3"),cmSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lb2:setAnchorPoint(ccp(0, 0.5))
    -- lb2:setColor(ccc3(174,255,0))
    lb2:setPosition(ccp(50, titleBkg2:getPositionY()))
    self.bgLayer:addChild(lb2)

    local function onClick2(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.hyhx then
                acHyhxVoApi:updata(sData.data.hyhx)
                self:updateUI()
            end
        end
        self.tickNum=0
        socketHelper:hyhx_rankingList(playerVoApi:getPlayerAid() or 0,realSwitchSubTab)
    end

    local buyItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick2,1,getlocal("activity_nationalDay_tab1_centerBtnLab"),25)
    buyItem2:setScale(0.8)
    buyItem2:setAnchorPoint(ccp(0.5,0.5))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(G_VisibleSizeWidth-110,lb2:getPositionY()))
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(buyBtn2)
    self.btn2=buyItem2
    self.btn2:setEnabled(false)

    local sy=backSprie:getPositionY()-backSprie:getContentSize().height-150

    local titleBkg3 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg.png")
    titleBkg3:setAnchorPoint(ccp(0.5, 0.5))
    titleBkg3:setPosition(ccp(G_VisibleSizeWidth*0.5, 100+sy+25))
    self.bgLayer:addChild(titleBkg3)

    local rank_desc_lb = GetTTFLabel(getlocal("mainRank"),24)
    rank_desc_lb:setAnchorPoint(ccp(0.5,0.5))
    rank_desc_lb:setPosition(ccp(G_VisibleSizeWidth*0.5, 100+sy+25))
    self.bgLayer:addChild(rank_desc_lb,3)

    self.cellLen=SizeOfTable(vo.rankingList or {})
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,sy),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,100))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)

    self:updateUI()
end

function acHyhxTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,160)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cH=150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH))
    backSprie:setPosition(ccp(30,5))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(backSprie)

    local cmSize=G_getLS(25,20)
    local vo=acHyhxVoApi:getAcVo()
    local cfg=vo.rankingList[idx+1]
    local bkgW=backSprie:getContentSize().width

    if (idx+1)<=3 then
        local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_rank_"..(idx+1)..".png")
        titleBkg2:setAnchorPoint(ccp(0, 1))
        titleBkg2:setPosition(ccp(0, backSprie:getContentSize().height-2))
        backSprie:addChild(titleBkg2)
    end

    local rankLb=GetTTFLabel(idx+1,cmSize)
    rankLb:setAnchorPoint(ccp(0.5, 1))
    rankLb:setPosition(ccp(30, cH-10))
    backSprie:addChild(rankLb)

    local nameLb=GetTTFLabel(cfg[4]..getlocal("ac_zjdz_lab5",{cfg[1]}),cmSize)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(ccp(bkgW*0.3, rankLb:getPositionY()+5))
    backSprie:addChild(nameLb)

    local jifenLb=GetTTFLabel(getlocal("ac_hyhx_lab2",{cfg[3]}),cmSize)
    jifenLb:setAnchorPoint(ccp(0.5, 1))
    jifenLb:setPosition(ccp(bkgW*0.7, rankLb:getPositionY()))
    backSprie:addChild(jifenLb)

    local rdLb=GetTTFLabel(getlocal("ac_jtzg_lab6"),20)
    rdLb:setAnchorPoint(ccp(0, 0.5))
    rdLb:setPosition(ccp(120, 80))
    backSprie:addChild(rdLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local iconW=50
    local rd=self:getRankRd(idx+1)
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(50+(k2-1)*(iconW+10),10)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale*0.5)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
    end

    local rdLb2=GetTTFLabel(getlocal("ac_jtzg_lab7"),20)
    rdLb2:setAnchorPoint(ccp(0, 0.5))
    rdLb2:setPosition(ccp(400, 80))
    backSprie:addChild(rdLb2)

    local rd=self:getRankRd2(idx+1)
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(380+(k2-1)*(iconW+10),10)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale*0.5)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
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

function acHyhxTab3:getRankRewardStr()
    local vo=acHyhxVoApi:getAcVo()
    local rewardStr = ""
    for k,v in pairs(vo.section) do
        local str
        local awardStr=""
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(vo.rank[k])
        for k1,v1 in pairs(award) do
            local nameStr=v1.name
            if k1==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v1.num
            else
                awardStr = awardStr..nameStr .. " x" .. v1.num .. ","
            end
        end
        awardStr=awardStr.."\n"..getlocal("ac_jtzg_lab12")
        local award2 = FormatItem(vo.trank[k])
        for k2,v2 in pairs(award2) do
            local nameStr=v2.name
            if k2==SizeOfTable(award2) then
                awardStr = awardStr..nameStr .. " x" .. v2.num
            else
                awardStr = awardStr..nameStr .. " x" .. v2.num .. ","
            end
        end
        if rank1 == rank2 then
            str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
        else
            str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
        end
        rewardStr=rewardStr..str.."\n\n"
    end
    rewardStr=rewardStr.."\n\n"
    return rewardStr
end

function acHyhxTab3:getRankRd(rankNum)
    local vo=acHyhxVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.rank[k] or {}
            end
        end
    end
    return {}
end

function acHyhxTab3:getRankRd2(rankNum)
    local vo=acHyhxVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.trank[k] or {}
            end
        end
    end
    return {}
end

function acHyhxTab3:updateUI()
    local vo=acHyhxVoApi:getAcVo()

    if self.tv then
      self.cellLen=SizeOfTable(vo.rankingList or {})
      self.tv:reloadData()
    end

    if self.curJFLb then
        self.curJFLb:setString(getlocal("ac_hyhx_lab3",{vo.steps,vo.currank}))

        self.btn1:setEnabled(true)
        self.btn2:setEnabled(true)
        self.statLb:setVisible(true)
        local tipStr=""
        if playerVoApi:getPlayerAid()==0 then
            tipStr="ac_allianceshare_lab5"
            self.btn1:setEnabled(false)
            self.btn2:setEnabled(false)
        elseif acHyhxVoApi:isOver()==false then
            tipStr="ac_Hfdz_task_tab2_lb7"
            self.btn1:setEnabled(false)
            self.btn2:setEnabled(false)
        elseif vo.steps<vo.rLimit then
            tipStr="dimensionalWar_out_of_rank"
            self.btn1:setEnabled(false)
        elseif vo.rt1>=vo.rGetLimit and vo.rt2==1 then
            tipStr="ac_jtzg_lab13"
            self.btn1:setEnabled(false)
        elseif vo.r==1 then
            tipStr="ac_anniversary2_btn_got"
            self.btn1:setEnabled(false)
        else
            self.statLb:setVisible(false)
        end
        self.statLb:setString(getlocal(tipStr))
    end
end

function acHyhxTab3:tick()
    if acHyhxVoApi:acIsStop()==false then
        self.tickNum=self.tickNum+1
        if self.tickNum>5 then
            self.btn2:setEnabled(true)
        else
            self.btn2:setEnabled(false)
        end
    else
        self.btn2:setEnabled(false)
    end
end

function acHyhxTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
