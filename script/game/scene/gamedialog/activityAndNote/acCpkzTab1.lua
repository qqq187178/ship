acCpkzTab1={}

function acCpkzTab1:new()
    local nc={}
    nc.height=120
    nc.numberCell=0
    nc.tvHeight=0
    nc.extraW=400
    nc.extraLb=nil
    nc.totalLb=nil
    nc.donateBtn=nil
    nc.receiveBtn=nil
    nc.desTv=nil
    nc.extraGemsLb=nil
    nc.needGemsLb=nil
    nc.gemsNode=nil
    nc.gemsSp=nil

    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acCpkzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acCpkzTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie = CCSprite:create("boatImage/mainUi/activity/acBindcontinueRecharge_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(backSprie)

    local titleW = G_VisibleSizeWidth-40
    local titileH = backSprie:getContentSize().height

    local acVo = acCpkzVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,24)
    messageLabel:setColor(G_ColorYellowPro)
    messageLabel:setAnchorPoint(ccp(0,0))
    messageLabel:setPosition(ccp(12, 80))
    backSprie:addChild(messageLabel)

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),24)
    acLabel:setColor(G_ColorYellowPro)
    acLabel:setAnchorPoint(ccp(0,0))
    acLabel:setPosition(ccp(12, 85 + messageLabel:getContentSize().height))
    backSprie:addChild(acLabel)

    local vo=acCpkzVoApi:getAcVo()
    local descStr=getlocal("ac_cpkz_desc")
    if vo.appear and vo.appear==2 then
        descStr=getlocal("ac_cpkz_desc_v2")
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-100, 60),descStr,24,kCCTextAlignmentLeft)
    backSprie:addChild(desTv)
    desTv:setPosition(ccp(12,10))
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    desTv:setMaxDisToBottomOrTop(100)

    local function touch(tag,object)
        local sd=smallDialog:new()
        tabStr={"",getlocal("ac_cpkz_info3"),"\n",getlocal("ac_cpkz_info2"),"\n",getlocal("ac_cpkz_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)

    local vo=acCpkzVoApi:getAcVo()
    self.numberCell=SizeOfTable(vo.rewardTb)
    self.tvHeight=self.height*self.numberCell+30
    local tvTopY=G_VisibleSizeHeight-320-120-50-70

    local function callBack( ... )
        return self:eventHandler(...)
    end 
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,tvTopY),nil)
    self.bgLayer:addChild(self.tv,2)
    self.tv:setPosition(ccp(10,120))
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)

    local tvBkg =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    tvBkg:setAnchorPoint(ccp(0.5,0))
    tvBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50, tvTopY+20))
    tvBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, 110))
    self.bgLayer:addChild(tvBkg)

    local moneyNode=CCNode:create()
    moneyNode:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:addChild(moneyNode)
    moneyNode:setPosition(G_VisibleSizeWidth*0.5,self.tv:getPositionY()+tvTopY+15)
    local goldIconSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIconSp:setAnchorPoint(ccp(0,0.5))
    moneyNode:addChild(goldIconSp)
    local rechargeLabel = GetTTFLabel(getlocal("activity_baifudali_totalMoney"),25)
    rechargeLabel:setAnchorPoint(ccp(0,0.5))
    moneyNode:addChild(rechargeLabel)
    local moneyLabel=GetTTFLabel(tostring(vo.curPayNum),25)
    moneyLabel:setAnchorPoint(ccp(0,0.5))
    moneyLabel:setColor(G_ColorYellowPro)
    moneyNode:addChild(moneyLabel)
    self.moneyLabel=moneyLabel
    local mwidth=rechargeLabel:getContentSize().width+moneyLabel:getContentSize().width+goldIconSp:getContentSize().width
    local mheight=rechargeLabel:getContentSize().height
    moneyNode:setContentSize(CCSizeMake(mwidth,mheight))
    rechargeLabel:setPosition(ccp(0,mheight/2))
    goldIconSp:setPosition(ccp(rechargeLabel:getContentSize().width,mheight/2))
    moneyLabel:setPosition(ccp(goldIconSp:getPositionX()+goldIconSp:getContentSize().width,mheight/2))

    local function rechargeCallback(tag,object)
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    local rewardBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",rechargeCallback,nil,getlocal("activity_bindcontinueRecharge_recharge"),25,11)
    rewardBtn:setAnchorPoint(ccp(0.5,0))
    local rewardMenu=CCMenu:createWithItem(rewardBtn)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(rewardMenu)

    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    recordPoint.y=0
    self.tv:recoverToRecordPoint(recordPoint)

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topBg:setTouchPriority(-(self.layerNum-1)*20-4)
    local rect=CCSizeMake(640,180)
    topBg:setContentSize(rect)
    topBg:setOpacity(0)
    topBg:setAnchorPoint(ccp(0,0))
    topBg:setPosition(ccp(0,G_VisibleSizeHeight-350))
    self.bgLayer:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    bottomBg:setTouchPriority(-(self.layerNum-1)*20-4)
    local rect=CCSizeMake(640,120)
    bottomBg:setContentSize(rect)
    bottomBg:setOpacity(0)
    bottomBg:setAnchorPoint(ccp(0,0))
    bottomBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(bottomBg)
end

function acCpkzTab1:eventHandler( handler,fn,idx,cel )
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth-20,self.tvHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acCpkzVoApi:getAcVo()
        local height = self.height
        local totalW = G_VisibleSizeWidth-20
        local totalH = self.tvHeight
        local spaceH = 20

        for i=1,self.numberCell do
            local spWidth=210
            local posY=self.height/2+(i-1)*height+spaceH
            local state=vo.drawTb[i]
            -- 判断 条件不足  可领取  已领取
            if state==2 then
                local rightIcon=CCSprite:createWithSpriteFrameName("IconCheck.png")
                rightIcon:setAnchorPoint(ccp(0.5,0.5))
                rightIcon:setPosition(ccp(520,posY))
                cell:addChild(rightIcon,1)
            elseif state==1 then
                local function receiveHandler(tag,object)
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
                        end
                        PlayEffect(audioCfg.mouseClick)
                        
                        local function realSwitchSubTab(fn,data)
                              local ret,sData=base:checkServerData(data)
                              if ret==true and sData.data.cpkz then
                                  FormatItem2(sData.data.cpkz.reward,true,true)
                                  acCpkzVoApi:updata(sData.data.cpkz)
                                  self:updateUI()
                              end
                        end
                        socketHelper:cpkz_creward(tag,realSwitchSubTab)
                    end               
                end
                local getBtn = GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",receiveHandler,i,"",30)
                getBtn:setScale(0.7)
                local btnMenu=CCMenu:createWithItem(getBtn)
                btnMenu:setPosition(ccp(520,posY))
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(btnMenu,1)
            else
                local strtip="noReached"
                if acCpkzVoApi:acIsStop()==true then
                    strtip="activity_over"
                end

                local hasRewardLb = GetTTFLabelWrap(getlocal(strtip),25,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                hasRewardLb:setPosition(ccp(520,posY))
                cell:addChild(hasRewardLb)
            end
            
            -- 刻度线
            local keduSp = CCSprite:createWithSpriteFrameName("acBind_totalrecharge_line.png")
            keduSp:setPosition(60,i*self.height+spaceH)
            cell:addChild(keduSp,3)

            --充值等级
            local numBgSp = CCSprite:createWithSpriteFrameName("acBind_totalrecharge_propArr.png")
            numBgSp:setAnchorPoint(ccp(0,1))
            numBgSp:setPosition(70,i*self.height+2+spaceH)
            cell:addChild(numBgSp,3)

            local numLb=GetTTFLabel(vo.rewardTb[i].rechargeNum,22)
            numLb:setPosition(numBgSp:getContentSize().width/2+5,numBgSp:getContentSize().height/2)
            numBgSp:addChild(numLb)
                    
            local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSprite:setScaleX((totalW + 30)/lineSprite:getContentSize().width)
            lineSprite:setPosition(ccp((totalW + 30)/2 + 30,0+(i-1)*height+spaceH))
            cell:addChild(lineSprite)

            local rewards={}
            rewards=FormatItem(vo.rewardTb[i].gift, nil, true)
            for k,v in pairs(rewards) do
                local icon,scale=G_getItemIcon(v,80,true,self.layerNum)
                if icon and scale then
                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    cell:addChild(icon,2)
                    icon:setPosition(200+(k-1)*90, posY)

                    local numLabel=GetTTFLabel("x"..v.num,21)
                    numLabel:setAnchorPoint(ccp(1,0))
                    numLabel:setPosition(icon:getContentSize().width-5, 5)
                    numLabel:setScale(1/scale)
                    icon:addChild(numLabel,1)
                end 
            end
        end

        local barWidth=self.numberCell*self.height
        local barSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acBind_totalrecharge_propbkg2.png", CCRect(42,42,2,2),function()end)
        barSprie:setContentSize(CCSizeMake(86,totalH))
        barSprie:setPosition(ccp(60,totalH/2))
        cell:addChild(barSprie,1)

        AddProgramTimer(cell,ccp(60,barWidth/2+spaceH),11,12,nil,"acBind_totalrecharge_propbkg.png","acBind_totalrecharge_propbkg3.png",13,1,1,nil,ccp(0,1))
        local per=self:getper()/totalH * 100
        local timerSpriteLv=cell:getChildByTag(11)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        timerSpriteLv:setScaleX((barWidth)/timerSpriteLv:getContentSize().width)
        timerSpriteLv:setRotation(-90)
        local bg = cell:getChildByTag(13)
        bg:setScaleY((barWidth)/bg:getContentSize().height)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acCpkzTab1:getper()
    local vo=acCpkzVoApi:getAcVo()
    local curNum=vo.curPayNum
    local maxNum=vo.maxPayNum
    for k,v in pairs(vo.rewardTb) do
        local curR=v.rechargeNum
        if curR>=maxNum then
            return self.tvHeight
        end

        local nextR=vo.rewardTb[k+1].rechargeNum
        if curNum<curR then
            return curNum/curR*self.height
        end
        if curNum>=curR and curNum<nextR then
            local addH=(curNum-curR)/(nextR-curR)*self.height
            return (self.height+3)*k+addH
        end
    end
    return 0
end

function acCpkzTab1:updateUI()
    if self.tv then
        local vo=acCpkzVoApi:getAcVo()
        self.moneyLabel:setString(vo.curPayNum)

        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acCpkzTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
end