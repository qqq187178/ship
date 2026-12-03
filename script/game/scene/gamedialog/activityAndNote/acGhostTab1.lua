acGhostTab1 ={}
function acGhostTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    G_addFlickerPlist()

    local addx=80
    local addy=10
    local ah=0
    if G_isIphone5()==true then
        ah=20
    end
    self.bkgPosTb={ccp(145.5+addx, 453.5+addy+ah*2),ccp(327.5+addx, 453.5+addy+ah*2),ccp(405.5+addx, 304.5+addy+ah),ccp(330.5+addx, 155.5+addy),ccp(148.5+addx, 155.5+addy),ccp(73.5+addx, 303.5+addy+ah),ccp(235.5+addx, 304.5+addy+ah)}
    self.canClkCard=true
    return nc;

end

function acGhostTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acGhostTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/acGhost_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setScale((G_VisibleSizeHeight-160)/bg:getContentSize().height)
    bg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160)
    bg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(bg)

    self:initShenHe()
    self:initTitle()
    self:initBtn()

    local ah=0
    if G_isIphone5()==true then
        ah=20
    end
    
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,800),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,160+ah))
    self.bgLayer:addChild(self.tv)

    self.tv:setScale(0.9)

    self:updateUI()
end

function acGhostTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,800)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:initCard(cell)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acGhostTab1:initCard(cell)
    local vo=acGhostVoApi:getAcVo()
    local function itemClkFun(a1,a2,tag)
        local function getRawardCallback(fn,data)
            self.canClkCard=true
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.ghost then
                    acGhostVoApi:updateData(sData.data.ghost)
                end
                
                local bkg=self.bkgTb[tag]
                if vo.status==1 then
                    self:fanFun(bkg,tag,true)
                else
                    self:showGuiCard(tag,sData.data.ghost.reward)
                end
            end
        end
        if vo.status==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ghost_lb2"),30)
        elseif vo.chouTb and vo.chouTb[tag] and SizeOfTable(vo.chouTb[tag])>0 then
            print("已经点过了")
        else
            if self.canClkCard==true then
                self.canClkCard=false
                socketHelper:ghost_gamestart(tag,getRawardCallback)
            end
        end
    end
    local addBkgH=0
    if G_isIphone5()==true then
        addBkgH=20
    end
    self.bkgTb={}
    for i=1,7 do
        local imgStr="acGhost_car1.png"
        if vo.status==1 then
            imgStr="acGhost_car3.png"
        end

        local itemBkg = LuaCCSprite:createWithSpriteFrameName(imgStr,itemClkFun);
        itemBkg:setAnchorPoint(ccp(0.5,0.5));
        itemBkg:setTag(i)
        -- itemBkg:setScale(0.8)
        itemBkg:setPosition(ccp(self.bkgPosTb[i].x,self.bkgPosTb[i].y+addBkgH))
        itemBkg:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(itemBkg)
        self.bkgTb[i]=itemBkg

        if vo.status==1 and vo.chouTb and SizeOfTable(vo.chouTb[i])>0 then
            local item=FormatItem(vo.chouTb[i])[1]
            if item then
                itemBkg:initWithSpriteFrameName("acGhost_car2.png")
                local icon = G_getItemIcon(item,100,true,self.layerNum+1)
                icon:setScale(100/icon:getContentSize().width)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setTag(999)
                icon:setPosition(ccp(itemBkg:getContentSize().width*0.5,itemBkg:getContentSize().height*0.5))
                itemBkg:addChild(icon)

                local numLb=GetTTFLabel("x"..FormatNumber(item.num),20)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setScale(1/(100/icon:getContentSize().width))
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb) 
            end
        end
    end

    if vo.showTb then
        local awardLb=GetTTFLabelWrap(getlocal("ac_ghost_lb4"),22,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        awardLb:setAnchorPoint(ccp(0,0))
        awardLb:setPosition(ccp(0,90))
        cell:addChild(awardLb)

        local iconW=80
        for j=1,6 do
            local item2=FormatItem(vo.showTb[j])[1]
            local icon2 = G_getItemIcon(item2,iconW,true,self.layerNum)
            icon2:ignoreAnchorPointForPosition(false)
            icon2:setAnchorPoint(ccp(0,0))
            local iconScale=iconW/icon2:getContentSize().width
            icon2:setScale(iconScale)
            icon2:setPosition(ccp(50+(j-1)*(iconW+10),5))
            icon2:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(icon2)

            local numLb2=GetTTFLabel("x"..FormatNumber(item2.num),20)
            numLb2:setAnchorPoint(ccp(1,0))--iconW*0.5*(1-iconScale)
            numLb2:setScale(1/iconScale)
            numLb2:setPosition(icon2:getContentSize().width-5,5)
            icon2:addChild(numLb2)

            if vo.chouTb then
                for k,v in pairs(vo.chouTb) do
                    local item3=FormatItem(v)[1]
                    if item3 and item3.key==item2.key and item3.num==item2.num then
                        local gouSp = CCSprite:createWithSpriteFrameName("monthlysignFreeGetIcon.png");
                        gouSp:setAnchorPoint(ccp(1,0));
                        gouSp:setPosition(icon2:getContentSize().width-5,5)
                        icon2:addChild(gouSp)
                    end
                end
            end
        end
    end
end

function acGhostTab1:getRandomTb()

end

function acGhostTab1:initTitle()
    local addY=0
    if G_isIphone5()==false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acGhostVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_ghost_desc"),25,kCCTextAlignmentLeft)
    llb:setColor(ccc3(254,246,206))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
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

function acGhostTab1:addMask()
    local function tfun()
        
    end
    local touchBkgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tfun)
    touchBkgSp:setTouchPriority(-(self.layerNum-1)*20-11)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchBkgSp:setContentSize(rect)
    touchBkgSp:setOpacity(0)
    touchBkgSp:setAnchorPoint(ccp(0,0))
    touchBkgSp:setPosition(ccp(0,0))
    self.touchBkgSp = touchBkgSp
    self.bgLayer:addChild(touchBkgSp,10)
end

function acGhostTab1:removeMask()
    if self.touchBkgSp then
        self.touchBkgSp:removeFromParentAndCleanup(true)
        self.touchBkgSp=nil
    end
    self:updateUI()
end

function acGhostTab1:moveFun(idx)
    local function call1()
        self.bkgTb[idx]:initWithSpriteFrameName("acGhost_car3.png")
    end
    local function call2()
        self:removeMask()
    end
    local move1=CCMoveTo:create(0.5,self.bkgPosTb[7])
    local callFunc1=CCCallFunc:create(call1)
    local move2=CCMoveTo:create(0.5,self.bkgPosTb[idx])
    local callFunc2=CCCallFunc:create(call2)
    local acArr=CCArray:create()
    acArr:addObject(move1)
    acArr:addObject(callFunc1)
    acArr:addObject(move2)
    if idx==7 then
        acArr:addObject(callFunc2)
    end
    local seq=CCSequence:create(acArr)
    self.bkgTb[idx]:runAction(seq)
end

function acGhostTab1:fanFun(bkg,idx,isIng)
    local vo=acGhostVoApi:getAcVo()
    local function addFun()
        if vo.status==1 and vo.showTb then
            local item=nil
            if isIng==nil then
                item=FormatItem(vo.showTb[idx])[1]
            else
                item=FormatItem(vo.chouTb[idx])[1]
            end
            if item then
                local icon = G_getItemIcon(item,100,true,self.layerNum+1)
                icon:setScale(100/icon:getContentSize().width)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setTag(999)
                icon:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
                bkg:addChild(icon)

                local numLb=GetTTFLabel("x"..FormatNumber(item.num),20)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setScale(1/(100/icon:getContentSize().width))
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb) 
            else
                local icon = CCSprite:createWithSpriteFrameName("acGhost_car4.png");
                -- icon:setScale(80/icon:getContentSize().width)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setTag(999)
                icon:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
                bkg:addChild(icon)
            end
        end
    end
    local function removeFun()
        local icon=bkg:getChildByTag(999)
        if icon then
            icon:removeFromParentAndCleanup(true)
            icon=nil
        end
    end
    local function call1()
        bkg:initWithSpriteFrameName("acGhost_car2.png")
        addFun()
    end
    local function call3()
        bkg:initWithSpriteFrameName("acGhost_car1.png")
        removeFun()
    end
    local function call4()
        for i=1,7 do
            self:moveFun(i)
        end
    end
    local r1=CCScaleTo:create(0.2,0,1); 
    local callFunc1=CCCallFunc:create(call1)
    local r2=CCScaleTo:create(0.2,1,1); 
    -- local callFunc2=CCCallFunc:create(call2)
    local delayTime1 = CCDelayTime:create(0.5)
    local r3=CCScaleTo:create(0.2,0,1); 
    local callFunc3=CCCallFunc:create(call3)
    local r4=CCScaleTo:create(0.2,1,1); 
    local callFunc4=CCCallFunc:create(call4)

    local acArr=CCArray:create()
    acArr:addObject(r1)
    acArr:addObject(callFunc1)
    acArr:addObject(r2)
    -- acArr:addObject(callFunc2)
    if isIng==nil then
        acArr:addObject(delayTime1)
        acArr:addObject(r3)
        acArr:addObject(callFunc3)
        acArr:addObject(r4)

        if idx==7 then 
            acArr:addObject(callFunc4)
        end
    else
        removeFun()
        local function call5()
            self:removeMask()
        end
        local delayTime2 = CCDelayTime:create(0.5)
        if vo.showTb==nil then
            acArr:addObject(delayTime2)
            self:addMask()
        end
        local callFunc5=CCCallFunc:create(call5)
        acArr:addObject(callFunc5)
    end
    local seq=CCSequence:create(acArr)
    bkg:runAction(seq)
end

function acGhostTab1:showEndCard(idx)
    local vo=acGhostVoApi:getAcVo()
    local bkg=self.bkgTb[idx]
    local function addFun()
        print("xxxxxxxxxxxxx",idx)
        G_dayin(vo.chouTb)
        local item=FormatItem(vo.chouTb[idx])[1]
        if item then
            G_dayin(item)
            local icon = G_getItemIcon(item,100,true,self.layerNum+1)
            icon:setScale(100/icon:getContentSize().width)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setTag(999)
            icon:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
            bkg:addChild(icon)

            local numLb=GetTTFLabel("x"..FormatNumber(item.num),20)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setScale(1/(100/icon:getContentSize().width))
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
        end
    end
    local function removeFun()
        local icon=bkg:getChildByTag(999)
        if icon then
            icon:removeFromParentAndCleanup(true)
            icon=nil
        end
    end
    local function call1()
        bkg:initWithSpriteFrameName("acGhost_car2.png")
        addFun()
    end
    local function call2()
        self:removeMask()
    end
    local r1=CCScaleTo:create(0.2,0,1); 
    local callFunc1=CCCallFunc:create(call1)
    local r2=CCScaleTo:create(0.2,1,1);
    local delayTime1 = CCDelayTime:create(0.5)
    local callFunc2=CCCallFunc:create(call2)

    local acArr=CCArray:create()
    acArr:addObject(r1)
    acArr:addObject(callFunc1)
    acArr:addObject(r2)
    acArr:addObject(delayTime1)
    acArr:addObject(callFunc2)

    removeFun()
    self:addMask()

    local seq=CCSequence:create(acArr)
    bkg:runAction(seq)
end

function acGhostTab1:showGuiCard(idx,reward)
    if reward and SizeOfTable(reward)>0 then
        FormatItem2(reward,true,true)
        self:showEndCard(idx)
        do return end
    end

    local vo=acGhostVoApi:getAcVo()
    FormatItem2(vo.ghostItem,true,true)
    self:addMask()
    for k,v in pairs(self.bkgTb) do
        if k~=tag then
            local icon=v:getChildByTag(999)
            if icon then
                icon:removeFromParentAndCleanup(true)
                icon=nil
            end
            v:initWithSpriteFrameName("acGhost_car1.png")
        end
    end

    local bkg=self.bkgTb[idx]
    local icon = CCSprite:createWithSpriteFrameName("acGhost_car4.png");
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setTag(999)
    icon:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
    bkg:addChild(icon)

    local icon2 = CCSprite:createWithSpriteFrameName("acGhost_car4.png");
    icon2:setAnchorPoint(ccp(0.5,0.5))
    icon2:setTag(1000)
    icon2:setPosition(ccp(bkg:getPositionX(),bkg:getPositionY()))
    bkg:getParent():addChild(icon2,20)

    local icon3 = CCSprite:createWithSpriteFrameName("acGhost_car4.png");
    icon3:setAnchorPoint(ccp(0.5,0.5))
    icon3:setTag(1001)
    icon3:setPosition(ccp(bkg:getPositionX(),bkg:getPositionY()))
    bkg:getParent():addChild(icon3,19)

    local function overFun()
        -- local icon=bkg:getChildByTag(999)
        -- local icon2=bkg:getChildByTag(1000)
        if icon then
            icon:removeFromParentAndCleanup(true)
            icon=nil
        end
        if icon2 then
            icon2:removeFromParentAndCleanup(true)
            icon2=nil
        end
        if icon3 then
            icon3:removeFromParentAndCleanup(true)
            icon3=nil
        end
        self:removeMask()
    end
    local delayTime1 = CCDelayTime:create(0.3)
    local ccScaleTo1 = CCScaleTo:create(0.5,2)
    local acArr1=CCArray:create()
    acArr1:addObject(delayTime1)
    acArr1:addObject(ccScaleTo1)
    local seq1=CCSequence:create(acArr1)
    icon2:runAction(seq1)

    local delayTime2 = CCDelayTime:create(0.3)
    local fade2=CCFadeOut:create(0.5)
    local acArr2=CCArray:create()
    acArr2:addObject(delayTime2)
    acArr2:addObject(fade2)
    local seq2=CCSequence:create(acArr2)
    icon2:runAction(seq2)

    local delayTime4 = CCDelayTime:create(0.6)
    local ccScaleTo4 = CCScaleTo:create(0.5,2)
    local acArr4=CCArray:create()
    acArr4:addObject(delayTime4)
    acArr4:addObject(ccScaleTo4)
    local seq4=CCSequence:create(acArr4)
    icon3:runAction(seq4)

    local delayTime3 = CCDelayTime:create(0.6)
    local fade3=CCFadeOut:create(0.5)
    local callFunc3=CCCallFunc:create(overFun)
    local acArr3=CCArray:create()
    acArr3:addObject(delayTime3)
    acArr3:addObject(fade3)
    acArr3:addObject(callFunc3)
    local seq3=CCSequence:create(acArr3)
    icon3:runAction(seq3)
end

function acGhostTab1:playEff()
    self:addMask()
    for i=1,7 do
        local bkg=self.bkgTb[i]
        self:fanFun(bkg,i)
    end
end

function acGhostTab1:initBtn()
    local vo=acGhostVoApi:getAcVo()

    --two btn
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local cost
        local num
        if tag==1 then
            cost = vo.cost1
            num = 1
        else
            cost=0
            num=0
        end
        if vo.status==0 and cost>playerVoApi:getGems() and acGhostVoApi:isFree()==false then
            GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost,nil)
            return
        end

        local isFree = 1
        if acGhostVoApi:isFree()==false then
            isFree = 0
        end
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.ghost then
                    acGhostVoApi:updateData(sData.data.ghost)
                end
                
                if isFree==0 then
                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-cost)
                end

                if sData and sData.data and sData.data.ghost then
                    if base.harmonyversion==1 and sData.data.ghost and sData.data.ghost.hReward then
                        local reward=FormatItem(sData.data.ghost.hReward[1])
                        local rd=reward[1]
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                        G_showRewardTip(reward, true)
                    end
                end
                self:playEff()
            end
        end

        local function stopFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.ghost then
                    acGhostVoApi:updateData(sData.data.ghost)
                end
                
                if sData and sData.data and sData.data.ghost and sData.data.ghost.reward then
                    local awardTb = sData.data.ghost.reward
                    FormatItem2(awardTb,true,true)
                end
                self:updateUI()
            end
        end
        if vo.status==1 then
            socketHelper:ghost_stop(stopFun)
        else
            socketHelper:ghost_cost(isFree,num,getRawardCallback)
        end
    end 

    local btnItem1=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",btnClick,1,self.btnLab1,25,11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth*0.5,30))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=18
    local cost1=vo.cost1
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel(cost1, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    -- 添加抽奖记录
    local function callback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("acdsvr_history.png","acdsvr_history.png","acdsvr_history.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(35,G_VisibleSizeHeight-420))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))

    local lbAddH=35
    if G_isIphone5()==true then
        lbAddH=0
    end
    local nextLb = GetTTFLabel(getlocal("ac_ghost_lb3",{0}),22)
    nextLb:setAnchorPoint(ccp(1,0))
    nextLb:setPosition(ccp(G_VisibleSizeWidth-20,G_VisibleSizeHeight-350+lbAddH))
    self.bgLayer:addChild(nextLb)
    nextLb:setColor(ccc3(255,217,8))
    self.nextLb=nextLb

    local nextLb2 = GetTTFLabel(getlocal("ac_ghost_lb1"),22)
    nextLb2:setAnchorPoint(ccp(1,0))
    nextLb2:setPosition(ccp(G_VisibleSizeWidth-20-nextLb:getContentSize().width,nextLb:getPositionY()))
    self.bgLayer:addChild(nextLb2)
    self.nextLb2=nextLb2
end

function acGhostTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.ghost and sData.data.ghost.reward ==nil or #sData.data.ghost.reward ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            local reward
            local vo=acGhostVoApi:getAcVo()
            if sData.data.ghost.reward then
                for k,v in pairs(sData.data.ghost.reward) do
                    local desc=""

                    if v[2][1] and v[2][1].p and v[2][1].p.p279 then
                        desc=getlocal("ac_ghost_lb6")
                    else
                        desc=getlocal("ac_ghost_lb5",{SizeOfTable(v[2])})
                    end

                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                  end
                  for m,n in pairs(v[2]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:ghost_record(callback)
end

function acGhostTab1:initShenHe()
    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acGhostVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.shenheLb=getlocal("sh_ac_ghost_desc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.shenHedescLb=shenHedescLb
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_ghost_info4"),"\n",getlocal("sh_ac_ghost_info3"),"\n",getlocal("sh_ac_ghost_info2",{reward.name}),getlocal("sh_ac_ghost_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("ac_ghost_lb5")
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {getlocal("ac_ghost_info3"),getlocal("ac_ghost_info2"),getlocal("ac_ghost_info1"),"\n"}
    end
end

function acGhostTab1:cleanEff()
    if self.effSp then
        self.effSp:stopAllActions()
        self.effSp:removeFromParentAndCleanup(true)
        self.effSp=nil
    end
end

function acGhostTab1:updateUI()
    local vo = acGhostVoApi:getAcVo()
    local acVo = acGhostVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        else
            if self.btnItem1 then
                if acGhostVoApi:isFree()==true then
                    tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
                    self.costLb1:setVisible(false)
                    self.goldIcon1:setVisible(false)
                else
                    if acVo.status==1 then
                        tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ac_ghost_btn2"))
                    else
                        tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ac_ghost_btn1"))
                    end
                    self.goldIcon1:setVisible(true)
                    self.costLb1:setVisible(true)
                end
                if vo.status==1 and vo.count<1 then
                    self.btnItem1:setEnabled(false)
                else
                    self.btnItem1:setEnabled(true)
                end

                if vo.status==0 then
                    if self.shenHedescLb then
                        self.shenHedescLb:setVisible(true)
                    end
                    if acGhostVoApi:isFree()==false then
                        self.goldIcon1:setVisible(true)
                        self.costLb1:setVisible(true)
                    end
                else
                    if self.shenHedescLb then
                        self.shenHedescLb:setVisible(false)
                    end
                    self.costLb1:setVisible(false)
                    self.goldIcon1:setVisible(false)
                end
            end

            if self.nextLb then
                local lb2=getlocal("ac_ghost_lb3",{vo.showRate[vo.count+1]})
                self.nextLb:setString(lb2)
                self.nextLb2:setPosition(ccp(G_VisibleSizeWidth-20-self.nextLb:getContentSize().width,self.nextLb:getPositionY()))
            end
        end
        if self.tv then
          local recordPoint=self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acGhostTab1:dispose()
    G_removeFlickerPlist()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
