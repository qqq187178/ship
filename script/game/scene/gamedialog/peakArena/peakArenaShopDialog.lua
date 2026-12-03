-- 巅峰竞技场 商店
peakArenaShopDialog=commonDialog:new()

function peakArenaShopDialog:new(layerNum,isGuide)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/mergedShopImages.plist")
    spriteController:addTexture("public/mergedShopImages.pvr.ccz")

    spriteController:addPlist("public/vipShop2Images.plist")
    spriteController:addTexture("public/vipShop2Images.pvr.ccz")

    spriteController:addPlist("public/acPdd.plist")
    spriteController:addTexture("public/acPdd.png")

    spriteController:addPlist("public/aczglb.plist")
    spriteController:addTexture("public/aczglb.png")

    spriteController:addPlist("boatImage/worldMap/richMineAndLandForm.plist")
    spriteController:addTexture("boatImage/worldMap/richMineAndLandForm.png")

    return nc
end

--设置或修改每个Tab页签
function peakArenaShopDialog:resetTab()

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-92)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-92)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-185)
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-185-25))

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self:initContent()
end

function peakArenaShopDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick,self.resetVolume)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            if idx==0 then
                self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-185-25))
            else
                self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-185-25-175))
            end
            if self.layerTb then
                for kk,vv in pairs(self.layerTb) do
                    if kk==idx+1 then
                        vv:setVisible(true)
                        vv:setPositionY(25)
                    else
                        vv:setPositionY(-9999)
                    end
                end
            end
        else
            v:setEnabled(true)
        end
    end

end

function peakArenaShopDialog:initContent()

    local topContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10),function()end)
    topContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,100))
    topContentBg:setAnchorPoint(ccp(0.5,1))
    topContentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-174)
    self.bgLayer:addChild(topContentBg)

    local gradeRankLb = GetTTFLabelWrap(getlocal("peakArena_myGrade",{peakArenaVoApi:getGradeAndRank(peakArenaVoApi:getMyGrade(),peakArenaVoApi:getMyRank())}),G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    gradeRankLb:setAnchorPoint(ccp(0,1))
    gradeRankLb:setPosition(30,topContentBg:getContentSize().height-15)
    topContentBg:addChild(gradeRankLb)

    local scoreSp = CCSprite:createWithSpriteFrameName("peakArena_icon_score.png")
    scoreSp:setAnchorPoint(ccp(0,0.5))
    scoreSp:setPosition(gradeRankLb:getPositionX(),30)
    scoreSp:setScale(40/scoreSp:getContentSize().height)
    topContentBg:addChild(scoreSp)

    self.scoreLb = GetTTFLabel(FormatNumber(peakArenaVoApi:getMyScore()),G_getLS(20,16))
    self.scoreLb:setAnchorPoint(ccp(0,0.5))
    self.scoreLb:setPosition(scoreSp:getPositionX()+scoreSp:getContentSize().width*scoreSp:getScale()+10,scoreSp:getPositionY())
    topContentBg:addChild(self.scoreLb)

    local gemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemsSp:setAnchorPoint(ccp(0,0.5))
    gemsSp:setPosition(topContentBg:getContentSize().width/2+5,scoreSp:getPositionY())
    gemsSp:setScale(40/gemsSp:getContentSize().height)
    topContentBg:addChild(gemsSp)

    self.gemsLb = GetTTFLabel(FormatNumber(playerVoApi:getGems()),G_getLS(20,16))
    self.gemsLb:setAnchorPoint(ccp(0,0.5))
    self.gemsLb:setPosition(gemsSp:getPositionX()+gemsSp:getContentSize().width*gemsSp:getScale()+10,gemsSp:getPositionY())
    topContentBg:addChild(self.gemsLb)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("peakArena_shopInfo1"),
            getlocal("peakArena_shopInfo2"),
            getlocal("peakArena_shopInfo3"),
            getlocal("peakArena_shopInfo4"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("shuoming"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(topContentBg:getContentSize().width-15,topContentBg:getContentSize().height/2+4)

    local topContentBtn = CCMenu:createWithItem(infoItem)
    topContentBtn:setPosition(0,0)
    topContentBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    topContentBg:addChild(topContentBtn)

    self.layerTb = {}
    local tabNum = 2
    local posXTb = G_getIconSequencePosx(2,G_VisibleSizeWidth/tabNum-10,G_VisibleSizeWidth/2,tabNum)
    for tabIdx=1,tabNum do

        local layerHeight = topContentBg:getPositionY() - topContentBg:getContentSize().height - 25
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,layerHeight))
        self.bgLayer:addChild(layer)
        if tabIdx==(self.selectedTabIndex + 1) then
            layer:setPosition(0,25)
        else
            layer:setPosition(0,-9999)
            layer:setVisible(false)
        end
        self.layerTb[tabIdx] = layer

        local bottomBg
        if tabIdx==2 then
            bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell.png",CCRect(63, 63, 2, 2),function()end)
            bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,175))
            bottomBg:setAnchorPoint(ccp(0.5,0))
            bottomBg:setPosition(layer:getContentSize().width/2,0)
            layer:addChild(bottomBg)

            local bottomTitleLb = GetTTFLabelWrap(getlocal("peakArena_challengeMySelf"),G_getLS(20,16),CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            bottomTitleLb:setAnchorPoint(ccp(0,0.5))
            bottomTitleLb:setPosition(20,bottomBg:getContentSize().height-26)
            bottomBg:addChild(bottomTitleLb)

            local fontWidth = 100

            -- 名称
            local myNameFontLb = GetTTFLabelWrap(getlocal("local_war_history_name",{""}),G_getLS(20,16),CCSizeMake(fontWidth-15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            myNameFontLb:setAnchorPoint(ccp(0,0.5))
            myNameFontLb:setPosition(20,bottomBg:getContentSize().height-80)
            myNameFontLb:setColor(G_subTitleColor)
            bottomBg:addChild(myNameFontLb)

            local myNameLb = GetTTFLabelWrap(playerVoApi:getPlayerName(),G_getLS(20,16),CCSizeMake(fontWidth+40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            myNameLb:setAnchorPoint(ccp(0,0.5))
            myNameLb:setPosition(myNameFontLb:getPositionX()+myNameFontLb:getContentSize().width,myNameFontLb:getPositionY())
            bottomBg:addChild(myNameLb)

            -- 服务器
            local myServerFontLb = GetTTFLabelWrap(getlocal("serverWarLocal_server",{""}),G_getLS(20,16),CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            myServerFontLb:setAnchorPoint(ccp(0,0.5))
            myServerFontLb:setPosition(myNameLb:getPositionX()+myNameLb:getContentSize().width+5,myNameFontLb:getPositionY())
            myServerFontLb:setColor(G_subTitleColor)
            bottomBg:addChild(myServerFontLb)

            local myServerLb = GetTTFLabelWrap(GetServerNameByID(base.curZoneID),G_getLS(20,16),CCSizeMake(fontWidth+15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            myServerLb:setAnchorPoint(ccp(0,0.5))
            myServerLb:setPosition(myServerFontLb:getPositionX()+myServerFontLb:getContentSize().width,myServerFontLb:getPositionY())
            bottomBg:addChild(myServerLb)

            -- 段位排名
            local myGradeFontLb = GetTTFLabelWrap(getlocal("shanBattle_rank",{""}),G_getLS(20,16),CCSizeMake(fontWidth-15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            myGradeFontLb:setAnchorPoint(ccp(0,0.5))
            myGradeFontLb:setPosition(myNameFontLb:getPositionX(),bottomBg:getContentSize().height-135)
            myGradeFontLb:setColor(G_subTitleColor)
            bottomBg:addChild(myGradeFontLb)

            local myGradeLb = GetTTFLabelWrap(peakArenaVoApi:getGradeAndRank(peakArenaVoApi:getMirrorGrade(),peakArenaVoApi:getMirrorRank()),G_getLS(20,16),CCSizeMake(fontWidth+15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            myGradeLb:setAnchorPoint(ccp(0,0.5))
            myGradeLb:setPosition(myGradeFontLb:getPositionX()+myGradeFontLb:getContentSize().width,myGradeFontLb:getPositionY())
            bottomBg:addChild(myGradeLb)

            -- 战斗力
            local powerFontLb = GetTTFLabelWrap(getlocal("world_war_power",{""}),G_getLS(20,16),CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            powerFontLb:setAnchorPoint(ccp(0,0.5))
            powerFontLb:setPosition(myServerFontLb:getPositionX(),myGradeFontLb:getPositionY())
            powerFontLb:setColor(G_subTitleColor)
            bottomBg:addChild(powerFontLb)

            local powerLb = GetTTFLabelWrap(FormatNumber(peakArenaVoApi:getMirrorPower()),G_getLS(20,16),CCSizeMake(fontWidth+15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            powerLb:setAnchorPoint(ccp(0,0.5))
            powerLb:setPosition(powerFontLb:getPositionX()+powerFontLb:getContentSize().width,powerFontLb:getPositionY())
            bottomBg:addChild(powerLb)

            local function showInfoHandler()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local strTb = {getlocal("peakArena_challengeMySelf_info1"),
                    getlocal("peakArena_challengeMySelf_info2"),
                    getlocal("peakArena_challengeMySelf_info3")}
                tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("shuoming"),strTb,nil,23)
            end
            local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
            infoItem:setAnchorPoint(ccp(1,0.5))
            infoItem:setPosition(bottomBg:getContentSize().width-25,bottomBg:getContentSize().height-27)
            infoItem:setScale(0.7)

            local function challengeHandler()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if peakArenaVoApi:getMyGrade()<=0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_shopChallengeMySelf"),28)
                    do return end
                end
                if peakArenaVoApi:checkPeakStatus1(2)==false then
                    do return end
                end
                peakArenaVoApi:showSetTroopDialog(self.layerNum+1,nil,3)
            end
            local challengeItem = GetButtonItem6("peakArena_btn.png",challengeHandler,getlocal("sham_fightTitle"),G_getLS(20,16))
            challengeItem:setAnchorPoint(ccp(1,0.5))
            challengeItem:setPosition(bottomBg:getContentSize().width-15,40)
            
            local bottomBtn = CCMenu:createWithItem(infoItem)
            bottomBtn:addChild(challengeItem)
            bottomBtn:setPosition(0,0)
            bottomBtn:setTouchPriority(-(self.layerNum-1)*20-6)
            bottomBg:addChild(bottomBtn)
        end

        local cellWidth = layer:getContentSize().width
        local cellHeight = 210
        local oneRowNum = 2
        local propList = peakArenaVoApi:getShopPropList(tabIdx)
        local cellNum = math.ceil(SizeOfTable(propList)/oneRowNum)
        local cellPosXTb = G_getIconSequencePosx(2,(cellWidth-48)/oneRowNum,cellWidth/2,oneRowNum)
        local listTv
        -- 显示部队列表
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for propIdx=1,oneRowNum do

                    local cellIdx = idx*oneRowNum + propIdx
                    local cellData = propList[cellIdx]

                    if cellData  then

                        local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 2, 2),function()end)
                        backSprite:setContentSize(CCSizeMake(290,200))
                        backSprite:setAnchorPoint(ccp(0.5,0.5))
                        backSprite:setPosition(cellPosXTb[propIdx],cellHeight/2)
                        backSprite:setOpacity(0)
                        cell:addChild(backSprite)

                        local showBg = CCSprite:createWithSpriteFrameName("peakArena_shopCell.png")
                        showBg:setAnchorPoint(ccp(0.5,0.5))
                        showBg:setPosition(getCenterPoint(backSprite))
                        showBg:setScale(0.96)
                        backSprite:addChild(showBg)

                        local propTb = FormatItem(cellData.r)
                        local propItem = propTb[1]

                        local function checkTvScroll()
                            if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                                return true
                            else
                                return false
                            end
                        end
                        local iconHeight = 70
                        local iconSp = G_getItemIcon(propItem,70,true,self.layerNum,checkTvScroll)
                        iconSp:setAnchorPoint(ccp(0,1))
                        iconSp:setPosition(15,backSprite:getContentSize().height-15)
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        backSprite:addChild(iconSp)

                        local discount
                        if tabIdx==1 then -- 段位会打折
                            discount = cellData.discount[peakArenaVoApi:getMyGrade()]
                            if discount then

                                local discountBg = CCSprite:createWithSpriteFrameName("vipshop2_red.png")
                                discountBg:setAnchorPoint(ccp(0.5,0.5))
                                discountBg:setPosition(15,backSprite:getContentSize().height-15)
                                discountBg:setScale(0.9)
                                backSprite:addChild(discountBg)

                                local saleNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
                                discountBg:addChild(saleNumBg)

                                local spPic="ac_zglb_red_"
                                local len = string.len(discount*100)
                                local sx = 0
                                local midY = saleNumBg:getContentSize().height*0.5+4
                                local scale = 0.8
                                for i=1,len do
                                    local picStr=spPic..string.sub(discount*100, i, i)..".png"
                                    local sp2=G_addSp(saleNumBg, ccp(sx,midY), picStr, {anchorCcp=ccp(0,0.5)})
                                    sp2:setScale(scale)
                                    sx = sp2:getPositionX()+sp2:getContentSize().width*scale
                                end
                                local sp=G_addSp(saleNumBg, ccp(sx,midY), spPic.."11.png", {anchorCcp=ccp(0,0.5)})
                                sp:setScale(scale)
                                sx = sp:getPositionX()+sp:getContentSize().width*scale
                                saleNumBg:setContentSize(CCSizeMake(sx,sp:getContentSize().height*scale))
                                saleNumBg:setAnchorPoint(ccp(0.5,0.5))
                                saleNumBg:setPosition(discountBg:getContentSize().width*0.5,discountBg:getContentSize().height*0.5)
                                saleNumBg:setRotation(-30)
                                saleNumBg:setOpacity(0)
                            end
                        end

                        local nameLb = GetTTFLabelWrap(propItem.name.."x"..propItem.num,G_getLS(20,16),CCSizeMake(190,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        nameLb:setAnchorPoint(ccp(0,1))
                        nameLb:setPosition(iconSp:getPositionX()+iconHeight+5,iconSp:getPositionY()+2)
                        backSprite:addChild(nameLb)

                        local leftNumLb = GetTTFLabelWrap(getlocal("redBag_lastNum",{cellData.limit-peakArenaVoApi:getShopBuyTimes(tabIdx,cellData.key)}),G_getLS(20,16),CCSizeMake(190,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                        leftNumLb:setAnchorPoint(ccp(0,0))
                        leftNumLb:setPosition(iconSp:getPositionX()+iconHeight+5,iconSp:getPositionY()-iconHeight-15)
                        backSprite:addChild(leftNumLb)

                        if cellData.groupNeed and (peakArenaVoApi:getMyGrade()<=0 or peakArenaVoApi:getMyGrade()>cellData.groupNeed) then

                            local needGradeLb = GetTTFLabelWrap(getlocal("peakArena_shopGradeLimit",{peakArenaVoApi:getGradeStr(cellData.groupNeed)}),G_getLS(20,16),CCSizeMake(backSprite:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            needGradeLb:setAnchorPoint(ccp(0.5,0.5))
                            needGradeLb:setPosition(backSprite:getContentSize().width/2,47)
                            needGradeLb:setColor(G_ColorRedFlower)
                            backSprite:addChild(needGradeLb)

                        else

                            local propCostValue = cellData.cost or cellData.gems
                            if discount then
                                propCostValue = math.ceil(propCostValue*discount)
                            end
                            local function buyHandler()
                                if self and listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                                    if G_checkClickEnable()==false then
                                        do return end
                                    else
                                        base.setWaitTime=G_getCurDeviceMillTime()
                                    end
                                    PlayEffect(audioCfg.mouseClick)
                                    if peakArenaVoApi:checkPeakStatus2(3)==false then
                                        do return end
                                    end
                                    if tabIdx==2 then
                                        if peakArenaVoApi:checkPeakStatus1(2)==false then
                                            do return end
                                        end
                                    end
                                    if cellData.limit-peakArenaVoApi:getShopBuyTimes(tabIdx,cellData.key)<=0 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_shop_num_not_tip"),28)
                                        do return end
                                    end

                                    -- 天梯科技处理
                                    if cellData.warTech then
                                        local canBuy = warTechVoApi:checkCanBuy(cellData.warTech)
                                        if canBuy == false then
                                            do return end
                                        end
                                    end
                                    
                                    local function selectNumCallBack(selectNum)
                                        local function confirm()
                                            local scoreCost,gemsCost = nil,nil 
                                            if cellData.gems then
                                                gemsCost = propCostValue*selectNum
                                            else
                                                scoreCost = propCostValue*selectNum
                                            end
                                            local function buyCallBack(fn,data)
                                                local ret,sData = base:checkServerData(data)
                                                if ret==true then
                                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_troop_buy_ok_title"),28)
                                                    if sData.data.peakarena and sData.data.peakarena.reward then
                                                        local rewardTb = FormatItem(sData.data.peakarena.reward)
                                                        for k,v in pairs(rewardTb) do
                                                            G_addPlayerAward(v.type,v.key,v.id,v.num)
                                                        end
                                                        G_showRewardTip(rewardTb, true)
                                                    end
                                                    if cellData.gems then
                                                        playerVoApi:setGems(playerVoApi:getGems()-gemsCost)
                                                    end
                                                    if self and listTv then
                                                        local recordPoint = listTv:getRecordPoint()
                                                        listTv:reloadData()
                                                        listTv:recoverToRecordPoint(recordPoint)

                                                        if self.scoreLb then
                                                            self.scoreLb:setString(FormatNumber(peakArenaVoApi:getMyScore()))
                                                        end
                                                        if self.gemsLb then
                                                            self.gemsLb:setString(FormatNumber(playerVoApi:getGems()))
                                                        end
                                                    end
                                                    G_dadian2("peakArena_shop_"..tabIdx.."_"..cellData.key,selectNum)
                                                end
                                            end
                                            socketHelper:peakArenaShopBuy(buyCallBack,cellData.key,selectNum,tabIdx,scoreCost,gemsCost)
                                        end
                                        local costStr = propCostValue*selectNum
                                        if cellData.gems then
                                            if costStr>playerVoApi:getGems() then
                                                GemsNotEnoughDialog(nil,nil,costStr-playerVoApi:getGems(),self.layerNum+1,costStr)
                                                do return end
                                            end
                                            costStr = costStr..getlocal("gem")
                                        else
                                            if costStr>peakArenaVoApi:getMyScore() then
                                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_shop_prompt_1"),28)
                                                do return end
                                            end
                                            costStr = costStr..getlocal("peakArena_name_score")
                                        end
                                        local buyStr = propItem.name.."x"..(propItem.num*selectNum)
                                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("boatRace_shopPrompt",{costStr,buyStr}),nil,self.layerNum+1)
                                    end
                                    tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,cellData.limit-peakArenaVoApi:getShopBuyTimes(tabIdx,cellData.key),selectNumCallBack)
                                end
                            end
                            local buyItem = GetButtonItem6("peakArena_btn.png",buyHandler,getlocal("buy"),G_getLS(20,16))
                            buyItem:setAnchorPoint(ccp(0.5,0.5))
                            buyItem:setPosition(backSprite:getContentSize().width/2,35)

                            local operatorBtn=CCMenu:createWithItem(buyItem)
                            operatorBtn:setPosition(0,0)
                            operatorBtn:setTouchPriority(-(self.layerNum-1)*20-3)
                            backSprite:addChild(operatorBtn)

                            local costSp = CCSprite:createWithSpriteFrameName(cellData.cost and "peakArena_icon_score.png" or "IconGold.png")
                            costSp:setAnchorPoint(ccp(1,0.5))
                            costSp:setPosition(buyItem:getPositionX()-25,70)
                            costSp:setScale(35/costSp:getContentSize().height)
                            backSprite:addChild(costSp)
                            
                            local costNumLb = GetTTFLabelWrap(FormatNumber(propCostValue),G_getLS(20,16),CCSizeMake(95,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            costNumLb:setAnchorPoint(ccp(0,0.5))
                            costNumLb:setPosition(costSp:getPositionX(),costSp:getPositionY())
                            backSprite:addChild(costNumLb)

                        end
                    end
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        if bottomBg then
            layerHeight = layerHeight - bottomBg:getContentSize().height
        end
        listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,layerHeight-10),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(ccp(0,bottomBg and bottomBg:getContentSize().height+5 or 5))
        listTv:setMaxDisToBottomOrTop(80)
        layer:addChild(listTv)

        local posY1,posY2 = 285,(tabIdx==1 and 0 or 170)
        local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
        topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        topForbidSp:setAnchorPoint(ccp(0.5, 0))
        topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-posY1)
        topForbidSp:setVisible(false)
        layer:addChild(topForbidSp)

        local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
        bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
        bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
        bottomForbidSp:setVisible(false)
        layer:addChild(bottomForbidSp)
    end

end

function peakArenaShopDialog:initTableView()

end

function peakArenaShopDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil 

    spriteController:removePlist("public/mergedShopImages.plist")
    spriteController:removeTexture("public/mergedShopImages.pvr.ccz") 

    spriteController:removePlist("public/vipShop2Images.plist")
    spriteController:removeTexture("public/vipShop2Images.pvr.ccz")

    spriteController:removePlist("public/acPdd.plist")
    spriteController:removeTexture("public/acPdd.png")

    spriteController:removePlist("public/aczglb.plist")
    spriteController:removeTexture("public/aczglb.png")

    spriteController:removePlist("boatImage/worldMap/richMineAndLandForm.plist")
    spriteController:removeTexture("boatImage/worldMap/richMineAndLandForm.png")

end
