acLldjReportDetailDialog=commonDialog:new()

function acLldjReportDetailDialog:new(layerNum,report,chatReport,battleType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.layerNum=layerNum
	self.report=report
	self.chatReport=chatReport

	self.replayBtn=nil
	self.deleteBtn=nil
	self.sendBtn=nil

	self.sendSuccess=false
	self.canSand=true
	self.txtSize=G_textSize
    self.cellHight=nil
    self.battleType=battleType
    self.cellHeightTb = {}
	require "luascript/script/game/scene/gamedialog/reportBaseShow"
	self.reportBaseShow = nil
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/reportOptimizeImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")--箭头
    return nc
end

--设置对话框里的tableView
function acLldjReportDetailDialog:initTableView()
	if self.report==nil or SizeOfTable(self.report)==0 then
		do return end
	end

	local report=self.report

	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-36))
	self.panelLineBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-98))
	self.reportBaseShow = reportBaseShow:new(self.layerNum,self.chatSender,G_FIGHT_TYPE_LLDJ,self.report,self)
	self.reportBaseShow:initData()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-180),nil)
    self.tv:setPosition(ccp(15,90))
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)
	if self.reportBaseShow then
		self.reportBaseShow:setTv(self.tv)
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
			if report.report==nil or SizeOfTable(report.report)==0 then
				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
			else
				local isAttacker=false
				if report.type==1 then
					isAttacker=true
				end
				local data={data=report,isAttacker=isAttacker,isReport=true}
                data.battleType=self.battleType
				battleScene:initData(data)
			end
		elseif tag==14 then
			local function deleteCallback(fn,data)
				if base:checkServerData(data)==true then
					acLldjVoApi:deleteReport(report.rid)
					acLldjVoApi:setFlag(0)

					self.sendSuccess=true
					base:tick()
					self:close(false)
				end
			end
			if self.sendSuccess==false then
				acLldjVoApi:socketDeleteReport(report.rid, deleteCallback)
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
			if diffTime>=timeInterval then
				self.canSand=true
			end
			if self.canSand==nil or self.canSand==false then
				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,self.layerNum+1)
				do return end
			end
			self.canSand=false
			
			local sender=playerVoApi:getUid()
			local chatContent
			if report.type==1 then
				if report.isVictory==1 then
	            	chatContent=getlocal("arena_report_chat_msg",{report.enemyName})
	            else
	            	chatContent=getlocal("arena_report_chat_msg1",{report.enemyName})
	            end
	        else
	        	if report.isVictory==1 then
	            	chatContent=getlocal("arena_report_chat_msg2",{report.enemyName})
	            else
	            	chatContent=getlocal("arena_report_chat_msg3",{report.enemyName})
	            end
	        end
			if chatContent==nil then
				chatContent=""
			end
			--如果有联盟，选择联盟还是世界；没有则世界发送到世界 1为世界
			if report.report~=nil and SizeOfTable(report.report)>0 then
				local hasAlliance=allianceVoApi:isHasAlliance()
				local reportData=report.report or {}
                local reportId=report.rid
				local isAttacker
				if report.type==1 then
					isAttacker=true
				else
					isAttacker=false
				end
				if hasAlliance==false then
					base.lastSendTime=base.serverTime
					local senderName=playerVoApi:getPlayerName()
                    local params=playerVoApi:getPlayerDataForChatMsg(1,2,chatContent)
                    if reportId then
                    	params["reportId"]=reportId
                    else
	                    params["report"]=reportData
	                end
                    params["isAllianceWar"]=true
                    params["isAttacker"]=isAttacker
					--chatVoApi:addChat(1,sender,senderName,0,"",params)
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
					--mainUI:setLastChat()
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
				else
                    local function sendReportHandle(tag,object)
                        base.lastSendTime=base.serverTime
                        local channelType=tag or 1
                        
                        local senderName=playerVoApi:getPlayerName()
                        local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
	                    if reportId then
	                    	params["reportId"]=reportId
	                    else
		                    params["report"]=reportData
		                end
	                    params["isAllianceWar"]=true
	                    params["isAttacker"]=isAttacker
                        local aid=playerVoApi:getPlayerAid()
                        if channelType==1 then
                        	chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
                        elseif aid then
                            chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
                        end
                    end
                    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                    allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
				end
			end
		end
	end
	
	local scale=0.75
	self.replayBtn=GetButtonItem("letterBtnPlay.png","letterBtnPlay_Down.png","letterBtnPlay_Down.png",operateHandler,11,nil,nil)
	self.replayBtn:setScaleX(scale)
	self.replayBtn:setScaleY(scale)
	local replaySpriteMenu=CCMenu:createWithItem(self.replayBtn)
	replaySpriteMenu:setAnchorPoint(ccp(0.5,0))
	replaySpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	
	self.deleteBtn=GetButtonItem("letterBtnDelete.png","letterBtnDelete_Down.png","letterBtnDelete_Down.png",operateHandler,14,nil,nil)
	self.deleteBtn:setScaleX(scale)
	self.deleteBtn:setScaleY(scale)
	local deleteSpriteMenu=CCMenu:createWithItem(self.deleteBtn)
	deleteSpriteMenu:setAnchorPoint(ccp(0.5,0))
	deleteSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	
	self.sendBtn=GetButtonItem("letterBtnSend.png","letterBtnSend_Down.png","letterBtnSend_Down.png",operateHandler,16,nil,nil)
	self.sendBtn:setScaleX(scale)
	self.sendBtn:setScaleY(scale)
	local sendSpriteMenu=CCMenu:createWithItem(self.sendBtn)
	sendSpriteMenu:setAnchorPoint(ccp(0.5,0))
	sendSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)

	local height=45
	local posXScale=self.bgLayer:getContentSize().width

	self.bgLayer:addChild(replaySpriteMenu,2)
	self.bgLayer:addChild(deleteSpriteMenu,2)
	-- self.bgLayer:addChild(sendSpriteMenu,2)
	replaySpriteMenu:setPosition(ccp(posXScale*0.25,height))
	deleteSpriteMenu:setPosition(ccp(posXScale*0.75,height))
	-- sendSpriteMenu:setPosition(ccp(posXScale/4*3,height))

	
	
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acLldjReportDetailDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self.report==nil or SizeOfTable(self.report)==0 then
			return 0
		else
			return self.reportBaseShow:getShowCellNum()
		end
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		local width=400
		local height=30
		local report=self.report

		local function getShipContentHeight()
			local attackerLostNum=0
			local defenderLostNum=0
			local attLost={}
			local defLost={}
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
			return (self.txtSize+10)*(4+attackerLostNum+defenderLostNum)+50
		end
		if idx == 1 then
        	height = 0
        else
        	height = self.reportBaseShow:getCellHeightByIdx(idx+1)
        end
        self.cellHeightTb[idx+1] = height
		tmpSize=CCSizeMake(width,height)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local report=self.report
		if report==nil or SizeOfTable(report)==0 then
			do return end
		end
		local cell=CCTableViewCell:new()
		cell:autorelease()

		if idx == 1 then
            
        else
        	self.reportBaseShow:showCellInfoByIdx(idx+1,cell,self.cellHeightTb[idx+1])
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
	
function acLldjReportDetailDialog:dispose()
	self.sendSuccess=nil
	self.layerNum=nil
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
    self.cellHight=nil
    self.battleType=nil
    self.cellHeightTb = nil
    if self.reportBaseShow then
		self.reportBaseShow:dispose()
	    self.reportBaseShow = nil
	end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimize/reportOptimizeImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/reportOptimizeImage.pvr.ccz")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acAnniversary2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acAnniversary2.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroImage.pvr.ccz")
end






