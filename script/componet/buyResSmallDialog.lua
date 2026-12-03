--加速道具小面板
buyResSmallDialog=smallDialog:new()

function buyResSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.thisW=600
	nc.thisH=700
	nc.tv = nil
	nc.dialogLayer = nil
	nc.curClkIdx=0
	return nc
end

function buyResSmallDialog:sortTb()
	local tb=G_clone(self:getCfg()[self.resType].itemTb)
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

	self.resCfg.itemTb=tb1
end

function buyResSmallDialog:getCfg()
	local resTb={
		{type="r1", itemTb={"p6322", "p21", "p26", "p32", "p2", "p3", "p4"}, icon="resourse_normal_metal.png", nameStr="metal"}, --钢铁
		{type="r2", itemTb={"p6323", "p22", "p27", "p33", "p2", "p3", "p4"}, icon="resourse_normal_oil.png", nameStr="oil"}, --铝矿
		{type="r3", itemTb={"p6324", "p23", "p28", "p34", "p2", "p3", "p4"}, icon="resourse_normal_silicon.png", nameStr="silicon"}, --钛矿
		{type="r4", itemTb={"p6325", "p24", "p29", "p35", "p2", "p3", "p4"}, icon="resourse_normal_uranium.png", nameStr="uranium"}, --石油
		{type="gold", itemTb={"p6326", "p25", "p30", "p36", "p2", "p3", "p4"}, icon="resourse_normal_gold.png", nameStr="money"},
		{type="build", itemTb={"p6890", "p6891", "p6892"}, icon="propIcon_trainUp.png"},
	}
	return resTb
end

-- resType 1铁 2铝 3钛 4石油 5稀土
function buyResSmallDialog:init(layerNum, resType, needNum, callFun)
	self.callFun=callFun

	if resType=="uranium" then
		resType=4
	elseif resType=="oil" then
		resType=2
	elseif resType=="metal" then
		resType=1
	elseif resType=="silicon" then
		resType=3
	elseif resType=="gold" or resType=="money" then
		resType=5
	elseif resType=="build" then
		resType=6
	end
	self.resType=resType

	self.resCfg=self:getCfg()[resType]
	self:sortTb()
	
	self.resCfg.needNum=needNum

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
	self.dialogLayer:addChild(self.bgLayer,1)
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
			return self:close()
		end
	end

	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-closeBtnItem:getContentSize().width-8,self.thisH-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("newUI_speed_lb2"),G_t4)
	titleLb:setPosition(ccp(self.thisW/2,self.thisH - 10 - titleLb:getContentSize().height/2))
	titleLb:setColor(G_ColorWhite)
	dialogBg:addChild(titleLb,1)

	local by=self.thisH - 50
    if resType~=6 then
		local bh=166
    	by=self.thisH - bh - 50
		local backSprie=G_addScale9Sp(dialogBg, ccp(5,by), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-10,bh), {anchorCcp=ccp(0,0), chilNum=1} )
	    local mBkg2=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
	    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal(self.resCfg.nameStr), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
	    local icon=G_addSp(backSprie, ccp(60,G_getH(backSprie)/2), self.resCfg.icon, {anchorCcp=ccp(0.5,0.5), childNum=3})

		self:showCommonContent(backSprie)
	end

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)
    
	local function tvCallBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW - 10,by-18 - 4),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(5,18))
    self.tv:setMaxDisToBottomOrTop(80)
    dialogBg:addChild(self.tv,2)

    print("fjdslfjdslfjdslfj", self:getTvLen())
    if self:getTvLen()<1 then
		G_addWrapLb(dialogBg, ccp(10, self.thisH*0.5), getlocal("make_ship_nil_tips"), 20, self.thisW-20, {anchorCcp=ccp(0, 0.5),lbType="center"})
	end

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

	return self.dialogLayer
end

function buyResSmallDialog:getTvLen()
	local len=0
	if self.resType==6 then
		for k,v in pairs(self.resCfg.itemTb) do
			local pid=self.resCfg.itemTb[k]
			local hadNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid)))
			if hadNum>0 then
				len=len+1
			end
		end
	else
		len=SizeOfTable(self.resCfg.itemTb)
	end
	return len
end

function buyResSmallDialog:eventHandler(handler,fn,idx,cel)
	local addH=0
    if G_isLongLanguage()==true then
        addH=50
    end
	if fn=="numberOfCellsInTableView" then
		return self:getTvLen()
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

		local pid=self.resCfg.itemTb[idx+1]
		local pConfig = propCfg[pid]
		local hadNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid)))
		
	    local lbName=GetTTFLabelWrap(getlocal(pConfig.name),G_t5,CCSizeMake(270,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    lbName:setAnchorPoint(ccp(0,1))
	    lbName:setPosition(120,totalH - 20)
	    backSprie:addChild(lbName)
	    
	    local lbNum=GetTTFLabel(getlocal("propOwned")..hadNum,G_t6)
	    lbNum:setAnchorPoint(ccp(0,0))
	    lbNum:setPosition(20,10)
	    backSprie:addChild(lbNum,2)

	    local iconBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
	    iconBgSp:setAnchorPoint(ccp(0.5,0.5))
        iconBgSp:setPosition(60,totalH/2 + 10)
        backSprie:addChild(iconBgSp,1)
	    
		local itemData = {p={}}
		itemData.p[pid] = 0
		local item = FormatItem(itemData)[1]
		local sprite = G_getItemIcon(item, 100)
	    sprite:setAnchorPoint(ccp(0.5,0.5))
	    sprite:setPosition(60,totalH/2 + 10)
	    backSprie:addChild(sprite,2)

	    local lbDescription=GetTTFLabelWrap(getlocal(pConfig.description),G_t6,CCSize(270, 100),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    lbDescription:setAnchorPoint(ccp(0,1))
	    lbDescription:setPosition(120,totalH-30-lbName:getContentSize().height)
	    backSprie:addChild(lbDescription,2)

	    local function callFun()
	    	if self.callFun then
            	self.callFun()
            end
	    end
	    local function callbackUseProc(fn,data)
			if base:checkServerData(data)==true then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)

				self:sortTb()
				local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                self:updateCommonContent()
                callFun()
			end
		end
		
	    if hadNum>0 then
	        local function touchUse()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	                if G_checkClickEnable()==false then
	                    do return end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
	                PlayEffect(audioCfg.mouseClick)
	                self.curClkIdx=idx+1
	                
	           		local function sureFun()
	           			socketHelper:useProc(tonumber(RemoveFirstChar(pid)),nil,callbackUseProc,nil,nil,1)
	           		end

	           		if self.resType==6 then
		           		local maxNum=base.ulimit[1]
	    				local useNum=base.ulimit[2]
	    				local curNum=pConfig.picNums
	    				if maxNum and maxNum~=curNum and maxNum>0 then
	    					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("make_ship_tips"),nil,self.layerNum+1,nil,nil,nilFun,getlocal("confirm"),getlocal("cancel"))
	    				else
	    					sureFun()
	    				end
	    			else
	    				sureFun()
	    			end
                end
            end
            
	        G_addBtn(backSprie, self.layerNum, ccp(totalW-90,45), getlocal("use"), "newUI_btn1.png", "newUI_btn1.png", touchUse, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=3, enabled=(hadNum>0), fColor=(hadNum<=0 and G_ColorRed)})
            
            
            local useNum
    		if self.resType==6 then
    			useNum=hadNum
    		else
    			local hasNum=playerVoApi:getResByType(self.resCfg.type)
				local needNum=self.resCfg.needNum-hasNum
				local minTime=pConfig.useGetResource[self.resCfg.type]
	            local needNum=math.floor(needNum/minTime)
	    		useNum=math.min(hadNum, needNum)
    		end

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
                    self.curClkIdx=-1
                    socketHelper:useProc(tonumber(RemoveFirstChar(pid)),nil,callbackUseProc,nil,nil,useNum)
                end
            end

            if self.curClkIdx==idx+1 and useNum>0 then
	            local bkgBkg=G_addSp(backSprie, ccp(totalW-90-70,45+52), "newUI_paopao.png", {anchorCcp=ccp(1,0.5), childNum=2, scale=1.2})	
	            G_addBtn(bkgBkg, self.layerNum, ccp(8,G_getH(bkgBkg)-10), "x"..useNum, "newUI_btn2.png", "newUI_btn2.png", touchUse2, {anchorCcp=ccp(0,1), childNum=4, touchNum=3, scale=0.65, fsize=30})
	        end
	    elseif resType~=6 then
	    	local  function buyFun(buyNum)
	    		local costNum=tonumber(pConfig.gemCost)*buyNum

        		local  function touchBuy()
        			self.curClkIdx=idx+1
                	socketHelper:useProc(tonumber(RemoveFirstChar(pid)),1,callbackUseProc,nil,nil,buyNum)
                end
                local function buyGems()
		            if G_checkClickEnable()==false then
		                do return end
		            end
		            vipVoApi:showRechargeDialog(self.layerNum+1)
		        end

		        if playerVo.gems<costNum then
		            local num=costNum-playerVo.gems
		            local smallD=smallDialog:new()
	                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{costNum,playerVo.gems,num}),nil,self.layerNum+1)
		        else
		            
		            local smallD=smallDialog:new()
		            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("newUI_speed_lb29",{costNum,buyNum,getlocal(pConfig.name)}),nil,self.layerNum+1)
		        end   
       		 end

       		local function clkFun()
       			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	                if G_checkClickEnable()==false then
	                    do return end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
	                PlayEffect(audioCfg.mouseClick)
					local itemData={p={}}
					itemData.p[pid]=1
					local itemTb=FormatItem(itemData,false)
					local cost = {pic="IconGold.png",num=tonumber(pConfig.gemCost)}
	                G_showSelectNumNewSDQuick(self.layerNum+1,buyFun,itemTb[1],99,cost)
					-- smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,itemTb[1],costTb,buyFun,99)
				end
       		end
            
            G_addBtn(backSprie, self.layerNum, ccp(totalW-90,50), getlocal("buyAndUse"), "newUI_btn2.png", "newUI_btn2.png", clkFun, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=3})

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

function buyResSmallDialog:showCommonContent(backSprie)
	local lb1=G_addLb(backSprie, ccp(135, 100), getlocal("newUI_speed_lb3"), G_getLS(22,20), {anchorCcp=ccp(0,0.5)})
	self.lb1=G_addLb(backSprie, ccp(135+G_getW(lb1), 100), "", G_getLS(22,20), {anchorCcp=ccp(0,0.5)})

	local lb2=G_addLb(backSprie, ccp(135, 50), getlocal("newUI_speed_lb4"), G_getLS(22,20), {anchorCcp=ccp(0,0.5)})
    self.lb2=G_addLb(backSprie, ccp(135+G_getW(lb2), 50), "", G_getLS(22,20), {anchorCcp=ccp(0,0.5)})

    self:updateCommonContent()
end

--刷新相同的内容
function buyResSmallDialog:updateCommonContent()
	if self.lb1 then
		local hasNum=playerVoApi:getResByType(self.resCfg.type)
		local needNum=self.resCfg.needNum
		local bspeed,resLimit = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(tonumber(RemoveFirstChar(self.resCfg.type)))
		self.lb1:setString(getlocal("ac_redbagback_lb3", {FormatNumber(hasNum), FormatNumber(needNum)}))
	    self.lb2:setString(getlocal("ac_redbagback_lb3", {FormatNumber(hasNum), FormatNumber(resLimit)}))
	    if hasNum<needNum then
	    	self.lb1:setColor(G_ColorRed)
		else
			self.lb1:setColor(G_ColorEquipGreen)
		end
	end
end

function buyResSmallDialog:tick()
	self:updateCommonContent()
end

function buyResSmallDialog:dispose()
	base:removeFromNeedRefresh(self)
	
	self.thisW=nil
	self.thisH=nil
	self.tv = nil
	self = nil
end