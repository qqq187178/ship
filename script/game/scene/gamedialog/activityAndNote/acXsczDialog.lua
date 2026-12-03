acXsczDialog=commonDialog:new()

function acXsczDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.lastTime = 0

    return nc
end

function acXsczDialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xscz then
            acXsczVoApi:updata(sData.data.xscz)
            
            self:daDian(0,1)
            self:initUI()
        end
    end
    socketHelper:xscz_refresh(realSwitchSubTab)
end

function acXsczDialog:initUI()
    if self==nil or self.bgLayer==nil then
        do return end
    end
    if self.bottomforbidSp then
        self.bottomforbidSp:setPosition(9999,0)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/acxscz_topBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-80))
    self.bgLayer:addChild(xxBkg)

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),25)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-85))
    self.bgLayer:addChild(acLabel)
    acLabel:setColor(G_ColorGreen)

    local vo = acXsczVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
    local messageLabel=GetTTFLabel(timeStr,25)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(acLabel:getPositionX(), acLabel:getPositionY()-30))
    self.bgLayer:addChild(messageLabel)

    local descLb = GetTTFLabelWrap(getlocal("ac_xscz_desc"),22,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-180))
    self.bgLayer:addChild(descLb)

    self:getTvData()
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,xxBkg:getPositionY()-xxBkg:getContentSize().height-35),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,35))
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv
end

function acXsczDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return #self.payTb
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,185)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acXsczVoApi:getAcVo()
    local cfg=vo.gift[idx+1]
    local cfg_next=vo.gift[idx+2]
    local payCfg=self.payTb[idx+1]

    if cfg==nil or  (cfg.type==2 and self:isShowOther()==false) then
        return cell
    end

    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    cellBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 180))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setPosition(20,5)
    cell:addChild(cellBkg)

    local pIdx=idx+1>5 and 5 or idx+1
    local titleBkg = LuaCCSprite:createWithSpriteFrameName("acxscz_t"..pIdx..".png",function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(0,cellBkg:getContentSize().height-5)
    cellBkg:addChild(titleBkg)

    local titleStr=""
    if cfg_next then
        titleStr=getlocal("ac_xscz_lb1",{cfg.rechargeNum,cfg_next.rechargeNum-1})
    else
        titleStr=getlocal("ac_xscz_lb2",{cfg.rechargeNum})
    end

    local titleLb = GetTTFLabel(titleStr,G_getLS(25,20))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(5, titleBkg:getContentSize().height*0.5+3))
    titleBkg:addChild(titleLb)

    local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    iconGold:setAnchorPoint(ccp(0,0.5))
    iconGold:setPosition(titleLb:getPositionX()+titleLb:getContentSize().width+5,titleLb:getPositionY())
    titleBkg:addChild(iconGold)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local iconW=80
    local rdTb=FormatItem(cfg.gift)
    for k1,v1 in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v1, iconW, true, self.layerNum,nil,nil,nil,nil,nil,true)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10+(iconW+5)*(k1-1),38)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        cellBkg:addChild(icon)
        
        -- local numLabel = GetTTFLabel("x"..FormatNumber(v1.num), 22/iconScale)
        -- numLabel:setAnchorPoint(ccp(0.5, 1))
        -- numLabel:setPosition(icon:getContentSize().width/2, -5)
        -- icon:addChild(numLabel)

        -- G_showPropDetail2(v1.key,icon,nil,checkTvScroll,self.layerNum,nil,1,nil,-(self.layerNum - 1) * 20 - 3)
    end

    local function gotoFun(tag,object)
        if checkTvScroll()==true then
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end

    local function drawFun(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xscz then
                acXsczVoApi:updata(sData.data.xscz)
                FormatItem2(sData.data.xscz.reward,true,true)
                self:update()
            end
        end
        if checkTvScroll()==true then
            local isOther=idx+1>#vo.charge and 2 or 1
            self:daDian(idx+1,payCfg[1])
            local pidx=isOther==2 and idx+1-#vo.charge or idx+1
            socketHelper:xscz_reward(pidx,isOther,payCfg[1],realSwitchSubTab)
        end
    end
    local buyItem
    if payCfg[1]>0 then
        buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",drawFun,idx+1,getlocal("ac_allianceshare_lab4",{payCfg[1]}),25)
    else
        if payCfg[2]>=cfg.limit then
            buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",drawFun,idx+1,getlocal("ac_anniversary2_btn_got"),25)
        else
            buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",gotoFun,idx+1,getlocal("ac_anniversary2_btn_gocharge"),25)
        end
    end
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(G_VisibleSizeWidth-50,25)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    cellBkg:addChild(buyBtn)

    if payCfg[2]>=cfg.limit then
        buyItem:setEnabled(false)
    end

    local proLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{cfg.limit-payCfg[2],cfg.limit}),25)
    proLb:setAnchorPoint(ccp(0.5,0))
    proLb:setPosition(G_VisibleSizeWidth-110,85)
    cellBkg:addChild(proLb)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acXsczDialog:getTvData()
    local vo=acXsczVoApi:getAcVo()
    local payTb=G_clone(vo.charge)
    if self:isShowOther()==true then
        for k2,v2 in pairs(vo.ex) do
            table.insert(payTb,v2)
        end
    end
    self.payTb=payTb
end

function acXsczDialog:isShowOther()
    if base.thirdPay and base.thirdPay==1 and platCfg.platCfgThirdPayRechargeUrl[G_curPlatName()] and G_isShowThirdPayBtn()==true then
        return true
    end
    return false
end

function acXsczDialog:update()
    if self.tv then
        self:getTvData()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acXsczDialog:tick()
    local vo=acXsczVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end

function acXsczDialog:daDian(type,num)
    -- 领取区间档位奖励1-6（ac_xianshichongzhi_1~6）
    -- 活动界面被打开次数（ac_xianshichongzhi_0
    local events={}
    local oneKey="ac_xianshichongzhi_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acXsczDialog:dispose()
  if self.bgLayer then
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self=nil
  end
end





