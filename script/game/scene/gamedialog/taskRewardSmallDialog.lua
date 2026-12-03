-- 日常任务 活跃宝箱详情小面板
taskRewardSmallDialog=newSmallDialog:new()

function taskRewardSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.reward={}
	nc.cellHeight=100

    return nc
end

function taskRewardSmallDialog:initOtherParams(params)
    if params then
        if params.dailyTaskIndex then
        	self.index=params.dailyTaskIndex
        end
    end
end

-- 初始化内容，继承之后重写这个方法就行
function taskRewardSmallDialog:initContent()

	if self.contentBg then

		local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
	    contentBg:setContentSize(CCSize(self.conW - 4,self.conH - 50 - 100))
	    contentBg:setAnchorPoint(ccp(0.5, 1))
	    contentBg:setPosition(self.dialogWidth / 2, self.conH - 50)
	    self.contentBg:addChild(contentBg)

		local bgWidth = contentBg:getContentSize().width
	    local bgHeight = contentBg:getContentSize().height

		local rCfg = taskVoApi:getTaskFromCfg(2000+self.index,true,true)
		local pointNum
		if rCfg and rCfg.require and rCfg.require[1] then
			pointNum=rCfg.require[1]
		end

		local rewardTb={}
		if rCfg and rCfg.award then
			local award = G_clone(rCfg.award)
			if taskVoApi:checkIsShowDailyTaskNew()==true and rCfg.raising and rCfg.raising>0 then
				if award["a"]==nil then
					award["a"] = {}
				end
				table.insert(award["a"],{point=rCfg.raising,index=11})
			end
			rewardTb=FormatItem(award,false,true)
		end

		-- 一行描述
		local descLb = nil
		if acGpsjVoApi:isOpen() then
			if rCfg and rCfg.award and rCfg.award.score and rCfg.award.score[1] and rCfg.award.score[1].s1 then
				descLb = G_addWrapLb(contentBg, ccp(10, bgHeight +30), getlocal("ac_gpsj_lb11", {rCfg.award.score[1].s1}), G_getLS(20,16), 500,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center"})
			end
		end

		local vo=activityVoApi:getActivityVo("xrqd")
		if vo and vo.acCfg and self.index>2 then
			local rd=vo.acCfg.taskList2[self.index-2].r
			addRd = FormatItem(rd)[1]
			table.insert(rewardTb, addRd)
		end

		-- local vo=activityVoApi:getActivityVo("pjlx")
		-- if vo and vo.acCfg and self.index > 2 then
		-- 	local rd = vo.acCfg.taskList2[self.index-2].r
		-- 	addRd = FormatItem(rd)[1]
		-- 	table.insert(rewardTb, addRd)
		-- end

		local vo=activityVoApi:getActivityVo("pjlx")
		if vo and vo.acCfg and self.index > 2 and vo.st <= base.serverTime then
			local rd = vo.acCfg.taskList2[self.index-2].r
			addRd = FormatItem(rd)[1]
			table.insert(rewardTb, addRd)
		end

		local vo=activityVoApi:getActivityVo("jhzz")
		if vo and vo.acCfg and self.index > 2 and vo.st <= base.serverTime and base.serverTime <= (vo.et - 86400) then
			local rd = vo.acCfg.taskList[self.index-2].r
			addRd = FormatItem(rd)[1]
			table.insert(rewardTb, addRd)
		end

		if G_checkSwitchOpen("pirateMerchant") == false then
			for k, v in pairs(rewardTb) do
				if v.key == "p6656" then
					table.remove(rewardTb,k)
					do break end
				end
			end
		end

		local showRewardNum = SizeOfTable(rewardTb)
		local function tvCallBack(handler,fn,idx,cel)
		    if fn=="numberOfCellsInTableView" then
		        return showRewardNum
		    elseif fn=="tableCellSizeForIndex" then
		        local tmpSize=CCSizeMake(bgWidth,self.cellHeight)
		        return tmpSize
		    elseif fn=="tableCellAtIndex" then
		        local cell=CCTableViewCell:new()
		        cell:autorelease()

		        local cellHeight=self.cellHeight
		        local item=rewardTb[idx+1]
		        if item then
		            local sp,scale=G_getItemIcon(item,80)
		            sp:setPosition(ccp(60,cellHeight/2))
		            cell:addChild(sp,1)
		            local nameLb=GetTTFLabel(item.name,G_getLS(22,18))
		            nameLb:setAnchorPoint(ccp(0,1))
		            nameLb:setPosition(ccp(120,cellHeight-10))
		            cell:addChild(nameLb,1)
		            local num=item.num
		            if item.type=="h" and item.eType=="h" then
		            	num=1
		            elseif item.type=="u" and taskVoApi:checkIsShowDailyTaskNew()==true then
		            	num = taskVoApi:getDailyTask3UserInfoRewardNum(item)
		            end
		            num = FormatNumber(num)
		            local numLb=GetTTFLabel(getlocal("propInfoNum",{num}),G_getLS(22,18))
		            numLb:setAnchorPoint(ccp(0,0))
		            numLb:setPosition(ccp(120,10))
		            cell:addChild(numLb,1)
		        end

		        return cell
		    elseif fn=="ccTouchBegan" then
		        isMoved=false
		        return true
		    elseif fn=="ccTouchMoved" then
		        isMoved=true
		    elseif fn=="ccTouchEnded"  then

		    end
		end
		local hd= LuaEventHandler:createHandler(tvCallBack)
		local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,bgHeight-10),nil)
		tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
		tv:setPosition(ccp(0,5))
		contentBg:addChild(tv,2)
		tv:setMaxDisToBottomOrTop(50)

	    local function rewardHandler(tag,object)
	        if G_checkClickEnable()==false then
	            do return end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
	        PlayEffect(audioCfg.mouseClick)
	        local function rewardCallBack(flag)
	        	if flag == true then
	        		self:closeNew()
	        	else
		        	self:close()
		        end
	        end
	        taskVoApi:getDailyTaskBoxReward(self.index,rewardCallBack,self.layerNum)
	    end
		local acPoint=taskVoApi:getAcPoint()
		local isReward=taskVoApi:acPointIsReward(self.index)
		local itemStr=getlocal("ok")
		if pointNum then
			if acPoint>=pointNum and isReward==false then
				itemStr=getlocal("daily_scene_get")
			end
		end
	    local rewardItem=GetButtonItem6("newUI_btn5.png",rewardHandler,itemStr,G_getLS(22,18))
	    local rewardMenu=CCMenu:createWithItem(rewardItem)
	    rewardMenu:setPosition(ccp(bgWidth/2,-55))
	    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	    contentBg:addChild(rewardMenu)
	    rewardItem:setTag(11)
	end

end
