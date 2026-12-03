-- 放大器共振 第3页 排行
acFdqgzDialogTab3={}

function acFdqgzDialogTab3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
	return nc
end

function acFdqgzDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
    self.rankList = acFdqgzVoApi:getRankList()

	self:initContent()

	return self.bgLayer
end

function acFdqgzDialogTab3:initContent()
    local acCfg = acFdqgzVoApi:getCfg()
    local st, et = acFdqgzVoApi:getDisplayDate()
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(et-3600*24, et)
    G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH - 155), str, G_getLS(22,18), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center"})

    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-150), "acFdqgz_banner2.png", {anchorCcp=ccp(0.5,1), childNum=0})

    local paramTb = {nil,{acCfg.bigreward-1},{acCfg.spool[2], acCfg.bpool[2]},{acCfg.ranklim}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-190), 4, "acFdqgz_tab1_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    self:initTv(self.bgLayer)
end

function acFdqgzDialogTab3:initTv(layer)

    self.cellNum = #self.rankList
    self.cellWidth = G_SW
    self.cellHeight = 120

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-230-100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,120)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.cellNum <= 0 then
        self.noNumLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, 120+(G_SH-350)/2), getlocal("activity_getRich_norank"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    self:initMyRank()
end

function acFdqgzDialogTab3:eventHandler(handler,fn,idx,cel)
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
            local valueLb = G_addWrapLb(cellBg, ccp(500, bgHeight/2), getlocal("acFdqgz_rankScore",{cellData[7]}), G_getLS(20, 16), 185, {anchorCcp=ccp(0.5, 0.5), lbType="center",lbTypeV="center"})

        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function acFdqgzDialogTab3:initMyRank()

    if G_isNull(self.myRankBg) == false then
        self.myRankBg:removeFromParentAndCleanup(true)
        self.myRankBg = nil
    end

    local vo = acFdqgzVoApi:getAcVo()
    local cfg = acFdqgzVoApi:getCfg()
    self.myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})
    local myRank = acFdqgzVoApi:getMyRank()
    local myScore = vo.a3 or 0
    local bgWidth,bgHeight = G_getW(self.myRankBg), G_getH(self.myRankBg)
    local powerLb = G_addWrapLb(self.myRankBg, ccp(15, bgHeight*3/4), getlocal("acFdqgz_myRankScore",{myScore}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    local rankStr = getlocal("blueCave_rankDesc2",{myRank > 0 and myRank or (myScore<cfg.ranklim and getlocal("ac_qcbs_wsb") or cfg.ranknum.."+")})
    local ranklLb = G_addWrapLb(self.myRankBg, ccp(G_getPx(powerLb), bgHeight/4), rankStr, G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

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
                    if acFdqgzVoApi:checkRankRwdFlag() == true then
                        btnItem:setEnabled(false)
                    end
                end
            end
            acFdqgzVoApi:requestRankRwd(rCallBack,myRank)
        elseif tag == 12 then
            acFdqgzVoApi:showRankRewardSD(self.layerNum+1,self)
        end
    end

    btnItem = G_addBtn(self.myRankBg, self.layerNum, ccp(bgWidth-100, bgHeight/2), getlocal("newGiftsReward"), "newUI_btn6.png","newUI_btn6.png", clickBtnHandler, {useBtn6=true, tag=11, anchorCcp=ccp(1,0.5), touchNum=6})

    if acFdqgzVoApi:canRewardTab3()==true then
        btnItem:setEnabled(true)
    else
        btnItem:setEnabled(false)
    end

    G_addBtn(self.myRankBg, self.layerNum, ccp(bgWidth-20, bgHeight/2), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickBtnHandler, {useBtn6=true, tag=12, anchorCcp=ccp(1,0.5), touchNum=6})
end

function acFdqgzDialogTab3:refreshShow()

    if G_isNull(self.bgLayer) == true then
        do return end
    end

    self.rankList = acFdqgzVoApi:getRankList()
    self.cellNum = #self.rankList

    self:initMyRank()

    if self.tv then
        self.tv:reloadData()

        if G_isNull(self.noNumLb) == false then
            self.noNumLb:setVisible(self.cellNum <= 0)
        end
    end
end

function acFdqgzDialogTab3:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end
