mergerServersChangeNameDialog=smallDialog:new()

function mergerServersChangeNameDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=540
	self.dialogHeight=500

	return nc
end

--bg 背景 title:标题名称 content:描述 type:类型 1：改变玩家名称 2：改变军团名称

function mergerServersChangeNameDialog:create(layerNum,title,content,type,callback,size,isUseProp)
    local sd=mergerServersChangeNameDialog:new()
    sd:init(layerNum,title,content,type,callback,size,isUseProp)
    return sd

end

function mergerServersChangeNameDialog:init(layerNum,title,content,type,callback,size,isUseProp)
	self.isTouch=nil
	self.layerNum=layerNum
	-- if size then
	-- 	self.dialogWidth=size.width
	-- 	self.dialogHeight=size.height
	-- end	
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,1,1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-12,self.dialogHeight-closeBtnItem:getContentSize().height-10))
	if type==2 or (type==1 and isUseProp==true) then
		dialogBg:addChild(self.closeBtn)
	end
	
	local titleLb=GetTTFLabel(title,22)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height))
	dialogBg:addChild(titleLb,1)

	
	G_addWrapLb(dialogBg, ccp(20, self.bgSize.height-160), content, G_getLS(22,18), self.bgSize.width-40, {anchorCcp=ccp(0,0.5), lbType="center"})

	
	local function touch1(hd,fn,idx)
		--if self.isMoved==false then
			PlayEffect(audioCfg.mouseClick)
			if self.nameEditBox then
		        self.nameEditBox:setVisible(true)
				--self.nameEditBox:setText(textValue)
			end
			--end
	end
	local nameBg =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg14.png",CCRect(50, 17, 1, 1),touch1)
	nameBg:setContentSize(CCSizeMake(self.bgSize.width-100,80))
	nameBg:ignoreAnchorPointForPosition(false)
	nameBg:setAnchorPoint(ccp(0.5,0))
	nameBg:setPosition(ccp(self.bgSize.width/2,160))
	nameBg:setIsSallow(false)
	nameBg:setTouchPriority(-(layerNum-1)*20-2)
	self.bgLayer:addChild(nameBg,1)
	local internalname=""
	if type==2 then
		local alliance=allianceVoApi:getSelfAlliance()
		internalname=alliance.name or ""
	elseif type==1 then
		internalname=G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()) or ""
	end
	local textLabel1=GetTTFLabelWrap(internalname,30,CCSizeMake(nameBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	textLabel1:setAnchorPoint(ccp(0.5,0.5))
	textLabel1:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height/2))
	nameBg:addChild(textLabel1,2)
	
	local maxLength=75
	if type==1 then
		maxLength=20
	    if G_curPlatName()=="9010001" then
	        maxLength=12
	    end
	elseif type==2 then
		local maxLength=12
	    if G_getCurChoseLanguage()=="ar" then
	        maxLength=24
	    end
    end
	local nameStr=textLabel1:getString()
	local function tthandler()

    end
	local lastStr1
    local function callBackHandler(fn,eB,str,type)
		--if type==0 then  --开始输入
			--eB:setText(nameStr)
		if type==1 then  --检测文本内容变化
			if str==nil then
				nameStr=""
			else
				nameStr=str
			end
			if G_utfstrlen(str or "")>maxLength then
				
			else
				lastStr1=str
			end
            textLabel1:setString(nameStr)
		elseif type==2 then --检测文本输入结束
			eB:setVisible(false)
			if G_utfstrlen(nameStr or "")>maxLength or G_utfstrlen(str or "")>maxLength then
				nameStr=lastStr1 or ""
				eB:setText(nameStr)
				textLabel1:setString(nameStr)
			end
		end
    end

    local xScale,yScale=G_getEditLabScale()
	local size=CCSizeMake(self.bgSize.width-40,60)
	local xBox=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg14.png",CCRect(50,10,1,1),tthandler)
    self.nameEditBox=CCEditBox:createForLua(size,xBox,nil,nil,callBackHandler)
	self.nameEditBox:setFont(textLabel1.getFontName(textLabel1),yScale*textLabel1.getFontSize(textLabel1)/2)
	self.nameEditBox:setMaxLength(maxLength)
	self.nameEditBox:setText(nameStr)
	self.nameEditBox:setAnchorPoint(ccp(0.5,0))
	self.nameEditBox:setPosition(ccp(self.bgSize.width/2,130))

	--self.nameEditBox:setInputFlag(CCEditBox.kEditBoxInputFlagInitialCapsAllCharacters)
    self.nameEditBox:setInputFlag(CCEditBox.kEditBoxInputFlagInitialCapsSentence)
	self.nameEditBox:setInputMode(CCEditBox.kEditBoxInputModeSingleLine)

    self.nameEditBox:setVisible(false)
    self.bgLayer:addChild(self.nameEditBox,3)

    --使用改名卡改名
    if type==1 and isUseProp==true then
    	local p3308Num = bagVoApi:getItemNumId(3308)
    	if base.reNameSwitch == 1 and p3308Num == 0 then
            local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
            goldIcon:setAnchorPoint(ccp(1,0.5))
            goldIcon:setPosition(ccp(self.bgLayer:getContentSize().width/2-5,110))
            self.bgLayer:addChild(goldIcon)
            
            local cost = propCfg["p3308"].gemCost
    		local costLb=GetTTFLabel(cost,G_textSize)
			costLb:setAnchorPoint(ccp(0,0.5))
			costLb:setPosition(ccp(goldIcon:getPositionX(),goldIcon:getPositionY()))
			self.bgLayer:addChild(costLb)
			if playerVoApi:getGems() < cost then
				costLb:setColor(G_ColorRed)
			end
    	else
    		local needLb=GetTTFLabelWrap(getlocal("changenameTip_need",{1}),G_textSize,CCSizeMake(self.bgLayer:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			needLb:setAnchorPoint(ccp(0.5,0.5))
			needLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,135))
			self.bgLayer:addChild(needLb)
			needLb:setColor(G_weakWarningColor)

			local ownLb = GetTTFLabelWrap(getlocal("resourceOwned")..": x "..p3308Num,G_textSize,CCSizeMake(self.bgLayer:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			ownLb:setAnchorPoint(ccp(0.5,0.5))
			ownLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,110))
			self.bgLayer:addChild(ownLb)	
    	end
    end

    local function sureBuy(nameStr,cost)
		local hasEmjoy=G_checkEmjoy(nameStr)
        if hasEmjoy==false then
            do return end
        end
        local count=G_utfstrlen(nameStr,true)
        if  platCfg.platCfgKeyWord[G_curPlatName()]~=nil  then --设置屏蔽字
            if keyWordCfg:keyWordsJudge(nameStr)==false then
                do
                    return
                end
            end
        end
        if G_match(nameStr)~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_illegalCharacters"),true,20,G_ColorRed)
            do 
                return
            end
        end
        if string.find(nameStr, ' ')~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("blankCharacter"),true,20,G_ColorRed)
            do 
                return
            end
        end
        
        local strFisrt=G_stringGetAt(nameStr,0,1)
        if tonumber(strFisrt)~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("firstCharNoNum"),true,20,G_ColorRed)
            do 
                return
            end
        end

        if nameStr=="" then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("nameNullCharacter"),true,20,G_ColorRed)
            do 
                return
            end
        end

        if G_checkSwitchOpen("filterNameSwitch") == true and G_checkStrHasSpecial(nameStr) == true then
            G_showTipsDialog(getlocal("roleName_checkPrompt"))
            do return end
        end
        
        if count>12 then

            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namelengthwrong"),true,20,G_ColorRed)
        elseif count<3 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("roleNameMinLen"),true,20,G_ColorRed)
		else
			local function changeCallback(fn,data)
				local ret,sData = base:checkServerData(data)
				if ret==true then
					G_cancleLoginLoading()
					local oldName = playerVoApi:getPlayerName()
					playerVoApi:setPlayerName(nameStr)
                    eventDispatcher:dispatchEvent("user.name.change")
                    if isUseProp == true then
	                    local message={key="changenameTip_chatMsg",param={oldName,nameStr}}
	                    chatVoApi:sendSystemMessage(message)
						playerVoApi:setChangeNameCD()
					end
					if cost > 0 then
						playerVoApi:setGems(playerVoApi:getGems()-cost)
					end
					if callback then
                    	callback()
                    end
                    worldScene:updateUserName()
					return self:close()
				else
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namehasbeenused"),true,6,G_ColorRed)
					G_cancleLoginLoading() --注册角色名失败 取消loading
				end
			end
			G_showLoginLoading() --加loading
			socketHelper:userRename(nameStr,playerVoApi:getPic(),changeCallback,isUseProp)
		end
	end


    local function onConfirm()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		

		if type==2 then
				-- 海域战争开始报名军团不可使用军团改名卡
                if allianceDomainVoApi:checkDomainWarStartAndSignUp()==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_no_change_name"),30)
                    do return end
                end
			   --前端先判断名称是否符合规则 字符数大于2 小于13 首字母不能为数字
		        local nameCount=G_utfstrlen(nameStr,true)
		        if G_match(nameStr)~=nil then
		            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_illegalCharacters"),true,6,G_ColorRed)
		            do 
		                return
		            end
		        end
		        --是否为空字符
		        if nameStr=="" then
		            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_nameNoNull"),true,6,G_ColorRed)
		            do 
		                return
		            end
		        end
		        local hasEmjoy=G_checkEmjoy(nameStr)
		        if hasEmjoy==false then
		            do return end
		        end
		        --首字母是否为数字
		        local strFisrt=G_stringGetAt(nameStr,0,1)
		        if tonumber(strFisrt)~=nil then
		            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("firstCharNoNum"),true,6,G_ColorRed)
		            do 
		                return
		            end
		        end
		        if PlatformManage~=nil then
		            if  platCfg.platCfgKeyWord[G_curPlatName()]~=nil  then --设置屏蔽字
		                if keyWordCfg:keyWordsJudge(nameStr)==false then
		                    do
		                        return
		                    end
		                end
		            end
		        end
		        
		        if nameCount>12 then

		            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namelengthwrong"),true,6,G_ColorRed)
		            do 
		                return
		            end
		        elseif nameCount<3 then
		            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("roleNameMinLen"),true,6,G_ColorRed)
		            do 
		                return
		            end

		        end
			local function changeCallback(fn,data)
				local ret,sData = base:checkServerData(data)
				if ret==true then
					local updateData={name=nameStr,setname_at=base.serverTime}
                    allianceVoApi:formatSelfAllianceData(updateData)
                    self:close()
                    if callback then
                    	callback()
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("changenameTip_success"),30)
                    local params={}
                    local uid=playerVoApi:getUid()
                    params.uid=uid
                    params.aname=nameStr
                    params.settime=base.serverTime
                    local aid=playerVoApi:getPlayerAid()
                    chatVoApi:sendUpdateMessage(20,params,aid+1)

                    local params = {aid=allianceVo.aid,name=nameStr}
                	chatVoApi:sendUpdateMessage(8,params)

                	worldScene:updateAllianceName()
				end
			end
			local alliance=allianceVoApi:getSelfAlliance()
			socketHelper:changeAllianceName(playerVoApi:getUid(),nameStr,changeCallback,isUseProp)
		elseif type==1 then
			local cost = 0
			if isUseProp == true then
				local p3308Num = bagVoApi:getItemNumId(3308)
				if p3308Num == 0 then
					if base.reNameSwitch == 1 then
			    		cost = propCfg["p3308"].gemCost
			    		if playerVoApi:getGems() < cost then
			    			GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
			    			do return end
			    		else
			    			local function touchBuy()
			    				sureBuy(nameStr,cost)
			    			end
			    			local smallD=smallDialog:new()
	                        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("changenameTip_sureTip",{cost,math.ceil(propCfg["p3308"].useCDTime/86400)}),nil,self.layerNum+1)
			    		    do return end
			    		end
			    	else
			    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),30)
			    	    do return end
			    	end
			    end
			end
		    sureBuy(nameStr,cost)
		end

		
	end 

	local confirmItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onConfirm,2,getlocal("collect_border_save"),22)
	local confirmBtn=CCMenu:createWithItem(confirmItem)
	confirmBtn:setPosition(ccp(self.dialogWidth/2,60))
	confirmBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.bgLayer:addChild(confirmBtn)


	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end




