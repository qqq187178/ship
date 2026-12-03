localWarHistoryDialog=commonDialog:new()

function localWarHistoryDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--设置对话框里的tableView
function localWarHistoryDialog:initTableView()
	if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    G_addSp_noPlist(self.bgLayer, "public/localWarNew/localWarNew_logBkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
	
	self.tvLen = 0
	self.tvList = localWarVoApi:getCityLogList()
	self.tvH = 420
	if self.tvList then
		self.tvLen = math.ceil(SizeOfTable(self.tvList)/3)
	end
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-80),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local list=localWarVoApi:getCityLogList()
    if list and SizeOfTable(list)==0 then
    	local noReportLb=GetTTFLabelWrap(getlocal("local_war_history_no_report"),G_t5,CCSizeMake(self.bgLayer:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    noReportLb:setAnchorPoint(ccp(0.5,0.5))
		-- noReportLb:setColor(G_ColorYellowPro)
		noReportLb:setPosition(getCenterPoint(self.bgLayer))
		self.bgLayer:addChild(noReportLb,1)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function localWarHistoryDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
    	return self.tvLen
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(G_SW, self.tvH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local posTb = {ccp(112, self.tvH), ccp(320, self.tvH-30), ccp(530, self.tvH-60)}
		if idx%2 == 1 then
			posTb = {ccp(112, self.tvH-60), ccp(320, self.tvH-30), ccp(530, self.tvH)}
		end
		for i=1,3 do
			local cityInfo = self.tvList[idx*3+i]
			if cityInfo then
				local rankNum = cityInfo.index or 0
				local time = cityInfo.date or 0
				local hisTime=G_getDataTimeStr(time,true,true)
				local allianceName=cityInfo.aname or ""
				local playerName=cityInfo.commander or ""
				local playerPic=cityInfo.pic or 1
				local photoBoxAdd = {cityInfo.bpic,cityInfo.apic}
				local cellbkg = G_addSp(cell, posTb[i], "localWarNew_logCellBkg.png", {anchorCcp=ccp(0.5, 1), opacity=0, childNum=idx%2==0 and i or 3-i})
				G_addSp(cellbkg, ccp(0,0), "localWarNew_logCellBkg.png", {anchorCcp=ccp(0,0)})
				local cellW = G_getW(cellbkg)
				local cellH = G_getH(cellbkg)
				if self.tvList[idx*3+i+1]==nil then
				else
					if i<3 and idx%2~=1 then
						G_addSp(cellbkg, ccp(cellW, 10), "localWarNew_localArrow.png", {anchorCcp=ccp(0.5, 0), childNum=0})
					elseif i>1 and idx%2==1 then
						local arrowSp = G_addSp(cellbkg, ccp(-20, 50), "localWarNew_localArrow.png", {anchorCcp=ccp(0.5, 0), childNum=0})
						arrowSp:setRotation(180)
					else
						local arrowSp = G_addSp(cellbkg, ccp(cellW*0.5-10, -70), "localWarNew_localArrow.png", {anchorCcp=ccp(0.5,0.5), childNum=0})
						arrowSp:setRotation(90)
					end
				end
				local photoSp = playerVoApi:getPlayerPhotoSpGroup(playerPic,photoBoxAdd,"Icon_BG.png",nil,nil,nil)
				photoSp:setAnchorPoint(ccp(0.5,0.5))
				photoSp:setPosition(ccp(cellW*0.5-10, cellH-110))
				cellbkg:addChild(photoSp,2)
				photoSp:setScale(100/photoSp:getContentSize().width)
				
				G_addWrapLb(cellbkg, ccp(35, cellH-23), getlocal("local_war_history_king",{rankNum}), G_getLS(20,18), 120, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=ccc3(255,253,193)})
				G_addWrapLb(cellbkg, ccp(20, 63), playerName, G_getLS(20,18), 150, {anchorCcp=ccp(0, 0.5),lbType="center"})
				G_addWrapLb(cellbkg, ccp(20, 33), allianceName, G_getLS(20,18), 150, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=ccc3(183,247,255)})
				G_addWrapLb(cellbkg, ccp(0, -15), hisTime, G_getLS(20,18), 200, {anchorCcp=ccp(0, 0.5),lbType="center"})
			end
		end

		return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

function localWarHistoryDialog:dispose()
	self.cellHeight=nil
end





