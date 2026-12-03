
-- 飞鹰计划 排行榜界面 
acFyjhRankDialog=commonDialog:new()

function acFyjhRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.myRank = nil

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function acFyjhRankDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end

function acFyjhRankDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    local st1, et1 = acFyjhVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-118), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,0), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)+G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acFyjhVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-122), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
end

function acFyjhRankDialog:initTableView()

    local headerBgSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-175), "newUI_bkg6.png",CCRect(9, 9, 2, 2), CCSizeMake(613, 30), {anchorCcp=ccp(0.5,0.5), childNum=1})

    self.posXTb = {55,350,550}
    self.lbWidthTb = {100,200,130}
    local wordTb = {getlocal("rank"),getlocal("heroTrial_help_title1"),getlocal("serverwar_point")}
    for k,v in pairs(wordTb) do
        G_addWrapLb(self.bgLayer, ccp(self.posXTb[k], G_getPy(headerBgSp)), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end

    self.cellWidth = G_SW
    self.cellHeight = 115
    self.dataList = acFyjhVoApi:getRankList()
    self.tvNum = math.min(SizeOfTable(self.dataList), acFyjhVoApi:getCfg("showNum"))
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getPy(headerBgSp)-15-120),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,120)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})

    local bgWidth,bgHeight = G_getW(myRankBg), G_getH(myRankBg)
    G_addWrapLb(myRankBg, ccp(25, bgHeight/2+5), getlocal("ac_fshh_title",{acFyjhVoApi:getMyRankScore()}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})

    local myRankStr = getlocal("dimensionalWar_out_of_rank")
    local myRank = acFyjhVoApi:getMyRank()
    if myRank ~= nil and myRank <= acFyjhVoApi:getCfg("rankNum") then
        myRankStr = myRank
    end
    G_addWrapLb(myRankBg, ccp(25, bgHeight/2-5), getlocal("ac_smpm_lb2",{myRankStr}), G_getLS(20,16), 300, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acFyjhVoApi:showRankRwdSD(self.layerNum+1,self,myRank)
    end
    local btnItem1 = G_addBtn(myRankBg, self.layerNum, ccp(0, 0), getlocal("ac_ryml_tab1"), "newUI_btn4.png","newUI_btn4.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    btnItem1:setAnchorPoint(ccp(1,0.5))
    btnItem1:setPosition(bgWidth-15, bgHeight/2)

    if acFyjhVoApi:checkRankCanReward() == true then
        G_addRedPointSp(btnItem1)
    end
end

function acFyjhRankDialog:eventHandler(handler,fn,idx,cel)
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
                    G_addWrapLb(cellBg, ccp(self.posXTb[k]-12, bgHeight/2+5), v, 20, self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                end
            else
                G_addWrapLb(cellBg, ccp(self.posXTb[k]-12, bgHeight/2), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                if k == 2 then
                    local params = {}
                    params.posX = 125
                    params.headWidth = 80
                    params.posY = G_getH(cellBg)/2 + params.headWidth/2
                    params.parent = cellBg
                    params.pic = pic
                    params.border = bpic
                    params.add = apic
                    G_addPhotoCommon(params)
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
