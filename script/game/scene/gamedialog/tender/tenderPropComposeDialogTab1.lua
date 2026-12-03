-- 超时空补给舰 时空合成器第1页 
tenderPropComposeDialogTab1={}

function tenderPropComposeDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil
	nc.propList = {}
	nc.tvNum = 0
	nc.leftTimeTb = {}

	return nc
end

function tenderPropComposeDialogTab1:init(layerNum,parent,unlockTenderPropId)

    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self.unlockTenderPropId = unlockTenderPropId -- 哪个cell要加扫光

	self:initTableView()

	return self.bgLayer
end

function tenderPropComposeDialogTab1:initTableView()
	
	self.propList = tenderVoApi:getAppointPropList()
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
function tenderPropComposeDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.tvBgWidth,150)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellData = self.propList[idx+1]

		-- 6 新的可解锁的 5 道具足够可解锁 4 新未解锁的（isNew = 1）2 新已解锁的 1 旧的已解锁的 -100 旧的不能解锁的
		local unlockStateCode
		if cellData.unlockProp == nil then
			unlockStateCode = 1
		else
			unlockStateCode = tenderVoApi:getTenderUnlockState(cellData) -- 补给品状态
		end

		local canProduce = (unlockStateCode == 1 or unlockStateCode == 2)

		local function bgTouch()
			if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		    	if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
				PlayEffect(audioCfg.mouseClick)
				if canProduce then -- 生产

				else -- 解锁弹板
					local function unlockCallBackFunc(unlockTenderPropId)
						self.unlockTenderPropId = unlockTenderPropId
						self.propList = tenderVoApi:getAppointPropList()
						if self.tv then
							self.tv:reloadData()
						end
					end
					tenderVoApi:showPropUnlockDialog(self.layerNum+1,self,cellData, unlockCallBackFunc)
				end
			end
		end

		local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),bgTouch)
	    backSprie:setContentSize(CCSizeMake(self.tvBgWidth,146))
	    backSprie:setAnchorPoint(ccp(0.5,0.5))
	    backSprie:setTag(1000+idx)
	    backSprie:setIsSallow(false)
	    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		backSprie:setPosition(ccp(self.tvBgWidth/2,75))
	    cell:addChild(backSprie,1)

		-- 解锁的扫光
		if self.unlockTenderPropId and self.unlockTenderPropId == cellData.key then
			local startX = 0
			local startY = G_getH(backSprie)/2
			local targetX = G_getW(backSprie)
            local saoguangSp=CCSprite:createWithSpriteFrameName("tender_unlock_effSp.png")
            saoguangSp:setAnchorPoint(ccp(0, 0.5))
            saoguangSp:setPosition(ccp(startX, startY))
			saoguangSp:setScale(G_getH(backSprie)/G_getH(saoguangSp))
            backSprie:addChild(saoguangSp, 5)

			local function removeFunc()
				if saoguangSp then
					saoguangSp:removeFromParentAndCleanup(true)
				end
				self.unlockTenderPropId = nil
			end
			local bgMove = CCMoveTo:create(3, ccp(targetX, startY))
			local callFunc = CCCallFuncN:create(removeFunc)
			local acArr = CCArray:create()
			acArr:addObject(bgMove)
			acArr:addObject(callFunc)
			local seq = CCSequence:create(acArr)
			saoguangSp:runAction(seq)
		end

	    local function touchIconHandler()
	    	tenderVoApi:showAppointPropInfo(self.layerNum+1,self,cellData.key)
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
	    
	    local weightLb = GetTTFLabelWrap(getlocal("tender_prop_weight",{cellData.supWeight}),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    weightLb:setAnchorPoint(ccp(0,0.5))
	    weightLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY())
	    backSprie:addChild(weightLb)

	    local timeLb = GetTTFLabelWrap(getlocal("tender_prop_create_time",{GetTimeStr(cellData.lastTime)}),G_t11,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    timeLb:setAnchorPoint(ccp(0,0.5))
	    timeLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2+5)
		backSprie:addChild(timeLb)
		
		-- 新补给品角标
		if cellData.isNew and cellData.isNew == 1 then
			G_addSp(iconBgSp, ccp(5, G_getH(iconBgSp)), "tender_new_flag.png" , {anchorCcp=ccp(0.5, 0.5)})
		end

		-- 按钮文字
		local btnLbStr = getlocal("startProduce")
		local btnStr1, btnStr2 = "newUI_btn5.png","newUI_btn5.png"
		if canProduce == false then
			btnLbStr = getlocal("")
			btnStr1, btnStr2 = "tender_unlock_btn.png","tender_unlock_btn.png"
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
				if canProduce then -- 生产
					tenderVoApi:showPropCreateSmallDialog(self.layerNum+1,self,cellData)
				else -- 解锁弹板
					local function unlockCallBackFunc(unlockTenderPropId)
						self.unlockTenderPropId = unlockTenderPropId
						-- self.propList = tenderVoApi:getAppointPropList()
						if self.tv then
							local recordPoint=self.tv:getRecordPoint()
							self.tv:reloadData()
							self.tv:recoverToRecordPoint(recordPoint)
						end
					end
					tenderVoApi:showPropUnlockDialog(self.layerNum+1,self,cellData, unlockCallBackFunc)
				end
	    	end
	    end
	    local createItem=GetButtonItem6(btnStr1,createHandler,btnLbStr,G_getLS(22,18))
	    createItem:setAnchorPoint(ccp(0.5, 0.5))
	    createItem:setPosition(self.tvBgWidth-90, G_getH(backSprie)/2)
	    createItem:setEnabled(unlock)

	    local cellMenu=CCMenu:createWithItem(createItem)
	    cellMenu:setPosition(0,0)
	    cellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
	    backSprie:addChild(cellMenu)

		-- 按钮上的红点
		if unlockStateCode == 50 or unlockStateCode == 60 then
			G_addSp(createItem, ccp(G_getW(createItem), G_getH(createItem)), "newNumBg.png" , {anchorCcp=ccp(0.5, 0.5)})
		end

		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function tenderPropComposeDialogTab1:tick()
	if self.leftTimeTb and self.propList then
		for k,v in pairs(self.leftTimeTb) do
			local data = self.propList[k]
			if data and data.acEndTime and data.acEndTime>base.serverTime then
				v:setString(getlocal("acCD")..":"..GetTimeStr(data.acEndTime-base.serverTime))
			end
		end
	end
end

function tenderPropComposeDialogTab1:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.unlockTenderPropId = nil
	self.tv = nil
	self.propList = nil
	self.tvNum = nil
	self.leftTimeTb = nil

	self = nil
end