acSyzsBuyDialog = smallDialog:new()

function acSyzsBuyDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acSyzsBuyDialog:init(layerNum,callback)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 680)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_syzs_lb2"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local vo=acSyzsVoApi:getAcVo()
    local cfg=vo.acCfg
    self.tvW=self.bgSize.width
    self.tvH=70
    self.tvLen=#cfg.taskList
    local sy=self.bgSize.height-80

    local bkg3 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_syzs_bbb3.png",CCRect(1,1,1,1),function () end)
    bkg3:setContentSize(CCSizeMake(self.tvW,295))
    bkg3:setAnchorPoint(ccp(0,1))
    bkg3:setPosition(0,sy-25)
    self.bgLayer:addChild(bkg3)

    local bkg4=LuaCCSprite:createWithSpriteFrameName("ac_syzs_bbb2.png",function()end)
    bkg4:setPosition(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height)
    bkg4:setAnchorPoint(ccp(0.5,0))
    bkg4:setScaleX(4)
    bkg3:addChild(bkg4)

    self:initTop(sy)

    sy=sy-250-70
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,250),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,sy)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)

    -- local reward={syzs={{syzs_a1=1,index=1},}}
    -- local item=FormatItem(reward)[1]
    -- local icon = G_getItemIcon(item,80,true,self.layerNum+1)
    -- icon:setAnchorPoint(ccp(0,0))
    -- icon:setPosition(100,200)
    -- icon:setTouchPriority(-(self.layerNum-1)*20-4)
    -- self.bgLayer:addChild(icon)

    self:initSlider()
end

function acSyzsBuyDialog:initTop(sy)
    local fs=G_getLS(22,18)
    local descLb=GetTTFLabelWrap(getlocal("ac_syzs_lb3"),fs,CCSizeMake(self.bgSize.width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(20,sy)
    descLb:setColor(ccc3(227,139,105))
    self.bgLayer:addChild(descLb)

    local leftLb=GetTTFLabelWrap(getlocal("ac_syzs_lb1"),fs,CCSizeMake(self.bgSize.width*0.4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    leftLb:setAnchorPoint(ccp(0.5,0.5))
    leftLb:setPosition(ccp(self.bgSize.width*0.3,sy-50))
    leftLb:setColor(ccc3(101,227,254))
    self.bgLayer:addChild(leftLb)

    local rightLb=GetTTFLabelWrap(getlocal("ac_syzs_lb2"),fs,CCSizeMake(self.bgSize.width*0.4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rightLb:setAnchorPoint(ccp(0.5,0.5))
    rightLb:setPosition(ccp(self.bgSize.width*0.7,sy-50))
    rightLb:setColor(ccc3(101,227,254))
    self.bgLayer:addChild(rightLb)
end

function acSyzsBuyDialog:initSlider()
    local vo=acSyzsVoApi:getAcVo()
    local cfg=vo.acCfg
    local oneGem=cfg.diamondNeed
    local hasGem=playerVoApi:getGems()
    local buiedNum=vo.buynum or 0
    local buyMax=cfg.countMax-buiedNum
    local buyGemMax=math.floor(hasGem/oneGem)
    local maxNum=math.min(buyGemMax,buyMax)
    local minNum=math.min(1,maxNum)
    self.curBuyNum=minNum

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.hasLb then
            self.curBuyNum=count
            self.hasLb:setString("x"..count.." "..getlocal("ac_syzs_item_name"))
            self.costLb:setString(count*oneGem)
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue( maxNum );
    slider:setValue(1);
    slider:setPosition(ccp(self.bgSize.width*0.5,155))
    self.bgLayer:addChild(slider,2)

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-15,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+15,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local function sureFun()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.syzs then
                acSyzsVoApi:updata(sData.data.syzs)

                local playerGem=playerVoApi:getGems()
                playerVoApi:setGems(playerGem-self.curBuyNum*oneGem)

                FormatItem2(sData.data.syzs.reward,true,true)
                G_dadian2("ac_syzs_buy",1)
                if self.callback then
                    self.callback()
                end
                self:close()
            end
        end
        socketHelper:syzs_buy(self.curBuyNum,realSwitchSubTab)
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("youhua_buyNum"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,10))
    self.bgLayer:addChild(btn2)

    local lastLb = GetTTFLabel(getlocal("ac_syzs_lb13",{cfg.countMax-vo.buynum}), 22)
    lastLb:setAnchorPoint(ccp(0,0.5))
    lastLb:setPosition(20,250)
    self.bgLayer:addChild(lastLb)

    local hasIcon = CCSprite:createWithSpriteFrameName("ac_syzs_item.png")
    hasIcon:setScale(0.6)
    hasIcon:setAnchorPoint(ccp(1,0.5))
    hasIcon:setPosition(self.tvW*0.5,210)
    self.bgLayer:addChild(hasIcon)

    local hasLb = GetTTFLabel("x"..minNum.." "..getlocal("ac_syzs_item_name"), G_getLS(25,18))
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(hasIcon:getPositionX(),hasIcon:getPositionY())
    self.bgLayer:addChild(hasLb)
    self.hasLb=hasLb

    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setAnchorPoint(ccp(1,0.5))
    goldIcon:setScale(1.2)
    goldIcon:setPosition(self.tvW*0.5-10,100)
    self.bgLayer:addChild(goldIcon)

    local costLb = GetTTFLabel(minNum*oneGem, 28)
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(costLb)
    costLb:setPosition(self.bgSize.width*0.5, goldIcon:getPositionY())
    self.costLb=costLb

    if maxNum<1 then
        btnItem2:setEnabled(false)
    end
end

function acSyzsBuyDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acSyzsVoApi:getAcVo()
    local info=vo.acCfg.taskList

    local cellH=self.tvH-5
    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    cellBkg:setContentSize(CCSizeMake(self.tvW, self.tvH-5))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setOpacity(0)
    cellBkg:setPosition(0,5)
    cell:addChild(cellBkg)

    -- for k1,v1 in pairs(info) do
        local v1=info[idx+1]
        local tkTb=vo.task and vo.task[idx+1] or {0,0}
        local p1=FormatNumber(tkTb[1]%v1.num)
        local p2=FormatNumber(v1.num)
        local taskName=G_getTaskName(v1.type, {p1,p2}, getlocal("ac_syzs_lb6",{v1.reward.syzs.syzs_a1}))
        local taskLb=GetTTFLabelWrap(taskName,18,CCSizeMake(360,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        taskLb:setAnchorPoint(ccp(0, 0.5))
        taskLb:setPosition(10,self.tvH*0.5)
        cellBkg:addChild(taskLb)

        local maxLb=GetTTFLabel(getlocal("ac_redbagback_lb3",{tkTb[2],v1.maxNum}),20)
        maxLb:setAnchorPoint(ccp(1, 0.5))
        maxLb:setPosition(cellBkg:getContentSize().width-120,taskLb:getPositionY())
        cellBkg:addChild(maxLb)

        if tkTb[2]<v1.maxNum then
            local function gotoFun()
                self:close()
                G_goToDialog(v1.type,self.layerNum+1,true)
            end
            local gotoItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,2,getlocal("ac_lighttower_tab1_btn2"),30)
            gotoItem:setAnchorPoint(ccp(1,0.5))
            gotoItem:setScale(0.5)
            local gotoMenu=CCMenu:createWithItem(gotoItem)
            gotoMenu:setPosition(self.tvW-15,taskLb:getPositionY())
            gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2);
            cellBkg:addChild(gotoMenu)
        else
            local overLb=GetTTFLabel(getlocal("activity_wanshengjiedazuozhan_complete"),G_getLS(20,16))
            overLb:setAnchorPoint(ccp(0.5, 0.5))
            overLb:setPosition(self.tvW-50,taskLb:getPositionY())
            cellBkg:addChild(overLb)
        end

        local lineSp =LuaCCScale9Sprite:createWithSpriteFrameName("ac_syzs_bbb.png",CCRect(1, 1, 1, 1),function()end)
        lineSp:setContentSize(CCSizeMake(600,lineSp:getContentSize().height))
        lineSp:setAnchorPoint(ccp(0.5,0))
        lineSp:setPosition(self.tvW*0.5,0)
        cellBkg:addChild(lineSp)
    -- end

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end
