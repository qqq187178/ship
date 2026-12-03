alienTechDialogSubTab32={}
function alienTechDialogSubTab32:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.fData=nil
	self.sendAllBtn=nil
	self.acceptAllBtn=nil
	self.parent = nil
	require "luascript/script/game/gamemodel/friends/friendMailVoApi"
	return nc
end

function alienTechDialogSubTab32:init(layerNum,parent)
	self.layerNum=layerNum
	self.parent = parent
	self.bgLayer=CCLayer:create()
	-- if allianceVoApi:isHasAlliance()==true then
		-- self:refreshData()
	-- else
	-- 	self:initNoAlliance()
	-- end
	self:initTableView()
	return self.bgLayer
end

function alienTechDialogSubTab32:refreshData()
	local function callback()
		if G_checkCanRrefreshAfterRequest(self) then
			self:initTableView()
		end
	end
	alienTechVoApi:initFriend(callback)
end

function alienTechDialogSubTab32:initNoAlliance()
	local lb=GetTTFLabel(getlocal("backstage4005"),G_t5)
	-- lb:setColor(G_ColorGray)
	lb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
	self.bgLayer:addChild(lb)
end

function alienTechDialogSubTab32:initFData()
	self.fData = alienTechVoApi:getFriendData()
end

function alienTechDialogSubTab32:initTableView()
	self:initFData()
	base:addNeedRefresh(self)
	local function onRefresh(event,data)
		self:initFData()
		-- local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		-- if SizeOfTable(self.fData)==1 then
		-- else
		-- 	self.tv:recoverToRecordPoint(recordPoint)
		-- end
	end
	self.refreshListener=onRefresh
	eventDispatcher:addEventListener("alien.gift.refresh",self.refreshListener)
	self.cellHeight =100
	self.tvWidth=G_VisibleSizeWidth - 40

	local titleName=GetTTFLabel(getlocal("RankScene_name"),G_t4)
	-- titleName:setColor(G_ColorGreen)
	titleName:setPosition(ccp(self.tvWidth/8 + 20,G_VisibleSizeHeight - 165))
	self.bgLayer:addChild(titleName)
	local titleLv=GetTTFLabel(getlocal("RankScene_level"),G_t4)
	-- titleLv:setColor(G_ColorGreen)
	titleLv:setPosition(ccp(self.tvWidth*3/8 + 20,G_VisibleSizeHeight - 165))
	self.bgLayer:addChild(titleLv)
	local titleOperate=GetTTFLabel(getlocal("alliance_list_scene_operator"),G_t4)
	-- titleOperate:setColor(G_ColorGreen)
	titleOperate:setPosition(ccp(self.tvWidth*3/4 + 20,G_VisibleSizeHeight - 165))
	self.bgLayer:addChild(titleOperate)

	local lineSP = CCSprite:createWithSpriteFrameName("LineEntity.png")
	lineSP:setAnchorPoint(ccp(0.5,0.5))
	lineSP:setScaleX(self.tvWidth/lineSP:getContentSize().width)
	lineSP:setPosition(ccp(self.tvWidth/2 + 20,G_VisibleSizeHeight - 187))
	self.bgLayer:addChild(lineSP,2)

	local function callback(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callback)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,G_VisibleSizeHeight - 340),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(ccp(20,150))
	self.bgLayer:addChild(self.tv,1)
	self.tv:setMaxDisToBottomOrTop(100)

	self.acceptNumLb=GetTTFLabel(getlocal("alien_tech_todayHasAccept",{SizeOfTable(alienTechVoApi:getGiftAccept()),alienTechCfg.rewardlimit}),G_t11)
	self.acceptNumLb:setPosition(ccp(G_VisibleSizeWidth/2,125))
	self.bgLayer:addChild(self.acceptNumLb)

	local function onSendAll()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

		self:sendAll()
	end
	self.sendAllBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onSendAll,nil,getlocal("alien_tech_sendAll"),G_t8)
	local sendAllMenu=CCMenu:createWithItem(self.sendAllBtn)
	sendAllMenu:setPosition(ccp(200,70))
	sendAllMenu:setTouchPriority((-(self.layerNum-1)*20-2))
	self.bgLayer:addChild(sendAllMenu)

	local function onAcceptAll()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

		self:acceptAll()
	end
	self.acceptAllBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onAcceptAll,nil,getlocal("alien_tech_acceptAll"),G_t8)
	local acceptAllMenu=CCMenu:createWithItem(self.acceptAllBtn)
	acceptAllMenu:setPosition(ccp(400,70))
	acceptAllMenu:setTouchPriority((-(self.layerNum-1)*20-2))
	self.bgLayer:addChild(acceptAllMenu)

	if self.sendAllBtn then
		local uidTb=alienTechVoApi:sendAllUidTb()
		if uidTb and SizeOfTable(uidTb)>0 then
			self.sendAllBtn:setEnabled(true)
		else
			self.sendAllBtn:setEnabled(false)
		end
	end
	if self.acceptAllBtn then
		local uidTb=alienTechVoApi:acceptAllUidTb()
		if alienTechVoApi:isAcceptNumMax()==false and uidTb and SizeOfTable(uidTb)>0 then
			self.acceptAllBtn:setEnabled(true)
		else
			self.acceptAllBtn:setEnabled(false)
		end
	end

	local function showInfo()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

		local tabStr={"\n",getlocal("alien_tech_giftInfo3"),"\n",getlocal("alien_tech_giftInfo2"),"\n",getlocal("alien_tech_giftInfo1"),"\n"}
		local tabColor={nil,G_ColorYellowPro,nil,G_ColorYellowPro,nil,G_ColorYellowPro,nil}
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
		sceneGame:addChild(dialog,self.layerNum+1) 
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
	infoItem:setScale(0.9)
	local infoBtn = CCMenu:createWithItem(infoItem)
	infoBtn:setPosition(ccp(550,70))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(infoBtn)
end

function alienTechDialogSubTab32:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num = SizeOfTable(self.fData)
		num = num>100 and 100 or num
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(G_VisibleSizeWidth-30,self.cellHeight)
		return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local friendData=self.fData[idx+1]

		local nameFontSize = 25
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			nameFontSize = 22
		end
		local nameStr = G_getShowNameForGm(friendData.uid,friendData.name or friendData.nickname)
		local nameLb = GetTTFLabelWrap(nameStr,G_t6,CCSizeMake(185,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		nameLb:setAnchorPoint(ccp(0,0.5))
		nameLb:setPosition(10,self.cellHeight/2)
		cell:addChild(nameLb)

		local lvLb = GetTTFLabel(friendData.level,G_t6)
		lvLb:setPosition(self.tvWidth*3/8,self.cellHeight/2)
		cell:addChild(lvLb)

		local posX1=369
		if(alienTechVoApi:checkHasSend(friendData.uid)==true)then
			local sendLb=GetTTFLabel(getlocal("alien_tech_alreadySend"),G_t6)
			sendLb:setPosition(ccp(posX1,self.cellHeight/2))
			cell:addChild(sendLb)
		else
			local function onSend(tag,object)
				if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					if G_checkClickEnable()==false then
			            do
			                return
			            end
			        else
			            base.setWaitTime=G_getCurDeviceMillTime()
			        end
			        PlayEffect(audioCfg.mouseClick)

					self:send(tag)
				end
			end
			local sendItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onSend,idx+1,getlocal("alien_tech_send"),G_t8)
			sendItem:setScale(0.8)
			if friendData.noSend==true then
				sendItem:setEnabled(false)
			end
			local sendBtn=CCMenu:createWithItem(sendItem)
			sendBtn:setPosition(ccp(posX1,self.cellHeight/2))
			sendBtn:setTouchPriority((-(self.layerNum-1)*20-2))
			cell:addChild(sendBtn)
		end


		local posX2=531
		if(alienTechVoApi:checkHasAccept(friendData.uid)==true)then
			local acceptLb=GetTTFLabel(getlocal("alien_tech_alreadyAccept"),G_t6)
			acceptLb:setPosition(ccp(posX2,self.cellHeight/2))
			cell:addChild(acceptLb)
		else
			local function onAccept(tag,object)
				if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					if G_checkClickEnable()==false then
			            do
			                return
			            end
			        else
			            base.setWaitTime=G_getCurDeviceMillTime()
			        end
			        PlayEffect(audioCfg.mouseClick)

					self:accept(tag)
				end
			end
			local acceptItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onAccept,idx+1,getlocal("daily_scene_get"),G_t8)
			-- 已经赠送过礼物，或者玩家今天赠送次数达到上限，或者是非好友，则不能赠送
			if(alienTechVoApi:checkHasGift(friendData.uid)==false) or (alienTechVoApi:isAcceptNumMax()==true) then
				acceptItem:setEnabled(false)
			end
			acceptItem:setScale(0.8)
			local acceptBtn=CCMenu:createWithItem(acceptItem)
			acceptBtn:setPosition(ccp(posX2-5,self.cellHeight/2))
			acceptBtn:setTouchPriority((-(self.layerNum-1)*20-2))
			cell:addChild(acceptBtn)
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

function alienTechDialogSubTab32:sendAll()
	local function callback()
		self:refresh()
	end
	alienTechVoApi:sendAllGift(callback)
end

function alienTechDialogSubTab32:send(index)
	local function callback()
		self:refresh()
	end
	local uid=self.fData[index].uid
	alienTechVoApi:sendGift(uid,callback)
end

function alienTechDialogSubTab32:acceptAll()
	local function callback(rewardStr)
		if rewardStr and rewardStr~="" then
			local layerNum = self.layerNum+1
			smallDialog:showTableViewSure("PanelHeaderPopup.png",CCSizeMake(600,600),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),rewardStr,true,layerNum,nil,true)
		end
		self:refresh()
	end
	alienTechVoApi:acceptAllGift(callback)
end

function alienTechDialogSubTab32:accept(index)
	local function callback()
		self:refresh()
	end
	local uid=self.fData[index].uid
	alienTechVoApi:acceptGift(uid,callback)
end

function alienTechDialogSubTab32:tick()
	if(alienTechVoApi:checkGiftExpired())then
		local function callback()
			self:refresh()
		end
		alienTechVoApi:initFriend(callback)
	end
end

function alienTechDialogSubTab32:refresh()
	if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
	self:initFData()
	-- local recordPoint=self.tv:getRecordPoint()
	self.tv:reloadData()
	-- self.tv:recoverToRecordPoint(recordPoint)
	if self.sendAllBtn then
		local uidTb=alienTechVoApi:sendAllUidTb()
		if uidTb and SizeOfTable(uidTb)>0 then
			self.sendAllBtn:setEnabled(true)
		else
			self.sendAllBtn:setEnabled(false)
		end
	end
	if self.acceptAllBtn then
		local uidTb=alienTechVoApi:acceptAllUidTb()
		if alienTechVoApi:isAcceptNumMax()==false and uidTb and SizeOfTable(uidTb)>0 then
			self.acceptAllBtn:setEnabled(true)
		else
			self.acceptAllBtn:setEnabled(false)
		end
	end
	self.acceptNumLb:setString(getlocal("alien_tech_todayHasAccept",{SizeOfTable(alienTechVoApi:getGiftAccept()),alienTechCfg.rewardlimit}))
	if self.parent and self.parent.refreshTabNumIcon then
		self.parent:refreshTabNumIcon()
	end
end

function alienTechDialogSubTab32:dispose()
	self.fData={}
	self.sendAllBtn=nil
	self.acceptAllBtn=nil
	self.parent = nil
	self.bgLayer:removeFromParentAndCleanup(true)
	eventDispatcher:removeEventListener("alien.gift.refresh",self.refreshListener)
	base:removeFromNeedRefresh(self)
end