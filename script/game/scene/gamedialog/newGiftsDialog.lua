newGiftsDialog=commonDialog:new()

function newGiftsDialog:new()
    local nc=commonDialog:new()
    setmetatable(nc,self)
    self.__index=self
	self.loginDay=1

	G_ap("public/acNewUI")
	return nc
end

--设置对话框里的tableView
function newGiftsDialog:initTableView()
	if self.panelLineBg then
		self.panelLineBg:setVisible(false)
	end
	
	G_addSp_noPlist(self.bgLayer, "public/ac_newGiftsBkg.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5,1)})

	self.loginDay=newGiftsVoApi:getLoginDay()
	
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-300),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,5))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(140)
    
    if littleHelperGuide and littleHelperGuide.isGuiding==true then
        littleHelperGuide:toNextStep()
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function newGiftsDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return newGiftsVoApi:getNewGiftsNum()
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(G_SW,150)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
		
		local cellH=140
        G_addScale9Sp(cell, ccp(10,10), "ac_newCellBkg2.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-20, 140), {anchorCcp=ccp(0,0)} )
        G_addSp(cell, ccp(10,130), "ac_newCellBkg.png", {anchorCcp=ccp(0,0.5)})
        G_addLb(cell, ccp(15,130), getlocal("signDayNum",{idx+1}), 22, {anchorCcp=ccp(0,0.5)})
		
		local newGiftsVo = newGiftsVoApi:getNewGiftsVo(idx+1)
		local award=newGiftsVo.award
		
		for k,v in pairs(award) do
			local icon = G_getItemIcon(v,80,true,self.layerNum,nil,nil,nil,nil,nil,true)
			icon:ignoreAnchorPointForPosition(false)
	        icon:setAnchorPoint(ccp(0,0))
	      	icon:setPosition(ccp(20+(k-1)*85,22))
			icon:setIsSallow(false)
			icon:setTouchPriority(-(self.layerNum-1)*20-2)
			cell:addChild(icon,1)
			icon:setTag(k)
		end
		
		local loginDay=newGiftsVoApi:getLoginDay()
		if newGiftsVo.num<=0 and loginDay>=(idx+1) then
			local function rewardHandler(tag,object)
	            PlayEffect(audioCfg.mouseClick)
	            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					local function newuserawardCallback(fn,data)
						if base:checkServerData(data)==true then
							local callsVo = activityVoApi:getActivityVo("calls")
						    if callsVo ~= nil and activityVoApi:isStart(callsVo) == true then
						        activityVoApi:updateShowState(callsVo)
						        callsVo.stateChanged = true -- 强制更新数据
						    end
						    
                            if self==nil or self.tv==nil then
                                do return end
                            end
							local recordPoint = self.tv:getRecordPoint()
							self.tv:reloadData()
							self.tv:recoverToRecordPoint(recordPoint)
							local awardTb=newGiftsVoApi:getAwardStr(idx+1)
							G_showRewardTip(awardTb)
						end
	                end
					socketHelper:newuseraward(idx+1,newuserawardCallback)
	            end
			end
		    local menuItemAward=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",rewardHandler,idx+1,getlocal("newGiftsReward"),G_t8)
		    local menuAward=CCMenu:createWithItem(menuItemAward)
	        menuAward:setAnchorPoint(ccp(0.5,0.5))
	        menuAward:setPosition(ccp(G_SW-100,cellH*0.5))
		    menuAward:setTouchPriority(-(self.layerNum-1)*20-2)
		    cell:addChild(menuAward,1)
		
		    -- local lightSp = CCSprite:createWithSpriteFrameName("7daysLight.png")
	     --    lightSp:setPosition(getCenterPoint(sprieBg))
	     --    cell:addChild(lightSp)
		end
		
		if newGiftsVo.num<=0 and loginDay==idx then
			local nextLabel=GetTTFLabelWrap(getlocal("newGiftsNextReward"),G_t5,CCSizeMake(125,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	        nextLabel:setPosition(ccp(G_SW-100,cellH*0.5))
	        cell:addChild(nextLabel,1)
		end
		
		if newGiftsVo.num>0 then
			local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
			rightIcon:setAnchorPoint(ccp(0.5,0.5))
			rightIcon:setPosition(ccp(G_SW-100,cellH*0.5))
			cell:addChild(rightIcon,1)
			--rightIcon:setScaleX(1.2)
			--rightIcon:setScaleY(1.2)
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

function newGiftsDialog:tick()
	if self.loginDay~=newGiftsVoApi:getLoginDay() then
		self.loginDay=newGiftsVoApi:getLoginDay()
		local recordPoint = self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

--用户处理特殊需求,没有可以不写此方法
function newGiftsDialog:doUserHandler()

end

function newGiftsDialog:dispose()

	-- 关闭窗口的时候移除图标
	if mainUI then
		mainUI:NewGiftsMoveToMoreBtn()
	end

	self.loginDay=nil
    G_rp("public/acNewUI")
    G_rj("public/ac_newGiftsBkg.jpg")
end




