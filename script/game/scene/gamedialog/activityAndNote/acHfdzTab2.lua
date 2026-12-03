acHfdzTab2 ={}
function acHfdzTab2:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.callFun=callFun
    return nc;

end

function acHfdzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHfdzTab2:updateUI()
    local acVo = acHfdzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            if self.tv then
              self.cellLen=SizeOfTable(acVo.arank)
              -- local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              -- self.tv:recoverToRecordPoint(recordPoint)
            end

            local vo=acHfdzVoApi:getAcVo()
            if self.curJFLb then
                self.curJFLb:setString(getlocal("ac_Hfdz_task_tab2_lb1",{vo.ascore,vo.currank}))

                self.btn1:setEnabled(true)
                self.btn2:setEnabled(true)
                self.statLb:setVisible(true)
                local tipStr=""
                if playerVoApi:getPlayerAid()==0 then
                    tipStr="ac_allianceshare_lab5"
                    self.btn1:setEnabled(false)
                    self.btn2:setEnabled(false)
                elseif acHfdzVoApi:acIsStop()==false then
                    tipStr="ac_Hfdz_task_tab2_lb7"
                    self.btn1:setEnabled(false)
                    self.btn2:setEnabled(false)
                else
                    if vo.ascore<vo.scoreLimit or vo.a1==1 then
                        self.btn1:setEnabled(false)
                    end
                    if vo.currank>10 or vo.a2==1 then
                        self.btn2:setEnabled(false)
                    end
                    self.statLb:setVisible(false)
                end
                self.statLb:setString(getlocal(tipStr))
            end
        end
    end
end

function acHfdzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acHfdzTab2:initTableView()
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    -- local bg=CCSprite:create("public/acHfdz.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- bg:setScaleY((G_VisibleSizeHeight-160-35)/bg:getContentSize().height)
    -- bg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160)
    -- bg:setAnchorPoint(ccp(0.5,1))
    -- self.bgLayer:addChild(bg)

    self:initTitle()

    local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg3.png")
    titleBkg2:setAnchorPoint(ccp(0.5,0.5))
    titleBkg2:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-355))
    self.bgLayer:addChild(titleBkg2)

    local cmSize=25
    if G_isLongLanguage()==true then
        cmSize=20
    end
    local vo=acHfdzVoApi:getAcVo()
    local curJFLb=GetTTFLabelWrap(getlocal("ac_Hfdz_task_tab2_lb1",{vo.ascore,vo.currank}),cmSize,CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    curJFLb:setAnchorPoint(ccp(0.5, 0.5))
    curJFLb:setColor(ccc3(254,246,206))
    curJFLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-355))
    self.bgLayer:addChild(curJFLb)
    self.curJFLb=curJFLb

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,150))
    backSprie:setPosition(ccp(30,curJFLb:getPositionY()-30))
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(backSprie)

    local lb1=GetTTFLabelWrap(getlocal("ac_Hfdz_task_tab2_lb2",{vo.scoreLimit}),cmSize,CCSizeMake(600,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lb1:setAnchorPoint(ccp(0, 1))
    lb1:setColor(ccc3(254,246,206))
    lb1:setPosition(ccp(30, backSprie:getContentSize().height-10))
    backSprie:addChild(lb1)

    for k2,v2 in pairs(FormatItem(vo.shareReward)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum)
      icon:setTouchPriority(-(self.layerNum-1)*20-6)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(20+(k2-1)*90,5)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
    end

    local function onClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.hfdz then
                acHfdzVoApi:updateData(sData.data.hfdz)
                local rdTb=sData.data.hfdz.reward
                FormatItem2(rdTb,true,true)
                self:updateUI()
            end
        end
        socketHelper:hfdz_scorereward(realSwitchSubTab)
    end

    local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,1,getlocal("ac_anniversary2_btn_get"),25)
    buyItem:setScale(0.9)
    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(backSprie:getContentSize().width-90,5))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    backSprie:addChild(buyBtn)
    self.btn1=buyItem

    local statLb=GetTTFLabel("",20)
    statLb:setAnchorPoint(ccp(1,0))
    statLb:setColor(G_ColorRed)
    statLb:setPosition(backSprie:getContentSize().width-10,90)
    backSprie:addChild(statLb)
    self.statLb=statLb

    --22222222
    local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg.png")
    titleBkg2:setAnchorPoint(ccp(0, 0.5))
    titleBkg2:setPosition(ccp(40, 60))
    self.bgLayer:addChild(titleBkg2)

    local lb2=GetTTFLabelWrap(getlocal("ac_Hfdz_task_tab2_lb3",{vo.scoreLimit}),cmSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lb2:setAnchorPoint(ccp(0, 0.5))
    lb2:setColor(ccc3(174,255,0))
    lb2:setPosition(ccp(50, titleBkg2:getPositionY()))
    self.bgLayer:addChild(lb2)

    local function onClick2(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.hfdz then
                acHfdzVoApi:updateData(sData.data.hfdz)
                local rdTb=sData.data.hfdz.reward
                FormatItem2(rdTb,true,true)
                self:updateUI()
            end
        end
        socketHelper:hfdz_rankReward(vo.currank,realSwitchSubTab)
    end

    local buyItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick2,1,getlocal("ac_anniversary2_btn_get"),25)
    buyItem2:setScale(0.8)
    buyItem2:setAnchorPoint(ccp(0.5,0.5))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(G_VisibleSizeWidth-110,lb2:getPositionY()))
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(buyBtn2)
    self.btn2=buyItem2

    local sy=backSprie:getPositionY()-backSprie:getContentSize().height-150

    local titleBkg3 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg.png")
    titleBkg3:setAnchorPoint(ccp(0.5, 0.5))
    titleBkg3:setPosition(ccp(G_VisibleSizeWidth*0.5, 100+sy+25))
    self.bgLayer:addChild(titleBkg3)

    local rank_desc_lb = GetTTFLabel(getlocal("mainRank"),24)
    rank_desc_lb:setAnchorPoint(ccp(0.5,0.5))
    rank_desc_lb:setPosition(ccp(G_VisibleSizeWidth*0.5, 100+sy+25))
    self.bgLayer:addChild(rank_desc_lb,3)

    self.cellLen=SizeOfTable(vo.arank)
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

function acHfdzTab2:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, 160))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("ac_wsjkh_time_lb3"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acHfdzVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.acEt-24*3600,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_Hfdz_desc2"),25,kCCTextAlignmentLeft)
    llb:setColor(ccc3(254,246,206))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_Hfdz_tab2_info3"),"\n",getlocal("ac_Hfdz_tab2_info2",{vo.scoreLimit}),"\n",getlocal("ac_Hfdz_tab2_info1",{vo.scoreLimit}),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acHfdzTab2:eventHandler(handler,fn,idx,cel)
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

    local cmSize=25
    if G_isLongLanguage()==true then
        cmSize=20
    end
    
    local vo=acHfdzVoApi:getAcVo()
    local cfg=vo.arank[idx+1]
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

    local nameLb=GetTTFLabel(cfg[2],cmSize)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(ccp(bkgW*0.3, rankLb:getPositionY()+5))
    backSprie:addChild(nameLb)

    local jifenLb=GetTTFLabel(getlocal("ac_Hfdz_task_tab2_lb5",{cfg[3]}),cmSize)
    jifenLb:setAnchorPoint(ccp(0.5, 1))
    jifenLb:setPosition(ccp(bkgW*0.7, rankLb:getPositionY()))
    backSprie:addChild(jifenLb)

    local rdLb=GetTTFLabel(getlocal("ac_Hfdz_task_tab2_lb6"),cmSize)
    rdLb:setAnchorPoint(ccp(0, 0.5))
    rdLb:setPosition(ccp(35, 70))
    backSprie:addChild(rdLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local rd=self:getRankRd(idx+1)
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(220+(k2-1)*90,20)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setScale(1/iconScale)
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

function acHfdzTab2:getRankRd(rankNum)
    local vo=acHfdzVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for k2,v2 in pairs(v) do
            if v2==rankNum then
                return vo.rank[k] or {}
            end
        end
    end
    return {}
end

