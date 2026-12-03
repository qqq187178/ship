chatDialogNewTab2={}

function chatDialogNewTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.tableCell1={}
    self.layerNum=nil
	self.selectedTabIndex=0
	self.chatDialog=nil
	self.cellBgTab={}
	self.cellBgTab2={}
    self.isFirst=true
    self.waitTransCount=0
    self.waitTipTb = {}--等待服务器确认发出的图标
    self.eventListener = nil
    self.sId=0 --选择的聊天对象
    self.sName="" --
    self.sNameLb=nil
    return nc
end

-- 是否在聊天界面
function chatDialogNewTab2:isChat()
	return self.sId~=0
end

function chatDialogNewTab2:init(layerNum,selectedTabIndex,chatDialog)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.selectedTabIndex=selectedTabIndex
	self.chatDialog=chatDialog

	local function eventListener(event,rType)
		print("refreshUI: ", rType,self.selectedTabIndex + 1)
		if rType == self.selectedTabIndex + 1 and self.tv and self.tv:getIsScrolled()==false then--rType  刷新类型
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
        end
    end
    self.eventListener=eventListener
    eventDispatcher:addEventListener("chatDialog.refreshUI",eventListener)

    self:initTableView()
    
    return self.bgLayer
end

--设置对话框里的tableView
function chatDialogNewTab2:initTableView()
	local function quitFun()
    	self.sId=0
    	self.topBkg:setPosition(ccp(9999, G_SH-80))
    	self:refreshJustTv()
    end
    self.topBkg=G_addScale9Sp(self.bgLayer, ccp(0, G_SH-80), "chat_bkg6.png", CCRect(30,30,1,1), CCSizeMake(G_SW,60), {anchorCcp=ccp(0,1), childNum=88, callFun=quitFun, layerNum=self.layerNum+1} )
    self.sNameLb=G_addLb(self.topBkg, ccp(G_getW(self.topBkg)*0.5, G_getH(self.topBkg)*0.5), self.sName, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorYellow})
    G_addSp(self.topBkg, ccp(0, 0), "chat_btn7.png", { anchorCcp=ccp(0,0)})
    self.topBkg:setPosition(ccp(9999, G_SH-80))

    local function callBack(...)
    	return self:eventHandlerNew(...)
    end
	local hSpace=65
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-15,self.bgLayer:getContentSize().height-248-hSpace),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,88+hSpace+60))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function chatDialogNewTab2:eventHandlerNew(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self:isChat()==true then
			local msgNum=chatVoApi:getChatNum(self.selectedTabIndex+1, nil, self.sId)
			if msgNum<=0 then
				do return end
			end
			return msgNum
		else
			local len=SizeOfTable(chatVoApi:getChatTab2List())
			return len
		end
	elseif fn=="tableCellSizeForIndex" then
		if self:isChat()==true then
			local chatVo=chatVoApi:getChatVo(idx+1,self.selectedTabIndex+1, nil, self.sId)
			if chatVo==nil then
				do return end
			end
			local msgData=chatVo.msgData
			local height=msgData.height
			local addH=0
			if idx==0 then
				addH=60
			end
			if chatVo.contentType ==  3 then
	            tmpSize=CCSizeMake(G_VisibleSizeWidth-20,height+10+10+45+addH)
	        else
				tmpSize=CCSizeMake(G_VisibleSizeWidth-20,height+10+32+45+addH)--10聊天内容框下面预留的空隙,32时间文字所占高度,45名称最上面预留的空隙
			end
			return  tmpSize
		else
			return CCSizeMake(G_SW-20, 125)
		end
	elseif fn=="tableCellAtIndex" then
		if self:isChat()==true then
			return chatVoApi2:eventHandler(idx, self.selectedTabIndex+1, self, self.sId)
		else
			local cell=CCTableViewCell:new()
            cell:autorelease()
			self:initChatList(cell, idx, cellH)
			return cell
		end
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

function chatDialogNewTab2:initChatList(cell,idx,cellH)
	local voTb=chatVoApi:getChatTab2List()
	local chatVo=nil
	local sid=0
	local len=0
	for k,v in pairs(voTb) do
		if len==idx then
			sid=k
			chatVo=v[SizeOfTable(v)]
			break
		else
			len=len+1
		end
	end

	if chatVo==nil then
		return
	end

	local msgStr=chatVo.params.message
	local timeStr=G_chatTime(chatVo.params.ts,true)
	-- 如果拿到的是自己信息，那么找一个不是自己的，用来显示对方头像等信息
	if chatVo.sender==playerVoApi:getUid() then
		local rid,rvo=chatVoApi:getReciverIdByName(chatVo.reciverName)
		chatVo=rvo or chatVo
	else
		if chatVo.isNew then
		 	G_addSp(cell, ccp(G_SW-60, 100), "IconTip.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
		end
	end

	local function clkFun()
		self.sId=sid
		self.sName=chatVo.senderName

		chatVo.isNew=nil
		self:refreshJustTv()

		local sendId=string.sub(self.sId, 2)
		self.chatDialog:changeReciver(self.sName,sendId)
		if self.topBkg then
			self.topBkg:setPosition(ccp(0, G_SH-80))
			self.sNameLb:setString(self.sName)
		end
	end
	local bkgSp=G_addScale9Sp(cell, ccp(0 , 5), "chat_bkg5.png", CCRect(50, 50, 1, 1), CCSizeMake(G_SW-40, 120), {anchorCcp=ccp(0,0), tag=idx, callFun=clkFun, layerNum=self.layerNum, touchNum=2} )
	local cellW=G_getW(bkgSp)
	local cellH=G_getH(bkgSp)

	if chatVo then	--普通聊天和战报
		local params=chatVo.params

		-- 军团名称
		local allianceName
		if params then
			if params.allianceName then
				allianceName = params.allianceName
			elseif params.aName and params.aName~="" then
				allianceName = params.aName
			end
		end

		local nameStr=chatVo.senderName
		if nameStr and allianceName then
			nameStr="["..allianceName.."] "..nameStr
		end
		local nameLb=G_addLb(bkgSp, ccp(110,cellH-10), nameStr, G_getLS(18,16), {fColor=G_ColorEquipBlue, anchorCcp=ccp(0,1)})

		local iconsX=G_getPx(nameLb)+G_getW(nameLb)+16
		local iconsY=G_getPy(nameLb)-12
		--军衔
		local rankSp=nil
		local spScale=0.6
		local showRank=chatVoApi:isShowRank(params.rank)
		if showRank==true then
			local pic=playerVoApi:getRankIconName(params.rank)
			if pic then
				rankSp=CCSprite:createWithSpriteFrameName(pic)
				if rankSp then
	                rankSp:setScale(spScale)
	                bkgSp:addChild(rankSp,2)
	                rankSp:setPosition(iconsX,iconsY)
	                iconsX = iconsX + G_getW(rankSp)*spScale
	            end
            end
		end

		--军团职位
		local allianceRole
		if chatVo.subType == 3 and params and params.allianceRole then
			allianceRole = tonumber(params.allianceRole)
		end
		--军团职位图标
        if allianceRole then
			local rolePic,roleSp
			if allianceRole==0 then
	            rolePic = "soldierIcon.png"
	        elseif allianceRole==1 then
	            rolePic = "deputyHead.png"
	        elseif allianceRole==2 then
	            rolePic = "positiveHead.png"
	        end
	        if rolePic then
	        	roleSp = CCSprite:createWithSpriteFrameName(rolePic)
	        	roleSp:setAnchorPoint(ccp(0.5,0.5))
	        	bkgSp:addChild(roleSp,2)
	        	roleSp:setPosition(iconsX,iconsY)
	        	iconsX = iconsX + G_getW(roleSp)
	        end
	    end

		G_addLb(bkgSp, ccp(cellW-10,10), timeStr, 18, {color=G_ColorEquipBlue, anchorCcp=ccp(1,0)})

		-- content
		G_addWrapLb(bkgSp, ccp(120, 50), msgStr, G_getLS(20,16), 380, {fColor=G_ColorPurple, anchorCcp=ccp(0,0.5)})

		local typeSp
	    if params.pic ~= nil and params.pic ~= "" then
			local pic = params.pic
	        if isUser then
	            pic = playerVoApi:getPic()
			end
			-- typeSp = playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
			typeSp = playerVoApi:getPlayerPhotoSpGroup(pic,params.pic2,nil,nil,chatVo.sender,nil)
		end
		
		if typeSp == nil then
			typeSp = CCSprite:createWithSpriteFrameName("chatBtnFriend.png")
		end

		local typeScale=100/typeSp:getContentSize().width
		typeSp:setAnchorPoint(ccp(0,1))
	    typeSp:setScale(typeScale)
	    typeSp:setPosition(ccp(10,cellH-10))
	    bkgSp:addChild(typeSp)

	    --vip
	    local vip=params.vip or 0
		local vipIcon=nil
		if vip and vip~=0 and (G_curPlatName()~="9007001" and G_curPlatName()~="9007002" and G_curPlatName()~="9007012" and G_curPlatName()~="9007006" and G_curPlatName()~="9007008" and G_curPlatName()~="9007010" and G_curPlatName()~="9007013" and G_curPlatName()~="9007015" and G_curPlatName()~="9007017" and G_curPlatName()~="9007019" and G_curPlatName()~="9007021" and G_curPlatName()~="9007023") then
            vipIcon = CCSprite:createWithSpriteFrameName("chatVip"..vip..".png")
            vipIcon:setAnchorPoint(ccp(0.5,0))
			vipIcon:setPosition(60, 10)
            bkgSp:addChild(vipIcon,3)
		end
		

		-- local function nilFunc()
	 --    	-- delete
		-- end

	 --    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
	 --    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
	 --    local closeBtn = CCMenu:createWithItem(closeBtnItem)
	 --    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
	 --    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
	 --    dialogBg:addChild(closeBtn)
	end
end


--点击了cell或cell上某个按钮 type 1:用户信息,2:战报
function chatDialogNewTab2:cellClick(idx,type)
	chatVoApi2:cellClick(idx, type, self.selectedTabIndex+1, self)
end

function chatDialogNewTab2:tick()
	-- chatVoApi2:tick(self, self.selectedTabIndex+1)
	if chatVoApi.newTab2Info.needUpdate==true then
        local recordPoint = self.tv:getRecordPoint()

	    chatVoApi.newTab2Info.needUpdate=false
	    self:refreshJustTv()
	end
end

function chatDialogNewTab2:resetTvPos()
	if self.tv then
		local recordPoint = self.tv:getRecordPoint()
		if recordPoint.y<0 then
			recordPoint.y=0
			self.tv:recoverToRecordPoint(recordPoint)
		end
	end
end

function chatDialogNewTab2:refreshJustTv()
	if self and self.tv then
		self.tv:reloadData()
		self:resetTvPos()
	end
end

--用户处理特殊需求,没有可以不写此方法
function chatDialogNewTab2:doUserHandler()
	
end

function chatDialogNewTab2:reloadChatDialog2WhenChatLogin()
	-- if self and self.tv then
	-- 	self.tv:reloadData()
	-- end
end

function chatDialogNewTab2:dispose()	
	eventDispatcher:removeEventListener("chatDialog.refreshUI",self.eventListener)	
	self.eventListener = nil
    self.tv=nil
    self.bgLayer=nil
    self.tableCell1=nil
    self.layerNum=nil
	self.selectedTabIndex=nil
	--self.chatDialog=nil
	waitTransCount=0
	self.cellBgTab=nil
	self.cellBgTab2=nil
	self.waitTipTb = nil
    self.sId=0 --选择的聊天对象
    self.sName=""
    self.sNameLb=nil
    self=nil
end






