-- 活动进化骰子 第3页 排行榜
acJhszDialogTab3={}

function acJhszDialogTab3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
	return nc
end

function acJhszDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
    self.rankList = acJhszVoApi:getRankList()

	self:initContent()

	return self.bgLayer
end

function acJhszDialogTab3:initContent()

    G_addSp_noPlist(self.bgLayer, "public/acFsjnl/acFsjnl_banner_rank.png", ccp(G_SW/2,G_SH-150), {noTouch=true,anchorCcp=ccp(0.5,1), childNum=0})

    local st, et = acJhszVoApi:getDisplayDate()
    local str = getlocal("recRewardTime") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-180), str, G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0.5), childNum=5, lbType="center", lbTypeV="center"})
	
    self:initTv(self.bgLayer)
end

function acJhszDialogTab3:initTv(layer)

    self.cellNum = #self.rankList
    self.cellWidth = G_SW
    self.cellHeight = 120

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-205-120),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,120)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.cellNum <= 0 then
        self.noNumLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, 120+(G_SH-350)/2), getlocal("activity_getRich_norank"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    self:initMyRank()
end

function acJhszDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellRank = idx + 1
        local cellData = self.rankList[cellRank]
        if cellData then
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
            params.pic = cellData[4] or 201
            params.border = cellData[5] or ""
            params.add = cellData[6] or ""
            G_addPhotoCommon(params)

            -- 玩家名字
            local nameLb = G_addWrapLb(cellBg, ccp(200, bgHeight/2), cellData[3], G_getLS(22, 18), 200, {anchorCcp=ccp(0, 0.5), lbType="left",lbTypeV="center", fColor=G_subTitleColor})
                        
            -- 累积通过
            local valueLb = G_addWrapLb(cellBg, ccp(500, bgHeight/2), getlocal("acJhsz_rankScore",{cellData[7]}), G_getLS(20, 16), 185, {anchorCcp=ccp(0.5, 0.5), lbType="center",lbTypeV="center"})

        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function acJhszDialogTab3:initMyRank()

    if G_isNull(self.myRankBg) == false then
        self.myRankBg:removeFromParentAndCleanup(true)
        self.myRankBg = nil
    end

    self.myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})
    local myRank = self:getMyRank()
    local myScore = acJhszVoApi:getMyRankScore()
    local bgWidth,bgHeight = G_getW(self.myRankBg), G_getH(self.myRankBg)
    local powerLb = G_addWrapLb(self.myRankBg, ccp(15, bgHeight*3/4), getlocal("acJhsz_myRankScore",{myScore}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    local rankStr = ""
    if myRank > 0 then
        rankStr = myRank
    else
        local needScore = acJhszVoApi:getCfg("min")
        if myScore >= needScore then
            local cfg = acJhszVoApi:getCfg("rank")
            cfg = cfg[#cfg]
            rankStr = cfg.num[2] .. "+"
        else
            rankStr = getlocal("acJhsz_rankNeedPoint",{needScore})
        end
    end
    local ranklLb = G_addWrapLb(self.myRankBg, ccp(G_getPx(powerLb), bgHeight/4), getlocal("blueCave_rankDesc2",{rankStr}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    local btnItem
    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            local function rCallBack()
                if G_isNull(btnItem) == false then
                    if acJhszVoApi:checkRankRwdFlag() == true then
                        btnItem:setEnabled(false)
                    end
                end
            end
            acJhszVoApi:requestRankRwd(rCallBack,myRank)
        elseif tag == 12 then
            acJhszVoApi:showRankRewardSD(self.layerNum+1,self)
        end
    end

    btnItem = G_addBtn(self.myRankBg, self.layerNum, ccp(bgWidth-100, bgHeight/2), getlocal("newGiftsReward"), "newUI_btn6.png","newUI_btn6.png", clickBtnHandler, {useBtn6=true, tag=11, anchorCcp=ccp(1,0.5), touchNum=6})

    if acJhszVoApi:checkIsDisplayStatus() == true and myRank > 0 and acJhszVoApi:checkRankRwdFlag() == false then
        btnItem:setEnabled(true)
    else
        btnItem:setEnabled(false)
    end

    G_addBtn(self.myRankBg, self.layerNum, ccp(bgWidth-20, bgHeight/2), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickBtnHandler, {useBtn6=true, tag=12, anchorCcp=ccp(1,0.5), touchNum=6})
end

function acJhszDialogTab3:getMyRank()
    if self.rankList then
        for k, v in pairs(self.rankList) do
            if G_checkIsSameString(v[2],playerVoApi:getUid()) == true then
                return k, v[7]
            end
        end
    end
    return 0, 0
end

function acJhszDialogTab3:refreshShow()

    if G_isNull(self.bgLayer) == true then
        do return end
    end

    self.rankList = acJhszVoApi:getRankList()
    self.cellNum = #self.rankList

    self:initMyRank()

    if self.tv then
        self.tv:reloadData()

        if G_isNull(self.noNumLb) == false then
            self.noNumLb:setVisible(self.cellNum <= 0)
        end
    end
end

function acJhszDialogTab3:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acFsjnl/acFsjnl_banner_rank.png")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end
