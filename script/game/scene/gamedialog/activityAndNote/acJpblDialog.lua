acJpblDialog=commonDialog:new()

function acJpblDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.tv =nil

    local pX,pY,sX,sY=457,G_VisibleSizeHeight-427,92,92
    self.pos={ --[[17]]{pX-sX*1.5,pY+35,1},
               --[[1]]{pX,pY,1},
               --[[2]]{pX+sX,pY-sY*0,1},--右上角
               --[[3]]{pX+sX,pY-sY*1,1},
               --[[4]]{pX+sX,pY-sY*2,1},
               --[[5]]{pX+sX,pY-sY*3,2},
               --[[6]]{pX+sX,pY-sY*4,1},--右下角
               --[[7]]{pX,pY-sY*4,1},
               --[[8]]{pX-sX*1,pY-sY*4,1},
               --[[9]]{pX-sX*2,pY-sY*4,1},
               --[[10]]{pX-sX*3,pY-sY*4,1},
               --[[11]]{pX-sX*4,pY-sY*4,1},--左下角
               --[[12]]{pX-sX*4,pY-sY*3,2},
               --[[13]]{pX-sX*4,pY-sY*2,1},
               --[[14]]{pX-sX*4,pY-sY*1,1},
               --[[15]]{pX-sX*4,pY-sY*0,1},--左上角
               --[[16]]{pX-sX*3,pY,1},
               
            }
    self.curIdx=1
    self.itemGotIcon={}
    self.itemGotCheck={}
    self.award={}
    self.yOffset=35
    self.useMoney=0

    return nc;

end

function acJpblDialog:initTableView()
    local function jpblRefreshCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        --print_r(sData,"jpblRefreshCallback")
        if ret==true then
            local acVo=acJpblVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.jpbl)
            self:initJpblDialog()
        end
    end
    socketHelper:jpbl_refresh(jpblRefreshCallback)
    
end

function acJpblDialog:initJpblDialog()
    local acVo=acJpblVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    if(self.bgLayer==nil)then
        return
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/acJpbl_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setScaleY((G_VisibleSizeHeight-100)/xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-85))
    self.bgLayer:addChild(xxBkg)

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-90))
    self.panelLineBg:setContentSize(CCSizeMake(600,850+yPosOffset))

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            self.sign:stopAllActions()
            self.bgLayer:stopAllActions()
            local function btnEnableDelay()
                self.hitBtn:setEnabled(true)
            end
            local delay=CCDelayTime:create(0.5)
            local callFunc2=CCCallFuncN:create(btnEnableDelay)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc2)
            local seq=CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
            
            G_showRewardTip(self.award,true)
            self:updateUI()
            self.award={}

            if(self.targetIdx==1)then
                self.targetIdx=17
            else
                self.curIdx=self.targetIdx-1
            end
            self.sign:setPosition(ccp(self.pos[self.curIdx][1],self.pos[self.curIdx][2]-yPosOffset/2-self.yOffset))
            if(self.curIdx==1)then
                self.sign:setContentSize(CCSizeMake(188,184))
            else
                self.sign:setContentSize(CCSizeMake(100,100))
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,10)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acJpbl_descBg.png",CCRect(7,8,34,31),function () end)
    backSprie:setContentSize(CCSizeMake(575,125))
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-156-yPosOffset/3))
    self.bgLayer:addChild(backSprie)
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..":"..timeStr,20)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-120-yPosOffset/3))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(ccc3(255,180,0))

    local exchangeItem = FormatItem(acVo.exchangeItem,false)[1]
    local desTv,desLabel=G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-90-50,56),getlocal("ac_Jpbl_desc_up",{exchangeItem.name}),20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(90/2,G_VisibleSizeHeight-200-yPosOffset/3))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        tabStr={" ",getlocal("ac_Jpbl_notice3",{exchangeItem.name})," ",getlocal("ac_Jpbl_notice2")," ",getlocal("ac_Jpbl_notice1",{exchangeItem.name})," "}
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-70,G_VisibleSizeHeight-130-yPosOffset/3))
    self.bgLayer:addChild(menuDesc)

    local gemsSpUp=CCSprite:createWithSpriteFrameName("acJpbl_bomb.png")
    gemsSpUp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(gemsSpUp)
    -- gemsSpUp:setPosition(ccp(500,G_VisibleSizeHeight-320))
    self.gemsSpUp=gemsSpUp

    local bombLb=GetTTFLabel("x999",18)
    bombLb:setAnchorPoint(ccp(1,1))
    bombLb:setPosition(ccp(540, G_VisibleSizeHeight-320-yPosOffset/2-self.yOffset))
    self.bgLayer:addChild(bombLb)
    bombLb:setColor(ccc3(255,255,255))
    self.bombLb=bombLb

    local function touch1(tag,buyNum)
        local pid="p"..tag
        local prop2=propCfg[pid]
        local function touchBuy()
            local function callbackBuyprop(fn,data)
                if base:checkServerData(data)==true then
                    --统计购买物品
                    statisticsHelper:buyItem(pid,prop2.gemCost,buyNum,prop2.gemCost)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{getlocal(prop2.name)}),28)
                    self:updateUI()
                end
            end
            socketHelper:buyProc(tag,callbackBuyprop,buyNum,"jpbl")
        end
       
        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

      
        local totalCost = tonumber(prop2.gemCost) * buyNum
        if playerVo.gems<totalCost then
            local num=totalCost - playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{totalCost,playerVo.gems,num}),nil,self.layerNum+1)
        else
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_limitdiscount_buyPropTip",{totalCost,buyNum,getlocal(prop2.name)}),nil,self.layerNum+1)
        end
    end

    local function buyBombCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local acVo=acJpblVoApi:getAcVo()
        local exchangeItem = FormatItem(acVo.exchangeItem,false)[1]
        local function buyNumProps(num)
            touch1(exchangeItem.id,num)
        end
        local pid=exchangeItem.key
        local prop1=propCfg[pid]

        local exchangeItem = FormatItem(acVo.exchangeItem,false)[1]
        local bombNum=acVo.itemNeed[#acVo.l+1]-bagVoApi:getItemNumId(exchangeItem.id)--需要手雷数
    
        local itemData={p={}}
        itemData.p[pid]=1
        local itemTb=FormatItem(itemData,false)
        local costTb = {}
        costTb["gem"] =prop1.gemCost
        smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,itemTb[1],costTb,buyNumProps,999,bombNum)
    end  
    local buyBombBtn=GetButtonItem("acJpbl_plus1.png","acJpbl_plus2.png","acJpbl_plus2.png",buyBombCallback,6,"+",22,7)
    buyBombBtn:setAnchorPoint(ccp(0.5,0.5))
    local buyBombMenu=CCMenu:createWithItem(buyBombBtn)
    buyBombMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    buyBombMenu:setPosition(ccp(575,G_VisibleSizeHeight-320-yPosOffset/2-self.yOffset))
    self.bgLayer:addChild(buyBombMenu)

    local leftLb=GetTTFLabel(getlocal("ac_jpbl_left",{999}),20)
    leftLb:setAnchorPoint(ccp(0.5,0.5))
    leftLb:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-240-yPosOffset/2-self.yOffset))
    self.bgLayer:addChild(leftLb,1)
    leftLb:setColor(ccc3(255,255,255))
    self.leftLb=leftLb
    local leftBg=LuaCCScale9Sprite:createWithSpriteFrameName("acJpbl_midBg.png",CCRect(11,11,39,34),function () end)
    leftBg:setContentSize(CCSizeMake(leftLb:getContentSize().width+30,leftLb:getContentSize().height+30))
    leftBg:setAnchorPoint(ccp(0.5,0.5))
    leftBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-240-yPosOffset/2-self.yOffset))
    self.bgLayer:addChild(leftBg)

    local arrow=CCSprite:createWithSpriteFrameName("acJpbl_arrow.png")
    arrow:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(arrow)
    arrow:setPosition(ccp(leftBg:getPositionX(),leftBg:getPositionY()-leftBg:getContentSize().height/2+11))

    local fontSize1 = 22
    local fontSize2 = 20
    if G_isLongLanguage()==true then
        fontSize1 = 16
        fontSize2 = 16
    end
    local descLb=GetTTFLabelWrap(getlocal("ac_jpbl_desc"),fontSize1,CCSize(285,60),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-530-yPosOffset/2-self.yOffset))
    self.bgLayer:addChild(descLb,1)
    descLb:setColor(ccc3(228,220,185))
    local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("acJpbl_downBg.png",CCRect(4,5,32,31),function () end)
    descBg:setContentSize(CCSizeMake(descLb:getContentSize().width+30,descLb:getContentSize().height+30))
    descBg:setAnchorPoint(ccp(0.5,0.5))
    descBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-530-yPosOffset/2-self.yOffset))
    self.bgLayer:addChild(descBg)

    local noticeLb=GetTTFLabelWrap(getlocal("ac_jpbl_notice"),fontSize2,CCSize(285,60),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    noticeLb:setAnchorPoint(ccp(0.5,0))
    noticeLb:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-630-yPosOffset/2-self.yOffset-20))
    self.bgLayer:addChild(noticeLb)
    noticeLb:setColor(ccc3(244,219,6))

    -- local countLb=GetTTFLabel(getlocal("ac_jpbl_count",{100}),20)
    -- countLb:setAnchorPoint(ccp(0,0.5))
    -- countLb:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-635))
    -- self.bgLayer:addChild(countLb)
    -- countLb:setColor(ccc3(255,255,255))

    local bombUseLb=GetTTFLabel(999,20)
    bombUseLb:setAnchorPoint(ccp(1,0.5))
    bombUseLb:setPosition(ccp(460,G_VisibleSizeHeight-690-yPosOffset/2-self.yOffset))
    self.bgLayer:addChild(bombUseLb,2)
    bombUseLb:setColor(ccc3(255,255,255))
    self.bombUseLb=bombUseLb

    local gemsSp=CCSprite:createWithSpriteFrameName("acJpbl_bomb.png")
    gemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(gemsSp,2)
    -- gemsSp:setPosition(ccp(460-bombUseLb:getContentSize().width-5,G_VisibleSizeHeight-690))
    self.gemsSp=gemsSp

    local function hitCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local acVo=acJpblVoApi:getAcVo()
        local function jpblLottery()
            local function jpblLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                --print_r(sData,"jpblLotteryCallback")
                if ret==true then
                    playerVoApi:setGems(playerVoApi:getGems()-self.useMoney)
                    self.useMoney=0

                    acVo:updateSpecialData(sData.data.jpbl)
                    self.award={}
                    for k,v in pairs(sData.data.jpbl.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        if(obj.type=="p")then
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                        end
                    end

                    local function playCallBack()
                        G_showRewardTip(self.award,true)
                        self:updateUI()
                        self.award={}
                        self.hitBtn:setEnabled(true)
                    end

                    -- self:playAction(math.random(17))
                    self:playAction(tonumber(sData.data.jpbl.item),playCallBack)
                end
            end
            self.hitBtn:setEnabled(false)
            socketHelper:jpbl_lottery(jpblLotteryCallback)
        end

        local exchangeItem = FormatItem(acVo.exchangeItem,false)[1]
        local bombNum=acVo.itemNeed[#acVo.l+1]-bagVoApi:getItemNumId(exchangeItem.id)--需要手雷数
        local price=propCfg[exchangeItem.key].gemCost --每个手雷价格

        local function touchBuy()
            jpblLottery()
        end

        local function buyGems()
            local function gotoBuyGems()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end

            if playerVo.gems<price*bombNum then
                local num=price*bombNum-playerVo.gems
                local smallD=smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoBuyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{price*bombNum,playerVo.gems,num}),nil,self.layerNum+1)
            else
                self.useMoney=price*bombNum
                touchBuy()
            end
        end

        if bagVoApi:getItemNumId(exchangeItem.id)<acVo.itemNeed[#acVo.l+1] then --手雷不足
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("ac_jpbl_bombNotEnough",{price*bombNum,bombNum}),nil,self.layerNum+1)
        else
            touchBuy()
        end
    end  
    local btnFsize=36
    if G_isLongLanguage() then
        btnFsize=25
    end
    local hitBtn=GetButtonItem("acJpbl_btn1.png","acJpbl_btn2.png","acJpbl_btn2.png",hitCallback,6,getlocal("ac_jpbl_btn"),btnFsize,7,11)
    hitBtn:setAnchorPoint(ccp(0.5,0.5))
    self.hitBtn=hitBtn
    local hitMenu=CCMenu:createWithItem(hitBtn)
    hitMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    hitMenu:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-690-yPosOffset/2-self.yOffset))
    self.bgLayer:addChild(hitMenu)

    local pos=self.pos
    local award=FormatItem(acVo.pool,_,true)
    for i=1,17 do
        local itemGotIcon=LuaCCScale9Sprite:createWithSpriteFrameName("acJpbl_iconFrame.png",CCRect(1,1,8,8),function()end)
        -- local itemGotIcon=CCSprite:createWithSpriteFrameName("acJpbl_iconFrame.png")
        itemGotIcon:setAnchorPoint(ccp(0.5,0.5))
        itemGotIcon:setPosition(ccp(pos[i][1],pos[i][2]-yPosOffset/2-self.yOffset))
        self.bgLayer:addChild(itemGotIcon,2)
        self.itemGotIcon[i]=itemGotIcon

        local checkIcon=CCSprite:createWithSpriteFrameName("acJpbl_sign.png")
        checkIcon:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(checkIcon,3)
        checkIcon:setPosition(pos[i][1],pos[i][2]-yPosOffset/2-self.yOffset)
        self.itemGotCheck[i]=checkIcon

        if(i==1)then
            local bigIconBg=CCSprite:createWithSpriteFrameName("acJpbl_box3.png")
            bigIconBg:setAnchorPoint(ccp(0.5,0.5))
            self.bgLayer:addChild(bigIconBg)
            bigIconBg:setPosition(pos[i][1],pos[i][2]-yPosOffset/2-self.yOffset)

            local superEquipInfo=FormatItem(acVo.bigReward)
            superEquipInfo[1].iconbg=""
            local superEquipIcon=G_getItemIcon(superEquipInfo[1],140,true,self.layerNum)
            superEquipIcon:setAnchorPoint(ccp(0.5,0.5))
            superEquipIcon:setTouchPriority(-(self.layerNum-1)*20-5)
            self.bgLayer:addChild(superEquipIcon,1)
            superEquipIcon:setPosition(pos[i][1],pos[i][2]-yPosOffset/2-self.yOffset)

            itemGotIcon:setContentSize(CCSizeMake(163,163))

            local particle = CCParticleSystemQuad:create("public/acJpbl_reward.plist")
            particle:setPositionType(kCCPositionTypeGrouped)
            self.bgLayer:addChild(particle)
            particle:setPosition(ccp(pos[i][1],pos[i][2]-bigIconBg:getContentSize().height/2-yPosOffset/2-self.yOffset))
        else
            local iconBg=CCSprite:createWithSpriteFrameName("acJpbl_box".. pos[i][3] ..".png")
            iconBg:setAnchorPoint(ccp(0.5,0.5))
            self.bgLayer:addChild(iconBg)
            iconBg:setPosition(ccp(pos[i][1],pos[i][2]-yPosOffset/2-self.yOffset))

            local icon,iconScale=G_getItemIcon(award[i],75,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-5)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(pos[i][1],pos[i][2]-yPosOffset/2-self.yOffset))
            self.bgLayer:addChild(icon)

            local numLabel=GetTTFLabel("x"..award[i].num,18/iconScale)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,0)
            icon:addChild(numLabel,1)

            itemGotIcon:setContentSize(CCSizeMake(86,86))
        end
    end

    local pos=self.pos
    local sign=LuaCCScale9Sprite:createWithSpriteFrameName("acJpbl_choose.png",CCRect(28,28,55,55),function () end)
    sign:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(sign,9)
    sign:setPosition(ccp(pos[1][1],pos[1][2]-yPosOffset/2-self.yOffset))
    self.sign=sign
    self:setChooseFrame()

    self:updateUI()
end

function acJpblDialog:isItemGot(idx)
    local acVo=acJpblVoApi:getAcVo()
    if(next(acVo.l)==nil)then
        return false
    end
    for k,v in pairs(acVo.l) do
        if(v==idx)then
            return true
        end
    end
    return false
end

function acJpblDialog:updateUI()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()== true then
        yPosOffset=1136-960
    end
    local acVo=acJpblVoApi:getAcVo()
    self.leftLb:setString(getlocal("ac_jpbl_left",{#self.pos-#acVo.l}))

    local exchangeItem = FormatItem(acVo.exchangeItem,false)[1]
    self.bombLb:setString("x"..bagVoApi:getItemNumId(exchangeItem.id))
    self.gemsSpUp:setPosition(ccp(540-self.bombLb:getContentSize().width,G_VisibleSizeHeight-320-yPosOffset/2-self.yOffset))

    self.bombUseLb:setString(acVo.itemNeed[#acVo.l+1])
    self.gemsSp:setPosition(ccp(460-self.bombUseLb:getContentSize().width,G_VisibleSizeHeight-690-yPosOffset/2-self.yOffset))

    for i=1,17 do
        self.itemGotIcon[i]:setVisible(self:isItemGot(i))
        self.itemGotCheck[i]:setVisible(self:isItemGot(i))
    end
end

function acJpblDialog:setChooseFrame()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local sign = self.sign
    local pos=self.pos
    local curIdx = self.curIdx

    if(curIdx==#self.pos+1)then
        curIdx=1
    end

    if(sign)then
        sign:setPosition(ccp(pos[curIdx][1],pos[curIdx][2]-yPosOffset/2-self.yOffset))
        if(curIdx==1)then
            sign:setContentSize(CCSizeMake(188,184))
        else
            sign:setContentSize(CCSizeMake(100,100))
        end
    end
end

function acJpblDialog:moveToNext(callback)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local pos=self.pos

    self:setChooseFrame()
    self.curIdx=self.curIdx+1

    -- print(self.delay,self.targetIdx,self.curIdx)
    self.delay=self.delay+0.015
    if(self.delay>0.3 and self.curIdx==self.targetIdx)then
        self.sign:stopAllActions()

        local bomb=CCSprite:createWithSpriteFrameName("acJpbl_bomb.png")
        bomb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(bomb,10)
        bomb:setPosition(self.gemsSp:getPositionX(),self.gemsSp:getPositionY()) 

        local function bombCallback()
            local  boomArr=CCArray:create()
            for kk=1,27 do
                local nameStr="newDestory2_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                boomArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(boomArr)
            animation:setDelayPerUnit(0.04)
            local animate1=CCAnimate:create(animation)
            bomb:runAction(animate1)
            
            local function bombFinishCallback( ... )
                if(self.curIdx==6+1 or self.curIdx==13+1)then
                    local specialFrame=LuaCCScale9Sprite:createWithSpriteFrameName("acJpbl_choose.png",CCRect(28,28,55,55),function () end)
                    specialFrame:setContentSize(CCSizeMake(100,100))
                    specialFrame:setAnchorPoint(ccp(0.5,0.5))
                    self.bgLayer:addChild(specialFrame,10)
                    specialFrame:setPosition(ccp(pos[self.curIdx-1][1],pos[self.curIdx-1][2]-yPosOffset/2-self.yOffset)) 
                    specialFrame:setScale(2)

                    local function specialRewardEffectCallback()
                        bomb:removeFromParentAndCleanup(true)
                        specialFrame:removeFromParentAndCleanup(true)
                    end

                    local acArr=CCArray:create()
                    local scale=CCScaleTo:create(0.3,1,1)
                    acArr:addObject(scale)
                    local callFunc2=CCCallFuncN:create(specialRewardEffectCallback)
                    acArr:addObject(callFunc2)
                    local seq=CCSequence:create(acArr)
                    specialFrame:runAction(seq)
                else
                    bomb:removeFromParentAndCleanup(true)
                end
            end
            local acArr=CCArray:create()
            local delay=CCDelayTime:create(23*0.04)
            acArr:addObject(delay)
            local callFunc2=CCCallFuncN:create(bombFinishCallback)
            acArr:addObject(callFunc2)
            local seq=CCSequence:create(acArr)
            bomb:runAction(seq)

            callback()
        end

        local targetIdx = self.curIdx-1
        if(targetIdx>#pos)then
            targetIdx=1
        end
        local acArr=CCArray:create()
        -- local move=CCMoveTo:create(1,ccp(pos[targetIdx][1],pos[targetIdx][2]))
        -- acArr:addObject(move)

        local spawnMove = CCMoveTo:create(1,ccp(pos[targetIdx][1],pos[targetIdx][2]-yPosOffset/2-self.yOffset+10))
        local spawnRotation = CCRotateBy:create(1,360*4)
        local acArr2 = CCArray:create()
        acArr2:addObject(spawnMove)
        acArr2:addObject(spawnRotation)
        local spawn = CCSpawn:create(acArr2)
        acArr:addObject(spawn)

        local callFunc2=CCCallFuncN:create(bombCallback)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        bomb:runAction(seq)
        return
    end

    if(self.curIdx>#pos)then
        self.curIdx=1
    end

    local function nextCallback()
        self:moveToNext(callback)
    end
    local acArr=CCArray:create()
    local delay=CCDelayTime:create(self.delay)
    acArr:addObject(delay)
    local move=CCMoveTo:create(0.001,ccp(pos[self.curIdx][1],pos[self.curIdx][2]-yPosOffset/2-self.yOffset))
    acArr:addObject(move)
    local callFunc2=CCCallFuncN:create(nextCallback)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.sign:runAction(seq)
end

function acJpblDialog:playAction(targetIdx,callback)
    self.delay=0.01
    self.targetIdx=targetIdx+1
    print(">>>>>>>>>>>>>"..targetIdx.."<<<<<<<<<<<<<<")

    self:moveToNext(callback)
end

function acJpblDialog:refresh()
    
end

function acJpblDialog:fastTick( )
    
end

function acJpblDialog:tick()
    if acJpblVoApi:isEnd()==true then
        self:close()
        do return end
    end
end
function acJpblDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
        self.award={}
        self.itemGotIcon={}
        self.itemGotCheck={}
    end
end
