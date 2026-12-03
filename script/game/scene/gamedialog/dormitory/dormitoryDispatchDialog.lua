dormitoryDispatchDialog = commonDialog:new()

function dormitoryDispatchDialog:new(mainDialog)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.selectTabIdx = G_cache_getInt("dormitoryDispatchTabIdx_")
    if nc.selectTabIdx <= 0 then
        nc.selectTabIdx = 1
    end
    nc.mainDialog = mainDialog
    nc.dispatching = 0

    G_ap("public/dormitory/dormitoryImage3")
    G_ap("public/acElslpd/acElslpd")
    G_ap("public/acJyxz/acJyxzImages") -- 军营箱子活动图片

    return nc
end

function dormitoryDispatchDialog:initContent()
    self.panelLineBg:setVisible(false)
    G_addSp_noPlist(self.bgLayer, "public/dormitory/dormitory_bkg33.jpg", ccp(G_SW/2,G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})
    G_addSp(self.bgLayer, ccp(G_SW/2,0), "dormitory_dis_bottomBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=0})

    local function showInfoHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {}
        for k = 1, 4 do
            table.insert(strTb, getlocal("dormitory_info"..k))
        end
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("ladder_help_subtitle_1_2"), strTb, nil, 23)
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-128), 1, "dormitory_info",{touchNum=6,anchorCcp=ccp(0.5,0.5), childNum=1, clickHandler=showInfoHandler})

    local function clickBoxHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function closeCallFunc()
            self:refreshJyxzContent()
        end
        dormitoryVoApi:showDispatchBoxSD(self.layerNum+1,self,closeCallFunc)
    end
    self.boxBtnItem, self.boxBtnMenu = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-75,335),nil,"dormitory_dis_boxBtn.png","dormitory_dis_boxBtn.png",clickBoxHandler,{anchorCcp=ccp(0.5,0.5)})

    -- 军营箱子活动需要加的处理
    self:refreshJyxzContent()

    local tabNum = 4
    self.layerTb = {}
    local tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if self.layerTb[tag] == nil then
            self:initTabLayer(tag)
        end
        if self.selectTabIdx ~= tag then
            for k,v in pairs(tabItemTb) do
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                if v:getTag()==tag then
                    v:setPositionY(75)
                    v:setEnabled(false)
                    self.selectTabIdx = tag
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self:getTabLbColor(2))
                    end
                else
                    v:setPositionY(60)
                    v:setEnabled(true)
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self:getTabLbColor(1))
                    end
                end
            end
            for k,v in pairs(self.layerTb) do
                if k == tag then
                    v:setPosition(0,0)
                    v:setVisible(true)
                else
                    v:setPosition(-9999,-9999)
                    v:setVisible(false)
                end
            end
        end
    end
    
    local posXTb = G_getIconSequencePosx(2,107,G_SW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do

        local pic = "dormitory_dis_tabBtn"..k..".png"
        local selectN = CCSprite:createWithSpriteFrameName(pic)
        local selectS = CCSprite:createWithSpriteFrameName(pic)
        local selectD = CCSprite:createWithSpriteFrameName(pic)
        local tabItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0.5,0.5))
        tabItem:setPosition(posXTb[k], k==self.selectTabIdx and 75 or 60)
        tabItem:setTag(k)
        tabItem:setEnabled(k~=self.selectTabIdx)
        tabArray:addObject(tabItem)

        tabItemTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    self.bgLayer:addChild(tabMenu,1)

    onClickTab(self.selectTabIdx)
end

function dormitoryDispatchDialog:refreshJyxzContent()
    if self.jyxzNode and G_isNull(self.jyxzNode) == false then
        self.jyxzNode:removeFromParentAndCleanup(true)
        self.jyxzNode = nil
    end

    local acVo = activityVoApi:getActivityVo("jyxz")
    if activityVoApi:isStart(acVo) == true and acJyxzVoApi:isRewardTime() == false and self.boxBtnItem then
        local nodeW = G_getW(self.boxBtnItem)
        local nodeH = G_getH(self.boxBtnItem)

        self.jyxzNode = CCNode:create()
        self.jyxzNode:setAnchorPoint(ccp(0.5,0.5))
        self.jyxzNode:setContentSize(CCSizeMake(nodeW, nodeH))
        self.jyxzNode:setPosition(getCenterPoint(self.boxBtnItem))
        self.boxBtnItem:addChild(self.jyxzNode)

        -- 选择家具的标志
        local bubbleSp = G_addSp(self.jyxzNode, ccp(nodeW/2, 110), "ac_jyxz_bubble.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=0})
        local iconImg = "ac_jyxz_markQ.png"
        local iconScale = 1
        if acVo.cid and acVo.cid > 0 then
            iconScale = 0.6
            iconImg = "ac_jyxz_furn"..acVo.cid..".png"
        end
        G_addSp(bubbleSp, ccp(G_getW(bubbleSp)/2, 34), iconImg, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=iconScale})
        -- 活动倒计时进度条
        local proY = 20
        local buffOverTime = acVo.et-86400
        local endLeftTime = buffOverTime - base.serverTime
        local acDuring = buffOverTime - acVo.st
        local percentStr = GetTimeStrForFleetSlot(endLeftTime)

        AddProgramTimer(self.jyxzNode,ccp(nodeW/2, proY),11,12,percentStr,"ac_jyxz_barBg.png", "ac_jyxz_bar.png",13,1,1,nil,nil,5)
        local proBar = tolua.cast(self.jyxzNode:getChildByTag(11),"CCProgressTimer")
        
        local per = math.min(endLeftTime/acDuring,1)
        proBar:setPercentage(per*100)
        self.acPro = proBar
        self.acTimeLb = tolua.cast(self.acPro:getChildByTag(12),"CCLabelTTF")
        self.acTimeLb:setPositionY(-17)
    end
end

function dormitoryDispatchDialog:initTabLayer(tabIdx)

    if self.layerTb[tabIdx] and G_isNull(self.layerTb[tabIdx]) == false then
        self.layerTb[tabIdx]:removeFromParentAndCleanup(true)
        self.layerTb[tabIdx] = nil
    end

    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(G_SW, G_SH))
    if self.selectTabIdx == tabIdx then
        layer:setPosition(0,0)
        layer:setVisible(true)
    else
        layer:setPosition(-9999,-9999)
        layer:setVisible(false)
    end
    self.bgLayer:addChild(layer)
    self.layerTb[tabIdx] = layer

    G_addSp(layer, ccp(G_SW/2,G_SH-540), "dormitory_dis_bigShip"..tabIdx..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=0})

    local key = "k"..tabIdx
    local rwdCurLv = dormitoryVoApi:getDispatchRewardLv(key)
    local curCfg = dormitoryVoApi:getDispatchCfg(key,rwdCurLv)
    local dispatchState = dormitoryVoApi:getDispatchState()[key]

    G_addWrapLb(layer,ccp(G_SW/2,G_SH-110),getlocal("dormitory_dispatchTitle"..tabIdx,{rwdCurLv}),G_getLS(24,20),550,{anchorCcp=ccp(0.5,0),lbType="center", lbTypeV="bottom"})

    if rwdCurLv < 3 then
        G_addWrapLb(layer,ccp(G_SW/2,G_SH-120),getlocal("dormitory_dispatch_sjtj",{dispatchState.times,curCfg.needNum}),G_getLS(20,16),550,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",fColor=G_ColorOrange})
    end

    local rPool = FormatItem(curCfg.guding,nil,true)
    local posXTb = G_getIconSequencePosx(2,126,G_SW/2,#rPool)
    for k,v in pairs(rPool) do
        G_addItem(layer,self.layerNum,ccp(posXTb[k],G_SH-226),100,v,{anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true})
    end

    local function btnHander(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            if dormitoryVoApi:isDispatching() then
                G_showTipsDialog(getlocal("dormitory_dispatchBusy"))
                do return end
            end
            
            if dormitoryVoApi:getTroops(key) ~= nil then
                dormitoryVoApi:showSelectShip(self.layerNum+1,CCSizeMake(540,450),self,key,rwdCurLv,dormitoryVoApi:getTroops(key),dormitoryVoApi:getEnough(key))
                do return end
            end 

            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    dormitoryVoApi:onRefreshData(sData.data.dormitory)
                    dormitoryVoApi:showSelectShip(self.layerNum+1,CCSizeMake(540,450),self,key,rwdCurLv,dormitoryVoApi:getTroops(key),dormitoryVoApi:getEnough(key))
                end
            end
            socketHelper:dormitory_choose(key,rwdCurLv,cb)
        elseif tag == 12 then
            
        elseif tag == 13 then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),function ()end,getlocal("dialog_title_prompt"),getlocal("dormitory_cancelTip"),nil,self.layerNum+1,nil,nil,function ()
                local cb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        dormitoryVoApi:onRefreshData(sData.data.dormitory)
                        self.curTimeLb = nil
                        self.curTime = 0
                        self.curBar = nil
                        self.dispatching = 0
                        self:refreshLayer(tabIdx)
                    end
                end
            socketHelper:dormitory_pqCancel(key,cb)
            end,getlocal("cancel"),getlocal("confirm"))
        elseif tag == 14 then
            dormitoryVoApi:showLoseShip(self.layerNum+1,CCSizeMake(540,560),self,key,dormitoryVoApi.damage,dormitoryVoApi:getQueue(key).cr)
        end
    end

    if dispatchState.state == 0 then -- 未开始
        G_addBtn(layer,self.layerNum,ccp(G_SW/2,175),getlocal("dormitory_dispatch"),"newUI_btn8.png","newUI_btn8.png",btnHander,{anchorCcp=ccp(0.5,0.5),touchNum=3,tag=11})
    elseif dispatchState.state == 1 then -- 进行中
        local dispatchBtn,menu,btnLb = G_addBtn(layer,self.layerNum,ccp(G_SW-195,175),getlocal("cancel"),"newUI_btn5.png","newUI_btn5.png",btnHander,{anchorCcp=ccp(0.5,0.5),touchNum=3,tag=13})

        self.dispatching = tabIdx
        self.curTime = dispatchState.et-base.serverTime
        self.curTimeLb = G_addLb(layer,ccp(G_SW/2,270),dormitoryVoApi:formatTime(self.curTime),18,{anchorCcp=ccp(0.5,0.5)})
        self.curBar = AddProgramTimer(layer,ccp(G_SW/2,250),21,22,"","dormitory_dis_barBg.png","dormitory_dis_bar.png",20,1,1,255,20,3)
        local totalTime = curCfg.costTime
        if dormitoryVoApi:getSendTimes() <= 3 then
            totalTime = dormitoryVoApi:get3Times()
        end
        self.curBar:setPercentage((totalTime-self.curTime)/totalTime*100)
        local price = dormitoryVoApi:getAcceNeed(dispatchState.et)
        local acce = function()
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),function ()
                local cb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        dormitoryVoApi:onRefreshData(sData.data.dormitory)
                        self.curTimeLb = nil
                        self.curTime = 0
                        self.curBar = nil
                        self.dispatching = 0
                        playerVoApi:setGems(playerVoApi:getGems()-sData.data.gems)
                        self:refreshLayer(tabIdx)
                    end
                end
                socketHelper:dormitory_pqSpdUp(key,cb)
            end,getlocal("dialog_title_prompt"),getlocal("dormitory_speedUpTip", {dormitoryVoApi:getAcceNeed(dispatchState.et)}),nil,self.layerNum+1,nil,nil,function ()end,getlocal("confirm"),getlocal("cancel"))
        end
        if dormitoryVoApi:getSendTimes() > 3 then
            G_addSp(layer,ccp(185,215),"IconGold.png",{anchorCcp=ccp(1,0.5)})
            G_addLb(layer,ccp(190,215),""..price,20,{anchorCcp=ccp(0,0.5)})
        end
        local acceBtn = G_addBtn(layer,self.layerNum,ccp(195,175),getlocal("accelerateBuild"),"newUI_btn6.png","newUI_btn6.png",acce,{anchorCcp=ccp(0.5,0.5),touchNum=3,tag=12})
        if dormitoryVoApi:getSendTimes() <= 3 then
            dispatchBtn:setEnabled(false)
            acceBtn:setEnabled(false)
        end
    elseif dispatchState.state == 2 then -- 已完成
        G_addBtn(layer,self.layerNum,ccp(G_SW/2,175),getlocal("taskCompleted"),"newUI_btn10.png","newUI_btn10.png",btnHander,{anchorCcp=ccp(0.5,0.5),touchNum=3,tag=14})
    end
end

function dormitoryDispatchDialog:refreshLayer(tabIdx)
    G_showLoginLoading()
    self:initTabLayer(tabIdx or self.selectTabIdx)
    G_cancleLoginLoading()
end

function dormitoryDispatchDialog:tick()
    if G_isNull(self.curTimeLb) == false then
        local dispatchState = dormitoryVoApi:getDispatchState()["k"..self.dispatching]
        self.curTime = dispatchState.et-base.serverTime
        if self.curTime <= 0 then
            self.curTimeLb = nil
            local function requestCallBack()
                if self:checkCanRefresh() == true then
                    self.curBar = nil
                    local tabIdx = self.dispatching
                    self.dispatching = 0
                    self:refreshLayer(tabIdx)
                end
            end
            dormitoryVoApi:refreshData(requestCallBack)
        else
            if G_isNull(self.curTimeLb) == false then
                self.curTimeLb:setString(dormitoryVoApi:formatTime(self.curTime))
            end
            local key = "k"..self.dispatching
            local rwdCurLv = dormitoryVoApi:getDispatchRewardLv(key)
            local cfg = dormitoryVoApi:getDispatchCfg(key,rwdCurLv)
            local totalTime = cfg.costTime
            if dormitoryVoApi:getSendTimes() <= 3 then
                totalTime = dormitoryVoApi:get3Times()
            end
            if G_isNull(self.curBar) == false then
                self.curBar:setPercentage((totalTime-self.curTime)/totalTime*100)
            end
        end
    end

    if G_isNull(self.boxBtnItem) == false then
        if dormitoryVoApi:checkDispatchBoxCanOpen() then
            G_addRedPointSp(self.boxBtnItem,ccp(108,87))
        else
            G_removeRedPointSp(self.boxBtnItem)
        end
    end

    local acVo = activityVoApi:getActivityVo("jyxz")
    if activityVoApi:isStart(acVo) == true and acJyxzVoApi:isRewardTime() == false then
        local buffOverTime = acVo.et-86400
        if self.acTimeLb and tolua.cast(self.acTimeLb, "CCLabelTTF") then
            local endLeftTime = buffOverTime - base.serverTime
            local timeStr = ""
            if endLeftTime > 0 then
                timeStr = GetTimeStrForFleetSlot(endLeftTime)
            end
            self.acTimeLb:setString(timeStr)
        end
    else
        if G_isNull(self.jyxzNode) == false then
            self.jyxzNode:removeFromParentAndCleanup(true)
            self.jyxzNode = nil
        end
    end
    
end

function dormitoryDispatchDialog:initTableView()
    self:initContent()
end

function dormitoryDispatchDialog:dispose()
    if self.selectTabIdx then
        G_cache_setInt("dormitoryDispatchTabIdx_",self.selectTabIdx)
    end
    self = nil
    G_rp("public/dormitory/dormitoryImage3")
    G_rp("public/acElslpd/acElslpd")
    G_rp("public/acJyxz/acJyxzImages")
    G_rj("public/dormitory/dormitory_bkg33.jpg")
end