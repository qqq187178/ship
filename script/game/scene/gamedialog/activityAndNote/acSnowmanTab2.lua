acSnowmanTab2 ={}
function acSnowmanTab2:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.callFun=callFun
    return nc;

end

function acSnowmanTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acSnowmanTab2:updateUI()
    local acVo = acSnowmanVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        else
            if self.tv then
              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acSnowmanTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acSnowmanTab2:initTableView()
  local vo=acSnowmanVoApi:getAcVo()
  self.cellH=0
  self.cellH1=150
  self.cellH2=50
  -- G_dayin(vo.shopList)
  for k,v in pairs(vo.shopList) do
      self.cellH=self.cellH+SizeOfTable(v.reward)*self.cellH1+self.cellH2
  end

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

function acSnowmanTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local vo=acSnowmanVoApi:getAcVo()
    local sy=self.cellH
    for k,v in pairs(vo.shopList) do
        sy=self:initCell(cell,v,sy)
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

function acSnowmanTab2:initCell(cell,cfg,sy,idx)
    local vo=acSnowmanVoApi:getAcVo()
    local version = acSnowmanVoApi:getVersion()
    if version ~= 1 then
        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSnowman_titleBg.png",CCRect(299, 50, 2, 1),function()end)
        titleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,sy-5))
        titleBg:setAnchorPoint(ccp(0.5,1))
        titleBg:setPosition(ccp(G_VisibleSizeWidth*0.5,sy-5))
        cell:addChild(titleBg)
    end
    local titleLb=GetTTFLabelWrap(getlocal("ac_snowman_lab2",{cfg.scoreLimit}),22,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(G_VisibleSizeWidth*0.5,sy-25))
    cell:addChild(titleLb)

    sy=sy-self.cellH2
    for k,v in pairs(cfg.reward) do
        local backSprie
        if version == 1 then
            backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH1))
            backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,sy))
            backSprie:setAnchorPoint(ccp(0.5,1))
        else
            backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("common_barBg.png",CCRect(79, 43, 1, 1),function () end)
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH1-6))
            backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,sy-self.cellH1 * 0.5))
            
        end
        cell:addChild(backSprie)

        sy=sy-self.cellH1
        local award = FormatItem(v.reward,true,true)[1]
        local maxBuyNum = v.limit
        local curBuyNum = vo.shop[v.index]
        local curCostNum = v.price
        local preCostNum = v.value
        local hasCostNum = playerVoApi:getGems()
        local fontSize = 22

        local nameLb=GetTTFLabelWrap(award.name,fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setColor(G_ColorGreen)
        nameLb:setPosition(ccp(140,backSprie:getContentSize().height*0.5+35))
        backSprie:addChild(nameLb)

        local exchangeNum = maxBuyNum-curBuyNum
        if exchangeNum < 0 then
            exchangeNum = 0
        end
        local limitLb=GetTTFLabel(getlocal("ac_cpkz_tab2_lab2",{exchangeNum,maxBuyNum}),fontSize)
        limitLb:setAnchorPoint(ccp(0,0.5))
        limitLb:setPosition(ccp(nameLb:getPositionX(),backSprie:getContentSize().height*0.5-35))
        backSprie:addChild(limitLb)

        local icon,iconScale
        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        icon,iconScale,bg=G_getItemIcon(award,100,true,self.layerNum,checkTvScroll)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(30,backSprie:getContentSize().height*0.5)
        backSprie:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        if award.key=="p4751" or award.key=="p5784" then
            bg:setScale(110/bg:getContentSize().width/iconScale)
        end

        local lbSx=G_VisibleSizeWidth-200
        local lbSy=backSprie:getContentSize().height*0.5

        local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp:setAnchorPoint(ccp(0,0))
        goldSp:setScale(35 /goldSp:getContentSize().width)
        goldSp:setPosition(ccp(lbSx,lbSy+10))
        backSprie:addChild(goldSp)

        local priceLb=GetTTFLabel(curCostNum,25)
        priceLb:setAnchorPoint(ccp(0,0))
        priceLb:setColor(G_ColorRed)
        priceLb:setPosition(ccp(lbSx+50,lbSy+25))
        backSprie:addChild(priceLb)

        local costStr2 = GetTTFLabel(preCostNum,22)
        costStr2:setAnchorPoint(ccp(0,0.5))
        costStr2:setPosition(ccp(priceLb:getPositionX(),priceLb:getPositionY()-10))
        backSprie:addChild(costStr2)

        local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
        rline:setScaleX(costStr2:getContentSize().width / rline:getContentSize().width)
        rline:setPosition(ccp(costStr2:getPositionX(),costStr2:getPositionY()))
        rline:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(rline,2)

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
                  if ret==true and sData.data.snowman then
                        acSnowmanVoApi:updateData(sData.data.snowman)

                        local playerGem=playerVoApi:getGems()
                        playerVoApi:setGems(playerGem-curCostNum)
                        
                        FormatItem2(sData.data.snowman.reward,true,true)
                        self:updateUI()
                  end
            end
            socketHelper:snowman_shopping(tag,1,realSwitchSubTab)

            -- local function duihuan(useNum)
              
            -- end
            -- local maxNum = math.min(exchangeNum,math.floor(hasCostNum/curCostNum))
            -- smallDialog:showUsePropsDialog("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,award.key,duihuan,maxNum,true,"ac_cpkz_tab2_lab1",curCostNum,getlocal("buy"),award)
        end
        local buyItem
        local btnY
        if version == 1 then
            buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,v.index,getlocal("buy"),25)
            buyItem:setScale(0.8)
            btnY = 10
        else
            buyItem = GetButtonItem("common_sy_btn.png","common_sy_btnDown.png","common_sy_btnDown.png",onClick,v.index,getlocal("buy"),G_getLS(22,18))
            btnY = lbSy - buyItem:getContentSize().height - 10
        end
        buyItem:setAnchorPoint(ccp(1,0))
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth-80,btnY))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(buyBtn)

        if exchangeNum<1 or hasCostNum<curCostNum or vo.s<cfg.scoreLimit then
          buyItem:setEnabled(false)
        else
          buyItem:setEnabled(true)
        end
    end
    return sy
end

