acArmorshopTab2 ={}
function acArmorshopTab2:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.callFun=callFun
    return nc;

end

function acArmorshopTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acArmorshopTab2:updateUI()
    local acVo = acArmorshopVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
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

function acArmorshopTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acArmorshopTab2:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/acArmorshop.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setScaleY((G_VisibleSizeHeight-160-35)/bg:getContentSize().height)
    bg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160)
    bg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(bg)

    local vo=acArmorshopVoApi:getAcVo()
    self:initTitle()

    self.cellH=850
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-280),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)
end

function acArmorshopTab2:initTitle()
    local addY=0
    if G_isIphone5()==false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-170))
    self.bgLayer:addChild(backSprie,2)
    backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acArmorshopVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(ccc3(243,209,92))
    end

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_armorshop_tab2_info2"),"\n",getlocal("ac_armorshop_tab2_info1"),"\n"}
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

function acArmorshopTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    self:initCell1(cell)
    self:initCell2(cell)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acArmorshopTab2:initCell1(cell)
    local vo=acArmorshopVoApi:getAcVo()
    local bigBg =LuaCCScale9Sprite:createWithSpriteFrameName("double11_bkg_tab2.png",CCRect(10,10,1,1),function()end)
    bigBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 500))
    bigBg:setAnchorPoint(ccp(0.5,1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth*0.5,self.cellH))
    cell:addChild(bigBg)

    local bkgW=bigBg:getContentSize().width
    local bkgH=bigBg:getContentSize().height
    local titleBkg1 = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
    titleBkg1:setPosition(ccp(bkgW*0.5,bkgH-2))
    titleBkg1:setAnchorPoint(ccp(0.5,1))
    bigBg:addChild(titleBkg1)

    local titleLb1 = GetTTFLabel(getlocal("ac_armorshop_tab2_lb1"),28)
    titleLb1:setAnchorPoint(ccp(0.5,0.5))
    titleLb1:setPosition(ccp(titleBkg1:getContentSize().width*0.5,titleBkg1:getContentSize().height*0.5))
    titleBkg1:addChild(titleLb1)

    local deSize=25
    if G_isLongLanguage() then
        deSize=20
    end
    local desc1 = GetTTFLabel(getlocal("ac_armorshop_tab2_lb3",{vo.dk}),deSize)
    desc1:setAnchorPoint(ccp(0.5,0.5))
    desc1:setColor(ccc3(255,185,19))
    desc1:setPosition(ccp(titleBkg1:getPositionX(),titleBkg1:getPositionY()-titleBkg1:getContentSize().height-20))
    bigBg:addChild(desc1)

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        
        local info=vo.shop1[tag]
        local prePrice=info[4]
        local curPrice=info[5]
        local hasNum=vo.dk
        if hasNum>=curPrice then
            curPrice=0
        else
            curPrice=curPrice-hasNum
        end

        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function buyHandler()
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.armorshop then
                        acArmorshopVoApi:updateData(sData.data.armorshop) 
                        FormatItem2(sData.data.armorshop.reward,true,true)
                        self:updateUI()
                    end
                end
                if playerVoApi:getGems()<curPrice then
                    GemsNotEnoughDialog(nil,nil,curPrice-playerVoApi:getGems(),self.layerNum+1,curPrice,nil)
                    do return end
                end
                socketHelper:armorshop_buy(1,tag,nil,realSwitchSubTab)
            end

            local itemData=FormatItem(info[1])[1]
            itemData.pic = self:getIcon(itemData,100,100)--G_getItemIcon(itemData,100,false)
            local td=acArmorshopSellDialog:new()
            td:init(buyHandler,nil,prePrice,curPrice,getlocal("ac_armorshop_tab2_lb6",{info[5]-curPrice}),itemData,self.layerNum+1)
        end
    end
    local cardUpbg = "double11_bkg_default.png"
    local cardDownBg = "double11_bkg_select.png"
    
    for i2=1,6 do
        local sellBtn=GetButtonItem(cardUpbg,cardDownBg,cardUpbg,touch,i2)
        sellBtn:setAnchorPoint(ccp(0,1))
        sellBtn:setTag(i2)

        local sellMenu=CCMenu:createWithItem(sellBtn)
        local xIdx=(i2-1)%3
        local yIdx=3-math.ceil(i2/3)
        local ix=20+185*xIdx
        local iy=200*yIdx
        sellMenu:setPosition(ccp(ix,iy))
        sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        bigBg:addChild(sellMenu)

        local info=vo.shop1[i2]
        local itemData=FormatItem(info[1])[1]
        local prePrice=info[4]
        local curPrice=info[5]
        local zheNum=info[6]
        local midX=sellMenu:getPositionX()+172*0.5

        local strBg = LuaCCSprite:createWithSpriteFrameName("BlackAlphaBg.png",function()end)
        strBg:setTouchPriority(-(self.layerNum-1)*20-2)
        strBg:setAnchorPoint(ccp(0,1))
        strBg:setOpacity(150)
        strBg:setIsSallow(true)
        strBg:setScaleX(172/strBg:getContentSize().width)
        strBg:setScaleY(187/strBg:getContentSize().height)
        strBg:setPosition(ccp(ix,iy))
        bigBg:addChild(strBg,20)

        if info[7]==1 then
            strBg:setPosition(ccp(ix,iy))
        else
            strBg:setPosition(ccp(9999,9999))
        end

        --item
        local iconSp=self:getIcon(itemData,100,100)--G_getItemIcon(itemData,100,false,self.layerNum,nil,nil,nil,nil,nil,true)
        iconSp:setAnchorPoint(ccp(0.5,1))
        iconSp:setPosition(ccp(midX,sellMenu:getPositionY()-20))
        bigBg:addChild(iconSp,2)

        --zhe
        local hotIcon = CCSprite:createWithSpriteFrameName("acLighttower_zhe.png")
        hotIcon:setAnchorPoint(ccp(0,1))
        hotIcon:setScaleY(0.8)
        hotIcon:setScaleX(-0.8)
        hotIcon:setPosition(ccp(sellMenu:getPositionX()+hotIcon:getContentSize().width-22,sellMenu:getPositionY()))
        bigBg:addChild(hotIcon,10)

        local altSzie=25
        if G_isLongLanguage() then
            altSzie=20
        end
        local hotLab=GetTTFLabel(getlocal("ac_rewardTask_tab2_zhe",{zheNum*10}),altSzie)
        hotLab:setAnchorPoint(ccp(0,1))
        hotLab:setPosition(ccp(hotIcon:getContentSize().width-5,hotIcon:getContentSize().height-5))
        hotIcon:addChild(hotLab,1)
        hotLab:setScaleX(-1)
        hotLab:setColor(G_ColorYellow)

        local costStr2 = GetTTFLabel(curPrice,28)
        costStr2:setAnchorPoint(ccp(0.5,0))
        costStr2:setPosition(ccp(midX+10,sellMenu:getPositionY()-180))
        bigBg:addChild(costStr2)

        local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon:setAnchorPoint(ccp(1,0))
        goldIcon:setPosition(ccp(costStr2:getPositionX()-costStr2:getContentSize().width*0.5,costStr2:getPositionY()))
        bigBg:addChild(goldIcon)

        local costStr = GetTTFLabel(prePrice,22)
        costStr:setAnchorPoint(ccp(0.5,0))
        costStr:setPosition(ccp(costStr2:getPositionX(),costStr2:getPositionY()+costStr2:getContentSize().height))
        bigBg:addChild(costStr)
        costStr:setColor(G_ColorRed)

        local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
        rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
        rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()+10))
        rline:setAnchorPoint(ccp(0.5,0))
        bigBg:addChild(rline)
    end
end

function acArmorshopTab2:initCell2(cell)
    local vo=acArmorshopVoApi:getAcVo()
    local bigBg =LuaCCScale9Sprite:createWithSpriteFrameName("double11_bkg_tab2.png",CCRect(10,10,1,1),function()end)
    bigBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 300))
    bigBg:setAnchorPoint(ccp(0.5,1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth*0.5,self.cellH-520))
    cell:addChild(bigBg)

    local bkgW=bigBg:getContentSize().width
    local bkgH=bigBg:getContentSize().height
    local titleBkg1 = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
    titleBkg1:setPosition(ccp(bkgW*0.5,bkgH-2))
    titleBkg1:setAnchorPoint(ccp(0.5,1))
    bigBg:addChild(titleBkg1)

    local titleLb1 = GetTTFLabel(getlocal("ac_armorshop_tab2_lb2"),28)
    titleLb1:setAnchorPoint(ccp(0.5,0.5))
    titleLb1:setPosition(ccp(titleBkg1:getContentSize().width*0.5,titleBkg1:getContentSize().height*0.5))
    titleBkg1:addChild(titleLb1)

    local deSize=25
    if G_isLongLanguage() then
        deSize=20
    end
    local desc1 = GetTTFLabel(getlocal("ac_armorshop_tab2_lb4",{vo.zk,vo.discountRate*10}),deSize)
    desc1:setAnchorPoint(ccp(0.5,0.5))
    desc1:setColor(ccc3(255,185,19))
    desc1:setPosition(ccp(titleBkg1:getPositionX(),titleBkg1:getPositionY()-titleBkg1:getContentSize().height-20))
    bigBg:addChild(desc1)

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        
        local info=vo.shop2[tag]
        local prePrice=info[4]
        local curPrice=info[5]
        local hasNum=vo.dk

        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function buyHandler(isUse)
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.armorshop then
                        acArmorshopVoApi:updateData(sData.data.armorshop) 
                        FormatItem2(sData.data.armorshop.reward,true,true)
                        self:updateUI()
                    end
                end
                socketHelper:armorshop_buy(2,tag,isUse,realSwitchSubTab)
            end

            local itemData=FormatItem(info[1])[1]
            itemData.pic = self:getIcon(itemData,100,100)--G_getItemIcon(itemData,100,false)
            local usePrice=vo.discountRate*curPrice
            if vo.zk<1 then
                usePrice=0 
            end
            local td=acArmorshopSell2Dialog:new()
            td:init(buyHandler,usePrice,prePrice,curPrice,getlocal("ac_armorshop_tab2_lb7",{vo.zk,vo.discountRate*10}),itemData,self.layerNum+1)
        end
    end
    local cardUpbg = "double11_bkg_default.png"
    local cardDownBg = "double11_bkg_select.png"
    
    for i2=1,3 do
        local sellBtn=GetButtonItem(cardUpbg,cardDownBg,cardUpbg,touch,i2)
        sellBtn:setAnchorPoint(ccp(0,1))
        sellBtn:setTag(i2)

        local sellMenu=CCMenu:createWithItem(sellBtn)
        local xIdx=(i2-1)%3
        sellMenu:setPosition(ccp(20+185*xIdx,200))
        sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        bigBg:addChild(sellMenu)

        local info=vo.shop2[i2]
        local itemData=FormatItem(info[1])[1]
        local prePrice=info[4]
        local curPrice=info[5]
        local zheNum=info[6]
        local isBuy=info[7]==1
        local midX=sellMenu:getPositionX()+172*0.5

        --item
        local iconSp=self:getIcon(itemData,100,100)--G_getItemIcon(itemData,100,false,self.layerNum,nil,nil,nil,nil,nil,true)
        iconSp:setAnchorPoint(ccp(0.5,1))
        iconSp:setPosition(ccp(midX,sellMenu:getPositionY()-20))
        bigBg:addChild(iconSp,2)

        local strBg = LuaCCSprite:createWithSpriteFrameName("BlackAlphaBg.png",function()end)
        strBg:setTouchPriority(-(self.layerNum-1)*20-2)
        strBg:setAnchorPoint(ccp(0,1))
        strBg:setOpacity(150)
        strBg:setIsSallow(true)
        strBg:setScaleX(172/strBg:getContentSize().width)
        strBg:setScaleY(187/strBg:getContentSize().height)
        strBg:setPosition(ccp(20+185*xIdx,200))
        bigBg:addChild(strBg,20)
        
        if info[7]==1 then
            strBg:setPosition(ccp(20+185*xIdx,200))
        else
            strBg:setPosition(ccp(9999,9999))
        end

        --zhe
        local hotIcon = CCSprite:createWithSpriteFrameName("acLighttower_zhe.png")
        hotIcon:setAnchorPoint(ccp(0,1))
        hotIcon:setScaleY(0.8)
        hotIcon:setScaleX(-0.8)
        hotIcon:setPosition(ccp(sellMenu:getPositionX()+hotIcon:getContentSize().width-22,sellMenu:getPositionY()))
        bigBg:addChild(hotIcon,10)

        local altSzie=25
        if G_isLongLanguage() then
            altSzie=20
        end
        local hotLab=GetTTFLabel(getlocal("ac_rewardTask_tab2_zhe",{zheNum*10}),altSzie)
        hotLab:setAnchorPoint(ccp(0,1))
        hotLab:setPosition(ccp(hotIcon:getContentSize().width-5,hotIcon:getContentSize().height-5))
        hotIcon:addChild(hotLab,1)
        hotLab:setScaleX(-1)
        hotLab:setColor(G_ColorYellow)

        local costStr2 = GetTTFLabel(curPrice,28)
        costStr2:setAnchorPoint(ccp(0.5,0))
        costStr2:setPosition(ccp(midX+10,sellMenu:getPositionY()-180))
        bigBg:addChild(costStr2)

        local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon:setAnchorPoint(ccp(1,0))
        goldIcon:setPosition(ccp(costStr2:getPositionX()-costStr2:getContentSize().width*0.5,costStr2:getPositionY()))
        bigBg:addChild(goldIcon)

        local costStr = GetTTFLabel(prePrice,22)
        costStr:setAnchorPoint(ccp(0.5,0))
        costStr:setPosition(ccp(costStr2:getPositionX(),costStr2:getPositionY()+costStr2:getContentSize().height))
        bigBg:addChild(costStr)
        costStr:setColor(G_ColorRed)

        local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
        rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
        rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()+10))
        rline:setAnchorPoint(ccp(0.5,0))
        bigBg:addChild(rline)
    end
end

function acArmorshopTab2:getIcon(itemData,iconW,iconH)
    local pid=itemData.key
    if pid and propCfg[pid] and propCfg[pid].useGetArmor then
        local reward=G_rewardFromPropCfg(pid)
        return armorMatrixVoApi:getArmorMatrixIcon(reward[1].key,100,100)
    else
        return G_getItemIcon(itemData,iconW,false)
    end
end
