acZlbsDialogTab2={}

function acZlbsDialogTab2:new()
	local nc={

	}
	setmetatable(nc,self)
	self.__index=self

	nc.myRank = -1
	nc.rankList = {}

	G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
	return nc
end

function acZlbsDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	local vo = acZlbsVoApi:getAcVo()
    local cfg = acZlbsVoApi:getCfg()

	local timeLabel=GetTTFLabel(getlocal("activity_timeLabel") .. " :"..activityVoApi:getActivityTimeStr(vo.et-86400,vo.et),G_getLS(20,16))
    timeLabel:setColor(ccc3(101,227,254))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_SH - 176))
    self.bgLayer:addChild(timeLabel,5)

	local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
			self.rankList = sData.data.ranklist
			for k, v in pairs(self.rankList) do
				if tonumber(v[2]) == tonumber(playerVoApi:getUid()) then
					self.myRank = k
				end
			end
			self:initContent()
        end
    end
    socketHelper:zlbs_rank(realSwitchSubTab)

	return self.bgLayer
end

function acZlbsDialogTab2:initContent()
	local vo = acZlbsVoApi:getAcVo()
    local cfg = acZlbsVoApi:getCfg()

	local paramTb = {{},{},{cfg.scoreList[1].scoreGet,cfg.scoreList[2].scoreGet},{cfg.scoreLimit},{}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-175), 4, "acZlbs_tab1_info", {touchNum=6, anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})
    
	local descBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-215), "acZlbs_rankStrBg.png", CCRect(2,3,1,1), CCSizeMake(G_SW, 29), {anchorCcp=ccp(0.5, 0.5), chilNum=1})
	local lb_rank=GetTTFLabel(getlocal("rank"),19)
    lb_rank:setAnchorPoint(ccp(0.5, 0.5))
    lb_rank:setPosition(ccp(75, G_getH(descBg)/2))
    descBg:addChild(lb_rank, 2)

    local lb_name=GetTTFLabel(getlocal("playerName"),19)
    lb_name:setAnchorPoint(ccp(0.5, 0.5))
    lb_name:setPosition(ccp(320, G_getH(descBg)/2))
    descBg:addChild(lb_name, 2)

    local lb_costGem=GetTTFLabel(getlocal("serverwar_point"),19)
    lb_costGem:setAnchorPoint(ccp(0.5, 0.5))
    lb_costGem:setPosition(ccp(560, G_getH(descBg)/2))
    descBg:addChild(lb_costGem, 2)

    self.cellWidth = G_SW
    self.cellHeight = 115
    self.tvNum = #self.rankList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-235-115),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,115)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

	if self.tvNum <= 0 then
		G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH/2), getlocal("ac_qcbs_zwsj"), G_t4, 350, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
	end

	local myRankBg = G_addSp(self.bgLayer, ccp(self.cellWidth/2, 5), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
	G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2+10), getlocal("ac_yjxd_rank_myscore",{vo.rankScore or 0}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
	local rankStr = self.myRank == -1 and getlocal("dimensionalWar_out_of_rank") or self.myRank
    if self.myRank == -1 and vo.rankScore >= cfg.scoreLimit then
        rankStr = cfg.playerNum .. "+"
    end
	G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2-10), getlocal("ac_yjxd_rank_myrank",{rankStr}), G_getLS(20,16), 350, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

	local function clickHandler()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		local params = {
            layerNum = self.layerNum + 1,
        }
        acZlbsVoApi:showRewardDialog(params)
	end
	G_addBtn(myRankBg, self.layerNum, ccp(G_getW(myRankBg)-35,G_getH(myRankBg)/2), getlocal("ac_sjbzl_tab1"), "newUI_btn4.png", "newUI_btn4.png", clickHandler, {touchNum=6,anchorCcp=ccp(1,0.5),childNum=1})

	-- 防止点穿
    local touchBlockTop1=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-235), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=5})
	touchBlockTop1:setVisible(false)
	-- 防止点穿
    local touchBlockTop2=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 115), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=5})
	touchBlockTop2:setVisible(false)
end

function acZlbsDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.rankList[cellIdx]
        local cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "ac_bbw_rank_bkg4.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        if cellIdx < 4 then
            G_addSp(cellBg,ccp(0,bgHeight/2),"seaDrillWar_rank"..cellIdx..".png",{anchorCcp=ccp(0,0.5), childNum=1})
        else
            G_addWrapLb(cellBg, ccp(60-17, bgHeight/2+5), cellIdx, 20, 70, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        end

        local params = {}
		params.headWidth = 80
		params.posX = 140
		params.posY = G_getH(cellBg)/2
		params.parent = cellBg
		params.pic = cellData[4]
		params.border = cellData[5]==nil and "" or cellData[5]
		params.add = cellData[6]==nil and "" or cellData[6]
		G_addPhotoCommon(params,true)

		G_addWrapLb(cellBg, ccp(200, G_getH(cellBg)/2), cellData[3], G_getLS(20,16), 175, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
		
		G_addWrapLb(cellBg, ccp(520, G_getH(cellBg)/2), cellData[7], G_getLS(20,16), 160, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function acZlbsDialogTab2:tick()
	
end

function acZlbsDialogTab2:refresh()
	
end

function acZlbsDialogTab2:dispose()
	G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self = nil
end
