acYhhzTab1=commonDialog:new()

function acYhhzTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acYhhzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.selectTb={}
    self:initTableView()
    return self.bgLayer
end

function acYhhzTab1:initTableView()
    local vo=acYhhzVoApi:getAcVo()
    local acVo=acYhhzVoApi:getAcVo()
    local cfg=vo.acCfg

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local titleBkg=CCSprite:create("public/ac_yhhz_bkg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    titleBkg:setAnchorPoint(ccp(0.5,1))
    titleBkg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160)
    self.bgLayer:addChild(titleBkg)

    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    maskSp:setOpacity(0)
    maskSp:setTouchPriority(-(self.layerNum-1)*20-4)
    maskSp:setContentSize(CCSizeMake(640, titleBkg:getContentSize().height+60))
    maskSp:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160-maskSp:getContentSize().height*0.5)
    self.bgLayer:addChild(maskSp,5)

    -- local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    -- timeTime:setAnchorPoint(ccp(0.5,1))
    -- timeTime:setColor(G_ColorYellow)
    -- timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    -- backSprie:addChild(timeTime,3)

    local bkgH=titleBkg:getContentSize().height
    local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLb=GetTTFLabel(timeStr,24)
    timeLb:setAnchorPoint(ccp(1,1))
    timeLb:setPosition(G_VisibleSizeWidth-90, bkgH - 5)
    titleBkg:addChild(timeLb,3)
    -- timeLb:setColor(G_ColorYellow)

    local desLabel = G_LabelTableView(CCSizeMake(310,90),getlocal("ac_yhhz_desc1"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(235, 15))
    titleBkg:addChild(desLabel)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_yhhz_info3"),"\n",getlocal("ac_yhhz_info2"),"\n",getlocal("ac_yhhz_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 30, bkgH - 35))
    titleBkg:addChild(menuDesc,1)

    local descLb = GetTTFLabelWrap(getlocal("ac_yhhz_lb1"),G_getLS(22,18),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160-bkgH-30)
    descLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(descLb) 

    self.len=#cfg.shopList
    self.tvH=150
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,descLb:getPositionY()-descLb:getContentSize().height*0.5-50),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,25))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    self:updateUI()
end

function acYhhzTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.len
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acYhhzVoApi:getAcVo()
    local cfg=vo.acCfg.shopList[idx+1]
    local rdTb=FormatItem(cfg.r,true,true)

    local boughtNum=vo.buy[idx+1]
    local maxBuyNum=cfg.limit
    
    local cellH=self.tvH-5
    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yhhz_cell_bkg.png", CCRect(13,55,1,1), function () end)
    cellBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, cellH))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setPosition(10,5)
    cell:addChild(cellBkg)

    if self.selectTb[idx+1]==nil then
        self.selectTb[idx+1]=1
    end

    local itemBkg=CCSprite:createWithSpriteFrameName("ac_yhhz_item_bkg.png")
    itemBkg:setAnchorPoint(ccp(0,0.5))
    cell:addChild(itemBkg)

    local function callFun(showIdx)
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
            local function callFun(six)
                self.selectTb[idx+1]=six
                self:updateUI()
            end
            local td = acYhhzSelectDialog:new()
            td:init(self.layerNum+1,callFun,cfg)
        -- end
    end
    local icon,iconScale
    local sIdx=self.selectTb[idx+1]
    local item=rdTb[sIdx]
    local eType=string.sub(item.key,1,2)

    icon,iconScale=G_getItemIcon(item,100,false,self.layerNum+1,callFun)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0.5))
    icon:setPosition(30,cellH*0.5+5)
    cell:addChild(icon)

    itemBkg:setPosition(icon:getPositionX()-14,icon:getPositionY()-3)

    local numLb=GetTTFLabel("x"..FormatNumber(item.num),25)
    numLb:setAnchorPoint(ccp(0,0))
    numLb:setScale(1/iconScale)
    numLb:setPosition(5,5)
    icon:addChild(numLb)

    local selSp=CCSprite:createWithSpriteFrameName("ac_yhhz_turn.png")
    selSp:setAnchorPoint(ccp(1,0))
    selSp:setScale(1/iconScale)
    selSp:setPosition(icon:getContentSize().width,5)
    icon:addChild(selSp,2)

    local nameLb = GetTTFLabelWrap(item.name,G_getLS(22,18),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(ccp(150, cellH-20))
    cell:addChild(nameLb)

    local descLb = GetTTFLabelWrap(getlocal("ac_yhhz_lb2",{maxBuyNum-boughtNum,maxBuyNum}),G_getLS(22,18),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0))
    descLb:setPosition(ccp(150, 25))
    descLb:setColor(G_ColorYellow)
    cell:addChild(descLb)

    local function buyHandler(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.yhhz and self and self.bgLayer then
                acYhhzVoApi:updateData(sData.data.yhhz)

                local costNum=tag==1 and cfg.price or cfg.doublePrice
                local playerGem=playerVoApi:getGems()
                playerVoApi:setGems(playerGem-costNum)

                FormatItem2(sData.data.yhhz.reward,false,true)
                self:updateUI()
            end
        end

        -- 检查tableview是否滑动
        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local costNum=tag==1 and cfg.price or cfg.doublePrice
        if checkTvScroll()==true then
            local function callFun() 
                socketHelper:yhhz_buy(idx+1,self.selectTb[idx+1],tag,realSwitchSubTab)
            end
            G_checkGem(costNum,getlocal("championshipWar_second_tip_des",{costNum}),self.layerNum,callFun)
        end
    end
    local buyItem1=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",buyHandler,1,getlocal("ac_zysc_btnLb",{1}),25)
    buyItem1:setScale(0.8)
    buyItem1:setAnchorPoint(ccp(1,0))
    local buyBtn1 = CCMenu:createWithItem(buyItem1)
    buyBtn1:setPosition(G_VisibleSizeWidth-160,30)
    buyBtn1:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(buyBtn1)

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(buyItem1:getContentSize().width/2+10,buyItem1:getContentSize().height+goldIconAddH)
    buyItem1:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(cfg.price, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem1:getContentSize().width/2,buyItem1:getContentSize().height+goldIconAddH))
    buyItem1:addChild(costLb1)

    local buyItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",buyHandler,2,getlocal("ac_yhhz_lb3"),G_getLS(25,20))
    buyItem2:setScale(0.8)
    buyItem2:setAnchorPoint(ccp(1,0))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(G_VisibleSizeWidth-20,30)
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(buyBtn2)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(buyItem2:getContentSize().width/2+10,buyItem2:getContentSize().height+goldIconAddH)
    buyItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(cfg.doublePrice, 25)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(buyItem2:getContentSize().width/2,buyItem2:getContentSize().height+goldIconAddH))
    buyItem2:addChild(costLb2)

    if boughtNum>=maxBuyNum then
        buyItem1:setEnabled(false)
        buyItem2:setEnabled(false)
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

function acYhhzTab1:updateUI()
    local acVo = acYhhzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acYhhzTab1:dispose()
end





