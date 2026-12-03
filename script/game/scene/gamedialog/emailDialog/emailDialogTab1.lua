emailDialogTab1={}

function emailDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
	self.normalHeight=125--100
	self.writeBtn=nil
	self.deleteBtn=nil
	self.unreadLabel=nil
	self.totalLabel=nil
	self.tvHeight=nil
	self.canClick=false
	self.mailClick=0
	self.noEmailLabel=nil
	
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.selectedTabIndex=0
	self.emailDialog=nil
	self.refreshListener=nil
	
    return nc
end

function emailDialogTab1:init(layerNum,selectedTabIndex,emailDialog)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.selectedTabIndex=selectedTabIndex
	self.emailDialog=emailDialog
    self:initTableView()
    local function refreshListener(event,data)
        self:refresh()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("email.gift.refresh",refreshListener)
    
    return self.bgLayer
end

--设置对话框里的tableView
function emailDialogTab1:initTableView()
	self.tvHeight=self.bgLayer:getContentSize().height-290
    local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,self.tvHeight),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,115))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end
--[[
function emailDialogTab1:getDataByType(type)
	if type==nil then
		type=1
	end	
	local flag=emailVoApi:getFlag(type)
	local function showEmailList(fn,data)
		if base:checkServerData(data)==true then
		      self:refresh()										
		end
	end
	if self.noEmailLabel then
		self.noEmailLabel:setVisible(false)
	end
	if flag==nil or flag==-1 then
		socketHelper:emailList(type,0,0,showEmailList,1)
	else
		self:refresh()
	end
end
]]

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function emailDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local hasMore=emailVoApi:hasMore(self.selectedTabIndex+1)
		local num=emailVoApi:getNumByType(self.selectedTabIndex+1)
		if hasMore then
			num=num+1
		end
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,self.normalHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellWidth = self.bgLayer:getContentSize().width-40
		
		local hasMore=emailVoApi:hasMore(self.selectedTabIndex+1)
		local num=emailVoApi:getNumByType(self.selectedTabIndex+1)
		local emailVoTab=emailVoApi:getEmailsByType(self.selectedTabIndex+1)
		
		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local function cellClick(hd,fn,idx)
			return self:cellClick(idx)
		end
		local backSprie
		if hasMore and idx==num then
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",capInSet,cellClick)
			backSprie:setContentSize(CCSizeMake(cellWidth, self.normalHeight-4))
			backSprie:ignoreAnchorPointForPosition(false);
			backSprie:setAnchorPoint(ccp(0.5,0));
			backSprie:setTag(idx)
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:setPosition(ccp(cellWidth/2,0));
			-- cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight))
			cell:addChild(backSprie,1)
			
			local moreLabel=GetTTFLabel(getlocal("showMoreTen"),G_textSize)
			moreLabel:setPosition(getCenterPoint(backSprie))
			backSprie:addChild(moreLabel,2)
			
			return cell
		end

		local emailVo=emailVoTab[idx+1]
		if emailVo.isRead==1 then
			-- backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newLetterBgRead.png",capInSet,cellClick)
		    backSprie = LuaCCSprite:createWithSpriteFrameName("newLetterBgRead.png",cellClick)
		else
			-- backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newLetterBgNoRead.png",capInSet,cellClick)
		    backSprie = LuaCCSprite:createWithSpriteFrameName("newLetterBgNoRead.png",cellClick)
		end
		-- backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-100, self.normalHeight-2))
		backSprie:ignoreAnchorPointForPosition(false);
		backSprie:setAnchorPoint(ccp(0.5,0));
		backSprie:setTag(idx)
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(ccp(cellWidth/2,0));
		-- cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight))
		cell:addChild(backSprie,1)

		local bgLine = CCSprite:createWithSpriteFrameName("newLetterBgline.png")
		cell:addChild(bgLine,2)
		bgLine:setScaleX((backSprie:getContentSize().width - 20)/bgLine:getContentSize().width)
		bgLine:setPosition(ccp(cellWidth/2, self.normalHeight - 40))
		
		local emailIcon
		if emailVo.gift and emailVo.gift>=1 then
			if emailVo.isReward == 1 then
				emailIcon=CCSprite:createWithSpriteFrameName("giftBoxOpend.png")
				emailIcon:setScale(0.65)
			else
                emailIcon=CCSprite:createWithSpriteFrameName("giftBox.png")
                emailIcon:setScale(0.55)
			end
		elseif emailVo.isRead==1 then
			emailIcon=CCSprite:createWithSpriteFrameName("newLetterIconRead.png")
		else
			emailIcon=CCSprite:createWithSpriteFrameName("newLetterIconNoRead.png")
		end
		emailIcon:setPosition(ccp(55,(self.normalHeight - 40)/2))
		cell:addChild(emailIcon,3)
		
		local fromToLabel,fromToLabel2
        local lbSize=G_textSize
        if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
            lbSize=18
        end
    	if self.selectedTabIndex==0 or self.selectedTabIndex==1 then
        	fromToLabel=GetTTFLabel(getlocal("email_from",{""}),lbSize)
        	local showName = G_getShowNameForGm(emailVo.sender,emailVo.from)
        	-- print("~~~~~~~~showName: ", emailVo.sender,emailVo.from,showName)
        	fromToLabel2=GetTTFLabel(showName,lbSize)
		elseif self.selectedTabIndex==2 then
			fromToLabel=GetTTFLabel(getlocal("email_to",{""}),lbSize)
			fromToLabel2=GetTTFLabel(emailVo.to,lbSize)
		end
		-- if (tostring(emailVo.sender)=="0" or tostring(emailVo.sender)=="1" or tostring(emailVo.sender)=="2") then
		-- 	fromToLabel:setColor(G_ColorYellowPro)
		-- end
		fromToLabel:setAnchorPoint(ccp(0,0.5))
		fromToLabel:setPosition(20,self.normalHeight - 25)
		cell:addChild(fromToLabel,4)
		fromToLabel:setColor(ccc3(132, 181, 212))

		fromToLabel2:setAnchorPoint(ccp(0,0.5))
		fromToLabel2:setPosition(20+fromToLabel:getContentSize().width,self.normalHeight - 25)
		cell:addChild(fromToLabel2,4)
		fromToLabel2:setColor(G_ColorYellow)

		local noticeSp
		local spSize=40
		if emailVo.isAllianceEmail and emailVo.isAllianceEmail==1 then
			noticeSp=CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")--Icon_warn.png
			noticeSp:setAnchorPoint(ccp(0.5,0.5))
			noticeSp:setPosition(ccp(emailIcon:getPositionX() * 2+spSize/2,(self.normalHeight - 40)/2))
		    noticeSp:setScale(spSize/noticeSp:getContentSize().width)
			cell:addChild(noticeSp,5)
		end
		
		if emailVo.gift and emailVo.gift==88 then
    		emailVo.title=getlocal("xxl_name")
    	end
		if emailVo.gift and (emailVo.gift == 148 or emailVo.gift == 149) then
    		emailVo.title=getlocal("acYlc_emailTitle")
			G_ap("public/acYlc/acYlc")
    	end
		local titleStr=emailVo.title
		
		if emailVo.changeName ~= nil and emailVo.changeName ~= false then
			titleStr = getlocal("ac_zzjx_email_title")
		end

		if titleStr and titleStr~="" then
			local lbWidth=25*16
			if noticeSp then
				lbWidth=lbWidth-(spSize+5)
			end
			local titleLabel=GetTTFLabelWrap(titleStr,G_t11,CCSizeMake(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			titleLabel:setAnchorPoint(ccp(0,0.5))
			-- titleLabel:setColor(G_ColorYellow)
			cell:addChild(titleLabel,6)
			local lbx=emailIcon:getPositionX() * 2
			if noticeSp then
				lbx=lbx+spSize+5
			end
			titleLabel:setPosition(lbx,(self.normalHeight - 40)/2)			
		end
		
		local timeLabel=GetTTFLabel(emailVoApi:getTimeStr(emailVo.time),G_textSize)
		timeLabel:setAnchorPoint(ccp(1,0.5))
		timeLabel:setPosition(cellWidth - 20,self.normalHeight - 25)
		cell:addChild(timeLabel,7)
		timeLabel:setColor(ccc3(132, 181, 212))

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
function emailDialogTab1:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
		local type=self.selectedTabIndex+1
		local num=emailVoApi:getNumByType(type)
		local hasMore=emailVoApi:hasMore(type)
		local nextHasMore=false
		if hasMore and tostring(idx)==tostring(num) then
			local function emailListCallback(fn,data)
				if base:checkServerData(data)==true then
					self.canClick=true
					local newNum=emailVoApi:getNumByType(type)
					local diffNum=newNum-num
					local nextHasMore=emailVoApi:hasMore(type)
					if nextHasMore then
						diffNum=diffNum+1
					end
					local recordPoint = self.tv:getRecordPoint()
					self:refresh()
					recordPoint.y=-(diffNum-1)*self.normalHeight+recordPoint.y
					self.tv:recoverToRecordPoint(recordPoint)
					--emailVoApi:setRefreshFlag(self.selectedTabIndex+1,1)
					emailVoApi:setFlag(self.selectedTabIndex+1,1)
					self.canClick=false
				end
			end
			if self.canClick==false then
				local mineid,maxeid=emailVoApi:getMinAndMaxEid(type)
				socketHelper:emailList(type,mineid,maxeid,emailListCallback,1,true)
			end
		else
			if self.mailClick==0 then
				self.mailClick=1
				local emailVoTab=emailVoApi:getEmailsByType(type)
				local emailVo=emailVoTab[idx+1]
				local eid=emailVo.eid
				local ifCallBack=false
				if type==2 then
					local report=reportVoApi:getReport(eid)
					if report==nil then
						ifCallBack=true
					end
				else
					if emailVo.content==nil or emailVo.content=="" then
						ifCallBack=true
					end
				end

				if emailVo.gift and emailVo.gift==5 or emailVo.gift==9 or emailVo.gift==12 or emailVo.gift==13 or emailVo.gift==14 or emailVo.gift==15 or emailVo.gift==27 or emailVo.gift==96 or emailVo.gift==97 or emailVo.gift==98 or emailVo.gift>=99 then -- 大于99的默认逻辑,不用再增加了
					ifCallBack = true
				end
				--if emailVo and emailVo.isRead==0 then
				if ifCallBack==true then
					local function readEmailCallback(fn,data)
						local ret,sData=base:checkServerData(data)
                        if(ret==true)then
                    		local ct=emailVo.content
                        	if emailVo.gift and emailVo.gift==14 and ct and ct.u and ct.rate and ct.r then
                        		emailVo.content=getlocal("ac_double112018_email_content",{ct.u,ct.rate*100,ct.r})
                        	end
                        	if emailVo.gift and emailVo.gift==15 and ct and ct.i then
                        		emailVo.content=getlocal("activity_xyjl_email_content",{ct.i})
                        	end
                        	if emailVo.gift and emailVo.gift==88 and ct and ct.i then
                        		emailVo.content=getlocal("xxl_rank_email_content",{ct.i})
							end
							if emailVo.gift and emailVo.gift==96 and ct and ct.ship and ct.get then
								-- if G_isGermony() == true then
								-- 	reward = {p={{p6675=1,index=1}}}
								-- end
								local shipQuaility = ct.quality or 3
								local rdInfo = emailVo.reward
								local rd = FormatItem(rdInfo)[1]
								title = getlocal("gift_mail_title_"..emailVo.gift)
								if G_isZhCNorZhTW() == false then
									title = getlocal("gift_mail_title_"..emailVo.gift.."_GE")
								end
								local shipNum = ct.ship -- 造船数量
								local itemNum = ct.get -- 获得奖励份数
								emailVo.content = getlocal("gift_mail_content_"..emailVo.gift, {shipNum, getlocal("ac_beerfestival_lab3", {itemNum}), rd.name, getlocal("alienArms_shipColor"..shipQuaility)})
							end
							if emailVo.gift and emailVo.gift==97 then
								title = getlocal("gift_mail_title_"..emailVo.gift)
								emailVo.content = getlocal("gift_mail_content_"..emailVo.gift)
							end
							if emailVo.gift and emailVo.gift==98 and ct and ct.ship and ct.get then
								-- if G_isGermony() == true then
								-- 	reward = {p={{p6675=1,index=1}}}
								-- end
								local shipQuaility = ct.quality or 3
								local rdInfo = emailVo.reward
								local rd = FormatItem(rdInfo)[1]
								title = getlocal("gift_mail_title_"..emailVo.gift)
								if G_isZhCNorZhTW() == false then
									title = getlocal("gift_mail_title_"..emailVo.gift.."_GE")
								end
								local shipNum = ct.ship -- 造船数量
								local itemNum = ct.get -- 获得奖励份数
								emailVo.content = getlocal("gift_mail_content_"..emailVo.gift, {shipNum, getlocal("ac_beerfestival_lab3", {itemNum}), rd.name, getlocal("alienArms_shipColor"..shipQuaility)})
							end

							if emailVo.gift and emailVo.gift==99 then
								title = getlocal("gift_mail_title_"..emailVo.gift)
								emailVo.content = getlocal("gift_mail_content_"..emailVo.gift)
							end
							if emailVo.gift and emailVo.gift==100 then
								title = getlocal("gift_mail_title")
								-- if acPjlxVoApi:getAcVo().version == 3 then
								-- 	title = getlocal("activity_pjlx_title")
								-- end
								emailVo.content = getlocal("gift_mail_content_"..emailVo.gift)
								if sData.data ~= nil and sData.data.msg ~= nil and sData.data.msg.content ~= nil and sData.data.msg.content.type ~= nil  and sData.data.msg.content.rank ~= nil then
									local nastr = getlocal("ac_pjlx_small_title_"..sData.data.msg.content.type)
									emailVo.content = getlocal("gift_mail_content_"..emailVo.gift,{nastr,sData.data.msg.content.rank})
									if sData.data.msg.content.cfg and sData.data.msg.content.cfg == 5 or sData.data.msg.content.cfg == 6 then
										nastr = getlocal("ac_pjlx_v5_small_title_"..sData.data.msg.content.type)
										emailVo.content = getlocal("gift_mail_content_"..emailVo.gift.."_v5",{nastr,sData.data.msg.content.rank})
									elseif  sData.data.msg.content.cfg then
										nastr = getlocal("ac_pjlx_v" .. sData.data.msg.content.cfg .. "_small_title_"..sData.data.msg.content.type)
										emailVo.content = getlocal("gift_mail_content_"..emailVo.gift.."_v" .. sData.data.msg.content.cfg,{nastr,sData.data.msg.content.rank})
									end
									
								end
							end
							if emailVo.gift and emailVo.gift==101 then
								title = getlocal("gift_mail_title")
								-- if acPjlxVoApi:getAcVo().version == 3 then
								-- 	title = getlocal("activity_pjlx_title")
								-- end
								emailVo.content = getlocal("gift_mail_content_"..emailVo.gift)
								if sData.data ~= nil and sData.data.msg ~= nil and sData.data.msg.content ~= nil and sData.data.msg.content.type ~= nil  and sData.data.msg.content.rank ~= nil then
									local nastr = getlocal("ac_pjlx_small_title_"..sData.data.msg.content.type)
									local rankstr = "ac_pjlx_severre_title_4"
									if sData.data.msg.content.rank == 1 then
										rankstr = "ac_pjlx_severre_title_1"
									elseif sData.data.msg.content.rank == 2 then
										rankstr = "ac_pjlx_severre_title_2"
									elseif sData.data.msg.content.rank == 3 then
										rankstr = "ac_pjlx_severre_title_3"
									end
									emailVo.content = getlocal("gift_mail_content_"..emailVo.gift,{nastr,getlocal(rankstr)})
									if sData.data.msg.content.cfg and sData.data.msg.content.cfg == 5 or sData.data.msg.content.cfg == 6 then
										nastr = getlocal("ac_pjlx_v5_small_title_"..sData.data.msg.content.type)
										emailVo.content = getlocal("gift_mail_content_"..emailVo.gift.."_v5",{nastr,getlocal(rankstr)})
									elseif  sData.data.msg.content.cfg then
										nastr = getlocal("ac_pjlx_v" .. sData.data.msg.content.cfg .. "_small_title_"..sData.data.msg.content.type)
										emailVo.content = getlocal("gift_mail_content_"..emailVo.gift.."_v" .. sData.data.msg.content.cfg,{nastr,sData.data.msg.content.rank})
									end
								end
							end
							if emailVo.gift and emailVo.gift==105 and ct and ct.ship and ct.get then
								title = getlocal("gift_mail_title_105")
								local rdInfo = emailVo.reward
								local rd = FormatItem(rdInfo)[1]
								local shipQuaility = 3
								local shipNum = ct.ship -- 造船数量
								local itemNum = ct.get -- 获得奖励份数
								emailVo.content = getlocal("gift_mail_content_"..emailVo.gift, {shipNum, getlocal("ac_beerfestival_lab3", {itemNum}), rd.name, getlocal("alienArms_shipColor"..shipQuaility)})
								print("====================邮件内容:"..emailVo.content)
							end
							
							if emailVo.gift and emailVo.gift==106 and ct and ct.ship and ct.get then
								title = getlocal("giftTitle_ADinner_shipProduct")
								local shipNum = ct.ship -- 造船数量
								local itemNum = ct.get -- 获得奖励份数
								local shipQuaility = 3
								-- 造船获得的奖励
								local rdInfo = emailVo.reward
								local reward = FormatItem(rdInfo)[1]
								emailVo.content = getlocal("giftContent_ADinner_shipProduct", {shipNum, reward.name, itemNum, getlocal("alienArms_shipColor"..shipQuaility)})
							end

							if emailVo.gift and (emailVo.gift==107 or emailVo.gift==108) then
								if sData.data.msg.content.rank and sData.data.msg.content.stage then
									local rankNum = sData.data.msg.content.rank
									local stageNum = sData.data.msg.content.stage
									local cfgVersion = sData.data.msg.content.cfg
									title = getlocal("gift_mail_title_v1_"..emailVo.gift)
									emailVo.content = getlocal("gift_mail_content_v1_"..emailVo.gift, {stageNum, rankNum})
									require "luascript/script/config/gameconfig/lzjsCfg"
									if cfgVersion and lzjsCfg["cfg"..cfgVersion] then
										local appearValue = lzjsCfg["cfg"..cfgVersion].version
										if appearValue > 1 then
											title = getlocal("gift_mail_title_v"..appearValue.."_"..emailVo.gift)
											emailVo.content = getlocal("gift_mail_content_v"..appearValue.."_"..emailVo.gift, {stageNum, rankNum})
										end
									end
								end								
							end
							
							self:showDetailDialog(emailVo)
							if emailVo.isRead==0 then
								emailVoApi:setIsRead(type,eid)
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

function emailDialogTab1:showDetailDialog(emailVo)
	local titleStr=getlocal("email_read")
	if self.selectedTabIndex==1 then
		local report=emailVoApi:getReport(emailVo.eid)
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
	local layerNum=self.layerNum+1
	local td=emailDetailDialog:new(layerNum,self.selectedTabIndex+1,emailVo.eid)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,titleStr,false,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

function emailDialogTab1:tick()
	if self.mailClick>0 then
		self.mailClick=0
	end
	--local flag=emailVoApi:getRefreshFlag(self.selectedTabIndex+1)
	local flag=emailVoApi:getFlag(self.selectedTabIndex+1)
	if flag==0 then
		--local recordPointOld = self.tv:getRecordPoint()
		self:refresh()
		--[[
		local recordPointNew = self.tv:getRecordPoint()
		if recordPointOld.y<=0 and recordPointNew.y<=0 then
			self.tv:recoverToRecordPoint(recordPointOld)
		end
		]]
		--emailVoApi:setRefreshFlag(self.selectedTabIndex+1,1)
		emailVoApi:setFlag(self.selectedTabIndex+1,1)
	end
end

function emailDialogTab1:refresh()
	if self~=nil then
		if self.emailDialog then
			self.emailDialog:doUserHandler()
		end
		if self.tv~=nil then
			self.tv:reloadData()
		end
	end
end

function emailDialogTab1:dispose()
	eventDispatcher:removeEventListener("email.gift.refresh",self.refreshListener)
	self.mailClick=nil
	self.canClick=nil
	self.normalHeight=nil
	self.writeBtn=nil
	self.deleteBtn=nil
	self.unreadLabel=nil
	self.totalLabel=nil
	self.tvHeight=nil
	self.noEmailLabel=nil
	
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.selectedTabIndex=0
	self.emailDialog=nil
	self.refreshListener=nil
	
    self=nil
end






