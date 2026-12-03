chatDialogTab2={}

function chatDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.tableCell1={}
    self.layerNum=nil
	self.selectedTabIndex=0
	self.chatDialog=nil
	self.cellBgTab={}
    self.isFirst=true
    self.waitTransCount=0
    self.waitTipTb = {}--等待服务器确认发出的图标
    self.eventListener = nil
    return nc
end

function chatDialogTab2:init(layerNum,selectedTabIndex,chatDialog)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.selectedTabIndex=selectedTabIndex
	self.chatDialog=chatDialog

	local function eventListener(event,rType)
		print("refreshUI: ", rType,self.selectedTabIndex + 1)
		if rType == self.selectedTabIndex + 1 and self.tv and self.tv:getIsScrolled()==false then--rType  刷新类型
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
        end
    end
    self.eventListener=eventListener
    eventDispatcher:addEventListener("chatDialog.refreshUI",eventListener)

    self:initTableView()
    
    return self.bgLayer
end

--设置对话框里的tableView
function chatDialogTab2:initTableView()
    local function callBack(...)
    	if base.chatNewUI == 1 then
    		return self:eventHandlerNew(...)
    	else
	       return self:eventHandler(...)
	    end
    end
	local hSpace=65
    local hd= LuaEventHandler:createHandler(callBack)
 self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-15,self.bgLayer:getContentSize().height-248-hSpace),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,88+hSpace))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function chatDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local msgNum=chatVoApi:getChatNum(self.selectedTabIndex+1)
		if msgNum<=0 then
			do return end
		end
		return msgNum
	elseif fn=="tableCellSizeForIndex" then
		local chatVo=chatVoApi:getChatVo(idx+1,self.selectedTabIndex+1)
		if chatVo==nil then
			do return end
		end
		local msgData=chatVo.msgData
		local height=msgData.height
		tmpSize=CCSizeMake(600,height+20)
		if(base.ifChatTransOpen==1 and chatVo.translateContent and chatVo.params.language~=G_getCurChoseLanguage())then
			tmpSize=CCSizeMake(600,height + 60)
		end
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local msgNum=chatVoApi:getChatNum(self.selectedTabIndex+1)
		if msgNum<=0 then
			do return end
		end
		local chatVo=chatVoApi:getChatVo(idx+1,self.selectedTabIndex+1)
		if chatVo==nil then
			do return end
		end
		local msgData=chatVo.msgData
		local type=chatVo.type
		local content=chatVo.content
		if chatVo.showTranslate==true and chatVo.nativeLanguage  then
			content=chatVo.nativeLanguage
		end
		--[[if(chatVo.showTranslate==true and chatVo.translateContent and chatVo.translateContent[G_getCurChoseLanguage()])then
			content=chatVo.translateContent[G_getCurChoseLanguage()]
		end-]]
		--local showMsg=msgData.message
		local params=chatVo.params
		--local width=tonumber(msgData.width)
		--local height=tonumber(msgData.rows)*35
		if type==nil then
			do return end
		end
		
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local vip=0
		if params and params.vip then
			vip=params.vip or 0
		end
		
		local wSpace=5
		local hSpace=20
		if(base.ifChatTransOpen==1 and chatVo.translateContent and chatVo.params.language~=G_getCurChoseLanguage())then
			hSpace=60
		end
		local width=msgData.width
		local height=msgData.height
		
		local typeStr,color,icon=chatVoApi:getTypeStr(chatVo.subType,vip)	
		-- local typeLabel=GetTTFLabel(typeStr,28)
		-- typeLabel:setAnchorPoint(ccp(0,1))
		-- cell:addChild(typeLabel,3)
		-- typeLabel:setColor(color)
		-- --height=height-typeLabel:getContentSize().height/2
		-- typeLabel:setPosition(ccp(wSpace,height+hSpace))
		-- typeLabel:setVisible(false)
		local typeWidth=80--55
		local typeSp
		--类型图标
		local spSize=36
		local spaceX=10
		local topSpace = 20--名称最上面预留的空隙
		if params.pic ~= nil and params.pic ~= "" then
			local pic = params.pic
	        if chatVo.sender==playerVoApi:getUid() then
	            pic = playerVoApi:getPic()
			end
			typeSp = playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
			spSize = 70
		end
		if typeSp == nil then
			typeSp = CCSprite:createWithSpriteFrameName(icon)
		end
		local typeScale=spSize/typeSp:getContentSize().width
		-- typeWidth = wSpace+typeSp:getContentSize().width*typeScale+spaceX
		typeSp:setAnchorPoint(ccp(0.5,0.5))
		typeSp:setPosition(ccp(typeWidth/2,height+hSpace-typeSp:getContentSize().height/2*typeScale-topSpace))
		cell:addChild(typeSp,3)
		typeSp:setScale(typeScale)

		local timeStr=G_chatTime(chatVo.time,true)
		timeLabel=GetTTFLabel(timeStr,24)
		timeLabel:setAnchorPoint(ccp(1,1))
		timeLabel:setPosition(ccp(590,height+hSpace-1-topSpace))
		cell:addChild(timeLabel,3)
		timeLabel:setColor(ccc3(132, 181, 212))
		
		local messageLabel
		local msgX=0
		local msgY=-1
		
		local rect = CCRect(0, 0, 50, 50)
		local capInSet = CCRect(20, 20, 10, 10)
		local senderLabel
		if type<=3 and chatVo.contentType~=3 then
			local function cellClick1(hd,fn,idx)
				if self.tv:getIsScrolled()==true then
					do return end
				end
				base:setWait()
				if self.cellBgTab and self.cellBgTab[idx] then
					local function touchCallback()
						if params.brType then
							if params.brType == 12 and params.report and SizeOfTable(params.report) > 0 then--异元战场没有战报数据的点击没效果
								self:cellClick(idx,params.brType)
							elseif params.brType ~= 12 then
								self:cellClick(idx,params.brType)
							end
						elseif params.serverWarTeam==1 then
							self:cellClick(idx,6)
						elseif params.isExpedition==true then
							self:cellClick(idx,5)
						elseif params.isAllianceWar==true then
							self:cellClick(idx,3)
						elseif params.report~=nil then
							self:cellClick(idx,2)
						else
						    self:cellClick(idx,1)
						end
						base:cancleWait()
					end
					local fadeIn=CCFadeIn:create(0.2)
				    --local delay=CCDelayTime:create(2)
				    local fadeOut=CCFadeOut:create(0.2)
					local callFunc=CCCallFuncN:create(touchCallback)
				    local acArr=CCArray:create()
				    acArr:addObject(fadeIn)
				    --acArr:addObject(delay)
				    acArr:addObject(fadeOut)
				    acArr:addObject(callFunc)
				    local seq=CCSequence:create(acArr)
					self.cellBgTab[idx]:runAction(seq)
				end
			end
			local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",capInSet,cellClick1)
			backSprie:ignoreAnchorPointForPosition(false);
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setTag(chatVo.index)
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:setPosition(ccp(2,0))
			cell:addChild(backSprie,1)
			backSprie:setContentSize(CCSizeMake(596,height+hSpace))
			backSprie:setOpacity(0)
			table.insert(self.cellBgTab,chatVo.index,backSprie)
		
			local function showPlayerInfoHandler(hd,fn,idx)
				if self.tv:getIsScrolled()==true then
					do return end
				end
				base:setWait()
				if self.cellBgTab and self.cellBgTab[idx] then
					local function touchCallback()
						self:cellClick(idx,1)
						base:cancleWait()
					end
					local fadeIn=CCFadeIn:create(0.2)
				    --local delay=CCDelayTime:create(2)
				    local fadeOut=CCFadeOut:create(0.2)
					local callFunc=CCCallFuncN:create(touchCallback)
				    local acArr=CCArray:create()
				    acArr:addObject(fadeIn)
				    --acArr:addObject(delay)
				    acArr:addObject(fadeOut)
				    acArr:addObject(callFunc)
				    local seq=CCSequence:create(acArr)
					self.cellBgTab[idx]:runAction(seq)
				end
			end

			if chatVo.sender and chatVo.senderName then	--普通聊天和战报
				--军团名称
				-- if G_chatAllianceName==true then
				-- 	local allianceName=params.allianceName
				-- 	if allianceName and allianceName~="" and allianceName~="nil" and self.selectedTabIndex~=2 then
				-- 		allianceNameLabel=GetTTFLabel(allianceName,26)
				-- 		allianceNameLabel:setAnchorPoint(ccp(1,1))
				-- 		allianceNameLabel:setPosition(ccp(590-timeLabel:getContentSize().width-10,height+hSpace-4))
				-- 		cell:addChild(allianceNameLabel,3)
				-- 		allianceNameLabel:setColor(G_ColorGreen)

				-- 		local function touch()

				-- 		end
				-- 		local allianceNameSp = LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",capInSet,touch)
				-- 		allianceNameSp:ignoreAnchorPointForPosition(false)
				-- 		allianceNameSp:setAnchorPoint(ccp(1,1))
				-- 		--allianceNameSp:setTag(chatVo.index)
				-- 		allianceNameSp:setIsSallow(false)
				-- 		allianceNameSp:setTouchPriority(-(self.layerNum-1)*20-2)
				-- 		allianceNameSp:setPosition(ccp(590-timeLabel:getContentSize().width-10+5,height+hSpace-4+2))
				-- 		cell:addChild(allianceNameSp,2)
				-- 		allianceNameSp:setContentSize(CCSizeMake(allianceNameLabel:getContentSize().width+10,allianceNameLabel:getContentSize().height+4))
				-- 	end
				-- end

				
				
				-- local nameLabel=GetTTFLabel(nameStr,28)
				local nameBgSp = LuaCCSprite:createWithSpriteFrameName("chatNameBg.png",showPlayerInfoHandler)
				nameBgSp:ignoreAnchorPointForPosition(false)
				nameBgSp:setAnchorPoint(ccp(0,1))
				nameBgSp:setTag(chatVo.index)
				nameBgSp:setIsSallow(true)
				nameBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
				nameBgSp:setPosition(ccp(typeWidth,height+hSpace-topSpace))
				cell:addChild(nameBgSp,2)
				-- nameBgSp:setContentSize(CCSizeMake(nameLabel:getContentSize().width+wSpace+spSize+spaceX,nameLabel:getContentSize().height))
				-- nameBgSp:setOpacity(0)
				local nameStr=chatVoApi:getNameStr(type,chatVo.subType,chatVo.senderName,chatVo.reciverName,chatVo.sender,chatVo.reciver)
				senderLabel=GetTTFLabel(nameStr,G_t4)
				senderLabel:setAnchorPoint(ccp(0,0.5))
				senderLabel:setPosition(ccp(10,nameBgSp:getContentSize().height/2))
				nameBgSp:addChild(senderLabel)
				senderLabel:setColor(color)
				-- senderLabel:setColor(G_subTitleColor)

				--军衔
				local rankSp=nil
				local spScale=0.6
				local showRank=chatVoApi:isShowRank(params.rank)
				if showRank==true then
					local pic=playerVoApi:getRankIconName(params.rank)
					if pic then
						rankSp=CCSprite:createWithSpriteFrameName(pic)
						if rankSp then
			                rankSp:setScale(spScale)
			                rankSp:setPosition(typeWidth+10+senderLabel:getContentSize().width+20+rankSp:getContentSize().width/2*spScale,height+hSpace-topSpace-nameBgSp:getContentSize().height/2)
			                cell:addChild(rankSp,2)
			            end
		            end
				end

				--vip
				local vipIcon=nil
				if vip and vip~=0 and (G_curPlatName()~="0" and G_curPlatName()~="9007001" and G_curPlatName()~="9007002" and G_curPlatName()~="9007012" and G_curPlatName()~="9007006" and G_curPlatName()~="9007008" and G_curPlatName()~="9007010" and G_curPlatName()~="9007013" and G_curPlatName()~="9007015" and G_curPlatName()~="9007017" and G_curPlatName()~="9007019" and G_curPlatName()~="9007021" and G_curPlatName()~="9007023") then
                    vipIcon = CCSprite:createWithSpriteFrameName("chatVip"..vip..".png")
                    vipIcon:setAnchorPoint(ccp(0,0))
                    local scale=1
                    vipIcon:setScale(scale)
                    vipIcon:setPosition(wSpace,height+hSpace-typeSp:getContentSize().height*typeScale-topSpace)
                    cell:addChild(vipIcon,3)
				end

				--跨服战排名前3名称号图标
				local wrIcon=nil
				local iconScale=0.5
				local serverWarRank=params.wr or 0
				local startTime=params.st or 0
				if serverWarRank and serverWarRank>0 and startTime and startTime>0 and serverWarPersonalVoApi then
					local icon,sType=serverWarPersonalVoApi:getRankIcon(serverWarRank,startTime)
					if icon and (sType==1 or sType==2) then
						if sType==1 then
							wrIcon=CCSprite:createWithSpriteFrameName(icon)
						elseif sType==2 then
							wrIcon=GraySprite:createWithSpriteFrameName(icon)
						end
						if wrIcon then
							local iconWidth=typeWidth+10+senderLabel:getContentSize().width+20+wrIcon:getContentSize().width/2*spScale+10
							if rankSp then
								iconWidth=iconWidth+rankSp:getContentSize().width*spScale
							end
							-- if vipIcon then
							-- 	iconWidth=iconWidth+vipIcon:getContentSize().width
							-- end
			                -- wrIcon:setScale(iconScale)
			                wrIcon:setPosition(iconWidth,height+hSpace-2-nameLabel:getContentSize().height/2)
			                cell:addChild(wrIcon,2)
			            end
		            end
				end
			end
			if chatVo.contentType==1 and base.ifChatTransOpen==1 then
				local switchLb
				if chatVo.showTranslate==true then
					switchLb=GetTTFLabel("["..getlocal("translate_origin").."]",16)
				else
					switchLb=GetTTFLabel(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}),16)
				end
				switchLb:setTag(823)
				-- switchLb:setColor(G_ColorGreen)
				switchLb:setColor(ccc3(0,219,160))
				switchLb:setAnchorPoint(ccp(1,0.5))
				local transBtn,transIcon
				local function translateCallback(tData,isNoReq)
					print("translateData...",tData,isNoReq)
					if tData==nil then
						do return end
					end

					if isNoReq~=true then

						if chatVo.nativeLanguage==nil then
							chatVo.nativeLanguage=tData
							chatVo.showTranslate=true
							--[[
							local messageLabelT=GetTTFLabelWrap(tData,self.textSize,CCSizeMake(width-40, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
							local heightT=messageLabelT:getContentSize().height


							if (heightT+80)>msgData.height then
								chatVo.msgData.height=heightT+80
							end 
							--]]

							self.waitTransCount= self.waitTransCount-1

							if self.waitTransCount<=0 then
								self.waitTransCount=0 

								local recordPoint = self.tv:getRecordPoint()
					            self.tv:reloadData()
					            self.tv:recoverToRecordPoint(recordPoint)
							end


						end

						do return end
					end
				   local function onTranslate(hd,fn,tag)
						if chatVo.showTranslate==true then
							chatVo.showTranslate=false
						else
							chatVo.showTranslate=true
						end
						if(switchLb)then
							if(chatVo.showTranslate==true)then
								switchLb:setString("["..getlocal("translate_origin").."]")
							else
								switchLb:setString(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}))
							end
							if(transBtn)then
								transBtn:setContentSize(CCSizeMake(switchLb:getContentSize().width + 40,40))
								switchLb:setPosition(transBtn:getContentSize().width - 5,20)
								local tag = 1
								if transIcon then
									tag = transIcon:getTag()
									transIcon:removeFromParentAndCleanup(true)
									transIcon = nil
								end
								if tag == 1 then
									tag = 2 
								else
									tag = 1
								end
								transIcon = CCSprite:createWithSpriteFrameName("translateBtn"..tag..".png")
								transIcon:setAnchorPoint(ccp(0,0.5))
								transIcon:setPosition(0,20)
								transIcon:setTag(tag)
								transBtn:addChild(transIcon)
							end
						end
						local content=chatVo.content
						if chatVo.showTranslate==true and chatVo.nativeLanguage then
							content=chatVo.nativeLanguage
						end
						local msgFont=nil
						--处理ios表情在安卓不显示问题
						if G_isIOS()==false then
							if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
								width=width+10
							end
							if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
								local tmpTb={}
								tmpTb["action"]="EmojiConv"
								tmpTb["parms"]={}
								tmpTb["parms"]["str"]=content
								local cjson=G_Json.encode(tmpTb)
								content=G_accessCPlusFunction(cjson)
							end
						end
						if(messageLabel)then
							if G_isShowChatLook() and chatVo.contentType and chatVo.contentType==1 and string.find(content,"#")~=nil then
					            messageLabel:setString(G_formatChatMsgForChatLook(content,color))
	                        else
								messageLabel:setString(content)
							end
						end
					end
					transBtn=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),onTranslate)
					transBtn:setTag(chatVo.index)
					transBtn:setContentSize(CCSizeMake(switchLb:getContentSize().width + 40,40))
					transBtn:setTouchPriority(-(self.layerNum-1)*20-3)
					transBtn:setAnchorPoint(ccp(1,0.5))
					transBtn:setOpacity(0)
					local px,py = timeLabel:getPosition()
					transBtn:setPosition(px - timeLabel:getContentSize().width,py)
					cell:addChild(transBtn,5)

					switchLb:setAnchorPoint(ccp(1,0.5))
					switchLb:setPosition(transBtn:getContentSize().width - 5,20)
					transBtn:addChild(switchLb)
	                

					transIcon = CCSprite:createWithSpriteFrameName("translateBtn1.png")
					transIcon:setAnchorPoint(ccp(0,0.5))
					transIcon:setPosition(0,20)
					transBtn:addChild(transIcon)
					transIcon:setTag(1)

				end
					
				if chatVo.nativeLanguage==nil then
					
					self.waitTransCount= self.waitTransCount+1
					chatVoApi:translateFrom(content,chatVo.params.language,translateCallback)
				else
					translateCallback(chatVo.nativeLanguage,true)
				end
			end
		else	--系统公告
			local noticeLabel=GetTTFLabel(typeStr,G_t4)
			noticeLabel:setAnchorPoint(ccp(0,1))
			noticeLabel:setPosition(ccp(typeWidth+wSpace,height+hSpace-2))
			cell:addChild(noticeLabel,3)
			-- noticeLabel:setColor(color)
		end
		local msgFont=nil
		--处理ios表情在安卓不显示问题
		if G_isIOS()==false then
			if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
				width=width+10
			end
			if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
				local tmpTb={}
				tmpTb["action"]="EmojiConv"
				tmpTb["parms"]={}
				tmpTb["parms"]["str"]=content
				local cjson=G_Json.encode(tmpTb)
				content=G_accessCPlusFunction(cjson)
				msgFont=G_EmojiFontSrc
			end
		end
        --[[
		messageLabel=GetTTFLabelWrap(content,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
		msgX=msgX+typeWidth+wSpace
		msgY=msgY+messageLabel:getContentSize().height+hSpace

		messageLabel:setPosition(ccp(msgX,msgY))
		messageLabel:setAnchorPoint(ccp(0,1))
		cell:addChild(messageLabel,2)
        ]]
        local isTTFLabel = false
        if G_isShowChatLook() and chatVo.contentType and chatVo.contentType==1 and string.find(content,"#")~=nil then
            messageLabel=LuaRichText:create()
            messageLabel:setTextWidth(width)
            messageLabel:setString(G_formatChatMsgForChatLook(content,color))
            msgY=msgY+messageLabel:getRichTextHeight()+hSpace
        else
            messageLabel=GetTTFLabelWrap(content,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
            msgY=msgY+messageLabel:getContentSize().height+hSpace
            isTTFLabel = true
        end
        msgX=msgX+typeWidth+wSpace

        messageLabel:setPosition(ccp(msgX,msgY))
        messageLabel:setAnchorPoint(ccp(0,1))
        cell:addChild(messageLabel,2)

		--local msgColor=msgData.color
		--messageLabel:setColor(msgColor)
		if chatVo.contentType and chatVo.contentType==2 then --战报
			messageLabel:setColor(G_ColorYellow)
		else
            if G_isShowChatLook()==false or isTTFLabel==true then
                messageLabel:setColor(color)
            end
		end

        local lineSp = CCSprite:createWithSpriteFrameName("chatLine.png")
        lineSp:setAnchorPoint(ccp(0.5,0))
        lineSp:setPosition(300,0)
        lineSp:setScaleY(2)
        lineSp:setScaleX(580/lineSp:getContentSize().width)
        cell:addChild(lineSp)
        return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function chatDialogTab2:eventHandlerNew(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local msgNum=chatVoApi:getChatNum(self.selectedTabIndex+1)
		if msgNum<=0 then
			do return end
		end
		return msgNum
	elseif fn=="tableCellSizeForIndex" then
		local chatVo=chatVoApi:getChatVo(idx+1,self.selectedTabIndex+1)
		if chatVo==nil then
			do return end
		end
		local msgData=chatVo.msgData
		local height=msgData.height
		if chatVo.contentType ==  3 then
            tmpSize=CCSizeMake(G_VisibleSizeWidth-20,height+10+10+45)
        else
			tmpSize=CCSizeMake(G_VisibleSizeWidth-20,height+10+32+45)--10聊天内容框下面预留的空隙,32时间文字所占高度,45名称最上面预留的空隙
		end
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local msgNum=chatVoApi:getChatNum(self.selectedTabIndex+1)
		if msgNum<=0 then
			do return end
		end
		local chatVo=chatVoApi:getChatVo(idx+1,self.selectedTabIndex+1)
		if chatVo==nil then
			do return end
		end
		local msgData=chatVo.msgData
		local type=chatVo.type
		local content=chatVo.content
		if chatVo.showTranslate==false and chatVo.nativeLanguage  then
			content=chatVo.nativeLanguage
		end
		-- if(chatVo.showTranslate==true and chatVo.translateContent and chatVo.translateContent[G_getCurChoseLanguage()])then
  --           if chatVo.sender==playerVoApi:getUid() and chatVo.params.language==G_getCurChoseLanguage() then
  --           else
  --               content=chatVo.translateContent[G_getCurChoseLanguage()]
  --           end

		-- end
		local params=chatVo.params
		if type==nil then
			do return end
		end
		
		local cell=CCTableViewCell:new()
		cell:autorelease()
        
		local vip=0
		if params and params.vip then
			vip=params.vip or 0
		end
		
		--军团职位
		local allianceRole
		if chatVo.subType == 3 and params and params.allianceRole then
			allianceRole = tonumber(params.allianceRole)
		end

		local isUserSelf = false -- 是否是当前玩家发送的消息
        if chatVo.sender == playerVoApi:getUid() then
            isUserSelf = true
        end

		local wSpace=5
		
		local width=msgData.width
		local height=msgData.height

		local isGm = false
		if GM_UidCfg and chatVo.sender and GM_UidCfg[chatVo.sender] == 1  then
		    isGm = true
		end
		
		local typeStr,color,icon=chatVoApi:getTypeStr(chatVo.subType,vip,isGm)
        
        local cellW = G_VisibleSizeWidth-40
		local typeWidth=110--类型图标所占宽度
		local spSize=90--类型图标的尺寸
		local bottomSpace = 10--聊天内容框下面预留的空隙
		local timeSpace = 32--时间文字所占高度
		local arrowW = 17 -- 聊天框上小箭头的宽度
		local photoBoxAdd
		
		--如果需要玩家本人的头像信息永远显示成当前的
        if isUserSelf then
        	photoBoxAdd = playerVoApi:getPicOther()
        elseif params.pic2 then
            photoBoxAdd = params.pic2
        end

        local typeSp
        if params.pic ~= nil and params.pic ~= "" then
			local pic = params.pic
	        if isUserSelf then
	            pic = playerVoApi:getPic()
			end
			-- typeSp = playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
			typeSp = playerVoApi:getPlayerPhotoSpGroup(pic,photoBoxAdd,nil,nil,chatVo.sender,nil)
		end
		if typeSp == nil then
			typeSp = CCSprite:createWithSpriteFrameName(icon)
		end
		local typeScale=spSize/typeSp:getContentSize().width
		typeSp:setAnchorPoint(ccp(0.5,1))
        typeSp:setScale(typeScale)
        
        

        
        -- 时间
		local timeStr=G_chatTime(chatVo.time,true)
		if params and params.noTrans == true then
			timeStr = ""
		end
		local timeLabel=GetTTFLabel(timeStr,18)
		timeLabel:setAnchorPoint(ccp(1,0.5))
		cell:addChild(timeLabel,4)
		-- timeLabel:setColor(color)
		timeLabel:setColor(ccc3(132, 181, 212))
		-- timeLabel:setColor(ccc3(177, 223, 255))
		
		local topSpace,cellTotalH,msgBg,bgW,bgH,messageLabel
		
		local rect = CCRect(0, 0, 50, 50)
		local capInSet = CCRect(20, 20, 10, 10)
		local senderLabel
		local addlbx,addlby,addy=0,0,0
		local timeLbX = 0--时间显示在原来的基础上左移位置
		if type<=3 and chatVo.contentType~=3 then
			topSpace = 45--名称预留的空隙（上面的空隙10 + 名字文字的大小 + 名字与框间距）
			cellTotalH = height+bottomSpace+timeSpace+topSpace
			
            
            local typeSpY = cellTotalH - bottomSpace
			cell:addChild(typeSp,3)
			if isUserSelf then
				typeSp:setPosition(cellW-typeWidth/2,typeSpY)
			else
				typeSp:setPosition(typeWidth/2,typeSpY)
			end

			-- 信息背景条
	        local bgImage
	        if isUserSelf then
	        	bgImage = "chatMsgBgr.png"
	        else
	        	bgImage = "chatMsgBgl.png"
	        end
	        local bubbleCfg
	        if photoBoxAdd and photoBoxAdd ~= "" then
				-- local posTb = {ccp(typeSp:getPositionX(),typeSp:getPositionY() - typeSp:getContentSize().height * typeScale * 0.5),ccp(typeSp:getPositionX() - typeSp:getContentSize().width * typeScale * 0.5,typeSp:getPositionY())}
				-- playerVoApi:createPhotoOthers(photoBoxAdd,posTb,spSize,4,cell)
				if photoBoxAdd[3] then
					bubbleCfg = playerVoApi:getPhotoCfgById(photoBoxAdd[3])
					if bubbleCfg and bubbleCfg.icon and bubbleCfg.icon ~= "" then
	                    if isUserSelf then
				        	bgImage = string.gsub(bubbleCfg.icon,"l.png","r.png")
				        else
				        	bgImage = bubbleCfg.icon
				        end
				    end
                end
			end

			local function msgBgClick(...)
				
			end
			msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(55, 30, 1, 1),msgBgClick)
			bgW = width + arrowW + 20
			bgH = cellTotalH - bottomSpace - topSpace

			
			if isUserSelf then
	            timeLabel:setPosition(ccp(cellW-typeWidth - 10 - arrowW,bottomSpace+timeSpace/2))
			else
				timeLabel:setPosition(ccp(typeWidth + bgW - 10,bottomSpace+timeSpace/2))
			end

        	if bubbleCfg and bubbleCfg.id and (bubbleCfg.id == "e7" or bubbleCfg.id == "e8" or bubbleCfg.id == "e10") then
	        	if bubbleCfg.id == "e7" then
					bgW=bgW+25
					addy=13
					if isUserSelf then
						addlbx=25
					else
						timeLbX=-10
					end
				elseif bubbleCfg.id == "e8" then
					bgW=bgW+23
					addy=8
					if isUserSelf then
						addlbx=23
					else
						timeLbX=-12
					end
				else
					bgW=bgW+13--横向多出13
					addlby=-12--上部高出12
					if isUserSelf then
						addlbx=13--横向多出13
					else
						timeLbX=15--横向下边内部多出15
					end
				end
			end
			if timeLbX > 0 then
				timeLabel:setPositionX(timeLabel:getPositionX()-timeLbX)
			end

			msgBg:setContentSize(CCSizeMake(bgW,bgH))		

			if isUserSelf then
			    msgBg:setAnchorPoint(ccp(1,0.5))
			    msgBg:setPosition(ccp(cellW - typeWidth+1,bottomSpace+msgBg:getContentSize().height/2-addy))
			else
			    msgBg:setAnchorPoint(ccp(0,0.5))
			    msgBg:setPosition(ccp(typeWidth-1,bottomSpace+msgBg:getContentSize().height/2-addy))
			end
	        cell:addChild(msgBg,2)

			local function cellClick1(hd,fn,idx)
				if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
				if self.tv:getIsScrolled()==true then
					do return end
				end
				base:setWait()
				if self.cellBgTab and self.cellBgTab[idx] then
					local function touchCallback()
						if params.brType then
							if params.brType == 12 and params.report and SizeOfTable(params.report) > 0 then--异元战场没有战报数据的点击没效果
								self:cellClick(idx,params.brType)
							elseif params.brType ~= 12 then
								self:cellClick(idx,params.brType)
							end
						elseif params.serverWarTeam==1 then
							self:cellClick(idx,6)
						elseif params.isExpedition==true then
							self:cellClick(idx,5)
						elseif params.isAllianceWar==true then
							self:cellClick(idx,3)
						elseif params.report~=nil or params.reportId~=nil then
							self:cellClick(idx,2)
						else
						    self:cellClick(idx,1)
						end
						base:cancleWait()
					end
					local fadeIn=CCFadeIn:create(0.2)
				    --local delay=CCDelayTime:create(2)
				    local fadeOut=CCFadeOut:create(0.2)
					local callFunc=CCCallFuncN:create(touchCallback)
				    local acArr=CCArray:create()
				    acArr:addObject(fadeIn)
				    --acArr:addObject(delay)
				    acArr:addObject(fadeOut)
				    acArr:addObject(callFunc)
				    local seq=CCSequence:create(acArr)
					self.cellBgTab[idx]:runAction(seq)
				end
			end
			local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",capInSet,cellClick1)
			backSprie:ignoreAnchorPointForPosition(false);
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setTag(chatVo.index)
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:setPosition(ccp(0,0))
			cell:addChild(backSprie,1)
			backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,cellTotalH))
			backSprie:setOpacity(0)
			table.insert(self.cellBgTab,chatVo.index,backSprie)
		
			local function showPlayerInfoHandler(hd,fn,idx)
				if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
				if self.tv:getIsScrolled()==true then
					do return end
				end
				base:setWait()
				if self.cellBgTab and self.cellBgTab[idx] then
					local function touchCallback()
						self:cellClick(idx,1)
						base:cancleWait()
					end
					local fadeIn=CCFadeIn:create(0.2)
				    --local delay=CCDelayTime:create(2)
				    local fadeOut=CCFadeOut:create(0.2)
					local callFunc=CCCallFuncN:create(touchCallback)
				    local acArr=CCArray:create()
				    acArr:addObject(fadeIn)
				    --acArr:addObject(delay)
				    acArr:addObject(fadeOut)
				    acArr:addObject(callFunc)
				    local seq=CCSequence:create(acArr)
					self.cellBgTab[idx]:runAction(seq)
				end
			end

			if chatVo.sender and chatVo.senderName then	--普通聊天和战报
				local nameStr=chatVoApi:getNameStr(type,chatVo.subType,chatVo.senderName,chatVo.reciverName,chatVo.sender,chatVo.reciver)
				senderLabel=GetTTFLabel(nameStr,G_t4)
				local nameBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",capInSet,showPlayerInfoHandler)
				nameBgSp:ignoreAnchorPointForPosition(false)
				nameBgSp:setTag(chatVo.index)
				nameBgSp:setIsSallow(true)
				nameBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
				cell:addChild(nameBgSp,2)
				nameBgSp:setContentSize(CCSizeMake(senderLabel:getContentSize().width + 10,senderLabel:getContentSize().height))
				nameBgSp:setOpacity(0)
				if isUserSelf then
					senderLabel:setAnchorPoint(ccp(1,1))
					senderLabel:setPosition(ccp(cellW - typeWidth-arrowW,cellTotalH - 10))

					nameBgSp:setAnchorPoint(ccp(1,0.5))
					nameBgSp:setPosition(ccp(cellW - typeWidth-arrowW + 5,cellTotalH - 10 - senderLabel:getContentSize().height/2))
				else
					senderLabel:setAnchorPoint(ccp(0,1))
					senderLabel:setPosition(ccp(typeWidth+arrowW,cellTotalH - 10))

					nameBgSp:setAnchorPoint(ccp(0,0.5))
					nameBgSp:setPosition(ccp(typeWidth+arrowW - 5,cellTotalH - 10 - senderLabel:getContentSize().height/2))
				end
				cell:addChild(senderLabel,3)
				senderLabel:setColor(color)
				-- senderLabel:setColor(G_subTitleColor)
                
                local iconsY = cellTotalH - 10 - senderLabel:getContentSize().height/2
				local iconsX 
				if isUserSelf then
					iconsX = cellW-typeWidth - arrowW - senderLabel:getContentSize().width-5
				else
					iconsX = typeWidth+arrowW+senderLabel:getContentSize().width+5
				end
				--军衔
				local rankSp=nil
				local spScale=0.6
				local showRank=chatVoApi:isShowRank(params.rank)
				if showRank==true then
					local pic=playerVoApi:getRankIconName(params.rank)
					if pic then
						rankSp=CCSprite:createWithSpriteFrameName(pic)
						if rankSp then
			                rankSp:setScale(spScale)
			                cell:addChild(rankSp,2)
			                if isUserSelf then
                                rankSp:setPosition(iconsX-rankSp:getContentSize().width/2*spScale,iconsY)
				                iconsX = iconsX - rankSp:getContentSize().width * spScale - 10
			                else
				                rankSp:setPosition(iconsX+rankSp:getContentSize().width/2*spScale,iconsY)
				                iconsX = iconsX + rankSp:getContentSize().width * spScale + 10
				            end
			            end
		            end
				end

				--军团职位图标
                if allianceRole then
					local rolePic,roleSp
					if allianceRole==0 then
			            rolePic = "soldierIcon.png"
			        elseif allianceRole==1 then
			            rolePic = "deputyHead.png"
			        elseif allianceRole==2 then
			            rolePic = "positiveHead.png"
			        end
			        if rolePic then
			        	roleSp = CCSprite:createWithSpriteFrameName(rolePic)
			        	roleSp:setAnchorPoint(ccp(0.5,0.5))
			        	cell:addChild(roleSp,2)
			        	if isUserSelf then
                            roleSp:setPosition(iconsX - roleSp:getContentSize().width/2,iconsY)
				        	iconsX = iconsX - roleSp:getContentSize().width - 10
			        	else
				        	roleSp:setPosition(iconsX + roleSp:getContentSize().width/2,iconsY)
				        	iconsX = iconsX + roleSp:getContentSize().width + 10
				        end
			        end
			    end

				--vip
				local vipIcon=nil
				local vipIconY = typeSpY-typeSp:getContentSize().height*typeScale - 5
				if vip and vip~=0 and (G_curPlatName()~="9007001" and G_curPlatName()~="9007002" and G_curPlatName()~="9007012" and G_curPlatName()~="9007006" and G_curPlatName()~="9007008" and G_curPlatName()~="9007010" and G_curPlatName()~="9007013" and G_curPlatName()~="9007015" and G_curPlatName()~="9007017" and G_curPlatName()~="9007019" and G_curPlatName()~="9007021" and G_curPlatName()~="9007023") then
                    vipIcon = CCSprite:createWithSpriteFrameName("chatVip"..vip..".png")
	                vipIcon:setAnchorPoint(ccp(0.5,1))
					if isUserSelf then
						vipIcon:setPosition(cellW-typeWidth/2,vipIconY)
					else
						vipIcon:setPosition(typeWidth/2,vipIconY)
					end
                    cell:addChild(vipIcon,3)
				end

				--跨服战排名前3名称号图标
				local wrIcon=nil
				local iconScale=0.5
				local serverWarRank=params.wr or 0
				local startTime=params.st or 0
				if serverWarRank and serverWarRank>0 and startTime and startTime>0 and serverWarPersonalVoApi then
					local icon,sType=serverWarPersonalVoApi:getRankIcon(serverWarRank,startTime)--"serverWarTopMedal1.png",1
					if icon and (sType==1 or sType==2) then
						if sType==1 then
							wrIcon=CCSprite:createWithSpriteFrameName(icon)
						elseif sType==2 then
							wrIcon=GraySprite:createWithSpriteFrameName(icon)
						end
						if wrIcon then
			                wrIcon:setScale(iconScale)
			                if isUserSelf then
                                wrIcon:setPosition(iconsX - wrIcon:getContentSize().width * iconScale/2,iconsY)
								iconsX = iconsX - wrIcon:getContentSize().width * iconScale - 10
			                else
				                wrIcon:setPosition(iconsX + wrIcon:getContentSize().width * iconScale/2,iconsY)
								iconsX = iconsX + wrIcon:getContentSize().width * iconScale + 10
				            end
			                cell:addChild(wrIcon,2)
			            end
		            end
				end

				-- 称号
				if roleTitleVoApi:checkOpen() and params and params.roleTitleId then
					local roleTitleLb = G_addLb(cell, ccp(iconsX, iconsY), getlocal("char_bracke_useful",{roleTitleVoApi:getRoleTitleNameStr(params.roleTitleId)}), G_t4, {anchorCcp=ccp(0.5,0.5),childNum=2,fColor=ccc3(255,215,75)})
					if isUserSelf then
						roleTitleLb:setPositionX(iconsX - G_getW(roleTitleLb)/2+10)
						iconsX = iconsX - G_getW(roleTitleLb) - 10
					else
						roleTitleLb:setPositionX(iconsX + G_getW(roleTitleLb)/2-10)
						iconsX = iconsX + G_getW(roleTitleLb) + 10
					end
				end
			end
			if chatVo.contentType==1 and base.ifChatTransOpen==1 and params.noTrans ~= true then
				local switchLb
				if chatVo.showTranslate==false then
					switchLb=GetTTFLabel("["..getlocal("translate_origin").."]",16)
				else
					switchLb=GetTTFLabel(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}),16)
				end
				switchLb:setTag(823)
				-- switchLb:setColor(G_ColorGreen)
				switchLb:setColor(ccc3(0,219,160))
				switchLb:setAnchorPoint(ccp(1,0.5))
				local transBtn,transIcon
				   local function onTranslate(hd,fn,tag)

				   		local function translateCallback(tData)
				   			print("tData....",tData)
							if tData==nil then
								do return end
							end
							if self and chatVo.nativeLanguage==nil then
								chatVo.nativeLanguage=tData
								chatVo.showTranslate=false
								local messageLabelT=GetTTFLabelWrap(tData,26,CCSizeMake(width-40, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
								local heightT=messageLabelT:getContentSize().height
								if heightT>msgData.height then
									chatVo.msgData.height=heightT+1
								end 
								
								if  self and self.tv then
									local recordPoint = self.tv:getRecordPoint()
					            	self.tv:reloadData()
					            	self.tv:recoverToRecordPoint(recordPoint)
					            end
								--[[
								local transM=chatVo.nativeLanguage
								local msgFont=nil
								--处理ios表情在安卓不显示问题
								if G_isIOS()==false then
									if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
										width=width+10
									end
									if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
										local tmpTb={}
										tmpTb["action"]="EmojiConv"
										tmpTb["parms"]={}
										tmpTb["parms"]["str"]=transM
										local cjson=G_Json.encode(tmpTb)
										transM=G_accessCPlusFunction(cjson)
									end
								end
								print("1111111")
								if self and messageLabel then
									print("22222")
									if G_isShowChatLook() and chatVo.contentType and chatVo.contentType==1 and string.find(content,"#")~=nil then
							           print("33333",transM,color,G_formatChatMsgForChatLook(transM,color))
							            messageLabel:setString(G_formatChatMsgForChatLook(transM,color))
			                        	print("44444")
			                        else
			                        	print("55555")
										messageLabel:setString(transM)
										print("66666")
									end
								end
								--]]
								
							end
						end

						
						if chatVo.showTranslate==true then
							if chatVo.nativeLanguage==nil then
								local contentM=chatVo.content
								
								--self.waitTransCount= self.waitTransCount+1
								chatVoApi:translateFrom(contentM,chatVo.params.language,translateCallback)
							end
						end
						local content=chatVo.content
						if chatVo.showTranslate==true and chatVo.nativeLanguage then
							content=chatVo.nativeLanguage
						end

						if chatVo.showTranslate==true then
							chatVo.showTranslate=false
						else
							chatVo.showTranslate=true
						end
						if(switchLb)then
							if(chatVo.showTranslate==false)then
								switchLb:setString("["..getlocal("translate_origin").."]")
							else
								switchLb:setString(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}))
							end
							if(transBtn)then
								transBtn:setContentSize(CCSizeMake(switchLb:getContentSize().width + 40,40))
								switchLb:setPosition(transBtn:getContentSize().width - 5,20)
								local tag = 1
								if transIcon then
									tag = transIcon:getTag()
									transIcon:removeFromParentAndCleanup(true)
									transIcon = nil
								end
								if tag == 1 then
									tag = 2 
								else
									tag = 1
								end
								transIcon = CCSprite:createWithSpriteFrameName("translateBtn"..tag..".png")
								transIcon:setAnchorPoint(ccp(0,0.5))
								transIcon:setPosition(0,20)
								transIcon:setTag(tag)
								transBtn:addChild(transIcon)
							end
						end
						
						local msgFont=nil
						--处理ios表情在安卓不显示问题
						if G_isIOS()==false then
							if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
								width=width+10
							end
							if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
								local tmpTb={}
								tmpTb["action"]="EmojiConv"
								tmpTb["parms"]={}
								tmpTb["parms"]["str"]=content
								local cjson=G_Json.encode(tmpTb)
								content=G_accessCPlusFunction(cjson)
								msgFont=G_EmojiFontSrc
							end
						end
						if(messageLabel)then
							if G_isShowChatLook() and chatVo.contentType and chatVo.contentType==1 and string.find(content,"#")~=nil then
					            messageLabel:setString(G_formatChatMsgForChatLook(content,color))
	                        else
								messageLabel:setString(content)
							end
						end
						
					end
					transBtn=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),onTranslate)
					transBtn:setTag(chatVo.index)
					transBtn:setContentSize(CCSizeMake(switchLb:getContentSize().width + 40,40))
					transBtn:setTouchPriority(-(self.layerNum-1)*20-3)
					transBtn:setAnchorPoint(ccp(1,0.5))
					transBtn:setOpacity(0)
					local px,py = timeLabel:getPosition()
					transBtn:setPosition(px - timeLabel:getContentSize().width,py)
					cell:addChild(transBtn,5)

					switchLb:setAnchorPoint(ccp(1,0.5))
					switchLb:setPosition(transBtn:getContentSize().width - 5,20)
					transBtn:addChild(switchLb)
	                

					transIcon = CCSprite:createWithSpriteFrameName("translateBtn1.png")
					transIcon:setAnchorPoint(ccp(0,0.5))
					transIcon:setPosition(0,20)
					transBtn:addChild(transIcon)
					transIcon:setTag(1)

			end
		else--系统公告
			timeSpace = 10
			topSpace = 45--名称预留的空隙（上面的空隙同bottomSpace + 名字文字的大小 + 名字与框间距）
			cellTotalH = height+bottomSpace+timeSpace+topSpace
			local arrowW = 17 -- 聊天框上小箭头的宽度
            
            local typeSpY = cellTotalH - bottomSpace
			cell:addChild(typeSp,3)

			typeSp:setPosition(typeWidth/2,typeSpY)

			local noticeLabel=GetTTFLabel(typeStr,26)
			noticeLabel:setAnchorPoint(ccp(0,1))
			noticeLabel:setPosition(ccp(typeWidth + arrowW,cellTotalH - 10))
			cell:addChild(noticeLabel,3)
			noticeLabel:setColor(color)

			timeLabel:setColor(color)
			-- timeLabel:setPosition(ccp(cellW - 35,cellTotalH - bottomSpace - noticeLabel:getContentSize().height/2))
			timeLabel:setPosition(ccp(typeWidth + arrowW+noticeLabel:getContentSize().width + 10 + timeLabel:getContentSize().width,cellTotalH - bottomSpace - noticeLabel:getContentSize().height/2))

			if params.paramTab and params.paramTab.redid and params.paramTab.redid>0 then
				local function cellClick2(hd,fn,idx)
					if G_checkClickEnable()==false then
	                    do
	                        return
	                    end
	                end
					if self.tv:getIsScrolled()==true then
						do return end
					end
					base:setWait()
					if self.cellBgTab and self.cellBgTab[idx] then
						local function touchCallback()
							self:cellClick(idx,4)
							base:cancleWait()
						end
						local fadeIn=CCFadeIn:create(0.2)
					    --local delay=CCDelayTime:create(2)
					    local fadeOut=CCFadeOut:create(0.2)
						local callFunc=CCCallFuncN:create(touchCallback)
					    local acArr=CCArray:create()
					    acArr:addObject(fadeIn)
					    --acArr:addObject(delay)
					    acArr:addObject(fadeOut)
					    acArr:addObject(callFunc)
					    local seq=CCSequence:create(acArr)
						self.cellBgTab[idx]:runAction(seq)
					end
				end
				local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",capInSet,cellClick2)
				backSprie:ignoreAnchorPointForPosition(false);
				backSprie:setAnchorPoint(ccp(0,0))
				backSprie:setTag(chatVo.index)
				backSprie:setIsSallow(false)
				backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
				backSprie:setPosition(ccp(0,0))
				cell:addChild(backSprie,1)
				backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,cellTotalH))
				backSprie:setOpacity(0)
				table.insert(self.cellBgTab,chatVo.index,backSprie)
			end
		end
		local msgFont=nil
		--处理ios表情在安卓不显示问题
		if G_isIOS()==false then
			-- if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
			-- 	width=width+10
			-- end
			if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
				local tmpTb={}
				tmpTb["action"]="EmojiConv"
				tmpTb["parms"]={}
				tmpTb["parms"]["str"]=content
				local cjson=G_Json.encode(tmpTb)
				content=G_accessCPlusFunction(cjson)
				msgFont=G_EmojiFontSrc
			end
		end
        
        local isTTFLabel = false
        local msgX
        if isUserSelf then
        	msgX = 10
        else
        	msgX = arrowW + 10
        end
        
        if G_isShowChatLook() and chatVo.contentType and chatVo.contentType==1 and string.find(content,"#")~=nil then
            messageLabel=LuaRichText:create()
            messageLabel:setTextWidth(width)
            messageLabel:setString(G_formatChatMsgForChatLook(content,color))
        else
            messageLabel=GetTTFLabelWrap(content,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
        	isTTFLabel = true
        end

		if chatVo.contentType and chatVo.contentType==2 then --战报
			messageLabel:setColor(G_ColorYellow)--ccc3(246, 235, 0)
		else
            if G_isShowChatLook()==false or isTTFLabel==true then
                messageLabel:setColor(color)
            end
		end
        if type<=3 and chatVo.contentType~=3 then
	        messageLabel:setPosition(ccp(msgX+addlbx,bgH-10+addlby))
	        messageLabel:setAnchorPoint(ccp(0,1))
	        msgBg:addChild(messageLabel)

			if chatVo.params and chatVo.params.newMsgPosX then
				messageLabel:setPositionX(chatVo.params.newMsgPosX)
			end
			if chatVo.params and chatVo.params.newMsgPosY then
				messageLabel:setPositionY(chatVo.params.newMsgPosY)
			end

			if chatVo.waitFlag ~= 0 then
	        	--重发聊天消息
	        	local function repeatSend(tag,object)
	        		if G_checkClickEnable()==false then
	                    do
	                        return
	                    end
	                end
					if self.tv:getIsScrolled()==true then
						do return end
					end
					PlayEffect(audioCfg.mouseClick)
					local function realRepeatSend()
					    local saveData = self.waitTipTb["c"..(tag-2000)]
						if saveData == nil then
							do return end
						end
						
						local chatVo = saveData[1]
						local repeatBtn = saveData[2]
					    if chatVo == nil or repeatBtn == nil then
					    	do return end
					    end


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

						if diffTime>0 and diffTime<timeInterval then
							smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,self.layerNum+3)
							do return end
						end

						local sender=playerVoApi:getUid()
						local senderName=tostring(playerVoApi:getPlayerName())

				        local allianceName
				        local allianceRole
				        if allianceVoApi:isHasAlliance() then
				            local allianceVo=allianceVoApi:getSelfAlliance()
				            allianceName=allianceVo.name
				            allianceRole=allianceVo.role
				        end

				        local params=chatVo.params
				        params.message=chatVo.originalContent
				        params.level=playerVoApi:getPlayerLevel()
				        params.rank=playerVoApi:getRank()
				        params.power=playerVoApi:getPlayerPower()
				        params.uid=sender
				        params.name=senderName
				        params.pic=playerVoApi:getPic()
				        params.ts=base.serverTime
				        params.allianceName=allianceName
				        params.allianceRole=allianceRole
				        params.vip=playerVoApi:getVipLevel()
				        params.language=G_getCurChoseLanguage()
				        params.wr=playerVoApi:getServerWarRank()
				        params.st=playerVoApi:getServerWarRankStartTime()

						repeatBtn:stopAllActions()
		    			repeatBtn:removeFromParentAndCleanup(true)
		    			self.waitTipTb["c"..(tag-2000)] = nil
		    			repeatBtn = nil

						chatVoApi:removeChatVoByIndex(chatVo.index,self.selectedTabIndex+1,1)

						-- local recordPoint = self.tv:getRecordPoint()
						-- self.tv:reloadData()
						-- self.tv:recoverToRecordPoint(recordPoint)

						chatVoApi:sendChatMessage(0,sender,senderName,chatVo.reciver,chatVo.reciverName,params)							
				    end
				    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realRepeatSend,getlocal("dialog_title_prompt"),getlocal("repeatSendMsg"),nil,self.layerNum+2)
	        	end

	        	local function showRepeatBtn(chatVo1)
				    local repeatSp = GetButtonItem("IconTip.png","IconTip.png","IconTip.png",repeatSend,chatVo1.index + 2000)
					repeatSp:setAnchorPoint(CCPointMake(0.5,0.5))
					repeatSp:setScale(1.8)
			        local sendBtn=CCMenu:createWithItem(repeatSp)
					sendBtn:setPosition(ccp(msgBg:getPositionX()-55 - msgBg:getContentSize().width,msgBg:getContentSize().height/2+5))
					cell:addChild(sendBtn,21)
					sendBtn:setTouchPriority(-(self.layerNum-1)*20-2)
					self.waitTipTb["c"..chatVo1.index] = {chatVo1,repeatSp}
				end
					
				if chatVo.waitFlag == 1 then--未确认是否发送成功
                   -- loading背景光圈
				    local loadingBgSp = CCSprite:createWithSpriteFrameName("loading_circle.png")
				    loadingBgSp:setAnchorPoint(ccp(0.5,0.5))
				    loadingBgSp:setScale(0.5)
				    loadingBgSp:setPosition(ccp(msgBg:getPositionX()-55 - msgBg:getContentSize().width,msgBg:getContentSize().height/2+5))
				    cell:addChild(loadingBgSp,20)
				    self.waitTipTb["c"..chatVo.index] = {chatVo,loadingBgSp}
				    loadingBgSp:setVisible(false)

				    local function showRepeatSp()
				    	loadingBgSp:setVisible(true)
				    	loadingBgSp:stopAllActions()
				    	
						local function showBtn()
							local chatIndex = loadingBgSp:getTag()
							if chatIndex then
								chatIndex = chatIndex - 1000
							end							
                            loadingBgSp:stopAllActions()
							loadingBgSp:removeFromParentAndCleanup(true)
					    	loadingBgSp = nil

					    	local saveData = self.waitTipTb["c"..chatIndex]
                            if saveData == nil then
                            	do return end
                            end

                            local chatVo0 = saveData[1]
							if chatVo0 == nil then
								do return end
							end

							if chatVo0.waitFlag == 1 then
								showRepeatBtn(chatVo0)
								chatVo0.waitFlag = 2
							end
						end

						local showFunc=CCCallFunc:create(showBtn)
						local delay = CCDelayTime:create(chatVoApi.DELAY_TIME_2)
						local seq = CCSequence:createWithTwoActions(delay,showFunc)

						-- 光圈一直转
					    local rotate = CCRotateBy:create(0.5,90)
					    local rotateForever = CCRepeatForever:create(rotate)
						loadingBgSp:runAction(rotateForever)
						loadingBgSp:runAction(seq)
					end
					local showFunc=CCCallFunc:create(showRepeatSp)
					local delay = CCDelayTime:create(chatVoApi.DELAY_TIME_1)
					local seq = CCSequence:createWithTwoActions(delay,showFunc)				    
				    loadingBgSp:runAction(seq)
				    loadingBgSp:setTag(1000 + chatVo.index)
				elseif chatVo.waitFlag == 2 then--确认未发送成功
					showRepeatBtn(chatVo)
                end
			end
	    else
            messageLabel:setAnchorPoint(ccp(0,1))
            messageLabel:setPosition(typeWidth+arrowW,cellTotalH - topSpace)
	        cell:addChild(messageLabel)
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

--点击了cell或cell上某个按钮 type 1:用户信息,2:战报
function chatDialogTab2:cellClick(idx,type)
    PlayEffect(audioCfg.mouseClick)
	local chatVo=chatVoApi:getChatVoByIndex(idx,self.selectedTabIndex+1)
	if chatVo and chatVo.type<=3 then
		if type==1 then
			local function emailCallBack()
				if tostring(chatVo.sender)==tostring(playerVoApi:getUid()) then
					--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_message_info_tip1"),30)
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("player_message_info_tip1"),true,self.layerNum+2)
					return false
				else
					local lyNum=self.layerNum+2
                    require "luascript/script/game/scene/gamedialog/emailDetailDialog"
			        local td=emailDetailDialog:new(lyNum,nil,nil,chatVo.senderName,nil,nil,nil,nil,chatVo.sender)
			        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("email_write"),false,self.layerNum+2)
			        sceneGame:addChild(dialog,lyNum)
					return true
				end
				--self.editMsgBox:setVisible(false)
			end
			local function whisperCallBack()
				if tostring(chatVo.sender)==tostring(playerVoApi:getUid()) then
					--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_message_info_tip2"),30)
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("message_scene_whiper_prompt"),true,self.layerNum+2)
					return false
				else
					local senderName=chatVo.senderName
					if self.chatDialog then
						self.chatDialog:changeReciver(senderName,chatVo.sender)
					end
					return true
				end
				--self.editMsgBox:setVisible(false)
			end
			local function 	resetBoxCallBack()
			end
			local function 	addBlackList()
				local uid=chatVo.sender
				local name=chatVo.senderName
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
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("shieldDesc",{name}),nil,self.layerNum+1)
			end
            local function 	addMailList()
                local uid=chatVo.sender
				local name=chatVo.senderName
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
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("mailListDesc",{name}),nil,self.layerNum+1)
            end
			local params=chatVo.params
			local content1=getlocal("player_message_info_name",{chatVo.senderName,params.level,playerVoApi:getRankName(params.rank)})
			local content2=getlocal("player_message_info_power").."    "..FormatNumber(params.power)
			--是否有联盟
            if params.allianceName then
                content3=getlocal("player_message_info_alliance").."    "..params.allianceName
            else
                content3=getlocal("player_message_info_alliance").."    "..getlocal("alliance_info_content")
            end
			local content={{content1,30},{content2,25},{content3,25}}
			local pic={params.pic}
			local rank=params.rank
			local serverWarRank=params.wr or 0
			local startTime=params.st or 0
			if chatVo.sender==playerVoApi:getUid() then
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
				smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png",CCSizeMake(550,450),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),getlocal("player_message_info_email"),emailCallBack,getlocal("player_message_info_whisper"),whisperCallBack,getlocal("player_message_info_title"),content,nil,self.layerNum+1,1,nil,resetBoxCallBack,nil,pic,nil,nil,nil,nil,rank,serverWarRank,startTime,nil,chatVo.sender)
			else
				if params.pic2 then
					for i=1,SizeOfTable(params.pic2) do
				   	    pic[i+1] = params.pic2[i]
				    end
				end
				if params.usingCard then
					pic[5] = {params.usingCard, params.cardCd}
				end
				smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png",CCSizeMake(550,530),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),getlocal("player_message_info_email"),emailCallBack,getlocal("player_message_info_whisper"),whisperCallBack,getlocal("player_message_info_title"),content,nil,self.layerNum+1,1,nil,resetBoxCallBack,nil,pic,getlocal("shield"),addBlackList,getlocal("addFriend"),addMailList,rank,serverWarRank,startTime,nil,chatVo.sender)
			end
		elseif type==2 then
			local params=chatVo.params
			local oldReport,reportId
			if params then
				oldReport=params.report
				reportId=params.reportId
			end
			local function showReportDetail(report)
				local titleStr=""
				if report.type==1 then
					titleStr=getlocal("fight_content_fight_title")
				elseif report.type==2 then
					titleStr=getlocal("scout_content_scout_title")
				elseif report.type==3 then
					titleStr=getlocal("fight_content_return_title")
				end
				local layerNum=self.layerNum+1
                require "luascript/script/game/scene/gamedialog/emailDetailDialog"
				local td=emailDetailDialog:new(layerNum,2,nil,nil,nil,tonumber(chatVo.sender),report)
				local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,titleStr,false,layerNum)
				sceneGame:addChild(dialog,layerNum)
			end
			if oldReport~=nil then
				showReportDetail(oldReport)
			elseif reportId ~= nil then--上面仍然保留，更新一段时间没有问题在删掉
				emailVoApi:getSharedReport(reportId,params.uid,showReportDetail)
			end
		elseif type==3 or type==5 then
			local params=chatVo.params
			local oldReport,reportId
			if params then
				oldReport=params.report
				reportId=params.reportId
			end
			local function gotoBattle(report)
				local data={data={report=report},isAttacker=params.isAttacker,isReport=true}
                if type==3 then
					data.isInAllianceWar=true
				end
	            battleScene:initData(data)
	        end
	        if oldReport~=nil then
				gotoBattle(oldReport)
			elseif reportId ~= nil then--上面仍然保留，更新一段时间没有问题在删掉
				local function callback(fn,data)
					local ret,sData=base:checkServerData(data)
					if ret==true then
						if sData and sData.data and sData.data.content then
							local report = sData.data.content.report
							if report then
								gotoBattle(report)
							end
						end
					end
				end
				socketHelper:readSharedMilitaryReport(reportId,params.uid,callback) 
	        end
	    elseif type==6 then
	    	local params=chatVo.params
			local report
			if params then
				report=params.report
			end
			if report~=nil and SizeOfTable(report)>0 then
				local layerNum=self.layerNum+1
		        local td=sertverWarReportDetailDialog:new(layerNum,report,true)
		        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_report_title"),false,layerNum)
		        sceneGame:addChild(dialog,layerNum)
			end
		elseif type==8 or type==9 or type==10 or type==11 or type==12 then
			print("fffffffffffffff",type)
			local params=chatVo.params
			local report
			local landform
			if params then
				report=params.report
				if params.landform then
					landform={params.landform,params.landform}
				end
			end
			if report~=nil then
				local battleType=nil
				if type==8 then
					battleType = 1
				elseif type==9 then
					battleType=3
				elseif type==10 then
					battleType=4
				elseif type==11 then
					battleType=6
				end
				local data={data={report=report},landform=landform,isReport=true,battleType=battleType}
	            battleScene:initData(data)
	        end
		elseif type==13 then
	    	local params=chatVo.params
	    	local rebelInfo=params.rebelInfo
	    	if rebelInfo and rebelInfo.x and rebelInfo.y then
		    	if self.chatDialog and self.chatDialog.close then
					self.chatDialog:close()
				end
				if mainUI:changeToWorld()==true then
			    	worldScene:focus(rebelInfo.x,rebelInfo.y)
			    end
		    end
		elseif type==17 then
			local params=chatVo.params
			if params.report and dailyNewsVoApi and dailyNewsVoApi.showDailyNewsDialog then
				dailyNewsVoApi:showDailyNewsDialog(self.layerNum+1,params.report)
			end
		elseif type==18 then
			local params=chatVo.params
			if params and params.paramTab and params.paramTab.functionStr then
				if self.chatDialog and self.chatDialog.close then
					self.chatDialog:close()
				end
				jump_judgment(params.paramTab.functionStr)	
			end
		end
	end
end

function chatDialogTab2:tick()
	if self.waitTipTb and SizeOfTable(self.waitTipTb) > 0 then
    	for k,v in pairs(self.waitTipTb) do
    		if v and v[1].waitFlag == 0 then
    			if v[2] then
	    			local icon = tolua.cast(v[2],"CCSprite")
	    			if icon then
		    			icon:stopAllActions()
		    			icon:removeFromParentAndCleanup(true)
		    		end
		    	end
		    	self.waitTipTb[k] = nil
				break
    		end
    	end
    end 

    if chatVoApi:getHasNewData(self.selectedTabIndex+1)==true then
        local recordPoint = self.tv:getRecordPoint()
		--self:resetData()
		local tabIndex=self.selectedTabIndex+1
		local isMaxMore=chatVoApi:getMaxMore(tabIndex)
		if isMaxMore==true then
			self.tv:removeCellAtIndex(0)
			chatVoApi:setMaxMore(tabIndex,false)
		end
		local msgNum=chatVoApi:getChatNum(tabIndex)
		self.tv:insertCellAtIndex(msgNum-1)
		--mainUI:setLastChat()
		chatVoApi:setNoNewData(tabIndex)
        if self.isFirst then
            self.isFirst=false
        else
            self.tv:recoverToRecordPoint(recordPoint)
        end  
    end
end

function chatDialogTab2:resetTvPos()
	local recordPoint = self.tv:getRecordPoint()
	if recordPoint.y<0 then
		recordPoint.y=0
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

--用户处理特殊需求,没有可以不写此方法
function chatDialogTab2:doUserHandler()
	
end

function chatDialogTab2:reloadChatDialog2WhenChatLogin()
	if self and self.tv then
		self.tv:reloadData()
	end
end

function chatDialogTab2:dispose()	
	eventDispatcher:removeEventListener("chatDialog.refreshUI",self.eventListener)	
	self.eventListener = nil
    self.tv=nil
    self.bgLayer=nil
    self.tableCell1=nil
    self.layerNum=nil
	self.selectedTabIndex=nil
	--self.chatDialog=nil
	waitTransCount=0
	self.cellBgTab=nil
	self.waitTipTb = nil
    self=nil
end






