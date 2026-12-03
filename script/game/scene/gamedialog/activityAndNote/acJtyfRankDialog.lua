
-- 军团研发 排行榜界面 
acJtyfRankDialog=commonDialog:new()

function acJtyfRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.myRank = nil

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function acJtyfRankDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end

function acJtyfRankDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    local st1, et1 = acJtyfVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-118), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,0), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_acDateColor1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)+G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acJtyfVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-122), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=G_acDateColor2, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
end

function acJtyfRankDialog:initTableView()

    local headerBgSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-175), "newUI_bkg6.png",CCRect(9, 9, 2, 2), CCSizeMake(613, 30), {anchorCcp=ccp(0.5,0.5), childNum=1})

    self.posXTb = {55,300,550}
    self.lbWidthTb = {100,200,130}
    local wordTb = {getlocal("rank"),getlocal("alliance_info_title"),getlocal("ac_jtyf_score")}
    for k,v in pairs(wordTb) do
        G_addWrapLb(self.bgLayer, ccp(self.posXTb[k], G_getPy(headerBgSp)), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end

    self.cellWidth = G_SW
    self.cellHeight = 115
    self.dataList = acJtyfVoApi:getRankList()
    self.tvNum = math.min(SizeOfTable(self.dataList), acJtyfVoApi:getCfg("rankNum"))
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getPy(headerBgSp)-15-110-55),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,110+55)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 55), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})

    local bgWidth,bgHeight = G_getW(myRankBg), G_getH(myRankBg)
    G_addWrapLb(myRankBg, ccp(25, bgHeight/2+5), getlocal("ac_jtyf_rankMyScore",{acJtyfVoApi:getScoreA()}), G_getLS(20,16), 270, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})

    local myRankStr = getlocal("dimensionalWar_out_of_rank")
    local myRank = acJtyfVoApi:getMyRank()
    if myRank ~= nil and myRank <= acJtyfVoApi:getCfg("rankNum") then
        myRankStr = myRank
    end
    G_addWrapLb(myRankBg, ccp(25, bgHeight/2-5), getlocal("fireLand_allianceRank",{myRankStr}), G_getLS(20,16), 270, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

    local btnItem2 = nil
    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            acJtyfVoApi:showRankRwdSD(self.layerNum+1,self)
        elseif tag == 12 then
            if allianceVoApi:checkIsHasAlliance(self.layerNum+1) == false then
                do return end
            end
            if acJtyfVoApi:checkIsDisplayStatus() == false then
                G_showTipsDialog(getlocal("ac_Hfdz_task_tab2_lb7"))
                do return end
            end
            local canReward, errCode = acJtyfVoApi:checkCanRankReward()
            if canReward == false then
                G_showTipsDialog(getlocal("ac_jtyf_rankRwdTips"..errCode,{acJtyfVoApi:getCfg("gLimit")}))
                do return end
            end
            if myRank == nil then
                G_showTipsDialog(getlocal("fireLand_rewardPrompt"))
                do return end
            end
            local function rCallBack()
                if G_isNull(btnItem2) == false then
                    btnItem2:setEnabled(false)
                    local lb = tolua.cast(btnItem2:getChildByTag(37),"CCLabelTTF")
                    lb:setString(getlocal("activity_hadReward"))
                end
            end
            acJtyfVoApi:requestRankReward(rCallBack,myRank)
        end
    end
    local btnItem1, btnMenu = G_addBtn(myRankBg, self.layerNum, ccp(0, 0), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3, tag=11})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(bgWidth-50, bgHeight/2)

    local btnStr = getlocal("daily_scene_get")
    btnItem2 = GetButtonItem6("newUI_btn4.png",clickHandler,btnStr,G_getLS(20,16),37)
    btnItem2:setPosition(bgWidth-175, G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)

    local canReward, errCode = acJtyfVoApi:checkCanRankReward()
    if canReward == false and errCode == 1 then
        btnItem2:setEnabled(false)

        local lb = tolua.cast(btnItem2:getChildByTag(37),"CCLabelTTF")
        lb:setString(getlocal("activity_hadReward"))
    end

    G_addWrapLb(myRankBg, ccp(G_getW(myRankBg)/2, -25), getlocal("ac_jtyf_rankNeedScore",{acJtyfVoApi:getCfg("rankLimit")}), G_getLS(20,16), G_getW(myRankBg)-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end

function acJtyfRankDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellRank = idx + 1
        local cellData = self.dataList[cellRank]
        local sid = cellData[1]
        local uid = cellData[2]
        local nameStr = cellData[3]
        local pic = cellData[4]
        local bpic = cellData[5]
        local apic = cellData[6]
        local score = cellData[7]

        local cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "ac_bbw_rank_bkg4.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        if idx < 3 then
            G_addSp(cellBg,ccp(0,bgHeight/2),"seaDrillWar_rank"..(cellRank)..".png",{anchorCcp=ccp(0,0.5), childNum=1})
        end
        local wordTb = {cellRank,"S"..sid.." "..nameStr,FormatNumber(score)}
        for k,v in pairs(wordTb) do
            if k == 1 then
                if v > 3 then
                    G_addSp(cellBg, ccp(self.posXTb[k]-12, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                    G_addWrapLb(cellBg, ccp(self.posXTb[k]-12, bgHeight/2+5), v, 20, self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})
                end
            else
                G_addWrapLb(cellBg, ccp(self.posXTb[k]-12, bgHeight/2), v, G_getLS(20,18), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})
                -- if k == 2 then
                --     local params = {}
                --     params.posX = 125
                --     params.headWidth = 80
                --     params.posY = G_getH(cellBg)/2 + params.headWidth/2
                --     params.parent = cellBg
                --     params.pic = pic
                --     params.border = bpic
                --     params.add = apic
                --     G_addPhotoCommon(params)
                -- end
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end
