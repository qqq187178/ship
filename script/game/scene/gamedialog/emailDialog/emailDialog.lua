emailDialog=commonDialog:new()

function emailDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.normalHeight=100
	self.writeBtn=nil
	self.deleteBtn=nil
	self.hasReadBtn=nil -- 全部设为已读的按钮
	self.unreadLabel=nil
	self.totalLabel=nil
	self.tvHeight=nil
	self.canClick=true
	self.mailClick=0
	self.noEmailLabel=nil
	
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.emailTab1=nil
    self.emailTab2=nil
    self.emailTab3=nil
    require "luascript/script/game/scene/gamedialog/emailDialog/emailDialogTab1"
    require "luascript/script/game/scene/gamedialog/emailDialog/emailDialogTab2"
    require "luascript/script/game/scene/gamedialog/emailDialog/emailDialogTab3"
    require "luascript/script/game/scene/gamedialog/emailDetailDialog"
    --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/newLetterImage.plist")
    return nc
end

--设置或修改每个Tab页签
function emailDialog:resetTab()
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

		 local unreadNum=emailVoApi:getHasUnread(index)
		 if unreadNum>0 then
			 self:setTipsVisibleByIdx(true,index,unreadNum)
		 else
			 self:setTipsVisibleByIdx(false,index)
		 end
    end
end

--设置对话框里的tableView
function emailDialog:initTableView()
	self.tvHeight=self.bgLayer:getContentSize().height-290
	
	self.noEmailLabel=GetTTFLabel(getlocal("noEmails"),30)
	self.noEmailLabel:setPosition(ccp(G_VisibleSizeWidth/2,110 + self.tvHeight/2))
	self.noEmailLabel:setColor(G_ColorGray)
	self.bgLayer:addChild(self.noEmailLabel)
	self.noEmailLabel:setVisible(false)
	
    -- local function callBack(...)
    --    return self:eventHandler(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
 	-- self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-50,self.tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    --self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setPosition(ccp(50,115))
    --self.bgLayer:addChild(self.tv,2)
    -- self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end

function emailDialog:switchTag(type)
    if type==1 and self.emailTab1==nil then
        self.emailTab1=emailDialogTab1:new()
        self.layerTab1=self.emailTab1:init(self.layerNum,0,self)
        self.bgLayer:addChild(self.layerTab1)
    end
    if type==2 and self.emailTab2==nil then
        self.emailTab2=emailDialogTab2:new(self)
        self.layerTab2=self.emailTab2:init(self.layerNum,1,self)
        self.bgLayer:addChild(self.layerTab2)
    end
    if type==3 and self.emailTab3==nil then
        self.emailTab3=emailDialogTab3:new()
        self.layerTab3=self.emailTab3:init(self.layerNum,2,self)
        self.bgLayer:addChild(self.layerTab3)
    end

	if type==1 then
		if self.layerTab1 then
	        self.layerTab1:setPosition(ccp(0,0))
	        self.layerTab1:setVisible(true)
		end
		if self.layerTab2 then
	        self.layerTab2:setPosition(ccp(999333,0))
	        self.layerTab2:setVisible(false)
		end
		if self.layerTab3 then
	        self.layerTab3:setPosition(ccp(999333,0))
	        self.layerTab3:setVisible(false)
		end
	elseif type==2 then
		if self.layerTab1 then
	        self.layerTab1:setPosition(ccp(999333,0))
	        self.layerTab1:setVisible(false)
		end
		if self.layerTab2 then
	        self.layerTab2:setPosition(ccp(0,0))
	        self.layerTab2:setVisible(true)
		end
		if self.layerTab3 then
	        self.layerTab3:setPosition(ccp(999333,0))
	        self.layerTab3:setVisible(false)
		end
	elseif type==3 then
		if self.layerTab1 then
	        self.layerTab1:setPosition(ccp(999333,0))
	        self.layerTab1:setVisible(false)
		end
		if self.layerTab2 then
	        self.layerTab2:setPosition(ccp(999333,0))
	        self.layerTab2:setVisible(false)
		end
		if self.layerTab3 then
	        self.layerTab3:setPosition(ccp(0,0))
	        self.layerTab3:setVisible(true)
		end
	end
end
function emailDialog:hideEmailTabAll()
	if self.layerTab1 then
        self.layerTab1:setPosition(ccp(999333,0))
        self.layerTab1:setVisible(false)
	end
	if self.layerTab2 then
        self.layerTab2:setPosition(ccp(999333,0))
        self.layerTab2:setVisible(false)
	end
	if self.layerTab3 then
        self.layerTab3:setPosition(ccp(999333,0))
        self.layerTab3:setVisible(false)
	end
	if self.deleteBtn then
		self.deleteBtn:setEnabled(false)
	end
	-- if self.unreadLabel then
	-- 	self.unreadLabel:setString(getlocal("email_unread_num",{0}))
	-- end
	-- if self.totalLabel then
	-- 	self.totalLabel:setString(getlocal("email_total_num",{0}))
	-- end
end

function emailDialog:getDataByType(type)
	self:hideEmailTabAll()
	if type==nil then
		type=self.selectedTabIndex+1
	end	
	local flag=emailVoApi:getFlag(type)
	local function showEmailList(fn,data)
		if base:checkServerData(data)==true then
			if self and self.bgLayer then
				self:switchTag(self.selectedTabIndex+1)
				self:refresh(self.selectedTabIndex+1)
				--self.canClick=true
			end
		end
	end
	if self.noEmailLabel then
		self.noEmailLabel:setVisible(false)
	end
	if flag==nil or flag==-1 then
		socketHelper:emailList(type,0,0,showEmailList,1,true)
		--self.canClick=false
	elseif emailVoApi:hasMore(self.selectedTabIndex+1)==false and (emailVoApi:getNotReadNumByType(self.selectedTabIndex+1)~=emailVoApi:getHasUnread(self.selectedTabIndex+1)) then
		local mineid,maxeid=emailVoApi:getMinAndMaxEid(self.selectedTabIndex+1)
		socketHelper:emailList(type,mineid,maxeid,showEmailList,nil,true)
	else
		if self and self.bgLayer then
			self:switchTag(type)
			self:doUserHandler()
		end
	end
end
	

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function emailDialog:eventHandler(handler,fn,idx,cel)
	do return end
	if fn=="numberOfCellsInTableView" then
		local hasMore=emailVoApi:hasMore(self.selectedTabIndex+1)
		local num=emailVoApi:getNumByType(self.selectedTabIndex+1)
		if hasMore then
			num=num+1
		end
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(400,self.normalHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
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
			backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-100, self.normalHeight-2))
			backSprie:ignoreAnchorPointForPosition(false);
			backSprie:setAnchorPoint(ccp(0.5,0));
			backSprie:setTag(idx)
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:setPosition(ccp((self.bgLayer:getContentSize().width-100)/2,0));
			cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight))
			cell:addChild(backSprie,1)
			
			local moreLabel=GetTTFLabel(getlocal("showMore"),30)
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
		backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-100, self.normalHeight-2))
		backSprie:ignoreAnchorPointForPosition(false);
		backSprie:setAnchorPoint(ccp(0.5,0));
		backSprie:setTag(idx)
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(ccp((self.bgLayer:getContentSize().width-100)/2,0));
		cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight))
		cell:addChild(backSprie,1)
		
		local emailIcon
		if emailVo.isRead==1 then
			emailIcon=CCSprite:createWithSpriteFrameName("letterIconRead.png")
		else
			emailIcon=CCSprite:createWithSpriteFrameName("letterIconNoRead.png")
		end
		emailIcon:setPosition(ccp(50,self.normalHeight/2))
		cell:addChild(emailIcon,2)
		
		local fromToLabel
        local lbSize=25
        if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
            lbSize=20
        end
    	if self.selectedTabIndex==0 or self.selectedTabIndex==1 then
        	fromToLabel=GetTTFLabel(getlocal("email_from",{emailVo.from}),lbSize)
		elseif self.selectedTabIndex==2 then
			fromToLabel=GetTTFLabel(getlocal("email_to",{emailVo.to}),lbSize)
		end
		fromToLabel:setAnchorPoint(ccp(0,0))
		fromToLabel:setPosition(30+emailIcon:getContentSize().width+5,65)
		cell:addChild(fromToLabel,2)
		
		local titleStr=emailVo.title
        --[[
		if self.selectedTabIndex==1 then 
			titleStr=emailVoApi:getAttackTitle(emailVo.eid)
		end
        ]]
		if titleStr and titleStr~="" then
			local titleLabel=GetTTFLabelWrap(titleStr,25,CCSizeMake(25*16,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			titleLabel:setAnchorPoint(ccp(0,0.5))
			titleLabel:setColor(G_ColorYellow)
			cell:addChild(titleLabel,2)
			titleLabel:setPosition(30+emailIcon:getContentSize().width+5,65)
			
			fromToLabel:setPosition(30+emailIcon:getContentSize().width+5,5)
		end
		
		local timeLabel=GetTTFLabel(emailVoApi:getTimeStr(emailVo.time),25)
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

--点击tab页签 idx:索引
function emailDialog:tabClick(idx)
	--[[
	if self.canClick~=true then
		do return end
	end
	]]
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
			--self:refresh()
			self:getDataByType(idx+1)
			--[[
			local function showEmailList(fn,data)
				if base:checkServerData(data)==true then
					self:refresh()
				end
			end
			local flag=emailVoApi:getFlag(idx+1)
			if flag==nil or flag==-1 then
				socketHelper:emailList(idx+1,0,0,showEmailList,1)
			else
				self:refresh()
			end
			]]
		else
			v:setEnabled(true)
		end
    end
end

--用户处理特殊需求,没有可以不写此方法
function emailDialog:doUserHandler()
	local function operateHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        
		if tag==11 then
			local layerNum=self.layerNum+1
	        local td=emailDetailDialog:new(layerNum)
	        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("email_write"),false,layerNum)
	        sceneGame:addChild(dialog,layerNum)
		elseif tag==12 then
			local function callBack1()
				local function deleteEmailCallback(fn,data)
					local ret,sData = base:checkServerData(data)
                    if ret == true then
						emailVoApi:deleteByType(self.selectedTabIndex+1)
						if self.selectedTabIndex <= 1 then
                            local emails = sData.data.mail
                            emailVoApi:formatData(emails)
                        end
						self:refresh(self.selectedTabIndex+1)
						local callBackStr
						if self.selectedTabIndex==0 then 
							callBackStr=getlocal("clear_email_normal")
						elseif self.selectedTabIndex==1 then
							callBackStr=getlocal("clear_email_fight")
						elseif self.selectedTabIndex==2 then
							callBackStr=getlocal("clear_email_send")
						end
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBackStr,28)
					end
				end
				socketHelper:deleteEmail(self.selectedTabIndex+1,nil,deleteEmailCallback)
			end
			local deleteStr=""
			if self.selectedTabIndex==0 then
				deleteStr=getlocal("email_clear_confirm").."\n"..getlocal("email_clear_confirm2")
			elseif self.selectedTabIndex==1 then
				deleteStr=getlocal("report_clear_confirm")
			elseif self.selectedTabIndex==2 then
				deleteStr=getlocal("send_clear_confirm")
			end		
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack1,"",deleteStr,nil,self.layerNum+1)
		elseif tag==13 then

			local function callBackReadAll(fn,data)

				if base:checkServerData(data)==true then
					emailVoApi:setFlag(self.selectedTabIndex+1,-1)
					self:getDataByType(self.selectedTabIndex+1)
				end
			end
			socketHelper:readEmailAll(self.selectedTabIndex+1,callBackReadAll)
		elseif tag==14 then
			if base.emailRewardOneKey==1 then
				local function requestCallBack(fn,data)
					local ret,sData=base:checkServerData(data)
	                if ret==true then
                		-- 整理奖励
                        local addType = "tAllPoint"    -- 积分的总类型
                        local addKey = "pww"    -- 世界争霸积分
                        local awardTb={}
                        local rewardAll = sData.data.reward
                        if rewardAll then
                            for sk, sv in pairs(rewardAll) do
                                if tonumber(sk) == 3 then
                                    for i,v in ipairs(sv) do
                                        -- 世界争霸积分获得
                                        local addNum = tonumber(v)
                                        local name,pic,desc,id,index,eType,equipId,bgname = getItem(addKey,addType,addNum)
                                        local item = {name=name,pic=pic,desc=desc,id=id,index=index,eType=eType,equipId=equipId,bgname=bgname,
                                            type=addType,key=addKey,num=addNum}
                                        table.insert(awardTb,item)
                                    end
                                else
                                    -- 其它
                                    for ik,iv in pairs(sv) do
                                        for k,v in pairs(iv) do
                                            local reType=k
                                            for m,n in pairs(v) do
                                                local item={}
                                                if n and type(n)=="table" then
                                                    for i,j in pairs(n) do
                                                        if i=="index" then
                                                        else
                                                            local name,pic,desc,id,index,eType,equipId,bgname=getItem(i,reType)
                                                            item={name=name,num=j,pic=pic,desc=desc,id=id,type=reType,index=index,key=i,eType=eType,equipId=equipId,bgname=bgname}
                                                            table.insert(awardTb,item)
                                                        end
                                                    end
                                                else
                                                    local name,pic,desc,id,index,eType,equipId,bgname=getItem(m,reType)
                                                    item={name=name,num=n,pic=pic,desc=desc,id=id,type=reType,index=index,key=m,eType=eType,equipId=equipId,bgname=bgname}
                                                    table.insert(awardTb,item)
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                            if awardTb and SizeOfTable(awardTb)>0 then
                                for k,v in pairs(awardTb) do
                                    if v.type and v.type == addType then
                                        if v.key and v.key == addKey then
                                            worldWarVoApi:setPoint(worldWarVoApi:getPoint() + v.num)
                                        end
                                    elseif v.type and v.type ~= addType and v.num and tonumber(v.num) and tonumber(v.num)>0 then
                                        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num), nil, true,false)
                                    end
                                end
                                G_showRewardTip(awardTb, true)
                            end
                            emailVoApi:setIsRewardAll(1)
                            emailVoApi:setReadedAllFlag(1, 0)
                            emailVoApi:setCanDeleteStateByType(1, 1)
                        end
                        -- 刷新列表
                        self:refresh(self.selectedTabIndex+1)
	                end
				end
				socketHelper:emailRewardOneKey(requestCallBack)
			end
		end
        PlayEffect(audioCfg.mouseClick)
	end
	
	local posX=G_VisibleSizeWidth/2
	local posY=70
    if self==nil or self.bgLayer==nil then
        do return end
    end

    local btnNum = 3
    local btnScale = 1
    if base.emailRewardOneKey==1 then
    	btnScale = 0.8
    	btnNum = 4
    end

    local bottomMenu = CCMenu:create()
    bottomMenu:setAnchorPoint(ccp(0,0))
	bottomMenu:setPosition(0,0)
	bottomMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(bottomMenu,2)

	local posXTb = G_getIconSequencePosx(2,(G_VisibleSizeWidth-50)/btnNum,posX,btnNum)

	local btnIdx = 1
	if self.writeBtn==nil then
		self.writeBtn=GetButtonItem("letterBtnWrite.png","letterBtnWrite_Down.png","letterBtnWrite_Down.png",operateHandler,11,nil,nil)
		self.writeBtn:setPosition(posXTb[btnIdx],posY)
		self.writeBtn:setScale(btnScale)
		bottomMenu:addChild(self.writeBtn)
		self.writeBtn:setTag(11)

		btnIdx = btnIdx + 1
	end	
	
	if self.deleteBtn==nil then
		self.deleteBtn=GetButtonItem("letterBtnDelete.png","letterBtnDelete_Down.png","letterBtnDelete_Down.png",operateHandler,12,nil,nil)
		self.deleteBtn:setPosition(posXTb[btnIdx],posY)
		self.deleteBtn:setScale(btnScale)
		bottomMenu:addChild(self.deleteBtn)
		self.deleteBtn:setTag(12)

		btnIdx = btnIdx + 1
	end

	if base.emailRewardOneKey==1 and self.rewardOneKeyBtn==nil then
		self.rewardOneKeyBtn=GetButtonItem("email_reward_btn.png","email_reward_btn_down.png","email_reward_btn_down.png",operateHandler,14,nil,nil)
		self.rewardOneKeyBtn:setPosition(posXTb[btnIdx],posY)
		self.rewardOneKeyBtn:setScale(btnScale)
		bottomMenu:addChild(self.rewardOneKeyBtn)
		self.rewardOneKeyBtn:setTag(14)
		self.rewardOneKeyBtn:setEnabled(false)

		btnIdx = btnIdx + 1
	end

	if self.rewardOneKeyBtn then
		if self.selectedTabIndex==0 and emailVoApi:getReadedAllFlag(1)==1 then
			self.rewardOneKeyBtn:setEnabled(true)
		else
			self.rewardOneKeyBtn:setEnabled(false)
		end
	end

	if self.hasReadBtn==nil then
		self.hasReadBtn=GetButtonItem("emailAllReadBtn.png","emailAllReadBtn_Down.png","emailAllReadBtn_Down.png",operateHandler,13,nil,nil)
		self.hasReadBtn:setPosition(posXTb[btnIdx],posY)
		self.hasReadBtn:setScale(btnScale)
		bottomMenu:addChild(self.hasReadBtn)
		self.hasReadBtn:setTag(13)

		btnIdx = btnIdx + 1
	end

	 if self.noEmailLabel and tolua.cast(self.noEmailLabel,"CCLabelTTF") then
		self.noEmailLabel:setVisible(false)
	end
	local emailNum=emailVoApi:getNumByType(self.selectedTabIndex+1)
	if base.emailRewardOneKey==1 then
		if self.selectedTabIndex > 1 then
	        -- 其它
	        if emailNum>0 then
	            self.deleteBtn:setEnabled(true)
	        else
	            self.deleteBtn:setEnabled(false)
	            if self.noEmailLabel then
	                self.noEmailLabel:setVisible(true)
	            end
	        end
	    else
	        -- 邮件和报告单独处理
	        local emailDeleteState = emailVoApi:getCanDeleteStateByType(self.selectedTabIndex+1)
	        if emailDeleteState > 0 then
	            self.deleteBtn:setEnabled(true)
	        else
	            self.deleteBtn:setEnabled(false)
	        end
	        if self.noEmailLabel and emailNum <= 0 then
	            self.noEmailLabel:setVisible(true)
	        end
	    end
	else
		if emailNum>0 then
			self.deleteBtn:setEnabled(true)
		else
			self.deleteBtn:setEnabled(false)
			if self.noEmailLabel then
				self.noEmailLabel:setVisible(true)
			end
		end
	end

	if self.selectedTabIndex~=2 then
		--local unreadNum=emailVoApi:getNotReadNumByType(self.selectedTabIndex+1)
		local unreadNum=emailVoApi:getHasUnread(self.selectedTabIndex+1)
		if unreadNum>0 then
			self:setTipsVisibleByIdx(true,self.selectedTabIndex+1,unreadNum)
		else
			self:setTipsVisibleByIdx(false,self.selectedTabIndex+1)
		end
		
		-- if self.unreadLabel==nil then
		-- 	self.unreadLabel=GetTTFLabel(getlocal("email_unread_num",{unreadNum}),30)
		-- 	self.unreadLabel:setAnchorPoint(ccp(0.5,0))
		-- 	self.unreadLabel:setPosition(posX/2-30,posY)
		-- 	self.unreadLabel:setColor(G_ColorYellow)
		-- 	self.bgLayer:addChild(self.unreadLabel,2)
		-- else
		-- 	self.unreadLabel:setString(getlocal("email_unread_num",{unreadNum}))
		-- end
		-- self.unreadLabel:setVisible(true)
	else
		-- if self.unreadLabel then self.unreadLabel:setVisible(false) end
	end
	
	
	-- if self.totalLabel==nil then
	-- 	self.totalLabel=GetTTFLabel(getlocal("email_total_num",{emailVoApi:getTotalNumByType(self.selectedTabIndex+1)}),30)
	-- 	self.totalLabel:setAnchorPoint(ccp(0.5,0))
	-- 	self.totalLabel:setPosition(posX/2-30,posY-35)
	-- 	self.bgLayer:addChild(self.totalLabel,2)
	-- else
	-- 	self.totalLabel:setString(getlocal("email_total_num",{emailVoApi:getTotalNumByType(self.selectedTabIndex+1)}))
	-- end

end

function emailDialog:tick()
	if self.emailTab1 then
		self.emailTab1:tick()
	end
	if self.emailTab2 then
		self.emailTab2:tick()
	end
	if self.emailTab3 then
		self.emailTab3:tick()
	end
end

function emailDialog:refresh(type)
	if self~=nil then
		if type==1 and self.emailTab1 then
			self.emailTab1:refresh()
		elseif type==2 and self.emailTab2 then
			self.emailTab2:refresh()
		elseif type==3 and self.emailTab3 then
			self.emailTab3:refresh()
		else
			self:doUserHandler()
		end
	end
end

function emailDialog:dispose()
	--CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/newLetterImage.plist")
    --CCTextureCache:sharedTextureCache():removeTextureForKey("public/newLetterImage.pvr.ccz")
    if self.emailTab1~=nil then
        self.emailTab1:dispose()
    end
    if self.emailTab2~=nil then
        self.emailTab2:dispose()
    end
    if self.emailTab3~=nil then
        self.emailTab3:dispose()
    end
	
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.emailTab1=nil
    self.emailTab2=nil
    self.emailTab3=nil
	
	self.mailClick=nil
	self.canClick=nil
	self.normalHeight=nil
	self.writeBtn=nil
	self.deleteBtn=nil
	self.hasReadBtn=nil -- 全部设为已读的按钮
	self.unreadLabel=nil
	self.totalLabel=nil
	self.tvHeight=nil
	self.noEmailLabel=nil
	
    self=nil
end






