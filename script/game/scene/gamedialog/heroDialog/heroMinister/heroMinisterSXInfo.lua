heroMinisterSXInfo=smallDialog:new()

function heroMinisterSXInfo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function heroMinisterSXInfo:init(layerNum,heroMinisterVo)
	local strHeight2 = G_getLS(40,25)
	self.layerNum=layerNum

	self.isTouch=true
    self.isUseAmi=true

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgSize=CCSizeMake(600, 800)
    self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	self.heroMinisterVo=heroMinisterVo

	local function closeFun()
		self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    local titleLb=GetTTFLabelWrap(getlocal("heroMiniSter_lb30"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

	local function nilFunc()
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
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:show()

    self.tvW=self.bgSize.width
    self.tvH=self:getH()
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(self.bgLayer, ccp(0,5), self.layerNum+1, CCSizeMake(self.tvW, self.bgSize.height-60), callFun, callFun2, self.tvH, 1)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function heroMinisterSXInfo:getH()
	local needH=10
	local vo=self.heroMinisterVo
	for k,v in pairs(vo.sxTb) do
	    needH=needH+26
	    local descTb=heroMinisterVoApi:getBuildDesc(k, vo)
	    for k,v in pairs(descTb) do
	    	local lb=GetTTFLabelWrap(v[1].." "..v[2],G_getLS(22,16),CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    	needH=needH+G_getH(lb)+8
	    end
	    needH=needH+30
    end
	return needH+180
end

function heroMinisterSXInfo:tvHandler(cell,idx,cellH)
	local colorTb={G_ColorRedFlower, G_ColorYellow2, G_ColorEquipGreen}
	local sy=cellH-10
	local vo=self.heroMinisterVo
	for k,v in pairs(vo.sxTb) do
	    if k>1 then
	    	G_addScale9Sp(cell, ccp(self.tvW*0.5, sy+16), "minister_line.png", CCRect(1, 1, 1, 1), CCSizeMake(580,2), {anchorCcp=ccp(0.5,0)} )
	    end
	    sy=sy-12

		local bkgW=self.bgSize.width
		local nameStr=getlocal("heroMiniSter_property_"..k).."  "..v
	    local nameLb=G_addWrapLb(cell, ccp(10, sy), nameStr, G_getLS(22,16), bkgW-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=colorTb[k]})
	    sy=sy-16

	    local descTb=heroMinisterVoApi:getBuildDesc(k, vo)
	    for k,v in pairs(descTb) do
	    	local lb=G_addWrapLb(cell, ccp(220, sy), v[1], G_getLS(22,16), 150, {anchorCcp=ccp(1,1), fColor=G_ColorYellowPro})
	    	local lb2=G_addWrapLb(cell, ccp(230, sy), v[2], G_getLS(22,16), 335, {anchorCcp=ccp(0,1), lbType="left"})
	    	-- local lb=G_addWrapLb(cell, ccp(20, sy), v[1].." "..v[2], G_getLS(22,16), self.bgSize.width-40, {anchorCcp=ccp(0,1)})
	    	sy=sy-math.max(G_getH(lb), G_getH(lb2))-8
	    end
	    sy=sy-30
    end
end

function heroMinisterSXInfo:dispose()
end