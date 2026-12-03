acSmpmTab1 = commonDialog:new()

function acSmpmTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acSmpmTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self.tickNum=0
    self:initTableView()
    return self.bgLayer
end

function acSmpmTab1:initTableView()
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
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acSmpmVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(bkgW*0.5,bkgH-2)
    backSprite:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(450, 90), getlocal("ac_smpm_tab1_desc_v"..cfg.appear), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(110,20)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={self.tabStr,"\n",getlocal("ac_smpm_tab1_info3"),"\n",getlocal("ac_smpm_tab1_info2_v"..cfg.appear),"\n",getlocal("ac_smpm_tab1_info1_v"..cfg.appear)}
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

    local titleLb = GetTTFLabel(getlocal("ac_smpm_lb34"), G_getLS(25,18))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(titleSp:getContentSize().width*0.5,titleSp:getContentSize().height*0.5)
    titleSp:addChild(titleLb)

    local lasttime=acSmpmVoApi:getLstTime(1)
    local timeLb = GetTTFLabelWrap(getlocal("ac_smpm_lb3",{lasttime}), G_getLS(25,18),CCSizeMake(600,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0.5, 0.5))
    timeLb:setPosition(cellW*0.5, 25)
    backSprie:addChild(timeLb)
    self.timeLb=timeLb
    timeLb:setColor(ccc3(243,209,92))

    local myPriceLb = GetTTFLabel(getlocal("ac_smpm_lb1",{vo.pm}), G_getLS(22,18))
    myPriceLb:setAnchorPoint(ccp(0, 0))
    myPriceLb:setPosition(20, 35)
    backSprie:addChild(myPriceLb)
    self.myPriceLb=myPriceLb

    local myRankLb = GetTTFLabel(getlocal("ac_smpm_lb2",{vo.rank}), G_getLS(22,18))
    myRankLb:setAnchorPoint(ccp(1, 0))
    myRankLb:setPosition(G_VisibleSizeWidth-20, 35)
    backSprie:addChild(myRankLb)
    self.myRankLb=myRankLb

    self.tvLen=math.max(#vo.rk,cfg.rNumLimit)+1
    self.tvH=self:getCellH(self.tvLen)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,G_VisibleSizeHeight-330-cellH-130), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(0, 130))
    self.tv:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(self.tv)

    local startPriceLb = GetTTFLabel(getlocal("ac_smpm_lb36",{cfg.rLimit}), G_getLS(22,18))
    startPriceLb:setAnchorPoint(ccp(0.5, 0))
    startPriceLb:setPosition(G_VisibleSizeWidth*0.5, 100)
    self.bgLayer:addChild(startPriceLb)

    local function btnClick(fn,data)
        local function exchageFun(exchageNum)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.smpm then
                    
                    G_dadian2("ac_smpm_"..(vo.pm>0 and 1 or 2),1)
                    acSmpmVoApi:updateData(sData.data.smpm)

                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-exchageNum)

                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_smpm_lb22"),30)
                    self:updateUI()
                end
            end
            socketHelper:smpm_auction(exchageNum,realSwitchSubTab)
        end

        local minNeedNum=cfg.rLimit
        if vo.pm>=cfg.rLimit then
            minNeedNum=1
        end
        if playerVoApi:getGems()<minNeedNum then
            local function gotoChargeFun()
                G_goToDialog("gb",self.layerNum,true)
            end
            smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("noEnoughGold"), nil, self.layerNum + 1)
        else
            local td = acSmpmSelectDialog:new()
            td:init(self.layerNum+1,exchageFun,minNeedNum)
        end
    end

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,getlocal("ac_smpm_lb9"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth*0.5,20))
    self.bgLayer:addChild(btn1)
end

function acSmpmTab1:getCellH(ixs)
    local vo=acSmpmVoApi:getAcVo()
    local len2=vo.acCfg.rNumLimit
    local h1=160
    local h2=50

    local h0=0
    
    if ixs==0 then
        h0=h2
    elseif ixs<=len2 then
        h0=h1
    else
        h0=h2
    end
    return h0
end

function acSmpmTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self:getCellH(idx))
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local vo=acSmpmVoApi:getAcVo()
        local cfg=vo.acCfg
        local len=cfg.rankShow
        local len2=cfg.rNumLimit
        local xxStr=getlocal("ac_smpm_lb38")

        local function initCell(objTb)
            local hs=self:getCellH(idx)
            local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
            itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-10, hs-5))
            itemBg:setPosition(5, hs)
            -- itemBg:setOpacity(isShowBkg and 255 or 0)
            itemBg:setAnchorPoint(ccp(0, 1))
            cell:addChild(itemBg)

            local fSize=G_getLS(22,18)
            local rankLb = GetTTFLabel(idx==0 and getlocal("ac_smpm_lb4") or idx,fSize)
            rankLb:setPosition(50, hs-10)
            rankLb:setAnchorPoint(ccp(0.5, 1))
            itemBg:addChild(rankLb)

            local playerLb = GetTTFLabel(objTb.nickname,fSize)
            playerLb:setPosition(180, rankLb:getPositionY())
            playerLb:setAnchorPoint(ccp(0.5, 1))
            itemBg:addChild(playerLb)

            local priceLb = GetTTFLabel(objTb.gems,fSize)
            priceLb:setPosition(350, rankLb:getPositionY())
            priceLb:setAnchorPoint(ccp(0.5, 1))
            itemBg:addChild(priceLb)

            local timeNum=objTb.lt
            if idx>0 and timeNum~=xxStr then
                timeNum=G_getDataTimeStr(objTb.lt)
            end
            local timeLb = GetTTFLabel(timeNum,fSize)
            timeLb:setPosition(520, rankLb:getPositionY())
            timeLb:setAnchorPoint(ccp(0.5, 1))
            itemBg:addChild(timeLb)

            if idx>0 and idx<=len2 then
                local iconW=80
                local rdTb=FormatItem(cfg.rankGift[idx].r,true,true)
                for k,v in pairs(rdTb) do
                    local rewardSp,scale=G_getItemIcon(v,iconW,true,self.layerNum,nil,nil,nil,nil,nil,true)
                    rewardSp:setAnchorPoint(ccp(0,0))
                    rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
                    rewardSp:setPosition(20+(iconW+5)*k,20)
                    itemBg:addChild(rewardSp)
                end
            end
        end
        
        if idx==0 then
            local xxObj={}
            xxObj.nickname=getlocal("ac_smpm_lb5")
            xxObj.gems=getlocal("ac_smpm_lb6")
            xxObj.lt=getlocal("ac_smpm_lb7")
            initCell(xxObj)
        else
            if vo.rk[idx] then
                initCell(vo.rk[idx])
            else
                local xxObj={}
                xxObj.nickname=xxStr
                xxObj.gems=xxStr
                xxObj.lt=xxStr
                initCell(xxObj)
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

function acSmpmTab1:updateUI()
    local vo = acSmpmVoApi:getAcVo()
    
    self.myPriceLb:setString(getlocal("ac_smpm_lb1",{vo.pm}))
    self.myRankLb:setString(getlocal("ac_smpm_lb2",{vo.rank}))
    self.tv:reloadData()
end

function acSmpmTab1:tick()
    self.tickNum=self.tickNum+1
    if self.refreshItem then
        self.refreshItem:setEnabled(self.tickNum>5)
    end
    if self and self.timeLb then
        local lasttime=acSmpmVoApi:getLstTime(1)
        self.timeLb:setString(getlocal("ac_smpm_lb3",{lasttime}))
        if lasttime=="00:00:00" then
            self.btnItem1:setEnabled(false)
        end
    end
end

function acSmpmTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
