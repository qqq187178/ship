--各个大战（本服内的军团战、区域战，和跨服的军团跨服战和怒海争锋）中的战术编辑/查看面板
warTacticsSDialog=smallDialog:new()

function warTacticsSDialog:new(tType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.dialogWidth=560
	nc.dialogHeight=600
	nc.tacticsType=tType
	nc.isPraise = 0 --我是否点赞 1点赞 0未点赞
	nc.notice = ""--内容
	nc.praiseNum = 0--点赞数
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/achfdz.plist")
    spriteController:addTexture("public/achfdz.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

	G_ap("public/allianceWarNew/allianceWarNew")
	return nc
end

function warTacticsSDialog:init(layerNum)
	self.isTouch=nil
	self.layerNum=layerNum

	local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
	self.dialogLayer=CCLayer:create()
	self.dialogLayer:setBSwallowsTouches(true)

	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer=G_getNewDialogBg(self.bgSize,getlocal("warTactics_title"),G_getLS(24,20),nil,self.layerNum,true,close)    
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
	self.dialogLayer:addChild(self.bgLayer,2)

	self:show()

	local function showContent(fn, data)
		G_cancleLoginLoading()
		local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
        	self.isPraise = sData.data.mylike or 0
        	self.notice = sData.data.text or ""
        	self.praiseNum = sData.data.like or 0
            self:initContent()
            G_warTactics[self.tacticsType] = 0
        end
	end
	G_showLoginLoading()
	socketHelper:warTactics_get(self.tacticsType,showContent)
    
    local function nilFun()
    end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFun)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	touchDialogBg:setContentSize(G_VisibleSize)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setAnchorPoint(ccp(0,0))
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg,1)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	return self.dialogLayer
end

function warTacticsSDialog:initContent()
	local selfAlliance = allianceVoApi:getSelfAlliance()
	local canEdit = false
	if selfAlliance and (tonumber(selfAlliance.role) == 1 or tonumber(selfAlliance.role) == 2) then
		canEdit = true
	end

    local barBg = CCSprite:createWithSpriteFrameName("allianceWarNew_zsBkg_peopleNum.png")
    local contentY = barBg:getContentSize().height + 20
    local contentH = self.dialogHeight - 55
    local maxLength=300
    if canEdit == true then
    	local maxLb = GetTTFLabelWrap(getlocal("warTactics_max",{maxLength}),20,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		maxLb:setAnchorPoint(ccp(0,1))
		maxLb:setPosition(ccp(20,contentH))
		self.bgLayer:addChild(maxLb)

		contentH = contentH - maxLb:getContentSize().height - 5

		contentY = contentY + 70--按钮所占高度80,减去上面已经加的10
	end

	contentH = contentH - contentY  --文本内容高度

	barBg:setAnchorPoint(ccp(0, 1))
    barBg:setPosition(8, contentY - 5)
    self.bgLayer:addChild(barBg)

	local praiseLb=GetTTFLabel(getlocal("warTactics_num",{self.praiseNum}),20,"Helvetica-bold")--点赞文本
    praiseLb:setAnchorPoint(ccp(0,0.5))
	praiseLb:setPosition(ccp(16,barBg:getContentSize().height*0.5))
	barBg:addChild(praiseLb)
	praiseLb:setColor(G_ColorBlue)
	self.praiseLb=praiseLb

	local function praiseHandler( ... )
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.notice == "" and canEdit == false then
        	do return end
        end
        if self.isPraise==0 then
        	local function praiseCallback( ... )
	        	self.praiseNum = self.praiseNum + 1
	        	self.isPraise = 1
	        	if self.praiseBg and self.praiseLb then
		        	if self.praiseIcon then
		        		self.praiseIcon:removeFromParentAndCleanup(true)
		        		self.praiseIcon=nil
		        		self.praiseIcon=CCSprite:createWithSpriteFrameName("allianceWarNew_zsBkg_zan.png")
						self.praiseIcon:setAnchorPoint(ccp(0.5,0.5))
						self.praiseIcon:setPosition(ccp(self.praiseBg:getContentSize().width*0.5,self.praiseBg:getContentSize().height*0.5))
						self.praiseBg:addChild(self.praiseIcon)
		        	end
	        		self.praiseLb:setString(getlocal("warTactics_num",{self.praiseNum}))
		        end
		        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("daily_news_praise_success"),30)
		    end
	        socketHelper:warTactics_like(self.tacticsType,praiseCallback)
        else
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("daily_news_has_praise"),30)
        end
	end
    --点赞图标
	if self.isPraise==1 then
		self.praiseIcon=CCSprite:createWithSpriteFrameName("allianceWarNew_zsBkg_zan.png")
	else
		self.praiseIcon=CCSprite:createWithSpriteFrameName("allianceWarNew_zsBkg_zan.png")
	end
	local praiseBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),praiseHandler)
	praiseBg:setTouchPriority(-(self.layerNum-1)*20-4)
	praiseBg:setContentSize(CCSizeMake(self.praiseIcon:getContentSize().width,self.praiseIcon:getContentSize().height))
	praiseBg:setAnchorPoint(ccp(0.5,0.5))
	praiseBg:setPosition(ccp(self.dialogWidth-30,barBg:getPositionY()-barBg:getContentSize().height*0.5))
	self.bgLayer:addChild(praiseBg)
	praiseBg:setOpacity(0)
	self.praiseBg=praiseBg

	self.praiseIcon:setAnchorPoint(ccp(0.5,0.5))
	self.praiseIcon:setPosition(ccp(praiseBg:getContentSize().width/2,praiseBg:getContentSize().height/2))
	praiseBg:addChild(self.praiseIcon,1)

	local function tthandler()
    
    end
	--输入框--------------------------------
	local function touch2(hd,fn,idx)
		if canEdit==true then
			PlayEffect(audioCfg.mouseClick)
			if self.declarationEditBox then
		        self.declarationEditBox:setVisible(true)
			end
		end
	end
	local declarationBg =LuaCCScale9Sprite:createWithSpriteFrameName("allianceWarNew_zsBkg_content.png",CCRect(9,9,2,2),touch2)--"LegionInputBg.png",CCRect(20, 20, 10, 10)
	declarationBg:setContentSize(CCSizeMake(self.dialogWidth-16,contentH))
	declarationBg:ignoreAnchorPointForPosition(false)
	declarationBg:setAnchorPoint(ccp(0.5,0))
	declarationBg:setPosition(ccp(self.dialogWidth*0.5,contentY))
	declarationBg:setIsSallow(false)
	declarationBg:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(declarationBg,1)
    local foreignNotice = self.notice
    if foreignNotice == "" then
		foreignNotice = canEdit and getlocal("warTactics_tip1") or getlocal("warTactics_tip2")
	end
    local tvW,tvH = declarationBg:getContentSize().width-32,contentH - 10
    local textLabel2=GetTTFLabelWrap(foreignNotice,20,CCSizeMake(tvW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    local cellH = math.max(tvH,textLabel2:getContentSize().height+10)
	local function eventHandler(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
        	return  CCSizeMake(self.dialogWidth,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            textLabel2:setAnchorPoint(ccp(0,1))
            textLabel2:setPosition(ccp(0,cellH))
            cell:addChild(textLabel2)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then

        end
    end

    local function callBack(...)
        return eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvW,tvH),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(10)
    tv:setAnchorPoint(ccp(0,0))
	tv:setPosition(ccp(16,5))
	declarationBg:addChild(tv)

	if canEdit == true then
		local declarationStr=textLabel2:getString()
		local lastStr2
	    local function callBackHandler1(fn,eB,str,type)
			if type==1 then  --检测文本内容变化
				if str==nil then
					declarationStr=""
				else
					declarationStr=str
				end
				if G_utfstrlen(str or "")>maxLength then
					
				else
					lastStr2=str
				end
	            textLabel2:setString(declarationStr)
			elseif type==2 then --检测文本输入结束
				eB:setVisible(false)
				if G_utfstrlen(declarationStr or "")>maxLength or G_utfstrlen(str or "")>maxLength then
					declarationStr=lastStr2 or ""
					eB:setText(declarationStr)
					textLabel2:setString(declarationStr)
				end
			end
	    end

	    local xScale1,yScale1=G_getEditLabScale()
		local size1=CCSizeMake(declarationBg:getContentSize().width-10,50)
		local xBox1=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_bkg.png",CCRect(1,1,1,1),tthandler)
	    self.declarationEditBox=CCEditBox:createForLua(size1,xBox1,nil,nil,callBackHandler1)
		self.declarationEditBox:setFont(textLabel2.getFontName(textLabel2),yScale1*textLabel2.getFontSize(textLabel2)/2)
		self.declarationEditBox:setMaxLength(maxLength)
		self.declarationEditBox:setText(declarationStr)
		self.declarationEditBox:setAnchorPoint(ccp(0,0))
		self.declarationEditBox:setPosition(ccp(5,-50))

		self.declarationEditBox:setInputMode(CCEditBox.kEditBoxInputModeSingleLine)

	    self.declarationEditBox:setVisible(false)
	    declarationBg:addChild(self.declarationEditBox,3)
    
	    
	    local function saveHandler()
	        PlayEffect(audioCfg.mouseClick)
	        if platCfg.platCfgKeyWord[G_curPlatName()]~=nil and keyWordCfg:keyWordsJudge(declarationStr)==false  then --设置屏蔽字
	            do return end
	        end

	        foreignNotice=declarationStr
	        if tostring(foreignNotice)~=tostring(self.notice) then
	        	local function saveCallback(fn,data)
		            if base:checkServerData(data)==true then
		                -- self:close()
		                if canEdit and selfAlliance.aid then
		                    local params={uid=playerVoApi:getUid(),aid=selfAlliance.aid,type=self.tacticsType}
		                    chatVoApi:sendUpdateMessage(102,params,selfAlliance.aid+1)
		                end
		                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
		            end
		        end
	        	--保存战术信息
	            socketHelper:warTactics_set(foreignNotice,self.tacticsType,saveCallback)
	        end
	    end
	    local saveItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",saveHandler,2,getlocal("collect_border_save"),22,12)
	    local saveMenu=CCMenu:createWithItem(saveItem)
	    saveMenu:setPosition(ccp(self.dialogWidth/2,40))
	    saveMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	    self.bgLayer:addChild(saveMenu)
    end
end

function warTacticsSDialog:tick()

end

function warTacticsSDialog:dispose()
    spriteController:removePlist("public/achfdz.plist")
    spriteController:removeTexture("public/achfdz.png")
    self.praiseIcon = nil
    self.dialogWidth = nil
    self.dialogHeight = nil
    self.tacticsType = nil
    self.isPraise = nil --我是否点赞 1点赞 0未点赞
	self.notice = nil--内容
	self.praiseNum = nil--点赞数

	G_rp("public/allianceWarNew/allianceWarNew")
end
