acWCXDialog=commonDialog:new()

function acWCXDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acWCXDialog:showDialog(layerNum)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.worldcupexchange then
            acWCXVoApi:updata(sData.data.worldcupexchange)
            if sData.data.activeCfg then
                acWCXVoApi:updata(sData.data.activeCfg)
            end
            self.isToday=acWCXVoApi:isToday()

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/taskTab3Img.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSjb.plist")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            local openDialog=acWCXDialog:new()
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_WCX_title"),true,layerNum);
            -- local vd=openDialog:initTableView(layerNum)
            sceneGame:addChild(vd,layerNum)
        end
    end

    socketHelper:wxc_refresh(realSwitchSubTab)
end

function acWCXDialog:show()
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acWCXDialog:initTableView()
    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg)

    local bkg = CCSprite:createWithSpriteFrameName("acSjb_bg.png")
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg)

    self.bkgW=bkg:getContentSize().width
    self.bkgH=bkg:getContentSize().height

    self.bkg=bkg

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("ac_wcx_title"),G_mainTitleSize)
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-15))
    self.bkg:addChild(tlb)

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("acSjb_exit.png","acSjb_exit.png","acSjb_exit.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW+20,self.bkgH+10)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(cBtn,2)

    local logoSp = CCSprite:createWithSpriteFrameName("acSjb_logo.png")
    logoSp:setAnchorPoint(ccp(0,1))
    logoSp:setPosition(ccp(-20, self.bkgH+60))
    bkg:addChild(logoSp,10)

    self.lbTb={}
    local iconTb={p={{p4963=1},{p4964=1},{p4965=1},{p4966=1}}}
    local itemTb=FormatItem(iconTb,true,true)
    for i=1,4 do
        local item=itemTb[i]
        local iconSp = CCSprite:createWithSpriteFrameName(item.pic)
        iconSp:setAnchorPoint(ccp(0,0.5))
        iconSp:setPosition(ccp(50+135*(i-1), self.bkgH-120))
        iconSp:setScale(0.5)
        bkg:addChild(iconSp,10)

        local num=bagVoApi:getItemNumId(item.id)
        local numLb = GetTTFLabel(num,20)
        numLb:setAnchorPoint(ccp(0,0.5))
        numLb:setPosition(ccp(iconSp:getPositionX()+60,iconSp:getPositionY()))
        self.bkg:addChild(numLb)
        self.lbTb[i]=numLb
    end

    local vo=acWCXVoApi:getAcVo()
    self.cellH=0
    for k2,v2 in pairs(vo.rewardTb) do
        self.cellH=self.cellH+220*SizeOfTable(v2)+50
    end
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.bkgH-180),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,15))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bkg:addChild(self.tv)

    local maskSp1=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    maskSp1:setTouchPriority(-(self.layerNum-1)*20-3)
    maskSp1:setAnchorPoint(ccp(0,0))
    maskSp1:setContentSize(CCSize(580,self.bkg:getPositionY()-bkg:getContentSize().height*0.5))
    maskSp1:setPosition(0,0)
    self.bgLayer:addChild(maskSp1)
    maskSp1:setOpacity(0)

    local maskSp2=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    maskSp2:setTouchPriority(-(self.layerNum-1)*20-3)
    maskSp2:setAnchorPoint(ccp(0,1))
    maskSp2:setContentSize(CCSize(580,G_VisibleSizeHeight-self.bkg:getPositionY()-bkg:getContentSize().height*0.5+160))
    maskSp2:setPosition(0,G_VisibleSizeHeight)
    self.bgLayer:addChild(maskSp2)
    maskSp2:setOpacity(0)
    return self.bgLayer
end

function acWCXDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.bkgW,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acWCXVoApi:getAcVo()
    local sy=self.cellH
    local kkIdx=0
    for k2,v2 in pairs(vo.rewardTb) do--第几天的
        kkIdx=kkIdx+1
        local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_list_bg.png",CCRect(10,10,1,1),function () end)
        local bkH=220*SizeOfTable(v2)
        if SizeOfTable(v2)==1 then
            bkH=235
        end
        bkg:setContentSize(CCSizeMake(self.bkgW-20, bkH+20))
        bkg:setAnchorPoint(ccp(0.5,1))
        bkg:setPosition(ccp(self.bkgW*0.5,sy))
        cell:addChild(bkg)
        sy=sy-bkg:getContentSize().height-10

        local sy2=bkg:getContentSize().height
        local titleBkg = CCSprite:createWithSpriteFrameName("acSjb_list_title_bg.png")
        titleBkg:setAnchorPoint(ccp(0,1))
        titleBkg:setScaleX(self.bkgW/titleBkg:getContentSize().width)
        titleBkg:setPosition(ccp(0, sy2-5))
        bkg:addChild(titleBkg)

        local titleLb=GetTTFLabelWrap(getlocal("ac_wcx_lb1",{vo.days[kkIdx]}),G_getLS(22,18),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(ccp(10,titleBkg:getContentSize().height*0.5))
        titleLb:setScaleX(titleBkg:getContentSize().width/self.bkgW)
        -- titleLb:setColor(ccc3(101,227,254))
        titleBkg:addChild(titleLb)

        sy2=sy2-100
        for k3,v3 in pairs(v2) do--某一天所有的兑换项目
            local costTb=FormatItem(v3.cost,true,true)
            local getTb=FormatItem(v3.get,true,true)
            local iconW=50
            local iconSy=sy2
            
            local isHas=true
            for k4,v4 in pairs(costTb) do--cost and get
                local addSx=(self.bkgW*0.5-(#costTb)*(iconW+20)-50)*0.5+20
                local iconSx=addSx+(iconW+20)*(k4-1)
                local iconSp1,iconScale1=G_getItemIcon(v4,iconW,true,self.layerNum)
                iconSp1:setTouchPriority(-(self.layerNum-1)*20-2)
                iconSp1:setAnchorPoint(ccp(0,0.5))
                iconSp1:setPosition(iconSx,iconSy)
                bkg:addChild(iconSp1)

                local numLb=GetTTFLabel("x"..FormatNumber(v4.num),20)
                numLb:setAnchorPoint(ccp(0.5,0.5))
                numLb:setPosition(iconSx+30,iconSy-50)
                bkg:addChild(numLb)
                local hasNum=bagVoApi:getItemNumId(v4.id)
                if hasNum<v4.num then
                    numLb:setColor(G_ColorRed)
                    isHas=false
                end

                if k4<(#costTb) then
                    local plusSp = CCSprite:createWithSpriteFrameName("ac_wcx_plus.png")
                    plusSp:setAnchorPoint(ccp(0,0.5))
                    plusSp:setPosition(ccp(iconSx+iconW+2, iconSy))
                    bkg:addChild(plusSp)
                end
            end

            local arrowSp = CCSprite:createWithSpriteFrameName("ac_wcx_arrow.png")
            arrowSp:setAnchorPoint(ccp(0.5,0.5))
            arrowSp:setPosition(ccp(self.bkgW*0.5, iconSy))
            bkg:addChild(arrowSp)

            for k5,v5 in pairs(getTb) do--cost and get
                local addSx=(self.bkgW*0.5-(#getTb)*(iconW+30)-50)*0.5+20
                local iconSx2=self.bkgW*0.5+addSx+(iconW+30)*(k5-1)
                local iconSp2,iconScale2=G_getItemIcon(v5,iconW,true,self.layerNum)
                iconSp2:setTouchPriority(-(self.layerNum-1)*20-2)
                iconSp2:setAnchorPoint(ccp(0,0.5))
                iconSp2:setPosition(iconSx2+iconW*(k5-1),iconSy)
                bkg:addChild(iconSp2)

                local numLb=GetTTFLabel("x"..FormatNumber(v5.num),20)
                numLb:setAnchorPoint(ccp(0.5,0.5))
                numLb:setPosition(iconSp2:getPositionX()+30,iconSy-50)
                bkg:addChild(numLb)

                if k5<(#getTb) then
                    local plusSp = CCSprite:createWithSpriteFrameName("ac_wcx_plus.png")
                    plusSp:setAnchorPoint(ccp(0,0.5))
                    plusSp:setPosition(ccp(iconSx2+iconW+5, iconSy))
                    bkg:addChild(plusSp)
                end
            end

            local function drawHandler(tag)
                local idx1=math.floor(tag/100)
                local idx2=tag%100
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.worldcupexchange then
                        acWCXVoApi:updata(sData.data.worldcupexchange) 
                        FormatItem2(sData.data.worldcupexchange.reward,false,true)
                        self:update()
                        self:daDian(idx1,idx2)

                        --服务器会带.bag刷新背包，前端添加道具以外的
                        local rewardTb=sData.data.worldcupexchange.reward
                        local reward={}
                        if rewardTb[1] then
                            for k,v in pairs(rewardTb) do
                                local item=FormatItem(v)
                                table.insert(reward,item[1])
                            end
                        else
                            reward=FormatItem(rewardTb)
                        end
                        for m,n in pairs(reward) do
                            if n.type~="p" then
                                G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
                            end
                        end    
                    end
                end
                socketHelper:wxc_exchange(vo.curday,idx1,idx2,1,realSwitchSubTab)
            end

            local buyItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawHandler,kkIdx*100+k3,getlocal("activity_loversDay_tab2"),25)
            buyItem2:setScale(0.85)
            buyItem2:setAnchorPoint(ccp(0.5,1))
            local buyBtn2 = CCMenu:createWithItem(buyItem2)
            buyBtn2:setPosition(ccp(self.bkgW*0.5-10,sy2-70))
            buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
            bkg:addChild(buyBtn2)

            if isHas==false or vo.curday<vo.days[kkIdx] then
                buyItem2:setEnabled(false)
            end

            if k3<#v2 then
                local lineSp = CCSprite:createWithSpriteFrameName("ac_wcx_line.png")
                lineSp:setAnchorPoint(ccp(0.5,0.5))
                lineSp:setPosition(ccp(self.bkgW*0.5, sy2-160))
                lineSp:setScaleX(2)
                bkg:addChild(lineSp)
            end

            sy2=sy2-200
        end
        sy=sy-10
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

function acWCXDialog:update()
    if self.tv then
        local vo=acWCXVoApi:getAcVo()
        self.len=#vo.rewardTb
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        local iconTb={p={{p4963=1},{p4964=1},{p4965=1},{p4966=1}}}
        local itemTb=FormatItem(iconTb,true,true)
        for i=1,4 do
            local item=itemTb[i]
            local num=bagVoApi:getItemNumId(item.id)
            self.lbTb[i]:setString(num)
        end
    end
end

function acWCXDialog:refreshUI()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.worldcupexchange then
            acWCXVoApi:updata(sData.data.worldcupexchange) 
            if sData.data.activeCfg then
                acWCXVoApi:updata(sData.data.activeCfg)
            end
            self:update()
        end
    end
    socketHelper:wxc_refresh(realSwitchSubTab)
end

function acWCXDialog:tick()
    local vo=acWCXVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        print(self.isToday,acWCXVoApi:isToday(),"xxxx....fffxxxxx...")
        if self.isToday~=acWCXVoApi:isToday() then
            self.isToday=acWCXVoApi:isToday()
            self:refreshUI()
        end
    end
end

function acWCXDialog:daDian(idx1,idx2)
    -- 兑换第1~N阶段
    local events={}
    events["ac_sjbduihuan_"..idx1.."_"..idx2]={type=2,value=1}
    print("fff.....x.......")
    G_dayin(events)
    statisticsHelper:behaviorEvents(events)
end

function acWCXDialog:dispose()
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acTopBkg.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/taskTab3Img.plist")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end





