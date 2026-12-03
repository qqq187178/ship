-- 补给品第1页 
tenderPropDialogTab1={}

function tenderPropDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil
	nc.propList = {}
	nc.tvNum = 0
	nc.leftTimeTb = {}

	return nc
end

function tenderPropDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

	return self.bgLayer
end

function tenderPropDialogTab1:initTableView()
	
	self.propList = tenderVoApi:getCanCreatePropList()
	self.tvNum = SizeOfTable(self.propList)

	if self.tv==nil then
		self.tvBgWidth = G_VisibleSizeWidth-50
		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-200),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
		self.tv:setPosition(ccp(25,25))
		self.bgLayer:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(80)
	else
		self.leftTimeTb = {}
		self.tv:reloadData()
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tenderPropDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.tvBgWidth,150)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellData = self.propList[idx+1]

		local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
	    backSprie:setContentSize(CCSizeMake(self.tvBgWidth,146))
	    backSprie:setAnchorPoint(ccp(0.5,0.5))
	    backSprie:setTag(1000+idx)
	    backSprie:setIsSallow(false)
	    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		backSprie:setPosition(ccp(self.tvBgWidth/2,75))
	    cell:addChild(backSprie,1)

	    local function touchIconHandler()
	    	tenderVoApi:showPropCreateDisplayDialog(self.layerNum+1,cellData.key)
	    end
	    local iconSp = LuaCCSprite:createWithSpriteFrameName(cellData.icon,touchIconHandler)
	    iconSp:setAnchorPoint(ccp(0,0.5))
	    iconSp:setPosition(15,backSprie:getContentSize().height/2)
	    iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
	    backSprie:addChild(iconSp,2)

	    local iconBgSp = CCSprite:createWithSpriteFrameName(cellData.iconbg)
        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY())
        backSprie:addChild(iconBgSp,1)

	    local nameLb = GetTTFLabelWrap(getlocal(cellData.name),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    nameLb:setAnchorPoint(ccp(0,0.5))
	    nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY()+iconSp:getContentSize().height/2-5)
	    nameLb:setColor(G_tenderPropColor[cellData.color] or G_ColorWhite)
	    backSprie:addChild(nameLb)

	    local unlock = true
	    if cellData.unlockNeed and tenderVoApi:getUpgradeLv()<cellData.unlockNeed then
	    	local unlockLb = GetTTFLabelWrap(getlocal("tender_prop_unlock",{cellData.unlockNeed}),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		    unlockLb:setAnchorPoint(ccp(0,0.5))
		    unlockLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2+25)
		    unlockLb:setColor(G_ColorRed)
		    backSprie:addChild(unlockLb)

		    unlock = false
		else
		    local weightLb = GetTTFLabelWrap(getlocal("tender_prop_weight",{cellData.supWeight}),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		    weightLb:setAnchorPoint(ccp(0,0.5))
		    weightLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY())
		    backSprie:addChild(weightLb)

		    local timeLb = GetTTFLabelWrap(getlocal("tender_prop_create_time",{GetTimeStr(cellData.lastTime)}),G_t11,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		    timeLb:setAnchorPoint(ccp(0,0.5))
		    timeLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2+5)
		    backSprie:addChild(timeLb)
			
			if cellData.composeType==11 and cellData.acEndTime and cellData.acEndTime>base.serverTime then
				local leftTimeLb = GetTTFLabelWrap(getlocal("acCD")..":"..GetTimeStr(cellData.acEndTime-base.serverTime),G_t11,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
			    leftTimeLb:setAnchorPoint(ccp(1,0.5))
			    leftTimeLb:setPosition(self.tvBgWidth-15,nameLb:getPositionY())
			    backSprie:addChild(leftTimeLb)
			    self.leftTimeTb[idx+1] = leftTimeLb
			end
		end

		local function createHandler()
			if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		    	if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
		    	PlayEffect(audioCfg.mouseClick)
		    	tenderVoApi:showPropCreateSmallDialog(self.layerNum+1,self,cellData)
	    	end
	    end
	    local createItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",createHandler,nil,getlocal("startProduce"),26)
	    createItem:setAnchorPoint(ccp(1,0.5))
	    createItem:setScale(0.75)
	    createItem:setPosition(self.tvBgWidth-15,45)
	    createItem:setEnabled(unlock)

	    local cellMenu=CCMenu:createWithItem(createItem)
	    cellMenu:setPosition(0,0)
	    cellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
	    backSprie:addChild(cellMenu)

		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function tenderPropDialogTab1:tick()
	if self.leftTimeTb and self.propList then
		for k,v in pairs(self.leftTimeTb) do
			local data = self.propList[k]
			if data and data.acEndTime and data.acEndTime>base.serverTime then
				v:setString(getlocal("acCD")..":"..GetTimeStr(data.acEndTime-base.serverTime))
			end
		end
	end
end

function tenderPropDialogTab1:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.tv = nil
	self.propList = nil
	self.tvNum = nil
	self.leftTimeTb = nil

	self = nil
end