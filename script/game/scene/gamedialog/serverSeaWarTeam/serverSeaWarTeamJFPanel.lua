-- 海域争霸积分界面
serverSeaWarTeamJFPanel=newSmallDialog:new()

function serverSeaWarTeamJFPanel:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tabIdx=1

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage3")

    return nc
end

function serverSeaWarTeamJFPanel:disposeOther()
    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage3")
end

function serverSeaWarTeamJFPanel:initContent()
    self:initTabBtn()
end

function serverSeaWarTeamJFPanel:initTabBtn()
    local pic1,pic2=G_getTabPicName(2)
    local tvLayerTb = {}
    local tabNum = 3
    self.tvH = self.conH - 75

    local function initHandler(k)
        if tvLayerTb[k] == nil then
            local layer = CCLayer:create()
            layer:setContentSize(CCSizeMake(self.conW,self.tvH))
            layer:setAnchorPoint(ccp(0,0))
            layer:setPosition(-9999,5)
            layer:setVisible(false)
            self.contentBg:addChild(layer)
            tvLayerTb[k] = layer
            self:initLayer(layer,k)
        end
    end

    local smallTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag-10
        for k,v in pairs(smallTabTb) do
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                self.tabIdx=tabIdx
                v.fontLb:setColor(G_ColorWhite)
            else
                v:setEnabled(true)
                v.fontLb:setColor(G_ColorGray2)
            end
        end
        initHandler(tabIdx)
        for k,v in pairs(tvLayerTb) do
            if k==tabIdx then
                v:setPositionX(0)
                v:setVisible(true)
            else
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end

    local pic1,pic2=G_getTabPicName(2)
    local posXTb = G_getIconSequencePosx(2,(self.conW-20)/tabNum,self.conW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do
        local tabItem = CCMenuItemImage:create(pic1, pic2, pic2)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(posXTb[k],self.conH-35)
        tabItem:setTag(k+10)
        tabItem:setEnabled(k~=self.tabIdx)
        tabArray:addObject(tabItem)

        local fontLb = G_addWrapLb(tabItem, getCenterPoint(tabItem), getlocal("serverSeaWarTeam_main_jfTab"..k), G_getLS(22,18), 100,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
        tabItem.fontLb = fontLb

        smallTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(tabMenu,1)

    onClickTab(self.tabIdx + 10)
end

function serverSeaWarTeamJFPanel:initLayer(layer, tab)
    local rankList=G_clone(serverSeaWarTeamVoApi:getRankList(tab,1))
    local tvNum = tab == 3 and 1 or #rankList
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, tab==3 and self.tvH or 60)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            if tab==3 then
                self:initVS(cell)
            else
                local rank = idx + 1
                rankList[rank][8] = rank
                self:initItem(cell, 0, nil, rankList[rank])
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.tvH-(tab==3 and 0 or 60)),nil)
    listTv:setPosition(0,tab==3 and 0 or 60)
    layer:addChild(listTv)
    if tab~=3 then
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setMaxDisToBottomOrTop(50)
    end

    if tab==1 then
        local function showJfInfoFun()
            self:showJfPanel()
        end
        self:initItem(layer, 0, showJfInfoFun, serverSeaWarTeamVoApi:getMyRankData(), true)
    end

    if tvNum <= 0 then
        G_addWrapLb(layer, getCenterPoint(layer), getlocal("ac_qcbs_zwsj"), G_t4, 300,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
    end
end

function serverSeaWarTeamJFPanel:initItem(cell, sy, showJfInfoFun, cellData, infoFlag)
    local uid = cellData[1]
    local rankNum=cellData[8]
    local headId = cellData[3]
    local bpic = cellData[4]
    local apic = cellData[5]
    local nameStr = cellData[2]
    local scoreNum = cellData[7]
    local scoreStr=getlocal("serverSeaWarTeam_main_jf", {scoreNum})
    local rankStr=rankNum or getlocal("dimensionalWar_out_of_rank")

    local cellBkg
    if showJfInfoFun then
        cellBkg=G_addScale9Sp(cell, ccp(10,sy), "seaWar_rankCellBkg.png", CCRect(250,25,1,1), CCSizeMake(self.conW-20, 52), {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showJfInfoFun, touchNum=4} )
    else
        if rankNum then
            if rankNum < 4 then
                cellBkg=G_addSp(cell, ccp(10, sy), "seaWar_rankCellBkg"..rankNum..".png", {noTouch=true,anchorCcp=ccp(0,0)})
            else
                cellBkg=G_addScale9Sp(cell, ccp(10,sy), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(self.conW-20, 58), {anchorCcp=ccp(0,0)} )
            end
        end
    end
    local sy=G_getH(cellBkg)*0.5
    
    -- local rankSp
    -- if tonumber(rankStr)==1 then
    --     rankSp=CCSprite:createWithSpriteFrameName("top1.png")
    -- elseif tonumber(rankStr)==2 then
    --     rankSp=CCSprite:createWithSpriteFrameName("top2.png")
    -- elseif tonumber(rankStr)==3 then
    --     rankSp=CCSprite:createWithSpriteFrameName("top3.png")
    -- end
    -- if rankSp then
    --     rankSp:setPosition(45, sy)
    --     cellBkg:addChild(rankSp,3)
    -- else
        if rankNum then
            if rankNum > 3 then
                local numBkg=G_addSp(cellBkg, ccp(45, sy), "seaWar_rankNumBkg.png", {anchorCcp=ccp(0.5,0.5)})
                G_addLb(numBkg,ccp(G_getW(numBkg)*0.5, sy),rankStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
            end
        else
            G_addWrapLb(cellBkg,ccp(40, sy),rankStr,G_getLS(20,16),80,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
        end
    -- end

    local photoSp = playerVoApi:getPlayerPhotoSpGroup(headId,{bpic,apic},"player_bgSmall.png",nil)
    photoSp:setScale(50/G_getW(photoSp))
    photoSp:setAnchorPoint(ccp(1, 0.5))
    photoSp:setPosition(160, sy)
    cellBkg:addChild(photoSp, 2)

    G_addLb(cellBkg,ccp(166, sy),nameStr,G_getLS(20,18),{anchorCcp=ccp(0,0.5)})
    G_addLb(cellBkg,ccp(400, sy),scoreStr,G_getLS(20,18),{anchorCcp=ccp(0,0.5)})

    if infoFlag == true then
        G_addSp(cellBkg, ccp(G_getW(cellBkg)-5,G_getH(cellBkg)/2), "new_info_btn.png", {anchorCcp=ccp(1,0.5), noTouch=true})
    end
end

function serverSeaWarTeamJFPanel:initVS(cell)
    local sy=self.tvH
    local bkgSp=G_addScale9Sp(cell, ccp(0,self.tvH), "new_content_black.png", CCRect(9, 9, 1, 1), CCSizeMake(self.conW, 95), {anchorCcp=ccp(0,1), opacity=0})
    local bSp=G_addSp(bkgSp, ccp(5,0), "seaWar_jf_titleBkg.png", {anchorCcp=ccp(0,0)})
    bSp:setScaleX((self.conW-10)/G_getW(bSp))
    local bh=G_getH(bkgSp)

    local selfData, otherData = serverSeaWarTeamVoApi:getAllianceInfo(true)

    local fontSize = G_getLS(22,18)

    local totalScoreTb = {serverSeaWarTeamVoApi:getRankVsScore(1,5), serverSeaWarTeamVoApi:getRankVsScore(2,5)}
    eventDispatcher:dispatchEvent("sswt.main.refresh",{oType="totalScore", score=totalScoreTb})

    -- left
    G_addLb(bkgSp, ccp(20,bh-5), serverSeaWarTeamVoApi:getAllianceNameStr(selfData), fontSize, {anchorCcp=ccp(0,1), fColor=ccc3(173,199,238)})
    G_addLb(bkgSp, ccp(20,bh*0.5), getlocal("serverSeaWarTeam_totalScore"), fontSize, {anchorCcp=ccp(0,0.5)})
    G_addLb(bkgSp, ccp(70,5), totalScoreTb[1], fontSize, {anchorCcp=ccp(0,0)})

    -- right
    G_addLb(bkgSp, ccp(self.conW-20,bh-5), serverSeaWarTeamVoApi:getAllianceNameStr(otherData), fontSize, {anchorCcp=ccp(1,1), fColor=ccc3(255,142,146)})
    G_addLb(bkgSp, ccp(self.conW-20,bh*0.5), getlocal("serverSeaWarTeam_totalScore"), fontSize, {anchorCcp=ccp(1,0.5)})
    G_addLb(bkgSp, ccp(self.conW-70,5), totalScoreTb[2], fontSize, {anchorCcp=ccp(1,0)})

    sy=sy-bh-10
    G_addScale9Sp(cell, ccp(self.conW*0.5, sy), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(self.conW-10,sy), {anchorCcp=ccp(0.5,1)} )
    local titleSp=G_addSp(cell, ccp(self.conW*0.5, sy), "newUI_titleBkg1.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(titleSp, G_getC(titleSp), getlocal("serverSeaWarTeam_main_jfdb"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local diffY = 12
    sy=sy-80
    G_addLb(cell, ccp(self.conW*0.1, sy+diffY), serverSeaWarTeamVoApi:getRankVsScore(1,1), fontSize, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(173,199,238)})
    G_addLb(cell, ccp(self.conW*0.5, sy+diffY), getlocal("serverSeaWarTeam_main_jfInfoA1"), fontSize, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell, ccp(self.conW*0.9, sy+diffY), serverSeaWarTeamVoApi:getRankVsScore(2,1), fontSize, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,142,146)})
    G_addSp(cell, ccp(self.conW*0.5, sy-25), "seaWar_jf_line.png", {anchorCcp=ccp(0.5,1)})

    sy=sy-80
    G_addLb(cell, ccp(self.conW*0.1, sy+diffY), serverSeaWarTeamVoApi:getRankVsScore(1,2), fontSize, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(173,199,238)})
    G_addLb(cell, ccp(self.conW*0.5, sy+diffY), getlocal("serverSeaWarTeam_main_jfInfoA2"), fontSize, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell, ccp(self.conW*0.9, sy+diffY), serverSeaWarTeamVoApi:getRankVsScore(2,2), fontSize, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,142,146)})
    G_addSp(cell, ccp(self.conW*0.5, sy-25), "seaWar_jf_line.png", {anchorCcp=ccp(0.5,1)})

    sy=sy-80
    G_addLb(cell, ccp(self.conW*0.1, sy+diffY), serverSeaWarTeamVoApi:getRankVsScore(1,3), fontSize, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(173,199,238)})
    G_addLb(cell, ccp(self.conW*0.5, sy+diffY), getlocal("serverSeaWarTeam_main_jfInfoA3"), fontSize, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell, ccp(self.conW*0.9, sy+diffY), serverSeaWarTeamVoApi:getRankVsScore(2,3), fontSize, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,142,146)})
    G_addSp(cell, ccp(self.conW*0.5, sy-25), "seaWar_jf_line.png", {anchorCcp=ccp(0.5,1)})
end

function serverSeaWarTeamJFPanel:showJfPanel()
    local function hideFun()
        if self.jfMaskSp then
            self.jfMaskSp:removeFromParentAndCleanup(true)
            self.jfMaskSp=nil
        end
    end
    self.jfMaskSp=G_addScale9Sp(self.bgLayer, G_getC(self.bgLayer), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {layerNum=self.layerNum+1, anchorCcp=ccp(0.5,0.5), touchNum=4, callFun=hideFun, childNum=9})
    local dw=500
    local dh=320
    local bkgSp=G_addScale9Sp(self.jfMaskSp, G_getC(self.jfMaskSp), "seaWar_jf_infoBkg.png", CCRect(250, 70, 1, 1), CCSizeMake(dw,dh), {anchorCcp=ccp(0.5,0.5)} )
    G_addLb(bkgSp, ccp(dw*0.5,dh-26), getlocal("serverSeaWarTeam_main_jfInfo"), G_getLS(25,18), {anchorCcp=ccp(0.5,0.5)})

    for i=1,4 do
        G_addLb(bkgSp, ccp(G_getLS(60,20),dh-80-i*30), getlocal("serverSeaWarTeam_main_jfInfo"..i), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
        G_addLb(bkgSp, ccp(dw-100,dh-80-i*30), serverSeaWarTeamVoApi:getRankVsScore(1,i,true), 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})
    end

    local sureBtn=G_addSp(bkgSp, ccp(dw*0.5, 15), "newUI_btn5.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum+1, callFun=hideFun})
    G_addLb(sureBtn, G_getC(sureBtn), getlocal("confirm"), 20, {anchorCcp=ccp(0.5,0.5)})
end


