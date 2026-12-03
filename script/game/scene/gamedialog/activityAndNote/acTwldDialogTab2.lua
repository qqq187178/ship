-- 活动 天外来敌 第2页 
acTwldDialogTab2={}

function acTwldDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
	return nc
end

function acTwldDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acTwldDialogTab2:initContent()
	
    local paramTb = {
        nil,
        {acTwldVoApi:getCfg("exploreNeed")}, 
        {acTwldVoApi:getCfg("exploreTime"), acTwldVoApi:getCfg("duration")/3600}, 
        {acTwldVoApi:getCfg("exploreLimit")}, 
        nil,
        {acTwldVoApi:getCfg("rankLimit")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 6, "ac_twld_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, strKeyTb=strKeyTb, childNum=5, labelCanScroll=true})

    local st1, et1 = acTwldVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-170), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)-G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acTwldVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_getPy(activeTimeLb) - G_getH(activeTimeLb) - 3), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=ccc3(236,218,98), isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    local headerBgSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-245), "newUI_bkg6.png",CCRect(9, 9, 2, 2), CCSizeMake(613, 30), {anchorCcp=ccp(0.5,0.5), childNum=1})

    self.posXTb = {55,350,550}
    self.lbWidthTb = {100,200,130}
    local wordTb = {getlocal("rank"),getlocal("heroTrial_help_title1"),getlocal("property_add_dmg")}
    for k,v in pairs(wordTb) do
        G_addWrapLb(self.bgLayer, ccp(self.posXTb[k], G_getPy(headerBgSp)), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end

    self.cellWidth = G_SW
    self.cellHeight = 115
    self.dataList = acTwldVoApi:getRankList()
    self.tvNum = math.min(SizeOfTable(self.dataList), acTwldVoApi:getCfg("showLimit"))
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getPy(headerBgSp)-15-120),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,120)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum < 1 then
        G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH/2), getlocal("killRace_rank_no_player"), G_t4, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    local myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})

    local bgWidth,bgHeight = G_getW(myRankBg), G_getH(myRankBg)
    G_addWrapLb(myRankBg, ccp(25, bgHeight/2+5), getlocal("ac_twld_rankMyDmg",{acTwldVoApi:getMyRankScore()}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})

    local myRankStr = getlocal("dimensionalWar_out_of_rank")
    local myRank = acTwldVoApi:getMyRank()
    if myRank ~= nil and myRank <= acTwldVoApi:getCfg("showLimit") then
        myRankStr = myRank
    end
    G_addWrapLb(myRankBg, ccp(25, bgHeight/2-5), getlocal("peakArena_myGrade",{myRankStr}), G_getLS(20,16), 300, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acTwldVoApi:showRankRwdSD(self.layerNum+1,self,myRank)
    end
    local btnItem1 = G_addBtn(myRankBg, self.layerNum, ccp(0, 0), getlocal("ac_ryml_tab1"), "newUI_btn4.png","newUI_btn4.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    btnItem1:setAnchorPoint(ccp(1,0.5))
    btnItem1:setPosition(bgWidth-15, bgHeight/2)

    if acTwldVoApi:checkRankCanReward() == true then
        G_addRedPointSp(btnItem1)
    end

end

function acTwldDialogTab2:eventHandler(handler,fn,idx,cel)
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

function acTwldDialogTab2:dispose()
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end
