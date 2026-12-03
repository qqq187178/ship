acJhsrTab2 = commonDialog:new()

function acJhsrTab2:new(gotoTab1Fun)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    
    self.gotoTab1Fun=gotoTab1Fun
    return nc
end

function acJhsrTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acJhsrTab2:initTableView()
    local vo = acJhsrVoApi:getAcVo()
    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprite:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,109))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(160 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel").."\n"..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 190))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65+40), getlocal("ac_jhsr_desc2"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275-40))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("ac_jhsr_tb2_info3"), " ", getlocal("ac_jhsr_tb2_info2"), " ", getlocal("ac_jhsr_tb2_info1")}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 55, G_VisibleSizeHeight - 173 - 20 - 10))
    self.bgLayer:addChild(menuDesc, 1)

    local topBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    topBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,150))
    topBkg:setPosition(ccp(30,G_VisibleSizeHeight-335))
    topBkg:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(topBkg)

    local titckSp=CCSprite:createWithSpriteFrameName("acjhsr_tick.png")
    titckSp:setAnchorPoint(ccp(0,0.5))
    titckSp:setPosition(20,topBkg:getContentSize().height*0.5+10)
    topBkg:addChild(titckSp)

    local titleLb=GetTTFLabelWrap(getlocal("ac_jhsr_lb1"),G_getLS(22,18),CCSizeMake(430,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(335,topBkg:getContentSize().height*0.5+10))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    topBkg:addChild(titleLb)

    self.tvLen=#vo.taskList
    self.tvH=150
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,topBkg:getPositionY()-topBkg:getContentSize().height-50),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(0,35))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)

    self:updateUI()
end

function acJhsrTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cH=self.tvH
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH-5))
    bkg:setPosition(ccp(30,5))
    bkg:setAnchorPoint(ccp(0,0))
    cell:addChild(bkg)

    local cmSize=G_getLS(25,20)
    local vo=acJhsrVoApi:getAcVo()
    local cfg=vo.taskList[idx+1]
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    local taskIdx=idx+3--任务里面前两个不显示，但是服务器有传，过滤掉
    local curProNum=vo.task[taskIdx][1]
    local maxProNum=cfg.num
    local curLimitNum=vo.task[taskIdx][2]
    local maxLimitNum=cfg.limit
    local canDrawNum=math.min(math.floor(curProNum/maxProNum), maxLimitNum)-curLimitNum
    local showCurPorNum=vo.task[taskIdx][1]%cfg.num
    if curLimitNum>=maxLimitNum then
        showCurPorNum=maxProNum
        curLimitNum=maxLimitNum
    end

    local titleStr="activity_chunjiepansheng_"..cfg.type.."_title"
    local parm={showCurPorNum,maxProNum}
    if cfg.type=="pe" then
        parm={FormatNumber(showCurPorNum),FormatNumber(maxProNum)}
    elseif cfg.type=="gb" then
        titleStr="activity_fqdzz_list_gb"
    end
    local titleLb=GetTTFLabelWrap(getlocal(titleStr,parm),G_getLS(22,16),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(20,bkgH-30))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setColor(ccc3(101,227,254))
    bkg:addChild(titleLb)

    local getLb=GetTTFLabel(getlocal("ac_oneshot_lb1",{curLimitNum,maxLimitNum}),G_getLS(20,16))
    getLb:setAnchorPoint(ccp(0.5,0))
    getLb:setPosition(bkg:getContentSize().width-100,bkgH*0.5+10)
    bkg:addChild(getLb)

    local function drawHandler()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jhsr then
                acJhsrVoApi:updata(sData.data.jhsr) 
                FormatItem2(sData.data.jhsr.r,true,true)
                self:updateUI()
                G_dadian2("ac_jhsr_lq_"..taskIdx,1)
            end
        end
        socketHelper:jhsr_reward(taskIdx,realSwitchSubTab)
    end

    local function gotoFun()
        if cfg.type=="xf2" then
            self.gotoTab1Fun()
        else
            G_goToDialog(cfg.type,self.layerNum,true)
        end
    end

    local buyItem2
    if canDrawNum>0 and curLimitNum<maxLimitNum then
        buyItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawHandler,1,getlocal("ac_allianceshare_lab4",{canDrawNum}),25)
    else
        buyItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",gotoFun,1,getlocal("ac_lighttower_tab1_btn2"),25)
    end
    buyItem2:setScale(0.85)
    buyItem2:setAnchorPoint(ccp(0.5,0))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(getLb:getPositionX(),20))
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(buyBtn2)

    if curLimitNum>=maxLimitNum then
        getLb:setColor(G_ColorRed)
        buyItem2:setEnabled(false)
    end

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local rd=cfg.r
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(20+(k2-1)*90,10)
      bkg:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,0)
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


function acJhsrTab2:updateUI()
    if self and self.bgLayer then
        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acJhsrTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
