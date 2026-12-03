alienWeaponRobReportDetailDialog=commonDialog:new()  -- 异星武器 掠夺战报详细

function alienWeaponRobReportDetailDialog:new(layerNum,report,chatReport,battleType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	nc.layerNum=layerNum
	nc.report=report

	nc.chatReport=chatReport
	nc.replayBtn=nil
	nc.deleteBtn=nil
	nc.sendBtn=nil

	nc.sendSuccess=false
	nc.canSand=true
	nc.txtSize=26
    nc.battleType=battleType -- 战斗类型
    nc.showReward = nil -- 显示奖励  战利品
    nc.cellHeightTb = {} -- 所有cell的高度

	require "luascript/script/game/scene/gamedialog/reportBaseShow"
	nc.reportBaseShow = nil
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/reportOptimizeImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

--设置对话框里的tableView
function alienWeaponRobReportDetailDialog:initTableView()
	if self.report==nil or SizeOfTable(self.report)==0 then
		do return end
	end

	-- 提取奖励数据
	if self.report.report then
		self.showReward = self.report.report.r
		if self.showReward then
			self.showReward = FormatItem(self.showReward) or nil
		end
	end

	local report=self.report

	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-36))
	self.panelLineBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-98))

	self.reportBaseShow = reportBaseShow:new(self.layerNum,self.chatSender,4,self.report,self)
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
					alienWeaponRobReportVoApi:deleteReport(report.rid)
					self.sendSuccess=true
					alienWeaponRobReportVoApi:setFlag(0)
					base:tick()
					self:close(false)
				end
			end
			if self.sendSuccess==false then
				socketHelper:alienweapon_dellog(report.rid,deleteCallback,1)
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
                    -- local params={subType=1,contentType=2,message=chatContent,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),report=reportData,ts=base.serverTime,vip=playerVoApi:getVipLevel(),language=language,isAllianceWar=true,isAttacker=isAttacker,wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime()}
                    local params = playerVoApi:getPlayerDataForChatMsg(1,2,chatContent)
                    params["report"]=reportData
                    params["isAllianceWar"]=true
                    params["isAttacker"]=isAttacker
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
				else
                    local function sendReportHandle(tag,object)
                        base.lastSendTime=base.serverTime
                        local channelType=tag or 1
                        
                        local senderName=playerVoApi:getPlayerName()
            --             local level=playerVoApi:getPlayerLevel()
            --             local rank=playerVoApi:getRank()
            --             local allianceName
				        -- local allianceRole
				        -- if allianceVoApi:isHasAlliance() then
				        --     local allianceVo=allianceVoApi:getSelfAlliance()
				        --     allianceName=allianceVo.name
				        --     allianceRole=allianceVo.role
				        -- end
				        -- local language=G_getCurChoseLanguage()
                        -- local params={subType=channelType,contentType=2,message=chatContent,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),report=reportData,ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),language=language,isAllianceWar=true,isAttacker=isAttacker,wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime()}
                        local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
	                    params["report"]=reportData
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

--得到战损部分高度
function alienWeaponRobReportDetailDialog:getShipContentHeight(report)
	local height = 0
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
	if attackerTotalNum>0 or defenderTotalNum>0 then
		height=(self.txtSize+30)*(4+attackerTotalNum+defenderTotalNum)+50
		local repairLb =GetTTFLabelWrap(getlocal("fight_content_tip_1"),25,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		height = height + repairLb:getContentSize().height+20
	else
		height=(self.txtSize+10)*(4+attackerLostNum+defenderLostNum)+50
	end
	return height
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienWeaponRobReportDetailDialog:eventHandler(handler,fn,idx,cel)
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
		if idx == 2 and report.dmginfo == nil then
        	height = self:getShipContentHeight(report)
        else
        	height = self.reportBaseShow:getCellHeightByIdx(idx+1)
        	if idx == 1 and self.showReward then
                height = height + math.ceil((SizeOfTable(self.showReward))/5)*150
            end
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

		local time=report.time or 0
		local enemyName=report.enemyName
		local isVictory=report.isVictory
		local rankChange=report.rankChange
		local isAttacker
		local attacker
		local defender
		if report.type==1 then
			isAttacker=true
			attacker=report.name
			defender=enemyName
		else
			isAttacker=false
			attacker=enemyName
			defender=report.name
		end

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
			
			local titleLabel4=GetTTFLabel(getlocal("fight_content_ship_lose"),30)
			titleLabel4:setPosition(getCenterPoint(backSprie4))
			backSprie4:addChild(titleLabel4,2)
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
			-- local repairStr=""
			local content={}
			
			local htSpace=0
			local perSpace=self.txtSize+10

			local attackerLostNum=SizeOfTable(attLost)
			local defenderLostNum=SizeOfTable(defLost)
			local attackerTotalNum = SizeOfTable(attTotal)
			local defenderTotalNum = SizeOfTable(defTotal)
			if attackerTotalNum>0 or defenderTotalNum>0 then
				perSpace=self.txtSize+30
				--损失的船
				-- local attackerLostNum=SizeOfTable(attLost)
				-- local defenderLostNum=SizeOfTable(defLost)
				-- local attackerTotalNum = SizeOfTable(attTotal)
				-- local defenderTotalNum = SizeOfTable(defTotal)
				-- backSprie4:setPosition(ccp(0, perSpace*(4+attackerTotalNum+defenderTotalNum)+10))
				backSprie4:setPosition(ccp(0,self.cellHeightTb[idx+1]-backSprie4:getContentSize().height))
				local hCellWidth = self.bgLayer:getContentSize().width-50
				local cellHeight =backSprie4:getPositionY()
				--local cellHeight=perSpace*(4+attackerLostNum+defenderLostNum)+htSpace
				local armysContent = {getlocal("battleReport_armysName"),getlocal("battleReport_armysNums"),getlocal("battleReport_armysLosts"),getlocal("battleReport_armysleaves")}

				local showColor = {G_ColorWhite,G_ColorOrange2,G_ColorRed,G_ColorGreen}--所有需要显示的文字颜色
				local defHeight,attOrDefTotal,attOrDefLost --
				for g=1,2 do --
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
					end
					local lbPosWIdth = 6
					for k,v in pairs(armysContent) do
						local armyLb=GetTTFLabelWrap(v,lablSize,CCSizeMake(backSprie4:getContentSize().width*0.1+70,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
									local armyStr =GetTTFLabelWrap(localStr,lablSizeO,CCSizeMake(backSprie4:getContentSize().width*0.1+70,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
									local armyStr =GetTTFLabelWrap(localStr,self.txtSize,CCSizeMake(backSprie4:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
									local armyStr =GetTTFLabelWrap(localStr,self.txtSize,CCSizeMake(backSprie4:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
									local armyStr =GetTTFLabelWrap(localStr,self.txtSize,CCSizeMake(backSprie4:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
				-- if SizeOfTable(attOrDefTotal) >=1 then
				-- 	repairStr=getlocal("fight_content_tip_1")
				-- 	local repairLb =GetTTFLabelWrap(repairStr,25,CCSizeMake(backSprie4:getContentSize().width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				-- 	repairLb:setPosition(ccp(10,defHeight-70))
				-- 	repairLb:setAnchorPoint(ccp(0,0.5))
				-- 	cell:addChild(repairLb,2)
				-- 	repairLb:setColor(G_ColorOrange2)
				-- end
			else
				--损失的船
				-- local attackerLostNum=SizeOfTable(attLost)
				-- local defenderLostNum=SizeOfTable(defLost)
				-- backSprie4:setPosition(ccp(0, perSpace*(4+attackerLostNum+defenderLostNum)+10))
				backSprie4:setPosition(ccp(0,self.cellHeightTb[idx+1]-backSprie4:getContentSize().height))
				
				--local lostStr=""
				local isAttacker=emailVoApi:isAttacker(report,self.chatSender)		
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
					--defenderStr=defenderStr..getlocal("fight_content_defender",{playerVoApi:getPlayerName()}).."\n"
					defenderStr=defenderStr..getlocal("fight_content_defender",{defendName}).."\n"
				end
				table.insert(content,{defenderStr,perSpace*attackerLostNum+perSpace+htSpace})
				for k,v in pairs(defLost) do
					if v and v.name and v.num then
						defenderLost=defenderLost.."    "..(v.name).." -"..tostring(v.num).."\n"
					end
				end
				table.insert(content,{defenderLost,perSpace*attackerLostNum+perSpace*2+htSpace,G_ColorRed})
				-- repairStr=getlocal("fight_content_tip_1")
				-- table.insert(content,{repairStr,perSpace*(2+attackerLostNum+defenderLostNum)+htSpace})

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
        end

		if idx == 1 then
			self.reportBaseShow:showCellInfoByIdx(idx+1,cell,self.cellHeightTb[idx+1],self.showReward)
        elseif idx == 2 and report.dmginfo == nil then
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

function alienWeaponRobReportDetailDialog:getDetailShowHeight()
	local height = 0
	local leng = SizeOfTable(self.cellHeightTb)
	if leng>=7 then 
		for k=7,leng do
			height = height + self.cellHeightTb[k]
		end
	end
	return height
end
	
function alienWeaponRobReportDetailDialog:dispose()
	self.sendSuccess=nil
	self.layerNum=nil
	self.replayBtn=nil
	self.attackBtn=nil
	self.deleteBtn=nil
	self.sendBtn=nil
	self.chatSender=nil
	self.chatReport=nil
	self.canSand=nil
	self.txtSize=nil
    self.battleType=nil
    self.showReward = nil
    self.cellHeightTb = nil

    self.btnSpace = nil--变强按钮所占高度
    self.qiangduSpace = nil
    self.iconSize = nil --所有图标的大小
    self.iconSpace = nil --所有图标的间隔
    if self.reportBaseShow then
		self.reportBaseShow:dispose()
	    self.reportBaseShow = nil
	end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimize/reportOptimizeImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/reportOptimizeImage.pvr.ccz")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acAnniversary2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acAnniversary2.png")
end






