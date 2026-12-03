acSmpmTab2 = commonDialog:new()

function acSmpmTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.isOver=false
    self.isChe=false
    self.tickNum=0
    return nc
end

function acSmpmTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acSmpmTab2:initTableView()
    local vo = acSmpmVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkgW=640
    local bkgH=154
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bkgStr=acSmpmVoApi:getVImg()[cfg.appear][1]
    local backSprite=CCSprite:create(bkgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 162)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acSmpmVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(bkgW*0.5,bkgH-2)
    backSprite:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(450, 80), getlocal("ac_smpm_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(110,28)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={self.tabStr,"\n",getlocal("ac_smpm_tab2_info3"),"\n",getlocal("ac_smpm_tab2_info2"),"\n",getlocal("ac_smpm_tab2_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW - 45, bkgH - 30))
    backSprite:addChild(menuDesc,1) 

    local function btnClick(fn,data)
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.smpm then
                acSmpmVoApi:updateData(sData.data.smpm)
                if self.tickNum>5 then
                    self.tickNum=0
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jhsr_lb7"),30)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zjdz_tab2_lb3"),30)
                end
                self:updateUI()
            end
        end
        socketHelper:smpm_refresh(realSwitchSubTab)
    end

    local refreshItem=GetButtonItem("acmidautumn_refreshbtn.png","acmidautumn_refreshbtn.png","acmidautumn_refreshbtn.png",btnClick,1)
    refreshItem:setAnchorPoint(ccp(0.5,1))
    refreshItem:setScale(0.8)
    self.refreshItem=refreshItem
    local refreshBtn=CCMenu:createWithItem(refreshItem);
    refreshBtn:setTouchPriority(-(self.layerNum-1)*20-5);
    refreshBtn:setPosition(bkgW - 50, bkgH - 80)
    backSprite:addChild(refreshBtn)

    local cellW=640
    local cellH=110
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(cellW, cellH))
    backSprie:setAnchorPoint(ccp(0, 1))
    backSprie:setPosition(0,G_VisibleSizeHeight-330)
    backSprie:setOpacity(0)
    self.bgLayer:addChild(backSprie)

    local titleSp = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg3.png")
    titleSp:setAnchorPoint(ccp(0.5,1))
    titleSp:setPosition(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height+10)
    backSprie:addChild(titleSp)

    local titleLb = GetTTFLabel(getlocal("ac_smpm_lb33"), G_getLS(25,18))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(titleSp:getContentSize().width*0.5,titleSp:getContentSize().height*0.5)
    titleSp:addChild(titleLb)

    local lasttime=acSmpmVoApi:getLstTime(2)
    local timeLb = GetTTFLabelWrap(getlocal("ac_smpm_lb3",{lasttime}), G_getLS(25,18),CCSizeMake(600,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0.5, 0.5))
    timeLb:setPosition(cellW*0.5, 25)
    backSprie:addChild(timeLb)
    self.timeLb=timeLb
    timeLb:setColor(ccc3(243,209,92))

    local function callback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:showLogPanel()
    end

    local heroInfoItem = GetButtonItem("acPdd_btn3.png","acPdd_btn4.png","acPdd_btn3.png",callback,11,getlocal("ac_smpm_lb29"),G_getLS(25,20))
    heroInfoItem:setAnchorPoint(ccp(0,0))
    -- heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(10,40))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    backSprie:addChild(heroMenu)

    local function btnClick(fn,data)
        self.isChe=not self.isChe
        self.chBtn:setVisible(not self.isChe)
        self.qxchBtn:setVisible(self.isChe)
        self:updateUI()
    end

    local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn1.png",btnClick,1,getlocal("ac_smpm_lb30"),G_getLS(25,20))
    btnItem1:setAnchorPoint(ccp(1,0))
    -- btnItem1:setScale(0.8)
    self.chBtn=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(backSprie:getContentSize().width-10,40)
    backSprie:addChild(btn1)

    local btnItem2=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn1.png",btnClick,1,getlocal("ac_smpm_lb31"),G_getLS(25,20))
    btnItem2:setAnchorPoint(ccp(1,0))
    -- btnItem2:setScale(0.8)
    self.qxchBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(backSprie:getContentSize().width-10,40)
    backSprie:addChild(btn2)
    btnItem2:setVisible(false)

    self.tvLen=#vo.acCfg.auctionList
    self.tvH=140
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,G_VisibleSizeHeight-330-cellH-30), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(0, 30))
    self.tv:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(self.tv)

    self:tick()
end

function acSmpmTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local vo=acSmpmVoApi:getAcVo()
        local info=acSmpmVoApi:getAllData()[idx+1]
        local cfg=info[4]

        local hs=self.tvH-5
        local itemBg
        if vo.acCfg.appear==1 then
            itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
            itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-10, self.tvH-5))
            itemBg:setAnchorPoint(ccp(0, 0))
            itemBg:setPosition(5, 5)
            cell:addChild(itemBg)
        else
            itemBg = CCSprite:createWithSpriteFrameName("acSmpm_cell_bkg.png")
            itemBg:setAnchorPoint(ccp(0,0))
            itemBg:setPosition(5,5)
            cell:addChild(itemBg)

            local xxBkg = CCSprite:createWithSpriteFrameName("ac_Smpm_item_bkg.png")
            xxBkg:setAnchorPoint(ccp(0,1))
            xxBkg:setPosition(0,itemBg:getContentSize().height)
            itemBg:addChild(xxBkg)
        end

        local lbStr1=""
        if self.isOver==true then
            if info[3].uid then
                lbStr1=getlocal("ac_smpm_lb24")--已经成交
            else
                lbStr1=getlocal("ac_smpm_lb18")--已经流拍
            end
        else
            if info[1]>0 then
                lbStr1=getlocal("ac_smpm_lb10")--我的拍卖
            elseif info[3].nickname then
                lbStr1=getlocal("ac_smpm_lb23",{info[3].nickname})--最高出价
            else
                lbStr1=""
            end
        end

        local fSize=G_getLS(22,18)
        local myPaiLb = GetTTFLabel(getlocal(lbStr1),fSize)
        myPaiLb:setAnchorPoint(ccp(0, 1))
        myPaiLb:setPosition(20, hs-5)
        itemBg:addChild(myPaiLb)

        local rd=FormatItem(cfg.r)[1]
        local rewardSp,scale=G_getItemIcon(rd,90,true,self.layerNum,nil,nil,nil,nil,nil,true)
        rewardSp:setAnchorPoint(ccp(0,0))
        rewardSp:setScale(0.9)
        rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
        rewardSp:setPosition(20,5)
        itemBg:addChild(rewardSp)

        local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon:setAnchorPoint(ccp(0,0.5))
        goldIcon:setPosition(300,80)
        itemBg:addChild(goldIcon)

        local goldLb=GetTTFLabel(cfg.price,25)
        goldLb:setAnchorPoint(ccp(1,0.5))
        goldLb:setPosition(goldIcon:getPositionX(),goldIcon:getPositionY())
        itemBg:addChild(goldLb)

        local costNum=cfg.price
        local function btnClick(fn,data)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.smpm then
                    acSmpmVoApi:updateData(sData.data.smpm)

                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-costNum)

                    FormatItem2(sData.data.smpm.r,true,true)
                    self:updateUI()
                end
            end
            local function sureFun()
                socketHelper:smpm_buy(cfg.index,realSwitchSubTab)
            end
            G_checkGem(costNum,getlocal("ac_jhxg_lb4",{costNum}),self.layerNum,sureFun)
        end

        local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,getlocal("ac_smpm_lb12"),25)
        btnItem1:setAnchorPoint(ccp(0.5,0))
        btnItem1:setScale(0.8)
        local btn1=CCMenu:createWithItem(btnItem1);
        btn1:setTouchPriority(-(self.layerNum-1)*20-4);
        btn1:setPosition(ccp(goldIcon:getPositionX(),5))
        cell:addChild(btn1)

        if info[2]==1 or self.isOver==true then
            btnItem1:setEnabled(false)
        end

        local isMe = info[3].nickname==playerVoApi:getPlayerName() and info[3].uid==playerVoApi:getUid()
        local curPN=info[3].gems or cfg.initialPrice
        local isHas=false
        if info[3].uid then
            if self.isOver==true then
                isHas=true
                lbStr1=getlocal("ac_smpm_lb14",{curPN})--成交价
            elseif info[1]>0 then
                if isMe==true then
                    lbStr1=getlocal("ac_smpm_lb35",{curPN})--我的出价
                else
                    lbStr1=getlocal("ac_smpm_lb17",{curPN})--最高出价
                end
            else
                lbStr1=getlocal("ac_smpm_lb11",{curPN})--当前出价
            end

        else
            lbStr1=getlocal("ac_smpm_lb8",{curPN})--起拍价
        end

        local curPriceLb = GetTTFLabel(lbStr1,fSize)
        curPriceLb:setPosition(550, hs-10)
        curPriceLb:setAnchorPoint(ccp(0.5, 1))
        itemBg:addChild(curPriceLb)

        local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon2:setAnchorPoint(ccp(0,0.5))
        goldIcon2:setPosition(curPriceLb:getPositionX()+10,90)
        itemBg:addChild(goldIcon2)

        local goldLb2=GetTTFLabel(curPN,25)
        goldLb2:setAnchorPoint(ccp(1,0.5))
        goldLb2:setPosition(goldIcon2:getPositionX(),goldIcon2:getPositionY())
        itemBg:addChild(goldLb2)

        local function btnClick2(fn,data)
            self:showBuyPanel(cfg,info,info[1]>0)
        end

        local costNum=vo.acCfg.withdrawCost
        local function btnClick3(fn,data)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    acSmpmVoApi:updateData(sData.data.smpm)
                    local rd={u={{gems=info[1]-costNum,index=1}}}
                    FormatItem2(rd,true,true)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_smpm_lb32"),30)
                    self:updateUI()
                end
            end
            
            local function callFun() 
                socketHelper:smpm_revoke(cfg.index,realSwitchSubTab)
            end
            G_checkGem(costNum,getlocal("championshipWar_second_tip_des",{costNum}),self.layerNum,callFun)
        end

        if isHas==true then
            local getLb = GetTTFLabel(getlocal("ac_smpm_lb15"),fSize)
            getLb:setPosition(550, 35)
            getLb:setAnchorPoint(ccp(0.5, 0))
            itemBg:addChild(getLb)

            local getLb2 = GetTTFLabel(info[3].nickname,fSize)
            getLb2:setPosition(550, 5)
            getLb2:setAnchorPoint(ccp(0.5, 0))
            itemBg:addChild(getLb2)
        elseif self.isChe==true and info[1]>0 and isMe==false then
            local btnItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",btnClick3,1,getlocal("ac_smpm_lb30"),25)
            btnItem2:setAnchorPoint(ccp(0.5,0))
            btnItem2:setScale(0.8)
            local btn2=CCMenu:createWithItem(btnItem2);
            btn2:setTouchPriority(-(self.layerNum-1)*20-2);
            btn2:setPosition(goldIcon2:getPositionX()-10,5)
            itemBg:addChild(btn2)
        else
            local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick2,1,getlocal("ac_smpm_lb9"),25)
            btnItem2:setAnchorPoint(ccp(0.5,0))
            btnItem2:setScale(0.8)
            local btn2=CCMenu:createWithItem(btnItem2);
            btn2:setTouchPriority(-(self.layerNum-1)*20-2);
            btn2:setPosition(goldIcon2:getPositionX()-10,5)
            itemBg:addChild(btn2)

            if self.isOver==true then
                btnItem2:setEnabled(false)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acSmpmTab2:updateUI()
    local acVo = acSmpmVoApi:getAcVo()
    self.tv:reloadData()
    if self.isOver==true then
        self.chBtn:setEnabled(false)
        self.qxchBtn:setEnabled(false)
    end
end

function acSmpmTab2:tick()
    self.tickNum=self.tickNum+1
    if self.refreshItem then
        self.refreshItem:setEnabled(self.tickNum>5)
    end
    if self and self.timeLb then
        local lasttime=acSmpmVoApi:getLstTime(2)
        self.timeLb:setString(getlocal("ac_smpm_lb3",{lasttime}))
        if lasttime=="00:00:00" and self.isOver==false then
            self.isOver=true
            self:updateUI()
        end
    end
end

function acSmpmTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acSmpmTab2:showBuyPanel(cfg,info,hasMe)
    local myPrice=info[1]
    local maxPrice=info[3].gems or cfg.initialPrice
    local mpNum=info[3].gems and info[3].gems+cfg.addPrice or cfg.initialPrice

    local needNum=mpNum-myPrice

    local function exchageFun(exchageNum)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.smpm then
                acSmpmVoApi:updateData(sData.data.smpm)

                local playerGem=playerVoApi:getGems()
                playerVoApi:setGems(playerGem-needNum)

                G_dadian2("ac_smpm_item_"..cfg.index,1)

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_smpm_lb22"),30)
                self:updateUI()
            else
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.smpm then
                        acSmpmVoApi:updateData(sData.data.smpm)
                        self:updateUI()
                    end
                end
                socketHelper:smpm_refresh(realSwitchSubTab)
            end
        end
        socketHelper:smpm_rob(cfg.index,realSwitchSubTab)
    end

    if playerVoApi:getGems()<needNum then
        local function gotoChargeFun()
            G_goToDialog("gb",self.layerNum,true)
        end
        smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("noEnoughGold"), nil, self.layerNum + 1)
    else
        local td = acSmpmBuyDialog:new()
        td:init(self.layerNum+1,exchageFun,maxPrice,needNum,cfg.r,hasMe)
    end

end

function acSmpmTab2:showLogPanel()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            local logTb=sData.data.report
            if logTb and #logTb>0 then
                local td = acSmpmLogDialog:new()
                td:init(self.layerNum+1,function()end,logTb)
            else
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_bjbz_no_history"), 30)
            end
        end
    end
    socketHelper:smpm_getReportLog(realSwitchSubTab)
end
