-- 花花僵尸 排行榜
acHhjsRankDialog=commonDialog:new()

function acHhjsRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerTb = {}
    nc.rankDataTb = {}
    nc.tvNumTb = {0,0,0}
    nc.cellWidth = G_SW
    nc.cellHeight = 113

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("boatImage/newUI2/newUI_build")
    return nc
end

function acHhjsRankDialog:resetTab()

	self.panelLineBg:setVisible(false)

	G_addSp_noPlist(self.bgLayer, "public/acHhjs/acHhjs_rankBg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    local index=0
    for k,v in pairs(self.allTabs) do
		local  tabBtnItem=v
		if index==0 then
			tabBtnItem:setPosition(115,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
		elseif index==1 then
			tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
		elseif index==2 then
			tabBtnItem:setPosition(525,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
		end
		if index==self.selectedTabIndex then
		 	tabBtnItem:setEnabled(false)
		end
		index=index+1
    end

    local param2 = {acHhjsVoApi:getRankNeed(1)}
    local param3 = {acHhjsVoApi:getRankParams(1), acHhjsVoApi:getRankParams(2), acHhjsVoApi:getRankParams(3), acHhjsVoApi:getRankNeed(3)}
    local param4 = {acHhjsVoApi:getRankNeed(2)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-200), 5, "acHhjs_rankInfo",{paramTb={nil,param2,param4,param3,nil}})
    
    self:tabClick(0)
end

function acHhjsRankDialog:refreshLayer()
	local tabIdx = self.selectedTabIndex + 1
	if self.layerTb[self.oldSelectedTabIndex + 1] then
		self.layerTb[self.oldSelectedTabIndex + 1]:setVisible(false)
		self.layerTb[self.oldSelectedTabIndex + 1]:setPositionX(-999999)
	end
	if self.layerTb[tabIdx] then
		self.layerTb[tabIdx]:setPositionX(0)
		self.layerTb[tabIdx]:setVisible(true)
	end
end

function acHhjsRankDialog:showContent()
	local tabIdx = self.selectedTabIndex + 1
	if self.layerTb[tabIdx] == nil then
		local function initContent()
			local layer = CCLayer:create()
			layer:setPosition(0,0)
			self.bgLayer:addChild(layer)
			self.layerTb[tabIdx] = layer

			local rankDataTb = acHhjsVoApi:getNewRankList(tabIdx)
			local tvNum = #rankDataTb

			local function showTvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return tvNum
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(self.cellWidth,self.cellHeight)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()


					local cellIdx = idx + 1
					local cellData = rankDataTb[cellIdx]

					if cellData then
						-- 背景
				        local bgStr = "ac_bbw_rank_bkg"..cellIdx..".png"
				        if idx >= 3 then
				            bgStr = "ac_bbw_rank_bkg4.png"
				        end
				        local cellBkg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), bgStr, {anchorCcp=ccp(0.5, 0.5)})

				        local bgWidth = cellBkg:getContentSize().width
				        local bgHeight = cellBkg:getContentSize().height

				        -- 排名值
				        local rankSpX = 45
				        local rankSpY = G_getH(cellBkg)/2
				        if cellIdx >= 1 and cellIdx <= 3 then
				            local rankicon = "common_rank"..cellIdx.."Icon.png"
				            local rankNumIcon = G_addSp(cellBkg, ccp(rankSpX, rankSpY), rankicon, {anchorCcp=ccp(0.5, 0.5)})
				        else
				            local numBg = G_addSp(cellBkg, ccp(rankSpX, rankSpY), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5)})
				            G_addWrapLb(numBg, getCenterPoint(numBg), cellIdx, 20, 60, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
				        end

				        local params = {}
				        params.posX = 110
				        params.posY = bgHeight-8.5
				        params.headWidth = 90
				        params.parent = cellBkg
				        params.pic = cellData[4]
				        params.border = cellData[5]
				        params.add = cellData[6]
				        G_addPhotoCommon(params)

				        -- 玩家名字
				        local nameLb = G_addWrapLb(cellBkg, ccp(330, G_getH(cellBkg)/2), cellData[3], G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
				    
				        -- 次数
				        local valueLb = G_addLb(cellBkg, ccp(500, G_getH(cellBkg)/2), cellData[7], G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
				    end
                    
                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end
		    local hd= LuaEventHandler:createHandler(showTvCallBack)
		 	local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,self.bgLayer:getContentSize().height-420-100),nil)
		    layer:setTouchPriority(-(self.layerNum-1)*20-1)
		    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
		    tv:setPosition(ccp(0,100))
		    layer:addChild(tv)
		    tv:setMaxDisToBottomOrTop(50)

		    local bottomBg = G_addScale9Sp(layer, ccp(0, -80), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 182), {anchorCcp=ccp(0,0)} )
		    local startPosX = 25
		    local myScoreLb = G_addLb(bottomBg, ccp(startPosX, G_getH(bottomBg)-30), getlocal("acHhjs_myRankScore",{acHhjsVoApi:getMyNewRankScore(tabIdx)}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
		    local myRankLb = G_addLb(bottomBg, ccp(startPosX, G_getH(bottomBg)-70), getlocal("acHhjs_myRank",{acHhjsVoApi:getMyNewRankStr(tabIdx)}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
		    local lastRankLb = nil
		    if tabIdx == 1 then
		    	lastRankLb = G_addLb(bottomBg, ccp(startPosX, G_getH(bottomBg)-50), getlocal("acHhjs_lastDayRank",{acHhjsVoApi:getMyNewRankLastDayStr(tabIdx)}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
		    end
		    if lastRankLb then
		    	myScoreLb:setPositionY(G_getH(bottomBg)-20)
		    	myRankLb:setPositionY(G_getH(bottomBg)-50)
		    	lastRankLb:setPositionY(G_getH(bottomBg)-80)
		    end

		    local function btnHandler()
		    	acHhjsVoApi:showRankdRewardSD(self.layerNum+1,tabIdx)
		    end
		    G_addBtn(bottomBg, self.layerNum, ccp(G_getW(bottomBg)-90,G_getH(bottomBg)-50), getlocal("ac_ryml_tab1"), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5,0.5),childNum=1})
			
			if tvNum <=0 then
		    	G_addLb(layer, ccp(G_SW*0.5, (G_SH-420-100)/2+100), getlocal("killRace_rank_no_player"), G_t4, {anchorCcp=ccp(0.5,0.5), childNum=3})
		    end

			self:refreshLayer()
		end

	    local function initCallBack()
	    	initContent()
	    end
	    acHhjsVoApi:requestGetRankList(initCallBack,tabIdx)
	else
		self:refreshLayer()
	end
end

--设置对话框里的tableView
function acHhjsRankDialog:initTableView()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acHhjsRankDialog:eventHandler(handler,fn,idx,cel)
   	if fn=="numberOfCellsInTableView" then
	   	return self.tvNumTb[self.selectedTabIndex+1]
   	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(self.cellWidth,self.cellHeight)
   	elseif fn=="tableCellAtIndex" then

		
		
		return cell
	elseif fn=="ccTouchBegan" then
		return true
	elseif fn=="ccTouchMoved" then
	elseif fn=="ccTouchEnded"  then
	end
end

--点击tab页签 idx:索引
function acHhjsRankDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
            self:showContent()
		else
			v:setEnabled(true)
		end
    end
end


function acHhjsRankDialog:dispose()
	self.bgLayer = nil
	self=nil
	G_rp("public/acBbw/acBbwImages2021")
	G_rp("boatImage/newUI2/newUI_build")
end





