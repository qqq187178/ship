alienMinesReportDialog = commonDialog:new()

function alienMinesReportDialog:new()
	local nc = {}
	setmetatable(nc, self)
	self.__index = self

	self.normalHeight=100
	self.unreadLabel=nil
	self.totalLabel=nil
	self.canClick=false
	self.mailClick=0
	self.noEmailLabel=nil

	return nc
end	

function alienMinesReportDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
end	

function alienMinesReportDialog:initLayer()
end

function alienMinesReportDialog:initTableView()
	local rect = CCRect(0, 0, 50, 50);
	local capInSet = CCRect(20, 20, 10, 10);
	local function click(hd,fn,idx)
	end
	self.tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",capInSet,click)
	self.tvBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, self.bgLayer:getContentSize().height-210))
	self.tvBg:ignoreAnchorPointForPosition(false)
	self.tvBg:setAnchorPoint(ccp(0.5,0))
	--self.tvBg:setIsSallow(false)
	--self.tvBg:setTouchPriority(-(self.layerNum-1)*20-2)
	self.tvBg:setPosition(ccp(G_VisibleSizeWidth/2,110))
	self.bgLayer:addChild(self.tvBg)

	self.noEmailLabel=GetTTFLabel(getlocal("noEmails"),30)
	self.noEmailLabel:setPosition(getCenterPoint(self.tvBg))
	self.noEmailLabel:setColor(G_ColorGray)
	self.tvBg:addChild(self.noEmailLabel,2)
	self.noEmailLabel:setVisible(false)

	local posX=340
	local posY=65
	self.unreadLabel=GetTTFLabel(getlocal("email_unread_num",{0}),30)
	self.unreadLabel:setAnchorPoint(ccp(0.5,0))
	self.unreadLabel:setPosition(posX/2-30,posY)
	self.unreadLabel:setColor(G_ColorYellow)
	self.bgLayer:addChild(self.unreadLabel,2)

	self.totalLabel=GetTTFLabel(getlocal("email_total_num",{0}),30)
	self.totalLabel:setAnchorPoint(ccp(0.5,0))
	self.totalLabel:setPosition(posX/2-30,posY-35)
	self.bgLayer:addChild(self.totalLabel,2)

	local function initTv()
		local function callBack(...)
	       return self:eventHandler(...)
	    end
	    local hd= LuaEventHandler:createHandler(callBack)
	    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-60,self.bgLayer:getContentSize().height-230),nil)
	    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	    self.tv:setPosition(ccp(30,120))
	    self.bgLayer:addChild(self.tv,1)
	    self.tv:setMaxDisToBottomOrTop(120)

	    local num=alienMinesEmailVoApi:getNum()
	    if num>0 then
			self.noEmailLabel:setVisible(false)
		else
			self.noEmailLabel:setVisible(true)
		end

		if self.unreadLabel then
			local unreadNum=alienMinesEmailVoApi:getHasUnread()
			self.unreadLabel:setString(getlocal("email_unread_num",{unreadNum}))
		end
		if self.totalLabel then
			local totalNum=alienMinesEmailVoApi:getTotalNum()
			self.totalLabel:setString(getlocal("email_total_num",{totalNum}))
		end
	end
	local function emailListCallback(fn,data)
		if base:checkServerData(data)==true then
			if self and self.bgLayer then
				initTv()
				self:resetForbidLayer()
			end
		end
	end
	if alienMinesEmailVoApi:getFlag()==-1 then
		socketHelper:emailList(4,0,0,emailListCallback,1,true)
	elseif alienMinesEmailVoApi:hasMore()==false and (alienMinesEmailVoApi:getNotReadNum()~=alienMinesEmailVoApi:getHasUnread()) then
		local mineid,maxeid=alienMinesEmailVoApi:getMinAndMaxEid(self.selectedTabIndex+1)
		socketHelper:emailList(4,mineid,maxeid,emailListCallback,nil,true)
	else
		initTv()
	end
end

function alienMinesReportDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local hasMore=alienMinesEmailVoApi:hasMore()
		local num=alienMinesEmailVoApi:getNum()
		if hasMore then
			num=num+1
		end
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,self.normalHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
		local hasMore=alienMinesEmailVoApi:hasMore()
		local num=alienMinesEmailVoApi:getNum()
		local emailVoTab=alienMinesEmailVoApi:getEmailsList()
		
		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local function cellClick(hd,fn,idx)
			return self:cellClick(idx)
		end
		local backSprie
		if hasMore and idx==num then
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",capInSet,cellClick)
			backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight-2))
			backSprie:ignoreAnchorPointForPosition(false);
			backSprie:setAnchorPoint(ccp(0.5,0));
			backSprie:setTag(idx)
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:setPosition(ccp((self.bgLayer:getContentSize().width-60)/2,0));
			cell:addChild(backSprie,1)
			
			local moreLabel=GetTTFLabel(getlocal("showMoreTen"),30)
			moreLabel:setPosition(getCenterPoint(backSprie))
			backSprie:addChild(moreLabel,2)
			
			return cell
		end

		local emailVo=emailVoTab[idx+1]
		if emailVo.isRead==1 then
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgRead.png",capInSet,cellClick)
		else
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgNoRead.png",capInSet,cellClick)
		end
		backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight-2))
		backSprie:ignoreAnchorPointForPosition(false);
		backSprie:setAnchorPoint(ccp(0.5,0));
		backSprie:setTag(idx)
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(ccp((self.bgLayer:getContentSize().width-60)/2,0));
		cell:addChild(backSprie,1)
		
		local emailIcon
		if emailVo.gift and emailVo.gift>=1 then
			emailIcon=CCSprite:createWithSpriteFrameName("mainBtnGift.png")
		elseif emailVo.isRead==1 then
			emailIcon=CCSprite:createWithSpriteFrameName("letterIconRead.png")
		else
			emailIcon=CCSprite:createWithSpriteFrameName("letterIconNoRead.png")
		end
		emailIcon:setPosition(ccp(50,self.normalHeight/2))
		cell:addChild(emailIcon,2)
		
		local fromToLabel
    	if self.selectedTabIndex==0 or self.selectedTabIndex==1 then
        	fromToLabel=GetTTFLabel(getlocal("email_from",{emailVo.from}),25)
		elseif self.selectedTabIndex==2 then
			fromToLabel=GetTTFLabel(getlocal("email_to",{emailVo.to}),25)
		end
		fromToLabel:setAnchorPoint(ccp(0,0))
		fromToLabel:setPosition(30+emailIcon:getContentSize().width+5,65)
		cell:addChild(fromToLabel,2)

		local noticeSp
		local spSize=40
		if emailVo.isAllianceEmail and emailVo.isAllianceEmail==1 then
			noticeSp=CCSprite:createWithSpriteFrameName("Icon_warn.png")
			noticeSp:setAnchorPoint(ccp(0.5,0.5))
			noticeSp:setPosition(ccp(30+emailIcon:getContentSize().width+5+spSize/2,65))
		    noticeSp:setScale(spSize/noticeSp:getContentSize().width)
			cell:addChild(noticeSp,2)

			fromToLabel:setPosition(30+emailIcon:getContentSize().width+5,5)
		end
		
		local titleStr=emailVo.title
		if titleStr and titleStr~="" then
			local lbWidth=25*16
			if noticeSp then
				lbWidth=lbWidth-(spSize+5)
			end
			local titleLabel=GetTTFLabelWrap(titleStr,25,CCSizeMake(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			titleLabel:setAnchorPoint(ccp(0,0.5))
			titleLabel:setColor(G_ColorYellow)
			cell:addChild(titleLabel,2)
			local lbx=30+emailIcon:getContentSize().width+5
			if noticeSp then
				lbx=lbx+spSize+5
			end
			titleLabel:setPosition(lbx,65)
			
			fromToLabel:setPosition(30+emailIcon:getContentSize().width+5,5)
		end
		
		local timeLabel=GetTTFLabel(alienMinesEmailVoApi:getTimeStr(emailVo.time),25)
		timeLabel:setAnchorPoint(ccp(0,0))
		timeLabel:setPosition(backSprie:getContentSize().width-150,5)
		cell:addChild(timeLabel,2)

		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

--点击了cell或cell上某个按钮
function alienMinesReportDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
		local type=4
		local num=alienMinesEmailVoApi:getNum()
		local hasMore=alienMinesEmailVoApi:hasMore()
		local nextHasMore=false
		if hasMore and tostring(idx)==tostring(num) then
			local function emailListCallback(fn,data)
				if base:checkServerData(data)==true then
					self.canClick=true
					local newNum=alienMinesEmailVoApi:getNum()
					local diffNum=newNum-num
					local nextHasMore=alienMinesEmailVoApi:hasMore()
					if nextHasMore then
						diffNum=diffNum+1
					end
					local recordPoint = self.tv:getRecordPoint()
					self:refresh()
					recordPoint.y=-(diffNum-1)*self.normalHeight+recordPoint.y
					self.tv:recoverToRecordPoint(recordPoint)
					alienMinesEmailVoApi:setFlag(self.selectedTabIndex+1,1)
					self.canClick=false
				end
			end
			if self.canClick==false then
				local mineid,maxeid=alienMinesEmailVoApi:getMinAndMaxEid()
				socketHelper:emailList(type,mineid,maxeid,emailListCallback,1,true)
			end
		else
			if self.mailClick==0 then
				self.mailClick=1
				local emailVoTab=alienMinesEmailVoApi:getEmailsList()
				local emailVo=emailVoTab[idx+1]
				local eid=emailVo.eid
				local ifCallBack=false
				-- if type==2 then
					local report=reportVoApi:getReport(eid)
					if report==nil then
						ifCallBack=true
					end
				-- else
				-- 	if emailVo.content==nil or emailVo.content=="" then
				-- 		ifCallBack=true
				-- 	end
				-- end
				--if emailVo and emailVo.isRead==0 then
				if ifCallBack==true then
					local function readEmailCallback(fn,data)
						if base:checkServerData(data)==true then
							self:showDetailDialog(emailVo)
							if emailVo.isRead==0 then
								alienMinesEmailVoApi:setIsRead(eid)
								if self==nil or self.tv==nil then
									do return end
								end
								local recordPoint = self.tv:getRecordPoint()
								self:refresh()
								self.tv:recoverToRecordPoint(recordPoint)
							end
						end
					end
					socketHelper:readEmail(type,eid,readEmailCallback)
				else
					self:showDetailDialog(emailVo)
				end
			end
		end
    end
end

function alienMinesReportDialog:showDetailDialog(emailVo)
	local titleStr=getlocal("email_read")
	if self.selectedTabIndex==1 then
		local report=alienMinesEmailVoApi:getReport(emailVo.eid)
		if report~=nil then
			if report.type==1 then
				titleStr=getlocal("fight_content_fight_title")
			elseif report.type==2 then
				titleStr=getlocal("scout_content_scout_title")
			elseif report.type==3 then
				titleStr=getlocal("fight_content_return_title")
			end
		end
	end
	require "luascript/script/game/scene/gamedialog/alienMines/alienMinesEmailDetailDialog"
	local td=alienMinesEmailDetailDialog:new(self.layerNum+1,4,emailVo.eid)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,titleStr,false,self.layerNum+1)
	sceneGame:addChild(dialog,self.layerNum+1)
end

function alienMinesReportDialog:tick()
	if self.mailClick>0 then
		self.mailClick=0
	end
	local flag=alienMinesEmailVoApi:getFlag()
	if flag==0 then
		self:refresh()
		alienMinesEmailVoApi:setFlag(1)
	end
end

function alienMinesReportDialog:refresh()
	if self~=nil then
		if self.tv~=nil then
			self.tv:reloadData()
		end

		if self.noEmailLabel then
			local lb=tolua.cast(self.noEmailLabel,"CCLabelTTF")
			if lb then
			    local num=alienMinesEmailVoApi:getNum()
			    if num>0 then
					lb:setVisible(false)
				else
					lb:setVisible(true)
				end
			end
		end

		if self.unreadLabel then
			local unreadNum=alienMinesEmailVoApi:getHasUnread()
			self.unreadLabel:setString(getlocal("email_unread_num",{unreadNum}))
		end
		if self.totalLabel then
			local totalNum=alienMinesEmailVoApi:getTotalNum()
			self.totalLabel:setString(getlocal("email_total_num",{totalNum}))
		end
	end
end

function alienMinesReportDialog:dispose()
	self.mailClick=nil
	self.canClick=nil
	self.normalHeight=nil
	self.unreadLabel=nil
	self.totalLabel=nil
	self.noEmailLabel=nil
end

