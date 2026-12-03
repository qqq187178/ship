--永攀高峰主面板
acYpgfDialog=commonDialog:new()

function acYpgfDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.initFlag = nil
    self.lotteryTb = nil--抽奖集合
    self.playFlag = nil--播放抽奖动画
    self.getRewardTb = nil--抽奖获得的奖励集合
    self.playLayer = nil--抽奖时候的隔离层

    

    return nc
end

function acYpgfDialog:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg=CCSprite:create("public/ac_ypgf_topBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-85))
    self.bgLayer:addChild(topBg,1)

    local fontSize = G_getLS(20,18)

    local timeLabel = GetTTFLabel(getlocal("activity_timeLabel").." "..acYpgfVoApi:getTimeStr(), fontSize)
    timeLabel:setAnchorPoint(ccp(0.5, 0.5))
    timeLabel:setPosition(ccp(topBg:getContentSize().width*0.5,topBg:getContentSize().height-24))
    topBg:addChild(timeLabel)

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acYpgfVoApi:getName())
            local reward = FormatItem(rewardData)[1]
            tabStr = {" ",getlocal("sh_ac_ypgf_info4_v1",{acYpgfVoApi:getLowNeedNum(),acYpgfVoApi:getLowLimit()}), " ",getlocal("sh_ac_ypgf_info3_v1",{acYpgfVoApi:getRewardMaxNum()}), " ",getlocal("sh_ac_ypgf_info2_v1",{reward.name}), " ",getlocal("sh_ac_ypgf_info1_v1",{reward.name}), " "}
        else
            tabStr = {" ",getlocal("ac_ypgf_info4_v1",{acYpgfVoApi:getLowNeedNum(),acYpgfVoApi:getLowLimit()}), " ",getlocal("ac_ypgf_info3_v1",{acYpgfVoApi:getRewardMaxNum()}), " ",getlocal("ac_ypgf_info2_v1"), " ",getlocal("ac_ypgf_info1_v1"), " "}   
        end
        local tabColor = {}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    menuItemDesc:setScale(0.9)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(topBg:getContentSize().width - 45, timeLabel:getPositionY()))
    topBg:addChild(menuDesc)

    -- 剩余购买刷新次数
    self.lotteryTipLb=GetTTFLabelWrap("",fontSize,CCSizeMake(topBg:getContentSize().width-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.lotteryTipLb:setAnchorPoint(ccp(0,1))
    self.lotteryTipLb:setPosition(ccp(40,topBg:getContentSize().height-G_getLS(55,50)))
    self.lotteryTipLb:setColor(G_ColorYellow)
    topBg:addChild(self.lotteryTipLb)
    
    local iconSize = G_getLS(80,70)
    local rewardY = iconSize*0.5+G_getLS(5,2)
    local rewardTb = acYpgfVoApi:getLowRewardCfg()
    local startX = 80
    local index = 1
    for k,v in pairs(rewardTb) do
        if v then
            local iconSp,iconScale1=G_getItemIcon(v,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,true,nil,nil,nil,true)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-5)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(startX + (index-1) * (iconSize+10),rewardY)
            topBg:addChild(iconSp)

            if v.type == "p" then
                G_showPropDetail2(v.key,iconSp,nil,nil,self.layerNum+1,88,0)
            end

            if v.isflash then
                local bigSp = CCSprite:createWithSpriteFrameName("ac_ypgf_bigRe.png")
                bigSp:setAnchorPoint(ccp(0.5,0.5))
                bigSp:setPosition(ccp(75,75))
                iconSp:addChild(bigSp)
            end
            index = index + 1
        end
    end
    local function updateAfterGetLow()
        self:update()
    end

    local function rewardHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acYpgfVoApi:getLowReward(updateAfterGetLow)
    end   
    self.rewardBtn=GetButtonItem("common_sy_btn.png","common_sy_btnDown.png","common_sy_btnDown.png",rewardHandler,nil,getlocal("daily_scene_get"),fontSize)
    self.rewardBtn:setAnchorPoint(ccp(0.5,0.5))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(topBg:getContentSize().width - 140,rewardY-15))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    topBg:addChild(rewardMenu)
    self.rewardBtn:setEnabled(false)

    self.lotteryTodayLb=GetTTFLabelWrap("",fontSize,CCSizeMake(270,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.lotteryTodayLb:setAnchorPoint(ccp(0.5,0))
    self.lotteryTodayLb:setPosition(ccp(rewardMenu:getPositionX(),rewardY+10))
    topBg:addChild(self.lotteryTodayLb)

    local cellY = topBg:getPositionY() - topBg:getContentSize().height - 4
    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setContentSize(CCSizeMake(topBg:getContentSize().width, cellY-20))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
    self:initPool(cellY)

    local addH = 5
    if G_isIphoneX() == true then
        addH = 120
    elseif G_isIphone5() == true then
        addH = 100
    end
    self.canReachMaxLb=GetTTFLabelWrap("",G_getLS(26,20),CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    self.canReachMaxLb:setAnchorPoint(ccp(0,0))
    self.canReachMaxLb:setPosition(ccp(G_VisibleSizeWidth *0.5 + 598 * 0.5 - 185,cellY - addH - 106))
    self.bgLayer:addChild(self.canReachMaxLb)

    local function endAc()
        if self.playFlag then
            self:endPlayAc()
        end
    end
    self.playLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),endAc)
    self.playLayer:setTouchPriority(-(self.layerNum-1)*20-10)
    self.playLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.playLayer:setPosition(ccp(G_VisibleSizeWidth*2,G_VisibleSizeHeight*0.5))
    self.playLayer:setOpacity(0)
    self.bgLayer:addChild(self.playLayer,101)

    local function callback()
        self.initFlag = 1
        self:initGet()
        self:update()
    end
    acYpgfVoApi:getAcData(callback)
end

function acYpgfDialog:initPool(cellY)
    local maxPool = acYpgfVoApi:getPoolNumCfg()
    local cellBg,cellBg2
    local cellW,cellH = 598,0
    for poolIndex=maxPool,1,-1 do
        if poolIndex < maxPool then
            local addH = 5
            if G_isIphoneX() == true or G_isIphone5() == true then
                addH = 10
            end
            cellH = 86+addH
            cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ypgf_normal_1.png", CCRect(134, 50, 1, 1), function()end)
            cellBg:setContentSize(CCSizeMake(cellW,cellBg:getContentSize().height))

            cellBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ypgf_normal_2.png", CCRect(134, 50, 1, 1), function()end)
            cellBg2:setContentSize(CCSizeMake(cellW,cellBg:getContentSize().height))
        else
            local addH = 5
            local girlScale = 0.85
            if G_isIphoneX() == true then
                addH = 120
                girlScale = 1.5
            elseif G_isIphone5() == true then
                addH = 100
                girlScale = 1.2
            end
            cellH = 116+addH
            cellBg = CCSprite:createWithSpriteFrameName("ac_ypgf_max_1.png")
            cellBg2 = CCSprite:createWithSpriteFrameName("ac_ypgf_max_2.png")

            local girlSp = CCSprite:createWithSpriteFrameName("ac_ypgf_girl.png")
            girlSp:setAnchorPoint(ccp(0.5,0))
            girlSp:setPosition(ccp(150,0))
            cellBg:addChild(girlSp,3)
            girlSp:setScale(girlScale)
        end
        cellY = cellY - cellH
        cellBg:setAnchorPoint(ccp(0.5,0))
        cellBg:setPosition(G_VisibleSizeWidth *0.5,cellY)
        self.bgLayer:addChild(cellBg)
        cellBg:setTag(100+poolIndex)

        cellBg2:setAnchorPoint(ccp(0,0))
        cellBg2:setPosition(ccp(0,0))
        cellBg2:setTag(1)
        cellBg2:setOpacity(0)
        cellBg:addChild(cellBg2,1)

        local barSp = CCSprite:createWithSpriteFrameName("ac_ypgf_selectBar.png")
        barSp:setAnchorPoint(ccp(0.5,0.5))
        barSp:setPosition(ccp(cellW*0.5,cellBg:getContentSize().height*0.5))
        cellBg:addChild(barSp,2)
        barSp:setTag(2)
        barSp:setScaleY((cellBg:getContentSize().height+10)/barSp:getContentSize().height)


        local rewardTb = acYpgfVoApi:getRewardCfgByIndex(poolIndex)
        if rewardTb and SizeOfTable(rewardTb) > 0 then
            local startX = cellW*0.5 - SizeOfTable(rewardTb) * 85 * 0.5 + 85
            for k,v in pairs(rewardTb) do
                -- 容器
                local infoBgSp = self:showRewardInfo(v,poolIndex == maxPool)
                infoBgSp:setPosition(ccp(startX + (k-1) * 85,cellBg:getContentSize().height*0.5))
                infoBgSp:setOpacity(0)
                cellBg:addChild(infoBgSp,4)
                infoBgSp:setTag(10+k)
            end
        end
    end
end

--item 奖励配置  isMaxPool 是否在最高层
function acYpgfDialog:showRewardInfo(item,isMaxPool)
    local iconSize = 80
    if isMaxPool == true then
        iconSize = 100
    end
    -- 容器
    local infoBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
    infoBgSp:setContentSize(CCSizeMake(iconSize,iconSize))
    infoBgSp:setAnchorPoint(ccp(0.5,0.5))

    local iconSp,iconScale=G_getItemIcon(item,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,true,nil,nil,nil,true)
    iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(iconSize*0.5,iconSize*0.5)
    infoBgSp:addChild(iconSp,2)

    if item.type == "p" then
        G_showPropDetail2(item.key,iconSp,nil,nil,self.layerNum+1,88,0)
    end
    
    if isMaxPool == true then
        local bigIcon = CCSprite:createWithSpriteFrameName("ac_ypgf_big_g10.png")
        bigIcon:setAnchorPoint(ccp(0.5,0.5))
        bigIcon:setPosition(ccp(iconSp:getPositionX(),iconSp:getPositionY()))
        infoBgSp:addChild(bigIcon,1)
        bigIcon:setScale(1.1)

        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        bigIcon:setBlendFunc(blendFunc)

        local frameArr=CCArray:create()
        for k=1,10 do
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ypgf_big_g"..k..".png")
            if frame then
                frameArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(frameArr)
        animation:setDelayPerUnit(0.083)
        bigIcon:runAction(CCRepeatForever:create(CCAnimate:create(animation)))

        local boxSp = CCSprite:createWithSpriteFrameName("ac_ypgf_selectBox.png")
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        boxSp:setPosition(ccp(iconSp:getPositionX(),iconSp:getPositionY()))
        infoBgSp:addChild(boxSp,3)
        boxSp:setScale(-1.2)
    end
    if item.isflash then
        local bigSp = CCSprite:createWithSpriteFrameName("ac_ypgf_bigRe.png")
        bigSp:setAnchorPoint(ccp(0.5,0.5))
        bigSp:setPosition(ccp(iconSp:getPositionX()+iconSize*0.5-10,iconSp:getPositionY()+iconSize*0.5-10))
        infoBgSp:addChild(bigSp,4)
        bigSp:setScale(0.8)
    end
    return infoBgSp
end

function acYpgfDialog:initGet()
    local fontSize = G_getLS(18,14)
    local btnY = 44
    if G_isIphoneX() == true then
        btnY = 100
    elseif G_isIphone5() == true then
        btnY = 80
    end

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acYpgfVoApi:getName())
        local reward = FormatItem(rewardData)[1]
        local shenHeLb=GetTTFLabel(getlocal("sh_ac_ypgf_shenHeDesc",{reward.name}),16)
        shenHeLb:setAnchorPoint(ccp(0.5,0))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth/2,25))
        shenHeLb:setColor(G_ColorBlue)
        btnY = btnY + shenHeLb:getContentSize().height + 10
    end

    local bgWidth=(G_VisibleSizeWidth-70)/2
    local cost,mul,mulCost = acYpgfVoApi:getLotteryCost()
    if cost and mul and mulCost then
        local function getOne()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:btnClickToGet(1) 
        end
        local btnStr = getlocal("superEquip_getBtnLb",{1})
        if base.harmonyversion==1 then
            btnStr = getlocal("sh_ac_ypgf_lottery",{1})
        end
        self.oneItem=GetButtonItem("common_sy_btn.png","common_sy_btnDown.png","common_sy_btnDown.png",getOne,nil,cost>0 and btnStr or getlocal("daily_lotto_tip_2"),fontSize,111)
        self.oneItem:setScale(1.2)
        local oneBtn=CCMenu:createWithItem(self.oneItem)
        oneBtn:setPosition(ccp(120,btnY))
        oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        self.bgLayer:addChild(oneBtn)

        self.oneIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
        self.oneIcon:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(self.oneIcon)

        self.oneCostLb=GetTTFLabel(FormatNumber(cost),fontSize)
        self.oneCostLb:setAnchorPoint(ccp(0,0.5))

        self.bgLayer:addChild(self.oneCostLb)

        local btnLb = tolua.cast(self.oneItem:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(cost > 0 and G_ColorWhite or G_ColorRed)
        end
        if cost > 0 and playerVoApi:getGems() < cost then
            self.oneCostLb:setColor(G_ColorRed)
            self.oneItem:setEnabled(false)
        else
            self.oneCostLb:setColor(G_ColorWhite)
            self.oneItem:setEnabled(true)
        end

        local width1=self.oneIcon:getContentSize().width+self.oneCostLb:getContentSize().width
        self.oneIcon:setPosition(ccp(120-width1/2,btnY+20+self.oneIcon:getContentSize().height/2))
        self.oneCostLb:setPosition(ccp(self.oneIcon:getPositionX() + self.oneIcon:getContentSize().width,self.oneIcon:getPositionY()))
        
        local function getManyByMoney()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:btnClickToGet(2)
        end
        btnStr = getlocal("superEquip_getBtnLb",{mul})
        if base.harmonyversion==1 then
            btnStr = getlocal("sh_ac_ypgf_lottery",{mul})
        end
        self.mulItem=GetButtonItem("common_sy_btn.png","common_sy_btnDown.png","common_sy_btnDown.png",getManyByMoney,nil,btnStr,fontSize)
        self.mulItem:setScale(1.2)
        local mulBtn=CCMenu:createWithItem(self.mulItem)
        mulBtn:setPosition(ccp(G_VisibleSizeWidth*0.5,btnY))
        mulBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        self.bgLayer:addChild(mulBtn)
        
        local mulIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
        mulIcon:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(mulIcon)
        
        self.mulCostLb=GetTTFLabel(FormatNumber(mulCost),fontSize)
        self.mulCostLb:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(self.mulCostLb)

        if playerVoApi:getGems() < mulCost then
            self.mulCostLb:setColor(G_ColorRed)
            self.mulItem:setEnabled(false)
        else
            self.mulCostLb:setColor(G_ColorWhite)
            if cost > 0 then
                self.mulItem:setEnabled(true)
            else
                self.mulItem:setEnabled(false)
            end
        end

        local width2=mulIcon:getContentSize().width+self.mulCostLb:getContentSize().width
        mulIcon:setPosition(ccp(G_VisibleSizeWidth*0.5-width2/2,btnY+20+mulIcon:getContentSize().height/2))
        self.mulCostLb:setPosition(ccp(mulIcon:getPositionX() + mulIcon:getContentSize().width,mulIcon:getPositionY()))
        
        local function showDetail()
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then 
                    G_cancleLoginLoading()
                    if sData.data.report and #sData.data.report==0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                        do return end
                    end

                    local record={}
                    if sData.data.report then
                        for k,v in pairs(sData.data.report) do
                            local reward={}
                            if v[3] then
                                reward = FormatItem(v[3])
                            end
                            if v[4] then
                                table.insert(reward,FormatItem(v[4])[1])
                            end
                            local desc
                            if base.harmonyversion==1 then
                                desc=getlocal("sh_ac_ypgf_lottery",{v[2]})
                            else
                                desc=getlocal("ac_ypgf_view"..(v[2] > 1 and 2 or 1))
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
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                        do return end
                    end
                    local function confirmHandler()
                    end
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                    acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_Gqlh_log"),record,false,self.layerNum+1,confirmHandler,true,10)
                end
            end
            G_showLoginLoading()
            socketHelper:ypgf_getLog(callback)
        end
        local detailItem=GetButtonItem("common_sy_btn.png","common_sy_btnDown.png","common_sy_btnDown.png",showDetail,nil,getlocal("ac_ypgf_viewBtn"),fontSize)
        detailItem:setScale(1.2)
        local detailBtn=CCMenu:createWithItem(detailItem)
        detailBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        detailBtn:setPosition(ccp(G_VisibleSizeWidth - 120,btnY))
        self.bgLayer:addChild(detailBtn)
    end
end

function acYpgfDialog:btnClickToGet(getType)
    if self.playFlag == nil then
        if acYpgfVoApi:getCanReachMaxNum() > 0 then
            local cost,mul,mulCost = acYpgfVoApi:getLotteryCost()
            if cost and mul and mulCost then
                --钻石不足
                local gemCost = getType == 1 and cost or mulCost
                if gemCost then
                    if gemCost == 0 and getType == 2 then
                        do return end
                    end
                    if gemCost > 0 and playerVoApi:getGems() < gemCost then
                        GemsNotEnoughDialog(nil,nil,gemCost - playerVoApi:getGems(),self.layerNum+1,gemCost)
                        do return end
                    end


                    local function lotteryCallBack(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true and sData and sData.data and sData.data.ypgf then
                            G_cancleLoginLoading()
                            if gemCost > 0 then
                                playerVoApi:setGems(playerVoApi:getGems()-gemCost)
                            end
                            acYpgfVoApi:daDian(getType,1)

                            local newData = sData.data.ypgf
                            acYpgfVoApi:updateData(newData)
                            self.lotteryTb = {}
                            if newData.reward and newData.lvs and newData.idx and SizeOfTable(newData.lvs) == SizeOfTable(newData.idx) then
                                self.getRewardTb = newData.reward
                                for i=1,SizeOfTable(newData.lvs) do
                                    self.lotteryTb[i] = {newData.lvs[i],newData.idx[i]}
                                end
                                self.playFlag = 1
                                self.playLayer:setPositionX(G_VisibleSizeWidth*0.5)
                                self:playGetAc()
                            end
                        else
                            self:update()           
                        end
                    end
                    G_showLoginLoading()
                    if getType == 1 then
                        socketHelper:ypgf_lottery(1,lotteryCallBack)
                    elseif getType == 2 then
                        socketHelper:ypgf_lottery(mul,lotteryCallBack)
                    end
                    self.oneItem:setEnabled(false)
                    self.mulItem:setEnabled(false)
                end
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ypgf_lotteryMaxTip"),30)
        end
    end
end

function acYpgfDialog:playGetAc()
    if self.playFlag and self.lotteryTb and self.lotteryTb[self.playFlag] then
        local playData = self.lotteryTb[self.playFlag]
        local poolIndex = playData[1]
        local rewardIndex = playData[2]
        local rewardTb = acYpgfVoApi:getRewardCfgByIndex(poolIndex)
        if rewardTb and SizeOfTable(rewardTb) > 0 then
            local item = rewardTb[rewardIndex]
            if item then
                local cellBg = tolua.cast(self.bgLayer:getChildByTag(100+poolIndex),"CCSprite")
                if cellBg then
                    local infoBgSp = tolua.cast(cellBg:getChildByTag(10+rewardIndex),"CCSprite")
                    local cellBg2 = tolua.cast(cellBg:getChildByTag(1),"CCSprite")
                    local barSp = tolua.cast(cellBg:getChildByTag(2),"CCSprite") 
                    local blendFunc=ccBlendFunc:new()
                    blendFunc.src=GL_SRC_ALPHA
                    blendFunc.dst=GL_ONE
                    local maxPool = acYpgfVoApi:getPoolNumCfg()
                    if infoBgSp then
                        cellBg2:runAction(CCFadeTo:create(0.2,255))
                        barSp:runAction(CCFadeTo:create(0.2,255))
                        if poolIndex < maxPool then
                            local infoBgSpForAc = self:showRewardInfo(item,poolIndex == maxPool)
                            infoBgSpForAc:setPosition(ccp(cellBg:getPositionX()-cellBg:getContentSize().width * 0.5 + infoBgSp:getPositionX(),cellBg:getPositionY() + cellBg:getContentSize().height * 0.5))
                            infoBgSpForAc:setOpacity(0)
                            self.bgLayer:addChild(infoBgSpForAc,100)

                            local littleHg = CCSprite:createWithSpriteFrameName("ac_ypgf_little_hg.png")
                            littleHg:setAnchorPoint(ccp(0.5,0.5))
                            littleHg:setPosition(ccp(infoBgSpForAc:getPositionX(),infoBgSpForAc:getPositionY()))
                            self.bgLayer:addChild(littleHg,99)
                            littleHg:setScaleX(1.5)
                            littleHg:setBlendFunc(blendFunc)

                            local littleIcon = CCSprite:createWithSpriteFrameName("ac_ypgf_little_icon20.png")
                            littleIcon:setAnchorPoint(ccp(0.5,0.5))
                            littleIcon:setPosition(ccp(infoBgSpForAc:getContentSize().width*0.5,infoBgSpForAc:getContentSize().height*0.5))
                            infoBgSpForAc:addChild(littleIcon,4)
                            littleIcon:setBlendFunc(blendFunc)
                            littleIcon:setScale(1.2)

                            local frameArr=CCArray:create()
                            for k=1,20 do
                                local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ypgf_little_icon"..k..".png")
                                if frame then
                                    frameArr:addObject(frame)
                                end
                            end
                            local animation=CCAnimation:createWithSpriteFrames(frameArr)
                            animation:setDelayPerUnit(0.07)
                            local animate = CCAnimate:create(animation)
                            local function playEnd( ... )
                                if self and self.bgLayer then
                                    infoBgSp:setVisible(true)
                                    if littleHg and littleHg:getParent() then
                                        littleHg:stopAllActions()
                                        littleHg:removeFromParentAndCleanup(true)
                                        littleHg = nil
                                    end
                                    if littleIcon and littleIcon:getParent() then
                                        littleIcon:stopAllActions()
                                        littleIcon:removeFromParentAndCleanup(true)
                                        littleIcon = nil
                                    end
                                    if infoBgSpForAc and infoBgSpForAc:getParent() then
                                        infoBgSpForAc:stopAllActions()
                                        infoBgSpForAc:removeFromParentAndCleanup(true)
                                        infoBgSpForAc = nil
                                    end
                                end
                            end
                            local function playNext()
                                if self.playFlag == nil then
                                    do return end
                                end
                                local boxSp = CCSprite:createWithSpriteFrameName("ac_ypgf_selectBox.png")
                                boxSp:setAnchorPoint(ccp(0.5,0.5))
                                boxSp:setPosition(ccp(infoBgSpForAc:getContentSize().width*0.5,infoBgSpForAc:getContentSize().height*0.5))
                                infoBgSpForAc:addChild(boxSp,3)

                                infoBgSpForAc:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.07,1.25),CCScaleTo:create(0.07,1)))

                                local acArr=CCArray:create()
                                acArr:addObject(CCScaleTo:create(0.07,0.8,0.2))
                                acArr:addObject(CCScaleTo:create(0.07,0.5,0.05))
                                acArr:addObject(CCScaleTo:create(0.15,0.3,0))
                                littleHg:runAction(CCSequence:create(acArr))

                                cellBg2:runAction(CCFadeTo:create(0.2,0))
                                barSp:runAction(CCFadeTo:create(0.2,0))

                                if self.playFlag then
                                    if self.playFlag < SizeOfTable(self.lotteryTb) then
                                        self.playFlag = self.playFlag + 1
                                        self:playBeforeGetAc()
                                    else
                                        self:endPlayAc()
                                    end
                                end                              
                            end
                            local seq = CCSequence:createWithTwoActions(CCDelayTime:create(0.21),CCCallFunc:create(playNext))
                            littleIcon:runAction(CCSequence:createWithTwoActions(CCSpawn:createWithTwoActions(animate,seq),CCCallFunc:create(playEnd)))
                            infoBgSp:setVisible(false)
                        else
                            local sgSp = CCSprite:createWithSpriteFrameName("ac_ypgf_orange_sg12.png")
                            sgSp:setAnchorPoint(ccp(0.5,0.5))
                            sgSp:setPosition(ccp(355,infoBgSp:getPositionY()))
                            cellBg:addChild(sgSp,2)
                            sgSp:setBlendFunc(blendFunc)
                            local function playSgAnimate( ... )
                                if self.playFlag == nil then
                                    do return end
                                end
                                local frameArr=CCArray:create()
                                for k=1,12 do
                                    local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ypgf_orange_sg"..k..".png")
                                    if frame then
                                        frameArr:addObject(frame)
                                    end
                                end
                                local animation=CCAnimation:createWithSpriteFrames(frameArr)
                                animation:setDelayPerUnit(0.07)
                                sgSp:runAction(CCAnimate:create(animation))
                            end
                            sgSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.07),CCCallFunc:create(playSgAnimate)))

                            local orangeNfg = CCSprite:createWithSpriteFrameName("ac_ypgf_orange_nfg.png")
                            orangeNfg:setAnchorPoint(ccp(0.5,0.5))
                            orangeNfg:setPosition(ccp(355,infoBgSp:getPositionY()))
                            cellBg:addChild(orangeNfg,2)
                            orangeNfg:setScale(2)  
                            orangeNfg:setBlendFunc(blendFunc)

                            local orangeGl = CCSprite:createWithSpriteFrameName("ac_ypgf_orange_gl.png")
                            orangeGl:setAnchorPoint(ccp(0.5,0.5))
                            orangeGl:setPosition(ccp(355,infoBgSp:getPositionY()))
                            cellBg:addChild(orangeGl,2)
                            orangeGl:setScale(2)  
                            orangeGl:setOpacity(255 * 0.5)                          
                            orangeGl:setBlendFunc(blendFunc)
                            orangeGl:runAction(CCFadeTo:create(0.25,0))

                            local function playEnd()
                                if self and self.bgLayer then
                                    if orangeGl and orangeGl:getParent() then
                                        orangeGl:stopAllActions()
                                        orangeGl:removeFromParentAndCleanup(true)
                                        orangeGl = nil
                                    end
                                    if sgSp and sgSp:getParent() then
                                        sgSp:stopAllActions()
                                        sgSp:removeFromParentAndCleanup(true)
                                        sgSp = nil
                                    end
                                    if orangeNfg and orangeNfg:getParent() then
                                        orangeNfg:stopAllActions()
                                        orangeNfg:removeFromParentAndCleanup(true)
                                        orangeNfg = nil
                                    end
                                end
                            end

                            local function playNext()
                                if self.playFlag then
                                    cellBg2:runAction(CCFadeTo:create(0.2,0))
                                    barSp:runAction(CCFadeTo:create(0.2,0))
                                    if self.playFlag < SizeOfTable(self.lotteryTb) then
                                        self.playFlag = self.playFlag + 1
                                        self:playBeforeGetAc()
                                    else
                                        self:endPlayAc()
                                    end
                                end
                            end

                            local acArr = CCArray:create()
                            acArr:addObject(CCDelayTime:create(0.33))
                            acArr:addObject(CCCallFunc:create(playNext))
                            acArr:addObject(CCFadeTo:create(1.4,0))
                            acArr:addObject(CCCallFunc:create(playEnd))
                            orangeNfg:runAction(CCSequence:create(acArr))
                        end
                    end
                end
            end
        end
    end
end

function acYpgfDialog:playBeforeGetAc()
    if self.playFlag and self.lotteryTb and self.lotteryTb[self.playFlag] then
        local playData = self.lotteryTb[self.playFlag]
        local poolIndex = playData[1]
        local maxPool = acYpgfVoApi:getPoolNumCfg()
        if poolIndex < maxPool then
            local cellBg = tolua.cast(self.bgLayer:getChildByTag(100+poolIndex),"CCSprite")
            if cellBg then
                local blendFunc=ccBlendFunc:new()
                blendFunc.src=GL_SRC_ALPHA
                blendFunc.dst=GL_ONE
                local dlSp = CCSprite:createWithSpriteFrameName("ac_ypgf_dl14.png")
                dlSp:setAnchorPoint(ccp(0.5,0.5))
                dlSp:setPosition(ccp(50,cellBg:getContentSize().height*0.5))
                cellBg:addChild(dlSp,2)
                dlSp:setBlendFunc(blendFunc)

                local frameArr=CCArray:create()
                for k=1,14 do
                    local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ypgf_dl"..k..".png")
                    if frame then
                        frameArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(frameArr)
                animation:setDelayPerUnit(0.05)
                local function playEnd()
                    if self and self.bgLayer then
                        if dlSp and dlSp:getParent() then
                            dlSp:stopAllActions()
                            dlSp:removeFromParentAndCleanup(true)
                            dlSp = nil
                        end
                    end
                end
                local function playNext()
                    self:playGetAc()
                end
                dlSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFunc:create(playEnd)))
                dlSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.05*6),CCCallFunc:create(playNext)))
            end
        else
            self:playGetAc()
        end
    end
end

function acYpgfDialog:endPlayAc()
    self.playFlag = nil
    if self.getRewardTb then
        FormatItem2(self.getRewardTb,true,true)
        self.getRewardTb = nil
    end
    self:update()
    self.playLayer:setPositionX(G_VisibleSizeWidth*2)
end

function acYpgfDialog:update()
    local canReNum,moreNeedNum,reNum, maxNum = acYpgfVoApi:getLotteryNum()
    if canReNum and moreNeedNum and reNum then
        self.rewardBtn:setEnabled(canReNum > reNum)
        if reNum == maxNum then
            self.lotteryTipLb:setString(getlocal("ac_ypgf_lotteryTip2"))
        else
            self.lotteryTipLb:setString(getlocal("ac_ypgf_lotteryTip",{moreNeedNum,reNum,maxNum}))
        end
        self.lotteryTodayLb:setString(getlocal("ac_ypgf_lotteryToday",{math.max(canReNum - reNum,0)}))
    end

    local curPool = acYpgfVoApi:getCurPoolIndex()
    local maxPool = acYpgfVoApi:getPoolNumCfg()
    for i=1,maxPool do
        local cellBg = tolua.cast(self.bgLayer:getChildByTag(100+i),"CCSprite")
        if cellBg then
            local cellBg2 = tolua.cast(cellBg:getChildByTag(1),"CCSprite")
            local barSp = tolua.cast(cellBg:getChildByTag(2),"CCSprite")
            cellBg2:stopAllActions()
            barSp:stopAllActions()
            if curPool == i then
                local blendFunc=ccBlendFunc:new()
                blendFunc.src=GL_SRC_ALPHA
                blendFunc.dst=GL_ONE
                if i == maxPool then
                    cellBg2:setOpacity(255)
                    barSp:setOpacity(255)
                else
                    local dlSp = CCSprite:createWithSpriteFrameName("ac_ypgf_dl14.png")
                    dlSp:setAnchorPoint(ccp(0.5,0.5))
                    dlSp:setPosition(ccp(50,cellBg:getContentSize().height*0.5))
                    cellBg:addChild(dlSp,2)
                    dlSp:setBlendFunc(blendFunc)

                    local frameArr=CCArray:create()
                    for k=1,14 do
                        local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ypgf_dl"..k..".png")
                        if frame then
                            frameArr:addObject(frame)
                        end
                    end
                    local animation=CCAnimation:createWithSpriteFrames(frameArr)
                    animation:setDelayPerUnit(0.083)
                    local function playEnd()
                        if self and self.bgLayer then
                            if dlSp and dlSp:getParent() then
                                dlSp:stopAllActions()
                                dlSp:removeFromParentAndCleanup(true)
                                dlSp = nil
                            end
                        end
                    end
                    dlSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFunc:create(playEnd)))
                    cellBg2:runAction(CCFadeTo:create(0.083*3,255))
                    barSp:runAction(CCFadeTo:create(0.083*3,255))
                end
            else
                if cellBg2:getOpacity() > 0 then
                    cellBg2:setOpacity(0)
                end
                if barSp:getOpacity() > 0 then
                    barSp:setOpacity(0)
                end
            end
        end
    end
    local cost,mul,mulCost = acYpgfVoApi:getLotteryCost()
    if cost and mul and mulCost then
        self.oneCostLb:setString(FormatNumber(cost))
        local btnLb = tolua.cast(self.oneItem:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            local btnStr = getlocal("superEquip_getBtnLb",{1})
            if base.harmonyversion==1 then
                btnStr = getlocal("sh_ac_ypgf_lottery",{1})
            end
            btnLb:setString(cost>0 and btnStr or getlocal("daily_lotto_tip_2"))
            btnLb:setColor(cost > 0 and G_ColorWhite or G_ownedColor)
        end
        if cost > 0 and playerVoApi:getGems() < cost then
            self.oneCostLb:setColor(G_ColorRed)
            self.oneItem:setEnabled(false)
        else
            self.oneCostLb:setColor(G_ColorWhite)
            self.oneItem:setEnabled(true)
        end
        local width1=self.oneIcon:getContentSize().width+self.oneCostLb:getContentSize().width
        self.oneIcon:setPositionX(120-width1/2)
        self.oneCostLb:setPositionX(self.oneIcon:getPositionX() + self.oneIcon:getContentSize().width)

        if playerVoApi:getGems() < mulCost then
            self.mulCostLb:setColor(G_ColorRed)
            self.mulItem:setEnabled(false)
        else
            self.mulCostLb:setColor(G_ColorWhite)
            if cost > 0 then
                self.mulItem:setEnabled(true)
            else
                self.mulItem:setEnabled(false)
            end
        end
    end

    local canReachMaxNum = acYpgfVoApi:getCanReachMaxNum()
    self.canReachMaxLb:setString(getlocal("ac_ypgf_canGet",{canReachMaxNum}))
    self.canReachMaxLb:setColor(canReachMaxNum > 0 and G_PropertyColor26 or G_ColorRed)
    if canReachMaxNum <= 0 then
        self.oneItem:setEnabled(false)
        self.mulItem:setEnabled(false)
    end
end

function acYpgfDialog:tick()
    local vo=acYpgfVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        self:close()
    elseif self.initFlag == 1 and acYpgfVoApi:checkIfNeedRefreshAcData() == true then
        acYpgfVoApi:setRefreshTs()
        local function callback( ... )
            self:update()
        end
        acYpgfVoApi:getAcData(callback)
    end
end

function acYpgfDialog:dispose()
    
    self.initFlag = nil
    self.lotteryTb = nil--抽奖集合
    self.playFlag = nil--播放抽奖动画
    self.getRewardTb = nil--抽奖获得的奖励集合
    self.playLayer = nil
    self.lotteryTipLb = nil
    self.lotteryTodayLb = nil
    self = nil
end
