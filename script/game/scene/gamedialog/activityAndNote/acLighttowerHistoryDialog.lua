acLighttowerHistoryDialog=newSmallDialog:new()

function acLighttowerHistoryDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.lotsAward=nil
	return nc
end

function acLighttowerHistoryDialog:initContent()
	local vo = acLighttowerVoApi:getAcVo()
	self.lotsAward = vo.specialReward


	self:initTableView()
	--确定
	local awardBtn
	local vo = acLighttowerVoApi:getAcVo()
	local allServerRewardTb=vo.allReward
    local allLen=SizeOfTable(allServerRewardTb)
    
	local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
        -- self:close()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lighttower then
                acLighttowerVoApi:updata(sData.data.lighttower)
                local award = FormatItem(sData.data.reward,true)
                G_showRewardTip(award,true)
                for k,v in pairs(award) do
                    G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                end

				awardBtn:setEnabled(false)
            end
        end
        socketHelper:getLighttowerFinalgift(realSwitchSubTab)
    end
	awardBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 89), getlocal("daily_scene_get"), "newUI_btn6.png", "newUI_btn6.png", sureHandler, {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.9, fsize=20/0.9, touchNum=5})
    if vo.allServerNum>=vo.totalAtt and vo.taInfoTb[allLen+1]==0 and vo.perNum>=vo.specialReward[1][1] then
        awardBtn:setEnabled(true)
    else
        awardBtn:setEnabled(false)
    end
	
	G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 45),getlocal("lightTower_lbDesc"),G_getLS(20,16), self.dialogWidth-20,{anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 1, fColor=ccc3(227, 139, 105)})
end

function acLighttowerHistoryDialog:initTableView( ... )

	local function callBack(...)
	   return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,self.dialogHeight-180),nil)
	self.bgLayer:addChild(self.tv)
	self.tv:setPosition(ccp(0, 130))
	self.tv:setAnchorPoint(ccp(0,0))
	self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setMaxDisToBottomOrTop(120)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, 120), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=4})
    local touchBlockBot=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight-70), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=4})

end

function acLighttowerHistoryDialog:eventHandler(handler,fn,idx,cel)
	local cellHeight = 160
	local cellNum = #self.lotsAward
	if fn=="numberOfCellsInTableView" then
		return cellNum
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(self.dialogWidth, cellHeight)-- -100
	elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
	    local vo=acLighttowerVoApi:getAcVo()

		-- local rIdx = cellNum - (idx)
		local rIdx = idx + 1
	    local curTb = self.lotsAward[rIdx]

		local nexTb = self.lotsAward[rIdx+1]
	    local maxNum=0
	    if nexTb and nexTb[1] then
	    	maxNum=nexTb[1]-1
	    else
	    	maxNum=vo.totalAtt or 99999
	    end
		-- 底
		local bkgStr = "newUI_bkg9.png"
		local titleBgStr = "newUI_titleBkg3.png"

		local allServerRewardTb=vo.allReward
		local allLen=SizeOfTable(allServerRewardTb)
		local isCur = false
		if (vo.perNum>=curTb[1] and vo.perNum<=maxNum) or (vo.perNum >= maxNum and rIdx == #self.lotsAward) then
			isCur = true
			bkgStr = "acLighttower_curBg.png"
			titleBgStr = "acLighttower_cur.png"
		end
		local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellHeight), bkgStr, CCRect(14, 14, 2, 2), CCSizeMake(self.dialogWidth-15, cellHeight-5), {anchorCcp=ccp(0.5, 1), childNum=0})
		if isCur == true then
			G_addSp(cellBg, ccp(G_getW(cellBg)+3, G_getH(cellBg)+2), "acLighttower_now.png", {noTouch=true, anchorCcp=ccp(1, 1), childNum=1})
		end
		-- 标题
	    local str="ac_lighttower_tab2_tkSubTitle"
	    local headCellStr1 = getlocal(str,{curTb[1],maxNum})

		local titleLb = G_addWrapLb(cellBg, ccp(G_getW(cellBg)/2,G_getH(cellBg)-14),headCellStr1,G_getLS(20,16), 350,{anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 1})
		
		-- G_addSp(titleLb, getCenterPoint(titleLb), titleBgStr, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=-1})
		G_addScale9Sp(titleLb, getCenterPoint(titleLb), titleBgStr, CCRect(140, 14, 2, 2), CCSizeMake(G_getW(titleLb)+30, 28), {anchorCcp=ccp(0.5, 0.5), childNum=-1})
		-- 奖励
		local showAward=FormatItem(curTb[2],nil,true)
		local iconSize, space = 100, 20
		local rNum = math.min(#showAward, 4)
		local iconBeginX = (G_getW(cellBg)-iconSize*rNum-(rNum-1)*space)/2 + iconSize/2
		for k,v in pairs(showAward) do
			local aHeight = math.floor((k-1)/4)
			local awidth = k%4
			if awidth==0 then
				awidth=4
			end
			local bgSp,scale =G_getItemIcon(v,80,true,self.layerNum,nil)
			bgSp:setTouchPriority(-(self.layerNum-1)*20-2)
			bgSp:setAnchorPoint(ccp(0.5, 0.5))
			bgSp:setPosition(iconBeginX+(iconSize + space)*(awidth-1), cellHeight-95-120*aHeight)
			cellBg:addChild(bgSp)

			local numLabel=GetTTFLabel("x"..v.num,21)
			numLabel:setAnchorPoint(ccp(1,0))
			numLabel:setPosition(bgSp:getContentSize().width-5, 5)
			numLabel:setScale(1/scale)
			bgSp:addChild(numLabel,1)
		end

		cell:autorelease()
		return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function acLighttowerHistoryDialog:disposeOther()
end