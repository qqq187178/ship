
-- 海底蓝洞 排行榜页签
blueCaveRankDialogTab1={}

function blueCaveRankDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function blueCaveRankDialogTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end

function blueCaveRankDialogTab1:init(layerNum,parent,rankType)

    self.layerNum = layerNum
    self.parent = parent
    self.rankType = rankType

    self.bgLayer = CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:setPosition(0,0)

    self.cellWidth = G_SW
    self.cellHeight = 115
    self.dataList = blueCaveVoApi:getRankList(rankType)
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-280),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,120)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(self.bgLayer, ccp(G_SW/2, 120+(G_SH-280)/2), getlocal("activity_getRich_norank"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    local myRank = self:getMyRank()
    local myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})
    local bgWidth,bgHeight = G_getW(myRankBg), G_getH(myRankBg)
    local weekMaxLevel = (rankType == 1 and blueCaveVoApi:getThisWeekMaxLevel() or blueCaveVoApi:getLastWeekMaxLevel()) * 100
    local powerLb = G_addWrapLb(myRankBg, ccp(15, bgHeight*3/4), getlocal("blueCave_rankDesc1",{weekMaxLevel}), G_getLS(20,16), 400, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    local ranklLb = G_addWrapLb(myRankBg, ccp(G_getPx(powerLb), bgHeight/4), getlocal("blueCave_rankDesc2",{myRank > 0 and myRank or getlocal("ac_qcbs_wsb")}), G_getLS(20,16), 400, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    if rankType == 2 then
        powerLb:setPositionY(bgHeight*3/4+5)
        ranklLb:setPositionY(bgHeight/2)
        G_addWrapLb(myRankBg, ccp(G_getPx(powerLb), bgHeight/4-5), getlocal("blueCave_rankDesc3"), G_getLS(20,16), 400, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    end

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        blueCaveVoApi:showRewardDisplaySD(self.layerNum+1,self,1)
    end
    G_addBtn(myRankBg, self.layerNum, ccp(bgWidth-15, bgHeight/2), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickHandler, { useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=8})

    -- 一行描述
    -- G_addWrapLb(myRankBg, ccp(G_getW(myRankBg)-10, ranklLb:getPositionY()), getlocal("kingBattle_rankRefreshDesc"), G_getLS(20,16), 300, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    return self.bgLayer
end

function blueCaveRankDialogTab1:getMyRank()
    if self.dataList then
        for k, v in pairs(self.dataList) do
            if G_checkIsSameString(v[1],playerVoApi:getUid()) == true then
                return k
            end
        end
    end
    return 0
end

function blueCaveRankDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellRank = idx + 1
        local cellData = self.dataList[cellRank]
        local cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "ac_bbw_rank_bkg4.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        if idx < 3 then
            G_addSp(cellBg,ccp(0,bgHeight/2),"seaDrillWar_rank"..(cellRank)..".png",{anchorCcp=ccp(0,0.5), childNum=1})
        else
            G_addSp(cellBg, ccp(45, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            G_addLb(cellBg, ccp(45, bgHeight/2+5), cellRank, 20, {anchorCcp=ccp(0.5,0.5), childNum=2})
        end
        
        local params = {}
        params.posX = 105
        params.headWidth = 80
        params.posY = bgHeight/2+params.headWidth/2
        params.parent = cellBg
        params.pic = cellData[3] or 201
        params.border = cellData[4] or ""
        params.add = cellData[5] or ""
        G_addPhotoCommon(params)

        -- 玩家名字
        local nameLb = G_addWrapLb(cellBg, ccp(200, bgHeight/2), cellData[2], G_getLS(22, 18), 200, {anchorCcp=ccp(0, 0.5), lbType="left",lbTypeV="center"})
				    
        -- 累积通过
        local valueLb = G_addWrapLb(cellBg, ccp(500, bgHeight/2), getlocal("blueCave_rankDesc1",{cellData[6]*100}), G_getLS(20, 16), 185, {anchorCcp=ccp(0.5, 0.5), lbType="center",lbTypeV="center"})

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end
