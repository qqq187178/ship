--加速道具小面板
speedUpPropSmallDialog=smallDialog:new()

function speedUpPropSmallDialog:new(spType,spType2,callBack,disposeCallBack,isTenderExt)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.thisW=600
	nc.thisH=700
	nc.tv = nil
	nc.propTb = nil
	nc.speedType = spType--加速类型(建筑加速/科技加速/生产加速/改造加速/海域战争建筑加速/海域战争行军加速/超时空补给品生产加速/8 战机革新研究加速/9 补给舰科技加速)
	nc.speedType1= spType2--若加速类型是建筑加速，这里是建筑id；若加速类型是科技加速，这里是科技id；若加速类型是生产加速，这里是舰船类型。
	nc.upgradeCallBack = callBack
	nc.firstCellBg = nil --显示被加速者状态变化，用于tick刷新状态
	nc.canSpeedTime = nil--vip免费加速的时间
	nc.costGem = nil --加速花费的钻石
	nc.btnState = nil --加速按钮当前的状态
	nc.dialogLayer = nil
	nc.disposeCallBack = disposeCallBack
	nc.isTenderExt = isTenderExt
	nc.curClkIdx=0
	nc.canClose=false
	return nc
end

function speedUpPropSmallDialog:sortTb()
	local tb=self:getCfg()
	local tb1,tb2={},{}
	for k,v in pairs(tb) do
		local hasNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v)))
		if hasNum>0 then
			table.insert(tb1, v)
		else
			table.insert(tb2, v)
		end
	end

	for k,v in pairs(tb2) do
		table.insert(tb1, v)
	end
	self.propTb=tb1
end

function speedUpPropSmallDialog:getCfg()
	local propTb
	if self.speedType==1 then--建筑加速
	    propTb={"p6316","p3401","p3402","p3403","p3404","p3405","p3416"}
	elseif self.speedType==2 then--科技加速
		propTb={"p6318","p3411","p3412","p3413","p3414","p3415","p3418"}
	elseif self.speedType==3 or self.speedType==4 then--坦克生产/改造加速
		propTb={"p6317","p3406","p3407","p3408","p3409","p3410","p3417"}
	elseif self.speedType==5 then
		propTb={"p3420","p3421","p3422","p3423","p3424"}
	elseif self.speedType==6 then
		propTb={"p3430","p3431","p3432"}
	elseif self.speedType==7 then
		propTb={"x11","x12","x13","x14","x15"}
	elseif self.speedType==8 then -- 战机革新研究加速
		propTb={"p6359","p6360","p6361","p6362","p6363","p6364","p6365"}
	elseif self.speedType==9 then
		propTb={"k4","k5","k2","k3"}
	elseif self.speedType==10 then -- 军装制作技术
		propTb={"p6917","p6918","p6919","p6920","p6921","p6922","p6923"}
	end
	return propTb
end

function speedUpPropSmallDialog:init(layerNum, closeFun)
	self.closeFun=closeFun
	self.propTb=self:getCfg()
	if self.propTb == nil then
		do  return  end
	end

	if base.fs==1 and (self.speedType == 1 or self.speedType == 2 or self.speedType == 8) then
	    self.canSpeedTime=playerVoApi:getFreeTime()
	end

	self:sortTb()

	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.thisW,self.thisH)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,2)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	local function close()
		if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			return self:close2()
		end
	end

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg,1)

	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-closeBtnItem:getContentSize().width-8,self.thisH-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("accelerateBuild"),G_t4)
	titleLb:setPosition(ccp(self.thisW/2,self.thisH - 10 - titleLb:getContentSize().height/2))
	dialogBg:addChild(titleLb,1)

	local bh=166
	local backSprie=G_addScale9Sp(dialogBg, ccp(5,self.thisH - bh - 50), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-10,bh), {anchorCcp=ccp(0,0), chilNum=1} )
    local mBkg2=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), "", G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    local icon=G_addSp(backSprie, ccp(70,G_getH(backSprie)/2), "blueBg.png", {anchorCcp=ccp(0.5,0.5), childNum=3})

	if self.speedType1 then
		if self.speedType == 1 then
			self:showBuildingContent(backSprie, nameLb, icon)
	    elseif self.speedType == 2 then
	    	self:showTechContent(backSprie, nameLb, icon)
	    elseif self.speedType == 3 or self.speedType==4 then
	    	self:showProduceContent(backSprie, nameLb, icon)
	    elseif self.speedType==5 then -- 军团海域建筑加速
	    	self:showAllianceDomainBuildContent(backSprie, nameLb, icon)
    	elseif self.speedType==6 then -- 军团海域建筑加速
	    	self:showAllianceDomainTroopContent(backSprie, nameLb, icon)
	    elseif self.speedType==7 then -- 补给舰生产加速
	    	self:showTenderProduceContent(backSprie, nameLb, icon)
		elseif self.speedType==8 then -- 战机革新研究加速
			self:showPlaneSkillContent(backSprie, nameLb, icon)
		elseif self.speedType==9 then -- 补给科技加速
			self:showTenderTechContent(backSprie, nameLb, icon)
		elseif self.speedType==10 then -- 军装制作技术加速
			icon:setPositionX(60)
			self:showUniformTechContent(backSprie, nameLb, icon)
		end
		self.firstCellBg = backSprie
    end
    
	local function tvCallBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW - 10,backSprie:getPositionY()-18 - 4),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(5,18))
    dialogBg:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(80)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

	if self.speedType==5 or self.speedType==6 or self.speedType==8 or self.speedType == 10 then
		base:addNeedRefresh(self)
	end
	self.canClose=true
	return self.dialogLayer
end

function speedUpPropSmallDialog:eventHandler(handler,fn,idx,cel)
	local addH=0
    if G_isLongLanguage()==true then
        addH=50
    end
	if fn=="numberOfCellsInTableView" then
		return SizeOfTable(self.propTb)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW - 10,170+addH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function nilFunc()
		end
        local backSprie=G_addScale9Sp(cell, ccp(0,4), "newUI_bkg.png", CCRect(25,25,1,1), CCSizeMake(self.thisW - 10,166+addH), {anchorCcp=ccp(0,0), chilNum=1} )

		local totalW = backSprie:getContentSize().width
	    local totalH = backSprie:getContentSize().height

		local pid=self.propTb[idx+1]
		local pConfig = nil
		local hadNum = 0
		if self.speedType==7 then
			hadNum = tenderVoApi:getResNumNow(pid)
			pConfig = tenderVoApi:getMaterialCfg(pid)
		elseif self.speedType==9 then
			hadNum = acBjkjjhVoApi:getAcItemNum(pid)
			pConfig = acBjkjjhVoApi:getAcPropCfg(pid)
		else
			hadNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid)))
			pConfig = propCfg[pid]
		end
		
	    local lbName=GetTTFLabelWrap(getlocal(pConfig.name),G_t5,CCSizeMake(270,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    lbName:setAnchorPoint(ccp(0,1))
	    lbName:setPosition(120,totalH - 20)
	    backSprie:addChild(lbName)
	    
	    local lbNum=GetTTFLabel(getlocal("propOwned")..hadNum,G_t6)
	    lbNum:setAnchorPoint(ccp(0,0))
	    lbNum:setPosition(20,10)
	    backSprie:addChild(lbNum,2)

		local sprite
		if self.speedType == 8 then
			local itemData = {p={}}
			itemData.p[pid]= 1
			local itemTb=FormatItem(itemData,false)
			sprite = G_getItemIcon(itemTb[1], 100)
		elseif self.speedType == 9 then
			local itemData = {kjjh={}}
			itemData.kjjh[pid]= 1
			local itemTb=FormatItem(itemData,false)
			sprite = G_getItemIcon(itemTb[1], 100)
		elseif self.speedType == 7 then
			local itemData = {ten={}}
			itemData.ten[pid]= 1
			local itemTb=FormatItem(itemData,false)
			sprite = G_getItemIcon(itemTb[1], 100)
		else
			-- sprite = CCSprite:createWithSpriteFrameName(pConfig.icon)
			-- sprite:setVisible(false)
			-- G_addItem(backSprie, self.layerNum, 60,totalH/2 + 10, 100, v, {anchorCcp=ccp(0.5,0.5)})

			local itemData = {p={}}
			itemData.p[pid]= 1
			local itemTb=FormatItem(itemData,false)
			sprite = G_getItemIcon(itemTb[1], 100)
		end
		sprite:setAnchorPoint(ccp(0.5,0.5))
		sprite:setPosition(60,totalH/2 + 10)
		backSprie:addChild(sprite,2)

	    if self.speedType==7 then
	    	local iconBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
	        iconBgSp:setPosition(sprite:getPositionX(),sprite:getPositionY())
	        backSprie:addChild(iconBgSp,1)
	    end
	    
	    local lbDescription=GetTTFLabelWrap(getlocal(pConfig.description),G_t6,CCSize(270, 100),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    lbDescription:setAnchorPoint(ccp(0,1))
	    lbDescription:setPosition(120,totalH-30-lbName:getContentSize().height)
	    backSprie:addChild(lbDescription,2)

	    local function getLeftTime()
        	local leftTime
            if self.speedType == 1 then
            	leftTime = buildingVoApi:getUpgradeLeftTime(self.speedType1)
            elseif self.speedType == 2 then
            	leftTime = technologyVoApi:leftTime(self.speedType1)
            elseif self.speedType == 3 then
            	leftTime = tankSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
            elseif self.speedType == 4 then
            	leftTime = tankUpgradeSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
            elseif self.speedType == 5 then
            	leftTime = allianceDomainVoApi:getUpgradeLeftTime(self.speedType1)
            elseif self.speedType == 6 then
            	local bidx,bvo=attackTankSoltVoApi:getSlotIndexById(self.speedType1)
            	local state,leftTime2,totalTime=attackTankSoltVoApi:getSlotStateAndTime(bvo)
            	leftTime = leftTime2
            elseif self.speedType == 7 then
            	leftTime = tenderVoApi:getProduceLeftTime(self.speedType1,self.isTenderExt)
			elseif self.speedType == 8 then
            	leftTime = planeZjgxVoApi:getStudyLeftTime(self.speedType1[1].sid)
			elseif self.speedType == 9 then
				leftTime = tenderTechVoApi:getComposeLeftTime(self.speedType1)
			elseif self.speedType == 10 then
				leftTime = armyUniformTechVoApi:getStudyLeftTime()
            end
            -- print("djsflfjlds.....", self.speedType, leftTime, a.b.c)
            return leftTime-(self.canSpeedTime or 0)
        end

	    if (hadNum>0) or (hadNum<=0 and (self.speedType==5 or self.speedType==7 or self.speedType==9)) then
	        local function touchUse()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	                if G_checkClickEnable()==false then
	                    do return end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
	                PlayEffect(audioCfg.mouseClick)
	                local function touchBuy()
		                self.curClkIdx=pid
		                if self.speedType==7 then
		                	self:tenderProduceUseSpeedProp(pid,1)
						elseif self.speedType==9 then
							self:tenderTechUseSpeedProp(pid,1)
		                else
			                self:useProp(pid,1)
			            end
			        end

			        local leftTime=getLeftTime()
			        local minTime=pConfig.timeDecrease or pConfig.useTimeDecrease
			        local lTime=leftTime
			        if base.fs==1 and (self.speedType == 1 or self.speedType == 2 or self.speedType == 8) then
					    lTime=lTime+playerVoApi:getFreeTime()
					end
	            	if minTime>lTime then
				        local tipStr=getlocal("newUI_speed_lb5", {G_getTimeStr(minTime-lTime)})
			            local smallD=smallDialog:new()
				        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
				    else
				    	touchBuy()
				    end
                end
            end
            
	        G_addBtn(backSprie, self.layerNum, ccp(totalW-90,45), getlocal("use"), "newUI_btn1.png", "newUI_btn1.png", touchUse, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=3, enabled=(hadNum>0), fColor=(hadNum<=0 and G_ColorRed)})
            

            local leftTime=getLeftTime()
            local minTime=pConfig.timeDecrease or pConfig.useTimeDecrease
            local needNum=math.floor(leftTime/minTime)
    		local useNum=math.min(hadNum, needNum)

	        local function touchUse2()
	        	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	                if G_checkClickEnable()==false then
	                    do
	                        return
	                    end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
	                PlayEffect(audioCfg.mouseClick)        
                    if leftTime and leftTime > 0 then
                    	if self.speedType == 1 then
		                	self:buildingSuperUpgrade(pid,useNum)
                        elseif self.speedType == 2 then
                        	self:techSuperUpgrade(pid,useNum)
                        elseif self.speedType == 3 or self.speedType == 4 then
                        	self:shipsSuperProduce(pid,useNum)
                        elseif self.speedType == 5 then
                        	self:useProp(pid,useNum)
                        elseif self.speedType == 7 then
                        	self:tenderProduceUseSpeedProp(pid,useNum)
						elseif self.speedType == 8 then
							self:planeSkillSuperUpgrade(pid,useNum)
						elseif self.speedType == 9 then
							self:tenderTechUseSpeedProp(pid,useNum)
						elseif self.speedType == 10 then
							self:uniformTechUseSpeedProp(pid,useNum)
                        end
                        self.curClkIdx=-1
                    end
                end
            end

            if self.curClkIdx==pid and useNum>0 then
	            local bkgBkg=G_addSp(backSprie, ccp(totalW-90-70,45+52), "newUI_paopao.png", {anchorCcp=ccp(1,0.5), childNum=2, scale=1.2})	
	            G_addBtn(bkgBkg, self.layerNum, ccp(8,G_getH(bkgBkg)-10), "x"..useNum, "newUI_btn2.png", "newUI_btn2.png", touchUse2, {anchorCcp=ccp(0,1), childNum=4, touchNum=3, scale=0.65, fsize=30})
	        end
	    else
	    	local  function touch1()
	    		if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	                if G_checkClickEnable()==false then
	                    do return end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
	                PlayEffect(audioCfg.mouseClick)
	        		local  function touchBuy()
	        			self.curClkIdx=pid
	                	self:useProp(pid,0)
	                end
	                local function buyGems()
			            if G_checkClickEnable()==false then
			                do return end
			            end
			            vipVoApi:showRechargeDialog(self.layerNum+1)
			        end

			        if playerVo.gems<tonumber(pConfig.gemCost) then
			            local num=tonumber(pConfig.gemCost)-playerVo.gems
			            local smallD=smallDialog:new()
		                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(pConfig.gemCost),playerVo.gems,num}),nil,self.layerNum+1)
			        else
			        	local tipStr2=""
			        	local leftTime=getLeftTime()
				        local minTime=pConfig.timeDecrease or pConfig.useTimeDecrease
				        local lTime=leftTime
				        if base.fs==1 and (self.speedType == 1 or self.speedType == 2 or self.speedType == 8) then
						    lTime=lTime+playerVoApi:getFreeTime()
						end
	            		if minTime>lTime then
					        tipStr2=", "..getlocal("newUI_speed_lb5", {G_getTimeStr(minTime-lTime)})
					    end
					    local tipStr=getlocal("prop_buy_tip",{pConfig.gemCost,getlocal(pConfig.name)})..tipStr2
					    local smallD=smallDialog:new()
				        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
			            
			        end
			    end   
       		 end
            
            G_addBtn(backSprie, self.layerNum, ccp(totalW-90,50), getlocal("buyAndUse"), "newUI_btn2.png", "newUI_btn2.png", touch1, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=3})

            local gemIcon=G_addSp(backSprie, ccp(totalW - 105,totalH/2 + 20), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=2})
    		local gemLb=G_addLb(backSprie, ccp(G_getPx(gemIcon)+2,G_getPy(gemIcon)), pConfig.gemCost, 25, {anchorCcp=ccp(0,0.5), childNum=2})
    		if(playerVoApi:getGems()<pConfig.gemCost)then
				gemLb:setColor(G_ColorRed)
			end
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

function speedUpPropSmallDialog:showCommonContent(leftTime,totalTime,backSprie,superHandler,barPosX)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height


    local progressPosX = 265 + (barPosX or 0)
	AddProgramTimer(backSprie,ccp(progressPosX,60),11,22,"","newUI_proBkg.png","newUI_pro.png",33)
    local progress= tolua.cast(backSprie:getChildByTag(11),"CCProgressTimer")
    progress:setPercentage((1-leftTime/totalTime)*100)
    progress:setScaleX(0.9)
	backSprie:getChildByTag(33):setScaleX(0.9)

	G_addSp(backSprie, ccp(progressPosX-20, 90), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=2})	
	self.proLb=G_addLb(backSprie, ccp(progressPosX-20, 90), GetTimeStr(leftTime), 22, {anchorCcp=ccp(0,0.5)})

    if superHandler then
    	local function callFun()
    		if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                superHandler()
            end
    	end

	    local gemIcon=G_addSp(backSprie, ccp(totalW-100,totalH/2 + 20), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=2})	

	    local needGemsNum=TimeToGems(leftTime-(self.canSpeedTime or 0))
	    if self.speedType==7 then
	    	needGemsNum = tenderVoApi:getProduceSpeedUpCost(self.speedType1,self.isTenderExt)
	    end
	    self.btnState = 0
	    if base.fs==1 and self.canSpeedTime then
	        if leftTime <= self.canSpeedTime then
	            needGemsNum = 0
	            self.btnState = 1
	        end
	    end
	    self.costGem = needGemsNum
	    local gemLb=GetTTFLabel(needGemsNum,25)
		if(playerVoApi:getGems()<needGemsNum)then
			gemLb:setColor(G_ColorRed)
		end
		gemLb:setTag(201)
		gemLb:setAnchorPoint(ccp(0,0.5))
		gemLb:setPosition(ccp(gemIcon:getPositionX()+ 2,gemIcon:getPositionY()))
		backSprie:addChild(gemLb)

		local fontSize = G_getLS(22,20)
	    local superItem=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",callFun,10,getlocal("accelerateBuild"),fontSize,11)--11为文字的Tag
	    superItem:setScale(0.9)
	    local superMenu=CCMenu:createWithItem(superItem)
	    superMenu:setPosition(ccp(totalW-90,60))
	    superMenu:setTouchPriority(-(self.layerNum-1)*20-3)
	    superMenu:setTag(101)
	    backSprie:addChild(superMenu)

	    local superItemFree=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",callFun,10,getlocal("daily_lotto_tip_2"),fontSize,11)--11为文字的Tag
	    superItemFree:setScale(0.9)
	    local superMenuFree=CCMenu:createWithItem(superItemFree)
	    superMenuFree:setPosition(ccp(totalW-90,60))
	    superMenuFree:setTouchPriority(-(self.layerNum-1)*20-3)
	    superMenuFree:setTag(102)
	    backSprie:addChild(superMenuFree)

	    if self.btnState == 0 then
	    	superItemFree:setEnabled(false)
	    	superMenuFree:setVisible(false)
	    elseif self.btnState == 1 then
	    	superItem:setEnabled(false)
	    	superMenu:setVisible(false)
	    end
	end
end

--刷新相同的内容
function speedUpPropSmallDialog:updateCommonContent(leftTime,totalTime)
	local progress= tolua.cast(self.firstCellBg:getChildByTag(11),"CCProgressTimer")
    if progress~=nil then
        progress:setPercentage((1-leftTime/totalTime)*100)
        self.proLb:setString(GetTimeStr(leftTime))
    end

	if self.speedType == 9 then
		do return end
	end

    local needGemsNum=TimeToGems(leftTime-(self.canSpeedTime or 0))
    if self.speedType==7 then -- 超时空补给品生产加速另算
    	needGemsNum = tenderVoApi:getProduceSpeedUpCost(self.speedType1,self.isTenderExt)
    end
    local btnState = 0
    if base.fs==1 and self.canSpeedTime then
        if leftTime <= self.canSpeedTime then
            needGemsNum = 0
            btnState = 1
        end
    end
    if self.costGem ~= needGemsNum then
    	self.costGem = needGemsNum
        local gemLb = tolua.cast(self.firstCellBg:getChildByTag(201),"CCLabelTTF")
        if gemLb then
	        gemLb:setString(needGemsNum)
	        if(playerVoApi:getGems()<needGemsNum)then
				gemLb:setColor(G_ColorRed)
			else
				gemLb:setColor(G_ColorWhite)
			end
		end
    end
	
	if self.btnState ~= btnState then
		self.btnState = btnState
		local superMenu = tolua.cast(self.firstCellBg:getChildByTag(101),"CCMenuItem")
		local superMenuFree = tolua.cast(self.firstCellBg:getChildByTag(102),"CCMenuItem")
		if superMenu and superMenuFree then
			local superItem = tolua.cast(superMenu:getChildByTag(10),"CCMenuItemSprite")
			local superItemFree = tolua.cast(superMenuFree:getChildByTag(10),"CCMenuItemSprite")
			if superItem and superItemFree then
				if self.btnState == 0 then
			    	superItemFree:setEnabled(false)
			    	superMenuFree:setVisible(false)
			    	superItem:setEnabled(true)
			    	superMenu:setVisible(true)
			    elseif self.btnState == 1 then
			    	superItemFree:setEnabled(true)
			    	superMenuFree:setVisible(true)
			    	superItem:setEnabled(false)
			    	superMenu:setVisible(false)
			    end
		    end
		end
	end
end

function speedUpPropSmallDialog:close2()
	if self.canClose==true then
		if self.closeFun then
			self.closeFun()
		end
		self:close()
	end
end

function speedUpPropSmallDialog:useProp(pid,selectNum)
	local hadNums = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid)))
	local bid = nil
	local slotid,slot,leftTime
	local sid = nil -- 战机革新技能id
    if self.speedType == 1 then
    	bid = self.speedType1
    elseif self.speedType == 2 then
    	slotid = technologySlotVoApi:getSlotByTid(self.speedType1).slotid
    elseif self.speedType == 3 or self.speedType == 4 then
    	bid = self.speedType1[1]
    	slotid= tonumber(self.speedType1[2])
    	if self.speedType == 3 then
	    	slot=tankSlotVoApi:getSlotBySlotid(bid,slotid)
	    elseif self.speedType == 4 then
	    	slot=tankUpgradeSlotVoApi:getSlotBySlotid(bid,slotid)
	    end
	elseif self.speedType==5 then
		bid = tonumber(RemoveFirstChar(self.speedType1))
		leftTime = allianceDomainVoApi:getUpgradeLeftTime(self.speedType1)
	elseif self.speedType==6 then
		slotid = self.speedType1
	elseif self.speedType == 8 then
		sid = self.speedType1[1].sid
    end
    
    local function callbackUseProc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            --统计使用物品
            statisticsHelper:useItem(pid,selectNum)
            local str = getlocal("use_prop_success",{getlocal(propCfg[pid].name)})
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
            if self.speedType == 1 then
		    	local bvo=buildingVoApi:getBuildiingVoByBId(self.speedType1)
			    --升级完成
			    if bvo.status==1 then
			    	-- if buildingVoApi:superUpgradeBuild(self.speedType1,nil,nil,true) then --加速成功
				    --     base:tick()
				    -- end
				else
					eventDispatcher:dispatchEvent("speedUpProp.useProp",{type=self.speedType})
			    end
		    elseif self.speedType == 2 then
		    	local techVo=technologyVoApi:getTechVoByTId(self.speedType1)
		    	if techVo.status == 0 then
		    		--升级完成
                    technologyVoApi:superUpgrade(self.speedType1,nil,nil,true)
		    	end
		    elseif self.speedType == 3 then
		    	local result,reason=tankVoApi:checkSuperUpgradeBeforeSendServer(bid,slotid)
		    	if reason == 1 then
		    		eventDispatcher:dispatchEvent("tankslot.speedup")
		    		local tankname=getlocal(tankCfg[slot.itemId].name)
                    local tankInfo = getlocal("task_name_group_t",{slot.itemNum,tankname})
                    local finishedTip = getlocal("promptProduceFinish",{tankInfo})

                    local rewardTb={o={}}
                    rewardTb.o["a"..slot.itemId]=slot.itemNum
                    local reward=FormatItem(rewardTb)
                    if slot.itemNum > 0 and chapterTaskVoApi then
	                    chapterTaskVoApi:addTaskProgressByType("jq6",slot.itemNum,slot.itemId)
	                end
        			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),finishedTip,28,nil,true,nil,reward)
                    G_cancelPush("t"..bid.."_"..slotid,G_TankProduceTag)
		    	end
		    elseif self.speedType == 4 then
		    	local result,reason=tankVoApi:checkUpgradeReBeforeSendServer(bid,slotid)
		    	if reason == 1 then
		    		eventDispatcher:dispatchEvent("tankslot.speedup")
		    		local tankName=getlocal(tankCfg[slot.itemId].name)
		    		local getTip = getlocal("promptProduceFinish",{tankName})
		    		local rewardTb={o={}}
                    rewardTb.o["a"..slot.itemId]=slot.itemNum
                    local reward=FormatItem(rewardTb)
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28,nil,true,nil,reward)
                    G_cancelPush("t"..bid.."_"..slotid,G_TankUpgradeTag)
		    	end
		    elseif self.speedType==5 then
		    	if sData.data.territory then
                    local data = sData.data.territory
                    allianceDomainVoApi:formatData(data)
                end
            elseif self.speedType==6 then
            	if worldScene then -- 行军路线重新刷新
	            	worldScene:removeTankSlotSp(slotid)
	            end
			elseif self.speedType == 8 then
				if sData.data.plane then
                    local data = sData.data.plane
					planeZjgxVoApi:initData(data)
                end

		    	local planeVo=planeZjgxVoApi:getStudySlotById(self.speedType1[1].sid)
			    --升级完成
			    if planeVo==nil or planeVo.q<=base.serverTime then
			    	-- eventDispatcher:dispatchEvent("funcBtnLayer.develop.refresh")
			    	eventDispatcher:dispatchEvent("plane.newskill.refresh")
			    	-- local tipStr = getlocal("")
			    	-- smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(400, 300), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 25, nil, true, nil, nil)
			    end
			    eventDispatcher:dispatchEvent("plane.newskill.upgradeRefresh")
			elseif self.speedType == 10 then
				if sData.data.uniformtech then
                    local data = sData.data.uniformtech
					armyUniformTechVoApi:initData(data)

					eventDispatcher:dispatchEvent("uniformTech.data.refresh")
                end
		    end
           	
        elseif sData.ret==-8450 then
        	if self.speedType==5 then
        		if sData.data.territory then
                    local data = sData.data.territory
                    allianceDomainVoApi:formatData(data)
                end
        	end
        end
        self.canClose=true
        self:tick()
        if self. tv then
	        self:sortTb()
	        local recordPoint=self.tv:getRecordPoint()
	        self.tv:reloadData()
	        self.tv:recoverToRecordPoint(recordPoint)
	    end
    end

    self.canClose=false
	if selectNum == 0 and hadNums == 0 then
		socketHelper:useSpeedUpProp(tonumber(RemoveFirstChar(pid)),1,callbackUseProc,nil,bid,slotid,leftTime,sid)
    elseif selectNum > 0 and selectNum <= hadNums then
		socketHelper:useSpeedUpProp(tonumber(RemoveFirstChar(pid)),nil,callbackUseProc,selectNum,bid,slotid,leftTime,sid)
	end
end

--建筑加速升级
function speedUpPropSmallDialog:buildingSuperUpgrade(pid,selectNum)
	local bvo=buildingVoApi:getBuildiingVoByBId(self.speedType1)
	local bsv=buildingSlotVoApi:getSlotByBid(bvo.id)
    if bsv==nil then
        return
    end
	local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
    --升级进度条
    if bvo.status==2 and leftTime > 0 then		
	    if base.fs == 1 and self.canSpeedTime and leftTime<=self.canSpeedTime then
	        local function serverSuperUpgrade(fn,data)
				if base:checkServerData(data)==true then  
				    if buildingVoApi:superUpgradeBuild(self.speedType1) then --加速成功
				        base:tick()
				    end
				    self:close2()
				end
			end

			if buildingVoApi:checkSuperUpgradeBuildBeforeServer(self.speedType1)==true then
			     socketHelper:freeUpgradeBuild(self.speedType1,bvo.type,serverSuperUpgrade)
			end
	    elseif pid and selectNum and selectNum > 0 then
	    	self:useProp(pid,selectNum)
	    else
	        if self.upgradeCallBack then
	         	self:upgradeCallBack()
	        else
	        	self:speedUpHandlerNew()
	        end
	    end
	end
end

--显示建筑加速信息
function speedUpPropSmallDialog:showBuildingContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
	local bvo=buildingVoApi:getBuildiingVoByBId(self.speedType1)
    --升级进度条
    if bvo.status==2 then
    	local bcfg=buildingCfg[bvo.type]
		if bcfg.icon == "Icon_gai_zhuang_chang.png" or bcfg.icon == "plane_build_icon.png" or bcfg.icon == "warAirShip_build_icon.png" then
			icon:initWithSpriteFrameName(bcfg.style)
		else
			icon:initWithSpriteFrameName(bcfg.icon)
		end
		if bcfg.icon == "Icon_ke_yan_zhong_xin.png" then
			icon:setScale(0.45)
		-- elseif bcfg.icon == "Icon_gai_zhuang_chang.png" then
		-- 	icon:setScale(1)
		elseif bcfg.icon == "Icon_tie_kuang.png" or bcfg.icon == "Icon_shi_you.png" or bcfg.icon == "Icon_qian_kuang.png" or bcfg.icon == "eliteShip_buildIcon.png" then
			icon:setScale(0.8)
		elseif bcfg.icon == "Icon_cang_ku.png" then
			icon:setScale(0.7)
		elseif bcfg.icon == "Icon_shui_jing_gong_chang.png" then
			icon:setScale(0.55)
		elseif bcfg.icon == "Icon_gai_zhuang_chang.png" or bcfg.icon == "Icon_tai_kuang.png" then
			icon:setScale(0.4)
		else
			icon:setScale(0.3)
		end

		if bvo.type == 21 then
			icon:setScale(100/G_getW(icon))

			G_addSp(icon, getCenterPoint(icon), "blueBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1, scale=1/icon:getScale()})
		end
		
	    nameLb:setString(getlocal(bcfg.buildName))
        local leftTime= buildingVoApi:getUpgradeLeftTime(self.speedType1)
        local totalTime=buildingVoApi:getUpgradingTotalUpgradeTime(self.speedType1)

        --加速升级按钮
	    local function superHandler()
	        self:buildingSuperUpgrade()
	    end
        self:showCommonContent(leftTime,totalTime,backSprie,superHandler) 
	else
		self:close2()
    end   
end
--刷新建筑加速信息
function speedUpPropSmallDialog:updateBuildingContent()
	if self.speedType1 and self.firstCellBg then
		local bvo=buildingVoApi:getBuildiingVoByBId(self.speedType1)
	    if bvo.status==2 then--建筑状态 -1:未解锁 0:未建造 1:正常 2:升级 
	        local leftTime=buildingVoApi:getUpgradeLeftTime(self.speedType1)
	        local totalTime=buildingVoApi:getUpgradingTotalUpgradeTime(self.speedType1)
            self:updateCommonContent(leftTime,totalTime)
	    else
	    	self:close2()
		end
	end
end

--科技加速升级
function speedUpPropSmallDialog:techSuperUpgrade(pid,selectNum)
	local techVo=technologyVoApi:getTechVoByTId(self.speedType1)
	local leftTime=technologyVoApi:leftTime(techVo.id) or 0
    if techVo.status == 1  and leftTime > 0 then
		if base.fs==1 and self.canSpeedTime and leftTime<=self.canSpeedTime then
		    local function superServerHandler(fn,data)
	            if base:checkServerData(data)==true then
	                technologyVoApi:superUpgrade(techVo.id)
	            end
	        end
	        local result,reason=technologyVoApi:checkSuperUpgradeBeforeSendServer(techVo.id,true)
	        if result==false then
	            if reason==1 then --升级已完成
	                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisSpeed"),nil,self.layerNum+1)
	            end
	        else
	            socketHelper:freeUpgradeTech(techVo.id,superServerHandler) --通知服务器
	        end
	    elseif pid and selectNum and selectNum > 0 then
	    	self:useProp(pid,selectNum)
		else
		    if self.upgradeCallBack then
		     	self:upgradeCallBack()
		    else
		    	self:speedUpHandlerNew()
		    end
		end
	end
end
--显示科技加速信息
function speedUpPropSmallDialog:showTechContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
    --status--0:正常  1：正在升级 2：等待
    local techVo=technologyVoApi:getTechVoByTId(self.speedType1)
    if techVo.status == 1 then
	    local tcfg=techCfg[tonumber(techVo.id)]
		if techVo.status~=0 then
		    nameStr=getlocal(tcfg.name).." LV."..techVo.level.."->LV."..(techVo.level+1)
		else
		    nameStr=getlocal(tcfg.name).."("..G_LV()..techVo.level..")"
		end
		
		icon:initWithSpriteFrameName(tcfg.icon)
		icon:setOpacity(0)
		icon:setScale(0.8)
		local isLeft=tonumber(techCfg[techVo.id].baseType)>200
    	G_addSp(icon, ccp(0,0), isLeft==true and "tech_bkg_blue.png" or "tech_bkg_red.png", {anchorCcp=ccp(0,0)})
    	G_addSp(icon, ccp(0,0), tcfg.icon, {anchorCcp=ccp(0,0)})
	    nameLb:setString(nameStr)

        local leftTime,totalTime=technologyVoApi:leftTime(techVo.id)
		--加速升级按钮
	    local function superHandler()
	        self:techSuperUpgrade()
	    end
	    self:showCommonContent(leftTime,totalTime,backSprie,superHandler)
    else
    	self:close2()
    end
end
--刷新科技加速信息
function speedUpPropSmallDialog:updateTechContent()
	if self.speedType1 and self.firstCellBg then
		local techVo=technologyVoApi:getTechVoByTId(self.speedType1)
	    if techVo.status == 1 then
	        local leftTime,totalTime=technologyVoApi:leftTime(techVo.id)
	        self:updateCommonContent(leftTime,totalTime)
	    else
	    	self:close2()
		end
	end
end

--舰队加速生产
function speedUpPropSmallDialog:shipsSuperProduce(pid,selectNum)
	local slot   
    if self.speedType == 3 then
    	slot=tankSlotVoApi:getSlotBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
    elseif self.speedType == 4 then
    	slot=tankUpgradeSlotVoApi:getSlotBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
    end
    if slot and slot.status == 1 then
    	local leftTime,totalTime
		if self.speedType == 3 then
			leftTime,totalTime=tankSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
        elseif self.speedType == 4 then
        	leftTime,totalTime=tankUpgradeSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
        end
        if leftTime and leftTime > 0 then
        	if pid and selectNum and selectNum > 0 then
                self:useProp(pid,selectNum)
            else
            	if self.upgradeCallBack then
                 	self:upgradeCallBack()
                else
                	self:speedUpHandlerNew()
                end
            end
        end
    end
end
--显示舰队生产加速信息
function speedUpPropSmallDialog:showProduceContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
    local slot
    if self.speedType == 3 then
    	slot=tankSlotVoApi:getSlotBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
    elseif self.speedType == 4 then
    	slot=tankUpgradeSlotVoApi:getSlotBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
    end
    if slot and slot.status == 1 then
		icon:initWithSpriteFrameName(tankCfg[tonumber(slot.itemId)].icon)
		icon:setScale(100/G_getW(icon))
		local strName = getlocal(tankCfg[slot.itemId].name).."*"..slot.itemNum
	    nameLb:setString(strName)

		local leftTime,totalTime
		if self.speedType == 3 then
			leftTime,totalTime=tankSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
        elseif self.speedType == 4 then
        	leftTime,totalTime=tankUpgradeSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
        end

		--加速升级按钮
	    local function superHandler()
	        self:shipsSuperProduce()
	    end
	    self:showCommonContent(leftTime,totalTime,backSprie,superHandler)
	else
		self:close2()
	end
end
--刷新舰队生产加速信息
function speedUpPropSmallDialog:updateProduceContent()
	if self.speedType1 and self.firstCellBg then
		local slot
	    if self.speedType == 3 then
	    	slot=tankSlotVoApi:getSlotBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
	    elseif self.speedType == 4 then
	    	slot=tankUpgradeSlotVoApi:getSlotBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
	    end
	    if slot and slot.status == 1 then
	        local leftTime,totalTime
	        if self.speedType == 3 then
				leftTime,totalTime=tankSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
	        elseif self.speedType == 4 then
	        	leftTime,totalTime=tankUpgradeSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.speedType1[1],tonumber(self.speedType1[2]))
	        end
	        self:updateCommonContent(leftTime,totalTime)
	    else
	    	self:close2()
		end
	end
end

--显示军团海域建筑加速信息
function speedUpPropSmallDialog:showAllianceDomainBuildContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
	local bvo=allianceDomainVoApi:getBuildiingVoByBId(self.speedType1)
	local leftTime = allianceDomainVoApi:getUpgradeLeftTime(self.speedType1)
    local totalTime = allianceDomainVoApi:getBuildingTime(bvo.type,bvo.level+1)
    --升级进度条
    if leftTime>0 then
	    icon:initWithSpriteFrameName(allianceDomainVoApi:getBuildingIconByTypeAndLv(bvo.type))
	    icon:setPosition(G_getPx(icon)+80, G_getPy(icon))
		local bNameStr=allianceDomainVoApi:getBuildingNameByType(tonumber(RemoveFirstChar(bvo.id)))
	    nameLb:setString(bNameStr)

        self:showCommonContent(leftTime,totalTime,backSprie,nil,150) 
	else
		self:close2()
    end   
end
--刷新军团海域建筑加速信息
function speedUpPropSmallDialog:updateAllianceDomainBuildContent()
	if self.speedType1 and self.firstCellBg then
		local bvo=allianceDomainVoApi:getBuildiingVoByBId(self.speedType1)
		if bvo then
			local leftTime = allianceDomainVoApi:getUpgradeLeftTime(self.speedType1)
		    local totalTime = allianceDomainVoApi:getBuildingTime(bvo.type,bvo.level+1)
		    if leftTime>0 then--建筑状态 -1:未解锁 0:未建造 1:正常 2:升级 
	            self:updateCommonContent(leftTime,totalTime)
		    	do return end
		    end
		end
		self:close2()
	end
end

--显示军团海域行军加速信息
function speedUpPropSmallDialog:showAllianceDomainTroopContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
	local bidx,bvo=attackTankSoltVoApi:getSlotIndexById(self.speedType1)
    
    --升级进度条
    if bvo and bvo.mType then
    	local bcfg=buildingCfg[bvo.type]

	    icon:initWithSpriteFrameName(allianceDomainVoApi:getBuildingIconByTypeAndLv(bvo.type))
	    icon:setPosition(G_getPx(icon)+20, G_getPy(icon))
		local bNameStr = attackTankSoltVoApi:getAttackLandName(bvo).." Lv."..bvo.level.."("..bvo.targetid[1]..","..bvo.targetid[2]..")"
	    nameLb:setString(bNameStr)

        local state,leftTime,totalTime=attackTankSoltVoApi:getSlotStateAndTime(bvo)
        self:showCommonContent(leftTime,totalTime,backSprie, nil, 80) 
	else
		self:close2()
    end   
end
--刷新军团海域行军加速信息
function speedUpPropSmallDialog:updateAllianceDomainTroopContent()
	if self.speedType1 and self.firstCellBg then
		local bidx,bvo=attackTankSoltVoApi:getSlotIndexById(self.speedType1)
		if bvo then
			local state,leftTime,totalTime=attackTankSoltVoApi:getSlotStateAndTime(bvo)
		    if leftTime>0 then--建筑状态 -1:未解锁 0:未建造 1:正常 2:升级 
	            self:updateCommonContent(leftTime,totalTime)
	            do return end
		    end
		end
    	self:close2()
	end
end

-- 显示超时空补给舰生产内容
function speedUpPropSmallDialog:showTenderProduceContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
	local produceLeftTime,produceVo = tenderVoApi:getProduceLeftTime(self.speedType1,self.isTenderExt)
    --升级进度条
    if produceVo then

    	local propBuffCfg = tenderVoApi:getPropCfg(produceVo.key)

    	local iconBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
        iconBgSp:setPosition(icon:getPositionX(),icon:getPositionY())
        backSprie:addChild(iconBgSp,1)

	    icon:initWithSpriteFrameName(propBuffCfg.icon)
		nameLb:setString(getlocal(propBuffCfg.name))

	    --加速按钮
	    local function speedUpHander( ... )
	    	PlayEffect(audioCfg.mouseClick)
	    	local cost = tenderVoApi:getProduceSpeedUpCost(self.speedType1,self.isTenderExt)
	    	local function okHandler()
	    		local needGem = cost-playerVoApi:getGems()
		    	if needGem>0 then
					GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,cost)
				else
		    		local function requestCallBack()
			    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_operate_ok"),28)
			    		local refreshCallBack = self.upgradeCallBack
			    		self:close2()
			    		if refreshCallBack then
			    			refreshCallBack()
			    		end
			    	end
			    	tenderVoApi:requestProduceSpeedUp(requestCallBack,cost,self.speedType1,self.isTenderExt)
				end
	    	end
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_prop_speed_up",{cost}),nil,self.layerNum+1)
	    end
        local totalTime=produceVo.et-produceVo.st
        self:showCommonContent(produceLeftTime,totalTime,backSprie,speedUpHander) 
	else
		self:close2()
    end   
end

-- 刷新超时空补给舰生产内容
function speedUpPropSmallDialog:updateTenderProduceContent()
	if self.firstCellBg and self.speedType1 then
		local leftTime,produceVo=tenderVoApi:getProduceLeftTime(self.speedType1,self.isTenderExt)
	    if leftTime>0 then--建筑状态 -1:未解锁 0:未建造 1:正常 2:升级 
            self:updateCommonContent(leftTime,produceVo.et-produceVo.st)
            do return end
	    end
    	self:close2()
	end
end

-- 超时空补给舰生产使用加速道具
function speedUpPropSmallDialog:tenderProduceUseSpeedProp(pid,num)
	local function requestCallBack()
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_operate_ok"),28)
		self:updateTenderProduceContent()
		eventDispatcher:dispatchEvent("tender.produce.refresh")
	end
	tenderVoApi:requestProduceSpeedUpUseProp(requestCallBack,pid,num,self.speedType1,self.isTenderExt)
end

--战机革新加速升级
function speedUpPropSmallDialog:planeSkillSuperUpgrade(pid,selectNum)
	local bvo=planeZjgxVoApi:getStudySlotById(self.speedType1[1].sid)
    if bvo==nil then
        return
    end
	local leftTime=planeZjgxVoApi:getStudyLeftTime(self.speedType1[1].sid)
    --升级进度条
    if bvo.q>base.serverTime and leftTime > 0 then		
	    if pid and selectNum and selectNum > 0 then
	    	self:useProp(pid,selectNum)
	    else
	        if self.upgradeCallBack then
	         	self:upgradeCallBack()
	        end
	    end
	end
end

--显示战机革新加速信息
function speedUpPropSmallDialog:showPlaneSkillContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
	local bvo=self.speedType1[1]
	local level = self.speedType1[2]
    --升级进度条
    if bvo.q>base.serverTime then
    	local iconBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
        iconBgSp:setPosition(G_getPx(icon), G_getPy(icon))
        backSprie:addChild(iconBgSp,1)

        local leftTime= planeZjgxVoApi:getStudyLeftTime(bvo.sid)
        local totalTime=planeZjgxVoApi:studyNewSkillNeedTime( bvo.sid,level )

		local iconStr = planeZjgxVoApi:getNewSkillIconStr(bvo.sid)
		icon:initWithSpriteFrameName(iconStr)
	    icon:setPosition(G_getPx(icon), G_getPy(icon))
		
		local bNameStr = planeZjgxVoApi:getNewSkillNameStr(bvo.sid)
		nameLb:setString(bNameStr)

        --加速升级按钮
	    local function superHandler()
			PlayEffect(audioCfg.mouseClick)
			self:planeSkillSuperUpgrade()
	    end
		
        self:showCommonContent(leftTime,totalTime,backSprie,superHandler) 
	else
		self:close()
    end   
end

--刷新战机革新加速信息
function speedUpPropSmallDialog:updatePlaneSkillContent()
	if self.speedType1 and self.firstCellBg then
		--@研究队列
		local level = self.speedType1[2]
		local bvo=planeZjgxVoApi:getStudySlotById(self.speedType1[1].sid)
	    if bvo and bvo.q>base.serverTime then
	        local leftTime=planeZjgxVoApi:getStudyLeftTime(self.speedType1[1].sid)
	        local totalTime=planeZjgxVoApi:studyNewSkillNeedTime( self.speedType1[1].sid,level )
            self:updateCommonContent(leftTime,totalTime)
	    else
	    	self:close()
		end
	end
end

-- 补给科技生产内容
function speedUpPropSmallDialog:showTenderTechContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
	local produceLeftTime,composeVo = tenderTechVoApi:getComposeLeftTime(self.speedType1,self.isTenderExt)
    --升级进度条
    if composeVo then

    	local iconBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
        iconBgSp:setPosition(icon:getPositionX(),icon:getPositionY())
        backSprie:addChild(iconBgSp,1)

	    icon:initWithSpriteFrameName("tenderTech_prop_"..composeVo.i..".png")
		nameLb:setString(getlocal("tacLottery_team", {self.speedType1}))

        local totalTime=composeVo.et-composeVo.st
        self:showCommonContent(produceLeftTime,totalTime,backSprie) 
	else
		self:close2()
    end   
end

-- 补给科技使用加速道具
function speedUpPropSmallDialog:tenderTechUseSpeedProp(pid,num)
	local function requestCallBack()
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_operate_ok"),28)
		self:updateTenderTechContent()
	end
	tenderTechVoApi:useSpeedUpProp(self.speedType1, pid, num, requestCallBack)
end

-- 刷新补给科技生产内容
function speedUpPropSmallDialog:updateTenderTechContent()
	if self.firstCellBg and self.speedType1 then
		local leftTime,composeVo=tenderTechVoApi:getComposeLeftTime(queueId)
	    if leftTime>0 then
            self:updateCommonContent(leftTime,composeVo.et-composeVo.st)
            do return end
	    end
    	self:close2()
	end
end

-- 军装制作技术研究内容
function speedUpPropSmallDialog:showUniformTechContent(backSprie, nameLb, icon)
	local totalW = backSprie:getContentSize().width
    local totalH = backSprie:getContentSize().height
	local timeLeft = armyUniformTechVoApi:getStudyLeftTime()
    --升级进度条
    if timeLeft and timeLeft > 0 then

    	local iconBgSp = CCSprite:createWithSpriteFrameName("aumTech_posBg.png")
        iconBgSp:setPosition(icon:getPositionX(),icon:getPositionY())
        backSprie:addChild(iconBgSp,1)

		local posIndex = self.speedType1[1]
		local nodeIndex = self.speedType1[2]
		local totalTime = self.speedType1[3]

		local iconPic = armyUniformTechVoApi:getTypePicAndName(posIndex)
	    icon:initWithSpriteFrameName(iconPic)
		local nameStr = armyUniformTechVoApi:getNodeName(posIndex, nodeIndex)
		nameLb:setString(nameStr)

		--加速升级按钮
	    local function superHandler()
			PlayEffect(audioCfg.mouseClick)
			self:uniformTechUseSpeedProp()
	    end
		
        self:showCommonContent(timeLeft,totalTime,backSprie,superHandler) 
	else
		self:close2()
    end
end

-- 军装制作技术使用加速道具
function speedUpPropSmallDialog:uniformTechUseSpeedProp(pid,num)
	if pid and num and num > 0 then
		self:useProp(pid,num)
	else
		if self.upgradeCallBack then
			 self:upgradeCallBack()
		end
	end
end

-- 刷新军装制作研究信息
function speedUpPropSmallDialog:updateUnformTechContent()
	if self.firstCellBg and self.speedType1 then
		local leftTime = armyUniformTechVoApi:getStudyLeftTime()
	    if leftTime and leftTime>0 then
            self:updateCommonContent(leftTime, self.speedType1[3])
            do return end
	    end
    	self:close2()
	end
end

function speedUpPropSmallDialog:tick()
	if self.speedType == 1 then
		self:updateBuildingContent()
    elseif self.speedType == 2 then
        self:updateTechContent()
    elseif self.speedType == 3 or self.speedType == 4 then
        self:updateProduceContent()
    elseif self.speedType == 5 then
    	self:updateAllianceDomainBuildContent()
    elseif self.speedType == 6 then
    	self:updateAllianceDomainTroopContent()
    elseif self.speedType == 7 then
    	self:updateTenderProduceContent()
	elseif self.speedType == 8 then
    	self:updatePlaneSkillContent()
	elseif self.speedType == 9 then
		self:updateTenderTechContent()
	elseif self.speedType == 10 then
		self:updateUnformTechContent()
	end
end

function speedUpPropSmallDialog:speedUpHandlerNew()
	local bvo=buildingVoApi:getBuildiingVoByBId(self.speedType1)
	local bsv=buildingSlotVoApi:getSlotByBid(bvo.id)
    if bsv==nil then
        return
    end
    local function superUpgrade()
        local function serverSuperUpgrade(fn,data)
            if base:checkServerData(data)==true then
                local cost,discount
                local vo =activityVoApi:getActivityVo("speedupdisc")
                if vo and activityVoApi:isStart(vo) then
                    local open = acSpeedUpDiscVoApi:checkIfOpen("building")
                    if open and vo.currentCost>0 and vo.rand>0 then
                       cost = vo.currentCost
                       discount = vo.rand
                       vo:resetDiscountAndCost()
                    end
                end 
                if buildingVoApi:superUpgradeBuild(self.speedType1,cost,discount) then --加速成功
                    base:tick()
                end
                self:tick()
            end
        end
        if buildingVoApi:checkSuperUpgradeBuildBeforeServer(self.speedType1)==true then
        	socketHelper:superUpgradeBuild(self.speedType1,bvo.type,serverSuperUpgrade)
        end
    end
    local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
    if leftTime>0 then
        local needGemsNum=TimeToGems(leftTime-(self.canSpeedTime or 0))
        local needGems=getlocal("speedUp",{needGemsNum})
        if needGemsNum>playerVoApi:getGems() then 
          	GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+2,needGemsNum)
        else
          	local addContent
          	local vo =activityVoApi:getActivityVo("speedupdisc")
          	if vo and activityVoApi:isStart(vo) then
              	local open = acSpeedUpDiscVoApi:checkIfOpen("building")
              	if open and vo.speedup and vo.speedup["building"] then
                	local speedCfg = vo.speedup["building"]
                	addContent = getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
              	end
          	end
          	local contenStr
          	if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
              	contenStr = needGems..getlocal("building_auto_upgrade_quick")
          	else
              	contenStr = needGems
          	end
          	if addContent then
              	smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),contenStr,addContent,nil,self.layerNum+2)
          	else
              	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),contenStr,nil,self.layerNum+2)
          	end
        end
    end
end

function speedUpPropSmallDialog:dispose()
	base:removeFromNeedRefresh(self)
	self.thisW=nil
	self.thisH=nil
	self.canClose=true
	self.tv = nil
	self.propTb = nil
	self.speedType = nil--加速类型(建筑加速/科技加速/生产加速)
	self.speedType1= nil--若加速类型是建筑加速，这里是建筑类型；若加速类型是科技加速，这里是科技类型；若加速类型是生产加速，这里是舰船类型。
	self.firstCellBg = nil
	self.canSpeedTime = nil--vip免费加速的时间
	self.costGem = nil --加速花费的钻石
	self.btnState = nil --加速按钮当前的状态
	if self.disposeCallBack then
		self.disposeCallBack()
		self.disposeCallBack = nil
	end
	self = nil
end