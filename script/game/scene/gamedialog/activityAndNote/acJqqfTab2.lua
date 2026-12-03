acJqqfTab2 ={}
function acJqqfTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acJqqfTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJqqfTab2:initTableView()
    self:initTitle()
end

function acJqqfTab2:initTitle()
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
    local vo = acJqqfVoApi:getAcVo()
    if vo then
      local timeStr=acJqqfVoApi:getTimeStr()
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_jqqf_tab2_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_jqqf_tab2_info2"),"\n",getlocal("ac_jqqf_tab2_info1")}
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

    self.cellLen=SizeOfTable(vo.giftList)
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

    self:updateUI()
end

function acJqqfTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,155)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local vo=acJqqfVoApi:getAcVo()
    local cH=150
    local bkg
    if vo and vo.appear and vo.appear > 1 then
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("acjjqf_list_bg.png",CCRect(12, 12, 96, 96),function () end)
    else
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(25, 25, 5, 5),function () end)
    end
    bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH))
    bkg:setPosition(ccp(30,5))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(bkg)

    local cmSize=G_getLS(25,20)
    local cfg=vo.giftList[idx+1]
    local cfg_next=vo.giftList[idx+2]
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    local maxDrawNum=cfg.limit
    local drawEdNum=vo.ch[idx+1][2]
    local canDrawNum=vo.ch[idx+1][1]

    local pIdx=idx+1>5 and 5 or idx+1
    local titleBkgPic = "acxscz_t"..pIdx..".png"
    local bkgX,bkgY = 0,bkgH-5
    local titleLbX,titleLbAddY = 5,3
    if vo and vo.appear and vo.appear > 1 then
        titleBkgPic = "acjjqf_titleBg_"..pIdx..".png"
        bkgX = 4
        bkgY = bkgH-4
        titleLbX = 8
        titleLbAddY = 0
    end
    local titleBkg = LuaCCSprite:createWithSpriteFrameName(titleBkgPic,function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(bkgX,bkgY)
    bkg:addChild(titleBkg)

    local titleStr=""
    if cfg_next then
        titleStr=getlocal("ac_xscz_lb1",{cfg.rechargeNum,cfg_next.rechargeNum-1})
    else
        titleStr=getlocal("ac_xscz_lb2",{cfg.rechargeNum})
    end
    
    local titleLb = GetTTFLabel(titleStr,G_getLS(25,20))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(titleLbX, titleBkg:getContentSize().height*0.5+titleLbAddY))
    titleBkg:addChild(titleLb)

    local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    iconGold:setAnchorPoint(ccp(0,0.5))
    iconGold:setPosition(titleLb:getPositionX()+titleLb:getContentSize().width+5,titleLb:getPositionY())
    titleBkg:addChild(iconGold)

    -- local titleLb=GetTTFLabelWrap(getlocal("ac_jqqf_lb1",{cfg.rechargeNum}),G_getLS(22,16),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- titleLb:setPosition(ccp(20,bkgH-30))
    -- titleLb:setAnchorPoint(ccp(0,0.5))
    -- titleLb:setColor(ccc3(101,227,254))
    -- bkg:addChild(titleLb)

    if maxDrawNum>0 then
        local drawLb = GetTTFLabel(getlocal("ac_hyhx_lab15",{maxDrawNum-drawEdNum,maxDrawNum}),G_getLS(22,16))
        drawLb:setAnchorPoint(ccp(0.5,0))
        drawLb:setPosition(bkg:getContentSize().width-100,85)
        bkg:addChild(drawLb)
    end

    local function drawHandler(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jqqf then
                acJqqfVoApi:updata(sData.data.jqqf) 
                FormatItem2(sData.data.jqqf.reward,true,true)
                self:daDian(tag,canDrawNum)
                self:updateUI()
            end
        end
        socketHelper:jqqf_charge(tag,realSwitchSubTab)
    end

    local function gotoFun()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end

    local buyItem2
    local btnY
    if canDrawNum>0 then
        if vo and vo.appear and vo.appear > 1 then
            buyItem2=GetButtonItem("ac_hzdl_btn1.png","ac_hzdl_btn2.png","ac_hzdl_btn2.png",drawHandler,idx+1,getlocal("ac_redbagback_lb5",{canDrawNum}),G_getLS(20,18))
            btnY = 40
        else
            buyItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawHandler,idx+1,getlocal("ac_redbagback_lb5",{canDrawNum}),25)
            buyItem2:setScale(0.85)
            btnY = 20
        end
    else
        if vo and vo.appear and vo.appear > 1 then
            buyItem2=GetButtonItem("ac_hzdl_btn3.png","ac_hzdl_btn4.png","ac_hzdl_btn4.png",gotoFun,idx+1,getlocal("ac_anniversary2_btn_gocharge"),G_getLS(20,18))
            btnY = 40
        else
            buyItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",gotoFun,idx+1,getlocal("ac_anniversary2_btn_gocharge"),25)
            buyItem2:setScale(0.85)
            btnY = 20
        end
    end
    buyItem2:setAnchorPoint(ccp(0.5,0))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(bkg:getContentSize().width-100,btnY))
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

    for k2,v2 in pairs(FormatItem(cfg.r,true,true)) do
      local icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum,checkTvScroll)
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

function acJqqfTab2:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

function acJqqfTab2:daDian(type,num)
    local events={}
    local oneKey="ac_jinqiuqifu_b"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acJqqfTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
