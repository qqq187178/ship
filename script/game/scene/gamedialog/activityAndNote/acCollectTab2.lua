acCollectTab2=commonDialog:new()

function acCollectTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acCollectTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acCollectTab2:updateUI()
    local acVo = acCollectVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
          local acVo=acCollectVoApi:getAcVo()
          local tNum=acVo.curSJ
          self.tLb:setString(getlocal("ac_collect_tab2_tips",{tNum}))
        end
    end
end

function acCollectTab2:initTableView()
  local acVo=acCollectVoApi:getAcVo()
  local tNum=acVo.curSJ

  local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
  backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,80))
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 180))
  backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
  backSprie:setIsSallow(true)
  self.bgLayer:addChild(backSprie)

  self.tLb=GetTTFLabel(getlocal("ac_collect_tab2_tips",{tNum}),28)
  self.tLb:setAnchorPoint(ccp(0.5, 0.5))
  self.tLb:setPosition(ccp(backSprie:getContentSize().width*0.5, backSprie:getContentSize().height*0.5))
  self.tLb:setColor(G_ColorYellowPro)
  backSprie:addChild(self.tLb)

  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,backSprie:getPositionY()-backSprie:getContentSize().height-40),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(30,35))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

end

function acCollectTab2:eventHandler(handler,fn,idx,cel)
  self.cellHeght = 150
  local acVo=acCollectVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acVo.shopList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-5))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local acVo=acCollectVoApi:getAcVo()
    local cfg=acVo.shopList[idx+1]
    -- local zheNum=cfg.zheNum
    local curCostNum=cfg.price
    -- local preCostNum=cfg.proPrice
    local hasCostNum=acVo.curSJ
    local curBuyNum=0
    local maxBuyNum=cfg.limit
    local award = FormatItem(cfg.reward)[1]
    local nameStr=award.name
    if acVo.buyNumTb and acVo.buyNumTb[idx+1] then
        curBuyNum=acVo.buyNumTb[idx+1]
    end

    -- local hotIcon = CCSprite:createWithSpriteFrameName("acCollect_zhe.png")
    -- hotIcon:setAnchorPoint(ccp(0,1))
    -- hotIcon:setScaleX(-1)
    -- hotIcon:setPosition(ccp(hotIcon:getContentSize().width,backSprie:getContentSize().height))
    -- backSprie:addChild(hotIcon,10)

    -- local hotLab=GetTTFLabel(getlocal("ac_Collect_tab2_zhe",{zheNum}),25)
    -- hotLab:setAnchorPoint(ccp(0,1))
    -- hotLab:setPosition(ccp(hotIcon:getContentSize().width-5,hotIcon:getContentSize().height-10))
    -- hotIcon:addChild(hotLab,1)
    -- hotLab:setScaleX(-1)
    -- hotLab:setColor(G_ColorYellow)

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 18
    end
    local nameLb=GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setColor(G_ColorGreen)
    nameLb:setPosition(ccp(140,self.cellHeght/2+35))
    backSprie:addChild(nameLb)

    local exchangeNum = maxBuyNum-curBuyNum
    if exchangeNum < 0 then
        exchangeNum = 0
    end
    local limitLb=GetTTFLabel(getlocal("ac_rewardTask_tab2_dui_desc",{exchangeNum}),fontSize)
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
    -- end
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0.5))
    icon:setPosition(30,self.cellHeght*0.5)
    backSprie:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setTag(88)
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    G_showPropDetail2(award.key,icon,nil,nil,self.layerNum,88)

    -- local priceLb=GetTTFLabel(preCostNum,25)
    -- priceLb:setAnchorPoint(ccp(1,0))
    -- priceLb:setColor(G_ColorRed)
    -- priceLb:setPosition(ccp(G_VisibleSizeWidth-135,self.cellHeght/2+10))
    -- backSprie:addChild(priceLb)

    -- local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    -- line:setScaleX((priceLb:getContentSize().width+20) / line:getContentSize().width)
    -- line:setAnchorPoint(ccp(0,0))
    -- line:setPosition(ccp(priceLb:getPositionX()-priceLb:getContentSize().width-10,priceLb:getPositionY()+priceLb:getContentSize().height*0.5-2))
    -- backSprie:addChild(line,2)

    local priceLb2=GetTTFLabel(curCostNum,30)
    priceLb2:setAnchorPoint(ccp(0.5,0))
    priceLb2:setPosition(ccp(G_VisibleSizeWidth-130,self.cellHeght/2+10))
    backSprie:addChild(priceLb2)

    -- local goldSp = CCSprite:createWithSpriteFrameName("giftBox.png")
    -- goldSp:setScale(0.3)
    -- goldSp:setAnchorPoint(ccp(0,0.5))
    -- goldSp:setPosition(ccp(priceLb:getContentSize().width+2,priceLb:getContentSize().height/2))
    -- priceLb:addChild(goldSp)

    if hasCostNum<curCostNum then
      priceLb2:setColor(G_ColorRed)
    else
      priceLb2:setColor(G_ColorYellow)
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

        local function duihuan(useNum)
          local function realSwitchSubTab(fn,data)
              local ret,sData=base:checkServerData(data)
              if ret==true and sData.data.collect then
                  

                  local acVo=acCollectVoApi:getAcVo()
                  local cfg=acVo.shopList[idx+1]
                  local award = FormatItem(cfg.reward,true)
                  for k,v in pairs(award) do
                    v.num=v.num*useNum
                    if award.type=="h" then
                       heroVoApi:addSoul(v.key,v.num)
                    else
                       G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                    end
                  end
                  G_showRewardTip(award,true)
                  acCollectVoApi:updata(sData.data.collect)
                  self:updateUI()
              end
          end
          socketHelper:collect_shopping(tag,useNum,realSwitchSubTab)
        end
        local itemId = award.key
        local maxNum = math.min(exchangeNum,math.floor(hasCostNum/curCostNum))
        smallDialog:showUsePropsDialog("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,itemId,duihuan,maxNum,true,"ac_collect_tab2_tips_dh",curCostNum)
    end
    local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,cfg.index,getlocal("code_gift"),25)
    buyItem:setScale(0.8)
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,self.cellHeght/4+20))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if exchangeNum<1 or hasCostNum<curCostNum then
      buyItem:setEnabled(false)
    else
      buyItem:setEnabled(true)
    end

    cell:addChild(backSprie,1)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acCollectTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
