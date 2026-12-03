
-- 巅峰竞技场 人气登顶
peakArenaPopularyDialog=commonDialog:new()

function peakArenaPopularyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:addTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/aliencampsite2.plist")
    spriteController:addTexture("public/aliencampsite2.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

function peakArenaPopularyDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, G_VisibleSizeHeight - 95 - 335))
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)

    self:initContent()
end

function peakArenaPopularyDialog:initContent()

    local topDescLb = GetTTFLabelWrap(getlocal("peakArena_popularTop",{peakArenaCfg.main.attLimit}),G_t15,CCSizeMake(G_VisibleSizeWidth-180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    topDescLb:setAnchorPoint(ccp(0.5,1))
    topDescLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-120)
    self.bgLayer:addChild(topDescLb)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {" ",getlocal("peakArena_popularInfo1",{peakArenaCfg.main.attLimit}),getlocal("peakArena_popularInfo2"),getlocal("peakArena_popularInfo3")," "}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11)
    infoItem:setPosition(G_VisibleSizeWidth-65,topDescLb:getPositionY()-topDescLb:getContentSize().height/2)

    local operatorBtn=CCMenu:createWithItem(infoItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(operatorBtn)

    self:initBottomBg()
end

function peakArenaPopularyDialog:initBottomBg()

    if self.bottomBg then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    self.bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell.png",CCRect(63, 63, 2, 2),function()end)
    self.bottomBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width+10,305))
    self.bottomBg:setAnchorPoint(ccp(0.5,0))
    self.bottomBg:setPosition(G_VisibleSizeWidth/2,25)
    self.bgLayer:addChild(self.bottomBg,2)

    -- 贡献名单
    local function showDonateList()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        peakArenaVoApi:showDonateListSmallDialog(self.layerNum+1,self)
    end
    local donateItem = GetButtonItem6("aliencampsite_history_v2.png",showDonateList)
    donateItem:setAnchorPoint(ccp(1,1))
    donateItem:setPosition(self.bottomBg:getContentSize().width-20,self.bottomBg:getContentSize().height-55)

    local function popularyHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if peakArenaVoApi:checkPeakStatus1(1)==false then
            do return end
        end
        if peakArenaVoApi:checkPeakStatus2(3)==false then
            do return end
        end
        local function selectNumHandler(selectNum)
            if selectNum<=0 then
                do return end
            end
            local costGems = selectNum*peakArenaCfg.main.gGems
            local function confirm()
                local function buyCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        playerVoApi:setGems(playerVoApi:getGems()-costGems)
                        self:initBottomBg()
                    end
                end
                socketHelper:peakArenaAddPopulary(buyCallBack,selectNum,selectNum*peakArenaCfg.main.gWorth,costGems)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("peakArena_popularPrompt",{costGems,selectNum}),nil,self.layerNum+1)
        end

        local showCost = {}
        showCost.type = "gems"
        showCost.icon = "IconGold.png"
        showCost.topDesc = getlocal("peakArena_popularSelectTop",{peakArenaCfg.main.gGems,peakArenaCfg.main.gWorth})
        local function getPrice(num)
            return num*peakArenaCfg.main.gGems
        end
        showCost.getPrice = getPrice
        local maxNum = math.min(math.floor(playerVoApi:getGems()/peakArenaCfg.main.gGems),100)
        tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,maxNum,selectNumHandler,showCost,getlocal("peakArena_selectNum"))
    end
    local popularyItem = GetButtonItem6("peakArena_btn.png",popularyHandler,getlocal("peakArena_popularAdd"),G_getLS(20,16))
    popularyItem:setAnchorPoint(ccp(1,0.5))
    popularyItem:setPosition(self.bottomBg:getContentSize().width-30,40)

    local donateBtn=CCMenu:createWithItem(donateItem)
    donateBtn:addChild(popularyItem)
    donateBtn:setPosition(0,0)
    donateBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bottomBg:addChild(donateBtn)

    local headFontTb = {getlocal("peakArena_myServer",{""}),getlocal("peakArena_popularRank"),getlocal("peakArena_popularValue"),getlocal("peakArena_popularBuff"),"",getlocal("peakArena_myDonate"),getlocal("peakArena_donate"),}
    local valueStrTb = {GetServerNameByID(base.curZoneID),peakArenaVoApi:getMyServerPopularyRank(),peakArenaVoApi:getMyServerPopulary(),{},"",peakArenaVoApi:getMyDonate(),peakArenaVoApi:getMyVMedal()}
    if valueStrTb[2]>0 and valueStrTb[2]<=peakArenaCfg.main.attLimit then
        local att = {}
        for kk,vv in pairs(peakArenaCfg.main.att) do
            att[vv] = peakArenaCfg.main.attUp[kk]*(peakArenaCfg.main.attLimit-valueStrTb[2]+1)
        end
        valueStrTb[4] = att
    end
    local oneRowHei = 40
    local oneRowNum = 2
    for k=1,7 do

        local fontLb = GetTTFLabelWrap(headFontTb[k],G_getLS(22,16),CCSizeMake(G_getLS(140,165),0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
        fontLb:setAnchorPoint(ccp(0,0.5))
        fontLb:setPosition(G_getLS(35,10),self.bottomBg:getContentSize().height+8-(k*oneRowHei))
        fontLb:setColor(G_subTitleColor)
        self.bottomBg:addChild(fontLb)

        if k==4 then
            local posXTb = G_getIconSequencePosx(1,150,fontLb:getPositionX()+fontLb:getContentSize().width+G_getLS(0,10),oneRowNum)
            local attTb = superEquipVoApi:getEquipAttUpForShow(valueStrTb[k])
            local posY = fontLb:getPositionY()
            for k,v in pairs(attTb) do
                local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                attNameLb:setAnchorPoint(ccp(0,0.5))
                attNameLb:setPosition(posXTb[(k-1)%oneRowNum+1],posY-math.floor((k-1)/oneRowNum)*oneRowHei)
                self.bottomBg:addChild(attNameLb)

                local attLbAdd=GetTTFLabelWrap(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,16),CCSizeMake(70,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                attLbAdd:setAnchorPoint(ccp(0,0.5))
                attLbAdd:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width,attNameLb:getPositionY())
                attLbAdd:setColor(G_ColorEquipGreen)
                self.bottomBg:addChild(attLbAdd)
            end
        elseif k==5 then
        else
            local valueLb = GetTTFLabelWrap(valueStrTb[k],G_getLS(22,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            valueLb:setAnchorPoint(ccp(0,0.5))
            valueLb:setPosition(fontLb:getPositionX()+fontLb:getContentSize().width+G_getLS(0,10),fontLb:getPositionY())
            self.bottomBg:addChild(valueLb)
        end
    end
end

function peakArenaPopularyDialog:initTableView()

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local posY1,posY2 = 165,340
    self.cellWidth = self.panelLineBg:getContentSize().width-10
    self.cellHeight = 150
    self.sidList = peakArenaVoApi:getPopularyList()
    self.tvNum = peakArenaCfg.main.attLimit
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition((G_VisibleSizeWidth-self.cellWidth)/2,posY2+5)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-posY1)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function peakArenaPopularyDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        local cellData = self.sidList[index]

        if cellData then
            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45, 45, 10, 10),function()end)
            backSprie:setContentSize(CCSizeMake(self.cellWidth-10,self.cellHeight-10))
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            if index<4 then
                local rankSp = CCSprite:createWithSpriteFrameName("top"..index..".png")
                rankSp:setPosition(57,bgHeight/2)
                backSprie:addChild(rankSp)
            else
                local rankLb = GetTTFLabel(getlocal("rankOne",{index}),G_t5)
                rankLb:setPosition(57,bgHeight/2)
                backSprie:addChild(rankLb)
            end

            local serverNameLb = GetTTFLabelWrap(GetServerNameByID(cellData.sid),G_getLS(22,16,"ja"),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            serverNameLb:setAnchorPoint(ccp(0,0.5))
            serverNameLb:setPosition(120,bgHeight-35)
            backSprie:addChild(serverNameLb)

            local popularFontLb = GetTTFLabel(getlocal("peakArena_popularValue"),G_getLS(22,16))
            popularFontLb:setAnchorPoint(ccp(0,0.5))
            popularFontLb:setPosition(bgWidth/2,serverNameLb:getPositionY())
            popularFontLb:setColor(G_subTitleColor)
            backSprie:addChild(popularFontLb)

            local popularLb = GetTTFLabelWrap(cellData.populary,G_getLS(22,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            popularLb:setAnchorPoint(ccp(0,0.5))
            popularLb:setPosition(popularFontLb:getPositionX()+popularFontLb:getContentSize().width+G_getLS(0,10),popularFontLb:getPositionY())
            backSprie:addChild(popularLb)

            local buffFontLb = GetTTFLabelWrap(getlocal("peakArena_popularBuff"),G_getLS(22,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            buffFontLb:setAnchorPoint(ccp(0,0.5))
            buffFontLb:setPosition(serverNameLb:getPositionX(),serverNameLb:getPositionY()-serverNameLb:getContentSize().height/2-15-buffFontLb:getContentSize().height/2)
            buffFontLb:setColor(G_subTitleColor)
            backSprie:addChild(buffFontLb)

            local oneRowNum = 2
            local oneRowHei = 35
            local posXTb = G_getIconSequencePosx(1,155,buffFontLb:getPositionX()+buffFontLb:getContentSize().width,oneRowNum)
            local attTb = superEquipVoApi:getEquipAttUpForShow(cellData.att)
            local posY = buffFontLb:getPositionY()
            for k,v in pairs(attTb) do
                local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                attNameLb:setAnchorPoint(ccp(0,0.5))
                attNameLb:setPosition(posXTb[(k-1)%oneRowNum+1],posY-math.floor((k-1)/oneRowNum)*oneRowHei)
                backSprie:addChild(attNameLb)

                local attLbAdd=GetTTFLabelWrap(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,16),CCSizeMake(70,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                attLbAdd:setAnchorPoint(ccp(0,0.5))
                attLbAdd:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width,attNameLb:getPositionY())
                attLbAdd:setColor(G_ColorEquipGreen)
                backSprie:addChild(attLbAdd)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function peakArenaPopularyDialog:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:removeTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    spriteController:removePlist("public/aliencampsite2.plist")
    spriteController:removeTexture("public/aliencampsite2.png")
end
