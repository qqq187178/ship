-- 批量馈赠红包选择好友界面
sendRedBagSelectFriendDialog = commonDialog:new()

function sendRedBagSelectFriendDialog:new(layerNum,pid)
	local nc = {}
	setmetatable(nc, self)
	self.__index = self

	nc.pid=pid -- 红包道具的id
	nc.cellHeight=72
	nc.friendNum = 0 -- 好友数量
	nc.friendTb=nil
	nc.noLb=nil
	nc.selectNumPromptLb = nil
	nc.hasRedBagNumLb = nil
	return nc
end	

function sendRedBagSelectFriendDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))   
end	

function sendRedBagSelectFriendDialog:initTableView()
	self.friendTb = G_clone(friendMailVoApi:getFriendTb())
	self.friendNum = #self.friendTb

	-- 提示文字
	self:refreshSelectNumLabel()
	-- 初始化赠送按钮
	self:initSendBtn()

	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-200-120-self.hasRedBagNumLb:getContentSize().height-20-self.selectNumPromptLb:getContentSize().height-10),nil)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(ccp(30,self.selectNumPromptLb:getPositionY()+self.selectNumPromptLb:getContentSize().height+10))
	self.bgLayer:addChild(self.tv,2)
	self.tv:setMaxDisToBottomOrTop(120)

	self.noLb=GetTTFLabel(getlocal("noFriends"),32)
	self.noLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
	self.noLb:setColor(G_ColorGray)
	self.bgLayer:addChild(self.noLb,5)
	self.noLb:setVisible(false)
	if self.friendNum==0 then
		self.noLb:setVisible(true)
	end
end

-- 刷新提示文字
function sendRedBagSelectFriendDialog:refreshSelectNumLabel()
	
	-- 赠送的红包总数
	local sendRedBagNum = 0
	-- 赠送的玩家总数
	local sendFriendNum = 0
	for k,v in pairs(self.friendTb) do
		if v.redBagNum and v.redBagNum>0 then
			sendRedBagNum = sendRedBagNum + v.redBagNum
			sendFriendNum = sendFriendNum + 1
		end
	end
	local fontSize = 25
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
		if G_isIOS()==false then
			fontSize = fontSize - 1
		end
	end
	-- 剩余红包数量
	local itemNum=bagVoApi:getItemNumId(self.pid) or 0
	if self.hasRedBagNumLb==nil then
		self.hasRedBagNumLb = GetTTFLabelWrap(getlocal("send_red_bag_left_num",{itemNum}),fontSize,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        self.hasRedBagNumLb:setAnchorPoint(ccp(0.5,0))
        self.hasRedBagNumLb:setPosition(ccp(self.bgSize.width/2,125))
        self.hasRedBagNumLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(self.hasRedBagNumLb,1)
	else
		self.hasRedBagNumLb:setString(getlocal("send_red_bag_left_num",{itemNum}))
	end

 	-- 当前选择红包数
	if self.selectNumPromptLb==nil then
		self.selectNumPromptLb = GetTTFLabelWrap(getlocal("send_red_bag_show_num",{sendRedBagNum,sendFriendNum}),fontSize,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        self.selectNumPromptLb:setAnchorPoint(ccp(0.5,0))
        self.selectNumPromptLb:setPosition(ccp(self.bgSize.width/2,self.hasRedBagNumLb:getPositionY()+self.hasRedBagNumLb:getContentSize().height+10))
        self.selectNumPromptLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(self.selectNumPromptLb,1)
	else
		self.selectNumPromptLb:setString(getlocal("send_red_bag_show_num",{sendRedBagNum,sendFriendNum}))
	end
end

-- 初始化赠送按钮
function sendRedBagSelectFriendDialog:initSendBtn()

	local function touchSendItem()
		if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		    if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end
		    PlayEffect(audioCfg.mouseClick)
		    local itemNum=bagVoApi:getItemNumId(self.pid) or 0
	    	if itemNum and itemNum>0 then
	    		-- 赠送的红包总数
	    		local sendRedBagNum = 0
	    		-- 赠送的玩家总数
	    		local sendFriendNum = 0
	    		-- 赠送的数据  解析一下
	    		local requestData = {}
	    		-- 前端留一份备用数据
	    		local sendTmpData = {}
	    		for k,v in pairs(self.friendTb) do
	    			if v.redBagNum and v.redBagNum>0 then
	    				sendRedBagNum = sendRedBagNum + v.redBagNum
	    				sendFriendNum = sendFriendNum + 1
	    				requestData[v.uid] = tonumber(v.redBagNum)
	    				sendTmpData[v.uid] = {nickname=v.nickname,num=tonumber(v.redBagNum)}
	    			end
	    		end

	    		-- 没选择玩家提示
	    		if sendFriendNum<1 then
	    			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("send_red_bag_no_user_prompt"),30)
		    		do return end
		    	end

		    	local function sendRedPacketsHander()
	    			local function friendsSendCallback(fn,data)
						local ret,sData=base:checkServerData(data)
	                	if ret==true then
	                		-- 使用成功刷新背包
	                		eventDispatcher:dispatchEvent("prop.dialog.useProp",{})
	                		-- 通知活动刷新
							local vo=activityVoApi:getActivityVo("rechargebag")
						    local acRechargeBagVoApi=activityVoApi:getVoApiByType("rechargebag")
						    if vo and activityVoApi:isStart(vo)==true then
						        if acRechargeBagVoApi and acRechargeBagVoApi.setFlag then
						        	acRechargeBagVoApi:setFlag(1,0)
						        end
						    end
							-- 结果数据
							local resultData = {}
							if sData.data and sData.data.result then
								resultData = sData.data.result
								-- 处理数据
								for k,v in pairs(self.friendTb) do
									if resultData[v.uid] then
										-- 赠送成功，最大减去成功说的数量
										if self.friendTb[k].redBagNum==resultData[v.uid] then
											self.friendTb[k].redBagMax = self.friendTb[k].redBagMax-resultData[v.uid]
										else
											-- 赠送失败，说明玩家红包已满，则最大为0
											self.friendTb[k].redBagMax = 0
										end
										-- 取消选择数量
										self.friendTb[k].redBagNum = 0
									end
								end
							end
							smallDialog:showSendRedBagOkDialog("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("alien_tech_send")..getlocal("world_scene_info"),sendTmpData,resultData)
				    		
				    		-- 刷新
							self:refreshAll()
				    	end
				    end
				    socketHelper:friendsSendRedBag(2,requestData,self.pid,friendsSendCallback)
				end
		    	local textStr=getlocal("send_red_bag_lose_prompt",{sendRedBagNum,sendFriendNum})
		    	allianceSmallDialog:showOKDialog(sendRedPacketsHander,textStr,self.layerNum+1,getlocal("dialog_title_prompt"))
		    else
		    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
		    end
		end
	end
	local sendItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touchSendItem,nil,getlocal("alien_tech_send"),25)
   	sendItem:setAnchorPoint(ccp(0.5,0.5))
   	local sendBtn=CCMenu:createWithItem(sendItem)
   	sendBtn:setTouchPriority(-(self.layerNum-1)*20-4)
   	sendBtn:setPosition(ccp(G_VisibleSizeWidth/2,73))
   	self.bgLayer:addChild(sendBtn,2)

end

function sendRedBagSelectFriendDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then   
	   	return self.friendNum
   	elseif fn=="tableCellSizeForIndex" then
       	local tmpSize=CCSizeMake(400,self.cellHeight)
       	return  tmpSize
   	elseif fn=="tableCellAtIndex" then
	
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(40, 40, 10, 10);
		local capInSetNew=CCRect(20, 20, 10, 10)
		local backSprie
		local function nilFunc()
		end
		
		backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png",capInSet,nilFunc)
		backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.cellHeight-4))
		backSprie:ignoreAnchorPointForPosition(false)
		backSprie:setAnchorPoint(ccp(0,0))
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		cell:addChild(backSprie,1)
		
		local height=backSprie:getContentSize().height/2
		local widthSpace=50
		
		local selfRank
		local rankData
		
		local fUid=self.friendTb[idx+1].uid
		local nameStr=self.friendTb[idx+1].nickname
		local levelStr=self.friendTb[idx+1].level
		local valueStr=self.friendTb[idx+1].fc
		local rankStr = playerVoApi:getRankIconName(tonumber(self.friendTb[idx+1].rank))
		local mIcon=CCSprite:createWithSpriteFrameName(rankStr)
        mIcon:setScale(40/mIcon:getContentSize().width)
        mIcon:setAnchorPoint(ccp(0,0.5))
        mIcon:setPosition(ccp(15,34))
        cell:addChild(mIcon,5)
		
        local fontSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        	fontSize = 22
        end

		local nameLabel=GetTTFLabel(nameStr,fontSize)
		nameLabel:setPosition(widthSpace+150,height)
		cell:addChild(nameLabel,2)

		local levelLabel=GetTTFLabel(getlocal("fightLevel",{levelStr}),fontSize)
		levelLabel:setPosition(widthSpace+150*2+20,height)
		cell:addChild(levelLabel,2)

		local function touchSelectItem()
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			    if G_checkClickEnable()==false then
			        do
			            return
			        end
			    else
			        base.setWaitTime=G_getCurDeviceMillTime()
			    end
			    PlayEffect(audioCfg.mouseClick)
			    local function requestCallBack(fn,data)
			    	local ret,sData=base:checkServerData(data)
                    if ret==true then
                    	if sData.data and sData.data.left then
                    		self.friendTb[idx+1].redBagMax = tonumber(sData.data.left)
                    	else
                    		self.friendTb[idx+1].redBagMax = 5
                    	end
                    	if self.friendTb[idx+1].redBagNum==nil then
                    		self.friendTb[idx+1].redBagNum = 0
	                    end
	                    local function selectNumCallBack(num)
	                    	if num then 
		                    	self.friendTb[idx+1].redBagNum = num
		                    end
	                    	self:refreshAll()
	                    end
	                    -- 剩余的红包数量
    					local leftRedBagNum = bagVoApi:getItemNumId(self.pid) or 0

					    -- 已经选择的红包数量
					    local selectRedBagNum = 0
					    for k,v in pairs(self.friendTb) do
					        -- 不计算当前玩家的红包数量
					        if k~=friendIdx and v.redBagNum and v.redBagNum>0 then
					            selectRedBagNum = selectRedBagNum + v.redBagNum
					        end
					    end
					    -- 可以选择的最大数量
					    local selectNumMax = self.friendTb[idx+1].redBagMax or 0
					    -- 如果最大数量超过当前剩余红包数量，则取当前剩余的红包数量
					    selectNumMax = selectNumMax>(leftRedBagNum-selectRedBagNum) and (leftRedBagNum-selectRedBagNum) or selectNumMax
					    -- 默认初始选择数量
					    local defaultNum = self.friendTb[idx+1].redBagNum>0 and self.friendTb[idx+1].redBagNum or selectNumMax

					    local tipStr = getlocal("send_red_bag_to_friend",{self.friendTb[idx+1].nickname})

				    	smallDialog:showSelectNumDialog("newUI_bkg2.png",CCSizeMake(550,400),CCRect(268, 50, 1, 1),true,self.layerNum+1,getlocal("dailyAnswer_tab1_btn")..getlocal("num"),defaultNum,selectNumMax,tipStr,selectNumCallBack)
			    	end
			    end
			    socketHelper:friendsSendRedBag(1,self.friendTb[idx+1].uid,self.pid,requestCallBack)
			end
		end

		-- 按钮文字
		local btnStr = getlocal("dailyAnswer_tab1_btn")
		-- 如果已选择红包数量，则不显示文字
		if self.friendTb[idx+1].redBagNum and self.friendTb[idx+1].redBagNum>0 then
			btnStr = ""
		end
		-- 玩家今日已达接收红包的上限
		if self.friendTb[idx+1].redBagMax then
			if self.friendTb[idx+1].redBagMax<=0 then
				btnStr = getlocal("receive_red_bag_max")
			end
		end
		local selectItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touchSelectItem,nil,btnStr,fontSize)
       	selectItem:setAnchorPoint(ccp(0.5,0.5))
       	selectItem:setScale(0.65)
       	local selectBtn=CCMenu:createWithItem(selectItem)
       	selectBtn:setTouchPriority(-(self.layerNum-1)*20-2)
       	selectBtn:setPosition(ccp(widthSpace+150*3,height))
       	cell:addChild(selectBtn,2)
       	-- 玩家今日已达接收红包的上限
       	if self.friendTb[idx+1].redBagMax then
			if self.friendTb[idx+1].redBagMax<=0 then
				selectItem:setEnabled(false)
			end
		end

       	-- 在按钮上显示红包数量
       	if self.friendTb[idx+1].redBagNum then
	       	if self.friendTb[idx+1].redBagNum>0 then
				local redBagSp = CCSprite:createWithSpriteFrameName("small_red_bag.png")
				local spScale = 0.9/0.65
				redBagSp:setScale(spScale)
				redBagSp:setPosition(ccp(selectItem:getContentSize().width/3,selectItem:getContentSize().height/2))
				selectItem:addChild(redBagSp,1)

				local numLb = GetTTFLabel("x"..self.friendTb[idx+1].redBagNum,25)
				numLb:setAnchorPoint(ccp(0,0.5))
				numLb:setPosition(ccp(redBagSp:getPositionX()+redBagSp:getContentSize().width*spScale/2+6,redBagSp:getPositionY()))
				numLb:setScale(1/0.65)
				selectItem:addChild(numLb,1)
			end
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

function sendRedBagSelectFriendDialog:refreshAll()
	if G_checkCanRrefreshAfterRequest(self) == false then
		do return end
	end
	if self.tv then
		local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end
	self:refreshSelectNumLabel()
end

function sendRedBagSelectFriendDialog:doUserHandler()
	local height=self.bgLayer:getContentSize().height-145
	local widthSpace=90

	local rankLabel=GetTTFLabelWrap(getlocal("help2_t1_t3"),25,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	rankLabel:setPosition(widthSpace,height)
	self.bgLayer:addChild(rankLabel,1)
	
	local nameLabel=GetTTFLabel(getlocal("RankScene_name"),25)
	nameLabel:setPosition(widthSpace+150,height)
	self.bgLayer:addChild(nameLabel,1)
	
	local levelLabel=GetTTFLabel(getlocal("RankScene_level"),25)
	levelLabel:setPosition(widthSpace+150*2+20,height)
	self.bgLayer:addChild(levelLabel,1)

	local flag=friendMailVoApi:getFlag()
	if flag==-1 then
		local function callbackList(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				self.friendTb=G_clone(friendMailVoApi:getFriendTb())
				self.friendNum = #self.friendTb
				if self.friendNum==0 then
					self.noLb:setVisible(true)
				else
					self.noLb:setVisible(false)
				end
          		self.tv:reloadData()
			end
		end
		socketHelper:friendsList(callbackList)
	end
end

function sendRedBagSelectFriendDialog:dispose()
	self.pid=nil
	self.friendTb=nil
	self.noLb=nil
	self.cellHeight=nil
	self.friendNum = nil
	self.selectNumPromptLb = nil
	self.hasRedBagNumLb = nil
end