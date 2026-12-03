acNationalDayTab2=commonDialog:new()

function acNationalDayTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acNationalDayTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acNationalDayTab2:updateUI()
    local acVo = acNationalDayVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
          local num = bagVoApi:getItemNumId(self.costItemId)
          self.haveLb:setString(getlocal("activity_nationalDay_tab2_have",{num}))
        end
    end
end

function acNationalDayTab2:initTableView()
  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,self.bgLayer:getContentSize().height-390),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(30,80))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

  local haveLb=GetTTFLabel("",25)
  haveLb:setAnchorPoint(ccp(0.5,0.5))
  haveLb:setPosition(ccp(G_VisibleSizeWidth*0.5, 50))
  self.bgLayer:addChild(haveLb)
  self.haveLb = haveLb
end

function acNationalDayTab2:eventHandler(handler,fn,idx,cel)
  local cfg = acNationalDayVoApi:getExchangeCfg()
  self.cellHeght = 150
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(cfg)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local data = cfg[idx+1]
    local award = FormatItem(data.reward)[1]
    local maxBuyNum = data.maxLimit
    local dataId = data.id
    local nameStr = award.name
    local curBuyNum = acNationalDayVoApi:getExchangeNum(dataId)
    local price = 0
    local iconStr = ""
    local itemId
    for k,v in pairs(data.price) do
        local itemType = string.sub(k,1,1)
        name,pic,desc,id,noUseIdx,eType,equipId,iconbg=getItem(k,itemType)
        iconStr = pic
        price = v
        itemId = id
    end
    self.costItemId = itemId

    local nameLb=GetTTFLabel(nameStr,25)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setColor(G_ColorGreen)
    nameLb:setPosition(ccp(140,self.cellHeght/2+20))
    backSprie:addChild(nameLb)

    local exchangeNum = maxBuyNum-curBuyNum
    if exchangeNum < 0 then
        exchangeNum = 0
    end
    local limitLb=GetTTFLabel(getlocal("activity_nationalDay_exchange_1",{exchangeNum}),25)
    limitLb:setAnchorPoint(ccp(0,0.5))
    limitLb:setPosition(ccp(nameLb:getPositionX(),self.cellHeght/2-20))
    backSprie:addChild(limitLb)


    local icon,iconScale=G_getItemIcon(award,100,true,self.layerNum)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0.5))
    icon:setPosition(30,self.cellHeght*0.5)
    backSprie:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    local priceLb=GetTTFLabel(price,25)
    priceLb:setPosition(ccp(G_VisibleSizeWidth-150,self.cellHeght/2+10))
    backSprie:addChild(priceLb)

    local goldSp = CCSprite:createWithSpriteFrameName(iconStr)
    goldSp:setScale(0.5)
    goldSp:setAnchorPoint(ccp(0,0.5))
    goldSp:setPosition(ccp(priceLb:getContentSize().width+2,priceLb:getContentSize().height/2+10))
    priceLb:addChild(goldSp)

    local posX = backSprie:getContentSize().width-120
    local poxY=self.cellHeght/2+20
    local scale = 0.3
    local x=1

    local hasNum = bagVoApi:getItemNumId(itemId)
    if hasNum<price then
      priceLb:setColor(G_ColorRed)
    else
      priceLb:setColor(G_ColorWhite)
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
            local curBuyNum = acNationalDayVoApi:getExchangeNum(tag)
            local maxBuyNum = acNationalDayVoApi:getExchangeCfg()[tag].maxLimit
            if(curBuyNum<maxBuyNum)then
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        bagVoApi:useItemNumId(itemId,price)
                        if sData.data and sData.data.nationalDay then
                            print("refresh----- tab2")
                            acNationalDayVoApi:updata(sData.data.nationalDay)
                        end

                        local cfg = acNationalDayVoApi:getExchangeRewardCfg(tag)
                        if cfg and cfg then
                            local award=FormatItem(cfg,true)
                            for k,v in pairs(award) do
                                if v.type=="h" then
                                  -- heroVoApi:addSoul(v.key,v.num)
                                else
                                   G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                                end
                            end
                            G_showRewardTip(award,true)
                            -- acEasterGiftVoApi:afterGetReward(id)
                            self:updateUI()
                        end
                    end
                end
                socketHelper:nationDayRequest(3,1,tag,onRequestEnd)
            end
        end
    end
    local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,idx+1,getlocal("code_gift"),25)
    buyItem:setScale(0.8)
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,self.cellHeght/4))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if exchangeNum<1 or hasNum<price then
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

function acNationalDayTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
