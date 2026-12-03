rankDialog=commonDialog:new()

function rankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.rankLabel=nil
	self.nameLabel=nil
	self.levelLabel=nil
	self.valueLabel=nil
	self.labelTab={}
	self.cellHeight=56
    return nc
end

function rankDialog:resetTab()

	self.panelLineBg:setVisible(false)

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

--设置对话框里的tableView
function rankDialog:initTableView()
    local function callBack(...)
       	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-215),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function rankDialog:getDataByType(type)
	if type==nil then
		type=0
	end	
	local function rankingHandler(fn,data)
        G_cancleLoginLoading()
        if base:checkServerData(data)==true then
			if self~=nil and self.tv~=nil then
	            self.tv:reloadData()
	            self:doUserHandler()
			end
        end
	end
    local rankData=rankVoApi:getRank(type)
	if rankData.selfRank==nil or SizeOfTable(rankData.selfRank)==0 then
        G_showLoginLoading()
        socketHelper:ranking(type+1,1,rankingHandler)
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function rankDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
	   local hasMore=rankVoApi:hasMore(self.selectedTabIndex)
	   local num=rankVoApi:getRankNum(self.selectedTabIndex)
	   if hasMore then
		   num=num+1
	   end
	   return num
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width,self.cellHeight)
       return  tmpSize
   elseif fn=="tableCellAtIndex" then
		local hasMore=rankVoApi:hasMore(self.selectedTabIndex)
		local num=rankVoApi:getRankNum(self.selectedTabIndex)
	
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(40, 40, 10, 10);
		local capInSetNew=CCRect(9, 9, 2, 2)
		local backSprie
		if hasMore and idx==num then
			local function cellClick(hd,fn,idx)
				self:cellClick(idx)
			end
			backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_rankCell3.png",CCRect(0,0,20,56),cellClick)
			backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, self.cellHeight))
			backSprie:ignoreAnchorPointForPosition(false)
			backSprie:setAnchorPoint(ccp(0.5,1))
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:setTag(idx)
			cell:addChild(backSprie,1)
			backSprie:setPosition(self.bgLayer:getContentSize().width/2,self.cellHeight)
			
			local moreLabel=GetTTFLabel(getlocal("showMore"),G_t5)
			moreLabel:setPosition(getCenterPoint(backSprie))
			backSprie:addChild(moreLabel,2)
			
			do return cell end
		end
		
		local function cellClick1()
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                if idx > 0 then
                	local rankData
					if rankVoApi:getRank(self.selectedTabIndex).rankData~=nil then
						rankData=rankVoApi:getRank(self.selectedTabIndex).rankData[idx]
					end
					-- {"cRank":5,"uid":8002258,"rank":11,"pic":201,"value":"1269201665943","level":103,"nickname":"兰顿巴伦多明","fc":"1269201665943"}
					if rankData then
				        local tName=rankData.nickname
				        local tUid=rankData.uid
				        local tLv=rankData.level
				        local tFc=rankData.fc
				        local tRank=rankData.rank
				        local tPic=rankData.pic
				        local tAllianceName=rankData.aName

				        local function emailCallBack()
							local lyNum=self.layerNum+2
		                    require "luascript/script/game/scene/gamedialog/emailDetailDialog"
					        local td=emailDetailDialog:new(self.layerNum,nil,nil,tName,nil,nil,nil,nil,tUid)
					        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("email_write"),false,self.layerNum+2)
					        sceneGame:addChild(dialog,self.layerNum)
							self:close()
						end
						local function whisperCallBack()
							chatVoApi:showChatDialog(self.layerNum+1,2,true,tName,true)
							self:close()
						end
						local function 	resetBoxCallBack()
						end
						local function 	addBlackList()
							local uid=tUid
							local name=tName
							local blackList=G_getBlackList()
							if blackList and SizeOfTable(blackList)>0 then
								for k,v in pairs(blackList) do
									if tonumber(uid)==tonumber(v.uid) and tostring(name)==tostring(v.name) then
										smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shieldSuccess",{name}),28)
										do return end
									end
								end
							end
							if SizeOfTable(G_getBlackList())>=G_blackListNum then
						         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("blackListMax"),28)
						        do return end
						    end
							local function confirmHandler()
								local toBlackTb={uid=uid,name=name}
								local isSuccess=G_saveNameAndUidInBlackList(toBlackTb)
								if isSuccess==true then
									smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shieldSuccess",{name}),28)
								end
							end
							smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("shieldDesc",{name}),nil,self.layerNum+2)
						end
			            local function 	addMailList()
			                local uid=tUid
							local name=tName
							local blackList=G_getMailList()
							if blackList and SizeOfTable(blackList)>0 then
								for k,v in pairs(blackList) do
									if tonumber(uid)==tonumber(v.uid) and tostring(name)==tostring(v.name) then
										smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("addMailListSuccess",{name}),28)
										do return end
									end
								end
							end
							if SizeOfTable(blackList)>=G_mailListNum then
						         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("mailListMax"),28)
						        do return end
						    end
							local function confirmHandler()
								local function callback(fn,data)
					                local ret,sData=base:checkServerData(data)
					                if ret==true then
			                            local function callbackList(fn,data)
									          local ret,sData=base:checkServerData(data)
									          if ret==true then
									          end
									     end
			                            socketHelper:friendsList(callbackList)
					                	
					                end
					            end
								socketHelper:friendsAdd(name,uid,callback)
								smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("addMailListSuccess",{name}),28)
							end
							smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("mailListDesc",{name}),nil,self.layerNum+2)
			            end
						local params={}
						local content1=getlocal("player_message_info_name",{tName, tLv, playerVoApi:getRankName(tRank)})
						local content2=getlocal("player_message_info_power").."    "..FormatNumber(tFc)
						--是否有联盟
						if tAllianceName then
							content3=getlocal("player_message_info_alliance").."    "..tAllianceName
						else
							content3=getlocal("player_message_info_alliance").."    "..getlocal("alliance_info_content")
						end
						local content={{content1,G_t5},{content2,G_t5},{content3,G_t5}}
						local serverWarRank=0
						local startTime=0
						smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png",CCSizeMake(550,530),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),getlocal("player_message_info_email"),emailCallBack,getlocal("player_message_info_whisper"),whisperCallBack,getlocal("player_message_info_title"),content,nil,self.layerNum+1,1,nil,resetBoxCallBack,nil,tPic,getlocal("shield"),addBlackList,getlocal("addFriend"),addMailList,tRank,serverWarRank,startTime,tName,tUid)
				    end
				end
			end
		end
		backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_rankCell"..(idx==0 and 4 or 2)..".png",CCRect(9,9,2,2),cellClick1)
		backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, self.cellHeight))
		backSprie:ignoreAnchorPointForPosition(false)
		backSprie:setAnchorPoint(ccp(0.5,1))
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setVisible(idx == 0 and true or (idx%2==1))
		cell:addChild(backSprie,1)
		backSprie:setPosition(self.bgLayer:getContentSize().width/2,self.cellHeight)
		
		local height=backSprie:getContentSize().height/2
		local widthSpace=70
		
		local selfRank
		local rankData
		
		local rankStr=""
		local nameStr=""
		local levelStr=""
		local valueStr=""
		if idx==0 then
			selfRank=rankVoApi:getRank(self.selectedTabIndex).selfRank
			if selfRank~=nil then
				rankStr=selfRank.cRank
				nameStr=selfRank.nickname
				levelStr=selfRank.level
				valueStr=selfRank.value
			end
		else
			if rankVoApi:getRank(self.selectedTabIndex).rankData~=nil then
				rankData=rankVoApi:getRank(self.selectedTabIndex).rankData[idx]
				if rankData~=nil then
					rankStr=rankData.cRank
					nameStr=rankData.nickname
					levelStr=rankData.level
					valueStr=rankData.value
				end
			end
		end
		
		local rankLabel=GetTTFLabel(rankStr,G_t6)
		rankLabel:setPosition(widthSpace,height)
		cell:addChild(rankLabel,2)
		table.insert(self.labelTab,idx,{rankLabel=rankLabel})
		
		local rankSp
		if tonumber(rankStr)==1 then
			rankSp=CCSprite:createWithSpriteFrameName("top1.png")
		elseif tonumber(rankStr)==2 then
			rankSp=CCSprite:createWithSpriteFrameName("top2.png")
		elseif tonumber(rankStr)==3 then
			rankSp=CCSprite:createWithSpriteFrameName("top3.png")
		end
		if rankSp then
	      	rankSp:setPosition(ccp(widthSpace,height))
	      	rankSp:setScale(0.8)
			cell:addChild(rankSp,3)
			rankLabel:setVisible(false)
		end

		local nameLabel=GetTTFLabel(nameStr,G_t6)
		nameLabel:setColor(G_ColorWhite)
		nameLabel:setPosition(widthSpace+150,height)
		cell:addChild(nameLabel,2)
		self.labelTab[idx].nameLabel=nameLabel

		local levelLabel=GetTTFLabel(getlocal("fightLevel",{levelStr}),G_t6)
		levelLabel:setPosition(widthSpace+150*2+20,height)
		cell:addChild(levelLabel,2)
		self.labelTab[idx].levelLabel=levelLabel

		if self.selectedTabIndex==1 then
			local valueLabel=GetTTFLabel(valueStr,G_t6)
			valueLabel:setPosition(widthSpace+150*3-15,height)
			cell:addChild(valueLabel,2)
			self.labelTab[idx].valueLabel=valueLabel
			
			local starIcon = CCSprite:createWithSpriteFrameName("StarIcon.png")
	      	starIcon:setPosition(ccp(widthSpace+150*3+35,height))
			cell:addChild(starIcon,2)
		else
			local valueLabel=GetTTFLabel(FormatNumber(valueStr),G_t6)
			valueLabel:setPosition(widthSpace+150*3,height)
			cell:addChild(valueLabel,2)
			self.labelTab[idx].valueLabel=valueLabel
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

function rankDialog:setColor(idx,color)
	self.labelTab[idx].rankLabel:setColor(color)
	self.labelTab[idx].nameLabel:setColor(color)
	self.labelTab[idx].levelLabel:setColor(color)
	self.labelTab[idx].valueLabel:setColor(color)
end

--点击tab页签 idx:索引
function rankDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
            
            self.tv:reloadData()
            self:doUserHandler()
			self:getDataByType(idx)
		else
			v:setEnabled(true)
		end
    end
end

--用户处理特殊需求,没有可以不写此方法
function rankDialog:doUserHandler()
	local height=self.bgLayer:getContentSize().height-180
	local widthSpace=80
    
    local textSize=G_getLS(22,18)

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_rankCell1.png",CCRect(9,9,2,2),function()end)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 56))
    backSprie:setPosition(self.bgLayer:getContentSize().width/2, height)
    self.bgLayer:addChild(backSprie)

	if self.rankLabel==nil then
		self.rankLabel=GetTTFLabel(getlocal("RankScene_rank"),textSize)
		self.rankLabel:setPosition(widthSpace-10,height)
		self.rankLabel:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(self.rankLabel,1)
	end
	
	if self.nameLabel==nil then
		self.nameLabel=GetTTFLabel(getlocal("RankScene_name"),textSize)
		self.nameLabel:setPosition(widthSpace+150-10,height)
		self.nameLabel:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(self.nameLabel,1)
	end
	
	if self.levelLabel==nil then
		self.levelLabel=GetTTFLabel(getlocal("RankScene_level"),textSize)
		self.levelLabel:setPosition(widthSpace+150*2+20-10,height)
		self.levelLabel:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(self.levelLabel,1)
	end
    
	if self.valueLabel==nil then
		self.valueLabel=GetTTFLabelWrap(getlocal("RankScene_power"),textSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		self.valueLabel:setPosition(widthSpace+150*3-10,height)
		self.valueLabel:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(self.valueLabel,1)
	end
	if self.selectedTabIndex==0 then
		self.valueLabel:setString(getlocal("RankScene_power"))
	elseif self.selectedTabIndex==1 then
		self.valueLabel:setString(getlocal("RankScene_star_num"))
	elseif self.selectedTabIndex==2 then
		self.valueLabel:setString(getlocal("military_rank_battlePoint"))
	end
end


--点击了cell或cell上某个按钮
function rankDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		local rData=rankVoApi:getRank(self.selectedTabIndex)
	    local hasMore=rankVoApi:hasMore(self.selectedTabIndex)
	    local num=rankVoApi:getRankNum(self.selectedTabIndex)
		if hasMore and tostring(idx)==tostring(num) then
			PlayEffect(audioCfg.mouseClick)
			local function rankingHandler(fn,data)
				if base:checkServerData(data)==true then
					--local nowNum=rankVoApi:getMore(self.selectedTabIndex)
					local nowNum=rankVoApi:getRankNum(self.selectedTabIndex)
					local nextHasMore=rankVoApi:hasMore(self.selectedTabIndex)
					local recordPoint = self.tv:getRecordPoint()
					self.tv:reloadData()
			        self:doUserHandler()
					if nextHasMore then
						recordPoint.y=(num-nowNum)*self.cellHeight+recordPoint.y
					else
						recordPoint.y=(num-nowNum+1)*self.cellHeight+recordPoint.y
					end
					self.tv:recoverToRecordPoint(recordPoint)
				end
			end
			local page=rData.page+1
			socketHelper:ranking(self.selectedTabIndex+1,page,rankingHandler)
		end
    end
end

function rankDialog:dispose()
	self.rankLabel=nil
	self.nameLabel=nil
	self.levelLabel=nil
	self.valueLabel=nil
	self.labelTab=nil
	self.cellHeight=nil
	self=nil
end





