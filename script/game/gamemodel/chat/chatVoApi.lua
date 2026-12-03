chatVoApi={
	allChatVo={},-- 3个table数据：1为世界，世界里又分为各个语言，有几种语言就有几类 2为私聊，3为联盟 
	hasNewData={},
    hasNewMsg={0,0,0}, --记录未读聊天信息数量
    hasNewT0Data = nil,-- 是否有新的聊天消息（用来显示在mainUI的新消息提示框中）
	maxMore={},
	indexTab={},
	isReload=false,
	selectedLanguage="all",
	isNewPrivateMsg=1,		--是否有私聊信息，有点开面板闪光,-1有，1没有
	chatLimitEndTime=0,		--被其他玩家屏蔽多了限制发言结束的时间戳
	lastTabIndex=0,			--上次关闭面板在哪个页签,0 世界，1 私聊，2 军团
	slVoTb={}, --所有的私聊数据
	newTab2Info={needUpdate=false, voTb={}}, --新的私聊消息
	lastMessage={}, --最后3次发送的聊天内容，目前只存3条
	translateData={switchtime=0,type=1},	--翻译方式, type1是google翻译, 当google翻译被屏蔽之后启用type2百度翻译, switchtime记录切换时间, 切换百度翻译10分钟之后再切回来

	serverNewsTb={}, -- 服务器新闻
	showServerNewsFlag = false, -- 是否正在显示新闻
	publicStr="",
	DELAY_TIME_1 = 1,--1
	DELAY_TIME_2 = 10,--3
}

-- 后端没办法加开关，新旧版同时会生效
function chatVoApi:getMaxShowNum()
	return base.chatNewUI2==0 and 50 or 50
end

function chatVoApi:getFromShowNum(cType,language)
	local curNum=self:getChatNum(cType,language)+1
	curNum=math.min(self:getMaxShowNum(), curNum)
	return curNum
end

function chatVoApi:clear()
    if self.allChatVo~=nil then
        for k,v in pairs(self.allChatVo) do
            self.allChatVo[k]=nil
        end
        self.allChatVo=nil
    end
    self.allChatVo={}
    self.hasNewData={}
    self.hasNewMsg={0,0,0}
    self.hasNewT0Data = nil
	self.maxMore={}
	self.indexTab={}
	self.isReload=false
	self.selectedLanguage="all"
	self.isNewPrivateMsg=1
	self.chatLimitEndTime=0
	self.lastTabIndex=0
	self.slVoTb={}
	self.lastMessage={}
	self.newTab2Info={needUpdate=false, voTb={}}

	self.serverNewsTb={} -- 服务器新闻
	self.showServerNewsFlag = false -- 是否正在显示新闻
	self.publicStr=""
end
function chatVoApi:clearByType(type)
    if self.allChatVo~=nil then
		if self.allChatVo[type]~=nil then
	        for k,v in pairs(self.allChatVo[type]) do
	            self.allChatVo[type][k]=nil
	        end
			self.allChatVo[type]=nil
		end
    end
    self.hasNewData["t0"]=true
    self.hasNewData["t10"]=true
    self.hasNewData["t11"]=true
    self.hasNewData["t14"]=true
    self.hasNewData["t16"]=true
    self.hasNewData["t17"]=true
    self.hasNewData["t10000"]=true
	self.hasNewMsg={0,0,0}
    self.hasNewT0Data = true

	self.indexTab[1]=0
	self.indexTab[10000]=0
	self.isReload=true
end
function chatVoApi:getNewMsgNum(tabIdx)
	if tabIdx==3 then
		return chatVoApi:getIsNewPrivateMsg()==-1 and 1 or 0
	else
		return self.hasNewMsg[tabIdx]
	end
end
function chatVoApi:cleanNewMsgNum(tabIdx)
	self.hasNewMsg[tabIdx]=0
end
function chatVoApi:getLastTabIndex()
	return self.lastTabIndex
end
function chatVoApi:setLastTabIndex(lastTabIndex)
	self.lastTabIndex=lastTabIndex
end

function chatVoApi:getIsReload()
	return self.isReload
end
function chatVoApi:setIsReload(flag)
	self.isReload=flag
end

function chatVoApi:getChatLimitEndTime()
	return self.chatLimitEndTime
end
function chatVoApi:setChatLimitEndTime(data)
    if data then
        if data.nst then
            self.chatLimitEndTime=data.nst or 0
        else
            self.chatLimitEndTime=0
        end
    end
end

function chatVoApi:getIsNewPrivateMsg()
	return self.isNewPrivateMsg
end
function chatVoApi:setIsNewPrivateMsg(isNewPrivateMsg)
	self.isNewPrivateMsg=isNewPrivateMsg
end


function chatVoApi:getSelectedLanguage()
	return self.selectedLanguage
end
function chatVoApi:setSelectedLanguage(language)
	self.selectedLanguage=language
end

function chatVoApi:isMultiLanguage(cType)
	if platCfg.platCfgChatMultiLan[G_curPlatName()] then
		local platLanCfg=platCfg.platCfgLanType[G_curPlatName()]
		if SizeOfTable(platLanCfg)>1 and (cType==1 or cType==0 or cType==10000) then
			return true
		end
	end
	return false
end

function chatVoApi:addOneChat(cType,sender,senderName,reciver,reciverName,params,ts,waitFlag)
	if cType>3 and cType<10000 then
		do return end
	end

	-- local num=self:getChatNum(cType)
	-- if num>=self:getShowNum() then
	-- 	table.remove(self.allChatVo[cType],1)
	-- 	self:setMaxMore(cType,true)
	-- end

	local subType=params.subType or 1
	local contentType=params.contentType or 1
	local content=""
	if subType==4 and contentType==3 then
		local msgData=params.message
		local isSystem=params.isSystem
		-- print("isSystem",isSystem)
		if isSystem and tostring(isSystem)=="1" then
			if type(msgData)=="table" then
				local key=msgData.key or ""
				local param=msgData.param or {}
				local systemType=tonumber(string.sub(key,-2,-1)) or tonumber(string.sub(key,-1,-1))
				-- print("key",key)
				-- print("systemType",systemType)
				-- print("param[3]",param[3])
				if systemType then
					-- chatSystemMessage8="【红方军团名】与【蓝方军团名】即将在【战场名】开始对战。",
					-- chatSystemMessage9="【红方军团名】与【蓝方军团名】在【战场名】的战斗结束，【获胜方军团名】取得了胜利，开始享受为期24小时的资源增产Buff。",
					-- chatSystemMessage10="今晚【战场开战时间】，【红方军团名】与【蓝方军团名】将在【战场名】展开残酷的对决。",
					if systemType==8 then
						local redName=param[1] or ""
						local blueName=param[2] or ""
						local warIndex=param[3] or 1
						local placeStr=""
						if base.allianceWar2Switch>0 and allianceWar2Cfg and allianceWar2Cfg.city and allianceWar2Cfg.city[warIndex] and allianceWar2Cfg.city[warIndex].name then
							placeStr=getlocal(allianceWar2Cfg.city[warIndex].name)
						else
							placeStr=getlocal("allianceWar_cityName_"..warIndex)
						end
						param={redName,blueName,placeStr}
					elseif systemType==9 then
						local redName=param[1] or ""
						local blueName=param[2] or ""
						local warIndex=param[3] or 1
						local placeStr=""
						if base.allianceWar2Switch>0 and allianceWar2Cfg and allianceWar2Cfg.city and allianceWar2Cfg.city[warIndex] and allianceWar2Cfg.city[warIndex].name then
							placeStr=getlocal(allianceWar2Cfg.city[warIndex].name)
						else
							placeStr=getlocal("allianceWar_cityName_"..warIndex)
						end
						local victoryName=param[4] or ""
						local lastTime=param[5] or 0
						local hourStr=math.floor(lastTime/(3600))
						param={redName,blueName,placeStr,victoryName,hourStr}
					elseif systemType==10 then
						local warTime=param[1] or 0
						local timeStr=G_getTimeStr(warTime-G_getWeeTs(warTime))
						local redName=param[2] or ""
						local blueName=param[3] or ""
						local warIndex=param[4] or 1
						local placeStr=""
						if base.allianceWar2Switch>0 and allianceWar2Cfg and allianceWar2Cfg.city and allianceWar2Cfg.city[warIndex] and allianceWar2Cfg.city[warIndex].name then
							placeStr=getlocal(allianceWar2Cfg.city[warIndex].name)
						else
							placeStr=getlocal("allianceWar_cityName_"..warIndex)
						end
						param={timeStr,redName,blueName,placeStr}
					elseif systemType==14 or systemType==15 or systemType==16 or systemType==19 or systemType==20 or systemType==21 or systemType==22 or systemType==23 or systemType==24 then
						local name=param[1] or ""
						local serverName=param[2] or ""
						param={serverName,name}
						-- 如果收到个人跨服战冠军提示
						if systemType==14 then
							local showMsg = getlocal("server_war_personal_winner_news",param)
							if self.serverNewsTb and type(self.serverNewsTb)=="table" then
								table.insert(self.serverNewsTb,showMsg)
								-- 显示新闻
								self:showServerNews()
							end
						elseif systemType==19 then -- 军团跨服战
							local showMsg = getlocal("serverwarteam_winner_news",param)
							if self.serverNewsTb and type(self.serverNewsTb)=="table" then
								table.insert(self.serverNewsTb,showMsg)
								-- 显示新闻
								self:showServerNews()
							end
						elseif systemType==22 then
							local showMsg = getlocal("world_war_winner_news",param)
							if self.serverNewsTb and type(self.serverNewsTb)=="table" then
								table.insert(self.serverNewsTb,showMsg)
								-- 显示新闻
								self:showServerNews()
							end
						end
					elseif systemType==25 then
                   		local aName=param[1] or ""
						local leaderName=param[2] or ""
						param={aName,leaderName}
					elseif systemType==26 then
						local warIndex=param[1] or 1
						local warTime=param[2] or 0
						local timeStr=G_getTimeStr(warTime-G_getWeeTs(warTime))
						local placeStr=""
						if allianceWar2Cfg and allianceWar2Cfg.city and allianceWar2Cfg.city[warIndex] and allianceWar2Cfg.city[warIndex].name then
							placeStr=getlocal(allianceWar2Cfg.city[warIndex].name)
						end
						param={placeStr,timeStr}
					elseif systemType==27 then
						local warIndex=param[1] or 1
						local placeStr=""
						if allianceWar2Cfg and allianceWar2Cfg.city and allianceWar2Cfg.city[warIndex] and allianceWar2Cfg.city[warIndex].name then
							placeStr=getlocal(allianceWar2Cfg.city[warIndex].name)
						end
						local victoryName=param[2] or ""
						local lastTime=param[3] or 0
						local hourStr=math.floor(lastTime/(3600))
						param={placeStr,victoryName,hourStr}
                    elseif systemType==101 then
                        local point=param[data]
                        param={point}
					end
				end
				content=getlocal(key,param)
			else
				content=msgData
			end
		elseif type(msgData)=="table" then
			local key=msgData.key or ""
			local param=msgData.param or {}
			if type(param)=="table" then
				if param.key and param.param then
					if param.key=="rankName" then
						param=playerVoApi:getRankName(param.param[1])
					else
						param=getlocal(param.key,param.param)
					end
				else
					for k,v in pairs(param) do
						if type(v)=="table" then
							if v.key and v.param then
								if v.key=="rankName" then
									param[k]=playerVoApi:getRankName(v.param[1])
								else
									if type(v.param)=="table" then
										if v.param.key and v.param.param then
											if v.param.param and type(v.param.param)=="table" and v.param.param.key and v.param.param.param then
												for i,j in pairs(v.param.param) do
													v.param.param[i]=getlocal(v.param.param.key,v.param.param.param)
												end
											elseif v.param.param and type(v.param.param)=="table" then
												for m,n in pairs(v.param.param) do
													if type(n)=="table" and n.key and n.param then
														v.param.param[m]=getlocal(n.key,n.param)
													end
												end
											end
											v.param[k]=getlocal(v.param.key,v.param.param)
										else
											for m,n in pairs(v.param) do
												if type(n)=="table" and n.key and n.param then
													if type(n.param)=="table" then
														for i,j in pairs(n.param) do
															if type(j)=="table" and j.key and j.param then
																v.param[m][i]=getlocal(j.key,j.param)
															end
														end
													end
													v.param[m]=getlocal(n.key,n.param)
												end
											end
										end
									end
									param[k]=getlocal(v.key,v.param)
								end
							end
						end
					end
				end
			end
			if msgData and msgData.isDouble11==true then
				local ptb={}
				ptb[1]=param[1]
				ptb[2]=getlocal(param[2])
				local rd=FormatItem(param[3])[1]
				ptb[3]=rd and rd.name or ""
				content=getlocal(key,ptb)
			else
				content=getlocal(key,param)
			end
		else
			content=msgData
		end
	else
		if params.unionDrillRoomId and params.unionDrillDiff then
			content = getlocal("unionDrill_inviteWords",{getlocal("unionDrill_diff"..params.unionDrillDiff)})
		else
			content=params.message
		end
	end
	if content==nil then
		content=""
	end
	local from=senderName
	local to=reciverName
	local color=G_ColorWhite
	
	if contentType then
		if contentType==2 then
			color=G_ColorYellow
		end
		if contentType==3 then
			from=""
		end
	end
	--local msgData={isFormat=false}
	local width,height,noTrans,newMsgPosX,newMsgPosY
	if params.redBag then
		width,height = 250,80
	elseif params.fudai then
		width, height = 270,110
	else
		width,height,noTrans,newMsgPosX,newMsgPosY=self:getMessage(cType,subType,from,to,content,sender,contentType,params)
	end
	local msgData={width=width,height=height,color=color}
	
	local param={}
	if params~=nil then
		param=params
		param.level=params.level or 1
		param.rank=params.rank or 1
		param.power=params.power or 0
	end
	local time=0
	if param.ts then
		time=param.ts
	else
		time=base.serverTime
		--time=os.time()
	end
	param.noTrans=noTrans
	param.newMsgPosX=newMsgPosX
	param.newMsgPosY=newMsgPosY


	if self:isExist(cType,sender,content,contentType,param.report,time) then
		do return false end
	end

	local stype=subType
	if subType==2 then
		stype=3
	elseif subType==3 then
		stype=2
	end
	if sender~=playerVoApi:getUid() then
		self.hasNewMsg[stype]=(self.hasNewMsg[stype] or 0)+1
	end

	local isMulti=self:isMultiLanguage(cType)
	if isMulti==true then
		local language="all"
		local num=self:getChatNum(cType,language)
		if num>=self:getShowNum() then
			table.remove(self.allChatVo[cType][language],1)
			self:setMaxMore(cType,true,language)
		end
		if self.indexTab[cType]==nil then
			self.indexTab[cType]={}
		end
		if self.indexTab[cType][language]==nil then
			self.indexTab[cType][language]=0
		end
		self.indexTab[cType][language]=self.indexTab[cType][language]+1
		local showTab=cType
		if cType==10000 then
			showTab=1
		end
		require "luascript/script/game/gamemodel/chat/chatVo"
        local vo = chatVo:new()
		vo:initWithData(self.indexTab[cType][language],showTab,subType,contentType,content,sender,tostring(from),reciver,tostring(to),param,msgData,time,waitFlag)
		table.insert(self.allChatVo[cType][language],vo)

		if self.hasNewData==nil then
			self.hasNewData={}
		end
		if self.hasNewData["t0"]==nil or type(self.hasNewData["t0"])~="table" then
			self.hasNewData["t0"]={}
		end
		if self.hasNewData["t1"]==nil or type(self.hasNewData["t1"])~="table" then
			self.hasNewData["t1"]={}
		end
		self.hasNewData["t0"]["all"]=true
		self.hasNewData["t1"]["all"]=true

		if cType==10000 then
			if self.hasNewData["t10000"]==nil or type(self.hasNewData["t10000"])~="table" then
				self.hasNewData["t10000"]={}
			end
			self.hasNewData["t10000"]["all"]=true
		end

		if (subType==4 and contentType==3) or ((contentType==1 or contentType==2) and sender==playerVoApi:getUid()) then
			local platLanCfg=platCfg.platCfgLanType[G_curPlatName()]
			for k,v in pairs(platLanCfg) do
				local language2=k
				local num=self:getChatNum(cType,language2)
				if num>=self:getShowNum() then
					table.remove(self.allChatVo[cType][language2],1)
					self:setMaxMore(cType,true,language2)
				end
				if self.indexTab[cType]==nil then
					self.indexTab[cType]={}
				end
				if self.indexTab[cType][language2]==nil then
					self.indexTab[cType][language2]=0
				end
				self.indexTab[cType][language2]=self.indexTab[cType][language2]+1
				require "luascript/script/game/gamemodel/chat/chatVo"
                local vo = chatVo:new()
				vo:initWithData(self.indexTab[cType][language2],showTab,subType,contentType,content,sender,tostring(from),reciver,tostring(to),param,msgData,time,waitFlag)
				table.insert(self.allChatVo[cType][language2],vo)

				self.hasNewData["t0"][language2]=true
				self.hasNewData["t1"][language2]=true
				if cType==10000 then
					self.hasNewData["t10000"][language2]=true
				end
			end
		else			
			local language1=params.language
			if language1~=nil and language1~="" then
				local num=self:getChatNum(cType,language1)
				if num>=self:getShowNum() then
					table.remove(self.allChatVo[cType][language1],1)
					self:setMaxMore(cType,true,language1)
				end
				if self.indexTab[cType]==nil then
					self.indexTab[cType]={}
				end
				if self.indexTab[cType][language1]==nil then
					self.indexTab[cType][language1]=0
				end
				self.indexTab[cType][language1]=self.indexTab[cType][language1]+1
				require "luascript/script/game/gamemodel/chat/chatVo"
                local vo = chatVo:new()
				vo:initWithData(self.indexTab[cType][language1],showTab,subType,contentType,content,sender,tostring(from),reciver,tostring(to),param,msgData,time,waitFlag)
				table.insert(self.allChatVo[cType][language1],vo)

				self.hasNewData["t0"][language1]=true
				self.hasNewData["t1"][language1]=true
				if cType==10000 then
					self.hasNewData["t10000"][language1]=true
				end
			end		
		end

		local function sortfunction(a,b)
			return a.time<b.time
		end
		table.sort(self.allChatVo[cType], sortfunction )
		return true
	else
		local num=self:getChatNum(cType)
		if num>=self:getShowNum() then
			table.remove(self.allChatVo[cType],1)
			self:setMaxMore(cType,true)
		end
		
		if self.indexTab[cType]==nil then
			self.indexTab[cType]=0
		end
		self.indexTab[cType]=self.indexTab[cType]+1
		local showTab=cType
		if cType==10000 then
			showTab=1
		end
        require "luascript/script/game/gamemodel/chat/chatVo"
		local vo = chatVo:new()
		vo:initWithData(self.indexTab[cType],showTab,subType,contentType,content,sender,tostring(from),reciver,tostring(to),param,msgData,time,waitFlag)
		table.insert(self.allChatVo[cType],vo)

		if cType==2 then
			self:addChatTab2(vo)
			self.newTab2Info.needUpdate=true

			local senderId=vo.sender
			if vo.sender==playerVoApi:getUid() then
				senderId=vo.reciver
			end
			local keyStr='u'..senderId
			if self.newTab2Info.voTb[keyStr]==nil then
				self.newTab2Info.voTb[keyStr]={}
			end
			self.newTab2Info.voTb[keyStr].vo=vo
			if self.newTab2Info.voTb[keyStr].num then
				self.newTab2Info.voTb[keyStr].num=self.newTab2Info.voTb[keyStr].num+1
			else
				self.newTab2Info.voTb[keyStr].num=1
			end
		end

		local function sortfunction(a,b)
			return a.time<b.time
		end
		table.sort(self.allChatVo[cType], sortfunction )
		return true
	end
end

--waitFlag 是否需要等待服务器确认发出（0 不需要  1 需要）
function chatVoApi:addChat(cType,sender,senderName,reciver,reciverName,content,ts,waitFlag)
	local blackList=G_getBlackList()
	if blackList and SizeOfTable(blackList)>0 then
		for k,v in pairs(blackList) do
			if tonumber(sender)==tonumber(v.uid) and tostring(senderName)==tostring(v.name) then
				do return false end
			end
		end
	end

	if cType==0 then
		cType=2
	elseif cType==1 or cType==10000 then
	else
		local aid=tonumber(playerVoApi:getPlayerAid())
        if aid and cType and tostring(cType)==tostring(aid+1) then
        	cType=3
        else
        	do return false end
        end
	end

	if waitFlag == nil then
		waitFlag = 0
	end

	local contentType=content.contentType
	local language=content.language
	if (cType<=3 or cType>=10000) and contentType and contentType<=3 then
		--local idx=1
		if cType <= 3 then
			local isAdd=false
			if base.chatNewUI2==0 then
				isAdd=self:addOneChat(1,sender,senderName,reciver,reciverName,content,ts,waitFlag)
			else
				isAdd=self:addOneChat(cType,sender,senderName,reciver,reciverName,content,ts,0)
			end
			if isAdd then
				if self.hasNewData==nil then
				    self.hasNewData={}
				end
				-- self.hasNewData["t0"]=true	--mainUI标记
				-- self.hasNewData["t1"]=true
				if self:isMultiLanguage(1)==true then
					if self.hasNewData["t0"]==nil or (self.hasNewData["t0"] and type(
						self.hasNewData["t0"])~="table") then
						self.hasNewData["t0"]={}
					end
					if self.hasNewData["t1"]==nil or (self.hasNewData["t1"] and type(
						self.hasNewData["t1"])~="table") then
						self.hasNewData["t1"]={}
					end
					self.hasNewData["t0"]["all"]=true
					self.hasNewData["t1"]["all"]=true
					-- print('self.hasNewData["t1"]["all"]',self.hasNewData["t1"]["all"])
					if language~=nil and language~="" then
	                    self.hasNewData["t0"][language]=true
						self.hasNewData["t1"][language]=true
	                end
				else
					self.hasNewData["t0"]=true	--mainUI标记
					self.hasNewData["t1"]=true
					self.hasNewData["t"..cType]=true
					self.hasNewT0Data = true
				end

				local isAdd2=true
				if base.chatNewUI2==0 then
					isAdd2=self:addOneChat(cType,sender,senderName,reciver,reciverName,content,ts,0)
				end
				if (cType==2 or cType==3) and isAdd2 then
					self.hasNewData["t"..cType]=true
					if cType==3 then
						self.hasNewData["t10"]=true	--军团战与新军团战聊天标示
						self.hasNewData["t11"]=true	--跨服军团战聊天标示
	                    self.hasNewData["t14"]=true	--区域战聊天标示
	                    self.hasNewData["t16"]=true	--群雄争霸聊天标示
	                    self.hasNewData["t17"]=true	--联合军演聊天标示
					elseif cType==2 then
	                    local zoneId=tostring(base.curZoneID)
	                    local gameUid=tostring(playerVoApi:getUid())
	                    local key = G_local_privateChat..zoneId..gameUid
	                    local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(key)
	                    if ts~=nil and settingsValue and settingsValue~="" then
	                        if tonumber(settingsValue)< tonumber(ts) then
	                            self:setIsNewPrivateMsg(-1)
	                        end
	                    else
	                        self:setIsNewPrivateMsg(-1)
	                    end
					end
				end
			end
		elseif cType==10000 then
			local addSuccess=self:addOneChat(cType,sender,senderName,reciver,reciverName,content,ts,waitFlag)
			if addSuccess==true then
				if self.hasNewData==nil then
				    self.hasNewData={}
				end
				if self:isMultiLanguage(cType)==true then
					if self.hasNewData["t10000"]==nil or (self.hasNewData["t10000"] and type(
						self.hasNewData["t10000"])~="table") then
						self.hasNewData["t10000"]={}
					end
					self.hasNewData["t10000"]["all"]=true
					if language~=nil and language~="" then
	                    self.hasNewData["t10000"][language]=true
					end
				else
					self.hasNewData["t10000"]=true
				end
				-- print('self.hasNewData["t10000"]',self.hasNewData["t10000"])
			end
		end
	elseif contentType and contentType>3 then
		--世界地图更新
		print("call world change")
	end
	do return true end
end

function chatVoApi:getMaxMore(idx,language)
	-- return self.maxMore[idx]
	if self:isMultiLanguage(idx)==true then
		if self.maxMore[idx]==nil or type(self.maxMore[idx])~="table" then
			self.maxMore[idx]={}
		end
		if language==nil or language=="" then
			language=self.selectedLanguage
		end
		return self.maxMore[idx][language]
	else
		return self.maxMore[idx]
	end
end
function chatVoApi:setMaxMore(idx,isMaxMore,language)
	-- self.maxMore[idx]=isMaxMore
	if self:isMultiLanguage(idx)==true then
		if self.maxMore[idx]==nil or type(self.maxMore[idx])~="table" then
			self.maxMore[idx]={}
		end
		if language==nil or language=="" then
			language=self.selectedLanguage
		end
		self.maxMore[idx][language]=isMaxMore
	else
		self.maxMore[idx]=isMaxMore
	end
end
function chatVoApi:isExist(type,sender,content,contentType,report,time)
	local chatType=self:getChatFromAll(type)
	if chatType and SizeOfTable(chatType)>0 then
		for k,v in pairs(chatType) do
			-- if sender and v.sender and tostring(sender)==tostring(v.sender) and tostring(content)==tostring(v.content) and tostring(time)==tostring(v.time) then
			if sender and v.sender and tonumber(sender)==tonumber(v.sender) and tostring(content)==tostring(v.originalContent) and math.abs(tonumber(time)-tonumber(v.time)) < 5 then
				print("检索2")
				v.waitFlag = 0
				do return true end
			end
		end
	end
	return false
end

function chatVoApi:getNameStr(type,subType,from,to,sender,reciver)
	local nameStr=""
	if sender~=nil and sender~=0 and sender~="" and from~=nil and from~="" then
		if subType and subType~=4 then
			--if ((type==1 and subType==2) or type==2) and to~=nil and to~="" then
			if (subType==2 or subType==5) and to~=nil and to~="" then
				if  playerVoApi:getUid()==sender then
					nameStr=getlocal("chat_whisper_to",{G_getShowNameForGm(reciver,to)})--..":"
				else
					if base.chatNewUI == 1 then
						nameStr=G_getShowNameForGm(sender,from)
					else
						nameStr=getlocal("chat_whisper_from",{G_getShowNameForGm(sender,from)})--..":"
					end
					
				end
			else
				nameStr=G_getShowNameForGm(sender,from)--..":"
			end
		end
	end
	return nameStr
end

function chatVoApi:getMessage(type,subType,from,to,content,sender,contentType,params)
    if base.chatNewUI == 1 then
    	do
    	   local width,height,noTrans,newMsgPosX,newMsgPosY = self:getMessageNew(type,subType,from,to,content,sender,contentType,params)
    	   return width,height,noTrans,newMsgPosX,newMsgPosY
    	end
    end

	local showMsg=content or ""
	local width=490


	if G_isShowChatLook() and  contentType==1 then
		-- 获取表情总数
	    local chatLookCount = G_getChatLookCount()
		for k=1,chatLookCount do
			  showMsg=string.gsub(showMsg,"#"..getlocal("chat_look_name_"..k).."#","aa")
		end
	end



	local messageLabel=GetTTFLabelWrap(showMsg,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	local height=messageLabel:getContentSize().height
	if base.ifChatTransOpen==1 and params and params.transData then
		if(params.language~=G_getCurChoseLanguage())then
			for k,v in pairs(params.transData) do
				if(k==G_getCurChoseLanguage() or k==params.language)then
					messageLabel=GetTTFLabelWrap(v,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
					local tmp=messageLabel:getContentSize().height
					if(tmp>height)then
						height=tmp
					end
				end
			end
		end
	end

	height=height+66--35

	return width,height
end

function chatVoApi:getMessageNew(type,subType,from,to,content,sender,contentType,params)
    local width,height,realWidth,noTrans,newMsgPosX,newMsgPosY

    if contentType == 3 then
        local showMsg=content or ""
		width=410--490
		realWidth = width

		local messageLabel=GetTTFLabelWrap(showMsg,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		height=messageLabel:getContentSize().height

		height=height
    else
		local showMsg=content or ""
		local addWidth = 0 
		width=26 * 14--15--490
		realWidth = width


		if G_isShowChatLook() and  contentType==1 then
			-- 获取表情总数
		    local chatLookCount = G_getChatLookCount()
			for k=1,chatLookCount do
				local num
				local cfg = self:getChatLookCfg()
				showMsg,num=string.gsub(showMsg,"#"..getlocal("chat_look_name_"..k).."#","aa")
				if k ~= 4 and k ~= 5 and k ~= 9 and k ~= 12 and k ~= 13 then
					if num and num > 0 then
						addWidth = addWidth + num * 2
					end
				end
				
			end
		end

	    if addWidth > 0 then
		    local addStrLen = math.ceil(addWidth/13)
		    for i=1,addStrLen do
		    	showMsg = showMsg.."a"
		    end
		end
		local messageLabel=GetTTFLabelWrap(showMsg,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		height=messageLabel:getContentSize().height
        
        
		local messageLabel2 = GetTTFLabel(showMsg,26)
		local messageLabel2Width = messageLabel2:getContentSize().width
		if messageLabel2Width > 0 and messageLabel2Width < width then
			realWidth = messageLabel2Width
		end


		local switchLb
		if base.ifChatTransOpen==1 and params and params.transData then
			--if(params.language~=G_getCurChoseLanguage())then
				switchLb=GetTTFLabel(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}),16)
				for k,v in pairs(params.transData) do
					if(k==G_getCurChoseLanguage() or k==params.language)then
						--先转换表情符
						addWidth = 0
						local thenMsg = v 
                        if G_isShowChatLook() and  contentType==1 then
							-- 获取表情总数
						    local chatLookCount = G_getChatLookCount()
							for k=1,chatLookCount do
								local num
								thenMsg,num=string.gsub(thenMsg,"#"..getlocal("chat_look_name_"..k).."#","aa")
								if k ~= 4 and k ~= 5 and k ~= 9 and k ~= 12 and k ~= 13 then
									if num and num > 0 then
										addWidth = addWidth + num * 2
									end
								end
								
							end
						end

					    if addWidth > 0 then
						    local addStrLen = math.ceil(addWidth/13)
						    for i=1,addStrLen do
						    	thenMsg = thenMsg.."a"
						    end
						end

						messageLabel = GetTTFLabelWrap(v,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						local tmp=messageLabel:getContentSize().height

						messageLabel2 = GetTTFLabel(v,26)
						local tmpWidth = messageLabel2:getContentSize().width
						if tmpWidth > 0 and tmpWidth > realWidth then
							realWidth = tmpWidth > width and width or tmpWidth
							height = tmp
						end
					end
				end
			--end
		end
		height=height+35--66--35
        
		--最小宽度（足够正常显示时间）
		local minW = 26 * 2
        if switchLb ~= nil then
        	minW = minW + switchLb:getContentSize().width + 20
        end
		if realWidth < minW then--40是时间的长度，50表示时间左右各预留出5个像素的距离
			realWidth = minW
		end

		if G_isShowChatLook() then
			-- 获取表情总数
		    local chatLookCount = G_getChatLookCount()
			for k=1,chatLookCount do
				local num
				local cfg = self:getChatLookCfg()
				showMsg,num=string.gsub(content,"#"..k.."#","aa")
				if num == 0 then
					showMsg,num=string.gsub(content,"#"..getlocal("chat_look_name_"..k).."#","aa")
				end
				if num and num > 0 then
					if chatVoApi:getEmojiType(k) > 0 and cfg[chatVoApi:getEmojiType(k)] then
						if cfg[chatVoApi:getEmojiType(k)].size >= 100 then
							realWidth = 125
							height = 125
							noTrans = true
							newMsgPosX,newMsgPosY = (tonumber(sender) == tonumber(playerVoApi:getUid())) and -5.5 or 10, height+32.5
						end
					end
				end
			end
		end
	end

	return realWidth,height,noTrans,newMsgPosX,newMsgPosY
end



function chatVoApi:getHasNewData(cType,language)
	if self.hasNewData==nil then
		self.hasNewData={}
	end
	-- print("language",language)
	-- return self.hasNewData["t"..cType]
	if self:isMultiLanguage(cType)==true then
		if language==nil or language=="" then
			language=self.selectedLanguage
		end
		if self.hasNewData["t"..cType]==nil or type(self.hasNewData["t"..cType])~="table" then
			self.hasNewData["t"..cType]={}
			-- self.hasNewData["t"..cType][language]=false
		end
		if self.hasNewData["t"..cType][language]==nil then
			self.hasNewData["t"..cType][language]=false
		end
		return self.hasNewData["t"..cType][language]
	else
		return self.hasNewData["t"..cType]
	end
end
function chatVoApi:setNoNewData2(type,language)
	self.hasNewMsg[type]=0
end
function chatVoApi:setNoNewData(type,language)
	if self.hasNewData==nil then
		self.hasNewData={}
	end
	-- self.hasNewData["t"..type]=false
	if self:isMultiLanguage(type)==true then
		if self.hasNewData["t"..type]==nil then
			self.hasNewData["t"..type]={}
		end
		if language==nil or language=="" then
			language=self.selectedLanguage
		end
		self.hasNewData["t"..type][language]=false
	else
		self.hasNewData["t"..type]=false
	end
end

function chatVoApi:getHasNewT0Data()
	if self.hasNewT0Data == nil then
		self.hasNewT0Data = false
	end
	return self.hasNewT0Data
end

function chatVoApi:setNoNewT0Data()
    self.hasNewT0Data = false
end

function chatVoApi:getMainUIShowNew()
    return self.mainUIShowNew
end
function chatVoApi:setMainUINotShowNew()
     self.mainUIShowNew=false
end


function chatVoApi:getChatNum(idx,language, tab2Idx)
	if tab2Idx then
		return SizeOfTable(self:getChatTab2List()[tab2Idx])
	else
		local typeChat=self:getChatFromAll(idx,language)
		if typeChat==nil then
			typeChat={}
		end
		return SizeOfTable(typeChat)
	end
end

function chatVoApi:hasMore(idx, language)
	local allVo=self:getChatFromAll(idx,language)
	local hasMore=false
	local overMore=false
	for k,v in pairs(allVo) do
		if v.params then
			if v.params.isMore then
				hasMore=true
				v.params.isMore=nil
			end
			if v.params.overMore then
				overMore=true
				v.params.overMore=nil
			end
		end
	end
	return hasMore,overMore
end

function chatVoApi:getChatFromAll(idx,language)
	if self.allChatVo[idx]==nil then
		self.allChatVo[idx]={}
	end
	if self:isMultiLanguage(idx)==true then
		if language==nil or language=="" then
			language=self.selectedLanguage
		end
		if self.allChatVo[idx][language]==nil then
			self.allChatVo[idx][language]={}
		end
		return self.allChatVo[idx][language]
	else
		return self.allChatVo[idx]
	end
	-- return self.allChatVo[idx]
end

function chatVoApi:getChatVo(index,idx,language,tab2Idx)
	if tab2Idx then
		return self:getChatTab2List()[tab2Idx][index]
	else
		local typeChat=self:getChatFromAll(idx,language)
		if typeChat==nil then
			typeChat={}
		end
		for k,v in pairs(typeChat) do
	        if tostring(index)==tostring(k) then
				return v
			end
		end
	end
	return nil
end
function chatVoApi:getChatVoByIndex(index,idx,language)
	local typeChat=self:getChatFromAll(idx,language)
	if typeChat==nil then
		typeChat={}
	end
	for k,v in pairs(typeChat) do
		if v and v.index then
	        if tostring(index)==tostring(v.index) then
				return v
			end
		end
	end
	return nil
end

--otherIdx 另一个存储队列（如私聊的信息也会在世界中显示，所有都要删除）
function chatVoApi:removeChatVoByIndex(index,idx,otherIdx,language)
	if self.allChatVo[idx]==nil then
		do return end
	end
	if self:isMultiLanguage(idx)==true then
		if language==nil or language=="" then
			language=self.selectedLanguage
		end
		if self.allChatVo[idx][language]==nil then
			do return end
		end
		for k,v in pairs(self.allChatVo[idx][language]) do
			if v and v.index then
		        if tostring(index)==tostring(v.index) then
					if otherIdx and idx ~= otherIdx then
						for k1,v1 in pairs(self.allChatVo[otherIdx][language]) do
							if v and v1 and tonumber(v.sender) == tonumber(v1.sender) and tostring(v.originalContent)==tostring(v1.originalContent) and tonumber(v.time)==tonumber(v1.time) then
						        table.remove(self.allChatVo[otherIdx][language],k1)
						        eventDispatcher:dispatchEvent("chatDialog.refreshUI",otherIdx)
								break
							end
						end
					end
					table.remove(self.allChatVo[idx][language],k)
					eventDispatcher:dispatchEvent("chatDialog.refreshUI",idx)
					break
				end
			end
		end
	else
		for k,v in pairs(self.allChatVo[idx]) do
			if v and v.index then
		        if tostring(index)==tostring(v.index) then
		        	if otherIdx and idx ~= otherIdx then
						for k1,v1 in pairs(self.allChatVo[otherIdx]) do
							if v and v1 and tonumber(v.sender) == tonumber(v1.sender) and tostring(v.originalContent)==tostring(v1.originalContent) and tonumber(v.time)==tonumber(v1.time) then
						        table.remove(self.allChatVo[otherIdx],k1)
						        eventDispatcher:dispatchEvent("chatDialog.refreshUI",otherIdx)
								break
							end
						end
					end
					table.remove(self.allChatVo[idx],k)
					eventDispatcher:dispatchEvent("chatDialog.refreshUI",idx)
					break
				end
			end
		end
	end
end

function chatVoApi:getShowNum()
	return self:getMaxShowNum()
end

function chatVoApi:getLast(idx)
	local num=self:getChatNum(idx,self.selectedLanguage)
	if num>0 then
		local chatVo=self:getChatVo(num,idx,self.selectedLanguage)
		if chatVo then
			do return chatVo end
		end
	end
	return nil
end

--高级vip玩家聊天文字变色
function chatVoApi:getVipChatColor(vip)
	local color=nil
	if platCfg.platCfgChatVipColor[G_curPlatName()]~=nil then
		if G_chatVipColorStartTime and G_chatVipColorEndTime then
			if base.serverTime>=G_chatVipColorStartTime and base.serverTime<=G_chatVipColorEndTime then
				if vip and vip>=8 then
					color=G_ColorVipChat
				end
			end
		end
	end
	return color
end

-- isOceanMaster：远洋出征 伟大领袖
function chatVoApi:getTypeStr(subType,vip,isGm,isOceanMaster)
	if base.chatNewUI == 1 then
		do
		    local typeStr,color,icon = self:getTypeStrNew(subType,vip,isGm,isOceanMaster)
		    return typeStr,color,icon
		end
	end

	local typeStr=""
	local color=ccc3(255, 251, 221)
	local icon
	if subType==1 then
		typeStr=getlocal("chat_world_icon")
		local vipColor=self:getVipChatColor(vip)
		if vipColor then
			color=vipColor
		end
		icon="chatBtnWorld.png"
	elseif subType==2 then
		typeStr=getlocal("chat_whisper_icon")
		color=G_ColorPurple
		icon="chatBtnFriend.png"
	elseif subType==3 then
		typeStr=getlocal("chat_alliance_icon")
		color=G_ColorBlue
		icon="chatBtnAlliance.png"
	elseif subType==4 then
		typeStr=getlocal("chat_system_notice")
		color=G_ColorYellow
		icon="systemIcon.png"
	elseif subType==5 then
		typeStr=getlocal("chat_gm_icon")
		--color=G_ColorYellow
		color=G_ColorRed
		icon="gmIcon.png"
	end
	if isGm then
		color = G_ColorYellow2
	end
	return typeStr,color,icon
end

function chatVoApi:getTypeStrNew(subType,vip,isGm,isOceanMaster)
	local typeStr=""
	local color=G_ColorWhite--ccc3(255, 251, 221)
	local icon
	if subType==1 then
		typeStr=getlocal("chat_world_icon")
		local vipColor=self:getVipChatColor(vip)
		if vipColor then
			color=vipColor
		else
			color=G_textColor
		end
		icon="chatBtnWorld.png"
	elseif subType==2 then
		typeStr=getlocal("chat_whisper_icon")
		color=G_ColorPurple--ccc3(238, 188, 255)--G_ColorPurple
		icon="chatBtnFriend.png"
	elseif subType==3 then
		typeStr=getlocal("chat_alliance_icon")
		color=ccc3(0, 180, 255)--ccc3(1, 235, 28)--G_ColorBlue
		icon="chatBtnAlliance.png"
	elseif subType==4 then
		typeStr=getlocal("chat_system_notice")
		color=G_ColorYellow--ccc3(246, 235, 0)
		icon="systemIcon.png"
	elseif subType==5 then
		typeStr=getlocal("chat_gm_icon")
		--color=G_ColorYellow
		color=G_ColorRed
		icon="gmIcon.png"
	end
	if isOceanMaster==1 then
		color = G_PropertyColor23
	end
	if isGm then
		color = G_ColorYellow2
	end
	return typeStr,color,icon
end

function chatVoApi:getReciverIdByName(name)
	local reciverId=0
	local selectTime = 0
	local reciverVo=nil
	if name~=nil and name~="" then
		local channelNum=SizeOfTable(self.allChatVo)
		for k=1,channelNum do
			local typeChat=self:getChatFromAll(k)
			for k,v in pairs(typeChat) do
				if tostring(v.senderName)==tostring(name) then
				    if reciverId == 0 or (v.time and v.time > selectTime) then
						reciverId = v.sender
						selectTime = v.time
						reciverVo=v
					end
				end
			end
		end
	end
	-- local currentName = self:getReciverNameById(reciverId)
	-- if currentName ~= name then
	-- 	return reciverId,currentName
	-- end
	return reciverId,reciverVo
end


-- function chatVoApi:getReciverNameById(uid)
-- 	local reciverName=""
-- 	local selectTime = 0
-- 	if uid~=nil and uid > 0 then
-- 		local channelNum=SizeOfTable(self.allChatVo)
-- 		for k=1,channelNum do
-- 			local typeChat=self:getChatFromAll(k)
-- 			for k,v in pairs(typeChat) do
-- 				if tonumber(v.sender)==uid then
-- 				    if reciverName == "" or (v.time and v.time > selectTime) then
-- 						reciverName = v.senderName
-- 						selectTime =  v.time
-- 					end
-- 				end
-- 			end
-- 		end
-- 	end
-- 	return reciverName
-- end

--玩家是否被禁言
function chatVoApi:canChat(layerNum)
	if G_isShowChat()==false then
		return false
	end
	local limitEndTime=self:getChatLimitEndTime()
	if limitEndTime and limitEndTime>0 then
		local limitLeftTime=limitEndTime-base.serverTime
		if limitLeftTime>0 then
			local leftTimeStr=getlocal("chat_shield_desc",{G_getCountdownTimeStr(limitLeftTime)})
			-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),leftTimeStr,30)
			if layerNum then
				-- smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),leftTimeStr,nil,layerNum+1)
				local tabStr={" ",leftTimeStr," "}
				local tabColor={nil,G_ColorWhite,nil}
				local td=smallDialog:new()
				local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,25,tabColor)
				sceneGame:addChild(dialog,layerNum+1)
			end
			return false
		end
	end
	return true
end

--玩家发送的聊天消息，包括战报
function chatVoApi:sendChatMessage(channel,sender,sendername,reciver,recivername,content)
	if self:canChat()==true then
		local isShield=self:isShieldMsg(content,sendername)
		--发送聊天前判断是否展示vip
        if content and type(content)=="table" and content.contentType and content.vip then
        	if  CCUserDefault:sharedUserDefault():getIntegerForKey(G_local_showSelfVip)==2 then
        	else
            	content.vip=0
            end
        end
		if isShield==false then
			-- 伟大领袖称号
			if oceanExpeditionVoApi:getMasterSet(1)==true then
				sendername = getlocal("oceanExpedition_master_label")..sendername
			end
			-- 角色名，聊天字体金色
			if oceanExpeditionVoApi:getMasterSet(3)==true and type(content)=="table" then
				content.masterMark = 1 -- 伟大领袖标记
			end
			if roleTitleVoApi:checkOpen() then
				content.roleTitleId = roleTitleVoApi:getCurTitleId()
			end
			if base.ifChatTransOpen==1 and content and type(content)=="table" and content.contentType and content.contentType==1 then
				local translateMsg = content.message
				if G_isShowChatLook()  then
					-- 获取表情总数
				    local chatLookCount = G_getChatLookCount()
					for k=1,chatLookCount do
						translateMsg=string.gsub(translateMsg,"#"..getlocal("chat_look_name_"..k).."#","#"..k.."#")
					end
				end
				content.message = translateMsg
				local tmpContent=G_clone(content)
				tmpContent.transData={}
				tmpContent.transData[G_getCurChoseLanguage()]=content.message
				self:addChat(channel,sender,sendername,reciver,recivername,tmpContent,base.serverTime,1)
				socketHelper:sendChatMsg(channel,sender,sendername,reciver,recivername,tmpContent,nil,true)
				--self:translate(translateMsg,onTranslate)
			else
				self:addChat(channel,sender,sendername,reciver,recivername,content,base.serverTime,1)
				socketHelper:sendChatMsg(channel,sender,sendername,reciver,recivername,content,nil,true)
			end
		else
			self:addChat(channel,sender,sendername,reciver,recivername,content,base.serverTime)
		end
	end
end

--发送系统消息 contentType=3
function chatVoApi:sendSystemMessage(message,paramTab,isCheckExist)
	local selfUid=playerVoApi:getUid()
	local selfName=playerVoApi:getPlayerName()
	local language=G_getCurChoseLanguage()
	local content={subType=4,contentType=3,message=message,ts=base.serverTime,language=language,paramTab=paramTab}
	socketHelper:sendChatMsg(1,selfUid,selfName,0,"",content,false,false)
end

--发送数据更新消息，不存到聊天里, contentType=4 游戏数据更新
--type 1.加保护，2.移除保护，3.搬家，4.创建军团成功，5.退出军团成功，6.踢出军团成功，7.加入军团，8.修改军团信息，9.修改军团成员贡献，10.军团跨服战上阵人员，11.军团跨服战捐献基地，12.军团跨服战一场战斗结束通知，13.军团跨服战报名, 14. 军功商店购买了物品，15.世界boss，17.修改军团成员活跃度，20.更改军团名称，21.异星矿场，22.区域战设置官职，23.区域战是否有新的军团战报 24.跨平台战捐献部队，25.跨平台战捐献士气 26.新服拉霸即使显示板子使用，27.万圣节大作战活动数据，29.军团协助添加，30.军团协助删除，31.军团所有协助列表刷新,32.除夕之夜活动玩家攻击年兽伤害数据同步，33.港台周年狂欢活动同步集齐五福的玩家个数，34.发送军团邮件,35.被攻击繁荣度掉级或是沦陷，36.矿点升级功能世界地图中有矿点数据发生变化 37.刷新新的金矿矿点,38.刷新世界等级及经验，39.军团boss副本血量发生变化 44.每日捷报点赞 45.每日捷报评论 58.移除异星怪兽 150.军团领地搬家 151.军团领地建筑刷新
--type 102大战战术公告
--type 160~167：联合军演
--channel 频道，默认为1 所有人	1.世界，0，私聊，公会是公会aid
function chatVoApi:sendUpdateMessage(type,params,channelType)
	local selfUid=playerVoApi:getUid()
	local selfName=playerVoApi:getPlayerName()
	if params==nil then
		params={}
	end
    local isQuitChat=false
	if type==4 or type==5 or type==6 or type==7 then
		if params.baseUid==nil then
			params.baseUid=playerVoApi:getUid()
		end
		if params.x==nil then
			params.x=playerVoApi:getMapX()
		end
		if params.y==nil then
			params.y=playerVoApi:getMapY()
		end
		if type==4 or type==7 then
			base.needLoginChatServer=true
            worldScene:addSelfAllianceName()
			-- if playerVoApi:getUid()~=nil then
			-- 	socketHelper:chatServerLogin(base.curUid,base.access_token,base.logints)
			-- end
            
		else
            if type==5 then
                isQuitChat=true
                worldScene:removeAllianceSp()
            end

	    end
	    if serverWarTeamVoApi then
	        serverWarTeamVoApi:setWarInfoExpireTime(0)
	    end
	end
	local language=G_getCurChoseLanguage()
	local content={contentType=4,type=type,params=params,ts=base.serverTime,language=language}
	local channel=1
	if channelType and tonumber(channelType) then
		channel=tonumber(channelType)
	end
	socketHelper:sendChatMsg(channel,selfUid,selfName,0,"",content,false,false)
    if isQuitChat then
        socketHelper:chatServerLogout()
    end
end

--处理接收数据更新消息
--type 1.加保护，2.移除保护，3.搬家，4.创建军团成功，5.退出军团成功，6.踢出军团成功，7.加入军团，8.修改军团信息，9.修改军团成员贡献，10.军团跨服战上阵人员，11.军团跨服战捐献基地，12.军团跨服战一场战斗结束通知，13.军团跨服战报名, 14. 军功商店购买了物品，15.世界boss，17.修改军团成员活跃度，20.更改军团名称，21.异星矿场，22.区域战设置官职，23.区域战是否有新的军团战报 24.跨平台战捐献部队，25.跨平台战捐献士气 26.新服拉霸即使显示板子使用，27.万圣节大作战活动数据，29.军团协助添加，30.军团协助删除，31.军团所有协助列表刷新
--type 102大战战术公告
-- ********* type占用列表，不可再使用 *********
-- 58.移除异星怪兽
-- 62欧米伽小队出现
-- 150~155是海域战争刷新地图的
-- 156是伟大航线刷新地图的
-- 130~136是军团集结、火焰岛、海域科技
-- 157女神像活动，全服buff相关
-- 160~167：联合军演
-- ********* type占用列表，不可再使用 *********
function chatVoApi:updateGameData(content,channel)
	local type=content.type
	local params=content.params
	if type~=nil and params~=nil then
		if type==31 then
			if base.allianceHelpSwitch==1 then
				local uid=params.uid
				local id=params.id
				if uid and uid~=playerVoApi:getUid() and id and allianceHelpVoApi then 
                    allianceHelpVoApi:addHelpNum(id)
                    allianceHelpVoApi:setFlag(1,0)
				end
			end
		elseif type==30 then
			if base.allianceHelpSwitch==1 then
				local uid=params.uid
				local idTab=params.idTab
				if uid and uid~=playerVoApi:getUid() and idTab and SizeOfTable(idTab)>0 and allianceHelpVoApi then
					for k,id in pairs(idTab) do
						allianceHelpVoApi:removeHelpData(1,id)
		                allianceHelpVoApi:removeHelpData(2,id)
					end
                    allianceHelpVoApi:setFlag(1,0)
                    allianceHelpVoApi:setFlag(2,0)
				end
			end
		elseif type==29 then
			if base.allianceHelpSwitch==1 then
				local uid=params.uid
				local newhelp=params.newhelp
				if uid and uid~=playerVoApi:getUid() and newhelp and allianceHelpVoApi then
					allianceHelpVoApi:addAllHelpData(newhelp)
					-- allianceHelpVoApi:setFlag(1,0)
				end
			end
		elseif type==27 then
			if base.serverWarLocalSwitch==1 then
				local rankData=params
				if rankData and SizeOfTable(rankData)>0 then
					local function sortFunc(a,b)
						if a and b and a[3] and b[3] then
							return a[3]<b[3]
						end
					end
					table.sort(rankData,sortFunc)
					for k,v in pairs(rankData) do
						local params1={subType=4,contentType=3,message={key="serverWarLocal_chatSystemMessage",param=v},ts=base.serverTime}
			            chatVoApi:addChat(1,0,"",0,"",params1,base.serverTime)
					end
				end
			end
		elseif type==23 then
			if base.localWarSwitch==1 then
				local uid=params[1]
				if uid and uid==playerVoApi:getUid() then
				elseif localWarVoApi and localWarVoApi.setIsNewReport then
					localWarVoApi:setIsNewReport(1,0)
				end
			end
		elseif type==22 then
			if base.localWarSwitch==1 then
				local jobid=params[1]
				local infoData=params[2]
				local uid=params[3]
				if uid and uid==playerVoApi:getUid() then
				elseif jobid and infoData then
					if localWarVoApi and localWarVoApi.setOfficeByType then
						localWarVoApi:setOfficeByType(jobid,infoData)
						if localWarVoApi.setOfficeFlag then
							localWarVoApi:setOfficeFlag(0)
						end
					end
				end
			end
		elseif type==21 then
			local uid=params.uid
			if uid and uid==playerVoApi:getUid() then
			else
				if params.isProtect==true then
					eventDispatcher:dispatchEvent("alienMines.mineChange",{{x=params.x,y=params.y,isProtect=true}})
				else
					alienMinesVoApi:setBaseVoByXY(params.vv.x,params.vv.y,params.vv)
					eventDispatcher:dispatchEvent("alienMines.mineChange",{{x=params.vv.x,y=params.vv.y,vv=params.vv}})
				end
				
			end
		elseif type>=10 and type<=13 then
			if base.serverWarTeamSwitch==1 then
				if type==13 then
					local isApply=params[1] or 0
					if serverWarTeamVoApi and serverWarTeamVoApi.setIsApply then
						serverWarTeamVoApi:setIsApply(isApply)
					end
				elseif type==12 then
					local warId=params[1]
					local roundIndex=params[2]
					local battleID=params[3]
					local currentWarId=serverWarTeamVoApi:getServerWarId()
					if currentWarId and warId and currentWarId==warId then
						if roundIndex and battleID then
							local battleVo=serverWarTeamVoApi:getBattleVoByID(roundIndex, battleID)
							if battleVo and battleVo.winnerID then
							else
								serverWarTeamVoApi:updateAfterBattle()
							end
						end
					end
				elseif type==11 then
					if allianceVoApi:isHasAlliance()==true then
						local lastTime=params[1]
						local basedonatenum=params[2]
						local basetroops=params[3]
						if lastTime and basedonatenum then
							if lastTime>serverWarTeamVoApi:getLastDonateTime() then
								serverWarTeamVoApi:setBaseDonateInfo(lastTime,basedonatenum,basetroops)
								serverWarTeamVoApi:setDonateFlag(0)
							end
						end
		            end
				elseif type==10 then
					if allianceVoApi:isHasAlliance()==true then
						local lastTime=params[1]
			            local battleMemList=params[2]
			            if lastTime and battleMemList then
			            	if lastTime>serverWarTeamVoApi:getLastSetMemTime() then
				            	serverWarTeamVoApi:setLastSetMemTime(lastTime)
				            	serverWarTeamVoApi:formatMemList(battleMemList)
				            	serverWarTeamVoApi:setMemFlag(0)
				            end
			            end
				    end
				end
			end
		elseif type==8 then
			allianceVoApi:setAllianceByAid(params)
		elseif type==9 then
			if channel and tonumber(channel) and tostring(playerVoApi:getPlayerAid())==tostring(tonumber(channel)-1) then
				for k,v in pairs(params) do
					if v=="null" then
						params[k]=nil
					end
				end
				local uid=params[1]
				local donate=params[2]
				local weekDonate=params[3]
				local sid=params[4]
				local level=params[5]
				local exp=params[6]
				local donateTime=params[7]
				local point=params[8]
				if uid then
					if tostring(uid)~=tostring(playerVoApi:getUid()) then
						if point and allianceVoApi:isHasAlliance() then
							local updateData={point=point}
	                    	allianceVoApi:formatSelfAllianceData(updateData)
						end

						if donateTime and donateTime>=allianceMemberVoApi:getDonateTime(uid) then
							if donate then
								local oldDonate=allianceMemberVoApi:getDonate(uid)
								if donate>oldDonate then
									allianceMemberVoApi:setDonate(uid,donate)
								end
							end
							if weekDonate then
								-- if donateTime>allianceMemberVoApi:getDonateTime(uid) then
									local isSameWeek=G_getWeekDay(donateTime,allianceMemberVoApi:getDonateTime(uid),true)
						            if isSameWeek then
						            	local oldWeekDonate=allianceMemberVoApi:getWeekDonate(uid)
						            	if weekDonate>oldWeekDonate then
											allianceMemberVoApi:setWeekDonate(uid,donateTime,weekDonate)
										end
						            else
						                allianceMemberVoApi:setWeekDonate(uid,donateTime,weekDonate)
						            end
						        -- end
							end
						end
						if sid then
							if (tonumber(sid) or tonumber(RemoveFirstChar(sid)))==0 or sid=="alliance" then
								local selfAlliance=allianceVoApi:getSelfAlliance()
								if selfAlliance then
                        			local oldMaxnum=selfAlliance.maxnum
									if level and level>selfAlliance.level then
										allianceVoApi:setAllianceLevel(level)
										local isUnlockSkill=false
		                                for k,v in pairs(allianceSkillCfg) do
		                                    if tostring(v.allianceUnlockLevel)==tostring(level) then
		                                        isUnlockSkill=true
		                                    end
		                                end
		                                local newAlliance=allianceVoApi:getSelfAlliance()
		                                local newMaxnum=newAlliance.maxnum
		                                local tipStr=""
		                                tipStr=getlocal("alliance_levelup",{level})
		                                if newMaxnum>oldMaxnum then
		                                    tipStr=tipStr..","..getlocal("alliance_levelup_unlock_maxnum")
		                                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_levelup_unlock_maxnum",{level}),28)
		                                end
		                                if isUnlockSkill then
		                                    tipStr=tipStr..","..getlocal("alliance_levelup_unlock_newskill")
		                                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_levelup_unlock_newskill",{level}),28)
		                                end
		                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
									end
									if exp and exp>selfAlliance.exp then
										allianceVoApi:setAllianceExp(exp)
									end
								end
							else
								sid=tonumber(sid) or tonumber(RemoveFirstChar(sid))
								local oldLevel=allianceSkillVoApi:getSkillLevel(sid)
								if level and level>oldLevel then
									allianceSkillVoApi:setSkillLevel(sid,level)
									smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_levelup_skill",{getlocal(allianceSkillCfg[sid].name),level}),28)
								end
								local oldExp=allianceSkillVoApi:getSkillExp(sid)
								if exp and exp>oldExp then
									allianceSkillVoApi:setSkillExp(sid,exp)
								end
								-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_levelup_skill",{getlocal(allianceSkillCfg[sid].name),level}),28)
							end
						end

					end
					G_isRefreshAllianceMemberTb=true
				end
			end
        elseif type==100 then
            --[[删除某个坐标点：{"reciver":"","content":{"contentType":4,"params":{"category":"del","data":[6,3]},"type":100,"ts":1417206271},"sendername":"","sender":"","recivername":"","type":"chat","channel":1}
            增加某个坐标点：{"reciver":"","content":{"contentType":4,"params":{"category":"add","data":[6,3]},"type":100,"ts":1417206280},"sendername":"","sender":"","recivername":"","type":"chat","channel":1}
            坦克数量改变: {"reciver":"","type":"chat","content":{"contentType":4,"type":100,"ts":1417206561,"params":{"data":10990,"category":"num"}},"sendername":"","channel":1,"sender":"","recivername":""}--]]
			if params.category=="del" then
                acJidongbuduiVoApi:delRecordList(params.data)
            elseif params.category=="add" then
                acJidongbuduiVoApi:addRecordList(params.data)
            elseif params.category=="num" then
                acJidongbuduiVoApi:setServerLeftTankNum(params.data)
            end
         elseif type==101 then
            --[[ ["content"] = {
                ["params"] = {
                    ["data"] = 166640,
                },
                ["type"] = 101,
                ["contentType"] = 4,
                ["ts"] = 1418183075,
            },--]]
        elseif type==102 then
        	local uid=params.uid
        	local aid=params.aid
        	local tType=params.type--大战类型(1军团 2区域战 3军团跨服战 4怒海争锋)
			if uid and uid~=playerVoApi:getUid() then
				local selfAlliance = allianceVoApi:getSelfAlliance()
				if selfAlliance and selfAlliance.aid and selfAlliance.aid == aid then
					G_warTactics[tType] = 1
				end
			end
        elseif type==14 then
            if(rpShopVoApi)then
                rpShopVoApi:pushMessage(params)
            end
         elseif type==114 then
         	 dailyAnswerVoApi:setNumberOfQuestion(params.data[1][2])
         	 dailyAnswerVoApi:setAnswerNum(params.data[1])
       		 dailyAnswerVoApi:setRankList(params.data[2])
       		 dailyAnswerVoApi:setRankList(params.data[3])
         	
         elseif type==113 then
         	dailyAnswerVoApi:setRankList(params.data)
         elseif type==115 then
         	local message=getlocal("dailyAnswer_tab1_rank_tip")
         	local selfUid=playerVoApi:getUid()
			local selfName=playerVoApi:getPlayerName()
			local language=G_getCurChoseLanguage()
			local content={subType=4,contentType=3,message=message,ts=base.serverTime,language=language,paramTab={}}
			
         	self:addChat(1,selfUid,selfName,0,"",content,base.serverTime)
         	if dailyAnswerVoApi then
         		dailyAnswerVoApi:clear()
         	end
        elseif type==15 then
            if(BossBattleVoApi)then
                BossBattleVoApi:pushMessage(params)
            end
        elseif type== 17 then
            if channel and tonumber(channel) and tostring(playerVoApi:getPlayerAid())==tostring(tonumber(channel)-1) then
				for k,v in pairs(params) do
					if v=="null" then
						params[k]=nil
					end
				end
				local uid=params[1]
                local userApoint=params[6]
                local apoint=params[2]
                local alevel=params[3]
                local apoint_at=params[4]
                local ainfo=params[5]
				if uid then
					if tostring(uid)~=tostring(playerVoApi:getUid()) then

						if allianceVoApi:isHasAlliance() then
                            local alliance = allianceVoApi:getSelfAlliance()
                            local oldApoint =alliance.apoint
                            if oldApoint and oldApoint>apoint then
                            else
                                local updateData={apoint=apoint,alevel=alevel,apoint_at=apoint_at,ainfo=ainfo}
                                allianceVoApi:formatSelfAllianceData(updateData)
                            end

						end
					end
                    if userApoint then
                        local oldUserApoint =allianceMemberVoApi:getApoint(uid)
                        if oldUserApoint and oldUserApoint>userApoint then
                        else
                            allianceMemberVoApi:setApoint(uid,userApoint,apoint_at)
                        end
                    end

					G_isRefreshAllianceMemberTb=true
				end
			end
        elseif type== 20 then
            if channel and tonumber(channel) and tostring(playerVoApi:getPlayerAid())==tostring(tonumber(channel)-1) then
				for k,v in pairs(params) do
					if v=="null" then
						params[k]=nil
					end
				end
				local uid=params.uid
                local aname=params.aname
                local setname_at=params.settime
                if tostring(uid)~=tostring(playerVoApi:getUid()) then
                    if aname and allianceVoApi:isHasAlliance() then
                        local updateData={name=aname,setname_at=setname_at}
                        allianceVoApi:formatSelfAllianceData(updateData)
                    end
                end
            end
            local data={}
            data.aName=params.aname
            worldBaseVoApi:updateBaseStatus(8,data)
        elseif type== 36 then
    		--更新世界地图矿点数据
        	worldBaseVoApi:updateBaseStatus(10,params)
        elseif type==37 and channel and tonumber(channel)==1 then
        	--过期的金矿
            if params.overgm then
                local x=params.overgm[1]
                local y=params.overgm[2]
                local level=params.overgm[3] or 0
                --刷新指定的矿点
				eventDispatcher:dispatchEvent("worldScene.refreshMine",{{x=x,y=y,lv=level}})
                do return end
            end
    		local refresh=false
    		for k,dir in pairs(params["newGoldMine"]) do
    			refresh=true
				local directionName=goldMineVoApi:getDirectionName(tonumber(dir))
			    local alienOpen=alienTechVoApi:isCanGatherAlienRes()
			    params={}
			    if alienOpen==true then
	            	params={subType=4,contentType=3,message={key="goldmine_refresh_chatmessage",param={directionName,getlocal("and_text")..getlocal("alien_tech_sub_title3"),goldMineVoApi:getExploitTime()}},ts=base.serverTime}
	            else
	            	params={subType=4,contentType=3,message={key="goldmine_refresh_chatmessage",param={directionName,"",goldMineVoApi:getExploitTime()}},ts=base.serverTime}
			    end
	            chatVoApi:addChat(1,0,"",0,"",params,base.serverTime)
    		end
			if refresh==true then
				goldMineVoApi:setRefreshNewMineFlag(true)
			end
		elseif type==38 and base.wl==1 then
			if params.wl then
				playerVoApi:setWorldLv(tonumber(params.wl))
			end
			if params.exp then
				playerVoApi:setCurWorldExp(tonumber(params.exp))
			end
		elseif type==39 then
			if channel and tonumber(channel) and tostring(playerVoApi:getPlayerAid())==tostring(tonumber(channel)-1) then
  				if(allianceFubenVoApi)then
                	allianceFubenVoApi:updateAllianceBoss(params)
            	end	
			end
		elseif type==40 then --攻击叛军或攻击目标点数据
			local uid=params.uid
			local rebelInfo=params.rebelInfo
			if rebelInfo and rebelInfo.mid then
		        local mid=rebelInfo.mid
		        local hp=tonumber(rebelInfo.rebelLeftLife) or 0
		        local place=rebelInfo.place
		        local baseVo=worldBaseVoApi:getBaseVo(place[1],place[2])
		        if(baseVo and (baseVo.type==7 or baseVo.type==8))then
		        	if hp<0 then
			        	hp=0
			        end
		        	if baseVo.hp>hp then
			        	baseVo.hp=hp
			        end
			        if baseVo.hp  == 0 then
			        	if worldScene.clayer~=nil then
					        worldScene:worldBaseTick()
					    end
			        	worldBaseVoApi:removeBaseVo(baseVo.x,baseVo.y)
			        end
		        end
		        if base.isRebelOpen==1 and hp>0 then
		        	-- 判断是否为自己军团人员攻打叛军
		        	local memberVo = allianceMemberVoApi:getMemberByUid(tonumber(params.uid))
		        	-- 是自己军团的人攻打叛军，则在军团建筑头顶显示叛军的图标
		        	if memberVo and SizeOfTable(memberVo)>0 then
			        	rebelVoApi:addRebelFind(params,content.ts)
			        end
				end
		    end
		elseif type==44 then --每日捷报点赞
			local praiseNum=params.praiseNum
			local journalsNum=params.journalsNum
			if praiseNum and journalsNum and dailyNewsVoApi then
				local curJournalsNum=dailyNewsVoApi:getJournalsNum()
				local curPraiseNum=dailyNewsVoApi:getPraiseNum()
				if curJournalsNum==journalsNum and curPraiseNum<praiseNum then 
					dailyNewsVoApi:setPraiseNum(praiseNum)
					eventDispatcher:dispatchEvent("dailyNewsHeadlines.praiseNum",{})
				end
			end
		elseif type==45 then --每日捷报评论
			local comment=params.selectIndex
			local commentPlayer=params.commentPlayer
			local journalsNum=params.journalsNum
			if comment and commentPlayer and journalsNum and dailyNewsVoApi then
				local curJournalsNum=dailyNewsVoApi:getJournalsNum()
				if curJournalsNum==journalsNum then
					dailyNewsVoApi:setComment(comment,commentPlayer)
					-- eventDispatcher:dispatchEvent("dailyNewsHeadlines.praiseNum",{})
				end
			end
		elseif type==50 then--添加GM人员
			local addUid = params.uid
			if GM_UidCfg and addUid then
				addUid = tonumber(addUid)
                GM_UidCfg[addUid] = 1
                if addUid == playerVoApi:getUid() then
                	local nameStr = playerVoApi:getPlayerName()
                	if string.len(nameStr) > 3 and string.sub(nameStr,1,3) ~= getlocal("gm_nameAdd") then
					    nameStr = getlocal("gm_nameAdd")..nameStr
					end
                    playerVoApi:setPlayerName(nameStr)
					eventDispatcher:dispatchEvent("user.name.change")
                end
			end
		elseif type==51 then--删除GM人员
			local delUid = params.uid
			if GM_UidCfg and delUid then
				delUid = tonumber(delUid)
				GM_UidCfg[delUid] = 0
				if delUid == playerVoApi:getUid() then
                	local nameStr = playerVoApi:getPlayerName()
                	if string.len(nameStr) > 3 and string.sub(nameStr,1,3) == getlocal("gm_nameAdd") then
					    nameStr = string.sub(nameStr,4,-1)
					end
                    playerVoApi:setPlayerName(nameStr)
					eventDispatcher:dispatchEvent("user.name.change")
                end
			end
		elseif type==56 then --成就系统全服成就数据同步
    		if achievementVoApi and achievementVoApi:isOpen()==1 then
    			local uid=playerVoApi:getUid()
    			if uid~=params.uid then
	    			achievementVoApi:onAvtFinished(params)
    			end
    		end
    	elseif type==57 then --军团锦标赛全员数据推送
			if championshipWarVoApi and championshipWarVoApi:isOpen()==1 then
				local uid = playerVoApi:getUid()
				if params then
					if uid ~= params.uid then
						if params.stageNum then --同步通关数
							-- print("sync stage num ----->",params.stageNum)
							championshipWarVoApi:setAllianceStageNum(params.stageNum)
						end
						if params.apply then --同步申请参战人数
							-- print("sync apply num ----->",params.apply)
							championshipWarVoApi:setApply(params.apply)
						end
					end
				end
			end
		elseif type==58 then -- 异星怪兽移除
			if params.monster == 1 and params.uid ~= playerVoApi:getUid() then
				local baseVo = worldBaseVoApi:getBaseVo(params.x,params.y)
		        if baseVo and baseVo.type==101 then -- 是异星怪兽
		        	worldBaseVoApi:setMonsterIsKill(baseVo.x,baseVo.y) -- 标记异星怪兽已击杀
			        if worldScene.clayer~=nil then
				        worldScene:worldBaseTick()
				    end
		        	worldBaseVoApi:removeBaseVo(baseVo.x,baseVo.y)
		        end
			end
		elseif type == 62 and params and params.bossMine and omegaTeamVoApi:isCanEnter() == true then --欧米伽小队
			-- 小队位置推送数据的处理
			omegaTeamVoApi:sendChatMessage(params)
		elseif type==1041 then --跑马灯提示
		    local msg=getlocal(params.key,params.param)
		    local loopc = params.loopc ~= nil and tonumber(params.loopc) or 1
		    self:addNews(msg,loopc)
		elseif type==156 then -- 伟大航线刷新地图
			if tonumber(params.aid)==tonumber(playerVoApi:getPlayerAid()) then
				greatRouteVoApi:pushRefreshMap(params)
			end
		elseif type>=130 and type<=136 then -- 军团集结 火焰岛 海域科技 前端自己同步数据
			armyGatherVoApi:reciveData(type,params)
		elseif type == 170 then -- 召唤boss
			local acVo = activityVoApi:getActivityVo("ylbd")
			if acVo and activityVoApi:isStart(acVo) == true then
				local flag = params.callBoss
				local callUid = params.callUid
				if flag == 1 and G_checkIsSameNumber(callUid, playerVoApi:getUid()) == false then
					eventDispatcher:dispatchEvent("acYlbd.callBoss")
				end
			end
		elseif type == 171 then -- 移除大地图上的怪物信息（银龙部队、佣兵挑战小怪）
            if (params.ylbd == 1 or params.ybtz == 1) and params.uid ~= playerVoApi:getUid() then
                local baseVo = worldBaseVoApi:getBaseVo(params.x,params.y)
				local syncFlag = false
                if baseVo and baseVo.type==G_landType_acYlbd and params.isDie and params.isDie <= 0 and params.ylbd == 1 then -- 银龙部队小怪
					syncFlag = true
				elseif baseVo and baseVo.type==G_landType_YbtzMonster and params.ybtz == 1 then -- 佣兵挑战小怪
                    syncFlag = true
                end
				if syncFlag == true then
					worldBaseVoApi:setMonsterIsKill(baseVo.x,baseVo.y)
                    if worldScene.clayer~=nil then
                        worldScene:worldBaseTick()
                    end
				end
            end
		elseif type == 172 then -- 佣兵挑战协助信息同步
			eventDispatcher:dispatchEvent("ybtz.refresh.monsterList",{info=params.info, finderUid=params.finderUid})
		elseif type == 173 then -- 佣兵挑战召唤boss
			eventDispatcher:dispatchEvent("ybtz.refresh.callBoss",{callUid=params.callUid, ybtzBossData=params.ybtzBossData})
		elseif type==157 then -- 女神像
			base:setWorldBuff(params)
		elseif type >= 160 and type <= 167 then -- 联合军演
			unionDrillVoApi:reciveData(type,params)
		elseif type >= 180 and type <= 184 then -- 军团宴会
			if acAllianceDinnerVoApi then
				acAllianceDinnerVoApi:receiveBroadcastMsg(type,params)
			end
		elseif type==200 then -- 海域争霸
			serverSeaWarTeamVoApi:reciveData(type,params)
		elseif type==201 then -- 王者之争
			kingBattleVoApi:reciveData(type,params)
		elseif type==205 then -- 封锁红海
			acFshhVoApi:reciveData(type,params)
		elseif type==210 then -- 元宵城堡通知全服刷新某块地图
			if acYxcbVoApi and params then
				acYxcbVoApi:chatUpdateMap(params)
			end
		else
			if type==4 or type==5 or type==6 or type==7 then
				if base.serverWarTeamSwitch==1 then
					if serverWarTeamVoApi and serverWarTeamVoApi.setMemFlag then
						serverWarTeamVoApi:setMemFlag(0)
					end
					if serverWarTeamVoApi and serverWarTeamVoApi.setIsMemChange then
						serverWarTeamVoApi:setIsMemChange(1)
					end
				end
				if serverWarTeamVoApi then
			        serverWarTeamVoApi:setWarInfoExpireTime(0)
			    end
			end
			if chapterTaskVoApi then
				chapterTaskVoApi:addTaskProgressByType("jq11")
			end
        	worldBaseVoApi:updateBaseStatus(type,params)
        end
	end
end

--是否显示军衔
function chatVoApi:isShowRank(rank)
    require "luascript/script/config/gameconfig/rankCfg"
	if rank and rankCfg and rankCfg.chatShowRank and rank>=rankCfg.chatShowRank then
		return true
	else
		return false
	end
end

--是否屏蔽信息，防止刷广告 true被屏蔽，false没有
-- 简体和繁体中文的平台：
-- 1.新建账号半小时后升级不到3级 或者 战力为0；
-- 2.记录自己发送的最后3条且长度大于40信息：
-- 	与最新发送信息比较，有内容相同；
-- 	长度大于40；
-- 3.信息内容匹配：
-- 	数字长度大于等于12
function chatVoApi:isShieldMsg(content,sendername)
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ar" and G_getCurChoseLanguage()~="ger" and G_getCurChoseLanguage()~="es" and G_getCurChoseLanguage()~="fr" and G_getCurChoseLanguage()~="en" then
		do
			return false
		end
	end
	local regdate=playerVoApi:getRegdate()
	if (base.serverTime-regdate)>1800 and (playerVoApi:getPlayerLevel()<3 or playerVoApi:getPlayerPower()==0) then
		do return true end
	end
	if content and type(content)=="table" then
		if content.contentType and content.contentType==1 then
			local forbidTab={{"零","零","０"},{"一","壹","１"},{"二","贰","２"},{"三","叁","３"},{"四","肆","４"},{"五","伍","５"},{"六","陆","６"},{"七","柒","７"},{"八","捌","８"},{"九","玖","９"},{"十","拾","１０"},{"百","佰","１００"},{"千","仟","１０００"},{"万","萬","１００００"},{"亿","億","１００００００００"}}
			local aimTab={0,1,2,3,4,5,6,7,8,9,10,100,1000,10000,100000000}
			local keyw={"购","售","买","卖","企鹅","热线","付","代","充","币","元","圆","送","赠","人民币","rmb"}
            print("type.....",content.type)
            if content.subType == 1 or content.subType==2 then
                local limitLv = base.chatLimit or 0
                -- if base.chatLimit and tonumber(base.chatLimit)>5 then
                --     limitLv=base.chatLimit
                -- end
                if playerVoApi:getPlayerLevel()<limitLv then
                    do return true end
                end
            end

			-- if playerVoApi:getPlayerLevel()<5 then
			-- 	local tempSendername=sendername
			-- 	if tempSendername and tempSendername~="" then
			-- 		tempSendername=string.lower(tempSendername)
			-- 		for k,v in pairs(forbidTab) do
			-- 			if v then
			-- 				for ii=1,#v do
			-- 					tempSendername=string.gsub(tempSendername,v[ii],aimTab[k]) 
			-- 				end
			-- 			end
			-- 		end
					
			-- 		local msgIndex=string.find(tempSendername,'%d.*%d.*%d.*%d.*%d.*%d.*%d.*')
			-- 		if msgIndex then
			-- 			do return true end
			-- 		end
			-- 	end
			-- end

			local message=content.message
			if message and type(message)=="string" then
				local tempMessage=string.lower(message)
				for k,v in pairs(forbidTab) do
					if v then
						for ii=1,#v do
							tempMessage=string.gsub(tempMessage,v[ii],aimTab[k]) 
						end
					end
				end
				local hasKeywd=false
				for k,v in pairs(keyw) do
					hasKeywd=string.find(tempMessage,v)
					if hasKeywd then
						break
					end
				end

				local msgIndex
				if hasKeywd then
					msgIndex=string.find(tempMessage,'%d.*%d.*%d.*%d.*%d.*%d.*%d.*') 	
				else
					msgIndex=string.find(tempMessage,'%d.*%d.*%d.*%d.*%d.*%d.*%d.*%d.*%d.*%d.*%d.*%d.*')	
				end
				-- print("tempMessage",tempMessage)
				-- print("message",message)
				-- print("msgIndex",msgIndex)
				if msgIndex then
					do return true end
				end
				for k,v in pairs(self.lastMessage) do
					if v==tempMessage then
						do return true end
					end
				end
				-- print("string.len(tempMessage)",string.len(tempMessage))
				if string.len(tempMessage)>40 then
					table.insert(self.lastMessage,tempMessage)
					if SizeOfTable(self.lastMessage)>3 then
						table.remove(self.lastMessage,1)
					end
				end
			end
		end
	end
	print("发出~~~~~")
	return false
end

-- 获取聊天表情的配置 idxRange顺序不要有空
-- sendType 1 普通小尺寸表情，可和其他文字一起发送 2 点了表情直接发送出去，不经过文本框
-- unlockType 1 根据VIP等级解锁 2 根据军装形象解锁
function chatVoApi:getChatLookCfg(rank)
    local cfg = { 
		{idxRange={1,20}, sendType=1, unlockType={1,0}, size=40, touchSize=60, rNum=5},
		{idxRange={21,40}, sendType=1, unlockType={1,1}, size=40, touchSize=60, rNum=5},
		{idxRange={41,60}, sendType=1, unlockType={1,3}, size=40, touchSize=60, rNum=5},
		{idxRange={61,90}, sendType=2, unlockType={2,"i11"}, size=100, touchSize=110, rNum=5},
                -- { vip=5, count=4 },
                -- { vip=7, count=3 },
                -- { vip=9, count=2 },
    }
	return cfg
end

function chatVoApi:checkEmojiUnlockState(emojiIdx, eType)
	local emojiType 
	if emojiIdx then
		emojiType = self:getEmojiType(emojiIdx)
	else
		emojiType = eType
	end
    local cfg = self:getChatLookCfg()
	if cfg[emojiType] and cfg[emojiType].unlockType then
		if cfg[emojiType].unlockType[1] == 1 then
			if playerVoApi:getVipLevel() >= cfg[emojiType].unlockType[2] then
				return true
			end
		elseif cfg[emojiType].unlockType[1] == 2 then
			-- 获取解锁某个表情需要解锁的对应军装形象id
			local needIid = armyUniformVoApi:getLookUnlockNeedIid(emojiIdx)
			if needIid == nil then
				return false
			else
				return armyUniformVoApi:checkImageUnlock(needIid)
			end
		end
	end
	return false
end

function chatVoApi:getEmojiType(idx)
	local cfg = self:getChatLookCfg()
	for k, v in pairs(cfg) do
		if idx >= v.idxRange[1] and idx <= v.idxRange[2] then
			return k
		end
	end
	return 0
end

--前端自己添加跑马灯提示信息
function chatVoApi:addNews(showMsg,loopc)
	if showMsg == nil then
		do return end
	end
	if self.serverNewsTb and type(self.serverNewsTb)=="table" then
		if loopc == nil then
			loopc = 1
		end
		for i=1,loopc do
			table.insert(self.serverNewsTb,showMsg)
		end
		-- 显示新闻
		self:showServerNews()
	end
end

-- 在屏幕最上方显示新闻，跑马灯效果
function chatVoApi:showServerNews()

	if sceneGame==nil then
		do return end
	end
	if self.showServerNewsFlag==true then
		do return end
	end
	local showMsgBg = sceneGame:getChildByTag(90789)
	-- 第一次显示新闻  需要初始化
	if showMsgBg==nil then

		-- 改变标记，正在显示新闻
		self.showServerNewsFlag = true 
		local function nilFunc( ... )
		end
		-- 背景
		showMsgBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(20, 20, 1, 1),nilFunc)
		showMsgBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,42))
		showMsgBg:setAnchorPoint(ccp(0.5,0))
		showMsgBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight))
		showMsgBg:setTag(90789)
		-- showMsgBg:setOpacity(0)
		sceneGame:addChild(showMsgBg,9999)

		-- 喇叭   35*36的尺寸
		local speakerSp = CCSprite:createWithSpriteFrameName("server_news_speaker.png")
		if G_getCurChoseLanguage()=="ar" then
			speakerSp:setPosition(ccp(showMsgBg:getContentSize().width-55,showMsgBg:getContentSize().height/2))
		else
			speakerSp:setPosition(ccp(55,showMsgBg:getContentSize().height/2))
		end
		showMsgBg:addChild(speakerSp)

	    -- 添加遮罩层
	    local clipper=CCClippingNode:create()
	    clipper:setContentSize(showMsgBg:getContentSize())
	    clipper:setAnchorPoint(ccp(0,0))
	    clipper:setPosition(ccp(0,0))
	    clipper:setTag(101)
	    -- 显示区域
	    local stencil = CCSprite:createWithSpriteFrameName("letterBgWrite.png")
	    local scaleX = (showMsgBg:getContentSize().width-speakerSp:getContentSize().width-95)/stencil:getContentSize().width
	    local scaleY = showMsgBg:getContentSize().height/stencil:getContentSize().height
	    stencil:setScaleX(scaleX)
	    stencil:setScaleY(scaleY)
	    stencil:setAnchorPoint(ccp(0,0))
	    if G_getCurChoseLanguage()=="ar" then
		    stencil:setPosition(ccp(50,0))
	    else
	    	stencil:setPosition(ccp(80,0))
	    end
	    clipper:setStencil(stencil) --遮罩
	    showMsgBg:addChild(clipper)

	    -- 新闻字符串
	    local newsStr = ""
	    if self.serverNewsTb and SizeOfTable(self.serverNewsTb)>0 then
	    	newsStr = self.serverNewsTb[1]
	    	table.remove(self.serverNewsTb,1)
	    end
	    if newsStr=="" then
	    	if showMsgBg then
	    		showMsgBg:removeFromParentAndCleanup(true)
	    		showMsgBg = nil
	    	end
	    	self.showServerNewsFlag = false
	    	do return  end
	    end
	    -- 新闻文字label
	    local newsLb = GetTTFLabel(newsStr,27)
	    if G_getCurChoseLanguage()=="ar" then
	    	newsLb:setAnchorPoint(ccp(1,0.5))
    		newsLb:setPosition(ccp(0,showMsgBg:getContentSize().height/2))
    	else
    		newsLb:setAnchorPoint(ccp(0,0.5))
    		newsLb:setPosition(ccp(590,showMsgBg:getContentSize().height/2))
	    end
	    newsLb:setTag(102)
	    newsLb:setColor(G_ColorYellow)
	    clipper:addChild(newsLb)

	    local fadeTime = 0.5

	    local function newsLbAction()
	    	if newsLb==nil then
    			do return end
    		end
			-- 文字需要走过的长度
		    local length = newsLb:getContentSize().width + 510
		    if G_getCurChoseLanguage()=="ar" then
		    	length = length+80
		    end
		    -- 速度
		    local speed = 65
		    -- 需要时间
		    local time = length/speed
		    if G_getCurChoseLanguage()~="ar" then
		    	length = 0-length
		    end
		    -- 文字移动，跑马灯效果
		    local moveBy = CCMoveBy:create(time,ccp(length,0))
		    -- 移动结束，隐藏面板
		    local function hideMsgBg()
		    	local moveTo = CCMoveTo:create(1,ccp(showMsgBg:getPositionX(),G_VisibleSizeHeight))
		    	local function callback()
				    if newsLb then
				    	if G_getCurChoseLanguage()=="ar" then
					    	-- 文字复位
				    		newsLb:setPosition(ccp(0,showMsgBg:getContentSize().height/2))
					    else
					    	-- 文字复位
				    		newsLb:setPosition(ccp(590,showMsgBg:getContentSize().height/2))
				    	end
				    end
				    -- 解除标记，可以显示下一条新闻
		    		self.showServerNewsFlag = false
		    		-- 递归 显示之后的新闻
			    	self:showServerNews()
		    	end
		    	local delayTime = CCDelayTime:create(fadeTime)
		    	local callFunc = CCCallFunc:create(callback) 
		    	local acArr = CCArray:create()
		    	acArr:addObject(moveTo)
		    	acArr:addObject(delayTime)
		    	acArr:addObject(callFunc)
		    	local seq = CCSequence:create(acArr)
		    	showMsgBg:runAction(seq)
		    end
		    local callFunc = CCCallFunc:create(hideMsgBg)
		    local seq = CCSequence:createWithTwoActions(moveBy,callFunc)
		    newsLb:runAction(seq)
		end
		local moveTo = CCMoveTo:create(1,ccp(showMsgBg:getPositionX(),G_VisibleSizeHeight-showMsgBg:getContentSize().height))
		local delayTime = CCDelayTime:create(0.05)
		local showNewsFunc = CCCallFunc:create(newsLbAction)
		local acArr = CCArray:create()
		acArr:addObject(moveTo)
		acArr:addObject(delayTime)
		acArr:addObject(showNewsFunc)
		local seq = CCSequence:create(acArr)
		showMsgBg:runAction(seq)

	else

		
		-- 背景
		showMsgBg = tolua.cast(showMsgBg,"CCSprite")
		if showMsgBg~=nil then
			local clipper = tolua.cast(showMsgBg:getChildByTag(101),"CCClippingNode")
			if clipper~=nil then
				local newsLb = tolua.cast(clipper:getChildByTag(102),"CCLabelTTF")
				if newsLb~=nil then
					-- 新闻字符串
				    local newsStr = ""
				    if self.serverNewsTb and SizeOfTable(self.serverNewsTb)>0 then
				    	-- 改变标记，正在显示新闻
						self.showServerNewsFlag = true
				    	newsStr = self.serverNewsTb[1]
				    	table.remove(self.serverNewsTb,1)

				    	if newsStr=="" then
					    	if showMsgBg then
					    		showMsgBg:removeFromParentAndCleanup(true)
					    		showMsgBg = nil
					    	end
					    	self.showServerNewsFlag = false
					    	do return  end
					    end
				    	-- 更换新闻
				    	newsLb:setString(newsStr)

				    	local fadeTime = 0.5

				    	local function newsLbAction()
				    		if newsLb==nil then
				    			do return end
				    		end
							-- 文字需要走过的长度
						    local length = newsLb:getContentSize().width + 510
						    if G_getCurChoseLanguage()=="ar" then
						    	length = length+80
						    end
						    -- 速度
						    local speed = 65
						    -- 需要时间
						    local time = length/speed
						    if G_getCurChoseLanguage()=="ar" then
						    	newsLb:setAnchorPoint(ccp(1,0.5))
					    		newsLb:setPosition(ccp(0,showMsgBg:getContentSize().height/2))
					    	else
					    		length = -length
					    		newsLb:setAnchorPoint(ccp(0,0.5))
					    		newsLb:setPosition(ccp(590,showMsgBg:getContentSize().height/2))
						    end
						    -- 文字移动，跑马灯效果
						    local moveBy = CCMoveBy:create(time,ccp(length,0))
						    -- 移动结束，隐藏面板
						    local function hideMsgBg()
						    	local moveTo = CCMoveTo:create(1,ccp(showMsgBg:getPositionX(),G_VisibleSizeHeight))
						    	local function callback()
							    	if newsLb then
								    	if G_getCurChoseLanguage()=="ar" then
									    	-- 文字复位
								    		newsLb:setPosition(ccp(0,showMsgBg:getContentSize().height/2))
									    else
									    	-- 文字复位
								    		newsLb:setPosition(ccp(590,showMsgBg:getContentSize().height/2))
								    	end
								    end
						    		-- 解除标记，可以显示下一条新闻
						    		self.showServerNewsFlag = false
						    		-- 递归 显示之后的新闻
							    	self:showServerNews()
						    	end
						    	local delayTime = CCDelayTime:create(fadeTime)
						    	local callFunc = CCCallFunc:create(callback) 
						    	local acArr = CCArray:create()
						    	acArr:addObject(moveTo)
						    	acArr:addObject(delayTime)
						    	acArr:addObject(callFunc)
						    	local seq = CCSequence:create(acArr)
						    	showMsgBg:runAction(seq)
						    end
						    local callFunc = CCCallFunc:create(hideMsgBg)
						    local seq = CCSequence:createWithTwoActions(moveBy,callFunc)
						    newsLb:runAction(seq)
						end
						local moveTo = CCMoveTo:create(1,ccp(showMsgBg:getPositionX(),G_VisibleSizeHeight-showMsgBg:getContentSize().height))
						local delayTime = CCDelayTime:create(0.05)
						local showNewsFunc = CCCallFunc:create(newsLbAction)
						local acArr = CCArray:create()
						acArr:addObject(moveTo)
						acArr:addObject(delayTime)
						acArr:addObject(showNewsFunc)
						local seq = CCSequence:create(acArr)
						showMsgBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-20))
						showMsgBg:runAction(seq)
				    end
				end
			end
		end
	end

end


function chatVoApi:translateFrom(message,languageO,callbackT,hUrl)
	if base.newChatTranslate == 1 then
		local translateMap={en="en",cn="zh-CN",tw="zh-TW",de="de",fr="fr",ru="ru",ko="ko",jp="jp",es="es",nl="nl",ar="ar"}
		local function onTranslate(data,result)
			local sData = G_Json.decode(tostring(data or ""))
			-- G_dayin(sData)
			if sData and sData.data and sData.data.text then
				local targetStr = keyWordCfg:keyWordsReplace(sData.data.text)
				callbackT(targetStr)
			else
				-- 聊天翻译失败处理逻辑
				callbackT(getlocal("translateErrorPrompt",{sData.code}))
			end
		end
		local from = "auto"
		local to = translateMap[G_getCurChoseLanguage()]
		if G_checkIsSameString(from, to) == true then
			callbackT(message)
			do return end
		end
		-- 特殊字符转义 '%%'替换%必须放在最先
		if string.find(message,'%%') ~= nil then
			message = string.gsub(message, '%%', '%%25')
		end
		if string.find(message, '+') ~= nil then
			message = string.gsub(message, '+', '%%2B')
		end
		local params = { src = from, dst = to, plat = "Google", text = message }
		G_sendHttpAsynRequest("http://bigship-ger-in.raygame1.com:8079/api/translate/postForTranslateResult", G_getHttpParamStr(params), onTranslate, 2)
	else
		local translateMap={en="en",cn="zh-CN",tw="zh-TW",thai="th",de="de",nl="nl",fr="fr",ru="ru",it="it",ar="ar",ko="ko",hk="yue",es="es"}
		local function onTranslate(data,result)
			local resultTb = {}
			if(result==0 and data~=nil and data~="")then
				resultTb = data
				callbackT(resultTb)
			elseif hUrl==nil then
				local httpUrl="bigship-ger-war.raygame1.com"
				self:translateFrom(message,languageO,callbackT, httpUrl)
			end
		end
		local from=translateMap[languageO]
		local to=translateMap[G_getCurChoseLanguage()]
        local httpUrl=hUrl or tostring(base.serverIp)
        local zoneid=tostring(base.curZoneID)
		if G_isIOS()==true then
			G_sendHttpAsynRequest("http://bigship-ger-in.raygame1.com/tank-server/google/fanyi2.php?q="..G_urlEncode(message).."&sl=auto".."&tl="..to,"",onTranslate)
		else
			local function callback(fn,data)
	            local ret,sData=base:checkServerData(data)
	            if ret==true then
	            	local str=""
	            	if sData and sData.data and sData.data.message then
	            		str=sData.data.message
	            	end
	            	G_sendHttpAsynRequest("http://bigship-ger-in.raygame1.com/tank-server/google/fanyi2.php?q="..str.."&sl=auto".."&tl="..to.."&isAnd=1","",onTranslate)
	            end
	        end
	        socketHelper:urlEncodeMessege(message,callback)
		end
	end
end

--显示聊天页面，channel：聊天频道，whisperName：如果是私聊的话，是私聊的玩家名称，isCheckForbid：是否检查禁言
function chatVoApi:showChatDialog(layerNum,channel,isWhisper,whisperName,isCheckForbid)
	if omegaTeamVoApi:isOpen() == true then -- 发送欧米伽小队位置信息
		local posInfo = omegaTeamVoApi:getPosInfo()
		local sendFlag = omegaTeamVoApi:getSendFlag()
		if posInfo and sendFlag == false then
			omegaTeamVoApi:sendLoginPosInfo(posInfo)
			omegaTeamVoApi:setSendFlag(true)
		end
	end
	if base.canChat==1 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("chatNew_lb8"),30)
		do return end
	end
	if base.chatNewUI2==1 then
		chatVoApi:showChatDialog2(layerNum,channel,isWhisper,whisperName,isCheckForbid,uid)
	else
		--检测是否被禁言
		if isCheckForbid and isCheckForbid==true and self:canChat(layerNum)==false then
			do return end
		end
		local buildVo=buildingVoApi:getBuildingVoByBtype(15)[1]--军团建筑
	    if base.isAllianceSwitch==1 and buildVo and buildVo.status>=0 then
			tbArr={getlocal("chat_world"),getlocal("chat_alliance"),getlocal("chat_private")}
		else
			tbArr={getlocal("chat_world"),getlocal("chat_private")}
		end
		if channel==nil then
			channel=0
		end
		require "luascript/script/game/scene/gamedialog/chatDialog/chatDialog"
		require "luascript/script/game/scene/gamedialog/chatDialog/chatDialogTab1"
		require "luascript/script/game/scene/gamedialog/chatDialog/chatDialogTab2"
		require "luascript/script/game/scene/gamedialog/chatDialog/chatDialogTab3"
		local td=chatDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("chat"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
		if isWhisper and isWhisper==true and whisperName then
			td:changeReciver(whisperName)
		else
			local isHasAlliance=allianceVoApi:isHasAlliance()
	        if tonumber(channel)==1 then
	        	if isHasAlliance then
	            	td:tabClick(1)
	            end
	        else
				td:tabClick(tonumber(channel))
	        end
		end
	end
end

--显示聊天页面，channel：聊天频道，whisperName：如果是私聊的话，是私聊的玩家名称，isCheckForbid：是否检查禁言
function chatVoApi:showChatDialog2(layerNum,channel,isWhisper,whisperName,isCheckForbid,uid)
	--检测是否被禁言
	if isCheckForbid and isCheckForbid==true and self:canChat(layerNum)==false then
		do return end
	end
	local buildVo=buildingVoApi:getBuildingVoByBtype(15)[1]--军团建筑
    if base.isAllianceSwitch==1 and buildVo and buildVo.status>=0 then
		tbArr={getlocal("chat_world"),getlocal("chat_alliance"),getlocal("chat_private")}
	else
		tbArr={getlocal("chat_world"),getlocal("chat_private")}
	end
	require "luascript/script/game/scene/gamedialog/chatDialogNew/chatDialogNew"
	require "luascript/script/game/scene/gamedialog/chatDialogNew/chatDialogNewTab1"
	require "luascript/script/game/scene/gamedialog/chatDialogNew/chatDialogNewTab2"
	require "luascript/script/game/scene/gamedialog/chatDialogNew/chatDialogNewTab3"
	local td=chatDialogNew:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("chat"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
	if isWhisper and isWhisper==true and whisperName then
		td:changeReciver(whisperName, uid)
	else
		--判断是否有工会
        local isHasAlliance=allianceVoApi:isHasAlliance()
		if channel==nil then
	        local hasNewMsg1=chatVoApi:getNewMsgNum(1)
	        local hasNewMsg2=chatVoApi:getNewMsgNum(2)
	        local hasNewMsg3=chatVoApi:getNewMsgNum(3)
	        if hasNewMsg1>0 then
	            td:tabClick(0)
	        elseif hasNewMsg2>0 then
	            td:tabClick(1)
	        elseif hasNewMsg3>0 then
	            if isHasAlliance then
	                td:tabClick(2)
	            else
	                td:tabClick(1)
	            end
	        else
	            td:tabClick(0)
	        end
	    else
	        if tonumber(channel)==1 then
	        	if isHasAlliance then
	            	td:tabClick(1)
	            end
	        else
				td:tabClick(tonumber(channel))
	        end
		end
	end
end

-- 远洋出征 伟大领袖登陆全服通告
function chatVoApi:oceanExpeditionMasterLogin()
	local message=getlocal("oceanExpedition_master_login",{playerVoApi:getPlayerName()})
    chatVoApi:sendSystemMessage(message)
end

function chatVoApi:cleanChatTab2()
	G_setCache("chatFriendList", "")
end

function chatVoApi:getChatTab2()
	local chatObj={}
	local localStr=G_getCache("chatFriendList") or ""
	print("获取该玩家私聊缓存....", localStr)
	if localStr and localStr~="" then
		allVoTb=G_Json.decode(localStr)
	end
	G_dayin(allVoTb)
	return allVoTb or {}
end

function chatVoApi:getChatTab2List()
	return self.slVoTb
end

function chatVoApi:initChatTab2List()
	-- self:cleanChatTab2()
	require "luascript/script/game/gamemodel/chat/chatVo"
	self.slVoTb={}
	local cacheTb=self:getChatTab2()
	for k,v in pairs(cacheTb) do
		if self.slVoTb[k]==nil then
			self.slVoTb[k]={}
		end
		for k2,v2 in pairs(v) do
			local parmTbStr=G_getCache(tostring(v2))
			if parmTbStr and parmTbStr~="" then
				local parmTb=G_Json.decode(parmTbStr)
				local vo=chatVo:new()
				vo:initChatVo(parmTb)
				table.insert(self.slVoTb[k], vo)
			end
		end

		if SizeOfTable(self.slVoTb[k])<1 then
			self.slVoTb[k]=nil
		end
	end
end

function chatVoApi:addChatTab2(chatVo)
	local cacheTb=self:getChatTab2()
	local senderId=chatVo.sender
	if chatVo.sender==playerVoApi:getUid() then
		senderId=chatVo.reciver
	end
	local keyStr="u"..senderId
	if cacheTb[keyStr]==nil then
		cacheTb[keyStr]={}
	end
	print("添加一个私聊", chatVo.senderName, chatVo.sender, chatVo.reciverName, chatVo.reciver, keyStr)
	
	local cacheKey=playerVoApi:getUid()..senderId..chatVo.time
	local isHas=false
	-- 查找是否重复
	for k,v in pairs(cacheTb[keyStr]) do
		if v==cacheKey then
			isHas=true
		end
	end

	-- 按发送人id+发送时间为key，单独存起来
	if isHas==false then
		table.insert(cacheTb[keyStr], cacheKey)
		if #cacheTb[keyStr]>10 then
			table.remove(cacheTb[keyStr], 1, 1)
		end
		local cjson=G_Json.encode(cacheTb)
		G_setCache("chatFriendList", cjson)
		local tb=chatVo:getParams()
		local cjson2=G_Json.encode(tb)
		G_setCache(cacheKey, cjson2)

		if self.slVoTb[keyStr]==nil then
			self.slVoTb[keyStr]={}
		end
		chatVo.isNew=true
		table.insert(self.slVoTb[keyStr], chatVo)

	end
end
--检测某一频道是否存在福袋
function chatVoApi:checkHaveLuckBag(channel,luckback)
	local function callback(list)
		if luckback then
			luckback(list)
		end
	end
	chatVoApi:getLuckBagList(channel, 1 ,5, callback)	
end

function chatVoApi:getLuckBagList(channel, idx ,listcount, callback)
	local luckbagList = nil 
	local function showInfoFun(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.zsfd.fudaiList then
            luckbagList = sData.data.zsfd.fudaiList
			if callback then
				callback(luckbagList)
			end
        end
    end
    socketHelper:zsfd_openList(channel, idx, listcount, showInfoFun)
end
--福袋点击事件
function chatVoApi:clickLuckBag(param, channel, layerNum, dialog , idx)
	local params = param
	local msgBg = dialog:getMsgLuckybg()[idx]
	if base.serverTime >= params.fudaiTs then
		local  vo = acZsfdVoApi:getAcVo()
		if vo and vo.version == 2 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_guoqi_v2"),30)
		elseif vo and vo.version == 3 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_guoqi_v3"),30)
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_guoqi"),30)
		end
		do return end
	end
	local fudaiId = params.fudai
	local function callback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data.zsfd then
			acZsfdVoApi:updateData(sData.data.zsfd)
			if sData.data.zsfd.rewards then
				FormatItem2(sData.data.zsfd.rewards, true, true)
			end
			local bagStatus = acZsfdVoApi:getFudaiInformation(fudaiId)
           	if bagStatus  == nil then 
                acZsfdVoApi:setFudaiInformation(fudaiId, 1)
                local function callrefresh()
					if dialog and dialog.refreshluckybag then
						dialog:refreshluckybag()
						eventDispatcher:dispatchEvent("chatDialog.refreshFudai")
					end
    
                    if sData.data.fudaiInfo then
						smallDialog:showLuckyBagDetailDialog(layerNum+1,sData.data.fudaiInfo)
					end
            	end
				if tolua.cast(msgBg, "CCSprite") == nil then
					return
				end
				if msgBg ~= nil  then
                	local callFunc=CCCallFunc:create(callrefresh)
               		local bagbg = G_addSp(msgBg, ccp(msgBg:getContentSize().width / 2 + 3, msgBg:getContentSize().height / 2 + 23), "ac_zsfd_open_bg.png", {anchorCcp=ccp(0.5,0.5), opacity=0, childNum = 10})
                	local bagtop = G_addSp(msgBg, ccp(msgBg:getContentSize().width / 2 +3, msgBg:getContentSize().height/ 2 - 40), "ac_zsfd_open_top.png", {anchorCcp=ccp(0.5,0), opacity=0, childNum = 10})
                	local spawn1 = G_getActionSpawn({CCFadeOut:create(0.2), CCMoveTo:create(0.1, ccp(msgBg:getContentSize().width / 2 +3, msgBg:getContentSize().height/ 2 - 80))})
                	bagtop:runAction(G_getActionSequence({CCDelayTime:create(0.15), CCFadeIn:create(0.1), spawn1, CCDelayTime:create(0.15),callFunc}))
                	bagbg:runAction(G_getActionSequence({CCDelayTime:create(0.15),CCFadeIn:create(0.1),CCDelayTime:create(0.2), CCFadeOut:create(0.1)}))
                	G_addOneEff(msgBg, ccp(msgBg:getContentSize().width / 2, msgBg:getContentSize().height / 2 + 35), 15, "ac_zsfd_open_", {startIdx = 0,isOne = true,delay = 0.08, scale = 2.5, childNum=10,blendInfo={GL_SRC_ALPHA,GL_ONE}})
				end
            else
                acZsfdVoApi:setFudaiInformation(fudaiId, 1)
				if dialog and dialog.refreshluckybag then
					dialog:refreshluckybag()
				end

            	if sData.data.fudaiInfo then
					smallDialog:showLuckyBagDetailDialog(layerNum+1,sData.data.fudaiInfo)
				end
        	end
		end
	end	
	local cfg
	if acZsfdVoApi then
		local vo = acZsfdVoApi:getAcVo()
		if vo ~= nil and activityVoApi:isStart(vo)==true then
			cfg = vo.acCfg
		end
	end
	if cfg ~= nil then
		if playerVoApi:getPlayerLevel() >= cfg.levelLimit then
			socketHelper:zsfd_reciveLuckBag(channel, fudaiId, callback)
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_dengji",{cfg.levelBag}),30)
			do return end
		end
	else
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_jieshu"),30)
	end
end

