
-- 王者之争 3v3 主界面 
trioWarMainDialog=commonDialog:new()

function trioWarMainDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/trioWar/trioWarImage")
    return nc
end

function trioWarMainDialog:dispose()
    eventDispatcher:removeEventListener("trioWar.main.refresh",self.refreshListener)
    -- base.pauseSync = false
    base:removeFromNeedRefresh(self)
    G_rp("public/trioWar/trioWarImage")
    G_rj("public/trioWar/trioWar_bkg_1.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    -- kingBattleVoApi:removeSocket2()
end

function trioWarMainDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    G_addSp_noPlist(self.bgLayer, "public/trioWar/trioWar_bkg_1.jpg", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})

    G_addSp(self.bgLayer, ccp(G_SW/2,0), "trioWar_bottomFire.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    local st, et = trioWarVoApi:getStartAndEndTime()
    local battleEnd = st + trioWarVoApi:getCfg("ShopRefresh")*7*24*60*60
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-92), getlocal("trioWar_time1",{activityVoApi:getActivityTimeStr(st, battleEnd)}), 20, {anchorCcp=ccp(0.5, 1),childNum=1})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, G_getPy(timeLabel1)-G_getH(timeLabel1)-8), getlocal("trioWar_time2",{activityVoApi:getActivityTimeStr(battleEnd, et)}), 20, {anchorCcp=ccp(0.5, 1),childNum=1})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_getPy(timeLabel2)+5), 8, "trioWar_info_",{touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=1})

    local function btnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            trioWarVoApi:showSetTroopDialog(self.layerNum+1)
        elseif tag == 12 then
            trioWarVoApi:showRewardSD(self.layerNum+1,self)
        elseif tag == 13 then
            trioWarVoApi:showShopDialog(self.layerNum+1)
        elseif tag == 14 then
            trioWarVoApi:showRankDialog(self.layerNum+1)
        elseif tag == 15 then
            trioWarVoApi:showRecordDialog(self.layerNum+1)
        end
    end

    -- 设置部队
    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0,0), nil, "newUI_btn19.png","newUI_btn19.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    btnItem1:setAnchorPoint(ccp(1,0.5))
    btnItem1:setPosition(G_SW-20, G_SH-190)
    btnItem1:setTag(11)

    -- 奖励
    local btnItem2 = GetButtonItem6("adj_icon_rewardPreview.png",btnHandler)
    btnMenu:addChild(btnItem2)
    btnItem2:setAnchorPoint(ccp(0,0.5))
    btnItem2:setPosition(20, G_getPy(btnItem1))
    btnItem2:setTag(12)
    self.rewardBtnItem = btnItem2

    -- 商店
    local btnItem3 = GetButtonItem6("crossDrill_market.png",btnHandler)
    btnMenu:addChild(btnItem3)
    btnItem3:setAnchorPoint(ccp(0,0.5))
    btnItem3:setPosition(20, G_getPy(btnItem2)-G_getH(btnItem2)-20)
    btnItem3:setTag(13)

    -- 排行榜
    local btnItem4 = GetButtonItem6("adj_icon_rank.png",btnHandler)
    btnMenu:addChild(btnItem4)
    btnItem4:setAnchorPoint(ccp(1,0.5))
    btnItem4:setPosition(G_SW-20, G_getPy(btnItem2)-G_getH(btnItem2)-20)
    btnItem4:setTag(14)

    -- 战斗记录
    local btnItem5 = GetButtonItem6("adj_icon_record.png",btnHandler)
    btnMenu:addChild(btnItem5)
    btnItem5:setAnchorPoint(ccp(0,0.5))
    btnItem5:setPosition(20, G_getPy(btnItem3)-G_getH(btnItem3)-20)
    btnItem5:setTag(15)

    self:initContent()

    -- kingBattleVoApi:checkNeedConnectSocket2(callBack)

    -- base.pauseSync = true
    base:addNeedRefresh(self)

    local function refreshListener(event,data)
        if self:checkCanRefresh() == true then
            self:initBtn()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("trioWar.main.refresh",refreshListener)
end

function trioWarMainDialog:initContent()

    local st, et = trioWarVoApi:getStartAndEndTime()
    local dayNum = trioWarVoApi:getOpenDays()
    local cellWidth = 100
        
    if G_isNull(self.contentBg) == true then

        self.contentBg=CCLayer:create()
        self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
        self.contentBg:setPosition(0,0)
        self.bgLayer:addChild(self.contentBg)

        local tvBg = G_addSp(self.contentBg, ccp(G_SW/2,G_SH-850), "trioWar_scheduleBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
        local leftSp = G_addSp(self.contentBg, ccp(0,G_getPy(tvBg)+G_getH(tvBg)/2), "trioWar_alpha.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=3})
        leftSp:setFlipX(true)
        G_addSp(self.contentBg, ccp(G_SW,G_getPy(tvBg)+G_getH(tvBg)/2), "trioWar_alpha.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=3})

        local cellHeight = G_getH(tvBg)
        local xDiff = 30
        -- 显示部队列表
        local function showTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return dayNum
            elseif fn=="tableCellSizeForIndex" then
                if idx == 0 or (idx == dayNum-1) then
                    return CCSizeMake(cellWidth+xDiff, cellHeight)
                else
                    return CCSizeMake(cellWidth, cellHeight)
                end
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local dayIdx = idx+1
                local dateStr = G_getDataTimeStr(G_getWeeTs(st+(dayIdx-1)*86400), false,true)
                local status = trioWarVoApi:getDayStatus(dayIdx)
                local posX = idx == 0 and xDiff or 0
                local pointPic, barPic, dateColor = "trioWar_point2.png", "trioWar_bar2.png", ccc3(255,240,180)
                if status == 1 or status == 3 then
                    pointPic, barPic, dateColor = "trioWar_point1.png", "trioWar_bar1.png", ccc3(197,207,232)
                end
                local pointSp = G_addSp(cell, ccp(posX,cellHeight/2), pointPic, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})

                G_addLb(cell, ccp(posX,cellHeight/2-20), dateStr, 20, {anchorCcp=ccp(0.5,1), childNum=2, fColor=dateColor})

                if dayIdx == dayNum then
                    G_addSp(cell, ccp(posX+cellWidth,cellHeight/2), pointPic, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
                    G_addLb(cell, ccp(posX+cellWidth,cellHeight/2-20), G_getDataTimeStr(G_getWeeTs(st+dayIdx*86400), false,true), 20, {anchorCcp=ccp(0.5,1), childNum=2, fColor=dateColor})
                end
                    
                local barSp = G_addScale9Sp(cell, ccp(posX,cellHeight/2), barPic, CCRect(5, 5, 2, 2), CCSizeMake(cellWidth, 12), {anchorCcp=ccp(0,0.5), childNum=1})

                if dayIdx < trioWarVoApi:getCurDayIdx() then
                    G_addOneEff(cell, ccp(G_getPx(barSp)+cellWidth/2, G_getPy(barSp)), 10, "trioWar_eff_bar", {anchorCcp=ccp(0.5,0.5), delay = 0.1, scale = 1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                elseif dayIdx == trioWarVoApi:getCurDayIdx() then
                    G_addOneEff(pointSp, ccp(G_getW(pointSp)/2, G_getH(pointSp)/2), 10, "trioWar_eff_point", {anchorCcp=ccp(0.5,0.5), delay = 0.1, scale = 1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                end
                
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end

        local hd=LuaEventHandler:createHandler(showTvCallBack)
        self.scheduleTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_SW-40,cellHeight),nil)
        self.scheduleTv:setPosition(40,G_getPy(tvBg)+15)
        self.scheduleTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.scheduleTv:setMaxDisToBottomOrTop(20)
        self.contentBg:addChild(self.scheduleTv,2)
    end

    local curDayIdx = trioWarVoApi:getCurDayIdx()
    local targetPosX = 0 - curDayIdx*cellWidth + 300
    if targetPosX > 0 then
        targetPosX = 0
    elseif targetPosX < (600 - dayNum*cellWidth) then
        targetPosX = 600 - dayNum*cellWidth
    end
    local pos = self.scheduleTv:getRecordPoint()
    pos.x = targetPosX
    self.scheduleTv:recoverToRecordPoint(pos)

    self:initBtn()
end

function trioWarMainDialog:initBtn()

    if G_isNull(self.contentBg) == true then
        do return end
    end

    local menu = tolua.cast(self.contentBg:getChildByTag(111), "CCMenu")
    if menu then
        menu:removeFromParentAndCleanup(true)
        menu = nil
    end

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            -- 没队伍，创建
            if trioWarVoApi:getTeamStatus() == 0 then
                if trioWarVoApi:checkSetTroop() == false then
                    G_showTipsDialog(getlocal("trioWar_prompt1"))
                    trioWarVoApi:showSetTroopDialog(self.layerNum+1)
                    do return end
                end
                local function rCallBack()
                    trioWarVoApi:showTeamDialog(self.layerNum+1,trioWarVoApi:getTeamId())
                    self:initBtn()
                end
                trioWarVoApi:createTeam(rCallBack)
            else
                -- -- 有队伍了，进入
                trioWarVoApi:showTeamDialog(self.layerNum+1,trioWarVoApi:getTeamId())
            end
        elseif tag == 12 then
            trioWarVoApi:showTeamListSD(self.layerNum+1,self)
        end
    end

    local teamStatus = trioWarVoApi:getTeamStatus()

    if trioWarVoApi:getStatus() > 1 and teamStatus == 0 then
        do return end
    end

    local btnStr, btnPic = getlocal("trioWar_createTeam"), "newUI_btn4.png"
    if teamStatus > 0 then
        btnStr = getlocal("oceanExpedition_report_tab2")
        btnPic = "newUI_btn5.png"
    end
    local btnItem, btnMenu = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), btnStr, btnPic, btnPic, clickBtnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=6, fsize=G_getLS(20,16)})
    btnItem:setPosition(G_SW/2, G_SH-910)
    btnItem:setTag(11)

    if teamStatus == 0 then
        local joinItem = GetButtonItem6("newUI_btn5.png",clickBtnHandler,getlocal("trioWar_joinTeam"),G_getLS(20,16))
        joinItem:setPosition(G_SW*3/4-50, G_SH-910)
        btnMenu:addChild(joinItem)
        joinItem:setTag(12)

        btnItem:setPositionX(G_SW/4+50)
    end

    menu = btnMenu
    menu:setTag(111)
end

function trioWarMainDialog:initTableView()
    
end

function trioWarMainDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.rewardBtnItem) == false then
        if trioWarVoApi:checkCanReward() == true then
            G_addRedPointSp(self.rewardBtnItem,ccp(48,48))
        else
            G_removeRedPointSp(self.rewardBtnItem)
        end
    end

end


