-- 活动星外来客 第4页
acXwlkDialogTab4={}

function acXwlkDialogTab4:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.myRank = -1
	nc.rankList = {}

	G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
	return nc
end

function acXwlkDialogTab4:init(layerNum,parent,data)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	if data then
		self.myRank = data.selfrank
		self.rankList = data.list
	end

	self:initContent()

	return self.bgLayer
end

function acXwlkDialogTab4:initContent()
	
	local vo = acXwlkVoApi:getAcVo()
	local rankTopDesc = getlocal("acXwlk_rankTopDesc")
	local infoStr = "acXwlk_tab4_info"
	if vo.version == 2 then		--不确定后续版本是否需要修改 先这样
		rankTopDesc = getlocal("acXwlk_rankTopDesc_v2")
		infoStr = "acXwlk_tab4_v2_info"
	end

    local bgSp = G_addSp_noPlist(self.bgLayer, "public/acXwlk/acXwlk_banner_rank.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

	local paramTb = {nil,{acXwlkVoApi:getCfg("scoreLimit")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-170), 4, infoStr, {touchNum=6, anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

	
	G_addWrapLb(self.bgLayer, ccp(40, G_SH-250), rankTopDesc, G_getLS(22,18), G_SW-200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", isBold=true, fColor=ccc3(101,227,254)})

	if acXwlkVoApi:checkIsDisplayStatus() == false then
		local function clickBox()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			G_closeAllCommonDialog()
			if mainUiQuickBtn then
				mainUiQuickBtn:showDailyHappy("tjlb",self.layerNum + 1)
			end
		end
		local boxSp = G_addSp(self.bgLayer,ccp(G_SW-65,G_SH-255),"acXwlk_rankBox.png",{anchorCcp=ccp(0.5,0.5), callFun=clickBox,layerNum=self.layerNum,touchNum=7})
		G_addWrapLb(boxSp, ccp(G_getW(boxSp)/2, 0), getlocal("activity_tjlb_title"), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
	end
    
    self.cellWidth = G_SW
    self.cellHeight = 115
    self.tvNum = #self.rankList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getPy(bgSp)-G_getH(bgSp)-5-115),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,115)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

	if self.tvNum <= 0 then
		G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH/2), getlocal("ac_qcbs_zwsj"), G_t4, 350, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
	end

	local myRankBg = G_addSp(self.bgLayer, ccp(self.cellWidth/2, 5), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
	G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2+10), getlocal("acXwlk_rankScore",{acXwlkVoApi:getVoData("myRankScore") or 0}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
	local rankStr = self.myRank == -1 and getlocal("dimensionalWar_out_of_rank") or self.myRank
	G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2-10), getlocal("shanBattle_myRank",{rankStr}), G_getLS(20,16), 350, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

	local function clickHandler()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		acXwlkVoApi:showRankRewardSD(self.layerNum+1,self)
	end
	G_addBtn(myRankBg, self.layerNum, ccp(G_getW(myRankBg)-35,G_getH(myRankBg)/2), getlocal("ac_sjbzl_tab1"), "newUI_btn4.png", "newUI_btn4.png", clickHandler, {touchNum=6,anchorCcp=ccp(1,0.5),childNum=1})

	-- 防止点穿
    local touchBlockTop1=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_getPy(bgSp)-G_getH(bgSp)-5), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=5})
	touchBlockTop1:setVisible(false)
	-- 防止点穿
    local touchBlockTop2=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 115), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=5})
	touchBlockTop2:setVisible(false)
end

function acXwlkDialogTab4:eventHandler(handler,fn,idx,cel)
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
		params.pic = cellData[3]
		params.border = cellData[4]==nil and "" or cellData[4]
		params.add = cellData[5]==nil and "" or cellData[5]
		G_addPhotoCommon(params,true)

		G_addWrapLb(cellBg, ccp(200, G_getH(cellBg)/2), cellData[2], G_getLS(20,16), 175, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
		
		G_addWrapLb(cellBg, ccp(520, G_getH(cellBg)/2), getlocal("acXwlk_rankScore",{FormatNumber(cellData[6])}), G_getLS(20,16), 160, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function acXwlkDialogTab4:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

	G_rj("public/acXwlk/acXwlk_banner_rank.jpg")
	G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end
