-- 抵抗叛军 部队信息总览
defenceEnemySetTankTab1={}
function defenceEnemySetTankTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.layerNum=nil
	self.parent=nil
	self.bgLayer=nil
	self.clayer=nil

	-- self.maskSp=nil
	self.touchArr={}
    self.multTouch=false
    self.touchEnable=nil
    self.isMoved=false
    self.temSp=nil

    self.tankSpTab={}
    self.tankBgTab={}
    self.numTab={}
    self.proTab={}
	self.proLbTab={}
	self.descLbTab={}

    self.fleetIndexTab={}
    -- self.propertyIndexTab={}

    self.headBgHeight=100
    self.backBgHeight=G_VisibleSizeHeight - 130 - self.headBgHeight - 235-80

	return nc
end

function defenceEnemySetTankTab1:init(layerNum,parent,saveFunc)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.saveFunc=saveFunc
	self:updateData()

	self:initHeadBg()
	self:initBackBg()
	self:initSaveBtn()

    self:tick()

	return self.bgLayer
end

function defenceEnemySetTankTab1:initHeadBg()
	local headBgWidth=G_SW

	local function touch()
	end
	local headBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 140), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(headBgWidth, self.headBgHeight), {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, touchNum=1, callFun=touch, childNum=1})
	headBg:setOpacity(0)

	local infoNum = 2
	local tb = {paramTb = {}, scale=0.9, touchNum=6, anchorCcp=ccp(1, 0.5)}
	local infoItem = G_addInfoBtn(headBg, self.layerNum, ccp(headBgWidth-40, self.headBgHeight/2), infoNum, "rebelReactor_setTabkTab1_info_",tb)

	local lbX = 10
	local lb1 = G_addWrapLb(headBg, ccp(lbX, self.headBgHeight - 15), getlocal("rebelReactor_lb33"), G_getLS(20,16), headBgWidth - lbX * 2, {fColor=G_ColorWhite, anchorCcp=ccp(0, 1), childNum=2})
	local lb2 = G_addWrapLb(headBg, ccp(lbX, lb1:getPositionY() - G_getH(lb1) - 5), getlocal("rebelReactor_lb75"), G_getLS(20,16), G_getW(lb1), {fColor=G_ColorWhite, anchorCcp=ccp(0, 1), childNum=2})
end

function defenceEnemySetTankTab1:initBackBg()
	self.tankSpTab={} -- 战舰图标
    self.tankBgTab={} -- 战舰图标背景
	local backPosY = 100

	local backBgWidth=G_SW-20
	local backBgHeight=G_VisibleSizeHeight - 130 - self.headBgHeight - backPosY - 10

	local singleBgHeight = 140
	local bgInterval = 10
	local tSize = 80 -- 战舰图标大小
	local fontSize = G_getLS(20, 16)
	local function touch()
	end

	local capInSet = CCRect(130, 50, 1, 1);
	local backBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),touch)
	backBg:setContentSize(CCSizeMake(backBgWidth,backBgHeight))
	backBg:ignoreAnchorPointForPosition(false)
	backBg:setAnchorPoint(ccp(0,0))
	backBg:setIsSallow(true)
	backBg:setTouchPriority(-(self.layerNum-1)*20-1)
	backBg:setPosition(ccp(10,backPosY))
	backBg:setOpacity(0)
	self.bgLayer:addChild(backBg,1)
	self.backBg=backBg
	
	local function nilFunc()
    end
	for i=1,3 do
		local singleBgPosX = backBgWidth/2
		local singleBgPosY = backBgHeight - (singleBgHeight + bgInterval) * (i - 1)


		local fleetBg = G_addScale9Sp(backBg, ccp(singleBgPosX, singleBgPosY), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(backBgWidth, singleBgHeight), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=1, callFun=nilFunc, childNum=1})
		fleetBg:setOpacity(180)


		-- 第几队
		local titleBg = G_addSp(fleetBg, ccp(0, singleBgHeight), "acDE_myTroops_titleBg.png", {anchorCcp=ccp(0, 1), childNum = 1})
		G_addLb(titleBg, ccp(10, G_getH(titleBg)/2), getlocal("oceanExpedition_member_team_"..i), fontSize, {anchorCcp=ccp(0, 0.5)})

		-- 战舰图标背景
		local function clickHandler()
			if self.tankSpTab and self.tankSpTab[i] then
				do return end
			end

			if self.parent and self.parent.switchSubTab then
			   self.parent:switchSubTab(i+1,false)
		   end
		end
		local tankBg = G_addSp(backBg, ccp(10 + tSize/2, singleBgPosY - G_getH(titleBg) - 10 - tSize/2), "platWar_troopBg.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=2, callFun=clickHandler, childNum=2})
		tankBg:setScale(tSize/G_getW(tankBg))
		table.insert(self.tankBgTab,tankBg)

		-- 加号
		local addSp=CCSprite:createWithSpriteFrameName("ProduceTankIconMore.png")
		addSp:setPosition(getCenterPoint(tankBg))
		tankBg:addChild(addSp)

		-- 战舰图标
	    local tankId=tankVoApi:getTankIdByIndex(i,self.fleetIndexTab,i+G_troopType_defenceEnemy_troop1-1)
		if tankId then
	    	local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
	    	if tid and tankCfg[tid] then

				local tankSp = G_addSp(tankBg, getCenterPoint(tankBg), tankCfg[tid].icon, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=3, callFun=nilFunc, childNum=2})
				self.tankSpTab[i]=tankSp



	    	end
	    end

		-- 顺序的lb
		local numSp = G_addSp(tankBg, ccp(tankBg:getContentSize().width/2, 5), "NumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 4})
		local numLb = G_addLb(numSp, getCenterPoint(numSp), i, fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=1})
		table.insert(self.numTab,numLb)

		local state = defenceEnemyVoApi:getTroopsStatus(nil, nil, nil, i) -- 部队状态
		local leftPer = defenceEnemyVoApi:getFleetLeftPer(i) -- 部队存量
		local descStr, lbColor = defenceEnemyVoApi:getFleetStateStrByState(state)

		-- 失败的一个框
		if state == 0 then
			G_addScale9Sp(backBg, ccp(singleBgPosX, singleBgPosY), "acDE_frame_lose.png", CCRect(15, 15, 1, 1), CCSizeMake(backBgWidth, singleBgHeight), {anchorCcp=ccp(0.5, 1), childNum=3})
		end

		-- 部队余量进度条
		local lbX, lbY = tSize + 40, singleBgPosY - G_getH(titleBg) - 15
		local leftDescLb = G_addLb(backBg, ccp(lbX, lbY), getlocal("rebelReactor_lb76", {""}), fontSize, {anchorCcp=ccp(0, 1), childNum=2})
		
		local proX, proY = lbX + 126, lbY - G_getH(leftDescLb) - 15

        local proBg = CCSprite:createWithSpriteFrameName("acDE_progressBg.png")
        proBg:setAnchorPoint(ccp(0.5, 0.5));
        proBg:setPosition(proX, proY);
        backBg:addChild(proBg,1);
    
        local leftPro = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("acDE_progress.png"))
        leftPro:setType(kCCProgressTimerTypeBar);
        leftPro:setMidpoint(ccp(0,0));
        leftPro:setBarChangeRate(ccp(1,0));
        leftPro:setAnchorPoint(ccp(0.5, 0.5));
        leftPro:setPercentage(leftPer*100);
        leftPro:setPosition(proX, proY);
        backBg:addChild(leftPro,2)
		table.insert(self.proTab, leftPro)

        local leftLb = G_addLb(backBg, ccp(proX, proY), getlocal("ac_ghost_lb3", {G_keepNumber(leftPer * 100, 2)}), 20, {anchorCcp=ccp(0.5, 0.5), childNum=3})
		table.insert(self.proLbTab, leftLb)

		-- 部队状态描述
		local descLbX = 340
		local descLbY = singleBgPosY - 15
		local descLb = G_addLb(backBg, ccp(descLbX, descLbY), getlocal("unionDrill_status", {""}), fontSize, {anchorCcp=ccp(0, 0.5), childNum=2})

		local stateDescLb = G_addLb(backBg, ccp(descLbX + G_getW(descLb), descLbY), descStr, fontSize, {fColor=lbColor, anchorCcp=ccp(0, 0.5), childNum=2})
		table.insert(self.descLbTab, stateDescLb)

	end

	self.clayer=CCLayer:create()
	-- self.clayer:setContentSize(CCSizeMake(backBgWidth,self.backBgHeight))
    self.clayer:setPosition(ccp(0,0))
	self.bgLayer:addChild(self.clayer,8)
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
    	return self:touchEvent(...)
    end
	self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
	self.touchEnable=true

end

function defenceEnemySetTankTab1:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false then
            return 0
        end
        self.isMoved=false
        self.touchArr[touch]=touch

        if SizeOfTable(self.touchArr)>1 then
            -- self.multTouch=true

            if self.temSp then
	        	self.temSp:removeFromParentAndCleanup(true)
	        	self.temSp=nil
	        end
        else
            -- self.multTouch=false

            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            self.index=0
            self.selectType=0
            local bx,by=self.backBg:getPosition()

            local tSize=80
            if self.tankBgTab then
	            for k,v in pairs(self.tankBgTab) do
	            	if self.tankSpTab and self.tankSpTab[k] then
						local state = defenceEnemyVoApi:getTroopsStatus(nil, nil, nil, k)
						local lose = (state == 0)
						local empty = defenceEnemyVoApi:checkTroopsEmpty(k) -- 是不是空的
		            	local ix,iy=v:getPosition()
		            	local cx,cy=ix+bx,iy+by
		            	local w,h=tSize/2,tSize/2
		            	if curPos.x>=cx-w and curPos.x<=cx+w and curPos.y>=cy-h and curPos.y<=cy+h and (lose==false and empty==false) then
			            	self.index=k
			            	self.selectType=2
			            end
			        end
	            end
	        end
            if self.index>0 and self.selectType>0 and self.temSp==nil then
            	if self.selectType==2 then
					if self.tankSpTab and self.tankSpTab[self.index] then
						local tankId=tankVoApi:getTankIdByIndex(self.index,self.fleetIndexTab,self.index+G_troopType_defenceEnemy_troop1-1)
						local state = defenceEnemyVoApi:getTroopsStatus(nil, nil, nil, self.index)
						local lose = (state == 0)
					    if tankId and lose == false then
					    	local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
							if tid and tankCfg[tid] then
								self.temSp=CCSprite:createWithSpriteFrameName(tankCfg[tid].icon)
								self.temSp:setScale(tSize/self.temSp:getContentSize().width)
							end
						end
					end
				end
			    if self.temSp then
				    self.temSp:setAnchorPoint(ccp(0.5,0.5))
				    self.temSp:setPosition(curPos)
				    self.temSp:setOpacity(150)
				    self.clayer:addChild(self.temSp,2)
				    -- self.bgLayer:addChild(self.temSp,2)
				    self.touch=touch

				end
	        end
        end

        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do
            	return
            end
        end
        self.isMoved=true
        -- if self.multTouch==true then --双点触摸

        -- else --单点触摸
        if self.touch and self.touch==touch then
            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            -- print("curPos--x,y:",curPos.x,curPos.y)
            if self.temSp then
			    self.temSp:setPosition(curPos)
            end
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
            do
                return
            end
        end
        if self.touch and self.touch==touch then
	        if self.temSp then
	        	self.temSp:removeFromParentAndCleanup(true)
	        	self.temSp=nil
	        end

	        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local targetIndex=0
            local bx,by=self.backBg:getPosition()
            if self.selectType and self.selectType==2 then
	        	local tSize=80
	        	if self.tankBgTab then
		            for k,v in pairs(self.tankBgTab) do
		            	local ix,iy=v:getPosition()
		            	local cx,cy=ix+bx,iy+by
		            	local w,h=tSize/2,tSize/2
						local state = defenceEnemyVoApi:getTroopsStatus(nil, nil, nil, k)
						local lose = (state == 0)
						local empty = defenceEnemyVoApi:checkTroopsEmpty(k) -- 是不是空的
		            	if curPos.x>=cx-w and curPos.x<=cx+w and curPos.y>=cy-h and curPos.y<=cy+h and (lose == false and empty == false) then
			            	targetIndex=k
			            end
		            end
		        end
	        end
            if targetIndex>0 and self.index and self.index>0 and targetIndex~=self.index then
            	if self.selectType and self.selectType==2 then
					tankVoApi:setDefenceEnemyFleetIndex(self.index,targetIndex,self.fleetIndexTab)
	            	self:refresh()
	            end
            end
	    end
    	if self.touchArr[touch]~=nil then
           self.touchArr[touch]=nil
       	end
    else
        self.touchArr=nil
        self.touchArr={}
    end
end

function defenceEnemySetTankTab1:updateData()
	-- 作战部队的排列顺序
    self.fleetIndexTab=G_clone(tankVoApi:getDefenceEnemyFleetIndexTb())
end

function defenceEnemySetTankTab1:refresh()
	if self.tankBgTab and SizeOfTable(self.tankBgTab)>0 then
		for k,v in pairs(self.tankBgTab) do
			local bg=tolua.cast(v,"CCSprite")
			if self.tankSpTab and self.tankSpTab[k] then
				local sp=tolua.cast(self.tankSpTab[k],"CCSprite")
				sp:removeFromParentAndCleanup(true)
				self.tankSpTab[k]=nil
			end
		    local tankId=tankVoApi:getTankIdByIndex(k,self.fleetIndexTab,k+G_troopType_defenceEnemy_troop1-1)
		    if tankId then
		    	local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
		    	if tid and tankCfg[tid] then
		    		local tankSp=CCSprite:createWithSpriteFrameName(tankCfg[tid].icon)
		    		tankSp:setScale(bg:getContentSize().width/tankSp:getContentSize().width)
		    		tankSp:setPosition(getCenterPoint(bg))
		    		bg:addChild(tankSp,2)
		    		self.tankSpTab[k]=tankSp
		    	end
		    end

			local index=self.fleetIndexTab[k]
		    if self.numTab and self.numTab[k] then
		    	local lb=tolua.cast(self.numTab[k],"CCLabelTTF")
		    	lb:setString(index)
		    end

			-- 部队余量、部队状态、状态文字、文字颜色
			local state = defenceEnemyVoApi:getTroopsStatus(nil, nil, self.fleetIndexTab, k) -- 部队状态
			local leftPer = defenceEnemyVoApi:getRealPosFleetLeftPer(index) -- 部队存量
			local descStr, lbColor = defenceEnemyVoApi:getFleetStateStrByState(state)
	
			-- 进度条
			if self.proTab and self.proTab[k] then
				self.proTab[k]:setPercentage(leftPer * 100)
			end

			-- 进度条文字
			if self.proLbTab and self.proLbTab[k] then
				self.proLbTab[k]:setString(getlocal("ac_ghost_lb3", {G_keepNumber(leftPer * 100, 2)}))
			end

			-- 部队状态、文字颜色
			if 	self.descLbTab and 	self.descLbTab[k] then
				self.descLbTab[k]:setString(descStr)
				self.descLbTab[k]:setColor(lbColor)
			end

		end
	end
end

-- 保存阵型按钮
function defenceEnemySetTankTab1:initSaveBtn()
	local function save()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		PlayEffect(audioCfg.mouseClick)

		if tankVoApi:defenceEnemyIsSetFleet()==false then
			local function onConfirm()
				if self.parent and self.parent.switchSubTab then
					self.parent:switchSubTab(2,false)
				end
			end
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_cannot_set_tactical"),nil,self.layerNum+1)
			do return end
		end

    	local function saveCallback()
			-- 设置成功提示
			if self.saveFunc then
				self.saveFunc()
			end
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),28)
        end
    	local line=self.fleetIndexTab
		defenceEnemyVoApi:saveTroopsOrder(line,saveCallback)
    end
    self.saveBtn=GetButtonItem("eliteShip_goldBtn.png","eliteShip_goldBtnDown.png","eliteShip_goldBtnDown.png",save,nil,getlocal("arena_save"),G_getLS(20, 16))
    local saveMenu=CCMenu:createWithItem(self.saveBtn)
    saveMenu:setPosition(ccp(520,40))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(saveMenu,3)

	self:tick()
end

function defenceEnemySetTankTab1:tick()
	if self then

    end
end

function defenceEnemySetTankTab1:dispose()
	self.fleetIndexTab={}
    self.propertyIndexTab={}

	self.touchArr={}
    self.multTouch=false
    self.touchEnable=nil
    self.isMoved=false
    self.temSp=nil

    self.tankSpTab={}
    self.tankBgTab={}
    self.numTab={}
    self.proTab={}
	self.proLbTab={}
	self.descLbTab={}
	self.saveFunc = nil

	if self.clayer then
		self.clayer:removeFromParentAndCleanup(true)
	end
	self.clayer=nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
	end
	self.tv=nil
	self.layerNum=nil
	self.bgLayer=nil
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/worldMap/richMineAndLandForm.png")
end
