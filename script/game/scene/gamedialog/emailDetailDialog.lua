emailDetailDialog=commonDialog:new()

function emailDetailDialog:new(layerNum,type,eid,replyTarget,replyTheme,chatSender,chatReport,isAllianceEmail,receiverUId,headlinesData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.layerNum=layerNum
	self.eid=eid
    self.emailType=type
	self.target=replyTarget
	self.theme=replyTheme
	self.chatSender=chatSender
	self.chatReport=chatReport
	self.isAllianceEmail=isAllianceEmail

	self.emailReceiverUId = receiverUId--邮件接收者Uid,用于给某人发邮件使用（之前只有接受者名字，改名后没法发送）
	self.headlinesData=headlinesData 	--头条信息
	self.replayBtn=nil
	self.attackBtn=nil
	self.writeBtn=nil
	self.deleteBtn=nil
	self.sendBtn=nil
	self.feedBtn=nil
	self.isTranslate=false
	--self.textField=nil
	--self.cursorSprite=nil
	self.sendSuccess=false
	self.canSand=true
	self.txtSize=G_textSize
	self.themeBoxLabel=nil
    self.cellHight=nil
    self.awardHeight=nil

    nc.listTb = {{},{},{},{},{},{}}

    self.cellHeightTb = {}
    if G_isPressedPkg()==false then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
	else
	end
    local JidongbuduiVo = activityVoApi:getActivityVo("jidongbudui")
	if JidongbuduiVo  then
        if G_curPlatName()=="21" or G_curPlatName()=="androidarab" then
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/arabTurkeyImage.plist")
        end
        
        if G_curPlatName()=="13" or G_curPlatName()=="androidzhongshouyouko" or G_curPlatName()=="androidzsykonaver" or G_curPlatName()=="androidzsykoolleh" or G_curPlatName()=="androidzsykotstore" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("koImage/koAcIconImage.plist")

        end

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acJidongbudui.plist")
    end

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/mibaoImage.plist")

    -- 加载将领头像是因为有激活将领头像的道具
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/reportandchatimage.plist")
	require "luascript/script/game/scene/gamedialog/reportBaseShow"
	self.reportBaseShow = nil
	-- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/reportOptimizeImage.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary2.plist")
	G_ap("public/heroMinister",1)

	G_ap("public/acYlbd/acYlbdImages")

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end
--[[
playerisnotexist="目标玩家不存在,请重新输入收件人姓名。",
read_email_report_share_sucess="已成功发送战报到聊天频道",
]]

function emailDetailDialog:showPlayerInfoDialog(senderUid,senderName,userParm)
	local function 	addBlackList()
		local blackList=G_getBlackList()
		if blackList and SizeOfTable(blackList)>0 then
			for k,v in pairs(blackList) do
				if tonumber(senderUid)==tonumber(v.uid) and tostring(senderName)==tostring(v.name) then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shieldSuccess",{senderName}),28)
					do return end
				end
			end
		end
		if SizeOfTable(blackList)>=G_blackListNum then
	         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("blackListMax"),28)
	        do return end
	    end
		local function confirmHandler()
			local toBlackTb={uid=senderUid,name=senderName}
			local isSuccess=G_saveNameAndUidInBlackList(toBlackTb)
			if isSuccess==true then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shieldSuccess",{senderName}),28)
			end
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("shieldDesc",{senderName}),nil,self.layerNum+2)
	end
	local function 	addMailList()
		local blackList=G_getMailList()
		if blackList and SizeOfTable(blackList)>0 then
			for k,v in pairs(blackList) do
				if tonumber(senderUid)==tonumber(v.uid) and tostring(senderName)==tostring(v.name) then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("addMailListSuccess",{senderName}),28)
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
			socketHelper:friendsAdd(senderName,senderUid,callback)
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("addMailListSuccess",{senderName}),28)
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("mailListDesc",{senderName}),nil,self.layerNum+2)
	end
	local content1=getlocal("player_message_info_name",{senderName,userParm.level,playerVoApi:getRankName(userParm.rank)})
	local content2=getlocal("player_message_info_power").."    "..FormatNumber(userParm.fc)
	--是否有联盟
	if userParm.alliancename then
		content3=getlocal("player_message_info_alliance").."    "..userParm.alliancename
	else
		content3=getlocal("player_message_info_alliance").."    "..getlocal("alliance_info_content")
	end
	local content={{content1,30},{content2,25},{content3,25}}
	local pic={userParm.pic}
	if userParm.pic2 and type(userParm.pic2) == "table" and SizeOfTable(userParm.pic2) > 0 then
		for i=1,SizeOfTable(userParm.pic2) do
	    	pic[i+1] = userParm.pic2[i]
	    end
	end
	local rank=userParm.rank
	local serverWarRank=userParm.wr or 0
	local startTime=userParm.st or 0
	if senderUid==playerVoApi:getUid() then
	    pic = {playerVoApi:getPic()}
	    local photoBoxAdd = playerVoApi:getPicOther()
	    if photoBoxAdd then
		    for i=1,SizeOfTable(photoBoxAdd) do
		    	pic[i+1] = photoBoxAdd[i]
		    end
		end

		local card, cardCd = playerVoApi:getUsingCard()
		if card then
			pic[5] = {card, cardCd}
		end
	end
	smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png",CCSizeMake(550,450),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),nil,nil,nil,nil,getlocal("player_message_info_title"),content,nil,self.layerNum+1,1,nil,nil,nil,pic,getlocal("shield"),addBlackList,getlocal("addFriend"),addMailList,rank,serverWarRank,startTime,nil,senderUid)
end

--显示战报的保存标签相关信息
function emailDetailDialog:showReportLock()
	if self.emailType == 2 then
        
        --聊天战报不显示锁定标签
		if self.chatReport then
			do return end
		end

		local report=emailVoApi:getReport(self.eid)
		if report==nil then
			do return end
		end
		local emailVo=emailVoApi:getEmailByEid(2,self.eid)
		if emailVo==nil then
			do return end
		end
		local rtype=report.type
		if base.lockEmail == 1 and rtype==1 then--战斗报告
			local lockMenu=CCMenu:create()
		    local switchSp1 = CCSprite:createWithSpriteFrameName("unlockBtn.png")
		    local switchSp2 = CCSprite:createWithSpriteFrameName("unlockBtn.png")
		    local menuItemSp1 = CCMenuItemSprite:create(switchSp1,switchSp2)
		    local switchSp3 = CCSprite:createWithSpriteFrameName("lockBtn.png")
		    local switchSp4 = CCSprite:createWithSpriteFrameName("lockBtn.png")
		    local menuItemSp2 = CCMenuItemSprite:create(switchSp3,switchSp4)
		    local lockItem = CCMenuItemToggle:create(menuItemSp1)
		    lockItem:addSubItem(menuItemSp2)
		    lockItem:setAnchorPoint(CCPointMake(0.5,0.5))
		    lockItem:setPosition(0,0)
		    local function updateLockState(fn,data)
		    	local ret,sData=base:checkServerData(data)
                if ret==true then
                    emailVoApi:setChangeLockState(self.eid)
                    self:updateReportLockState()
                    print("更改锁定状态成功",emailVo.lockState)
                end
                lockItem:setSelectedIndex(emailVo.lockState)
		    end

		    local function changeHandler()
		    	local maxNum = playerVoApi:getMaxLockReportNum()--玩家当前vip可以锁定的战报数
				local currentNum = playerVoApi:getLockReportNum()-- 玩家当前已锁定的战报数
				local mlock = 0--mlock=0解锁  mlock=1 锁定 
		    	if emailVo.lockState == 0 then
		    		mlock = 1
		    	elseif emailVo.lockState == 1 then
		    		mlock = 0
		    	end
		    	if mlock == 0 then -- 解锁
                    socketHelper:reportLock(self.eid,mlock,updateLockState)
                elseif mlock == 1 then-- 锁定
                    if maxNum > 0 and currentNum < maxNum then
				        socketHelper:reportLock(self.eid,mlock,updateLockState)
				    else
				    	if maxNum > 0 then
					    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("report_lockedMax"),30)
				    	else
				    		local needVip = playerVoApi:getLockReportVip()
				    		if needVip and needVip > 0  then
						    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("report_lockOpenVip",{needVip}),30)
				    	    end
				    	end
				    	lockItem:setSelectedIndex(emailVo.lockState)
				    end
		    	end
				
		    end
		    lockItem:registerScriptTapHandler(changeHandler)
		    lockMenu:addChild(lockItem)
		    lockMenu:setPosition(ccp(55,self.bgLayer:getContentSize().height-40))
		    lockMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		    self.bgLayer:addChild(lockMenu,3)
		    lockItem:setSelectedIndex(emailVo.lockState)
			self:updateReportLockState()
		end
	end
end


function emailDetailDialog:updateReportLockState()
	local maxNum = playerVoApi:getMaxLockReportNum()
	local currentNum = playerVoApi:getLockReportNum()
	if self.LockSchedule == nil then
		self.LockSchedule = GetTTFLabel(getlocal("scheduleChapter",{currentNum,maxNum}),20)
	    self.LockSchedule:setAnchorPoint(ccp(0.5,0))
	    self.LockSchedule:setPosition(ccp(55,self.bgLayer:getContentSize().height-76))
	    self.bgLayer:addChild(self.LockSchedule,4)
	else
		self.LockSchedule:setString(getlocal("scheduleChapter",{currentNum,maxNum}))
	end
end

--设置对话框里的tableView
function emailDetailDialog:initTableView()
	local emailVo=nil
	if self.eid and self.emailType then
		emailVo=emailVoApi:getEmailByEid(self.emailType,self.eid)
	end

	local headSprieH = 122--上面部分的高度
    if emailVo  and self.emailType==1 and (tostring(emailVo.sender)~="0" and tostring(emailVo.sender)~="1" and tostring(emailVo.sender)~="2") then
       headSprieH = 170
    end

    local report
	if self.chatReport then
		report=self.chatReport--在聊天界面查看战报直接传入战报信息
	elseif emailVo then
		report=emailVoApi:getReport(emailVo.eid)
	end

	if self.emailType == 2 then -- 侦查报告隐藏边框
		self.panelLineBg:setVisible(false)
	end

    if report and report.type == 1 then
		self.reportBaseShow = reportBaseShow:new(self.layerNum,self.chatSender,1,report,self)
		self.reportBaseShow:initData()
	end

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-36))
	self.panelLineBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-98))
	
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-60-headSprieH),nil)
    self.tv:setPosition(ccp(0,90))
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)

	local hSpaceTop = 80 -- 个人邮件中主题显示高度（占用tv高度）

	

	if report and report.type == 1 then
	    self.tv:setPosition(ccp(15,90))
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
		if self.reportBaseShow then
			self.reportBaseShow:setTv(self.tv)
		end
	end

	if report and self.emailType==2 then
		if report.type==3 then
			local returnStr=""
			local allianceName=""
			if report.allianceName and report.allianceName~="" then
				allianceName=getlocal("report_content_alliance",{report.allianceName})
			end
			if report.returnType==1 then
				returnStr=getlocal("return_content_protected_tip",{report.name..allianceName,report.place.x,report.place.y})
			elseif report.returnType==2 then
				returnStr=getlocal("return_content_moved_tip",{report.place.x,report.place.y})
			elseif report.returnType==3 then
				returnStr=getlocal("return_content_tip",{G_getIslandName(report.islandType),report.level,report.place.x,report.place.y})
			elseif report.returnType==4 then
				returnStr=getlocal("return_content_tip_1",{G_getIslandName(report.islandType),report.level,report.place.x,report.place.y})
            elseif report.returnType==5 then
                returnStr=getlocal("return_content_tip_2",{report.name..allianceName,report.place.x,report.place.y})
            elseif report.returnType==6 then
                returnStr=getlocal("return_content_tip_3")
            elseif report.returnType==7 then
                returnStr=getlocal("return_content_tip_4")
            elseif report.returnType==8 then
                returnStr=getlocal("heroTrial_returnReportMsg")
			elseif report.returnType==9 then
            	local rebel=report.rebel or {}
            	local rebelLv,rebelID=rebel.rebelLv or 1,rebel.rebelID or 1
            	local target=G_getIslandName(report.islandType,nil,rebelLv,rebelID)
                returnStr=getlocal("return_content_tip_9",{target,report.place.x,report.place.y})
			elseif report.returnType==10 then -- 军团领地搬家，目标消失
				returnStr=getlocal("return_content_tip_6")
			elseif report.returnType==11 then -- 军团领地搬家，部队被遣返
				returnStr=getlocal("return_content_tip_7")
			elseif report.returnType==12 then -- 军团领地 维护期不让采集
				returnStr=getlocal("return_content_tip_8")
			elseif report.returnType==13 then -- 军团领地 当日采集次数达到上限
				returnStr=getlocal("return_content_tip_9")
			elseif report.returnType>=14 and report.returnType<=24 then -- 海域战争 部队异常返回
				returnStr=getlocal("return_content_tip_"..report.returnType)
			elseif report.returnType == 100 then--部队到达时入侵军已被消灭
				returnStr=getlocal("invader_email_returnReportMsg1")
			elseif report.returnType == 101 then--部队到达时保卫期已结束
				returnStr=getlocal("invader_email_returnReportMsg2")
			end
			local msgLabel=GetTTFLabelWrap(returnStr,G_textSize,CCSizeMake(self.bgLayer:getContentSize().width-50, 30*10),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			msgLabel:setAnchorPoint(ccp(0,1))
			msgLabel:setPosition(ccp(25,self.bgLayer:getContentSize().height-110))
			self.bgLayer:addChild(msgLabel,2)
			self.target=report.name
		else
			local isAttacker=emailVoApi:isAttacker(report,self.chatSender)
			if ((isAttacker and report.isVictory==1 and report.islandType==6) or (isAttacker==false and report.isVictory~=1)) and self.chatSender==nil then
				if G_isShowShareBtn() then
					self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-110-headSprieH))
					G_showLoginLoading(nil,false)
					self.tv:reloadData()
					G_cancleLoginLoading()
						
				    self.tv:setPosition(ccp(25,140))
					self.tv:setAnchorPoint(ccp(0,0))
					self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)

					if report and report.type == 1 then
					    self.tv:setPosition(ccp(15,140))
						self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
						if self.reportBaseShow then
							self.reportBaseShow:setTv(self.tv)
						end
					end
				end
			end
		    self.bgLayer:addChild(self.tv,2)
		    self.tv:setMaxDisToBottomOrTop(120)
			
			if report.type==2 then
				self.target=report.defender.name
			elseif report.type==1 then
				selfId=playerVoApi:getUid()
				if selfId==report.defender.id then--我们的基地被攻击
					self.target=report.attacker.name
					self.emailReceiverUId = report.attacker.id
				elseif selfId==report.attacker.id then--我们攻击了别人的基地或矿点（分有人或无人驻守）
					if report.islandType==6 then
						self.target=report.defender.name
						self.emailReceiverUId = report.defender.id
					elseif report.islandType<6 then
						if report.islandOwner>0 then
							self.target=report.defender.name
							self.emailReceiverUId = report.defender.id
						end
					end
				end
			end
		end
	else
		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local function touch1(hd,fn,idx)

		end

		local headSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,touch1)
	    headSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, headSprieH))
	    headSprie:ignoreAnchorPointForPosition(false)
	    headSprie:setAnchorPoint(ccp(0,0))
	    headSprie:setIsSallow(false)
	    headSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		headSprie:setPosition(ccp(20, self.bgLayer:getContentSize().height-95-headSprieH))
	    self.bgLayer:addChild(headSprie,1)
		
		local function touch2(hd,fn,idx)
			--if self.tv:getIsScrolled()==false and self.textField then
			--if self.tv:getIsScrolled()==false then
				PlayEffect(audioCfg.mouseClick)
				--self.textField:attachWithIME()
				if self.eid and (self.emailType==1 or self.emailType==3) then
				else
				if self.editBox then
			        self.editBox:setVisible(true)
					self.editBox:setText(textValue)
				end
				end
				--[[
				if ifNotShowBoxBg then
					textLabel:setVisible(false)
				end
				]]
			--end
		end
		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",capInSet,touch2)
	    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, self.bgLayer:getContentSize().height-165-headSprieH))
	    backSprie:ignoreAnchorPointForPosition(false)
	    backSprie:setAnchorPoint(ccp(0,0))
	    backSprie:setIsSallow(false)
	    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		backSprie:setPosition(ccp(20, 75))
	    self.bgLayer:addChild(backSprie,1)
		
		if self.eid==nil then
			--输入框--------------------------------
			local textLabel=GetTTFLabelWrap("",30,CCSizeMake(backSprie:getContentSize().width-20,backSprie:getContentSize().height-20),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			textLabel:setAnchorPoint(ccp(0,1))
			textLabel:setPosition(ccp(10,backSprie:getContentSize().height-10))
			backSprie:addChild(textLabel,2)

			self.textValue=textLabel:getString()
			if self.textValue==nil then
				self.textValue=""
			end
			local function tthandler()
		
		    end
		    local function callBackHandler(fn,eB,str,type)
				--if type==0 then  --开始输入
					--eB:setText(textValue)
				if type==1 then  --检测文本内容变化
					if str==nil then
						self.textValue=""
					else
						self.textValue=str
						if changeCallback then
							local txt=changeCallback(fn,eB,str,type)
							if txt then
								self.textValue=txt
								eB:setText(self.textValue)
							end
						end
					end
		            textLabel:setString(self.textValue)
				elseif type==2 then --检测文本输入结束
					eB:setVisible(false)
					--屏蔽字
					self.textValue=keyWordCfg:keyWordsReplace(self.textValue)
					textLabel:setString(self.textValue)
					eB:setText(self.textValue)
				end
		    end
			
		    local xScale,yScale=G_getEditLabScale()
			local size=CCSizeMake(backSprie:getContentSize().width,50)
			local xBox=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler)
		    self.editBox=CCEditBox:createForLua(size,xBox,nil,nil,callBackHandler)
			self.editBox:setFont(textLabel.getFontName(textLabel),yScale*textLabel.getFontSize(textLabel)/2)
			self.editBox:setMaxLength(300)
			self.editBox:setText(self.textValue)
			self.editBox:setAnchorPoint(ccp(0,0))
			self.editBox:setPosition(ccp(0,220))

            self.editBox:setInputFlag(CCEditBox.kEditBoxInputFlagInitialCapsSentence)
			self.editBox:setInputMode(CCEditBox.kEditBoxInputModeSingleLine)

		    self.editBox:setVisible(false)
		    backSprie:addChild(self.editBox,3)


			----------------------------------
			if self.headlinesData and SizeOfTable(self.headlinesData)>0 then
				self.editBox:setMaxLength(100)
				self:addHeadlines(backSprie,backSprie:getContentSize().height-250,backSprie:getContentSize().height-240,self.headlinesData)
			end
		elseif emailVo and emailVo.headlinesData and SizeOfTable(emailVo.headlinesData)>0 then
			if (emailVo.sender==1 or emailVo.sender==0) then
				self:addHeadlines(backSprie,backSprie:getContentSize().height-20,backSprie:getContentSize().height-10,emailVo.headlinesData)
			else
				self:addHeadlines(backSprie,backSprie:getContentSize().height-250,backSprie:getContentSize().height-240,emailVo.headlinesData)
			end
		end
        
    	if emailVo and self.emailType==1 and (tostring(emailVo.sender)~="0" and tostring(emailVo.sender)~="1" and tostring(emailVo.sender)~="2") then
            local function showDetail()
				return self:showPlayerInfoDialog(emailVo.sender,emailVo.from,emailVo.userParm)
			end
			local detailItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",showDetail,nil,getlocal("email_showDetail"),25)
			local detailBtn=CCMenu:createWithItem(detailItem)
			detailBtn:setTouchPriority(-(self.layerNum-1)*20-2)
			detailBtn:setPosition(ccp(headSprie:getContentSize().width-(detailItem:getContentSize().width*0.8)/2 - 10,20+(detailItem:getContentSize().height * 0.8)/2))
			headSprie:addChild(detailBtn)
			detailItem:setScale(0.8)

			if base.ifChatTransOpen==1 then
				local function translateFun()
					if self.isTranslate==true then
						self.isTranslate=false
						self.switchLb:setString(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}))
					else
						self.isTranslate=true
						self.switchLb:setString("["..getlocal("translate_origin").."]")
					end
					
					local recordPoint=self.tv:getRecordPoint()
				    self.tv:reloadData()
				    self.tv:recoverToRecordPoint(recordPoint)

				end

				local switchLb
				if self.isTranslate==true then
					switchLb=GetTTFLabel("["..getlocal("translate_origin").."]",16)
				else
					switchLb=GetTTFLabel(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}),16)
				end
				switchLb:setTag(823)
				switchLb:setColor(ccc3(0,219,160))
				switchLb:setAnchorPoint(ccp(1,0.5))
				self.switchLb=switchLb

				local transBtn=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),translateFun)
				transBtn:setContentSize(CCSizeMake(switchLb:getContentSize().width + 40,40))
				transBtn:setTouchPriority(-(self.layerNum-1)*20-3)
				transBtn:setAnchorPoint(ccp(1,0.5))
				transBtn:setOpacity(0)
				transBtn:setPosition(G_VisibleSizeWidth-65,100)
				self.bgLayer:addChild(transBtn,5)

				switchLb:setAnchorPoint(ccp(1,0.5))
				switchLb:setPosition(transBtn:getContentSize().width - 5,20)
				transBtn:addChild(switchLb)
                
				local transIcon = CCSprite:createWithSpriteFrameName("translateBtn1.png")
				transIcon:setAnchorPoint(ccp(0,0.5))
				transIcon:setPosition(transBtn:getContentSize().width,20)
				transBtn:addChild(transIcon)
			end

			local userParm = emailVo.userParm

			local picDeleteH = 30--头像向下移动的高度
			-- local photoSp = playerVoApi:getPlayerPhotoSpById(userParm.pic)--新版人物头像
			local photoSp = playerVoApi:getPlayerPhotoSpGroup(userParm.pic,{userParm.bpic,userParm.apic},"Icon_BG.png",nil,nil,nil)
			photoSp:setAnchorPoint(ccp(0.5,0.5))
			local photoSpSize = 90
			photoSp:setScale(photoSpSize/photoSp:getContentSize().width)
			photoSp:setPosition(10+ photoSpSize/2,headSprieH/2+photoSpSize/2+5-picDeleteH)
			headSprie:addChild(photoSp,3)

			-- if userParm.bpic or userParm.apic then
			-- 	local posTb = {ccp(photoSp:getPositionX(),photoSp:getPositionY()),ccp(photoSp:getPositionX() - photoSpSize/2,photoSp:getPositionY()+photoSpSize/2)}
			-- 	playerVoApi:createPhotoOthers({userParm.bpic,userParm.apic},posTb,photoSpSize,4,headSprie)     
			-- end
            if userParm.vip and tonumber(userParm.vip) >= 0 then
				local vipPic = "Vip"..userParm.vip..".png"
			    local vipSp = CCSprite:createWithSpriteFrameName(vipPic)
			    vipSp:setAnchorPoint(ccp(0.5,0.5))
			    vipSp:setPosition(10+photoSpSize/2,headSprieH/2-vipSp:getContentSize().height/2-5-picDeleteH)
			    headSprie:addChild(vipSp)
			end
            

            local startX = 10+photoSpSize + 10
            local startY = 20

		    local allianceLabel=GetTTFLabel(getlocal("alliance_list_scene_name")..":",25)
		    allianceLabel:setPosition(startX,startY)
		    allianceLabel:setAnchorPoint(ccp(0,0))
		    headSprie:addChild(allianceLabel)
		    allianceLabel:setColor(G_ColorGreen)

		    local allianceName = userParm.alliancename
		    if allianceName == nil then
            	allianceName = getlocal("email_zanwu")
            end

            local allianceNameLabel=GetTTFLabel(allianceName,25)
            allianceNameLabel:setAnchorPoint(ccp(0,0.5))
		    allianceNameLabel:setPosition(startX + allianceLabel:getContentSize().width+5,startY + allianceLabel:getContentSize().height/2)
		    headSprie:addChild(allianceNameLabel)
		    allianceNameLabel:setColor(G_ColorGreen)


            local level = userParm.level
            local levelY = startY + allianceLabel:getContentSize().height + 10
			local levelLb = GetTTFLabel(getlocal("fightLevel",{level}),25)
			levelLb:setAnchorPoint(ccp(0,0.5))
			levelLb:setPosition(startX,levelY+levelLb:getContentSize().height/2)
			headSprie:addChild(levelLb)
			levelLb:setColor(G_ColorGreen)


			local rankNameLb = GetTTFLabel("("..playerVoApi:getRankName(userParm.rank)..")",25)
			rankNameLb:setAnchorPoint(ccp(0,0.5))
			rankNameLb:setPosition(ccp(startX+levelLb:getContentSize().width+5,levelY+rankNameLb:getContentSize().height/2))
			headSprie:addChild(rankNameLb,2)
			rankNameLb:setColor(G_ColorGreen)


			local rankPic=playerVoApi:getRankIconName(userParm.rank)
			local rankSize = 25
			if rankPic then
				local rankSp=CCSprite:createWithSpriteFrameName(rankPic)
				if rankSp then
	                rankSp:setScale(rankSize/rankSp:getContentSize().width)
	                rankSp:setPosition(startX+levelLb:getContentSize().width+rankNameLb:getContentSize().width+rankSize/2+10,levelY+rankSize/2)
	                headSprie:addChild(rankSp)
	            end
            end


            local themeSize=25
            if G_getCurChoseLanguage()=="nl" then
                themeSize=20
            end
            local themeLabel=GetTTFLabelWrap(getlocal("email_theme")..":"..emailVo.title,themeSize,CCSizeMake(backSprie:getContentSize().width-10,hSpaceTop),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			themeLabel:setAnchorPoint(ccp(0.5,0.5))
			themeLabel:setPosition(backSprie:getContentSize().width/2,backSprie:getContentSize().height-hSpaceTop/2)
			backSprie:addChild(themeLabel)

            local lineSp = CCSprite:createWithSpriteFrameName("chatLine.png")
	        lineSp:setAnchorPoint(ccp(0.5,0))
	        lineSp:setPosition(backSprie:getContentSize().width/2,backSprie:getContentSize().height-hSpaceTop)
	        lineSp:setScaleY(2)
	        lineSp:setScaleX((backSprie:getContentSize().width-10)/lineSp:getContentSize().width)
	        backSprie:addChild(lineSp)
		else
            local textSize=G_t5
            if G_getCurChoseLanguage()=="nl" then
                textSize=20
            end
			if self.eid ~= nil then -- 查看邮件的话这里不再通过点击按钮打开好友列表
				local targetLabel=GetTTFLabelWrap(getlocal("email_receiver"),G_getLS(25,20),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				if emailVo and self.emailType==1 then
					targetLabel=GetTTFLabelWrap(getlocal("email_sender"),G_getLS(25,20),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				end
				targetLabel:setPosition(60,85)
				headSprie:addChild(targetLabel)
			end
			local themeLabel=GetTTFLabel(getlocal("email_theme"),textSize)
			themeLabel:setPosition(60,35)
			headSprie:addChild(themeLabel,2)
			
		end
        
	    local function tthandler()
	    end
		if self.eid==niG_midBtnColorl then
			--只有写邮件的话可以打开好友列表
			local function showMailList()
				local function showMailListDialog()
					require "luascript/script/game/scene/gamedialog/chatDialog/mailListDialog"
		            local vrd=mailListDialog:new()
		            local vd = vrd:init(2,self,self.layerNum+1)
				end
	            require "luascript/script/game/gamemodel/friends/friendMailVoApi"
		        friendMailVoApi:showFriendListDialog(showMailListDialog)
			end
			local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",showMailList,nil,"",25)
			local okBtn=CCMenu:createWithItem(okItem)
			okBtn:setTouchPriority(-(self.layerNum-1)*20-2)
			okBtn:setPosition(ccp(60,85))
			headSprie:addChild(okBtn)
			okItem:setScale(0.6)
	        local textSize=25+5
	        local targetLabel=GetTTFLabelWrap(getlocal("email_receiver"),textSize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			if emailVo and self.emailType==1 then
				targetLabel=GetTTFLabelWrap(getlocal("email_sender"),G_getLS(25,20),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			end
			targetLabel:setPosition(getCenterPoint(okItem))
			okItem:addChild(targetLabel,2)
			targetLabel:setColor(G_midBtnColor)

		    local function callBackTargetHandler(fn,eB,str)
				if str==nil then
					self.target=""
					do return end
				end
			 	self.target=str
		    end
		    local editTargetBox=LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10,10,5,5),tthandler)
			editTargetBox:setContentSize(CCSizeMake(headSprie:getContentSize().width/4*3,50))
		    editTargetBox:setIsSallow(false)
		    editTargetBox:setTouchPriority(-(self.layerNum-1)*20-4)
			editTargetBox:setPosition(ccp(headSprie:getContentSize().width/2+40,85))
		    self.targetBoxLabel=GetTTFLabel("",25)
			self.targetBoxLabel:setAnchorPoint(ccp(0,0.5))
		    self.targetBoxLabel:setPosition(ccp(10,editTargetBox:getContentSize().height/2))
			if self.target then
				self.targetBoxLabel:setString(self.target)
			end
			local customEditBox=customEditBox:new()
			local length=12
			local function clickCanWriteTarget()
				if self.isAllianceEmail then
					return true	--军团邮件收件人不能编辑
				end
				return false
			end
			customEditBox:init(editTargetBox,self.targetBoxLabel,"mail_input_bg.png",nil,-(self.layerNum-1)*20-4,length,callBackTargetHandler,nil,nil,nil,clickCanWriteTarget)
		    headSprie:addChild(editTargetBox,2)
			
			
		    local function callBackThemeHandler(fn,eB,str)
				if str==nil then
					self.theme=""
					do return end
				end
			 	self.theme=str
		    end
		    local editThemeBox=LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10,10,5,5),tthandler)
			editThemeBox:setContentSize(CCSizeMake(headSprie:getContentSize().width/4*3,50))
		    editThemeBox:setIsSallow(false)
		    editThemeBox:setTouchPriority(-(self.layerNum-1)*20-4)
			editThemeBox:setPosition(ccp(headSprie:getContentSize().width/2+40,35))
		    self.themeBoxLabel=GetTTFLabel("",25)
			self.themeBoxLabel:setAnchorPoint(ccp(0,0.5))
		    self.themeBoxLabel:setPosition(ccp(10,editThemeBox:getContentSize().height/2))
			if self.theme then
                self.theme=getlocal("email_receiver_reply")..self.theme
                self.themeBoxLabel:setString(self.theme)
			end
			local customEditBox=customEditBox:new()
			local length=12
			customEditBox:init(editThemeBox,self.themeBoxLabel,"mail_input_bg.png",nil,-(self.layerNum-1)*20-4,length,callBackThemeHandler,nil,nil)
		    headSprie:addChild(editThemeBox,2)
			
			local bHeight=self.bgLayer:getContentSize().height-220
			backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
		else
			if self.eid and (self.emailType==1 or self.emailType==3) then
				if self.emailType==1 and emailVo and emailVo.gift and emailVo.gift>=1 then
					local hSpace=260
					self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-180-headSprieH-hSpace))
					G_showLoginLoading(nil,false)
					self.tv:reloadData()
					G_cancleLoginLoading()
				    self.tv:setPosition(ccp(25,82+hSpace))


				    local capInSet = CCRect(20, 20, 10, 10)
				    if emailVo.gift~=4 then
					    local function touch(hd,fn,idx)

					    end
				        local headBg=LuaCCSprite:createWithSpriteFrameName("newUI_titleBkg1.png",touch)
				        headBg:ignoreAnchorPointForPosition(false)
				        headBg:setAnchorPoint(ccp(0,1))
				        headBg:setIsSallow(false)
				        headBg:setTouchPriority(-(self.layerNum-1)*20-1)
				        headBg:setPosition(ccp(0,hSpace))
				        backSprie:addChild(headBg,3)

				        local giftLb=GetTTFLabel(getlocal("gift_box"),25)
				        giftLb:setAnchorPoint(ccp(0.5,0.5))
				        giftLb:setPosition(ccp(headBg:getContentSize().width/2,headBg:getContentSize().height/2))
				        headBg:addChild(giftLb)
			        end

			        local iconSize=100
			        local space=15
			        local rewardTb={}
			        local awardTb={}
			        local worldWarPoint=emailVo.worldWarPoint
			        if emailVo.gift==3 and worldWarPoint and worldWarPoint>0 then
			        	local pointLb=GetTTFLabelWrap(getlocal("world_war_rank_reward_point",{worldWarPoint}),25,CCSizeMake(backSprie:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
						pointLb:setAnchorPoint(ccp(0.5,0.5))
						pointLb:setPosition(backSprie:getContentSize().width/2,145)
						backSprie:addChild(pointLb,2)
					elseif emailVo.gift==5 then
						if emailVo.reward then
							awardTb = emailVo.reward
						end
			        else
				        if emailVo.reward then
				        	for k,v in pairs(emailVo.reward) do
				        		local reType=k
				        		local iconNum=SizeOfTable(v)
				        		for m,n in pairs(v) do
				        			local item={}
				        			local isFlick=0
				        			if emailVo.flick and emailVo.flick[m] and tonumber(emailVo.flick[m]) and tonumber(emailVo.flick[m])>0 then
				        				isFlick=1
				        				-- for i,j in pairs(emailVo.flick) do
				        				-- 	if m==j then
				        				-- 		isFlick=1
				        				-- 	end
				        				-- end
				        			end
				        			if n and type(n)=="table" then
					        			for i,j in pairs(n) do
					        				if i~="index" then
					        					local name,pic,desc,id,index,eType,equipId,iconbg,mpic,descParam=getItem(i,reType)
					        					item={name=name,num=j,pic=pic,desc=desc,id=id,descParam=descParam,type=reType,index=index,key=i,eType=eType,equipId=equipId,iconbg=iconbg,mPic=mpic}
					        					table.insert(awardTb,item)
					        					table.insert(rewardTb,{item=item,isFlick=isFlick})
					        				end
					        			end
					        			
					        		else
					        			local name,pic,desc,id,index,eType,equipId,iconbg,mpic,descParam=getItem(m,reType)
			        					item={name=name,num=n,pic=pic,desc=desc,id=id,descParam=descParam,type=reType,index=index,key=m,eType=eType,equipId=equipId,iconbg=iconbg,mPic=mpic}
			        					table.insert(awardTb,item)
			        					table.insert(rewardTb,{item=item,isFlick=isFlick})
					        		end
				        		end
				        	end
				        	
				        	-- local rewardTab=FormatItem(emailVo.reward)
				        	local iconNum=SizeOfTable(rewardTb)
				        	if iconNum > 5 then
				        		space = 10
				        		local tv
						        local function checkTvScroll()
						            if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
						                return true
						            end
						            return false
						        end

						        local function callBack2(handler,fn,idx,cell)
								    if fn=="numberOfCellsInTableView" then
								        return 1
								    elseif fn=="tableCellSizeForIndex" then
								        local tmpSize=CCSizeMake(iconNum * (iconSize+space),iconSize)
								        return tmpSize
								    elseif fn=="tableCellAtIndex" then
								        local cell=CCTableViewCell:new()
								        cell:autorelease()
								        local firstPosX=(iconSize+space)/2
								        for k,v in pairs(rewardTb) do
							        		local item=v.item
							        		local isFlick=v.isFlick
							        		local canClick=true
							        		if item.type=="u" then
							        			canClick=false
							        		end
							        		local icon,iconScale=G_getItemIcon(item,iconSize-20,canClick,self.layerNum+1,nil,nil,nil,nil,nil,nil,iconSize)
							        		icon:setPosition(ccp(firstPosX+(iconSize+space)*(k-1),iconSize*0.5))
							        		icon:setTouchPriority(-(self.layerNum-1)*20-3)
							        		cell:addChild(icon)

							        		local isWc=emailVo.gift and emailVo.gift==10 or emailVo.gift==11 or emailVo.gift==96 or emailVo.gift==98 or emailVo.gift==109
							        		local isInvader = emailVo.gift and (emailVo.gift==17 or emailVo.gift==16)
							        		if item.type=="u" or isWc or isInvader then
							        			local numLb=GetTTFLabel("x"..FormatNumber(item.num),25)
							        			numLb:setAnchorPoint(ccp(1,0))
												numLb:setPosition(ccp(icon:getContentSize().width*iconScale-5,5))
												if emailVo.gift==96 or emailVo.gift==98 then
													numLb:setPosition(ccp(icon:getContentSize().width-5,5))
												end
												if emailVo.gift == 109 then
													numLb:setPosition(ccp(icon:getContentSize().width-5,-5))
												end
							        			icon:addChild(numLb,1)
							        		end

							        		if isFlick and isFlick==1 then
							        			G_addRectFlicker(icon,1.4*1/iconScale,1.4*1/iconScale)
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

						        -- self.layerNum=self.layerNum+1
						        local hd2= LuaEventHandler:createHandler(callBack2)
						        tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(backSprie:getContentSize().width - 20,iconSize),nil)
						        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
						        tv:setAnchorPoint(ccp(0,0))
						        tv:setPosition(ccp(10,100))
						        backSprie:addChild(tv)
				        	else
					        	for k,v in pairs(rewardTb) do
					        		local item=v.item
					        		local isFlick=v.isFlick
					        		local canClick=true
					        		if item.type=="u" then
					        			canClick=false
					        		end
					        		local icon,iconScale=G_getItemIcon(item,iconSize-20,canClick,self.layerNum+1,nil,nil,nil,nil,nil,nil,iconSize)
					        		local firstPosX=backSprie:getContentSize().width/2-(iconSize+space)/2*(iconNum-1)
					        		icon:setPosition(ccp(firstPosX+(iconSize+space)*(k-1),150))
					        		icon:setTouchPriority(-(self.layerNum-1)*20-4)
					        		backSprie:addChild(icon,3)

					        		local isWc=emailVo.gift and emailVo.gift==10 or emailVo.gift==11 or emailVo.gift==96 or emailVo.gift==98 or emailVo.gift==105 or emailVo.gift==109 or emailVo.gift==116 or emailVo.gift==117 or emailVo.gift==122 or emailVo.gift==123 or emailVo.gift==143
					        		local isInvader = emailVo.gift and (emailVo.gift==17 or emailVo.gift==16)
					        		if item.type=="u" or isWc or isInvader then
					        			local showNum = FormatNumber(item.num)
					        			if emailVo.gift == 93 then
					        				showNum = item.num
					        			end
					        			local numLb=GetTTFLabel("x"..showNum,25)
					        			numLb:setAnchorPoint(ccp(1,0))
										numLb:setPosition(ccp(icon:getContentSize().width*iconScale-5,5))
										if emailVo.gift==96 or emailVo.gift==98 then
											numLb:setPosition(ccp(icon:getContentSize().width-5,5))
										end
										if emailVo.gift == 109 then
											numLb:setPosition(ccp(icon:getContentSize().width-5,-5))
										end
										if emailVo.gift==116 or emailVo.gift==117 then
											numLb:setPosition(ccp(icon:getContentSize().width-5,5))
										end
										if emailVo.gift==122 or emailVo.gift==123 or emailVo.gift==143 then
											numLb:setPosition(ccp(icon:getContentSize().width-5,5))
										end
					        			icon:addChild(numLb,1)
					        		end

					        		if isFlick and isFlick==1 then
					        			G_addRectFlicker(icon,1.4*1/iconScale,1.4*1/iconScale)
					        		end
					        	end
					        end
				        end
				    end

			        local function rewardHandler()
			        	if G_checkClickEnable()==false then
				            do
				                return
				            end
				        else
				            base.setWaitTime=G_getCurDeviceMillTime()
				        end
				        PlayEffect(audioCfg.mouseClick)
			        	if emailVo.isReward~=1 then
					        local function rewardCallback(fn,data)
								local ret,sData=base:checkServerData(data)
								if ret==true then
									if emailVo.gift==3 and worldWarPoint and worldWarPoint>0 then
								    	worldWarVoApi:setPoint(worldWarVoApi:getPoint()+worldWarPoint)
								    	local str=getlocal("world_war_rank_reward_point_tip",{worldWarPoint})
								    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
								    else
										if awardTb and SizeOfTable(awardTb)>0 then
								        	for k,v in pairs(awardTb) do
				      							G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num), nil, true,false)
								        	end
								        	G_showRewardTip(awardTb, true)
								        end
								    end

						        	emailVoApi:setIsReward(self.emailType,emailVo.eid)
						        	eventDispatcher:dispatchEvent("email.gift.refresh")
						        	if self.rewardBtn then
						        		self.rewardBtn:setEnabled(false)
						        		local lb=tolua.cast(self.rewardBtn:getChildByTag(12),"CCLabelTTF")
										lb:setString(getlocal("activity_hadReward"))
						        	end
								end
							end
							local mid=emailVo.eid
							socketHelper:mailReward(mid,rewardCallback)
				        end
			        end
			        local itemStr=getlocal("daily_scene_get")
			        if emailVo.isReward==1 then
			        	itemStr=getlocal("activity_hadReward")
			        end
			        self.rewardBtn=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",rewardHandler,11,itemStr,25,12)
					local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
					rewardMenu:setAnchorPoint(ccp(0.5,0.5))
					rewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
					rewardMenu:setPosition(ccp(backSprie:getContentSize().width/2,50))
					backSprie:addChild(rewardMenu,3)
					if emailVo.isReward==1 then
						self.rewardBtn:setEnabled(false)
					end

				else
					local tvHeight = self.bgLayer:getContentSize().height-180-headSprieH
					if emailVo and self.emailType==1 and (tostring(emailVo.sender)~="0" and tostring(emailVo.sender)~="1" and tostring(emailVo.sender)~="2") then
					    tvHeight = tvHeight-hSpaceTop 
					end
					self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width-10,tvHeight))
					G_showLoginLoading(nil,false)
					self.tv:reloadData()
					G_cancleLoginLoading()
				    self.tv:setPosition(ccp(25,82))
				end
				self.tv:setAnchorPoint(ccp(0,0))
				self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)

			    self.bgLayer:addChild(self.tv,2)
			    self.tv:setMaxDisToBottomOrTop(120)
			end


            -- start 发件人背景和提示
            local senderConH = 50
            local senderConY = headSprieH - 10 - senderConH/2
			local isShowTip=false
			if self.emailType==1 and (tostring(emailVo.sender)~="0" and tostring(emailVo.sender)~="1" and tostring(emailVo.sender)~="2") and allianceVoApi:isHasAlliance()==true and allianceMemberVoApi:getMemberByName(emailVo.from)==nil then
				isShowTip=true
			end
			local function tipClickHandler(tag,object)
				if isShowTip==true then
			        if G_checkClickEnable()==false then
	                    do
	                        return
	                    end
			        end
			        PlayEffect(audioCfg.mouseClick)

			        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("email_not_same_alliance"),30)
			        local tabStr={}
			        local tabColor ={}
			        local td=smallDialog:new()
			        tabStr = {"\n",getlocal("email_not_same_alliance"),"\n"}
			        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorRed,nil})
			        sceneGame:addChild(dialog,self.layerNum+1)
			    end
		    end
			local targetSprie=LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10, 10, 5, 5),tipClickHandler)
		    --targetSprie:setAnchorPoint(ccp(0,0.5))
		    targetSprie:setContentSize(CCSize(self.bgLayer:getContentSize().width/2+10,senderConH))
		    targetSprie:setPosition(headSprie:getContentSize().width/2-25,senderConY)
		    targetSprie:setTouchPriority(-(self.layerNum-1)*20-4)
			targetSprie:setIsSallow(false)
		    headSprie:addChild(targetSprie)

			local noticeSp
			local spSize=50
			if emailVo.isAllianceEmail and emailVo.isAllianceEmail==1 then
				noticeSp=CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")--Icon_warn.png
				noticeSp:setAnchorPoint(ccp(0.5,0.5))
			    
                
                if self.emailType == 1 then--军团长发来的全员邮件
					-- noticeSp:setPosition(ccp(5+spSize/2,headSprie:getContentSize().height-spSize/2))
				    noticeSp:setScale(1.5)
					noticeSp:setPosition(55,backSprie:getContentSize().height-hSpaceTop/2)
					backSprie:addChild(noticeSp)
				else--军团长自己发出的全员邮件
					noticeSp:setScale(spSize/noticeSp:getContentSize().width)
					headSprie:addChild(noticeSp,3)
					noticeSp:setPosition(ccp(headSprie:getContentSize().width/2-25-targetSprie:getContentSize().width/2+spSize/2,35))
			    end

                
			end
			-- end 发件人背景和提示

		    local targetLabel
		    local fromFontSize = 25
		    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		    	fromFontSize = 22
		    	if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="de" then
		    		fromFontSize = 20
		    		if G_isIOS()==false then
		    			fromFontSize = fromFontSize - 2
		    		end
		    	end
		    end
			if self.emailType==1 then
				targetLabel=GetTTFLabel(emailVo.from,fromFontSize)
				self.target=emailVo.from
				self.emailReceiverUId = emailVo.sender
			else
				targetLabel=GetTTFLabel(emailVo.to,fromFontSize)
				self.target=emailVo.to
			end

			local timeLabel
			if emailVo and emailVo.time then
				timeLabel=GetTTFLabel(emailVoApi:getTimeStr(emailVo.time),25)
			else
				timeLabel=GetTTFLabel(emailVoApi:getTimeStr(base.serverTime),25)
			end
			headSprie:addChild(timeLabel)

		    if (tostring(emailVo.sender)=="0" or tostring(emailVo.sender)=="1" or tostring(emailVo.sender)=="2" or self.emailType~=1) then
				local themeSprie=LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10, 10, 5, 5),tthandler)
			    --themeSprie:setAnchorPoint(ccp(0,0.5))
			    if noticeSp then
			    	themeSprie:setContentSize(CCSize(self.bgLayer:getContentSize().width/2+10-spSize,50))
				    themeSprie:setPosition(headSprie:getContentSize().width/2-25+spSize/2,35)
			    else
				    themeSprie:setContentSize(CCSize(self.bgLayer:getContentSize().width/2+10,50))
				    themeSprie:setPosition(headSprie:getContentSize().width/2-25,35)
			    end
			    themeSprie:setTouchPriority(-(self.layerNum-1)*20-2)
				themeSprie:setIsSallow(false)
			    headSprie:addChild(themeSprie)


			    local themeLbWidth=30*10
				local themeLbPosX=headSprie:getContentSize().width/2-20-targetSprie:getContentSize().width/2
				if noticeSp then
					themeLbWidth=themeLbWidth-spSize
					themeLbPosX=themeLbPosX+spSize
				end
				local themeLabel=GetTTFLabelWrap(emailVo.title,fromFontSize,CCSizeMake(themeLbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				themeLabel:setAnchorPoint(ccp(0,0.5))
				themeLabel:setPosition(themeLbPosX,35)
				headSprie:addChild(themeLabel,2)
				timeLabel:setPosition(headSprie:getContentSize().width-timeLabel:getContentSize().width/2-10,headSprieH/2)


			else
				targetLabel=GetTTFLabel(getlocal("email_sender")..":"..emailVo.from,fromFontSize)
				timeLabel:setPosition(headSprie:getContentSize().width-timeLabel:getContentSize().width/2-10,senderConY)
			end

			targetLabel:setAnchorPoint(ccp(0,0.5))
			targetLabel:setPosition(headSprie:getContentSize().width/2-20-targetSprie:getContentSize().width/2,senderConY)
			headSprie:addChild(targetLabel,2)

			if emailVo.title then
				self.theme=emailVo.title
			end



			--[[
			local msg=""
			if emailVo and emailVo.content then msg=emailVo.content end
			while string.find(msg,"\\n")~=nil do
				local startIdx,endIdx=string.find(msg,"\\n")
				msg=string.sub(msg,1,startIdx-1).."\n"..string.sub(msg,endIdx+1)
			end
			local contentLabel=GetTTFLabelWrap(msg,30,CCSizeMake(backSprie:getContentSize().width-20,backSprie:getContentSize().height-20),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			contentLabel:setAnchorPoint(ccp(0,1))
			contentLabel:setPosition(ccp(10,backSprie:getContentSize().height-10))
			backSprie:addChild(contentLabel,2)
			]]

			--非公会成员添加tip提示
			if isShowTip==true then
				local scale=0.75
				local tipBtn=GetButtonItem("IconTip.png","IconTip.png","IconTip.png",tipClickHandler,11,nil,nil)
				tipBtn:setScale(scale)
				local tipMenu=CCMenu:createWithItem(tipBtn)
				tipMenu:setAnchorPoint(ccp(0.5,0.5))
				tipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
				local lbx,lby=targetLabel:getPosition()
				tipMenu:setPosition(ccp(lbx+targetLabel:getContentSize().width+tipBtn:getContentSize().width/2*scale+5,lby))
	            headSprie:addChild(tipMenu,4)
	        end
		end
	end
	
	local function operateHandler(tag,object)
        if G_checkClickEnable()==false then
                    do
                        return
                    end
        end
        PlayEffect(audioCfg.mouseClick)
		if tag==11 then
			--如果没有战斗
			if report.report==nil then
				--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fight_content_result_no_play"),30)
				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
			else
				local isAttacker=emailVoApi:isAttacker(report,self.chatSender)
				local data={data=report,isAttacker=isAttacker,isReport=true}
				if report.gatherDamageId then
					armyGatherVoApi:showBossBattle(data)
					do return end
				end
				if report.islandType == G_landType_YbtzBoss then
					require "luascript/script/game/scene/gamedialog/Boss/BossBattleSceneNew"
					CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight3.plist")
					CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight4.plist")
					CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight5.plist")
					
					data.data.report.bossType=-1
					data.battleType=G_FIGHT_TYPE_4TH
					data.isYbtzBoss=true
					data.data.report.t[1]={{},{"a99999",1},{},{},{},{}}
	            	data.data.report.p[1]={getlocal("ybtz_lb_bName"),report.defender.id,0}
					
					BossBattleSceneNew:initData(data)
					do return end
				end
				if base.alienMonsterSwitch==1 and report.islandType==G_landType_alienMoster then -- 异星怪兽战报
					CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight.plist")
					data.battleType=G_FIGHT_TYPE_4TH
				elseif report.ylbdMonster and next(report.ylbdMonster) then
					data.battleType=G_FIGHT_TYPE_YLBD_M
				end
				battleScene:initData(data)
			end
		elseif tag==12 then
			if report then
                local type=report.islandType
				if type==7 then
					local place=report.place
					if place and place.x and place.y then
                        for k,v in pairs(base.commonDialogOpened_WeakTb) do
                            local dialog = base.commonDialogOpened_WeakTb[k]
                            if dialog~=nil and dialog~=self and dialog.close then
                                dialog:close()
                            end
                        end
                        self:close()
                        mainUI:changeToWorld()
                        worldScene:focus(place.x,place.y)
                    end
				else
	                self:close()
					local isAttacker=emailVoApi:isAttacker(report,self.chatSender)
					local place=report.place
					if report.type==1 and isAttacker==false then
						if report.attackerPlace~=nil then
							type=6
							place=report.attackerPlace
						end
					end
					local island={type=type,x=place.x,y=place.y}
	                require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
		            local td=tankAttackDialog:new(type,island,self.layerNum+1)
		            local tbArr={getlocal("AEFFighting"),getlocal("dispatchCard"),getlocal("repair")}
		            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("AEFFighting"),true,7)
		            sceneGame:addChild(dialog,self.layerNum+1)
		        end
			end
		elseif tag==13 then
			local lyNum=5
			if emailVo and emailVo.headlinesData and SizeOfTable(emailVo.headlinesData)>0 and (emailVo.sender==1 or emailVo.sender==0) then
				emailVoApi:showWriteEmailDialog(lyNum,getlocal("email_write"),nil,nil,nil,self.emailReceiverUId,emailVo.headlinesData)
			else
				if report~=nil and report.islandType~=6 and report.islandOwner==0 then
					do return end
				end
				emailVoApi:showWriteEmailDialog(lyNum,getlocal("email_write"),self.target,self.theme,nil,self.emailReceiverUId)
			end
			self:close(false)
		elseif tag==14 then
			local function deleteEmailCallback(fn,data)
				--local retTb=OBJDEF:decode(data)
				if base:checkServerData(data)==true then
					emailVoApi:deleteByEid(self.emailType,self.eid)
					self.sendSuccess=true
					base:tick()
					self:close(false)
				end
			end
			if self.sendSuccess==false then
				if emailVo and emailVo.headlinesData and SizeOfTable(emailVo.headlinesData)>0 and (emailVo.sender==1 or emailVo.sender==0) then
					local function onConfirm()
	                    socketHelper:deleteEmail(self.emailType,self.eid,deleteEmailCallback)
					end
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("dailyNews_delete_desc"),nil,self.layerNum+1)
                elseif emailVo and emailVo.lockState == 1 and base.lockEmail == 1 then
                	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("report_lockedTips"),30)
				elseif emailVo and emailVo.gift and emailVo.gift>=1 and emailVo.isReward and emailVo.isReward~=1 then
					local function onConfirm()
	                    socketHelper:deleteEmail(self.emailType,self.eid,deleteEmailCallback)
					end
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("delete_confim"),nil,self.layerNum+1)
				else
					socketHelper:deleteEmail(self.emailType,self.eid,deleteEmailCallback)
				end
			end
		elseif tag==15 then
			local name=self.target
			local content=""
			--[[
			if self.textField then
				content=self.textField:getString()
			end
			]]
			if self.textValue then
				content=self.textValue
			end
			local theme=""
			-- if self.theme then
			-- 	theme=self.theme
			-- end
			if self.themeBoxLabel then
				theme=self.themeBoxLabel:getString()
			end
			local hasEmjoy=G_checkEmjoy(theme)
	        if hasEmjoy==false then
	            do return end
	        end
			local selfName=playerVoApi:getPlayerName()
			if self.isAllianceEmail then
				if content==nil or content=="" then
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("email_Content_null"),true,self.layerNum+1)
				else
                    if  platCfg.platCfgKeyWord[G_curPlatName()]~=nil  then --设置屏蔽字
                        theme=keyWordCfg:keyWordsReplace(theme)
                        content=keyWordCfg:keyWordsReplace(content)
                    end
					local function sendAllianceEmailCallback(fn,data)
						local success,mailData=base:checkServerData(data)
						if success==true and mailData~=nil then
							local eid=mailData.data.eid
							local ts=mailData.ts
							local email={{eid=eid,sender=playerVoApi:getUid(),from=selfName,to=name,title=theme,content=content,ts=ts,isRead=true,gift=-1}}
							emailVoApi:addEmail(3,email)
	                        allianceVoApi:setSendEmailNum()
							self.sendSuccess=true
							base:tick()
							self:close(false)
							smallDialog:showTipsDialog("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_scene_email_send_success"),30)
						end
					end
					if self.sendSuccess==false then
						if allianceVoApi:isHasAlliance() then
							local alliance=allianceVoApi:getSelfAlliance()
							socketHelper:allianceMail(alliance.aid,theme,content,sendAllianceEmailCallback)
						end
					end
				end
			else
				if name==nil or name=="" then
					--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("email_receiver_null"),30)
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("email_receiver_null"),true,self.layerNum+1)
				elseif content==nil or content=="" then
					--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("email_Content_null"),30)
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("email_Content_null"),true,self.layerNum+1)
				elseif (self.emailReceiverUId and self.emailReceiverUId == playerVoApi:getUid()) or (self.emailReceiverUId == nil and name==selfName) then
					--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("email_cant_send_self"),30)
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("email_cant_send_self"),true,self.layerNum+1)
				else

                    if  platCfg.platCfgKeyWord[G_curPlatName()]~=nil  then --设置屏蔽字
                        theme=keyWordCfg:keyWordsReplace(theme)
                        content=keyWordCfg:keyWordsReplace(content)
                    end

                    if self.headlinesData and SizeOfTable(self.headlinesData)>0 then
						content={headlinesData=self.headlinesData,content=content}
					end

					local function sendEmailCallback(fn,data)
						local success,mailData=base:checkServerData(data)
						if success==true and mailData~=nil then
							local eid=mailData.data.eid
							local ts=mailData.ts
							local email={{eid=eid,sender=playerVoApi:getUid(),from=selfName,to=name,title=theme,content=content,ts=ts,isRead=true}}
							emailVoApi:addEmail(3,email)
							self.sendSuccess=true
							base:tick()
							self:close(false)
							smallDialog:showTipsDialog("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("email_send_sucess"),30)
						end
					end
					-- 等级大于限制等级，可以发邮件
					if playerVoApi:getPlayerLevel()>=base.emailLimit then
						if self.sendSuccess==false then
							local data={name=name,title=theme,content=content,type=1}
							if self.emailReceiverUId ~= nil and type(self.emailReceiverUId)=="number" and self.emailReceiverUId ~= 0 then
							    data={name=name,title=theme,content=content,type=1,receiverId=self.emailReceiverUId}
							end
							socketHelper:sendEmail(data,sendEmailCallback)
						end
					else
						self:close(false)
						-- 等级小于限制等级，提示玩家发送成功，但不给后台发
						smallDialog:showTipsDialog("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("email_send_sucess"),30)
					end
				end	
			end				  
		elseif tag==16 then
			--检测是否被禁言
			if chatVoApi:canChat(self.layerNum)==false then
				do return end
			end
			
            local playerLv=playerVoApi:getPlayerLevel()
            local timeInterval=playerCfg.chatLimitCfg[playerLv] or 0
			local diffTime=0
			if base.lastSendTime then
				diffTime=base.serverTime-base.lastSendTime
			end
			--[[
			if diffTime>0 and diffTime<timeInterval then
				--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("time_limit_prompt",{timeInterval-diffTime}),30)
				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,self.layerNum+1)
				do return end
			end
			]]
			if diffTime>=timeInterval then
				self.canSand=true
			end
			if self.canSand==nil or self.canSand==false then
				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,self.layerNum+1)
				do return end
			end
			self.canSand=false
			
			local sender=playerVoApi:getUid()
            local chatContent=emailVo.title
			if chatContent==nil then
				chatContent=""
			end
			--如果有联盟，选择联盟还是世界；没有则世界发送到世界 1为世界
			local hasAlliance=allianceVoApi:isHasAlliance()
			local reportData={}
			local brType,reportId
			if emailVo and emailVo.headlinesData and SizeOfTable(emailVo.headlinesData)>0 then
				local headlinesData=emailVo.headlinesData
				reportData=headlinesData

				local newsContent=headlinesData.content
				chatContent=getlocal("dailyNews_chat_headlines",{newsContent})

				brType=17
			else
				if report.type == 1 then 
					reportId=report.rid
				else
					for k,v in pairs(report) do
						if k=="resource" then
							local resData={u={}}
							if v and SizeOfTable(v)>0 then
								local index1,index2,index3,index4=1,1,1,1
								for m,n in pairs(v) do
									if n.type=="u" then
										if resData.u[index1]==nil then
											resData.u[index1]={}
										end
										resData.u[index1][n.key]=n.num
										index1=index1+1
									elseif n.type=="r" then
										if resData.r==nil then
											resData.r={}
										end
										if resData.r[index2]==nil then
											resData.r[index2]={}
										end
										resData.r[index2][n.key]=n.num
										index2=index2+1
									elseif n.type=="ad" then
										if resData.ad==nil then
											resData.ad={}
										end
										if resData.ad[index3]==nil then
											resData.ad[index3]={}
										end
										resData.ad[index3][n.key]=n.num
										index3=index3+1
									elseif n.type=="uniformTech" then
										if resData.uniformtech==nil then
											resData.uniformtech={}
										end
										if resData.uniformtech[index4]==nil then
											resData.uniformtech[index4]={}
										end
										resData.uniformtech[index4][n.key]=n.num
										index4=index4+1
									end
								end
							end
							reportData[k]=resData
						elseif k=="award" then
							reportData[k]={}
							if report.islandType==7 then
								reportData[k]=report.award
							else
								if report.report and report.report.r and type(report.report.r)=="table" then
									reportData[k]=report.report.r
								end
							end
						elseif k=="lostShip" then
							local defLost={o={}}
							local attLost={o={}}
							local attTotal={o={}}
							local defTotal={o={}}
							if v and v.defenderLost then
								for m,n in pairs(v.defenderLost) do
									if defLost.o[m]==nil then
										defLost.o[m]={}
									end
									defLost.o[m][n.key]=n.num
								end
							end
							if v and v.attackerLost then
								for m,n in pairs(v.attackerLost) do
									attLost.o[m]={}
									if attLost.o[m]==nil then
										attLost.o[m]={}
									end
									attLost.o[m][n.key]=n.num
								end
							end
							if v and v.attackerTotal then
								for m,n in pairs(v.attackerTotal) do
									attTotal.o[m]={}
									if attTotal.o[m]==nil then
										attTotal.o[m]={}
									end
									attTotal.o[m][n.key]=n.num
								end
							end
							if v and v.defenderTotal then
								for m,n in pairs(v.defenderTotal) do
									defTotal.o[m]={}
									if defTotal.o[m]==nil then
										defTotal.o[m]={}
									end
									defTotal.o[m][n.key]=n.num
								end
							end
							reportData[k]={}
							reportData[k]["defenderLost"]=defLost
							reportData[k]["attackerLost"]=attLost
							reportData[k]["attackerTotal"]=attTotal
							reportData[k]["defenderTotal"]=defTotal
						else
							reportData[k]=v
						end
					end
				end
			end
			if hasAlliance==false then
				base.lastSendTime=base.serverTime
				local senderName=playerVoApi:getPlayerName()
                local params = playerVoApi:getPlayerDataForChatMsg(1,2,chatContent)
                if reportId then
                    params["reportId"]= reportId
                else
				    params["report"]=reportData
				end
				if brType then
                	params.brType=brType
                end
                chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
				if brType==17 then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("daily_news_send_success",{getlocal("dailyNews_my_headlines"),getlocal("report_to_world")}),28)
				else
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
				end
			else
                local function sendReportHandle(tag,object)
                    base.lastSendTime=base.serverTime
                    local channelType=tag or 1
                    
                    local senderName=playerVoApi:getPlayerName()
                    local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
				    if reportId then
	                    params["reportId"]= reportId
	                else
					    params["report"]=reportData
					end
                    if brType then
	                	params.brType=brType
	                end
                    local aid=playerVoApi:getPlayerAid()
                    if channelType==1 then
                    	chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                    	if brType==17 then
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("daily_news_send_success",{getlocal("dailyNews_my_headlines"),getlocal("report_to_world")}),28)
						else
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
						end
                    elseif aid then
                        chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                        if brType==17 then
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("daily_news_send_success",{getlocal("dailyNews_my_headlines"),getlocal("alliance_list_scene_name")}),28)
						else
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
						end
						G_syncShareTime()
                    end
                end
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
			end
		elseif tag==17 then
			local function sendFeedCallback()
				local function feedsawardHandler(fn,data)
					if base:checkServerData(data)==true then
                        if G_curPlatName()=="12" or G_curPlatName()=="androidzhongshouyouru" or G_curPlatName()=="0" then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
                        end
					end
				end
				socketHelper:feedsaward(1,feedsawardHandler)
			end
			G_sendFeed(2,sendFeedCallback)
		end
	end
	
	local scale=0.75
	self.replayBtn=GetButtonItem("letterBtnPlay.png","letterBtnPlay_Down.png","letterBtnPlay_Down.png",operateHandler,11,nil,nil)
	self.replayBtn:setScaleX(scale)
	self.replayBtn:setScaleY(scale)
	local replaySpriteMenu=CCMenu:createWithItem(self.replayBtn)
	replaySpriteMenu:setAnchorPoint(ccp(0.5,0))
	replaySpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	--replaySpriteMenu:setScaleX(scale)
	--replaySpriteMenu:setScaleY(scale)
	
	self.attackBtn=GetButtonItem("IconAttackBtnLarge.png","IconAttackBtnLarge_Down.png","IconAttackBtnLarge_Down.png",operateHandler,12,nil,nil)
	self.attackBtn:setScaleX(scale)
	self.attackBtn:setScaleY(scale)
	local attackSpriteMenu=CCMenu:createWithItem(self.attackBtn)
	attackSpriteMenu:setAnchorPoint(ccp(0.5,0))
	attackSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	--attackSpriteMenu:setScaleX(scale)
	--attackSpriteMenu:setScaleY(scale)
	
	self.writeBtn=GetButtonItem("letterBtnWrite.png","letterBtnWrite_Down.png","letterBtnWrite_Down.png",operateHandler,13,nil,nil)
	self.writeBtn:setScaleX(scale)
	self.writeBtn:setScaleY(scale)
	local writeSpriteMenu=CCMenu:createWithItem(self.writeBtn)
	writeSpriteMenu:setAnchorPoint(ccp(0.5,0))
	writeSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	--writeSpriteMenu:setScaleX(scale)
	--writeSpriteMenu:setScaleY(scale)
	
	self.deleteBtn=GetButtonItem("letterBtnDelete.png","letterBtnDelete_Down.png","letterBtnDelete_Down.png",operateHandler,14,nil,nil)
	self.deleteBtn:setScaleX(scale)
	self.deleteBtn:setScaleY(scale)
	local deleteSpriteMenu=CCMenu:createWithItem(self.deleteBtn)
	deleteSpriteMenu:setAnchorPoint(ccp(0.5,0))
	deleteSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	--deleteSpriteMenu:setScaleX(scale)
	--deleteSpriteMenu:setScaleY(scale)
	
	self.sendBtn=GetButtonItem("letterBtnSend.png","letterBtnSend_Down.png","letterBtnSend_Down.png",operateHandler,15,nil,nil)
	self.sendBtn:setScaleX(scale)
	self.sendBtn:setScaleY(scale)
	local sendSpriteMenu=CCMenu:createWithItem(self.sendBtn)
	sendSpriteMenu:setAnchorPoint(ccp(0.5,0))
	sendSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	--sendSpriteMenu:setScaleX(scale)
	--sendSpriteMenu:setScaleY(scale)
	
	--self.feedBtn=GetButtonItem("letterBtnSend.png","letterBtnSend_Down.png","letterBtnSend_Down.png",operateHandler,17,nil,nil)
    local btnTextSize = 30
    if G_getCurChoseLanguage()=="ru" then
        btnTextSize = 25
    end
	self.feedBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",operateHandler,17,getlocal("feedBtn"),btnTextSize)
	self.feedBtn:setScaleX(scale)
	self.feedBtn:setScaleY(scale)
	local feedSpriteMenu=CCMenu:createWithItem(self.feedBtn)
	feedSpriteMenu:setAnchorPoint(ccp(0.5,0))
	feedSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	--feedSpriteMenu:setScaleX(scale)
	--feedSpriteMenu:setScaleY(scale)
	
	local height=45
	local posXScale=self.bgLayer:getContentSize().width
	if self.emailType==2 and report~=nil then
		if report.type==1 then
			local isAttacker=emailVoApi:isAttacker(report,self.chatSender)
			if isAttacker==true then
				self.bgLayer:addChild(replaySpriteMenu,2)
				self.bgLayer:addChild(writeSpriteMenu,2)
				self.bgLayer:addChild(deleteSpriteMenu,2)
				self.bgLayer:addChild(sendSpriteMenu,2)
				replaySpriteMenu:setPosition(ccp(posXScale/5*1,height))
				writeSpriteMenu:setPosition(ccp(posXScale/5*2,height))
				deleteSpriteMenu:setPosition(ccp(posXScale/5*3,height))
				sendSpriteMenu:setPosition(ccp(posXScale/5*4,height))
				self.sendBtn:setTag(16)
				--[[
				self.bgLayer:addChild(replaySpriteMenu,2)
				self.bgLayer:addChild(writeSpriteMenu,2)
				self.bgLayer:addChild(deleteSpriteMenu,2)
				replaySpriteMenu:setPosition(ccp(posXScale/4*1,height))
				writeSpriteMenu:setPosition(ccp(posXScale/4*2,height))
				deleteSpriteMenu:setPosition(ccp(posXScale/4*3,height))
				]]
				if report.report==nil then
					self.replayBtn:setEnabled(false)
				end
				if report.islandType~=6 and report.islandOwner==0 then
					self.writeBtn:setEnabled(false)
				end
				if report.isVictory==1 and self.chatSender==nil and report.islandType==6 then
					if G_isShowShareBtn() then
						local feedDescLable = GetTTFLabelWrap(getlocal("feedDesc"),25,CCSizeMake(25*16,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				        feedDescLable:setAnchorPoint(ccp(0,0))
				        feedDescLable:setPosition(ccp(posXScale/5*1-self.replayBtn:getContentSize().width/2,self.feedBtn:getContentSize().height+15))
						self.bgLayer:addChild(feedDescLable,2)
						
						self.bgLayer:addChild(feedSpriteMenu,2)
						feedSpriteMenu:setPosition(ccp(posXScale/5*4,height+self.sendBtn:getContentSize().height-15))
					end
				end
			else
				self.bgLayer:addChild(replaySpriteMenu,2)
				self.bgLayer:addChild(attackSpriteMenu,2)
				self.bgLayer:addChild(writeSpriteMenu,2)
				self.bgLayer:addChild(deleteSpriteMenu,2)
				self.bgLayer:addChild(sendSpriteMenu,2)
				replaySpriteMenu:setPosition(ccp(posXScale/6*1-30,height))
				attackSpriteMenu:setPosition(ccp(posXScale/6*2-15,height))
				writeSpriteMenu:setPosition(ccp(posXScale/6*3,height))
				deleteSpriteMenu:setPosition(ccp(posXScale/6*4+15,height))
				sendSpriteMenu:setPosition(ccp(posXScale/6*5+30,height))
				self.sendBtn:setTag(16)
				--[[
				self.bgLayer:addChild(replaySpriteMenu,2)
				self.bgLayer:addChild(attackSpriteMenu,2)
				self.bgLayer:addChild(writeSpriteMenu,2)
				self.bgLayer:addChild(deleteSpriteMenu,2)
				replaySpriteMenu:setPosition(ccp(posXScale/5*1-30,height))
				attackSpriteMenu:setPosition(ccp(posXScale/5*2-15,height))
				writeSpriteMenu:setPosition(ccp(posXScale/5*3,height))
				deleteSpriteMenu:setPosition(ccp(posXScale/5*4+15,height))
				]]
				if report.report==nil then
					self.replayBtn:setEnabled(false)
				end
				if report.isVictory~=1 and self.chatSender==nil then
					if G_isShowShareBtn() then
						local feedDescLable = GetTTFLabelWrap(getlocal("feedDesc"),25,CCSizeMake(25*16,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				        feedDescLable:setAnchorPoint(ccp(0,0))
				        feedDescLable:setPosition(ccp(posXScale/6*1-30,self.feedBtn:getContentSize().height+15))
						self.bgLayer:addChild(feedDescLable,2)
						
						self.bgLayer:addChild(feedSpriteMenu,2)
						feedSpriteMenu:setPosition(ccp(posXScale/6*5+30,height+self.sendBtn:getContentSize().height-15))
					end
				end
			end
		elseif report.type==2 then
			if report.allianceName and allianceVoApi:isSameAlliance(report.allianceName) then
				self.bgLayer:addChild(deleteSpriteMenu,2)
				deleteSpriteMenu:setPosition(ccp(posXScale/2,height))
			else
				self.bgLayer:addChild(attackSpriteMenu,2)
				self.bgLayer:addChild(deleteSpriteMenu,2)
				attackSpriteMenu:setPosition(ccp(posXScale/3*1,height))
				deleteSpriteMenu:setPosition(ccp(posXScale/3*2,height))
			end
		elseif report.type==3 then
			self.bgLayer:addChild(deleteSpriteMenu,2)
			deleteSpriteMenu:setPosition(ccp(posXScale/2,height))
		elseif report.type==4 then
			self.bgLayer:addChild(deleteSpriteMenu,2)
			deleteSpriteMenu:setPosition(ccp(posXScale/2,height))
		elseif report.type==5 then
			local function gotoMapHandler( ... )
				if report and report.place then
					local mapx,mapy
					if report.place[1] and report.place[2] then
						mapx,mapy=report.place[1],report.place[2]
					elseif report.place.x and report.place.y then
						mapx,mapy=report.place.x,report.place.y
					end
					if mapx and mapy then
						self:close()
						if(base and base.commonDialogOpened_WeakTb and #base.commonDialogOpened_WeakTb>0)then
							for k,v in pairs(base.commonDialogOpened_WeakTb) do
								if v and v.close then
									v:close()
								end
							end
				        end
				        if(G_SmallDialogDialogTb and SizeOfTable(G_SmallDialogDialogTb)>0)then
							for k,v in pairs(G_SmallDialogDialogTb) do
								if v and v.close then
									v:close()
								end
							end
				        end
						mainUI:changeToWorld()
						worldScene:focus(mapx,mapy)
					end
				end
			end
			local gotoMapBtn=GetButtonItem("newUI_btn20.png","newUI_btn21.png","newUI_btn21.png",gotoMapHandler)
			gotoMapBtn:setScaleX(scale)
			gotoMapBtn:setScaleY(scale)
			local gotoMapMenu=CCMenu:createWithItem(gotoMapBtn)
			gotoMapMenu:setAnchorPoint(ccp(0.5,0))
			gotoMapMenu:setTouchPriority(-(self.layerNum-1)*20-4)
			self.bgLayer:addChild(gotoMapMenu,2)
			gotoMapMenu:setPosition(ccp(posXScale/4*1,height))
			if playerVoApi:getPlayerLevel()<3 then
				gotoMapBtn:setEnabled(false)
			end
			self.bgLayer:addChild(deleteSpriteMenu,2)
			deleteSpriteMenu:setPosition(ccp(posXScale/2,height))
			self.sendBtn:setTag(16)
			self.bgLayer:addChild(sendSpriteMenu,2)
			sendSpriteMenu:setPosition(ccp(posXScale/4*3,height))
		elseif report.type==6 then
			self.bgLayer:addChild(deleteSpriteMenu,2)
			deleteSpriteMenu:setPosition(ccp(posXScale/2,height))
			local searchtype=report.searchtype
			if searchtype and searchtype==1 then
				self.sendBtn:setTag(16)
				self.bgLayer:addChild(attackSpriteMenu,2)
				self.bgLayer:addChild(sendSpriteMenu,2)
				attackSpriteMenu:setPosition(ccp(posXScale/4*1,height))
				sendSpriteMenu:setPosition(ccp(posXScale/4*3,height))
			end
		end
		-- if emailVo and emailVo.sender==1 and emailVo.sender==1 then
		-- 	self.writeBtn:setEnabled(false)
		-- end
	elseif emailVo==nil then
		self.bgLayer:addChild(sendSpriteMenu,2)
		sendSpriteMenu:setPosition(ccp(posXScale/2,height))
	elseif self.emailType==1 then
		self.bgLayer:addChild(writeSpriteMenu,2)
		self.bgLayer:addChild(deleteSpriteMenu,2)

		if emailVo and emailVo.headlinesData and SizeOfTable(emailVo.headlinesData)>0 and (emailVo.sender==1 or emailVo.sender==0) then
			writeSpriteMenu:setPosition(ccp(posXScale/4*1-20,height))
			deleteSpriteMenu:setPosition(ccp(posXScale/4*3+20,height))

			self.bgLayer:addChild(sendSpriteMenu,2)
			sendSpriteMenu:setPosition(ccp(posXScale/4*2,height))
			self.sendBtn:setTag(16)
		else
			writeSpriteMenu:setPosition(ccp(posXScale/3*1,height))
			deleteSpriteMenu:setPosition(ccp(posXScale/3*2,height))
			if emailVo and (emailVo.sender==1 or emailVo.sender==0) then
				self.writeBtn:setEnabled(false)
			end
		end
	elseif self.emailType==3 then
		self.bgLayer:addChild(deleteSpriteMenu,2)
		deleteSpriteMenu:setPosition(ccp(posXScale/2,height))
	end
	
	if self.chatSender~=nil then
		self.attackBtn:setEnabled(false)
		self.writeBtn:setEnabled(false)
		self.deleteBtn:setEnabled(false)
		self.sendBtn:setEnabled(false)
	end

	self:showReportLock()
end

function emailDetailDialog:addHeadlines(parent,bgHeight,bgPy,headlinesData)
	if parent and bgHeight and bgPy then
		local bgWidth=parent:getContentSize().width
		local function maskTouch2()
		end
		local headTvBg=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20, 20, 10, 10),maskTouch2)
	    headTvBg:setContentSize(CCSizeMake(bgWidth,bgHeight))
	    headTvBg:ignoreAnchorPointForPosition(false)
	    headTvBg:setAnchorPoint(ccp(0,1))
	    headTvBg:setIsSallow(true)
	    headTvBg:setTouchPriority(-(self.layerNum-1)*20-5)
		headTvBg:setPosition(ccp(0,bgPy))
	    parent:addChild(headTvBg)
	    headTvBg:setOpacity(0)

    	local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
		lineSp:setScale((headTvBg:getContentSize().width-20)/lineSp:getContentSize().width)
		lineSp:setPosition(ccp(headTvBg:getContentSize().width/2,headTvBg:getContentSize().height+5))
		headTvBg:addChild(lineSp)

		require "luascript/script/game/scene/gamedialog/dailyNews/dailyNewsHeadlines"
		-- local headlinesBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function ()end)
		local dhDialog=dailyNewsHeadlines:new()
	    local headlinesBg=dhDialog:init(self.layerNum,nil,true,headlinesData)
		local cellWidth,cellHeight,tvHeight=bgWidth,headlinesBg:getContentSize().height+110,headTvBg:getContentSize().height
		local function tvCallBack(handler,fn,idx,cel)
		    if fn=="numberOfCellsInTableView" then
		        return 1
		    elseif fn=="tableCellSizeForIndex" then
		        local tmpSize=CCSizeMake(cellWidth,cellHeight)
		        return tmpSize
		    elseif fn=="tableCellAtIndex" then
		        local cell=CCTableViewCell:new()
		        cell:autorelease()

		        local posx=38
				local dnDialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("dailyNewsDialogBg2.png",CCRect(47, 44, 1, 1),function ()end)
				dnDialogBg:setContentSize(CCSizeMake(308*2-40,cellHeight+20))
				dnDialogBg:setAnchorPoint(ccp(0.5,1))
				dnDialogBg:setPosition(ccp(cellWidth/2,cellHeight))
				cell:addChild(dnDialogBg)

		        local posy=cellHeight-45--130
				if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" then
					local titlePx=180-20
					for i=1,4 do
						local titlePic
						if i==1 then
							titlePic="mei_cn.png"
						elseif i==2 then
							titlePic="ri_cn.png"
						elseif i==3 then
							titlePic="jie_cn.png"
						else
							titlePic="bao_cn.png"
						end
						if titlePic then
							local titleSp=CCSprite:createWithSpriteFrameName(titlePic)
							if titleSp then
								titleSp:setAnchorPoint(ccp(0,0.5))
								titleSp:setPosition(ccp(titlePx,posy-5))
								cell:addChild(titleSp,1)
								titlePx=titlePx+titleSp:getContentSize().width+5
							end
						end
					end
				else
					local titleSp=CCSprite:createWithSpriteFrameName("newsTitle_en.png")
					titleSp:setScale(2)
					titleSp:setAnchorPoint(ccp(0.5,0.5))
					titleSp:setPosition(ccp(cellWidth/2,posy))
					cell:addChild(titleSp,1)
				end

				posy=posy-35
                local lineSp=CCSprite:createWithSpriteFrameName("newsLineWhite.png")
				lineSp:setScaleX((cellWidth-posx*2+24)/lineSp:getContentSize().width)
				lineSp:setScaleY(4)
				lineSp:setPosition(ccp(cellWidth/2-3,posy-8))
				cell:addChild(lineSp,1)
				lineSp:setColor(G_ColorBlack)
				
				local numLb=GetTTFLabelWrap(getlocal("dailyNews_journals_num",{headlinesData.journalsNum or 0}),16,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom,"Helvetica-bold")
				numLb:setAnchorPoint(ccp(0,0))
				numLb:setPosition(ccp(posx,posy-2))
				cell:addChild(numLb,1)
				numLb:setColor(G_ColorBlack)
				local dateLb=GetTTFLabelWrap(G_getDateStr(headlinesData.journalsDate or base.serverTime,true,true),16,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom,"Helvetica-bold")
				dateLb:setAnchorPoint(ccp(1,0))
				dateLb:setPosition(ccp(cellWidth-posx,posy-2))
				cell:addChild(dateLb,1)
				dateLb:setColor(G_ColorBlack)

		        if headlinesBg then
					headlinesBg:setAnchorPoint(ccp(0.5,1))
					headlinesBg:setPosition(ccp(cellWidth/2,posy))
					cell:addChild(headlinesBg)
					headlinesBg:setOpacity(0)
		        end
		        
		        return cell
		    elseif fn=="ccTouchBegan" then
		        isMoved=false
		        return true
		    elseif fn=="ccTouchMoved" then
		        isMoved=true
		    elseif fn=="ccTouchEnded"  then

		    end
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,tvHeight),nil)
		tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
		tv:setPosition(ccp(0,0))
		headTvBg:addChild(tv,2)
		tv:setMaxDisToBottomOrTop(120)
	end
end
function emailDetailDialog:getcellhight( ... )
	-- body
	if self.cellHight==nil then
		if self.eid and (self.emailType==1 or self.emailType==3) then
			local emailVo=nil
			if self.eid and self.emailType then
				emailVo=emailVoApi:getEmailByEid(self.emailType,self.eid)
			end
			local msg=""
			if emailVo and emailVo.content then 
				if type(emailVo.content)=="table" and emailVo.content.content then
					msg=emailVo.content.content
				else
					msg=emailVo.content
				end
				-- 如果是世界争霸的奖励邮件，则解析content
				if emailVo.gift==3 then
					if msg and type(msg)=="table" then
						local joinType = tonumber(msg.jointype)
						if joinType==1 then
							joinType=getlocal("world_war_sub_title12")
						else
							joinType=getlocal("world_war_sub_title13")
						end
						local rank = msg.ranking or 0
						msg = getlocal("world_war_email_rank_reward",{joinType,rank})
					end
				elseif emailVo.gift == 8 then
					local winerName = msg.name
					msg = getlocal("activity_baiji_email_content",{winerName,winerName})
				elseif emailVo.gift == 17 or emailVo.gift == 16 then
					msg = ""
				elseif emailVo.gift==20 or emailVo.gift==21 or emailVo.gift==22 or emailVo.gift==23 then
					local type=emailVo.gift-19
					local rank=emailVo.content.rank
					emailVo.title=getlocal("ac_smpm_mail_title"..type)
					msg = getlocal("ac_smpm_mail_desc"..type,{rank})
				elseif emailVo.gift == 27 then
					local rankIndex = emailVo.content.rank
					msg=getlocal("ac_bbw_email_content",{getlocal("ac_bbw_rank"..rankIndex)})
				elseif emailVo.gift == 28 or emailVo.gift == 29 then
					msg=getlocal("peakArena_email_content"..emailVo.gift,{emailVo.content.idx or 0,emailVo.content.name or getlocal("heroTrial_help_title1")})
				elseif emailVo.gift == 109 then
					local num = 0
					local reward = FormatItem(emailVo.reward,true,true)
					for k,v in pairs(reward) do
						num = num + v.num
					end
					msg=getlocal("ac_qcbs_email_content",{emailVo.content.num,getlocal("armorMatrix_color_4"),num})				
					if emailVo.content.cfg then
						require("luascript/script/config/gameconfig/qcbsCfg")
						local cfg = qcbsCfg["cfg"..emailVo.content.cfg]
						if cfg and cfg.version > 1 then
							msg=getlocal("ac_qcbs_email_content_v" ..cfg.version,{emailVo.content.num,getlocal("armorMatrix_color_4"),num})				
						end
					end
				elseif emailVo.gift == 110 then
					msg=getlocal("lldj_email_desc", {getlocal("lldj_theme_name_"..(emailVo.content.t or 0)), emailVo.content.r or 0})
				elseif emailVo.gift == 111 or emailVo.gift == 112 or emailVo.gift == 113 then
					msg=getlocal("acHhjs_email_content"..emailVo.gift,{emailVo.content.rank or 0})
					if emailVo.content.version then
						require("luascript/script/config/gameconfig/hhjsCfg")
						local cfg = hhjsCfg["cfg"..emailVo.content.version]
						if cfg and cfg.version > 1 then
							msg=getlocal("acHhjs_email_content"..emailVo.gift.."_v"..cfg.version,{emailVo.content.rank or 0})				
						end
					end
				elseif emailVo.gift == 114 then
					msg=getlocal("ac_qsjc_email_desc")
				elseif emailVo.gift == 115 then
					local winFlag = emailVo.content.win
					local otherid = emailVo.content.other
					local otherServerName = GetServerNameByID(otherid)
					if winFlag == true then
						local winNum = emailVo.content.data[1][3] -- 连胜次数
						msg=getlocal("acLhdk_email_contentWin",{otherServerName, winNum})
					else
						msg=getlocal("acLhdk_email_contentLose",{otherServerName})
					end
				elseif emailVo.gift == 116 then
					msg=getlocal("ac_xrdz_email_desc1")
				elseif emailVo.gift == 117 then
					msg=getlocal("ac_xrdz_email_desc2")
				elseif emailVo.gift == 120 then
					msg=getlocal("ac_jtzdy_emailContent120",{emailVo.content.rank})
				elseif emailVo.gift == 121 then
					msg=getlocal("ac_jtzdy_emailContent121",{emailVo.content.rank})
				elseif emailVo.gift == 122 then
					msg=getlocal("seaDrillWar_email_desc")
				elseif emailVo.gift == 123 then
					msg=getlocal("seaDrillWar_email_desc2")
				elseif emailVo.gift == 124 then
					msg=getlocal("ac_xzzz_emailContent")
				elseif emailVo.gift == 164 then
					msg=getlocal("alliance_email_content164")
				elseif emailVo.gift >= 125 and emailVo.gift <= 128 then
					-- 125单日榜 126总榜 127幸运榜 128boss
					if emailVo.gift == 125 or emailVo.gift == 126 then
						msg=getlocal("ac_jjjg_emailContent"..emailVo.gift, {emailVo.content.rank})
					else
						msg=getlocal("ac_jjjg_emailContent"..emailVo.gift)
					end
				elseif emailVo.gift == 129 then
					msg=getlocal("ac_zjbp_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 130 then
					msg=getlocal("ac_ftyx_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 131 then
					msg=getlocal("ac_jjry_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 132 then
					msg=getlocal("ac_kxz_dailyRank_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 133 then
					msg=getlocal("ac_kxz_Rank_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 142 then
					msg=getlocal("ac_xwlk_Rank_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 143 then
					msg=getlocal("blueCave_email_content",{emailVo.content.rank})
				elseif emailVo.gift == 148 then
					emailVo.title=getlocal("acYlc_emailTitle")
					msg=getlocal("acYlc_emailMsg1",{})
				elseif emailVo.gift == 149 then
					emailVo.title=getlocal("acYlc_emailTitle")
					msg=getlocal("acYlc_emailMsg2",{})
				elseif emailVo.gift == 160 then
					local bName = ""
					if emailVo.content.bid then
						bName = ybtzVoApi:getBossName(emailVo.content.bid)
					end
					msg=getlocal("ybtz_email_content", {bName})
				elseif emailVo.gift == 161 then
					msg=getlocal("ybtz_email_content2")
				elseif emailVo.gift == 162 then
					msg=getlocal("acYxcb_email_content"..(G_isGermony() == true and 2 or 1))
				end
				
			end
			-- msg="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"	
			while string.find(msg,"\\n")~=nil do
				local startIdx,endIdx=string.find(msg,"\\n")
				msg=string.sub(msg,1,startIdx-1).."\n"..string.sub(msg,endIdx+1)
			end

			local isHasUrl=false
			local messageTb={}
			if self.emailType==1 and (tostring(emailVo.sender)=="0" or tostring(emailVo.sender)=="1" or tostring(emailVo.sender)=="2") then 
				local strLen=string.len(msg)
				local wz=msg
				local endMsg=""
				while string.find(wz,"#(.-)#")~=nil do
					isHasUrl=true
					local startIdx,endIdx=string.find(wz,"#(.-)#")

					local firstStr=""
					local endStr=""
					if startIdx>1 then
						firstStr=string.sub(wz,1,startIdx-1)
					end
					if endIdx<strLen then
						endStr=string.sub(wz,endIdx+1)
					end
					if endIdx-startIdx>1 then
			            local newKey=string.sub(wz,startIdx+1,endIdx-1)
			            -- wz=firstStr..getlocal(newKey)..endStr
			            table.insert(messageTb,{firstStr,0})
						table.insert(messageTb,{newKey,1})
					-- else
					-- 	wz=firstStr..endStr
					end
					wz=endStr
					endMsg=endStr
				end
				if endMsg and endMsg~="" then
					table.insert(messageTb,{endMsg,0})
				end
			end

			local height1=0
			if isHasUrl==true and messageTb and SizeOfTable(messageTb)>0 then
				for k,v in pairs(messageTb) do
					local msgStr=v[1]
					local isUrl=v[2]
					if isUrl and isUrl==1 then
						local function jumpToHandler()
						end
						local contentLabel=GetTTFLabelWrap(msgStr,G_textSize,CCSizeMake(self.txtSize*23,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
					    local meunItem = CCMenuItemLabel:create(contentLabel)
					    height1=height1+meunItem:getContentSize().height
					else
						local contentLabel=GetTTFLabelWrap(msgStr,G_textSize,CCSizeMake(self.txtSize*23,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						height1=height1+contentLabel:getContentSize().height
					end
				end
			elseif (emailVo.gift == 17 or emailVo.gift == 16) and emailVo.content then--国土保卫战的两种奖励邮件
                local messageTb = {}
                if emailVo.gift == 17 then
	                table.insert(messageTb,getlocal("invader_email_content1",{FormatNumber(emailVo.content.score)}))
                elseif emailVo.gift == 16 then
	                table.insert(messageTb,getlocal("invader_email_content2",{FormatNumber(emailVo.content.score)}))
	                table.insert(messageTb,getlocal("invader_email_content3",{emailVo.content.rank}))
                end
                table.insert(messageTb,getlocal("invader_email_content4"))
                for k,v in pairs(messageTb) do
                	if v then
						local contentLabel=GetTTFLabelWrap(v,G_textSize,CCSizeMake(self.txtSize*22,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						height1=height1+contentLabel:getContentSize().height
					end
				end
			else
				local contentLabel=GetTTFLabelWrap(msg,G_textSize,CCSizeMake(self.txtSize*22,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				height1=contentLabel:getContentSize().height
			end

			-- local contentLabel=GetTTFLabelWrap(msg,25,CCSizeMake(self.txtSize*22,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			-- contentLabel:setAnchorPoint(ccp(0,1))

			-- local height1=contentLabel:getContentSize().height+200
			self.cellHight=height1+400
			do return self.cellHight end
		end
		local contentLbHight=0
		local report=emailVoApi:getReport(self.eid)
		if self.chatReport then
			report=self.chatReport
		end
		if report==nil then
			do return end
		end
		local rtype=report.type
		if rtype==3 then
			do return end
		end

		local islandType,attacker,defender,attackerAllianceName,defenderAllianceName,helpDefender,helpDefenderAllianceName,hasHelpDefender,aLandform,dLandform,landform=reportVoApi:formatReportData(report)
		local content=reportVoApi:getReportContent(report,self.chatSender)

		for k,v in pairs(content) do
			if content[k]~=nil and content[k]~="" then
				local contentMsg=content[k]
				local message=""
				if type(contentMsg)=="table" then
					message=contentMsg[1]
				else
					message=contentMsg
				end
                local contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(self.txtSize*22, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                local msgHeight=contentLb:getContentSize().height
			    contentLb:setAnchorPoint(ccp(0,1))
				contentLbHight = contentLbHight + msgHeight
			end
	    end
		self.cellHight=contentLbHight+80
		if report.resource and SizeOfTable(report.resource)>4 then
	    	self.cellHight=contentLbHight+80+45
	    end
	    if rtype==2 and report.islandType==7 then
	    	self.cellHight=self.cellHight-50
	    end

		if rtype == 9 then
			local awardCount=SizeOfTable(report.award)
			local addHeight=0
			-- if awardCount%2==0 then
			-- 	addHeight=(awardCount/2)*80
			-- else
			-- 	addHeight=(awardCount/2+1)*80
			-- end

			addHeight=awardCount*80

			self.cellHight=self.cellHight + addHeight
		end
		return self.cellHight
	else
		return self.cellHight
	end
end
--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function emailDetailDialog:eventHandler(handler,fn,idx,cel)
	if (self.eid~=nil or self.chatReport) then
	else
		do return end
	end
	if fn=="numberOfCellsInTableView" then  --1 战斗 2 侦查 3 返回报告 4 金矿采集返回报告 5 搜索雷达报告 6 间谍卫星报告
		if self.eid and (self.emailType==1 or self.emailType==3) then
			do return 1 end
		end
		local report=emailVoApi:getReport(self.eid)
		if self.chatReport then
			report=self.chatReport
		end
		if report==nil then
			do return end
		end
		local rtype=report.type
		local islandType=report.islandType
		if rtype==3 then
			do return end
		end
		if rtype==2 then
			if islandType==7 then
				return 2
			else
				return 3
			end
		elseif rtype==1 then
			--战报改造
			return self.reportBaseShow:getShowCellNum()
		elseif rtype==4 then
			return 2
		elseif rtype==5 then
			return 1
		elseif rtype==6 then
			local searchtype=report.searchtype
			if searchtype and searchtype==1 then
				return 2
			else
				return 1
			end
		elseif rtype==9 then -- 击飞奖励报告
			return 1
		elseif rtype==10 then -- 被击飞的报告
			return 1
		end
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		local width=400
		local height=30
		if self.eid and (self.emailType==1 or self.emailType==3) then
			height = self:getcellhight()
			tmpSize=CCSizeMake(width,height)
			do return tmpSize end
		end
		local report=emailVoApi:getReport(self.eid)
		if self.chatReport then
			report=self.chatReport
		end
		if report==nil then
			do return end
		end
		local rtype=report.type
		if rtype==3 then
			do return end
		end

		if rtype == 1 then
			if idx == 1 then--奖励结算(需要根据实际奖励的数量)
				height = self.reportBaseShow:getCellHeightByIdx(idx+1)
				local hOneHeight = 150--150
				if G_isLongLanguage()==true then
					hOneHeight=250
				end
                local rewardGetLen = 0
                local resource = {}--资源
				if report.resource.u or report.resource.r or report.resource.ad or report.resource.uniformTech then
					resource=FormatItem(report.resource)
				else
					resource=report.resource
				end
				local addForShow = true
				for k,v in pairs(resource) do
					if v and v.type and v.key and v.num then
						addForShow = true
						if v.type == "u" then
							if v.key == "gold" or v.key == "r1" or v.key == "r2" or v.key == "r3" or v.key == "r4" then--得到五种基础资源
								addForShow = false
							end
						end
						if addForShow == true then
							rewardGetLen = rewardGetLen + 1
						end
					end
				end

				local award={}
				if report.award.u or report.award.p then
					award=FormatItem(report.award,false)
				else
					award=report.award
				end

                local acaward = {}
				if report.acaward ~= nil then
					acaward = report.acaward
				end
				height=height + math.ceil((rewardGetLen + SizeOfTable(award)+SizeOfTable(acaward))/5)*hOneHeight
				local fsiz=0
				if G_isLongLanguage()==true then
				    fsiz=30
				end
				height=height+30
			elseif idx == 2 and report.dmginfo == nil then --战损对比
				height = self:getShipContentHeight(report)
			else
				height = self.reportBaseShow:getCellHeightByIdx(idx+1)
			end 
			self.cellHeightTb[idx+1]=height
            tmpSize=CCSizeMake(width,height)
			return  tmpSize
		end

		if idx==0 then
			height = self:getcellhight()
		elseif idx==1 then
			if rtype==2 then
				if report.islandType==7 then --叛军侦查报告
					if base.landFormOpen==1 and base.richMineOpen==1 and report.richLevel and report.richLevel>0 and base.alien==1 then
						height=770+50
					else
						height=770
					end
					self.cellHeightTb[idx+1]=height
				elseif report.islandType==6 then
					-- height=80*5-30+50
					-- height=420
					local resCount=SizeOfTable(report.resource)
					if resCount>0 then
						height=resCount*60+(resCount-1)*10+90
					else
						height=50
					end
					self.cellHeightTb[idx+1]=height
				elseif report.islandType<6 then
					self.output=worldBaseVoApi:getMineResContent(report.islandType,report.level,report.richLevel,report.goldMineLv,false,nil,{pos=ccp(report.place.x,report.place.y)})
					local resCount=SizeOfTable(self.output)
					local addHeight=0
					local textSize=45
					if resCount%2==0 then
						addHeight=(resCount/2)*45
					else
						addHeight=(resCount/2+1)*45
					end
					if report.islandOwner>0 then
						local collectCount=SizeOfTable(report.resource)
						local resHeight=0
						if collectCount%2==0 then
							resHeight=(collectCount/2)*45
						else
							resHeight=(collectCount/2+1)*45
						end
						addHeight=addHeight+resHeight
						textSize=textSize*2
					end
					if resCount>0 then
						height=50+textSize+addHeight
					else
						height=50
					end
					self.cellHeightTb[idx+1]=height
				end
			elseif rtype==4 then --采集资源部队返回	
				local resCount=SizeOfTable(report.resource)
				local addHeight=0
				if resCount%2==0 then
					addHeight=(resCount/2)*80
				else
					addHeight=(resCount/2+1)*80
				end
				height=190+addHeight
				self.cellHeightTb[idx+1]=height
			elseif rtype==6 then --间谍卫星报告
				height=550
				self.cellHeightTb[idx+1]=height
			elseif idx == 1 and report.islandType==8 then
				height=360
				self.cellHeightTb[idx+1]=height
			else
				if report.award or report.acaward then
					local award={}
					if report.award.u or report.award.p then
						award=FormatItem(report.award,false)
					else
						award=report.award
					end

                    local acaward = {}
					if report.acaward ~= nil then
						acaward = report.acaward
					end
					if self.awardHeight==nil then
						self.awardHeight=math.floor((SizeOfTable(award)+SizeOfTable(acaward)+1)/2)*125+50
					end
					height=self.awardHeight
				else
					height=50
				end
			end
		elseif idx==2 and report.islandType ~= 8 then
			if rtype==2 then
				-- height=220*3+10+50+50
				-- height=770
				if base.landFormOpen==1 and base.richMineOpen==1 and report.richLevel and report.richLevel>0 and base.alien==1 then
					height=770+50
				else
					height=770
				end
				self.cellHeightTb[idx+1]=height
			else
				-- height=80*5-10+50
				-- height=210
				if report.resource.u or report.resource.r or report.resource.ad or report.resource.uniformTech then
					report.resource=FormatItem(report.resource)
				end
				local resCount=SizeOfTable(report.resource)
				if resCount>0 then
					height=resCount*45+80
				else
					height=50
				end
				self.cellHeightTb[idx+1]=height
			end
		end
		tmpSize=CCSizeMake(width,height)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		if self.eid and (self.emailType==1 or self.emailType==3) then
			local cell=CCTableViewCell:new()
			cell:autorelease()

			local emailVo
			if self.eid and self.emailType then
				emailVo=emailVoApi:getEmailByEid(self.emailType,self.eid)
			end
			local msg=""
			if emailVo and emailVo.content then 
				if emailVo and emailVo.content then 
					if type(emailVo.content)=="table" and emailVo.content.content then
						msg=emailVo.content.content
					else
						msg=emailVo.content
					end
				end
				-- 如果是世界争霸的奖励邮件，则解析content
				if emailVo.gift==3 then
					if msg and type(msg)=="table" then
						local joinType = tonumber(msg.jointype)
						if joinType==1 then
							joinType=getlocal("world_war_sub_title12")
						else
							joinType=getlocal("world_war_sub_title13")
						end
						local rank = msg.ranking or 0
						msg = getlocal("world_war_email_rank_reward",{joinType,rank})
					end
				elseif emailVo.gift == 8 then
					local winerName = msg.name
					msg = getlocal("activity_baiji_email_content",{winerName,winerName})
				elseif emailVo.gift == 17 or emailVo.gift == 16 then
					msg = ""
				elseif emailVo.gift==20 or emailVo.gift==21 or emailVo.gift==22 or emailVo.gift==23 then
					local type=emailVo.gift-19
					local rank=emailVo.content.rank
					emailVo.title=getlocal("ac_smpm_mail_title"..type)
					msg = getlocal("ac_smpm_mail_desc"..type,{rank})
				elseif emailVo.gift == 27 then
					local rankIndex = emailVo.content.rank
					msg=getlocal("ac_bbw_email_content",{getlocal("ac_bbw_rank"..rankIndex)})
				elseif emailVo.gift == 28 or emailVo.gift == 29 then
					msg=getlocal("peakArena_email_content"..emailVo.gift,{emailVo.content.idx or 0,emailVo.content.name or ""})
				elseif emailVo.gift == 109 then
					local num = 0
					local reward = FormatItem(emailVo.reward,true,true)
					for k,v in pairs(reward) do
						num = num + v.num
					end
					msg=getlocal("ac_qcbs_email_content",{emailVo.content.num,getlocal("armorMatrix_color_4"),num})				
					if emailVo.content.cfg then
						require("luascript/script/config/gameconfig/qcbsCfg")
						local cfg = qcbsCfg["cfg"..emailVo.content.cfg]
						if cfg and cfg.version > 1 then
							msg=getlocal("ac_qcbs_email_content_v" .. cfg.version,{emailVo.content.num,getlocal("armorMatrix_color_4"),num})				
						end
					end
				elseif emailVo.gift == 110 then
					msg=getlocal("lldj_email_desc", {getlocal("lldj_theme_name_"..(emailVo.content.t or 0)), emailVo.content.r or 0})
				elseif emailVo.gift == 111 or emailVo.gift == 112 or emailVo.gift == 113 then
					msg=getlocal("acHhjs_email_content"..emailVo.gift,{emailVo.content.rank or 0})
					if emailVo.content.version then
						require("luascript/script/config/gameconfig/hhjsCfg")
						local cfg = hhjsCfg["cfg"..emailVo.content.version]
						if cfg and cfg.version > 1 then
							msg=getlocal("acHhjs_email_content"..emailVo.gift.."_v"..cfg.version,{emailVo.content.rank or 0})				
						end
					end
				elseif emailVo.gift == 114 then
					msg = ""
					-- G_dayin(emailVo.content)
					for k,v in pairs(emailVo.content) do
						for k1,v1 in pairs(v) do
							for k2,v2 in pairs(v1) do
								local month = v2.date[1]
								local day = v2.date[2]
								msg = getlocal("ac_qsjc_email_content",{month,day})
								break
							end
						end
						break
					end
				elseif emailVo.gift == 115 then
					local winFlag = emailVo.content.win
					local otherid = emailVo.content.other
					local otherServerName = GetServerNameByID(otherid)
					if winFlag == true then
						local winNum = emailVo.content.data[1][3] -- 连胜次数
						msg=getlocal("acLhdk_email_contentWin",{otherServerName, winNum})
					else
						msg=getlocal("acLhdk_email_contentLose",{otherServerName})
					end
				elseif emailVo.gift == 116 then
					msg=getlocal("ac_xrdz_email_desc1",{emailVo.content.rank})
				elseif emailVo.gift == 117 then
					msg=getlocal("ac_xrdz_email_desc2",{getlocal("ac_xrdz_dw"..emailVo.content.level)})
				elseif emailVo.gift == 120 then
					msg=getlocal("ac_jtzdy_emailContent120",{emailVo.content.rank})
				elseif emailVo.gift == 121 then
					msg=getlocal("ac_jtzdy_emailContent121",{emailVo.content.rank})
				elseif emailVo.gift == 122 then
					msg=getlocal("seaDrillWar_email_desc",{emailVo.content.rank})
				elseif emailVo.gift == 123 then
					msg=getlocal("seaDrillWar_email_desc2",{emailVo.content.rank})
				elseif emailVo.gift == 124 then
					msg=getlocal("ac_xzzz_emailContent")
				elseif emailVo.gift == 164 then
					msg=getlocal("alliance_email_content164")
				elseif emailVo.gift >= 125 and emailVo.gift <= 128 then
					-- 125单日榜 126总榜 127幸运榜 128boss
					if emailVo.gift == 125 or emailVo.gift == 126 then
						msg=getlocal("ac_jjjg_emailContent"..emailVo.gift, {emailVo.content.rank})
					else
						msg=getlocal("ac_jjjg_emailContent"..emailVo.gift)
					end
				elseif emailVo.gift == 129 then
					msg=getlocal("ac_zjbp_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 130 then
					msg=getlocal("ac_ftyx_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 131 then
					msg=getlocal("ac_jjry_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 132 then
					msg=getlocal("ac_kxz_dailyRank_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 133 then
					msg=getlocal("ac_kxz_Rank_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 142 then
					msg=getlocal("ac_xwlk_Rank_emailContent",{emailVo.content.rank})
				elseif emailVo.gift == 143 then
					msg=getlocal("blueCave_email_content",{emailVo.content.rank})
				elseif emailVo.gift == 148 then
					emailVo.title=getlocal("acYlc_emailTitle")
					msg=getlocal("acYlc_emailMsg1",{})
				elseif emailVo.gift == 149 then
					emailVo.title=getlocal("acYlc_emailTitle")
					msg=getlocal("acYlc_emailMsg2",{})
				elseif emailVo.gift == 160 then
					local bName = ""
					if emailVo.content.bid then
						bName = ybtzVoApi:getBossName(emailVo.content.bid)
					end
					msg=getlocal("ybtz_email_content", {bName})
				elseif emailVo.gift == 161 then
					msg=getlocal("ybtz_email_content2")
				elseif emailVo.gift == 162 then
					msg=getlocal("acYxcb_email_content"..(G_isGermony() == true and 2 or 1))
				end
			end
			-- msg="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
			while string.find(msg,"\\n")~=nil do
				local startIdx,endIdx=string.find(msg,"\\n")
				msg=string.sub(msg,1,startIdx-1).."\n"..string.sub(msg,endIdx+1)
			end
			local height1 = self:getcellhight()

			local isHasUrl=false
			local messageTb={}

			if self.emailType==1 and (tostring(emailVo.sender)=="0" or tostring(emailVo.sender)=="1" or tostring(emailVo.sender)=="2") then 
				local strLen=string.len(msg)			
				local wz=msg
				local endMsg=""
				while string.find(wz,"#(.-)#")~=nil do
					isHasUrl=true
					local startIdx,endIdx=string.find(wz,"#(.-)#")

					local firstStr=""
					local endStr=""
					if startIdx>1 then
						firstStr=string.sub(wz,1,startIdx-1)
					end
					if endIdx<strLen then
						endStr=string.sub(wz,endIdx+1)
					end
					if endIdx-startIdx>1 then
			            local newKey=string.sub(wz,startIdx+1,endIdx-1)
			            -- wz=firstStr..getlocal(newKey)..endStr
			            table.insert(messageTb,{firstStr,0})
						table.insert(messageTb,{newKey,1})
					-- else
					-- 	wz=firstStr..endStr
					end
					wz=endStr
					endMsg=endStr
				end
				if endMsg and endMsg~="" then
					table.insert(messageTb,{endMsg,0})
				end
			end

			local posY=height1-5
			if isHasUrl==true and messageTb and SizeOfTable(messageTb)>0 then
				for k,v in pairs(messageTb) do
					local msgStr=v[1]
					local isUrl=v[2]
					if isUrl and isUrl==1 then
						local function jumpToHandler()
							local tmpTb={}
				            tmpTb["action"]="openUrl"
				            tmpTb["parms"]={}
				            tmpTb["parms"]["url"]=msgStr
				            local cjson=G_Json.encode(tmpTb)
				            G_accessCPlusFunction(cjson)
						end
						local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
					    contentLabel:setColor(G_ColorOrange2)
					    local meunItem = CCMenuItemLabel:create(contentLabel)
					    meunItem:setAnchorPoint(ccp(0,1))
					    meunItem:registerScriptTapHandler(jumpToHandler)
					    local menu = CCMenu:createWithItem(meunItem)
					    menu:setAnchorPoint(ccp(0,1))
					    menu:setPosition(5,posY)
					    cell:addChild(menu,2)
					    posY=posY-meunItem:getContentSize().height
					else
						local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						contentLabel:setAnchorPoint(ccp(0,1))
						contentLabel:setPosition(ccp(5,posY))
						cell:addChild(contentLabel,2)
						posY=posY-contentLabel:getContentSize().height
					end
				end
			elseif (emailVo.gift == 17 or emailVo.gift == 16) and emailVo.content then--国土保卫战的两种奖励邮件
                local messageTb = {}
                if emailVo.gift == 17 then
	                table.insert(messageTb,getlocal("invader_email_content1",{FormatNumber(emailVo.content.score)}))
                elseif emailVo.gift == 16 then
	                table.insert(messageTb,getlocal("invader_email_content2",{FormatNumber(emailVo.content.score)}))
	                table.insert(messageTb,getlocal("invader_email_content3",{emailVo.content.rank}))
                end
                table.insert(messageTb,getlocal("invader_email_content4"))
                for k,v in pairs(messageTb) do
                	if v then
						local contentLabel=GetTTFLabelWrap(v,25,CCSizeMake(self.txtSize*(22+4),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						contentLabel:setAnchorPoint(ccp(0,1))
						contentLabel:setPosition(ccp(5,posY))
						cell:addChild(contentLabel,2)
						posY=posY-contentLabel:getContentSize().height
					end
				end
			else
				local function xxcallfun(msg)
					local contentLabel=GetTTFLabelWrap(msg,25,CCSizeMake(self.txtSize*(22+4),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
					contentLabel:setAnchorPoint(ccp(0,1))
					contentLabel:setPosition(ccp(5,height1-5))
					cell:addChild(contentLabel,2)
				end
				local function translateCallback(tData)
		   			print("tData...",tData)
					xxcallfun(tData)
				end

				if self.isTranslate==true then
					chatVoApi:translateFrom(msg,"en",translateCallback)
				else
					xxcallfun(msg)
				end
			end

			do return cell end
		end

		local report=emailVoApi:getReport(self.eid)
		-- G_dayin(report)
		if self.chatReport then
			report=self.chatReport
		end
		if report==nil then
			do return end
		end
		local rtype=report.type
		if rtype==3 then
			do return end
		end
		local cell=CCTableViewCell:new()
		cell:autorelease()
        local function addAward(repData,cell1,bg,titleLb,addRewardGetForShow)
			local report1=repData
			local award={}
			local acAward = {}
			if report1.award.u or report1.award.p then
				award=FormatItem(report1.award,false) or {}
			else
				award=report1.award or {}
			end
			if report1.acaward ~= nil then
				acAward = report1.acaward or {}
			end
            
            local acAwardLen = SizeOfTable(acAward)

			if SizeOfTable(award) + acAwardLen == 0 then
				titleLb=GetTTFLabel(getlocal("fight_content_fight_award")..getlocal("fight_content_null"),G_t4)
			else
				titleLb=GetTTFLabel(getlocal("fight_content_fight_award"),G_t4)
			end
			titleLb:setColor(G_subTitleColor)

			local hnum=math.floor((SizeOfTable(award)+ acAwardLen+1)/2)--math.floor((SizeOfTable(award)+1)/2)
			local sizeLb=hnum*110
			local i = 1
			--战报改版显示一行5个
			local hOneHeight = 150--150
			if G_isLongLanguage()==true then
				hOneHeight=250
			end
			if report1.type == 1 then
				hnum = math.ceil((SizeOfTable(award)+ acAwardLen+SizeOfTable(addRewardGetForShow))/5)
				sizeLb = hnum*hOneHeight
			end

			
			local maxLevel =playerVoApi:getMaxLvByKey("roleMaxLevel") --当前服 最大等级
            local expTb =Split(playerCfg.level_exps,",")
            local maxExp = expTb[maxLevel] --当前服 最大经验值
            local playerExp = playerVoApi:getPlayerExp() --用户当前的经验值
            local isShowGems = false --用于满级后的水晶数量

            local iSize=75

            if report1.type == 1 and addRewardGetForShow then
            	for k,v in pairs(addRewardGetForShow) do
					if v and v.pic and v.name and v.showNum then
						width = 20+((i-1)%5)*120
						height = sizeLb-(math.ceil(i/5))*hOneHeight+hOneHeight - iSize - 10

						local icon = G_getItemIcon(v,100,false)

				        icon:setAnchorPoint(ccp(0,0))
				      	icon:setPosition(ccp(width,height))
						cell1:addChild(icon,2)
						icon:setScaleX(iSize/icon:getContentSize().width)
		                icon:setScaleY(iSize/icon:getContentSize().height)

						local nameLable = GetTTFLabelWrap((v.name),24,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter) 
				        nameLable:setAnchorPoint(ccp(0.5,1))
				        nameLable:setPosition(ccp(width+iSize/2,height-5))
						cell1:addChild(nameLable,2)

						local numLable = GetTTFLabel(v.showNum,24)
						
						numLable:setAnchorPoint(ccp(1,0))
				        numLable:setPosition(ccp(width+iSize,height))
						cell1:addChild(numLable,2)
						i = i + 1
					end
				end

            end

			for k,v in pairs(award) do
				if v and v.pic and v.name and v.num then
					if v.name ==getlocal("sample_general_exp") and base.isConvertGems==1 and tonumber(playerExp) >=tonumber(maxExp) then
						isShowGems =true
					else
						isShowGems =false
					end

					local width = 20+((i-1)%2)*280
					local height = sizeLb-(math.floor((i+1)/2))*100+5
					if report1.type == 1 then
						width = 20+((i-1)%5)*120
						height = sizeLb-(math.ceil(i/5))*hOneHeight+hOneHeight - iSize - 10
					end
					local icon =nil
					if isShowGems then
						icon =CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
					elseif v.type =="t" then
						icon = G_getItemIcon(v,100,false) --万圣节活动使用
					else
						-- icon = CCSprite:createWithSpriteFrameName(v.pic)
						icon = G_getItemIcon(v,100,false)
					end

			        icon:setAnchorPoint(ccp(0,0))
			      	icon:setPosition(ccp(width,height))
					cell1:addChild(icon,2)
					-- if icon:getContentSize().width>100 then
					-- 	icon:setScaleX(100/150)
					-- 	icon:setScaleY(100/150)
					-- end
					-- icon:setScaleX(0.75)
					-- icon:setScaleY(0.75)
					icon:setScaleX(iSize/icon:getContentSize().width)
	                icon:setScaleY(iSize/icon:getContentSize().height)

					local nameLable 
					local nameLbSize = G_getLS(18, 16)
			        if report1.type == 1 then
			        	if isShowGems then
							nameLable = GetTTFLabelWrap(getlocal("money"),nameLbSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
						else
							nameLable = GetTTFLabelWrap((v.name),nameLbSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
						end
			        	nameLable:setAnchorPoint(ccp(0.5,1))
				        nameLable:setPosition(ccp(width+iSize/2,height-5))
			        else
			        	if isShowGems then
							nameLable = GetTTFLabelWrap(getlocal("money"),nameLbSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
						else
							nameLable = GetTTFLabelWrap((v.name),nameLbSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
						end
			        	nameLable:setAnchorPoint(ccp(0,0.5))
				        nameLable:setPosition(ccp(width+iSize+20,height+15))
				    end
					cell1:addChild(nameLable,2)

					local numLable
					
					if report1.type == 1 then
						if isShowGems then
							numLable = GetTTFLabel("+"..playerVoApi:convertGems(1,v.num),G_textSize)
						else
							numLable = GetTTFLabel("+"..v.num,G_textSize)
						end
			        	numLable:setAnchorPoint(ccp(1,0))
				        numLable:setPosition(ccp(width+iSize,height))
			        else
			        	if isShowGems then
							numLable = GetTTFLabel(playerVoApi:convertGems(1,v.num),G_textSize)
						else
							numLable = GetTTFLabel(v.num,G_textSize)
						end
				        numLable:setAnchorPoint(ccp(0,0))
				        numLable:setPosition(ccp(width+iSize+20,height+50))
				    end
					cell1:addChild(numLable,2)
					i = i + 1
				end
			end
			
			for k1,v in pairs(acAward) do
				local itemNum=v
				local width = 20+((i-1)%2)*280
				local height = sizeLb-(math.floor((i+1)/2))*100+5
				if report1.type == 1 then
					width = 20+((i-1)%5)*120
					height = sizeLb-(math.ceil(i/5))*hOneHeight+hOneHeight - iSize - 10
				end
				local pCfg = nil
                local icon
                local iconbg=nil
                if string.sub(k1,1,1) == "s" and k1 ~= "stormFortressMissile" then
                    require "luascript/script/game/gamemodel/activity/acMiBaoVoApi"
                    pCfg = acMiBaoVoApi:getPieceCfgForShowBySid(k1)
                    icon = CCSprite:createWithSpriteFrameName(pCfg.icon)

				end
				if k1 =="stormFortressMissile" then
					pCfg = acStormFortressVoApi:getTurkeyCfgForShow()
					icon= CCSprite:createWithSpriteFrameName("Icon_BG.png")
					-- acStormFortressVoApi:setCurrentBullet(nil,1)
					local function timeIconClick( ... )
                    end
                    local addIcon = LuaCCSprite:createWithSpriteFrameName(pCfg.icon,timeIconClick)
                    addIcon:setPosition(getCenterPoint(icon))
                    icon:addChild(addIcon)
                elseif k1=="jidongbudui_mm_m1" then
                    -- pCfg = acJidongbuduiVoApi:getTurkeyCfgForShow()
                    if G_isKakao() == true then
						CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acJiDongBuDuiForKo.plist")
					else
						CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acJidongbudui.plist")
					end
                    pCfg = {name="activity_jidongbudui_turkey",icon="Turkey.png",des="activity_jidongbudui_turkeyDesc"}
                    icon= CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    
                    local function timeIconClick( ... )
                    end
                    local addIcon = LuaCCSprite:createWithSpriteFrameName(pCfg.icon,timeIconClick)
                    addIcon:setPosition(getCenterPoint(icon))
                    icon:addChild(addIcon)
                elseif k1 == "egg3" then
                	if G_isArab() == true then
			            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/acSearchEasterEgg_ar.plist")
			        else
			            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSearchEasterEgg.plist")
			        end
                	pCfg = {name="activity_searchEasterEgg_egg3",icon="searchEasterEgg3.png"}
                	icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
                elseif k1 == "fly" then--名将试炼友善值
                	pCfg = {name="heroTrial_helpValue",icon="heroTrial_heroIconWithBg.png"}
                	icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
                elseif k1 == "p" then--普通道具
                	local itemData=FormatItem({p={v}})[1]
                	pCfg = {name=itemData.name,icon=itemData.pic}
		            icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            itemNum=itemData.num
				elseif k1 == "qcbs" then
					local itemData = FormatItem({qcbs={v}})[1]
					pCfg = {name=itemData.name,icon=itemData.pic}
		            icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            itemNum=itemData.num
                else
                	local typeAndKey = Split(k1,"_")
                	if typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "zongzizuozhan" then
                		local mKey = typeAndKey[2]
                		if mKey == "z1" or mKey == "z2" or mKey == "z3" or mKey == "z4" then
		                	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acDragonBFImages.plist")
		                    pCfg = {name="activity_dragonBF_"..mKey,icon="acDragonBF_"..mKey..".png"}
		                	icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		                end
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "beerfestival" then
		            	local mKey = typeAndKey[2]
                		if mKey == "t1" then
		                    pCfg = {name="ac_beerfestival_item_name_1",icon="acBeerDay_icon1.png"}
		                elseif mKey == "t2" then
		                	pCfg = {name="ac_beerfestival_item_name_2",icon="acBeerDay_icon2.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "dresshat" then
		            	local mKey = typeAndKey[2]
		            	if acDresshatVoApi then
		            		local vo=acDresshatVoApi:getAcVo()
			                if vo.appear==1 then
		                		if mKey == "a1" then
				                    pCfg = {name="activity_dresshat_a1_name",icon="acDresshat_icon1.png"}
				                elseif mKey == "a2" then
				                	pCfg = {name="activity_dresshat_a2_name",icon="acDresshat_icon2.png"}
				                elseif mKey == "a3" then
				                	pCfg = {name="activity_dresshat_a3_name",icon="acDresshat_icon3.png"}
				                end
				            else
				            	if mKey == "a1" then
				                    pCfg = {name="activity_cjdcj_a1_name",icon="acDresshat_icon1_v2.png"}
				                elseif mKey == "a2" then
				                	pCfg = {name="activity_cjdcj_a2_name",icon="acDresshat_icon2_v2.png"}
				                elseif mKey == "a3" then
				                	pCfg = {name="activity_cjdcj_a3_name",icon="acDresshat_icon3_v2.png"}
				                end
				            end
				        else
				        	pCfg = {name="activity_cjdcj_a1_name",icon="acDresshat_icon1_v2.png"}
		            	end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "anv" then
		            	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary2.plist")
		            	local mKey = typeAndKey[2]
                		if mKey == "a1" then
		                    pCfg = {name="ac_anniversary2_anv_a1",icon="acAnni_cardBlue.png"}
		                elseif mKey == "a2" then
		                	pCfg = {name="ac_anniversary2_anv_a2",icon="acAnni_cardRed.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
	                elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "wsjkh" then
		            	local mKey = typeAndKey[2]
                		if mKey == "a1" then
                			iconbg="greenBg.png"
		                    pCfg = {name="ac_wsjkh_item_name1",icon="sweetNew_1.png"}
		                elseif mKey == "a2" then
		                	iconbg="blueBg.png"
		                	pCfg = {name="ac_wsjkh_item_name2",icon="sweetNew_2.png"}
		                elseif mKey == "a3" then
		                	iconbg="purpleBg.png"
		                	pCfg = {name="ac_wsjkh_item_name3",icon="sweetNew_3.png"}
		                elseif mKey == "a4" then
		                	iconbg="orangeBg.png"
		                	pCfg = {name="ac_wsjkh_item_name4",icon="sweetNew_4.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "jhsr" then
		            	pCfg = {name="ac_jhsr_titck_name",icon="acjhsr_tick.png"}
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		                iconbg="blueBg.png"
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "cpem" then
		            	local mKey = typeAndKey[2]
                		if mKey == "a1" then
                			iconbg="greenBg.png"
		                    pCfg = {name="ac_cpem_item_name1",icon="ac_cpem_item1.png"}
		                elseif mKey == "a2" then
		                	iconbg="blueBg.png"
		                	pCfg = {name="ac_cpem_item_name2",icon="ac_cpem_item2.png"}
		                elseif mKey == "a3" then
		                	iconbg="purpleBg.png"
		                	pCfg = {name="ac_cpem_item_name3",icon="ac_cpem_item3.png"}
		                elseif mKey == "a4" then
		                	iconbg="orangeBg.png"
		                	pCfg = {name="ac_cpem_item_name4",icon="ac_cpem_item4.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "thank" then
		            	local mKey = typeAndKey[2]
                		if mKey == "a1" then
		                    pCfg = {name="ac_thanksgiving_item_name1",icon="thank_icon_a1.png"}
		                elseif mKey == "a2" then
		                	pCfg = {name="ac_thanksgiving_item_name2",icon="thank_icon_a2.png"}
		                elseif mKey == "a3" then
		                	pCfg = {name="ac_thanksgiving_item_name3",icon="thank_icon_a3.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "dresstree" then
		            	local mKey = typeAndKey[2]
		            	iconbg="blueBg.png"
                		if mKey == "a1" then
		                    pCfg = {name="ac_dresstree_item_name1",icon="acDresstree_item1.png"}
		                elseif mKey == "a2" then
		                	pCfg = {name="ac_dresstree_item_name2",icon="acDresstree_item2.png"}
		                elseif mKey == "a3" then
		                	pCfg = {name="ac_dresstree_item_name3",icon="acDresstree_item3.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		           	elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "lphm" then
		            	local mKey = typeAndKey[2]
                		if mKey == "a1" then
		                    pCfg = {name="ac_lphm_item_name1",icon="ac_lphm_item1.png"}
		                elseif mKey == "a2" then
		                	pCfg = {name="ac_lphm_item_name2",icon="ac_lphm_item2.png"}
		                elseif mKey == "a3" then
		                	pCfg = {name="ac_lphm_item_name3",icon="ac_lphm_item3.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "nhsc" then
		            	local mKey = typeAndKey[2]
                		if mKey == "a1" then
		                    pCfg = {name="activity_v1_nhsc_a1_name",icon="acNhsc_nhsc_a1.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "xrqd" then
		            	local mKey = typeAndKey[2]
                		if mKey == "a1" then
		                    pCfg = {name="ac_xrqd_a1_name",icon="acXrqd_item1.png"}
		                elseif mKey == "a2" then
		                	pCfg = {name="ac_xrqd_a2_name",icon="acXrqd_item2.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		                iconbg="blueBg.png"
		            elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "tzjw" then
		            	local mKey = typeAndKey[2]
		            	if mKey == "p1" then
		                    pCfg = {name="ac_tzjw_prop1",icon="ac_tzjw_p1.png"}
		                elseif mKey == "p2" then
		                	pCfg = {name="ac_tzjw_prop2",icon="ac_tzjw_p2.png"}
		                elseif mKey == "p3" then
		                	pCfg = {name="ac_tzjw_prop3",icon="ac_tzjw_p3.png"}
		                end
		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		                iconbg="blueBg.png"
					elseif typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "pjlx" then
		            	local mKey = typeAndKey[2]

						local subItemKey = string.sub(mKey, 2)
						pCfg = {name="ac_pjlx_"..mKey.."_name",icon="acPjlx_item"..subItemKey..".png"}

		                icon = CCSprite:createWithSpriteFrameName(pCfg.icon)
		                iconbg="blueBg.png"
	                end
                end

                local itemName=getlocal(pCfg.name)
                if k1=="p" then
                	itemName=pCfg.name
                end
		        icon:setAnchorPoint(ccp(0,0))
		      	icon:setPosition(ccp(width,height))
				cell1:addChild(icon,2)
				-- if icon:getContentSize().width>100 then
				-- 	icon:setScaleX(100/150)
				-- 	icon:setScaleY(100/150)
				-- end

                icon:setScaleX(iSize/icon:getContentSize().width)
                icon:setScaleY(iSize/icon:getContentSize().height)

                if iconbg then
					local bgSp=CCSprite:createWithSpriteFrameName(iconbg)
					bgSp:setAnchorPoint(ccp(0,0))
			      	bgSp:setPosition(ccp(width,height))
					bgSp:setScaleX(iSize/bgSp:getContentSize().width)
                	bgSp:setScaleY(iSize/bgSp:getContentSize().height)
                	cell1:addChild(bgSp,2)

                	local icon2=CCSprite:createWithSpriteFrameName(pCfg.icon)
                	icon2:setAnchorPoint(ccp(0.5,0.5))
                	icon2:setPosition(ccp(bgSp:getContentSize().width*0.5,bgSp:getContentSize().height*0.5))
                	bgSp:addChild(icon2)
				end
                
				
		        local nameLable
		        if report1.type == 1 then
		        	nameLable = GetTTFLabelWrap(itemName,G_getLS(24,18),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		        	nameLable:setAnchorPoint(ccp(0.5,1))
			        nameLable:setPosition(ccp(width+iSize/2,height-5))
		        else
		        	nameLable = GetTTFLabelWrap(itemName,G_getLS(24,18),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			        nameLable:setAnchorPoint(ccp(0,0.5))
			        nameLable:setPosition(ccp(width+iSize+20,height+15))
			    end
				cell1:addChild(nameLable,2)

				local numLable
				if report1.type == 1 then
					numLable = GetTTFLabel("+"..itemNum,24)
		        	numLable:setAnchorPoint(ccp(1,0))
			        numLable:setPosition(ccp(width+iSize,height))
		        else
		        	numLable = GetTTFLabel(itemNum,24)
			        numLable:setAnchorPoint(ccp(0,0))
			        numLable:setPosition(ccp(width+iSize+20,height+50))
			    end
				cell1:addChild(numLable,2)
				i = i + 1
			end
			if bg then
				bg:setPosition(ccp(0, sizeLb))
			end
			if report1.type == 1 then
				return sizeLb--返回已显示奖励高度
			end
			return titleLb 
		end

		local function cellClick(hd,fn,idx)
		end
		--战报改造
		if rtype==1 then
			local isAttacker=emailVoApi:isAttacker(report,self.chatSender)
			if idx == 1 then
                self:showReportInfo2(cell,report,isAttacker,addAward)
            elseif idx == 2 and report.dmginfo == nil then
            	local islandType,attacker,defender,attackerAllianceName,defenderAllianceName,helpDefender,helpDefenderAllianceName,hasHelpDefender,aLandform,dLandform,landform=reportVoApi:formatReportData(report)
				-- print("使用emailDitailDialog......")
				local attLost={}--当前坦克战斗完损失的数量
				local defLost={}
				local attTotal = {}--当前战斗坦克的总数
				local defTotal = {}
				if report.lostShip.attackerLost then
					if report.lostShip.attackerLost.o then
						attLost=FormatItem(report.lostShip.attackerLost,false)
					else
						attLost=report.lostShip.attackerLost
					end
				end

				if report.lostShip.defenderLost then
					if report.lostShip.defenderLost.o then
						defLost=FormatItem(report.lostShip.defenderLost,false)
					else
						defLost=report.lostShip.defenderLost
					end
				end

				if report.lostShip.attackerTotal then
					if report.lostShip.attackerTotal.o then
						attTotal=FormatItem(report.lostShip.attackerTotal,false)
					else
						attTotal=report.lostShip.attackerTotal
					end
				end
				if report.lostShip.defenderTotal then
					if report.lostShip.defenderTotal.o then
						defTotal=FormatItem(report.lostShip.defenderTotal,false)
					else
						defTotal=report.lostShip.defenderTotal
					end
				end		

				local attackerStr=""
				local attackerLost=""
				local defenderStr=""
				local defenderLost=""
				local attackerTotal = ""
				local defenderTotal = ""
				local repairStr=""
				local content={}
				
				local htSpace=0
				local perSpace=self.txtSize+10

				local attackerLostNum=SizeOfTable(attLost)
				local defenderLostNum=SizeOfTable(defLost)
				local attackerTotalNum = SizeOfTable(attTotal)
				local defenderTotalNum = SizeOfTable(defTotal)

				local cellHeight = self.cellHeightTb[3]
				local hCellWidth,leftBg,rightBg = self.reportBaseShow:showReportInfoTitle(cell,getlocal("report_optimize_shipDestoryTitle"),cellHeight)

				cellHeight = cellHeight - 50
				
				if attackerTotalNum>0 or defenderTotalNum>0 then
					perSpace=self.txtSize+30
					local armysContent = {getlocal("battleReport_armysName"),getlocal("battleReport_armysNums"),getlocal("battleReport_armysLosts"),getlocal("battleReport_armysleaves")}

					local showColor = {G_ColorWhite,G_ColorOrange2,G_ColorRed,G_ColorGreen}--所有需要显示的文字颜色
					local defHeight,attOrDefTotal,attOrDefLost
					for g=1,2 do
						if g==2 then
							cellHeight = defHeight-20
						end
						if g==1 then
							personStr=getlocal("fight_content_attacker",{attacker})
							attOrDefTotal =G_clone(attTotal)
							attOrDefLost =G_clone(attLost)
						elseif g==2 then
							local isAttacker=emailVoApi:isAttacker(report,self.chatSender)
							attOrDefTotal =G_clone(defTotal)
							attOrDefLost =G_clone(defLost)
							local defendName=defender
							if hasHelpDefender==true then
								defendName=helpDefender
							end
							if isAttacker==true then
								if report.islandType==7 then
									local rebelData=report.rebel or {}
									local rebelLv=rebelData.rebelLv or 1
									local rebelID=rebelData.rebelID or 1
									personStr=defenderStr..getlocal("fight_content_defender",{G_getIslandName(islandType,nil,rebelLv,rebelID)})
								elseif report.islandType==6 then
									personStr=defenderStr..getlocal("fight_content_defender",{defendName})
								elseif report.islandType==8 then
									personStr=defenderStr..getlocal("fight_content_defender",{G_getIslandName(islandType,nil,report.level)})
								else
									if report.islandOwner>0 then
										personStr=defenderStr..getlocal("fight_content_defender",{defendName})
									else
										personStr=defenderStr..getlocal("fight_content_defender",{G_getIslandName(islandType)})
									end
								end
							else
								personStr=defenderStr..getlocal("fight_content_defender",{defendName})
							end
						end
						local attContent=GetTTFLabel(personStr,self.txtSize)
						attContent:setAnchorPoint(ccp(0,0.5))
						attContent:setPosition(ccp(10,cellHeight-40))
						cell:addChild(attContent,2)

						if g==1 then
							attContent:setColor(G_ColorGreen)
						elseif g==2 then
							attContent:setColor(G_ColorRed)
						end

						local function sortAsc(a, b)
							if sortByIndex then
								if a.id and b.id and tonumber(a.id) and tonumber(b.id) then
									return a.id < b.id
								end
							else
								if a.type==b.type then
									if a.id and b.id and tonumber(a.id) and tonumber(b.id) then
										return a.id < b.id
									end
						        end
							end
					    end
						table.sort(attOrDefTotal,sortAsc)
						local lablSize = self.txtSize-9
						local lablSizeO	= self.txtSize -8
						if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" then
							lablSize =self.txtSize
							lablSizeO =self.txtSize-3
						elseif G_getCurChoseLanguage() =="ru" then
							lablSize =self.txtSize-9+2
						end
						local lbPosWIdth = 6
						for k,v in pairs(armysContent) do
							local armyLb=GetTTFLabelWrap(v,lablSize,CCSizeMake(hCellWidth*0.1+70,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
							armyLb:setAnchorPoint(ccp(0.5,0.5))
							if k >1 then
								lbPosWIdth =7
							end
							armyLb:setPosition(ccp(hCellWidth*k/lbPosWIdth+((k-1)*70),cellHeight-90))
						    cell:addChild(armyLb,2)
						    armyLb:setColor(showColor[k])
						end
						
						local localLeaves = {}
						for i=1,4 do
							local localStr
							local pos = 50
							if i ==1 then
								for k,v in pairs(attOrDefTotal) do
									if v and v.name then
										localStr=v.name
										local armyStr =GetTTFLabelWrap(localStr,lablSizeO,CCSizeMake(hCellWidth*0.1+70,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
										armyStr:setAnchorPoint(ccp(0.5,0.5))
										armyStr:setPosition(ccp(hCellWidth*i/6+((i-1)*70),cellHeight-90-((pos-1)*k)))
									    cell:addChild(armyStr,2)
									    armyStr:setColor(showColor[i])
						    		end
						    		if tankCfg[v.id].isElite==1 then
										local pickedSp = CCSprite:createWithSpriteFrameName("picked_icon1.png")
								        -- pickedSp:setScale()
								        pickedSp:setAnchorPoint(ccp(0.5,0.5))
								        pickedSp:setPosition(ccp(15,cellHeight-90-(49*k)))
								        cell:addChild(pickedSp,2)
								    end
						    		if k == SizeOfTable(attOrDefTotal) then
						    			defHeight =cellHeight-90-((pos-1)*k)
									end
								end
							end
							if i==2 then
								for k,v in pairs(attOrDefTotal) do
									table.insert(localLeaves,{num=v.num})
									-- G_dayin(localLeaves)
								end
								for k,v in pairs(attOrDefTotal) do
									if v and v.num then
										localStr=v.num
										local armyStr =GetTTFLabelWrap(localStr,self.txtSize,CCSizeMake(hCellWidth-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
										armyStr:setAnchorPoint(ccp(0.5,0.5))
										armyStr:setPosition(ccp(hCellWidth*i/7+((i-1)*70),cellHeight-90-((pos-1)*k)))
									    cell:addChild(armyStr,2)
									    armyStr:setColor(showColor[i])
									    
						    		end 								
								end
							end
							if i==3 then
								local lostNum
								if SizeOfTable(attOrDefLost) ==0 then
									lostNum =attOrDefTotal
								elseif SizeOfTable(attOrDefLost) >0 and SizeOfTable(attOrDefLost) ~=SizeOfTable(attOrDefTotal) then
									local ishere =0
									for k,v in pairs(attOrDefTotal) do
										for m,n in pairs(attOrDefLost) do
											if m then
												if v.id ==n.id then
													ishere =0
													break
												else
													ishere =1
												end
											end
										end
										if ishere ==1 then
											table.insert(attOrDefLost,v)
											for h,j in pairs(attOrDefLost) do
												 if j.id ==v.id then
												 	j.num =0
												 end
											end
											ishere =0
										end
									end										
									lostNum =attOrDefLost
								else
									lostNum =attOrDefLost
								end
								local function sortAsc(a, b)
									if sortByIndex then
										if a.id and b.id and tonumber(a.id) and tonumber(b.id) then
											return a.id < b.id
										end
									else
										if a.type==b.type then
											if a.id and b.id and tonumber(a.id) and tonumber(b.id) then
												return a.id < b.id
											end
								        end
									end
							    end
								table.sort(lostNum,sortAsc)									
								for k,v in pairs(lostNum) do
									if v and v.num and SizeOfTable(attOrDefLost) >=1 then
										localStr=v.num
										--攻打叛军的损失部队1%直接损失
										if g==1 and report.islandType==7 then
											localStr =  math.floor(v.num * 0.01)
										end
									else
						    			localStr=0
						    		end
										local armyStr =GetTTFLabelWrap(localStr,self.txtSize,CCSizeMake(hCellWidth-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
										armyStr:setAnchorPoint(ccp(0.5,0.5))
										armyStr:setPosition(ccp(hCellWidth*i/7+((i-1)*70),cellHeight-90-((pos-1)*k)))
									    cell:addChild(armyStr,2)
									    armyStr:setColor(showColor[i])
									    if localLeaves and localLeaves[k] and localLeaves[k].num then
										    localLeaves[k].num=localLeaves[k].num-localStr
										end
								end
							end
							if i==4 then
								for k,v in pairs(localLeaves) do
									if v and v.num then
										localStr=v.num
										local armyStr =GetTTFLabelWrap(localStr,self.txtSize,CCSizeMake(hCellWidth-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
										armyStr:setAnchorPoint(ccp(0.5,0.5))
										armyStr:setPosition(ccp(hCellWidth*i/7+((i-1)*70),cellHeight-90-((pos-1)*k)))
									    cell:addChild(armyStr,2)
									    armyStr:setColor(showColor[i])
						    		end 								
								end
								localLeaves =nil
							end						
						end						
					end
					if SizeOfTable(attOrDefTotal) >=1 then
						repairStr=getlocal("fight_content_tip_1")
						local repairLb =GetTTFLabelWrap(repairStr,25,CCSizeMake(hCellWidth-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
						repairLb:setPosition(ccp(10,defHeight-70))
						repairLb:setAnchorPoint(ccp(0,0.5))
						cell:addChild(repairLb,2)
						repairLb:setColor(G_ColorOrange2)
					end
				else
					attackerStr=getlocal("fight_content_attacker",{attacker}).."\n"
					table.insert(content,{attackerStr,htSpace})
					for k,v in pairs(attLost) do
						if v and v.name and v.num then
							attackerLost=attackerLost.."    "..(v.name).." -"..tostring(v.num).."\n"
						end
					end
					table.insert(content,{attackerLost,perSpace+htSpace,G_ColorRed})
					local defendName=defender
					if hasHelpDefender==true then
						defendName=helpDefender
					end
					if isAttacker==true then
						if report.islandType==6 then
							defenderStr=defenderStr..getlocal("fight_content_defender",{defendName}).."\n"
						else
							if report.islandOwner>0 then
								defenderStr=defenderStr..getlocal("fight_content_defender",{defendName}).."\n"
							else
								defenderStr=defenderStr..getlocal("fight_content_defender",{G_getIslandName(islandType)}).."\n"
							end
						end
					else
						defenderStr=defenderStr..getlocal("fight_content_defender",{defendName}).."\n"
					end
					table.insert(content,{defenderStr,perSpace*attackerLostNum+perSpace+htSpace})
					for k,v in pairs(defLost) do
						if v and v.name and v.num then
							defenderLost=defenderLost.."    "..(v.name).." -"..tostring(v.num).."\n"
						end
					end
					table.insert(content,{defenderLost,perSpace*attackerLostNum+perSpace*2+htSpace,G_ColorRed})
					repairStr=getlocal("fight_content_tip_1")
					table.insert(content,{repairStr,perSpace*(2+attackerLostNum+defenderLostNum)+htSpace})

					cellHeight=perSpace*(4+attackerLostNum+defenderLostNum)+htSpace
					for k,v in pairs(content) do
						if v~=nil and v~="" then
							local contentMsg=content[k]
							local message=""
							local pos=0
							local color
							if type(contentMsg)=="table" then
								message=contentMsg[1]
								pos=contentMsg[2]
								color=contentMsg[3]
							else
								message=contentMsg
							end
							if message~=nil and message~="" then
						        local contentLb=GetTTFLabel(message,self.txtSize)
								if k==2 then
						    		contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(hCellWidth-10,60*attackerLostNum),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
								elseif k==4 then
									contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(hCellWidth-10,60*defenderLostNum),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
								elseif k==5 then
									contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(hCellWidth,60*1.5),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
								end
								contentLb:setAnchorPoint(ccp(0,1))
								contentLb:setPosition(ccp(10,cellHeight-pos))
							    cell:addChild(contentLb,2)
						        if color~=nil then
							        contentLb:setColor(color)
							    end
							end
						end
				    end
			    end
            else
            	self.reportBaseShow:showCellInfoByIdx(idx+1,cell,self.cellHeightTb[idx+1])
            end
	        do 
	            return cell
	        end
		end


		local islandType,attacker,defender,attackerAllianceName,defenderAllianceName,helpDefender,helpDefenderAllianceName,hasHelpDefender,aLandform,dLandform,landform=reportVoApi:formatReportData(report)

		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		if idx==0 then
            local backSprie1=LuaCCSprite:createWithSpriteFrameName("newUI_titleBkg1.png",cellClick)
		    backSprie1:ignoreAnchorPointForPosition(false)
		    backSprie1:setAnchorPoint(ccp(0,0))
		    backSprie1:setIsSallow(false)
		    backSprie1:setTouchPriority(-(self.layerNum-1)*20-2)
		    cell:addChild(backSprie1,1)
			
			local titleLabel
			local content=reportVoApi:getReportContent(report,self.chatSender)
			local cellHeight = self:getcellhight()
			if rtype==2 then
				backSprie1:setPosition(ccp(0, cellHeight-50))
				titleLabel=GetTTFLabel(getlocal("scout_content_target_info"),G_t5)
			elseif rtype==4 or rtype==5 then
				backSprie1:setPosition(ccp(0, cellHeight-50))
				titleLabel=GetTTFLabel(getlocal("scout_content_target_info"),G_t5)
			elseif rtype==6 then
				backSprie1:setPosition(ccp(0, cellHeight-50))
				titleLabel=GetTTFLabel(getlocal("forceInformation"),G_t5)

				local searchtype=report.searchtype
				if searchtype==1 then
					if report.resource and SizeOfTable(report.resource)>0 then
						if report.resource.u or report.resource.r or report.resource.ad or report.resource.uniformTech then
							report.resource=FormatItem(report.resource)
						end
						local resourceTab={}
						for k,v in pairs(report.resource) do
							if v and v.num and v.num>0 then
								table.insert(resourceTab,v)
							end
						end
						local resNum=SizeOfTable(resourceTab)
						if resNum>0 then
							for k,v in pairs(resourceTab) do
								local px,py
								if resNum>4 then
									px,py=140+((k-1)%4)*130,110-50*((math.ceil(k/4))-1)
								else
									px,py=140+((k-1)%4)*130,65
								end
								local resIcon=G_getNoBgResIcon(v)
								if resIcon then
									local posX = px-30
									if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
										posX = px+50
									end
						    		resIcon:setPosition(ccp(posX,py))
						    		cell:addChild(resIcon,1)
						    		local resNumLb=GetTTFLabel(FormatNumber(v.num),G_t5)
						    		resNumLb:setAnchorPoint(ccp(0,0.5))
						    		resNumLb:setPosition(ccp(resIcon:getPositionX()+resIcon:getContentSize().width/2+5,py))
						    		cell:addChild(resNumLb,1)
						    	end
					    	end
						end
					end
				else
					backSprie1:setVisible(false)
					titleLabel:setVisible(false)
				end
			elseif rtype == 9 then -- 击飞其他玩家后收到的奖励报告
				backSprie1:setPosition(ccp(0, cellHeight-50))
				titleLabel=GetTTFLabel(getlocal("hitfly_email_title1"),G_t5)
			elseif rtype == 10 then -- 自己被击飞后收到的报告
				backSprie1:setPosition(ccp(0, cellHeight-50))
				titleLabel=GetTTFLabel(getlocal("hitfly_email_title2"),G_t5)
			end
			titleLabel:setPosition(getCenterPoint(backSprie1))
			-- titleLabel:setColor(G_subTitleColor)
			backSprie1:addChild(titleLabel,2)

			local contentLbHight=0
			for k,v in pairs(content) do
				if content[k]~=nil and content[k]~="" then
					local contentMsg=content[k]
					local message=""
					local color
					if type(contentMsg)=="table" then
						message=contentMsg[1]
						color=contentMsg[2]
					else
						message=contentMsg
					end
                    local contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(self.txtSize*22, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    local msgHeight=contentLb:getContentSize().height
                    if color and type(color)~="table" then
					       contentLb:setColor(color) 
                    end
				    contentLb:setAnchorPoint(ccp(0,1))
					if contentLbHight==0 then
						contentLbHight = cellHeight-60
					end
				    contentLb:setPosition(ccp(20,contentLbHight))
				    contentLbHight = contentLbHight - msgHeight
				    cell:addChild(contentLb,1)
				end
		    end

			-- 击飞奖励展示
			local function addReward(awardTb)
				if contentLbHight==0 then
					contentLbHight = cellHeight-60
				end
				local awardIndex = 0
				for k, v in pairs(awardTb) do
					if v then
						awardIndex = awardIndex + 1
						-- local posX = (awardIndex%2==0) and 20 or 320
						-- local posY = contentLbHight - (math.ceil(awardIndex/2) - 1) * 120
						local posX = 25
						local posY = contentLbHight - (awardIndex - 1) * 120
						local iconSize = 100
						-- 图标
						local icon = G_getItemIcon(v,100)
						icon:setPosition(ccp(posX,posY))
						icon:setAnchorPoint(ccp(0, 1))
						cell:addChild(icon)

						-- 名字
						local nameLb = G_addLb(cell, ccp(posX+iconSize+20, posY - 20), v.name, G_getLS(25, 18), {anchorCcp=ccp(0,1)})

						-- 数量
						local numLb = G_addLb(cell, ccp(nameLb:getPositionX(), nameLb:getPositionY() - G_getH(nameLb) - 20), FormatNumber(v.num), G_getLS(25, 18), {anchorCcp=ccp(0, 1)})
					end
				end
			end

			if report.award then
				addReward(report.award)
			end

		elseif idx==1 then
            local backSprie2=LuaCCSprite:createWithSpriteFrameName("newUI_titleBkg1.png",function()end)
		    backSprie2:ignoreAnchorPointForPosition(false)
		    backSprie2:setAnchorPoint(ccp(0,0))
		    backSprie2:setIsSallow(false)
		    backSprie2:setTouchPriority(-(self.layerNum-1)*20-2)
		    cell:addChild(backSprie2,1)
			local titleLabel2
			if rtype==2 then
				if report.islandType==7 then
					titleLabel2=GetTTFLabel(getlocal("alliance_challenge_enemy_info"),G_t5)
					backSprie2:setPosition(ccp(0, self.cellHeightTb[idx+1]-backSprie2:getContentSize().height+3))
					local sizeLb=self.cellHeightTb[idx+1]-backSprie2:getContentSize().height-110
					local shipTab=report.defendShip
					for k=1,6 do
						local width = self.bgLayer:getContentSize().width-(math.ceil(k/3))*280
						local height = sizeLb-(((k-1)%3)*220+60)

						local function touchClick(hd,fn,idx)
						end
						local bgSp =LuaCCScale9Sprite:createWithSpriteFrameName("BgEmptyTank.png",CCRect(10, 10, 20, 20),touchClick)
						bgSp:setContentSize(CCSizeMake(150, 150))
						bgSp:ignoreAnchorPointForPosition(false)
						bgSp:setAnchorPoint(ccp(0,0))
						bgSp:setIsSallow(false)
						bgSp:setTouchPriority(-(self.layerNum-1)*20-2)
						bgSp:setPosition(ccp(width,height))
						cell:addChild(bgSp,1)
						
						local v
						if shipTab then
							v=shipTab[k]
						end
						if v and v.pic and v.name and v.num then
							local icon = CCSprite:createWithSpriteFrameName(v.pic)
							icon:setPosition(getCenterPoint(bgSp))
							bgSp:addChild(icon,2)

							local str=(v.name).."("..v.num..")"
							local descLable = GetTTFLabelWrap(str,self.txtSize,CCSizeMake(self.txtSize*10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					        descLable:setAnchorPoint(ccp(0.5,1))
							descLable:setPosition(ccp(width+bgSp:getContentSize().width/2,height))
							cell:addChild(descLable,2)
						end
					end
				elseif report.islandType==6 then
					titleLabel2=GetTTFLabel(getlocal("fight_content_resource_info"),G_t5)
					local sizeLb=self.cellHeightTb[idx+1]-backSprie2:getContentSize().height-20
					local resource=report.resource
					for k,v in pairs(resource) do
						if v and v.pic and v.name and v.num then
							local width = 30
							local height = sizeLb-k*70
							local icon = CCSprite:createWithSpriteFrameName(v.pic)
					        icon:setAnchorPoint(ccp(0,0))
					      	icon:setPosition(ccp(width,height-10))
							cell:addChild(icon,2)
							if icon:getContentSize().width>100 then
								icon:setScaleX(100/150)
								icon:setScaleY(100/150)
							end
							icon:setScaleX(0.6)
							icon:setScaleY(0.6)
						
							local str=getlocal("scout_content_player_plunder",{(v.name),FormatNumber(v.num)})
							local numLable=GetTTFLabelWrap(str,self.txtSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter)
					        numLable:setAnchorPoint(ccp(0,0.5))
					        numLable:setPosition(ccp(width+icon:getContentSize().width/2+15,height+25))
							cell:addChild(numLable,2)
						end
					end
					backSprie2:setPosition(ccp(0,self.cellHeightTb[idx+1]-backSprie2:getContentSize().height+3))
				elseif report.islandType>0 and report.islandType<6 then
					titleLabel2=GetTTFLabel(getlocal("fight_content_resource_info"),G_t5)
					backSprie2:setPosition(ccp(0,self.cellHeightTb[idx+1]-backSprie2:getContentSize().height))
					local posY=self.cellHeightTb[idx+1]-backSprie2:getContentSize().height-20
					
					local function initResInfo(showType,picName,resName,value,posX,posY,scale)
				        local resSp = CCSprite:createWithSpriteFrameName(picName)
				        resSp:setScale(scale)
				        resSp:setPosition(ccp(posX,posY))
				        cell:addChild(resSp)

				        local midStr = "："
				        if G_getCurChoseLanguage()=="ar" then
				        	midStr = ""
				        end

				        local fontSize = G_getLS(G_t5,20)

				        local resNameLb=GetTTFLabel(resName..midStr,fontSize)
				        resNameLb:setAnchorPoint(ccp(0,0.5))
				        resNameLb:setPosition(ccp(posX+30,resSp:getPositionY()))
				        cell:addChild(resNameLb)
				        local valueStr
				        if showType==1 then
				        	valueStr=FormatNumber(value).."/h"
				        else
				        	valueStr=FormatNumber(value)
				        end
				        if valueStr then
				        	local resCountLb=GetTTFLabel(valueStr,fontSize)
					        resCountLb:setAnchorPoint(ccp(0,0.5))
					        resCountLb:setPosition(ccp(resNameLb:getPositionX()+resNameLb:getContentSize().width,resNameLb:getPositionY()))
					        cell:addChild(resCountLb)
				        end
					end
					
					local function showResources(showType,resTb)
						if resTb==nil then
							do return end
						end
						local resIdx=0
						local posX=0
						local resCount=SizeOfTable(resTb)
						for k,v in pairs(resTb) do
							resIdx=resIdx+1
							if resIdx%2==0 then
								posX=330
							else
								posX=35
							end
							local scale=1
							if v.type=="u" then
								scale=1.2
							elseif v.type=="r" then
								scale=1
							elseif v.type=="uniformTech" then
								scale=0.33
							end
							if showType==1 then
								initResInfo(showType,v.pic,v.name,v.speed,posX,posY,scale)
							else
								initResInfo(showType,v.pic,v.name,v.num,posX,posY,scale)
							end
							if resIdx%2==0 and resIdx~=resCount then
								posY=posY-45
							end
						end
					end

					local proStr
					local strColor=G_ColorWhite
					if (base.wl==1 and base.goldmine==1 and report.goldMineLv and report.goldMineLv>0) then
						proStr=getlocal("goldmine_output_effect")
						strColor=G_ColorYellowPro
					elseif (base.landFormOpen==1 and base.richMineOpen==1 and report.richLevel and report.richLevel>0) then
						proStr=getlocal("richmine_output_effect")
						strColor=worldBaseVoApi:getRichMineColorByLv(report.richLevel)
					else
						proStr=getlocal("custom_output_effect")
					end
					if proStr then
					    local mineResLb=GetTTFLabel(proStr,G_t5)
				        mineResLb:setAnchorPoint(ccp(0,0.5))
				        mineResLb:setColor(strColor)
				        mineResLb:setPosition(ccp(25,posY))
				        cell:addChild(mineResLb)
					end		
			        posY=posY-40
					showResources(1,self.output)
			        posY=posY-30


					if report.islandOwner>0 then
				        local gatherLb=GetTTFLabel(getlocal("gather_output_defend"),G_t5)
				        gatherLb:setAnchorPoint(ccp(0,1))
				        gatherLb:setPosition(ccp(25,posY))
				        gatherLb:setColor(G_ColorYellowPro)
				        cell:addChild(gatherLb)
				        posY=posY-55
						showResources(2,report.resource)
					end
				end
			elseif rtype==4 then
				backSprie2:setPosition(ccp(0,self.cellHeightTb[idx+1]-backSprie2:getContentSize().height+3))		
				titleLabel2=GetTTFLabel(getlocal("resource_gather_pro"),G_t5)
				
			    local posY=backSprie2:getPositionY()-backSprie2:getContentSize().height-20
				local function initResInfo(picName,resName,value,posX,posY,scale)
			        local resSp = CCSprite:createWithSpriteFrameName(picName)
			        resSp:setScale(scale)
			        resSp:setPosition(ccp(posX,posY))
			        resSp:setAnchorPoint(ccp(0,0.5))
			        cell:addChild(resSp)

			        local fontSize = G_getLS(22,18)
				    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
				        fontSize = 18
				    end

			        local resNameLb=G_addWrapLb(cell, ccp(posX+resSp:getContentSize().width+10,posY+resSp:getContentSize().height*resSp:getScaleY()/2), resName.."：", fontSize, 175, {anchorCcp = ccp(0, 1), fColor = G_ColorWhite, lbType = "left", lbTypeV = "top"})
	
		        	local resCountLb=GetTTFLabel(FormatNumber(value),fontSize)
			        resCountLb:setAnchorPoint(ccp(0,1))
			        resCountLb:setPosition(ccp(resNameLb:getPositionX(),resNameLb:getPositionY()-resNameLb:getContentSize().height-20))
			        cell:addChild(resCountLb)		       
				end

				local function showResources()
					local resIdx=0
					local posX=0
					for k,v in pairs(report.resource) do
						if v.num>0 then
							resIdx=resIdx+1
						end
						if resIdx%2==0 then
							posX=320
						else
							posX=20
						end
						if v.num>0 then
							initResInfo(v.pic,v.name,v.num,posX,posY,1)
						end
						if resIdx%2==0 then
							posY=posY-120
						end
					end
				end
				showResources()
			elseif rtype==6 then
				backSprie2:setPosition(ccp(0,self.cellHeightTb[idx+1]-backSprie2:getContentSize().height+3))		
				titleLabel2=GetTTFLabel(getlocal("search_fleet_report_sub_title2"),G_t5)
				
				local shipTab=report.defendShip or {}
				local tankX=445
	            local tankY=130
				for i=0,1,1 do
			        for j=0,2,1 do
			        	local inedx=((j+1)+(i*3))
						local function touch( ... )
						end
						local emptyTankSp=CCSprite:createWithSpriteFrameName("emptyTank.png")
			            local touchSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
			            touchSp:setTag(inedx)
			            touchSp:setIsSallow(true)
			            touchSp:setContentSize(CCSizeMake(emptyTankSp:getContentSize().width,emptyTankSp:getContentSize().height))
			            touchSp:setScale(0.9)
			            -- local selectTankBg1=CCSprite:createWithSpriteFrameName("emptyTank.png")
			            emptyTankSp:setPosition(ccp(touchSp:getContentSize().width/2,touchSp:getContentSize().height/2))
			            touchSp:addChild(emptyTankSp,1)
			            -- local selectTankBg2=CCSprite:createWithSpriteFrameName("selectTankBg2.png")
			            -- selectTankBg2:setAnchorPoint(ccp(0.5,0))
			            -- selectTankBg2:setPosition(ccp(touchSp:getContentSize().width/2,15))
			            -- touchSp:addChild(selectTankBg2)
			            -- local posSp=CCSprite:createWithSpriteFrameName("tankPos"..inedx..".png")
			            -- posSp:setPosition(ccp(touchSp:getContentSize().width/2,touchSp:getContentSize().height/2-10))
			            -- touchSp:addChild(posSp)
			            touchSp:setPosition(tankX-300*i,backSprie2:getContentSize().height-tankY-150*j)
			            backSprie2:addChild(touchSp,1)

			            print("inedx",inedx,shipTab[inedx])
			            if shipTab and shipTab[inedx] then
			            	local tankItem=shipTab[inedx]
			            	print("tankItem",tankItem.key,tankItem.num)
			            	if tankItem.key and tankItem.num and tankItem.num>0 then
				            	local tankId=tankItem.key 
				            	local num=tankItem.num
				            	local id=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
					            local capInSet = CCRect(20, 20, 10, 10)
							    local tankBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,touch)
							    tankBg:setContentSize(CCSizeMake(touchSp:getContentSize().width, touchSp:getContentSize().height))
							    tankBg:setPosition(getCenterPoint(touchSp))
							    -- tankBg:setTouchPriority(-(layerNum-1)*20-5)
							    -- tankBg:setIsSallow(true)
							    touchSp:addChild(tankBg,2)
							    print("tankCfg[id].icon=",tankCfg[id].icon)
							    local spAdd=CCSprite:createWithSpriteFrameName(tankCfg[id].icon)
							    spAdd:setScale(0.6)
							    spAdd:setAnchorPoint(ccp(0,0.5));
							    spAdd:setPosition(ccp(5,touchSp:getContentSize().height/2))
							    touchSp:addChild(spAdd,2)
							    local cnOrDeTheightPos = nil
							    local cnOrDeTNumheiPos = nil
							    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
							        cnOrDeTheightPos=55
							        cnOrDeTNumheiPos=40
							    else
							        cnOrDeTheightPos=50
							        cnOrDeTNumheiPos=30
							    end
							    local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[id].name),22,CCSizeMake(170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop);
							    soldiersLbName:setAnchorPoint(ccp(0,1));
							    soldiersLbName:setPosition(ccp(spAdd:getContentSize().width*0.6+5,touchSp:getContentSize().height/2+cnOrDeTheightPos));
							    touchSp:addChild(soldiersLbName,2);
							    local soldiersLbNum = GetTTFLabel(num,22);
							    soldiersLbNum:setAnchorPoint(ccp(0,0.5));
							    soldiersLbNum:setPosition(ccp(spAdd:getContentSize().width*0.6+10,touchSp:getContentSize().height/2-cnOrDeTNumheiPos));
							    touchSp:addChild(soldiersLbNum,2);
							end
						end
			        end
				end
			end
			titleLabel2:setPosition(getCenterPoint(backSprie2))
			-- titleLabel2:setColor(G_subTitleColor)
			backSprie2:addChild(titleLabel2,2)
		elseif idx==2 and report.islandType ~= 8 then
		    local backSprie3 =LuaCCSprite:createWithSpriteFrameName("newUI_titleBkg1.png",cellClick)
		    backSprie3:ignoreAnchorPointForPosition(false)
		    backSprie3:setAnchorPoint(ccp(0,0))
		    backSprie3:setIsSallow(false)
		    backSprie3:setTouchPriority(-(self.layerNum-1)*20-2)
		    cell:addChild(backSprie3,1)

			local titleLabel3
			if rtype==2 then
				titleLabel3=GetTTFLabel(getlocal("alliance_challenge_enemy_info"),G_t5)
				backSprie3:setPosition(ccp(0, 220*3+10))
				
				local shipTab=report.defendShip
				local ty=backSprie3:getPositionY()+125
			    local posTb={ccp(175,ty-285), ccp(352,ty-372), ccp(526,ty-454), ccp(122,ty-469), ccp(298,ty-555), ccp(472,ty-636)}
				for k=1,6 do
					--local width = 80+((k-1)%2)*280
					--local height = sizeLb-(math.floor((k+1)/2))*220
					-- local width = self.bgLayer:getContentSize().width-(math.ceil(k/3))*280
					-- local height = sizeLb-(((k-1)%3)*220+60)

					local bgSp =CCSprite:createWithSpriteFrameName("troops_boatBkg.png")
					bgSp:setAnchorPoint(ccp(0,0))
					bgSp:setPosition(posTb[k].x-100,posTb[k].y)
					cell:addChild(bgSp,1)
					
					local v
					if shipTab then
						v=shipTab[k]
					end
					if v and v.pic and v.name and v.num then
						--士兵图像
					    local touchSp, plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(v.key)))
					    local cx=G_getW(bgSp)*0.5
					    local cy=G_getH(bgSp)*0.5
					    touchSp:setPosition(cx,cy)
					    touchSp:setTag(9000+k)
					    bgSp:addChild(touchSp,3)

					    print("add plist....", id, pos, plist and plist.plist)

					    if pos then
					        if self.listTb[pos] and self.listTb[pos].plist then
					            print("error!!!\nerror!!!\nerror!!!\nerror!!!\nerror!!!\nerror!!!\n")
					        end
					        self.listTb[pos]=plist
					    end

					    cy2=cy-35
					    G_addSp(bgSp, ccp(cx,cy2), "troops_boatNameBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=4, scale=1.2})
					    G_addWrapLb(bgSp, ccp(cx,cy2), getlocal(v.name), G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center"})
					    G_addLb(bgSp, ccp(cx,cy2), v.num, 18, {anchorCcp=ccp(0.5,1), childNum=5})
					end
				end
			end
			titleLabel3:setPosition(getCenterPoint(backSprie3))
			backSprie3:addChild(titleLabel3,2)
			-- titleLabel3:setColor(G_subTitleColor)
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
 
function emailDetailDialog:setName(name,uId)
    self.target=name
    self.emailReceiverUId = tonumber(uId)
    self.targetBoxLabel:setString(self.target)
end

function emailDetailDialog:getShipContentHeight(report)
	local attackerLostNum=0
	local defenderLostNum=0
	local attackerTotalNum=0
	local defenderTotalNum=0
	local attLost={}
	local defLost={}
	if report.lostShip.attackerTotal then
		if report.lostShip.attackerTotal.o then
			attackerTotalNum=SizeOfTable(report.lostShip.attackerTotal.o)
		else
			attackerTotalNum=SizeOfTable(report.lostShip.attackerTotal)
		end
	end
	if report.lostShip.defenderTotal then
		if report.lostShip.defenderTotal.o then
			defenderTotalNum=SizeOfTable(report.lostShip.defenderTotal.o)
		else
			defenderTotalNum=SizeOfTable(report.lostShip.defenderTotal)
		end
	end
	if report.lostShip.attackerLost then
		if report.lostShip.attackerLost.o then
			attackerLostNum=SizeOfTable(report.lostShip.attackerLost.o)
		else
			attackerLostNum=SizeOfTable(report.lostShip.attackerLost)
		end
	end
	if report.lostShip.defenderLost then
		if report.lostShip.defenderLost.o then
			defenderLostNum=SizeOfTable(report.lostShip.defenderLost.o)
		else
			defenderLostNum=SizeOfTable(report.lostShip.defenderLost)
		end
	end
	local height = 0
	if attackerTotalNum>0 or defenderTotalNum>0 then
		height=(self.txtSize+30)*(4+attackerTotalNum+defenderTotalNum)+50
		local repairLb =GetTTFLabelWrap(getlocal("fight_content_tip_1"),G_textSize,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		height = height + repairLb:getContentSize().height+20
	else
		height=(self.txtSize+10)*(4+attackerLostNum+defenderLostNum)+50
	end
	return height + 50
end
 
function emailDetailDialog:showReportInfo2(cell,report,isAttacker,addAward)
	local cellHight = self.cellHeightTb[2]
	local cellWidth = self.reportBaseShow:showReportInfoTitle(cell,getlocal("report_optimize_rewardTitle"),cellHight,false,nil,nil,true)
	local islandType,attacker,defender,attackerAllianceName,defenderAllianceName,helpDefender,helpDefenderAllianceName,hasHelpDefender,aLandform,dLandform,landform,richLevel,cityBoom,fromWay=reportVoApi:formatReportData(report)
	local startY = cellHight - 50 - 25
    local fontSize = 24
    if G_isLongLanguage() then
        fontSize=20
    end
	if islandType == 100 then
		local scoreGet = 0--攻打入侵军获得的积分
		if report.invader and report.invader.score then
			scoreGet = report.invader.score
		end
        
        startY = (cellHight - 50)/2

        local scoreLb = GetTTFLabel(getlocal("serverwar_point")..":",fontSize)
	    scoreLb:setAnchorPoint(ccp(1,0.5))
	    scoreLb:setPosition(ccp(cellWidth/2,startY))
	    cell:addChild(scoreLb)
	    scoreLb:setColor(G_ColorGreen)

	    local addScoreStr = ""
	    if scoreGet > 0 then
	    	addScoreStr = "+"
	    elseif scoreGet <  0 then
	    	addScoreStr = "-"
	    end
	    local scoreValueLb = GetTTFLabel(addScoreStr..FormatNumber(math.abs(scoreGet)),fontSize)
	    scoreValueLb:setAnchorPoint(ccp(0,0.5))
	    scoreValueLb:setPosition(ccp(cellWidth/2,startY))
	    cell:addChild(scoreValueLb)
	    if scoreGet > 0 then
		    scoreValueLb:setColor(G_ColorGreenLine)
		elseif scoreGet < 0 then
			scoreValueLb:setColor(G_ColorRed)
	    end
		do return end
	end

	local boomGet = 0--获得的繁荣度
	local medalGet = 0--获得的军功
	local resourceGet = {}--获得的资源
	local rewardGet = {}--获得的其他奖励

	--军功
	if islandType == 7 or islandType == 8 then
		if report.rp and report.rp[1] and tonumber(report.rp[1]) then
			medalGet=tonumber(report.rp[1]) or 0
		end
    else
    	if isAttacker == true then
            if report.rp and report.rp[1] and tonumber(report.rp[1]) then
				medalGet=tonumber(report.rp[1]) or 0
			end
    	else
    		if report.rp and report.rp[2] and tonumber(report.rp[2]) then
				medalGet=tonumber(report.rp[2]) or 0
			end
			if cityBoom and cityBoom~="" and tonumber(cityBoom) > 0 then
				boomGet = tonumber(cityBoom) * -1
			end
	    end
    end

    local resource = {}--资源
	if report.resource.u or report.resource.r or report.resource.ad or report.resource.uniformTech then
		resource=FormatItem(report.resource)
	else
		resource=report.resource
	end


	local addForShow = true
	for k,v in pairs(resource) do
		if v and v.type and v.key and v.num then
            addForShow = true
			if v.type == "u" then
				if v.key == "gold" or v.key == "r1" or v.key == "r2" or v.key == "r3" or v.key == "r4" then--得到五种基础资源
					resourceGet[v.key] =  v.num
					addForShow = false
				end
			end
			if addForShow == true then
				if v.key=="gems" then
					v.showNum =  "+"..v.num
				else
					if isAttacker==true then
						if report.isVictory==1 then
							v.showNum =  "+"..v.num
						else
							v.showNum =  "-"..v.num
						end
					else
						if report.isVictory==1 then
							v.showNum =  "-"..v.num
						else
							v.showNum =  "+"..v.num
						end
					end
				end
				table.insert(rewardGet,v)
			end
		end
	end

    local boomLb = GetTTFLabel(getlocal("player_boom_info",{""}),fontSize)
    boomLb:setAnchorPoint(ccp(1,0.5))
    boomLb:setPosition(ccp(150,startY))
    cell:addChild(boomLb)
    boomLb:setColor(G_ColorGreen)

    local addBoomStr = ""
    if boomGet > 0 then
    	addBoomStr = "+"
    elseif boomGet <  0 then
    	addBoomStr = "-"
    end
    local boomValueLb = GetTTFLabel(addBoomStr..FormatNumber(math.abs(boomGet)),fontSize)
    boomValueLb:setAnchorPoint(ccp(0,0.5))
    boomValueLb:setPosition(ccp(155,startY))
    cell:addChild(boomValueLb)
    
    if boomGet > 0 then
	    boomValueLb:setColor(G_ColorGreenLine)
	elseif boomGet < 0 then
		boomValueLb:setColor(G_ColorRed)
    end

    local medalLb = GetTTFLabel(getlocal("alliance_medals")..":",fontSize)
    medalLb:setAnchorPoint(ccp(1,0.5))
    medalLb:setPosition(ccp(cellWidth-150,startY))
    cell:addChild(medalLb)
    medalLb:setColor(G_ColorGreen)

    local addMedalStr = ""
    if medalGet > 0 then
    	addMedalStr = "+"
    elseif medalGet <  0 then
    	addMedalStr = "-"
    end
    local medalValueLb = GetTTFLabel(addMedalStr..FormatNumber(math.abs(medalGet)),fontSize)
    medalValueLb:setAnchorPoint(ccp(0,0.5))
    medalValueLb:setPosition(ccp(cellWidth-145,startY))
    cell:addChild(medalValueLb)
    if medalGet > 0 then
	    medalValueLb:setColor(G_ColorGreenLine)
	elseif medalGet < 0 then
		medalValueLb:setColor(G_ColorRed)
    end

    startY = startY - 25

    local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp:setScale(cellWidth/lineSp:getContentSize().width)
	lineSp:setPosition(ccp(cellWidth/2,startY))
	cell:addChild(lineSp)

	startY = startY - 25
	--稀土,钢铁,铝,钛,石油
	local resourcePic = {{"resource_gold.png","gold"},{"resource_r1.png","r1"},{"resource_r2.png","r2"},{"resource_r3.png","r3"},{"resource_r4.png","r4"}}
    local len = SizeOfTable(resourcePic)
    local singW = math.floor((cellWidth - 10)/len)
    local startX
    local value
	for i=1,len do
		startX = 5 + (i-1) * singW + 17
		local resSp = CCSprite:createWithSpriteFrameName(resourcePic[i][1])
		resSp:setPosition(ccp(startX,startY))
		cell:addChild(resSp)
        
        value = resourceGet[resourcePic[i][2]]
        if value == nil then
        	value = 0
        end
        
        local isGet = true
        if isAttacker==true then
			if report.isVictory==1 then
				isGet = true
			else
				isGet = false
			end
		else
			if report.isVictory==1 then
				isGet = false
			else
				isGet = true
			end
		end

		local resLb = GetTTFLabel(FormatNumber(value),18)
		resLb:setAnchorPoint(ccp(0,0.5))
		resLb:setPosition(ccp(startX+17,startY))
		cell:addChild(resLb)
		if value > 0 then
			if isGet == true then
			    resLb:setColor(G_ColorGreenLine)
			elseif isGet == false then
				resLb:setColor(G_ColorRed)
		    end
		end
	end

	if addAward then
		local rewardHeight = addAward(report,cell,nil,nil,rewardGet)
		if rewardHeight > 0 then
			startY = startY - 25
			local lineSp2=CCSprite:createWithSpriteFrameName("LineCross.png")
			lineSp2:setScale(cellWidth/lineSp2:getContentSize().width)
			lineSp2:setPosition(ccp(cellWidth/2,startY))
			cell:addChild(lineSp2)
		end
	end
end

function emailDetailDialog:getDetailShowHeight()
	local height = 0
	local leng = SizeOfTable(self.cellHeightTb)
	if leng>=7 then 
		for k=7,leng do
			height = height + self.cellHeightTb[k]
		end
	end
	return height
end

function emailDetailDialog:dispose()
	self.sendSuccess=nil
	self.layerNum=nil
	self.eid=nil
    self.emailType=nil
	self.target=nil
	self.theme=nil
	self.replayBtn=nil
	self.attackBtn=nil
	self.writeBtn=nil
	self.deleteBtn=nil
	self.sendBtn=nil
	self.feedBtn=nil
	self.chatSender=nil
	self.chatReport=nil
	self.canSand=nil
	self.txtSize=nil
	self.themeBoxLabel=nil
    self.cellHight=nil
    self.awardHeight=nil

    self.cellHeightTb = nil
    self.headlinesData=nil

	if self.reportBaseShow then
		self.reportBaseShow:dispose()
	    self.reportBaseShow = nil
	end

	if self.listTb then
		for k,v in pairs(self.listTb) do
	        if v and v.plist then
	            spriteController:removePlist(v.plist)
	            spriteController:removeTexture(v.png)
	        end
	    end
	    self.listTb = nil
	end

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimize/reportOptimizeImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/reportOptimizeImage.pvr.ccz")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acAnniversary2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acAnniversary2.png")

    if G_isPressedPkg()==false then
		CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage.plist")
	    CCTextureCache:sharedTextureCache():removeTextureForKeyForce("public/accessoryImage.pvr.ccz")
	else
	end
    
    local JidongbuduiVo = activityVoApi:getActivityVo("jidongbudui")
	if JidongbuduiVo  then
        if G_curPlatName()=="21" or G_curPlatName()=="androidarab" then
          CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/arabTurkeyImage.plist")
          CCTextureCache:sharedTextureCache():removeTextureForKey("public/arabTurkeyImage.pvr.ccz")
        end
        
        if G_curPlatName()=="13" or G_curPlatName()=="androidzhongshouyouko" or G_curPlatName()=="androidzsykonaver" or G_curPlatName()=="androidzsykoolleh" or G_curPlatName()=="androidzsykotstore" then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("koImage/koAcIconImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("koImage/koAcIconImage.pvr.ccz")
        end

        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acJidongbudui.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/acJidongbudui.png")
    end
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/hero_icon_ar.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("ar/hero_icon_ar.png")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons2.plist")
	G_rp("public/heroMinister",1)
	G_rp("public/acYlbd/acYlbdImages")
	self=nil
end
