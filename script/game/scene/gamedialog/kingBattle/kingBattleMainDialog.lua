
-- 王者之争主界面 
kingBattleMainDialog=commonDialog:new()

function kingBattleMainDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.signBtnStatus = 0

    G_ap("public/kingBattle/kingBattleImage1")
    G_ap("public/kingBattle/kingBattleImage3")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("start_use_img/start_use_img.plist")
    return nc
end

function kingBattleMainDialog:dispose()
    base.pauseSync = false
    base:removeFromNeedRefresh(self)
    G_rp("public/kingBattle/kingBattleImage1")
    G_rp("public/kingBattle/kingBattleImage3")
    G_rj("public/kingBattle/kingBattle_banner1.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    kingBattleVoApi:removeSocket2()
end

function kingBattleMainDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    self:initContent()

    G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH-75), 15, "kingBattle_fire", {delay = 0.1, anchorCcp=ccp(0.5, 1), isblend=false, scale = 2, childNum=5})

    base.pauseSync = true
end

function kingBattleMainDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg)

    G_addSp_noPlist(self.contentBg, "public/kingBattle/kingBattle_banner1.png", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})

    self:initTop()

    base:addNeedRefresh(self)
end

function kingBattleMainDialog:initTop()

    self.statusStageLb = G_addWrapLb(self.contentBg, ccp(G_SW/2,G_SH-110), kingBattleVoApi:getStatusAndTimeStr(), G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})

    local paramTb = {}
    local infoItem, infoMenu = G_addInfoBtn(self.contentBg, self.layerNum, ccp(0,0), 5, "kingBattle_info",{touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})
    infoMenu:setPosition(0,0)
    infoItem:setPosition(G_SW-50, G_getPy(self.statusStageLb))

    local startPosY = G_SH - G_is5x(530, 400)
    G_addWrapLb(self.contentBg, ccp(G_SW/2,startPosY), kingBattleVoApi:getPlatListStr(), G_getLS(22,18), 600, {anchorCcp=ccp(0.5,0), childNum=3, lbType="center", lbTypeV="bottom"})

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:clickBtnHandler(tag)
    end

    local btnPosY = startPosY - 15
    local btnNum = 6
    local posXTb = G_getIconSequencePosx(2,(G_SW-40)/btnNum,G_SW/2,btnNum)
    self.btnTb = {}
    for i=1,btnNum,1 do
        local btnItem = GetButtonItem6("kingBattle_btnFunc"..i..".png",clickHandler,getlocal("kingBattle_funcBtnName"..i),G_getLS(20,16),37,100,1)
        infoMenu:addChild(btnItem)
        btnItem:setTag(10+i)
        btnItem:setAnchorPoint(ccp(0.5,1))
        btnItem:setPosition(posXTb[i],btnPosY)
        self.btnTb[i] = btnItem
    end
    
    local bottomLb = nil

    local function refreshBottomWord(tag)
        if tag < 3 then
            bottomLb:setString(getlocal("kingBattle_bottomDesc"..tag))
        elseif tag == 9 then
            bottomLb:setString(getlocal("kingBattle_bottomDesc3"))
        else
            bottomLb:setString(getlocal("kingBattle_bottomDesc"..(tag+1)))
        end
    end

    local barTv
    local barTvHeight = 120
    local barTvPosY = btnPosY - 120 - barTvHeight
    local barCellLength = 125
    local barCellNum = 1 + 1 + 1 + 1 + 5 -- 1格：预热 报名 小组 展示   5格：淘汰赛5轮 每1轮占1格
    self.statusBarWidth = barCellLength * barCellNum
    self.statusPointTb = {}
    local stausScheduleList = kingBattleVoApi:getStatusScheduleList()
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.statusBarWidth + 50, barTvHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function clickPointHandler(p1,p2,tag)
                if barTv and barTv:getScrollEnable()==true and barTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if G_isNull(bottomLb) == false then
                        refreshBottomWord(tag)
                    end
                end
            end

            local statusBarBg = G_addScale9Sp(cell, ccp(23,barTvHeight-25), "newUI_proBkg4.png", CCRect(136, 9, 2, 2), CCSizeMake(self.statusBarWidth + 4, 20), {anchorCcp=ccp(0,0.5), childNum=1} )
            self.statusBarSp = G_addSp(statusBarBg, ccp(2, G_getH(statusBarBg)/2), "newUI_pro4.png", {anchorCcp=ccp(0,0.5), childNum=1, noTouch=true})
            self.statusBarSp:setScaleX(0)
            for i=1,9,1 do
                local stagePointSp = G_addSp(statusBarBg, ccp(barCellLength*(i-1), G_getH(statusBarBg)/2), "kingBattle_point1.png", {tag=i, callFun=clickPointHandler, anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3})
                local sp = G_addSp(stagePointSp, getCenterPoint(stagePointSp), "kingBattle_point2.png", {tag=11, anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})
                local borderSp = G_addSp(stagePointSp, getCenterPoint(stagePointSp), "kingBattle_point3.png", {tag=12, anchorCcp=ccp(0.5,0.5), childNum=2, noTouch=true})
                self.statusPointTb[i] = stagePointSp
                sp:setVisible(false)
                borderSp:setVisible(false)
                G_addWrapLb(statusBarBg, ccp(G_getPx(stagePointSp),-20), stausScheduleList[i], G_getLS(20,16), barCellLength-5, {anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    barTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_SW-40,barTvHeight),nil)
    barTv:setPosition(20,barTvPosY)
    barTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    barTv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(barTv,1)
    
    local bottomDescIdx = self:refreshStatusBar()
    local bottomBg = G_addScale9Sp(self.contentBg, ccp(G_SW/2,100), "newUI_bkg20.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW-40, barTvPosY-130), {anchorCcp=ccp(0.5,0), childNum=1} )
    bottomLb = G_addWrapLb(bottomBg, ccp(G_getW(bottomBg)/2,G_getH(bottomBg)/2), " ", G_getLS(20,16), G_getW(bottomBg)-30, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="left", lbTypeV="center"})
    refreshBottomWord(bottomDescIdx)

    self.signBtnItem = GetButtonItem6("kingBattle_btn4.png",clickHandler,getlocal("dimensionalWar_help_title2"),G_getLS(20,16),37,100)
    infoMenu:addChild(self.signBtnItem)
    self.signBtnItem:setTag(17)
    self.signBtnItem:setPosition(G_SW/2,50)

    self:refreshSignBtnStatus()

    local rankItem = GetButtonItem6("kingBattle_btnRank.png",clickHandler)
    infoMenu:addChild(rankItem)
    rankItem:setTag(18)
    rankItem:setPosition(G_SW-50,G_getPy(self.signBtnItem))

    -- 3v3荣誉对决 入口
    if trioWarVoApi:checkOpen() == true then
        local trioWarEnterItem = GetButtonItem6("kingBattle_btnTrioWar.png",clickHandler,getlocal("trioWar_title"),G_getLS(20,16),37,120,1)
        infoMenu:addChild(trioWarEnterItem)
        trioWarEnterItem:setTag(19)
        trioWarEnterItem:setPosition(70, G_SH-150)
        table.insert(self.btnTb, trioWarEnterItem)
        
        G_addOneEff(trioWarEnterItem, ccp(G_getW(trioWarEnterItem)*0.5, G_getH(trioWarEnterItem)*0.5), 10, "kingBattle_btnTrioWar_eff", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}, scale = 1, childNum=5})
    end
    
    if acKbhsVoApi and acKbhsVoApi:isEnd() == false then
        local function showKbhs()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if acKbhsVoApi and acKbhsVoApi:isEnd() == false then
                acKbhsVoApi:showMainSD()
            end
        end

        local gotoItem = G_addBtn(self.contentBg, self.layerNum, ccp(posXTb[btnNum],btnPosY+90), nil, "kingBattle_btn_kbhs.png", "kingBattle_btn_kbhs.png", showKbhs, {useBtn6=true, touchNum=6, childNum=3, anchorCcp=ccp(0.5,0.5)})
    end
end

function kingBattleMainDialog:refreshSignBtnStatus()
    local newStatus = kingBattleVoApi:getSignUpBtnStatus()
    -- print("newStatus=== ",newStatus)
    if self.signBtnStatus ~= newStatus then
        self.signBtnStatus = newStatus
        if G_isNull(self.signBtnItem) == false then
            local lb = tolua.cast(self.signBtnItem:getChildByTag(37), "CCLabelTTF")
            if lb then
                lb:setString(getlocal("kingBattle_signBtnName"..newStatus))
            end
            if newStatus == 2 or newStatus >= 5 then
                self.signBtnItem:setEnabled(false)
            end
        end
    end
end

function kingBattleMainDialog:clickBtnHandler(tag)
    if tag == 11 then
        kingBattleVoApi:showScheduleDialog(self.layerNum + 1)
    elseif tag == 12 then
        kingBattleVoApi:showBetDialog(self.layerNum + 1)
    elseif tag == 13 then
        kingBattleVoApi:showOrderDialog(self.layerNum + 1)
    elseif tag == 14 then
        kingBattleVoApi:showTechDialog(self.layerNum + 1)
    elseif tag == 15 then
        kingBattleVoApi:showShopDialog(self.layerNum + 1)
    elseif tag == 16 then
        kingBattleVoApi:showHonorDialog(self.layerNum + 1)
    elseif tag == 17 then -- 报名
        if kingBattleVoApi:getStatus() == 1 then
            G_showTipsDialog(getlocal("kingBattle_matchPrompt2"))
            do return end
        elseif kingBattleVoApi:getStatus() == 2 then
            local function signCallBack()
                self:refreshSignBtnStatus()
            end
            kingBattleVoApi:requestSignNew(signCallBack)
        elseif self.signBtnStatus == 3 or self.signBtnStatus == 4 then
            if kingBattleVoApi:checkHasEnemy() == false then
                G_showTipsDialog(getlocal("kingBattle_schedulePrompt2"))
                do return end
            end
            kingBattleVoApi:showMainDialog(self.layerNum + 1)
        end
    elseif tag == 18 then -- 军团排名
        kingBattleVoApi:showSignRankDialog(self.layerNum + 1)
    elseif tag == 19 then
        trioWarVoApi:showMainDialog(self.layerNum + 1)
    end
end

function kingBattleMainDialog:refreshStatusBar()
    if G_isNull(self.statusBarSp) == true then
        do return 1 end
    end
    local status, leftTime, totalTime = kingBattleVoApi:getStatus()
    local total = 9 -- 9个格子
    local bRet = 1
    if status > 0 then
        local gone = (totalTime - leftTime) / totalTime
        if status > 20 then -- 淘汰赛 21~25
            local turn = status % 20
            gone = gone + 3 + turn - 1
        elseif status > 10 then -- 小组赛 11~13
            gone = gone + 2
        elseif status == 3 then -- 展示期 3
            gone = gone + 8
        else -- 预热和报名 1和2
            gone = gone + (status - 1)
        end
        bRet = math.floor(gone) + 1
        for k,v in pairs(self.statusPointTb) do
            if gone >= (k - 1) then
                local sp = tolua.cast(v:getChildByTag(11),"CCSprite")
                if sp then
                    sp:setVisible(true)
                end
                if math.floor(gone) == (k - 1) then
                    local borderSp = tolua.cast(v:getChildByTag(12),"CCSprite")
                    if borderSp then
                        borderSp:setVisible(true)
                    end
                end
            end
        end
        self.statusBarSp:setScaleX(gone / total * self.statusBarWidth / G_getW(self.statusBarSp))
    end
    return bRet
end

function kingBattleMainDialog:refreshBtnRedPoint()
    if self.btnTb then
        for k,v in pairs(self.btnTb) do
            if G_isNull(v) == false then
                if k == 2 then -- 竞猜
                    if kingBattleVoApi:checkBetHasNew() == true then
                        G_addRedPointSp(v,ccp(55,55))
                    else
                        G_removeRedPointSp(v)
                    end
                elseif k == 3 then -- 战令
                    if kingBattleVoApi:checkOrderCanReward() == true then
                        G_addRedPointSp(v,ccp(55,55))
                    else
                        G_removeRedPointSp(v)
                    end
                elseif k == 4 then -- 科技
                    if kingBattleVoApi:checkTechCanDonate() > 0 or kingBattleVoApi:checkHeaterCanCollet() == true or kingBattleVoApi:checkHeaterIsIdle() == true then
                        G_addRedPointSp(v,ccp(55,55))
                    else
                        G_removeRedPointSp(v)
                    end 
                end
            end
        end
    end
    if G_isNull(self.signBtnItem) == false then
        if (kingBattleVoApi:getBattleStatus() == 1 or kingBattleVoApi:getBattleStatus() == 2) and kingBattleVoApi:checkTaskCanReward() == true then
            G_addRedPointSp(self.signBtnItem)
        else
            G_removeRedPointSp(self.signBtnItem)
        end
    end
end

function kingBattleMainDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    self:refreshStatusBar()
    self:refreshSignBtnStatus()
    self:refreshBtnRedPoint()
end


