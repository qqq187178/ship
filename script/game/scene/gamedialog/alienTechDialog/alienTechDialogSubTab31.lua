alienTechDialogSubTab31={}
function alienTechDialogSubTab31:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function alienTechDialogSubTab31:init(layerNum)
	self.layerNum=layerNum
	self.bgLayer=CCLayer:create()
	self:initTableView()
	base:addNeedRefresh(self)
	return self.bgLayer
end

function alienTechDialogSubTab31:initTableView()
	local function callBack(...)
		return self:eventHandler3(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-190),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(25,35)
	self.bgLayer:addChild(self.tv,1)
	self.tv:setMaxDisToBottomOrTop(100)
end

function alienTechDialogSubTab31:eventHandler3(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local resourceCfg=alienTechCfg.resource
		return SizeOfTable(resourceCfg)
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
    	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			self.cellHight =280
		else
			self.cellHight =180
		end
		tmpSize=CCSizeMake(G_VisibleSizeWidth-30,self.cellHight)
		return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20,20,10,10),function ()end)
		backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHight-5))
		backSprie:ignoreAnchorPointForPosition(false)
		backSprie:setAnchorPoint(ccp(0,0))
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(ccp(5,0))

		local yPosOffset = 0
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			yPosOffset = 50
		end

		local resourceCfg=alienTechCfg.resource
		local rid="r"..(idx+1)
		if (idx+1)>=3 then
			rid="r"..(idx+2)
		end
		local cfg=resourceCfg[rid]
		local iconStr=cfg.icon
		local nameStr=cfg.name
		local descStr=cfg.desc
		local num=alienTechVoApi:getAlienResByType(rid) or 0

		local icon=CCSprite:createWithSpriteFrameName(iconStr)
		icon:setScale(100/icon:getContentSize().height)
		icon:setAnchorPoint(ccp(0.5,0))
		icon:setPosition(ccp(95,50+yPosOffset))
		backSprie:addChild(icon)

        --优化，异星资源显示不再四舍五入
        num=math.floor(num)
	    local numLength = string.len(num)
	    local num2 = math.ceil(numLength/3) 
	    local showNum
	    local startIndex,endIndex
	    for i=1,num2 do
		    endIndex = numLength-(num2-i) * 3
		    if i == 1 then
		    	startIndex = 1
		    else
		    	startIndex = endIndex - 2
		    end

		    if showNum then
			    showNum = showNum .. ","..string.sub(num, startIndex, endIndex)
			else
				showNum = string.sub(num, startIndex, endIndex)
			end
	    end

		local numLb=GetTTFLabel(getlocal("propInfoNum",{showNum}),G_t11)--FormatNumber(num)
		numLb:setAnchorPoint(ccp(0,0))
		numLb:setPosition(ccp(20,10+yPosOffset))
		backSprie:addChild(numLb)
		cell:addChild(backSprie,1)

		local nameLb=GetTTFLabel(getlocal(nameStr),G_t4)
		nameLb:setAnchorPoint(ccp(0,1))
		nameLb:setPosition(ccp(200,backSprie:getContentSize().height-10-10-yPosOffset))
		nameLb:setColor(G_ColorGreen)
		backSprie:addChild(nameLb)

		local sf = 23
    	if G_getCurChoseLanguage()=="in" then
			sf=20
		end
		local descLb=GetTTFLabelWrap(getlocal(descStr),G_t6,CCSizeMake(G_VisibleSizeWidth-70-203,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		descLb:setAnchorPoint(ccp(0,1))
		descLb:setPosition(ccp(200,backSprie:getContentSize().height-40-10-yPosOffset))
		backSprie:addChild(descLb)
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function alienTechDialogSubTab31:tick()
	if alienTechVoApi:getResFlag()==0 then
		if self.tv then
			self.tv:reloadData()
		end
		alienTechVoApi:setResFlag(1)
	end
end

function alienTechDialogSubTab31:dispose()
	base:removeFromNeedRefresh(self)
	self.bgLayer:removeFromParentAndCleanup(true)
	self.tv=nil
	self.layerNum=nil
	self.bgLayer=nil
end