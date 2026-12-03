showRewardDialog2=smallDialog:new()

function showRewardDialog2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function showRewardDialog2:init(layerNum,dialogSize,btnStr,confirmCallback,titleTb,rdTb,titleStr,effTb,btnEnabled,noRewardTb,bgPic,bgRect,closePic,rBkg,rFontColor,botDesc,type)
	local strHeight2 = G_getLS(40,25)
	self.layerNum=layerNum

	self.isTouch=true
    self.isUseAmi=true
    self.titleTb=titleTb
    self.rdTb=rdTb
    self.noRewardTb=noRewardTb
    self.effTb=effTb
	self.btnEnabled=true
	if btnEnabled ~= nil then
		self.btnEnabled = btnEnabled
	end
	self.rBkg=rBkg and rBkg or "newUI_bkg9.png"
	self.rFontColor = rFontColor

    if self.effTb then
    	G_ap("public/yellowFlicker",1)
	    G_ap("public/purpleFlicker",1)
	    G_ap("public/blueFilcker",1)
	end

	local bgStr = "newUI_bkg2.png"
	local bgR = CCRect(260, 60, 2, 1)
	if bgPic then
		bgStr = bgPic
	end

	if bgRect then
		bgR = bgRect
	end

	self.lNum=2
	if type=="noName" then
		self.lNum=6
	end

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgStr,bgR,function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    local addH=0
    if #titleTb<1 then
    	addH=90
    else
    	addH=#titleTb*90
    end
	self.cellH=0
	for k,v in pairs(self.rdTb) do
		local itemTb
		if self.noRewardTb then
			itemTb=v
		else
			itemTb=FormatItem(v,true,true)
		end
    	local hangNum=math.ceil(SizeOfTable(itemTb)/self.lNum)
    	self.cellH=self.cellH+hangNum*100
    	-- self.cellH=self.cellH+hangNum*105
    end
    self.cellH=self.cellH+addH

	--物品列表
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-190),nil) 
    self.tv:setPosition(ccp(10,125))
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv,1)

    local function nilFunc()
    	self:close()
	end

	local closePicStr = "newUI_closeBtn.png"
	if closePic then
		closePicStr = closePic
	end

    local closeBtnItem = GetButtonItem(closePicStr,closePicStr,closePicStr,nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtn:setPosition(self.bgSize.width - 30,self.bgSize.height - 23)
    dialogBg:addChild(closeBtn)

    if titleStr then
		local titleLb=GetTTFLabelWrap(titleStr,22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    titleLb:setAnchorPoint(ccp(0.5,0.5))
		titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
		dialogBg:addChild(titleLb,2)
	end

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-200))
	dialogBg:addChild(bottomBg)

	-- 底下的一行描述
	local btnY = 65
	if botDesc and botDesc ~= "" then
		local descBotLb = G_addWrapLb(dialogBg, ccp(G_getW(dialogBg)/2, 20), botDesc, G_getLS(20,18), G_getW(dialogBg)-20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=rFontColor})
		btnY = descBotLb:getPositionY() + G_getH(descBotLb) + 36
	end

	 --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		if(confirmCallback)then
			confirmCallback()
		end
        self:close()
    end
    local str = btnStr or getlocal("confirm")
    local sureItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",sureHandler,2,str,22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5,btnY))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)
	sureItem:setEnabled(self.btnEnabled)
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:show()


	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function showRewardDialog2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local sy=self.cellH
        local oldy=sy
        for k,v in pairs(self.rdTb) do
        	sy=self:addItemTb(self.rdTb[k],cell,sy,self.titleTb[k])
        	G_addScale9Sp(cell, ccp(0,oldy), self.rBkg, CCRect(14,14,1,1), CCSizeMake(self.bgSize.width-20,oldy-sy), {anchorCcp=ccp(0,1), childNum=1} )

        	sy=sy-5
        	oldy=sy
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

function showRewardDialog2:addItemTb(itemTb,cell,sy,titleStr)
	if self.noRewardTb then
	else
		itemTb=FormatItem(itemTb,true,true)
	end
	
	if titleStr then
    	sy=sy-20
		local sp1 = G_addSp(cell, ccp(self.bgSize.width*0.5,sy), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,0.5), childNum=2})

		local titleLb = G_addWrapLb(sp1,G_getC(sp1),titleStr,G_getLS(20,18),400,{anchorCcp=ccp(0.5,0.5),lbType="center",childNum=3})
		-- local titleLb=GetTTFLabelWrap(titleStr,G_getLS(20,18))
	    -- titleLb:setAnchorPoint(ccp(0.5,0.5))
		-- titleLb:setPosition(G_getC(sp1))
		-- sp1:addChild(titleLb,3)
	end

	sy=sy-40
	if titleStr == nil then
		sy = sy + 10
	end
	local iconW = 80
    local fontSize=G_getLS(22,15)

	local addW=20
	if G_getCurChoseLanguage()=="ar" then
		addW=40
	end

    -- 检查tableview是否滑动
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k,v in pairs(itemTb) do
    	local sx=10+((k-1)%2)*290
    	if self.lNum>2 then
    		sx=10+((k-1)%self.lNum)*(iconW+10)
    	end

    	if v.type=="p" and v.id~=nil and (v.id>=446 and v.id<=450) then
            iconW = iconW + 10
        end

    	local icon = G_getItemIcon(v,iconW,true,self.layerNum+1,checkTvScroll,self.tv)
		icon:setTouchPriority(-(self.layerNum-1)*20-3)
		cell:addChild(icon,3)
		icon:setAnchorPoint(ccp(0.5,0.5))--添加机甲芯片图标时如果锚点不是0.5就会有问题
		icon:setPosition(sx + iconW/2, sy - iconW/2)
		icon:setScale(80/G_getW(icon))

		if v.type == "p" then
			G_showPropDetail2(v.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-4)
		end

		if self.effTb and self.effTb[k] then
			G_addRectFlicker2(cell,1,1,self.effTb[k],nil,ccp(sx+iconW*0.5,sy-iconW*0.5))
		end

		if self.lNum>2 then
		else
			local nameStr=v.name
			local nameLb = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			nameLb:setAnchorPoint(ccp(0,1))
			nameLb:setPosition(ccp(sx+iconW+10,sy))
			cell:addChild(nameLb,3)

			if self.rFontColor then
				nameLb:setColor(self.rFontColor)
			end

			if v.num and tonumber(v.num) and tonumber(v.num)>0 then
				local numStr=v.num
				local numLb = GetTTFLabelWrap("x"..numStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				numLb:setAnchorPoint(ccp(0,0))
				numLb:setPosition(ccp(sx+iconW+10,sy-iconW))
				cell:addChild(numLb,3)

				if self.rFontColor then
					numLb:setColor(self.rFontColor)
				end
			end
		end

		if k%self.lNum==0 then
			sy=sy-(iconW+25)
		elseif k==SizeOfTable(itemTb) then
			sy=sy-(iconW+25)
		end
    end
    return sy
end

function showRewardDialog2:dispose()
	if self.effTb then
    	G_rp("public/yellowFlicker")
	    G_rp("public/purpleFlicker")
	    G_rp("public/blueFilcker")
	end
end