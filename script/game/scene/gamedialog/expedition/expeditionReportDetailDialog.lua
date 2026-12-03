expeditionReportDetailDialog=commonDialog:new()

function expeditionReportDetailDialog:new(layerNum,report,chatReport)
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
    self.cellHeightTb = {}
	require "luascript/script/game/scene/gamedialog/reportBaseShow"
	self.reportBaseShow = nil
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/reportOptimizeImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

--设置对话框里的tableView
function expeditionReportDetailDialog:initTableView()
	if self.report==nil or SizeOfTable(self.report)==0 then
		do return end
	end

	local report=self.report

	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-36))
	self.panelLineBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-98))
	self.reportBaseShow = reportBaseShow:new(self.layerNum,self.chatSender,3,self.report,self)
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
				battleScene:initData(data)
			end
		elseif tag==14 then
			local function deleteCallback(fn,data)
				if base:checkServerData(data)==true then
					expeditionVoApi:deleteReport(report.rid)
					self.sendSuccess=true
					expeditionVoApi:setFlag(0)
					base:tick()
					self:close(false)
				end
			end
			if self.sendSuccess==false then
				socketHelper:expeditionDelete(report.rid,deleteCallback)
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
			-- if report.type==1 then
				if report.isVictory==1 then
	            	chatContent=getlocal("expeditionReportWin",{report.place,report.enemyName})
	            else
	            	chatContent=getlocal("expeditionReportLose",{report.place,report.enemyName})
	            end
	        -- else
	        -- 	if report.isVictory==1 then
	        --     	chatContent=getlocal("arena_report_chat_msg2",{report.enemyName})
	        --     else
	        --     	chatContent=getlocal("arena_report_chat_msg3",{report.enemyName})
	        --     end
	        -- end
			if chatContent==nil then
				chatContent=""
			end
			--如果有联盟，选择联盟还是世界；没有则世界发送到世界 1为世界
			if report.report~=nil and SizeOfTable(report.report)>0 then
				local hasAlliance=allianceVoApi:isHasAlliance()
				local reportData=report.report or {}
				-- local reportData={}
				-- for k,v in pairs(report) do
				-- 	if k=="resource" then
				-- 		local resData={u={}}
				-- 		if v and SizeOfTable(v)>0 then
				-- 			for m,n in pairs(v) do
				-- 				if resData.u[m]==nil then
				-- 					resData.u[m]={}
				-- 				end
				-- 				resData.u[m][n.key]=n.num
				-- 			end
				-- 		end
				-- 		reportData[k]=resData
				-- 	elseif k=="award" then
				-- 		reportData[k]={}
				-- 		if report.report and report.report.r and type(report.report.r)=="table" then
				-- 			reportData[k]=report.report.r
				-- 		end
				-- 	elseif k=="lostShip" then
				-- 		local defLost={o={}}
				-- 		local attLost={o={}}
				-- 		if v and v.defenderLost then
				-- 			for m,n in pairs(v.defenderLost) do
				-- 				if defLost.o[m]==nil then
				-- 					defLost.o[m]={}
				-- 				end
				-- 				defLost.o[m][n.key]=n.num
				-- 			end
				-- 		end
				-- 		if v and v.attackerLost then
				-- 			for m,n in pairs(v.attackerLost) do
				-- 				attLost.o[m]={}
				-- 				if attLost.o[m]==nil then
				-- 					attLost.o[m]={}
				-- 				end
				-- 				attLost.o[m][n.key]=n.num
				-- 			end
				-- 		end
				-- 		reportData[k]={}
				-- 		reportData[k]["defenderLost"]=defLost
				-- 		reportData[k]["attackerLost"]=attLost
				-- 	else
				-- 		reportData[k]=v
				-- 	end
				-- end
				local isAttacker
				if report.type==1 then
					isAttacker=true
				else
					isAttacker=false
				end
				if hasAlliance==false then
					base.lastSendTime=base.serverTime
					local senderName=playerVoApi:getPlayerName()
					-- local level=playerVoApi:getPlayerLevel()
					-- local rank=playerVoApi:getRank()
					-- local language=G_getCurChoseLanguage()
                    -- local params={subType=1,contentType=2,message=chatContent,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),report=reportData,ts=base.serverTime,vip=playerVoApi:getVipLevel(),language=language,isExpedition=true,isAttacker=isAttacker,wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime()}
                    local params=playerVoApi:getPlayerDataForChatMsg(1,2,chatContent)
                    params["report"]=reportData
                    params["isExpedition"]=true
                    params["isAttacker"]=isAttacker
					chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
				else
                    local function sendReportHandle(tag,object)
                        base.lastSendTime=base.serverTime
                        local channelType=tag or 1
                        
                        local senderName=playerVoApi:getPlayerName()
                        -- local level=playerVoApi:getPlayerLevel()
                        -- local rank=playerVoApi:getRank()
            --             local allianceName
				        -- local allianceRole
				        -- if allianceVoApi:isHasAlliance() then
				        --     local allianceVo=allianceVoApi:getSelfAlliance()
				        --     allianceName=allianceVo.name
				        --     allianceRole=allianceVo.role
				        -- end
				        -- local language=G_getCurChoseLanguage()
                        -- local params={subType=channelType,contentType=2,message=chatContent,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),report=reportData,ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),language=language,isExpedition=true,isAttacker=isAttacker,wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime()}
                        local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
	                    params["report"]=reportData
	                    params["isExpedition"]=true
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
	self.bgLayer:addChild(sendSpriteMenu,2)
	replaySpriteMenu:setPosition(ccp(posXScale/4*1,height))
	deleteSpriteMenu:setPosition(ccp(posXScale/4*2,height))
	sendSpriteMenu:setPosition(ccp(posXScale/4*3,height))

	if report and report.report==nil or SizeOfTable(report.report)==0 then
		self.replayBtn:setEnabled(false)
		self.sendBtn:setEnabled(false)
	end
	if self.chatReport==true then
		self.deleteBtn:setEnabled(false)
		self.sendBtn:setEnabled(false)
	end
	
	
end
--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function expeditionReportDetailDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self.report==nil or SizeOfTable(self.report)==0 then
			return 0
		else
			return self.reportBaseShow:getShowCellNum()
		end
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		local width=400
		local height=0
		local report=self.report
		if idx == 2 and report.dmginfo == nil then --战损对比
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
			-- if report.lostShip.attackerLost then
			-- 	attackerLostNum=SizeOfTable(report.lostShip.attackerLost)
			-- end
			-- if report.lostShip.defenderLost then
			-- 	defenderLostNum=SizeOfTable(report.lostShip.defenderLost)
			-- end
			height=(self.txtSize+10)*(4+attackerLostNum+defenderLostNum)+50
		else
			height = self.reportBaseShow:getCellHeightByIdx(idx+1)
		end 
		self.cellHeightTb[idx+1]=height
        tmpSize=CCSizeMake(width,height)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local report=self.report
		if report==nil or SizeOfTable(report)==0 then
			do return end
		end
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local time=report.time or 0
		local enemyName=report.enemyName
		local isVictory=report.isVictory
		local place=report.place
		local attacker=report.name
		local defender=enemyName

		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local function cellClick(hd,fn,idx)
		end

		local function showShipContent()
			local backSprie4 =LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),cellClick)
		    backSprie4:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50, 50))
		    backSprie4:ignoreAnchorPointForPosition(false)
		    backSprie4:setAnchorPoint(ccp(0,0))
		    backSprie4:setIsSallow(false)
		    backSprie4:setTouchPriority(-(self.layerNum-1)*20-2)
		    cell:addChild(backSprie4,1)
		
			local titleLabel4=GetTTFLabel(getlocal("fight_content_ship_lose"),G_t4)
			titleLabel4:setPosition(getCenterPoint(backSprie4))
			backSprie4:addChild(titleLabel4,2)

			local attLost={}
			local defLost={}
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

			local attackerStr=""
			local attackerLost=""
			local defenderStr=""
			local defenderLost=""
			local repairStr=""
			local content={}
			
			local htSpace=50
			local perSpace=self.txtSize+10
			--损失的船
			local attackerLostNum=SizeOfTable(attLost)
			local defenderLostNum=SizeOfTable(defLost)
			backSprie4:setPosition(ccp(0, perSpace*(4+attackerLostNum+defenderLostNum)+10))
			
			attackerStr=getlocal("fight_content_attacker",{attacker}).."\n"
			table.insert(content,{attackerStr,htSpace})
			for k,v in pairs(attLost) do
				if v and v.name and v.num then
					attackerLost=attackerLost.."    "..(v.name).." -"..tostring(v.num).."\n"
				end
			end
			table.insert(content,{attackerLost,perSpace+htSpace,G_notOwnedColor})
			local defendName=defender
			defenderStr=defenderStr..getlocal("fight_content_defender",{defendName}).."\n"
			table.insert(content,{defenderStr,perSpace*attackerLostNum+perSpace+htSpace})
				for k,v in pairs(defLost) do
				if v and v.name and v.num then
					defenderLost=defenderLost.."    "..(v.name).." -"..tostring(v.num).."\n"
				end
			end
			table.insert(content,{defenderLost,perSpace*attackerLostNum+perSpace*2+htSpace,G_notOwnedColor})
			repairStr=getlocal("fight_content_tip_1")

			local cellHeight=perSpace*(4+attackerLostNum+defenderLostNum)+htSpace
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
				    		contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(backSprie4:getContentSize().width-10,60*attackerLostNum),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						elseif k==4 then
							contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(backSprie4:getContentSize().width-10,60*defenderLostNum),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						elseif k==5 then
							contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(backSprie4:getContentSize().width,60*1.5),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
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


		--战报改造
		if idx == 2 and report.dmginfo == nil then
            showShipContent()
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

function expeditionReportDetailDialog:getDetailShowHeight()
	local height = 0
	local leng = SizeOfTable(self.cellHeightTb)
	if leng>=6 then 
		for k=6,leng do
			height = height + self.cellHeightTb[k]
		end
	end
	return height
end
	
function expeditionReportDetailDialog:dispose()
	self.sendSuccess=nil
	self.layerNum=nil
	self.replayBtn=nil
	self.attackBtn=nil
	self.writeBtn=nil
	self.deleteBtn=nil
	self.sendBtn=nil
	self.chatSender=nil
	self.chatReport=nil
	self.canSand=nil
	self.txtSize=nil
    self.cellHeightTb = nil
    if self.reportBaseShow then
		self.reportBaseShow:dispose()
	    self.reportBaseShow = nil
	end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimize/reportOptimizeImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/reportOptimizeImage.pvr.ccz")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acAnniversary2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acAnniversary2.png")
end






