acHyhxTab1 ={}
function acHyhxTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acHyhxTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.isToday=acHyhxVoApi:isToday()
    self:initTableView()
    return self.bgLayer
end

function acHyhxTab1:initTableView()
    self:initTitle()
end

function acHyhxTab1:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    local vo = acHyhxVoApi:getAcVo()
    if vo then
      local timeStr=acHyhxVoApi:getTimeStr()
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_hyhx_tab1_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_hyhx_tab1_info3"),"\n",getlocal("ac_hyhx_tab1_info2"),"\n",getlocal("ac_hyhx_tab1_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    self.cellLen=SizeOfTable(vo.taskList)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-360),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-180))
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setPosition(ccp(9999,20))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg,30)
    maskBkg:setTouchPriority(-(self.layerNum-1)*20-15)
    maskBkg:setIsSallow(true)
    self.maskBkg=maskBkg

    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width*0.5,maskBkg:getContentSize().height*0.5))
    maskBkg:addChild(maskLb)

    self:updateUI()
end

function acHyhxTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,155)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cH=150
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(25, 25, 5, 5),function () end)
    bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH))
    bkg:setPosition(ccp(30,5))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(bkg)

    local cmSize=G_getLS(25,20)
    local vo=acHyhxVoApi:getAcVo()
    local cfg=vo.taskList[idx+1]
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    local maxProNum=cfg.num
    local curProNum=math.min(vo.tk[idx+1][3],maxProNum)
    local drawEdNum=vo.tk[idx+1][2]
    local maxDrawNum=cfg.limit
    local canDrawNum=vo.tk[idx+1][1]

    local titleLb=GetTTFLabelWrap(getlocal("activity_chunjiepansheng_"..cfg.type.."_title",{curProNum,maxProNum}),G_getLS(22,16),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(20,bkgH-30))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setColor(ccc3(101,227,254))
    bkg:addChild(titleLb)

    if maxDrawNum>0 then
        local drawLb = GetTTFLabel(getlocal("ac_hyhx_lab15",{maxDrawNum-drawEdNum,maxDrawNum}),G_getLS(22,16))
        drawLb:setAnchorPoint(ccp(0.5,0))
        drawLb:setPosition(bkg:getContentSize().width-100,85)
        bkg:addChild(drawLb)
    end

    local function drawHandler()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hyhx then
                acHyhxVoApi:updata(sData.data.hyhx) 
                FormatItem2(sData.data.hyhx.reward,true,true)
                self:updateUI()
            end
        end
        socketHelper:hyhx_treward(cfg.index,realSwitchSubTab)
    end

    local function gotoFun()
        G_goToDialog(cfg.type,self.layerNum,true)
    end

    local buyItem2
    if canDrawNum>0 then
        buyItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawHandler,1,getlocal("ac_redbagback_lb5",{canDrawNum}),25)
    else
        buyItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",gotoFun,1,getlocal("ac_lighttower_tab1_btn2"),25)
    end
    buyItem2:setScale(0.85)
    buyItem2:setAnchorPoint(ccp(0.5,0))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(bkg:getContentSize().width-100,20))
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(buyBtn2)

    if maxDrawNum-drawEdNum<1 and maxDrawNum>0 then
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

function acHyhxTab1:tick()
    if self.isToday~=acHyhxVoApi:isToday() then
        self.isToday=acHyhxVoApi:isToday()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if self and self.bgLayer and ret==true and sData.data.hyhx then
                acHyhxVoApi:updata(sData.data.hyhx)
                self:updateUI()
            end
        end
        socketHelper:hyhx_refresh(realSwitchSubTab)
    end
end

function acHyhxTab1:updateUI()
    local vo = acHyhxVoApi:getAcVo()

    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local isStop=acHyhxVoApi:isOver()
        if isStop==true then
            self.maskBkg:setPosition(ccp(0,20))
        else
            self.maskBkg:setPosition(ccp(9999,20))
        end
    end
end

function acHyhxTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
