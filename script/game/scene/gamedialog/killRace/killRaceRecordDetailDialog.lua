-- 夺海奇兵 战报详情
killRaceRecordDetailDialog=commonDialog:new()  

function killRaceRecordDetailDialog:new(detailData,chatReport)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

	nc.detailData=detailData -- 详情数据
	nc.chatReport=chatReport -- 是否为别人分享的战报
    nc.cellHeightTb={}
    nc.isShowGradeChange = false -- 是否显示段位变化
    return nc
end

--设置对话框里的tableView
function killRaceRecordDetailDialog:initTableView()

	if self.detailData==nil or SizeOfTable(self.detailData)==0 then
		do return end
	end
	
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-85-100))
	self.panelLineBg:setAnchorPoint(ccp(0.5,1))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85))

	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	self:computeCellhight()

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-10,G_VisibleSizeHeight-88-103),nil)
    self.tv:setPosition(ccp(5,103))
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,1)

    local report=self.detailData
	local function operateHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        -- 播放战斗
		if tag==11 then
			--如果没有战斗
			if self.detailData.report==nil or SizeOfTable(self.detailData.report)==0 then
				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
			else
				-- 正在战斗
				if battleScene.isBattleing==true then
					do return end
				end
				local dateTb={}
	            dateTb.data={}
	            dateTb.data.report=self.detailData.report
	            dateTb.isReport=true
	            dateTb.battleType = G_killRace_battleType
	            battleScene:initData(dateTb)
			end	
		-- 分享战报	  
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
			local canSend = false
			if diffTime>=timeInterval then
				canSend=true
			end
			if canSend==false then
				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,self.layerNum+1)
				do return end
			end
			
			local sender=playerVoApi:getUid()
			local resultStr = getlocal("fight_content_result_defeat")
			if self.detailData.killRace[6]>0 then
				resultStr = getlocal("fight_content_result_win")
			end
			local chatContent=getlocal("killRace_record_title",{killRaceVoApi:getRobotNameStr(self.detailData.killRace[2]),resultStr})
			--如果有联盟，选择联盟还是世界；没有则世界发送到世界 1为世界
			if self.detailData.report~=nil and SizeOfTable(self.detailData.report)>0 then
				local hasAlliance=allianceVoApi:isHasAlliance()
				local reportData=self.detailData.report or {}
				local isAttacker=true
				if hasAlliance==false then
					base.lastSendTime=base.serverTime
					local senderName=playerVoApi:getPlayerName()
					local level=playerVoApi:getPlayerLevel()
					local rank=playerVoApi:getRank()
					local language=G_getCurChoseLanguage()
                    local params={subType=1,contentType=2,message=chatContent,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),report=reportData,ts=base.serverTime,vip=playerVoApi:getVipLevel(),language=language,isAttacker=isAttacker,wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime()}
                    params.battleType = G_killRace_battleType
                    params.brType=12
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
				else
                    local function sendReportHandle(tag,object)
                        base.lastSendTime=base.serverTime
                        local channelType=tag or 1
                        
                        local senderName=playerVoApi:getPlayerName()
                        local level=playerVoApi:getPlayerLevel()
                        local rank=playerVoApi:getRank()
                        local allianceName
				        local allianceRole
				        if allianceVoApi:isHasAlliance() then
				            local allianceVo=allianceVoApi:getSelfAlliance()
				            allianceName=allianceVo.name
				            allianceRole=allianceVo.role
				        end
				        local language=G_getCurChoseLanguage()
                        local params={subType=channelType,contentType=2,message=chatContent,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),report=reportData,ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),language=language,isAttacker=isAttacker,wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime()}
                        params.battleType = G_killRace_battleType
                        params.brType=12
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
	local replayItem=GetButtonItem("letterBtnPlay.png","letterBtnPlay_Down.png","letterBtnPlay_Down.png",operateHandler,11,nil,nil)
	replayItem:setScaleX(scale)
	replayItem:setScaleY(scale)
	local replaySpriteMenu=CCMenu:createWithItem(replayItem)
	replaySpriteMenu:setAnchorPoint(ccp(0.5,0))
	replaySpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	
	local sendItem=GetButtonItem("letterBtnSend.png","letterBtnSend_Down.png","letterBtnSend_Down.png",operateHandler,16,nil,nil)
	sendItem:setScaleX(scale)
	sendItem:setScaleY(scale)
	local sendSpriteMenu=CCMenu:createWithItem(sendItem)
	sendSpriteMenu:setAnchorPoint(ccp(0.5,0))
	sendSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)

	local height=50
	local posXScale=self.bgLayer:getContentSize().width

	self.bgLayer:addChild(replaySpriteMenu,2)
	self.bgLayer:addChild(sendSpriteMenu,2)
	replaySpriteMenu:setPosition(ccp(posXScale/4*1,height))
	sendSpriteMenu:setPosition(ccp(posXScale/4*3,height))

	if report and report.report==nil or SizeOfTable(report.report)==0 then
		replayItem:setEnabled(false)
		sendItem:setEnabled(false)
	end
	if self.chatReport==true then
		sendItem:setEnabled(false)
	end
end

-- 获取idx行的高度
function killRaceRecordDetailDialog:computeCellhight()
	
	-- 信息数据
	local infoData = self.detailData.killRace
	local cellWidth = G_VisibleSizeWidth-10

	local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end
    local fontWidth = cellWidth-100
	-- 战斗信息高度
	local infoHeight = 50+15+15 -- 50=标题  15=间隔
	-- 敌人昵称
	local enemyName=killRaceVoApi:getRobotNameStr(infoData[2])
	-- 获得积分
	local getPoint=infoData[3]
	-- 是否胜利
	local isVictory=infoData[6]
	-- 战斗时间
	local timeStr=G_getDateStr(infoData[7],true)
	-- 挑战谁
	local fontLb1 = GetTTFLabelWrap(getlocal("killRace_battle_record_desc",{enemyName}),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	-- 添加每一个label的高度
	infoHeight = infoHeight + fontLb1:getContentSize().height + 5
	-- 战斗结果
	local resultStr = getlocal("fight_content_result_defeat")
	if isVictory>0 then
		resultStr = getlocal("fight_content_result_win")
	end
	local fontLb2 = GetTTFLabelWrap(getlocal("expeditionReportResult",{resultStr}),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	infoHeight = infoHeight + fontLb2:getContentSize().height + 5
	-- 战斗时间
	local fontLb3 = GetTTFLabelWrap(getlocal("fight_content_time",{timeStr}),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	infoHeight = infoHeight + fontLb3:getContentSize().height + 5
	-- 获得积分
	local fontLb4 = GetTTFLabelWrap(getlocal("serverwar_point")..":+"..getPoint,fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	infoHeight = infoHeight + fontLb4:getContentSize().height + 5

	local fontLb5,fontLbHei5 = G_getRichTextLabel(killRaceVoApi:getWeatherStr(self.detailData.weather),nil,fontSize,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
	infoHeight = infoHeight + fontLbHei5 + 5

	local fontLb6,fontLbHei6 = G_getRichTextLabel(getlocal("killRace_marrr_ocean_effect_"..(self.detailData.ocean or 1)),nil,fontSize,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
	infoHeight = infoHeight + fontLbHei6 + 5

	-- 战斗信息 必有
	table.insert(self.cellHeightTb,infoHeight)

	-- 段位变化，不一定
	local grade = infoData[4]
	local queue = infoData[5]
	if grade>0 and queue>0 then
		local gradeHeight = 50+15+190+15 -- 段位变化高度
		table.insert(self.cellHeightTb,gradeHeight)
		self.isShowGradeChange = true
	end

	-- 奖励高度
	local rewardHeight = 50
	if self.detailData.kcoin and self.detailData.kcoin>0 then
		rewardHeight = rewardHeight+15+100+15
	end
	-- 奖励信息 必有
	table.insert(self.cellHeightTb,rewardHeight)

	-- 舰队信息高度
	local fleetHeight = 50+15+15+200
	-- 舰队数据
	local fleetInfo = self.detailData.tank
	for k,v in pairs(fleetInfo.a) do
		fleetHeight = fleetHeight + 60
	end
	for k,v in pairs(fleetInfo.d) do
		fleetHeight = fleetHeight + 60
	end
	-- 舰队信息 必有
	table.insert(self.cellHeightTb,fleetHeight)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function killRaceRecordDetailDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=3
		if self.isShowGradeChange==true then
			num = num + 1
		end
		return num
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(G_VisibleSizeWidth-10,self.cellHeightTb[idx+1])
	elseif fn=="tableCellAtIndex" then

		local cell=CCTableViewCell:new()
		cell:autorelease()

		local fontSize = 25
	    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
	        fontSize = 22
	    end

		local cellWidth = G_VisibleSizeWidth-10
		local cellHeight = self.cellHeightTb[idx+1]
			
		local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),function()end)
	    titleBg:setContentSize(CCSizeMake(cellWidth-20,50))
	    titleBg:setAnchorPoint(ccp(0.5,1))
	    titleBg:setPosition(ccp(cellWidth/2,cellHeight))
	    cell:addChild(titleBg)

	    local posX = 50
	    local posY = cellHeight - titleBg:getContentSize().height - 15

		if idx==0 then -- 战斗信息
			local fontWidth = cellWidth-100
			-- 信息数据
			local infoData = self.detailData.killRace
			-- 敌人昵称
			local enemyName=killRaceVoApi:getRobotNameStr(infoData[2])
			-- 获得积分
			local getPoint=infoData[3]
			-- 是否胜利
			local isVictory=infoData[6]
			-- 战斗时间
			local timeStr=G_getDateStr(infoData[7],true)

		    -- 标题
		    local titleLb = GetTTFLabelWrap(getlocal("fight_content_fight_info"),fontSize,CCSizeMake(titleBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			titleLb:setAnchorPoint(ccp(0.5,0.5))
			titleLb:setPosition(getCenterPoint(titleBg))
			titleBg:addChild(titleLb)

		    -- 挑战谁
		    local fontLb1 = GetTTFLabelWrap(getlocal("killRace_battle_record_desc",{enemyName}),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			fontLb1:setAnchorPoint(ccp(0,1))
			fontLb1:setPosition(ccp(posX,posY))
			cell:addChild(fontLb1)

			posY = posY - fontLb1:getContentSize().height - 5

			local resultStr = getlocal("fight_content_result_defeat")
			if isVictory>0 then
				resultStr = getlocal("fight_content_result_win")
			end
			-- 战斗结果
			local fontLb2 = GetTTFLabelWrap(getlocal("expeditionReportResult",{resultStr}),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			fontLb2:setAnchorPoint(ccp(0,1))
			fontLb2:setPosition(ccp(posX,posY))
			cell:addChild(fontLb2)

			posY = posY - fontLb2:getContentSize().height - 5

			-- 战斗时间
			local fontLb3 = GetTTFLabelWrap(getlocal("fight_content_time",{timeStr}),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			fontLb3:setAnchorPoint(ccp(0,1))
			fontLb3:setPosition(ccp(posX,posY))
			cell:addChild(fontLb3)
	
			posY = posY - fontLb3:getContentSize().height - 5

			-- 获得积分
			local fontLb4 = GetTTFLabelWrap(getlocal("serverwar_point")..":+"..getPoint,fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			fontLb4:setAnchorPoint(ccp(0,1))
			fontLb4:setPosition(ccp(posX,posY))
			cell:addChild(fontLb4)

			posY = posY - fontLb4:getContentSize().height - 5

			-- 气候
			local fontLb5,fontHeight = G_getRichTextLabel(killRaceVoApi:getWeatherStr(self.detailData.weather),nil,fontSize,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
			fontLb5:setAnchorPoint(ccp(0,1))
			fontLb5:setPosition(ccp(posX,posY))
			cell:addChild(fontLb5)

			posY = posY - fontHeight - 5

			-- 士气
			local fontLb6 = G_getRichTextLabel(getlocal("killRace_marrr_ocean_effect_"..(self.detailData.ocean or 1)),nil,fontSize,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
			fontLb6:setAnchorPoint(ccp(0,1))
			fontLb6:setPosition(ccp(posX,posY))
			cell:addChild(fontLb6)
		else
			-- 获取显示类型
			local showType = self:getShowType(idx)
			if showType==1 then -- 段位变化

				-- 标题
			    local titleLb = GetTTFLabelWrap(getlocal("killRace_Grade_change_1"),fontSize,CCSizeMake(titleBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				titleLb:setAnchorPoint(ccp(0.5,0.5))
				titleLb:setPosition(getCenterPoint(titleBg))
				titleBg:addChild(titleLb)

				-- 信息数据
				local infoData = self.detailData.killRace
				-- 大段位上升
				local gradeUp=infoData[4]
				-- 小段位上升
				local queueUp=infoData[5]
				if gradeUp>0 and queueUp>0 then
					-- 新旧大小段位
					local oldGrade = gradeUp
					local oldQueue = queueUp
					local newGrade = gradeUp
					local newQueue = queueUp
					-- 如果新小段位为1，则说明大段位也晋级了
					if newQueue==1 then
						oldGrade = newGrade - 1
						-- 如果旧的大段位是青铜，则旧的小段位是1
						if oldGrade==1 then
							oldQueue = 1
						else
							-- 否则旧的小段位为4
							oldQueue = 4
						end
					else -- 否则大段位没变化
						oldQueue = newQueue - 1
					end

					local iconWidth = 130
					-- 旧段位
					local oldGradeSp = killRaceVoApi:getGradeIcon(oldGrade,oldQueue)
					oldGradeSp:setAnchorPoint(ccp(0.5,0.5))
					oldGradeSp:setPosition(ccp(posX+iconWidth/2,posY-iconWidth/2))
					oldGradeSp:setScale(iconWidth/oldGradeSp:getContentSize().width)
					cell:addChild(oldGradeSp)
					-- 旧名称
					local oldGradeLb = GetTTFLabelWrap(killRaceVoApi:getGradeName(oldGrade,oldQueue),fontSize,CCSizeMake(iconWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					oldGradeLb:setAnchorPoint(ccp(0.5,1))
					oldGradeLb:setPosition(ccp(oldGradeSp:getPositionX(),oldGradeSp:getPositionY()-iconWidth/2-5))
					cell:addChild(oldGradeLb)

					local directSp = CCSprite:createWithSpriteFrameName("killRace_grade_direct_1.png")
					directSp:setAnchorPoint(ccp(0.5,0.5))
					directSp:setPosition(ccp(cellWidth/2,cellHeight/2))
					directSp:setScale(0.85)
					cell:addChild(directSp)

					-- 新段位
					local newGradeSp = killRaceVoApi:getGradeIcon(newGrade,newQueue)
					newGradeSp:setAnchorPoint(ccp(0.5,0.5))
					newGradeSp:setPosition(ccp(cellWidth-posX-iconWidth/2,oldGradeSp:getPositionY()))
					newGradeSp:setScale(iconWidth/newGradeSp:getContentSize().width)
					cell:addChild(newGradeSp)
					-- 新名称
					local newGradeLb = GetTTFLabelWrap(killRaceVoApi:getGradeName(newGrade,newQueue),fontSize,CCSizeMake(iconWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					newGradeLb:setAnchorPoint(ccp(0.5,1))
					newGradeLb:setPosition(ccp(newGradeSp:getPositionX(),newGradeSp:getPositionY()-iconWidth/2-5))
					cell:addChild(newGradeLb)
				end
			elseif showType==2 then -- 奖励
				
				local titleStr = getlocal("fight_award")
				if self.detailData.kcoin==nil or self.detailData.kcoin==0 then
					titleStr = titleStr..getlocal("fight_content_null")
				end
				-- 标题
			    local titleLb = GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(titleBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				titleLb:setAnchorPoint(ccp(0.5,0.5))
				titleLb:setPosition(getCenterPoint(titleBg))
				titleBg:addChild(titleLb)

				if self.detailData.kcoin and self.detailData.kcoin>0 then

					local iconWidth = 80
					local kCoinSp = CCSprite:createWithSpriteFrameName("killRace_k_coin.png")
					kCoinSp:setAnchorPoint(ccp(0.5,0.5))
					kCoinSp:setPosition(ccp(posX+65,posY-iconWidth/2))
					kCoinSp:setScale(iconWidth/kCoinSp:getContentSize().width)
					cell:addChild(kCoinSp,2)

					local kCoinBg = CCSprite:createWithSpriteFrameName("blueBg.png")
					kCoinBg:setAnchorPoint(ccp(0.5,0.5))
					kCoinBg:setPosition(ccp(posX+65,posY-iconWidth/2))
					kCoinBg:setScale(iconWidth/kCoinBg:getContentSize().width)
					cell:addChild(kCoinBg,1)

					-- -- 名称
					-- local nameLb = GetTTFLabelWrap(getlocal("killRace_k_coin_name"),fontSize,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
					-- nameLb:setAnchorPoint(ccp(0,1))
					-- nameLb:setPosition(ccp(kCoinSp:getPositionX()+iconWidth/2+10,kCoinSp:getPositionY()+iconWidth/2))
					-- cell:addChild(nameLb)

					-- 名称
					local numLb = GetTTFLabelWrap("x"..self.detailData.kcoin,fontSize,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
					numLb:setAnchorPoint(ccp(0,0.5))
					numLb:setPosition(ccp(kCoinSp:getPositionX()+iconWidth/2+10,kCoinSp:getPositionY()))
					cell:addChild(numLb)
				end

			elseif showType==3 then -- 舰队消耗

				-- 标题
			    local titleLb = GetTTFLabelWrap(getlocal("fight_content_ship_lose"),fontSize,CCSizeMake(titleBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				titleLb:setAnchorPoint(ccp(0.5,0.5))
				titleLb:setPosition(getCenterPoint(titleBg))
				titleBg:addChild(titleLb)

				-- 损失的船
				local fleetInfo = self.detailData
				local attLost={}--当前坦克战斗完损失的数量
				local defLost={}
				local attTotal = {}--当前战斗坦克的总数
				local defTotal = {}
				
				--战斗损失
				local lostShip={
					attackerLost={},
					defenderLost={},
					attackerTotal={},
					defenderTotal={}
				}
				if fleetInfo.destroy then
					local attackerLost=fleetInfo.destroy.attacker
					local defenderLost=fleetInfo.destroy.defenser
					if attackerLost then
						lostShip.attackerLost=FormatItem({o=attackerLost},false)
					end
					if defenderLost then
						lostShip.defenderLost=FormatItem({o=defenderLost},false)
					end
				end
				if fleetInfo.tank then
			        local attackerTotal = fleetInfo.tank.a
			        local defenderTotal = fleetInfo.tank.d
			        if attackerTotal then
			        	lostShip.attackerTotal =FormatItem({o=attackerTotal},false)
			        end
			        if defenderTotal then
			        	lostShip.defenderTotal =FormatItem({o=defenderTotal},false)
			        end

			    end
			    if lostShip.attackerLost then
					if lostShip.attackerLost.o then
						attLost=FormatItem(lostShip.attackerLost,false)
					else
						attLost=lostShip.attackerLost
					end
				end
				if lostShip.defenderLost then
					if lostShip.defenderLost.o then
						defLost=FormatItem(lostShip.defenderLost,false)
					else
						defLost=lostShip.defenderLost
					end
				end
				if lostShip.attackerTotal then
					if lostShip.attackerTotal.o then
						attTotal=FormatItem(lostShip.attackerTotal,false)
					else
						attTotal=lostShip.attackerTotal
					end
				end
				if lostShip.defenderTotal then
					if lostShip.defenderTotal.o then
						defTotal=FormatItem(lostShip.defenderTotal,false)
					else
						defTotal=lostShip.defenderTotal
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
				local perSpace=fontSize+10

				local attackerLostNum=SizeOfTable(attLost)
				local defenderLostNum=SizeOfTable(defLost)
				local attackerTotalNum = SizeOfTable(attTotal)
				local defenderTotalNum = SizeOfTable(defTotal)
				if attackerTotalNum>0 or defenderTotalNum>0 then
					perSpace=fontSize+30
					--损失的船
					local armysContent = {getlocal("battleReport_armysName"),getlocal("battleReport_armysNums"),getlocal("battleReport_armysLosts"),getlocal("battleReport_armysleaves")}
					local showColor = {G_ColorWhite,G_ColorOrange2,G_ColorRed,G_ColorGreen}--所有需要显示的文字颜色
					local defHeight,attOrDefTotal,attOrDefLost
					for g=1,2 do 
						if g==2 then
							cellHeight = defHeight-20
						end
						if g==1 then
							personStr=getlocal("fight_content_attacker",{playerVoApi:getPlayerName()})
							attOrDefTotal =G_clone(attTotal)
							attOrDefLost =G_clone(attLost)
						elseif g==2 then
							attOrDefTotal =G_clone(defTotal)
							attOrDefLost =G_clone(defLost)
							local defendName = killRaceVoApi:getRobotNameStr(self.detailData.killRace[2]) 
							personStr=defenderStr..getlocal("fight_content_defender",{defendName})
						end
						local attContent=GetTTFLabel(personStr,fontSize)
						attContent:setAnchorPoint(ccp(0,0.5))
						attContent:setPosition(ccp(15,cellHeight-50-(15+fontSize/2)))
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
						local lablSize = fontSize - 9
						local lablSizeO	= fontSize - 8
						if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" then
							lablSize = fontSize
							lablSizeO = fontSize - 3
						end
						local lbPosWIdth = 6
						for k,v in pairs(armysContent) do
							local armyLb=GetTTFLabelWrap(v,lablSize,CCSizeMake(titleBg:getContentSize().width*0.1+70,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
							armyLb:setAnchorPoint(ccp(0.5,0.5))
							if k >1 then
								lbPosWIdth =7
							end
							armyLb:setPosition(ccp(cellWidth*k/lbPosWIdth-10+((k-1)*70),cellHeight-125))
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
										local armyStr =GetTTFLabelWrap(localStr,lablSizeO,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
										armyStr:setAnchorPoint(ccp(0.5,0.5))
										armyStr:setPosition(ccp(cellWidth*i/6-10+((i-1)*70),cellHeight-125-((pos-1)*k)))
									    cell:addChild(armyStr,2)
									    armyStr:setColor(showColor[i])
						    		end
						    		if k == SizeOfTable(attOrDefTotal) then
						    			defHeight =cellHeight-125-((pos-1)*k)
									end
								end
							end
							if i==2 then
								for k,v in pairs(attOrDefTotal) do
									table.insert(localLeaves,{num=v.num})
								end
								for k,v in pairs(attOrDefTotal) do
									if v and v.num then
										localStr=v.num
										local armyStr =GetTTFLabelWrap(localStr,fontSize,CCSizeMake(titleBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
										armyStr:setAnchorPoint(ccp(0.5,0.5))
										armyStr:setPosition(ccp(cellWidth*i/7-10+((i-1)*70),cellHeight-125-((pos-1)*k)))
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
									else
						    			localStr=0
						    		end
										local armyStr =GetTTFLabelWrap(localStr,fontSize,CCSizeMake(titleBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
										armyStr:setAnchorPoint(ccp(0.5,0.5))
										armyStr:setPosition(ccp(cellWidth*i/7-10+((i-1)*70),cellHeight-125-((pos-1)*k)))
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
										local armyStr =GetTTFLabelWrap(localStr,fontSize,CCSizeMake(titleBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
										armyStr:setAnchorPoint(ccp(0.5,0.5))
										armyStr:setPosition(ccp(cellWidth*i/7-10+((i-1)*70),cellHeight-125-((pos-1)*k)))
									    cell:addChild(armyStr,2)
									    armyStr:setColor(showColor[i])
						    		end 								
								end
								localLeaves =nil
							end						
						end						
					end
				end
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
	
function killRaceRecordDetailDialog:getShowType(idx)
	if self.isShowGradeChange==true then
		return idx
	else
		return idx+1
	end
end

function killRaceRecordDetailDialog:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.detailData=nil
	self.chatReport=nil
    self.cellHeightTb=nil
    self.isShowGradeChange=nil
end






