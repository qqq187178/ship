acQsjcTab2={}

function acQsjcTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function acQsjcTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.myRank = acQsjcVoApi:getMyRank()
    self.rankList = acQsjcVoApi:getRankList()

    self:initContent()

    return self.bgLayer
end

function acQsjcTab2:initContent()
    self.cellWidth = G_SW
    self.cellHeight = 115

    G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-135), "ac_qsjc_rank_title_bkg.png", CCRect(15, 15, 2, 2), CCSizeMake(G_SW-20, 36), {anchorCcp=ccp(0.5, 0.5)})
    G_addWrapLb(self.bgLayer, ccp(120+35, G_SH-135), getlocal("ac_qsjc_rank_playerInfo"), G_getLS(22,18), 120, {anchorCcp=ccp(0.5,0.5), childNum=6, lbType="center"})
    G_addWrapLb(self.bgLayer, ccp(295+35, G_SH-135), getlocal("ac_qsjc_rank_winNum"), G_getLS(22,18), 100, {anchorCcp=ccp(0.5,0.5), childNum=6, lbType="center"})
    -- G_addWrapLb(self.bgLayer, ccp(410+35, G_SH-135), getlocal("ac_qsjc_rank_zj"), G_getLS(22,18), 100, {anchorCcp=ccp(0.5,0.5), childNum=6, lbType="center"})
    G_addWrapLb(self.bgLayer, ccp(500+35, G_SH-135), getlocal("ac_qsjc_rank_db"), G_getLS(22,18), 100, {anchorCcp=ccp(0.5,0.5), childNum=6, lbType="center"})

    self.tvNum = #self.rankList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-280),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,115)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local myRankBg = G_addSp(self.bgLayer, ccp(self.cellWidth/2, 5), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
    G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2+10), getlocal("ac_qsjc_rank_tjz", {acQsjcVoApi:getRankGetNum()}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
    local rankStr = self.myRank == -1 and getlocal("dimensionalWar_out_of_rank") or self.myRank
    G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2-10), getlocal("shanBattle_myRank",{rankStr}), G_getLS(20,16), 350, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acQsjcVoApi:showRankRewardSD(self.layerNum+1,self)
    end
    G_addBtn(myRankBg, self.layerNum, ccp(G_getW(myRankBg)-35,G_getH(myRankBg)/2), "", "ac_qsjc_rewardBtn.png", "ac_qsjc_rewardBtn.png", clickHandler, {touchNum=6,anchorCcp=ccp(1,0.5),childNum=1})

    -- 防止点穿
    -- local touchBlockTop1=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-100), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=5})
    -- touchBlockTop1:setVisible(false)
    -- 防止点穿
    local touchBlockTop2=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 115), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=5})
    touchBlockTop2:setVisible(false)
end

function acQsjcTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.rankList[cellIdx]
        local cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "ac_qsjc_rank_other_bkg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        if cellIdx < 4 then
            G_addSp(cellBg,ccp(0,bgHeight/2),"seaDrillWar_rank"..cellIdx..".png",{anchorCcp=ccp(0,0.5), childNum=1})
        else
            G_addWrapLb(cellBg, ccp(60-17, bgHeight/2+5), cellIdx, 20, 70, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        end

        local params = {}
        params.headWidth = 80
        params.posX = 125
        params.posY = G_getH(cellBg)/2
        params.parent = cellBg
        params.pic = cellData[4]
        params.border = cellData[5] or ""
        params.add = cellData[6] or ""
        G_addPhotoCommon(params,true)

        G_addWrapLb(cellBg, ccp(220+20, G_getH(cellBg)/2+5), cellData[3], G_getLS(20,16), 175, {anchorCcp=ccp(0.5,0), lbType="center"})
        G_addLb(cellBg, ccp(220+20, G_getH(cellBg)/2-5), cellData[1], 20, {anchorCcp=ccp(0.5,1)})
        G_addLb(cellBg, ccp(300+28, G_getH(cellBg)/2), cellData[9], 20, {anchorCcp=ccp(0.5,0.5)})
        -- G_addLb(cellBg, ccp(400+35, G_getH(cellBg)/2), cellData[8], 20, {anchorCcp=ccp(0.5,0.5)})
        G_addLb(cellBg, ccp(490+35, G_getH(cellBg)/2), cellData[7], 20, {anchorCcp=ccp(0.5,0.5)})

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function acQsjcTab2:dispose()
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil

    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end
