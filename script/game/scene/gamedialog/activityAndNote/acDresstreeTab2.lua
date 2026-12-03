acDresstreeTab2 ={}
acDresstreeTab2=commonDialog:new()

function acDresstreeTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acDresstreeTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    self:updateUI()
    return self.bgLayer
end
function acDresstreeTab2:updateUI()
    local acVo = acDresstreeVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          -- if self ~= nil then
          --   self:close()
          -- end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acDresstreeTab2:initTableView()
  local vo=acDresstreeVoApi:getAcVo()
  self.midCellH=100
  self.cellHeght = 180
  if G_isLongLanguage() then
    self.cellHeght=220
  end
  self.twLen=SizeOfTable(vo.shopList)+3

  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-200),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(0,35))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)
end

function acDresstreeTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.twLen
  elseif fn=="tableCellSizeForIndex" then
    local cellH=self.cellHeght
    if idx==2 then
        cellH=self.midCellH
    end
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    if idx<2 then
        self:initTop(cell,idx)
        return cell
    elseif idx==2 then
        self:initMid(cell)
        return cell
    else
        self:initBottom(cell,idx)
        return cell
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

function acDresstreeTab2:initTop(cell,idx)
    local vo = acDresstreeVoApi:getAcVo()
    local ceH=self.cellHeght
    local i=idx+1
    local function clkHandler(tag,object)
        local darwNum=vo.single
        local maxNum=vo.rechargeNumTb[i]
        if i==2 then
            darwNum=math.floor((vo.gem-vo.gn*maxNum)/maxNum)
        end
        if darwNum>0 then
            local function callFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.dresstree then
                    acDresstreeVoApi:updateData(sData.data.dresstree) 
                    FormatItem2(sData.data.dresstree.reward,true,true)
                    self:updateUI()
                end
            end
            if i==1 then
                self:daDian(7)
                socketHelper:dresstree_single(callFun,i,darwNum)
            else
                self:daDian(9)
                socketHelper:dresstree_charge(callFun,i,darwNum)
            end
        else
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end

    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_black_bkg.png",CCRect(2, 2, 1, 1),function()end)
    bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,ceH-10))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setPosition(ccp(20,5))
    cell:addChild(bkg)

    local maxNum=vo.rechargeNumTb[i]
    local curNum=vo.gem%maxNum
    local rlbstr=""
    local titleStr=""
    if i==1 then
        titleStr=getlocal("ac_dresstree_lb1")
        rlbstr=getlocal("ac_thanksgiving_lab1",{maxNum})
    else
        titleStr=getlocal("ac_dresstree_lb2")
        rlbstr=getlocal("ac_thanksgiving_lab2",{curNum,maxNum})
    end

    local titleLb = GetTTFLabel(titleStr,22)
    titleLb:setAnchorPoint(ccp(0,1))
    titleLb:setColor(G_ColorEquipBlue)
    titleLb:setPosition(ccp(20, ceH-20))
    bkg:addChild(titleLb)

    local resourceLb=GetTTFLabelWrap(rlbstr,22,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    resourceLb:setAnchorPoint(ccp(0,1))
    resourceLb:setColor(ccc3(229,223,136))
    resourceLb:setPosition(ccp(20,ceH-50))
    bkg:addChild(resourceLb)

    local award = FormatItem(vo["recharge"..i],true,true)
    for k,v in pairs(award) do
        local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum+1)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(30+(k-1)*90,10)
        bkg:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end

    local btnStr=getlocal("recharge")
    local darwNum=vo.single
    if i==2 then
        darwNum=math.floor((vo.gem-vo.gn*maxNum)/maxNum)
        self:daDian(8)
    else
        self:daDian(6)
    end
    if darwNum>0 then
        self:daDian(5)
    end
    if darwNum and darwNum>0 then
        btnStr=getlocal("superEquipLimit_tab1_drawBtn")

        local drawLb=GetTTFLabel(getlocal("ac_allianceshare_lab4",{darwNum}),20)
        drawLb:setPosition(ccp(G_VisibleSizeWidth-125,ceH*0.5+30))
        bkg:addChild(drawLb,5)
    end
    local buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",clkHandler,i,btnStr,25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-125,ceH*0.5-20))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(buyBtn)
end

function acDresstreeTab2:initMid(cell)
    local vo=acDresstreeVoApi:getAcVo()
    local iconTb=FormatItem(vo.candyGet)
    local iconW=65
    local midW=iconW+80
    local sx=G_VisibleSizeWidth*0.5-midW

    local titleLb=GetTTFLabel(getlocal("ac_dresstree_lb5"),22)
    titleLb:setAnchorPoint(ccp(0.5,0))
    titleLb:setPosition(ccp(sx+midW,self.midCellH*0.5+20))
    cell:addChild(titleLb)

    for i2=1,3 do
        local btn = LuaCCSprite:createWithSpriteFrameName("greenBg.png",function()end)
        btn:setScale(iconW/btn:getContentSize().width)
        btn:setAnchorPoint(ccp(0.5,0.5))
        btn:setPosition(ccp(sx+midW*(i2-1),self.midCellH*0.5-15))
        cell:addChild(btn)

        local btn2 = LuaCCSprite:createWithSpriteFrameName(iconTb[i2].pic,function()end)
        btn2:setScale(iconW/btn2:getContentSize().width)
        btn2:setAnchorPoint(ccp(0.5,0.5))
        btn2:setPosition(ccp(btn:getContentSize().width*0.5,btn:getContentSize().height*0.5))
        btn:addChild(btn2)

        local lb=GetTTFLabel(vo["s"..i2],30)
        lb:setAnchorPoint(ccp(1,0))
        lb:setPosition(ccp(btn:getContentSize().width-10,5))
        btn:addChild(lb)
    end
end

function acDresstreeTab2:initBottom(cell,index)
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_black_bkg.png",CCRect(2, 2, 1, 1),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,self.cellHeght-10))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(20,5))
    cell:addChild(backSprie)

    local acVo=acDresstreeVoApi:getAcVo()
    local idx=index-3
    local cfg=acVo.shopList[idx+1]
    local curCostNum=cfg.price
    local hasCostNum=acVo["s"..cfg.type]
    local curBuyNum=0
    local maxBuyNum=cfg.limit
    local award = FormatItem(cfg.reward)[1]
    if acVo.shopTb and acVo.shopTb[cfg.index] then
        curBuyNum=acVo.shopTb[cfg.index]
    end

    local fontSize=22

    local nameLb=GetTTFLabelWrap(award.name,fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setColor(G_ColorGreen)
    nameLb:setPosition(ccp(140,self.cellHeght/2+35))
    backSprie:addChild(nameLb)

    local exchangeNum = maxBuyNum-curBuyNum
    if exchangeNum < 0 then
        exchangeNum = 0
    end
    local limitLb=GetTTFLabel(getlocal("ac_cpkz_tab2_lab2",{exchangeNum,maxBuyNum}),fontSize)
    limitLb:setAnchorPoint(ccp(0,0.5))
    limitLb:setPosition(ccp(nameLb:getPositionX(),self.cellHeght/2-35))
    backSprie:addChild(limitLb)

    local icon,iconScale
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,100,true,self.layerNum,checkTvScroll)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0.5))
    icon:setPosition(30,self.cellHeght*0.5)
    backSprie:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setTag(88)
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    local lbSx=G_VisibleSizeWidth-200
    local lbSy=70


    local iconTb=FormatItem(acVo.candyGet)
    local goldPic= iconTb[cfg.type].pic
    local goldSp = CCSprite:createWithSpriteFrameName(goldPic)
    goldSp:setAnchorPoint(ccp(0,0))
    goldSp:setScale(35 /goldSp:getContentSize().width)
    goldSp:setPosition(ccp(lbSx,lbSy+10))
    backSprie:addChild(goldSp)

    local priceLb=GetTTFLabel(curCostNum,25)
    priceLb:setAnchorPoint(ccp(0,0))
    priceLb:setColor(G_ColorRed)
    priceLb:setPosition(ccp(lbSx+50,lbSy+15))
    backSprie:addChild(priceLb)

    if hasCostNum<curCostNum then
      priceLb:setColor(G_ColorRed)
    else
      priceLb:setColor(G_ColorYellow)
    end

    local function onClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
        end

        local function realSwitchSubTab(fn,data)
              local ret,sData=base:checkServerData(data)
              if ret==true and sData.data.dresstree then
                    acDresstreeVoApi:updateData(sData.data.dresstree)
                    FormatItem2(sData.data.dresstree.reward,true,true)
                    self:updateUI()
              end
        end
        socketHelper:dresstree_exchange(tag,1,realSwitchSubTab)

        -- local function duihuan(useNum)
          
        -- end
        -- local maxNum = math.min(exchangeNum,math.floor(hasCostNum/curCostNum))
        -- smallDialog:showUsePropsDialog("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,award.key,duihuan,maxNum,true,"ac_cpkz_tab2_lab1",curCostNum,getlocal("buy"),award)
    end
    local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,cfg.index,getlocal("activity_loversDay_tab2"),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-80,10))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if exchangeNum<1 or hasCostNum<curCostNum then
      buyItem:setEnabled(false)
    else
      buyItem:setEnabled(true)
    end
end

function acDresstreeTab2:daDian(type)
    local events={}
    local oneKey=nil
    
    if type==5 then
        oneKey="ac_shengdanshu_5"
        events={ac_shengdanshu_5={type=1,value=1}}-- 充值的人数。
    elseif type==6 then
        oneKey="ac_shengdanshu_6"
        events={ac_saoleidazuozhan_6={type=1,value=1}}-- 完成第一档充值的人数。
    elseif type==7 then
        oneKey="ac_shengdanshu_7"
        events={ac_saoleidazuozhan_7={type=1,value=1}}-- 完成第一档充值的次数。
    elseif type==8 then
        oneKey="ac_shengdanshu_8"
        events={ac_saoleidazuozhan_8={type=1,value=1}}-- 完成第二档充值人数。
    elseif type==9 then
        oneKey="ac_shengdanshu_9"
        events={ac_saoleidazuozhan_9={type=1,value=1}}-- 完成第二档充值次数。
    else
        do return end
    end
    G_dadian(events)
end

function acDresstreeTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
