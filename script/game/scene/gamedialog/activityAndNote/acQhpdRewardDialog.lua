acQhpdRewardDialog=newSmallDialog:new()

function acQhpdRewardDialog:new(confirmCallback)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.confirmCallback = confirmCallback
	return nc
end

function acQhpdRewardDialog:initOtherParams(params)
	if params.titleTb then
		self.titleTb=params.titleTb
	end

	if params.rdTb then
		self.rdTb=params.rdTb
	end

	if params.boxTag then
		self.tag = params.boxTag
	end
end

function acQhpdRewardDialog:initContent()
	local tvY = 125
	local tvH = self.dialogHeight-tvY-50-10

    local addH=0
    if #self.titleTb<1 then
    	addH=30
    end
	self.cellH=0
	for k,v in pairs(self.rdTb) do
		local itemTb=FormatItem(v,true,true)
    	local hangNum=math.ceil(SizeOfTable(itemTb)/2)
    	self.cellH=self.cellH+hangNum*90+90
    end

	--物品列表
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20+addH,self.bgLayer:getContentSize().height-190),nil) 
    self.tv:setPosition(ccp(10+10,tvY))
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv,2)

	-- 道具背景
	G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY-5), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15,tvH+10), {anchorCcp=ccp(0.5,0), chilNum=1} )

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
		if(self.confirmCallback)then
			self.confirmCallback(self.tag)
		end
        self:close()
    end
    local str = getlocal("confirm")
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,str,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(self.dialogWidth*0.25,65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    self.bgLayer:addChild(sureMenu, 2)

    
    local function sureHandler()
        self:close()
    end
    local str = getlocal("cancel")
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,str,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(self.dialogWidth*0.75,65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    self.bgLayer:addChild(sureMenu, 2)

end

function acQhpdRewardDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local sy=self.cellH
        for k,v in pairs(self.rdTb) do
        	sy=self:addItemTb(self.rdTb[k],cell,sy,self.titleTb[k])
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

function acQhpdRewardDialog:addItemTb(itemTb,cell,sy,titleStr)
	itemTb=FormatItem(itemTb,true,true)

	if titleStr then
		sy=sy-40
		local sp1 = G_addSp(cell, ccp(self.bgSize.width*0.5,sy), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
    	sp1:setScaleX(self.bgSize.width/sp1:getContentSize().width)

		local titleLb=GetTTFLabelWrap(titleStr,22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    titleLb:setAnchorPoint(ccp(0,0.5))
		-- titleLb:setColor(G_ColorYellowPro)
		titleLb:setPosition(10,sy)
		cell:addChild(titleLb,2)
	end

	sy=sy-40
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

    	if v.type=="p" and v.id~=nil and (v.id>=446 and v.id<=450) then
            iconW = iconW + 10
        end

    	local icon = G_getItemIcon(v,iconW,true,self.layerNum+1,checkTvScroll,self.tv)
		icon:setTouchPriority(-(self.layerNum-1)*20-3)
		cell:addChild(icon)
		icon:setAnchorPoint(ccp(0,1))
		icon:setPosition(sx, sy)

		if v.type == "p" then
			G_showPropDetail2(v.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-4)
		end

		local nameStr=v.name
		local nameLb = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		nameLb:setAnchorPoint(ccp(0,1))
		nameLb:setPosition(ccp(sx+iconW+10,sy))
		cell:addChild(nameLb,1)

		local numStr=v.num
		local numLb = GetTTFLabelWrap("x"..numStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		numLb:setAnchorPoint(ccp(0,0))
		numLb:setPosition(ccp(sx+iconW+10,sy-iconW))
		cell:addChild(numLb,1)

		if k%2==0 then
			sy=sy-(iconW+10)
		elseif k==SizeOfTable(itemTb) then
			sy=sy-(iconW+10)
		end
    end
    return sy
end

function acQhpdRewardDialog:dispose()
end