acRechargeFeedbackDialog=commonDialog:new()

function acRechargeFeedbackDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum

    self.height1=nil
    self.height2=nil
    self.height3=nil

    self.rewardBtn=nil
    self.cellWidth=570
    self.awardCont={}

    return nc
end

function acRechargeFeedbackDialog:initTableView()
    -- self.panelLineBg=LuaCCScale9Sprite:createWithSpriteFrameName("rechargePanelBg.png",CCRect(2,2,2,2),function ()end)
    -- self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-105))
    -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,100))
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local bkg = CCSprite:createWithSpriteFrameName("rechargeFeedback_blackBg.png")
    bkg:setScaleX(600/bkg:getContentSize().width)
    bkg:setScaleY((self.bgLayer:getContentSize().height - 120)/bkg:getContentSize().height)
    bkg:setAnchorPoint(ccp(0.5,0))
    bkg:setPosition(self.bgLayer:getContentSize().width/2,30)
    self.bgLayer:addChild(bkg,0)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-320),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,50))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    local function touchInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local td=smallDialog:new()
        local str1=getlocal("activity_rechargeFeedbackDialog_4")
        local str2=getlocal("activity_rechargeFeedbackDialog_5")
        local str3=getlocal("activity_rechargeFeedbackDialog_6")
        local tabStr={"","\n",str3,"\n",str2,"\n",str1,"","\n"}
        local colorTab={}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,colorTab)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touchInfo,11,nil,nil)
    local menu = CCMenu:createWithItem(menuItem)
    menu:setPosition(ccp(self.bgLayer:getContentSize().width-100,self.bgLayer:getContentSize().height-150))
    menu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(menu,3)
end

function acRechargeFeedbackDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local num=1
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.cellWidth,800)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local cellWidth=self.cellWidth
        local h = G_VisibleSizeHeight-100

        local topBkg = LuaCCScale9Sprite:createWithSpriteFrameName("rechargeFeedback_topBkg.png",CCRect(2,0,2,131),function ()end)
        topBkg:setAnchorPoint(ccp(0,1))
        topBkg:setContentSize(CCSizeMake(580,131))
        topBkg:setPosition(ccp(30,h))
        self.bgLayer:addChild(topBkg)

        local titleLb=GetTTFLabelWrap(getlocal("activity_timeLabel"),30,CCSizeMake(cellWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        titleLb:setAnchorPoint(ccp(0,1))
        titleLb:setPosition(ccp(40, h-10))
        self.bgLayer:addChild(titleLb,1)
        titleLb:setColor(G_ColorGreen)

        local vo=acRechargeFeedbackVoApi:getAcVo()
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
        local timeLb=GetTTFLabelWrap(timeStr,25,CCSizeMake(cellWidth-45,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        h = h - titleLb:getContentSize().height-10-timeLb:getContentSize().height/2
        timeLb:setAnchorPoint(ccp(0,0.5))
        timeLb:setPosition(ccp(40,h-5))
        self.bgLayer:addChild(timeLb,1)

        self:showTitle(self.bgLayer, h)
        h = 900
        self:showGold(cell, h)
        self:showAward(cell,h)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acRechargeFeedbackDialog:showTitle(cell, h)
    h = h - 30
    local titleBkg = CCSprite:createWithSpriteFrameName("rechargeFeedback_title.png")
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(ccp(0,h))
    cell:addChild(titleBkg)

    h = h - 10
    local numLb=GetTTFLabel(getlocal("activity_rechargeFeedbackDialog_0"),35)
    numLb:setAnchorPoint(ccp(0,1))
    numLb:setPosition(ccp(30,h-5))
    cell:addChild(numLb,1)
    numLb:setColor(G_ColorYellowPro)

    local _x = numLb:getContentSize().width+20+30
    local discount=acRechargeFeedbackVoApi:getDiscount()*100
    local numLb2=GetTTFLabel(discount.."%",50)
    numLb2:setAnchorPoint(ccp(0,1))
    numLb2:setPosition(ccp(_x,h+8))
    cell:addChild(numLb2,1)
    numLb2:setColor(G_ColorYellowPro)

    _x = _x + numLb2:getContentSize().width+2
    local iconSp = CCSprite:createWithSpriteFrameName("rechargeFeedback_gold.png")
    iconSp:setAnchorPoint(ccp(0,1))
    iconSp:setPosition(ccp(_x,h+18))
    cell:addChild(iconSp)
end

function acRechargeFeedbackDialog:showGold(cell, h)
    local costList = acRechargeFeedbackVoApi:getCost()
    local moneyList = acRechargeFeedbackVoApi:getMoney()
    h = h - 100
    for i=1,4 do
        local itemx = 5
        if(i==2 or i==4) then
            itemx = 280 + 15
        end
        local itemy = h
        if(i==3 or i==4) then
            itemy = h - 180
        end
        local bkg = CCSprite:createWithSpriteFrameName("rechargeFeedback_itemBkg.png")
        bkg:setAnchorPoint(ccp(0,1))
        bkg:setPosition(ccp(itemx, itemy))
        cell:addChild(bkg)

        -- local harvestNum = math.floor( costList[i] * acRechargeFeedbackVoApi:getDiscount() )
        -- local numLb = GetTTFLabel(costList[i].." + "..harvestNum,60)
        -- numLb:setAnchorPoint(ccp(0.5,1))
        -- numLb:setPosition(ccp(bkg:getContentSize().width*0.5, 120))
        -- bkg:addChild(numLb,1)
        -- numLb:setColor(G_ColorYellowPro)

        local harvestNum = math.floor( costList[i] * acRechargeFeedbackVoApi:getDiscount() )
        local discountValue = GetBMLabel(costList[i].."+"..harvestNum,G_GoldFontSrc2)
        discountValue:setScale(0.78)
        discountValue:setAnchorPoint(ccp(0.5, 1))
        discountValue:setPosition(ccp(bkg:getContentSize().width*0.5, 95))
        bkg:addChild(discountValue)

        local numLb = GetTTFLabel(getlocal("activity_rechargeFeedbackDialog_1",{moneyList[i]}),30)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(ccp(bkg:getContentSize().width*0.5, 40))
        bkg:addChild(numLb,1)
    end

    local function gotoCharge(tag,object)
        if self.tv:getScrollEnable()==false or self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end

    h = h - 360
    local gotoBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",gotoCharge,1,getlocal("recharge"),25,11)
    gotoBtn:setAnchorPoint(ccp(0.5,1))
    local gotoMenu=CCMenu:createWithItem(gotoBtn)
    gotoMenu:setPosition(ccp(self.cellWidth*0.5,h))
    gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(gotoMenu,1)
end

function acRechargeFeedbackDialog:showAward(cell, h)
    h = h - 560
    local bkg = CCSprite:createWithSpriteFrameName("rechargeFeedback_bkg.png")
    bkg:setAnchorPoint(ccp(0.5,1))
    bkg:setPosition(ccp(self.cellWidth*0.5+6,h))
    cell:addChild(bkg)

    local numLb=GetTTFLabel(getlocal("activity_rechargeFeedbackDialog_2"),30)
    numLb:setAnchorPoint(ccp(0,1))
    numLb:setPosition(ccp(25,h-10))
    cell:addChild(numLb,1)
    numLb:setColor(G_ColorYellowPro)

    local numLb=GetTTFLabel(getlocal("activity_rechargeFeedbackDialog_3"),20)
    numLb:setAnchorPoint(ccp(0,1))
    numLb:setPosition(ccp(25,h-55))
    cell:addChild(numLb,1)
    -- numLb:setColor(G_ColorYellowPro)

	local awardPool = acRechargeFeedbackVoApi:getReward()
	local award=FormatItem(awardPool,true,true)
	local len = SizeOfTable(award)
    self.awardCont={}
	for k,v in pairs(award) do
		local icon = G_getItemIcon(v,90,true,self.layerNum,nil,nil,nil,nil,nil,true)
		icon:ignoreAnchorPointForPosition(false)
		icon:setAnchorPoint(ccp(0,0))
		icon:setPosition(ccp((k-1)*120+60,15))
		icon:setIsSallow(false)
		icon:setTouchPriority(-(self.layerNum-1)*20-2)
		bkg:addChild(icon,1)
		icon:setTag(k)

        local re=v or {}
        table.insert(self.awardCont,{award=re})
	end

    local function rewardCallback(tag,object)
        if self.tv:getScrollEnable()==false or self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if acRechargeFeedbackVoApi:canReward()==true then
            local function rewardHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    for i=1,SizeOfTable(self.awardCont) do
                        v = self.awardCont[i].award
                        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                    end
                    local vo = acRechargeFeedbackVoApi:getAcVo()
                    vo.get = 1
                    local rewardTitle = getlocal("BossBattle_lookReward")
                    smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),rewardTitle,self.awardCont,true,true,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,true)
                    self.rewardBtn:setEnabled(false)
                    tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
                end
            end
            socketHelper:rechargefeedback(rewardHandler)
        end
    end
    self.rewardBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardCallback,1,getlocal("newGiftsReward"),25,11)
    self.rewardBtn:setAnchorPoint(ccp(0.5,1))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(self.cellWidth*0.5,h-220))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(rewardMenu,2)
    local vo = acRechargeFeedbackVoApi:getAcVo()
    if acRechargeFeedbackVoApi:canReward()==true then
        self.rewardBtn:setEnabled(true)
    else
        self.rewardBtn:setEnabled(false)
        -- if vo and vo.c and vo.c>0 then
        --     tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
        -- else
        -- end
    end
end

function acRechargeFeedbackDialog:update()
  self.tv:reloadData()
end

function acRechargeFeedbackDialog:tick()
    local vo=acRechargeFeedbackVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end

function acRechargeFeedbackDialog:dispose()
    self.bgLayer=nil
    self.layerNum=nil
    self.rewardBtn=nil
    self.cellWidth=nil
    self=nil
end





