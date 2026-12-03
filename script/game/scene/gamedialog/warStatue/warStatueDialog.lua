warStatueDialog=commonDialog:new()

function warStatueDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.tabDisplayType = "warStatue"
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warStatue/warStatueImages.plist")--面板关闭的时候不要移除，因为建筑头顶的图标要用到
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warStatue/warStatueImages2.plist")
	--面板装饰
    G_ap("public/allianceDomain/allianceDomainMiniMap")

	-- 协同中心的图
	G_ap("public/warStatue/coordinationImages")
	G_ap("public/warStatue/coordinationEff")

	--info 按钮,详情面板中的黑色背景
	G_ap("public/allianceDomain/allianceDomainImage2")
	--加成属性展示标签按钮
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainActive.plist")
	return nc
end

function warStatueDialog:resetTab()
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth+4,G_VisibleSizeHeight+4))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = CCSprite:create("public/warStatue/warstatue_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80)
    self.bgLayer:addChild(bgSp)


    local btnY = bgSp:getPositionY() - bgSp:getContentSize().height
    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5,0))
    line:setPosition(ccp(G_VisibleSizeWidth/2,btnY))
    self.bgLayer:addChild(line)

    local index=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem=v
        if index==0 then
	        tabBtnItem:setPosition(G_VisibleSizeWidth/2-tabBtnItem:getContentSize().width/2-1,btnY-tabBtnItem:getContentSize().height/2)
	    else
	        tabBtnItem:setPosition(G_VisibleSizeWidth/2+tabBtnItem:getContentSize().width/2+1,btnY-tabBtnItem:getContentSize().height/2)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

	-- 协同指挥入口按钮
	self:addCoordinationEnter()

	if coordinationCommandVoApi:checkSwitchOpen(false)==true
		and coordinationCommandVoApi:checkStarCountEnough(false)==true
	 	and otherGuideMgr:checkGuide(155)==false then
        -- eventDispatcher:dispatchEvent("guid.coordination.start")
		otherGuideMgr:showGuide(155)
	end
end

function warStatueDialog:addCoordinationEnter()
	if coordinationCommandVoApi:checkSwitchOpen(false) == false then
		do return end
	end

	local function showCoordinationDialog()
		-- 开关没开
		if coordinationCommandVoApi:checkSwitchOpen(true) == false then
			do return end
		end

		-- 没达到星级的最低要求
		if coordinationCommandVoApi:checkStarCountEnough(true) == false then
			do return end
		end

		-- 协同中心主界面
		local function closeCallFunc()
			if self:checkCanRefresh() == true then
				self:refreshCoordinationContent()
			end
		end
		coordinationCommandVoApi:showMainDialog(self.layerNum+1, closeCallFunc)
	end
	
	-- 入口图标
	local enterIcon = G_addSp(self.bgLayer, ccp(G_SW/2+2, G_SH - 433), "coordination_xzy_bg.png", {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=5, layerNum=self.layerNum, callFun=showCoordinationDialog, scale=2})
	-- 入口图标上的动画
	local effSp = G_addOneEff(self.bgLayer, ccp(G_getPx(enterIcon), G_getPy(enterIcon)+G_getH(enterIcon)*2/2), 32, "coordination_xzy_", {delay = 0.07, childNum=5, startIdx=0, isblend=false, scale=2})
	-- 星级和等级展示的背景
	local lbBg = G_addSp(self.bgLayer, ccp(G_getPx(enterIcon), G_getPy(enterIcon)+G_getH(enterIcon)*2-20), "warstatue_lbBg1.png", {anchorCcp=ccp(0.5, 0), childNum=6})
	local starIcon = G_addSp(lbBg, ccp(10, G_getH(lbBg) - 21), "warstatue_starIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
	-- 雕像总星级
	local totalStarNum = coordinationCommandVoApi:getTotalStarNum()
	self.starNumLb = G_addLb(lbBg, ccp(starIcon:getPositionX()+G_getW(starIcon), starIcon:getPositionY()-G_getH(starIcon)/2), "x"..totalStarNum, G_getLS(16, 14), {anchorCcp=ccp(0, 0), childNum=1,fColor=G_ColorWhite})

	-- 协同中心等级
	local centerLv = coordinationCommandVoApi:getCenterLv()
	self.centerLvLb = G_addLb(lbBg, ccp(G_getW(lbBg)/2, starIcon:getPositionY()), G_LV()..centerLv, G_getLS(24, 20), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=ccc3(242, 241, 159)})

end

-- 刷新协同中心的部分
function warStatueDialog:refreshCoordinationContent()
	if coordinationCommandVoApi:checkSwitchOpen(false) == false then
		do return end
	end
	if self.starNumLb and tolua.cast(self.starNumLb, "CCLabelTTF") then
		local totalStarNum = coordinationCommandVoApi:getTotalStarNum()
		self.starNumLb:setString("x"..totalStarNum)
	end

	if self.centerLvLb and tolua.cast(self.starNumLb, "CCLabelTTF") then
		local centerLv = coordinationCommandVoApi:getCenterLv()
		self.centerLvLb:setString(G_LV()..centerLv)
	end

end

function warStatueDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    self:refreshBuffDetail()
end

function warStatueDialog:initTableView()
    self.curSid=warStatueVoApi:getSelectSid()
    self.sc=5
    self.maxShowPageNum,self.curShowPage=math.ceil(SizeOfTable(statueCfg.room)/self.sc),math.ceil(self.curSid/self.sc)
    self.pageSelectIdxTb,self.showPageTb={},{}
    local selectIdx=1
    for i=1,self.maxShowPageNum do
    	if self.curShowPage==i then
    		self.pageSelectIdxTb[i]=self.curSid-(i-1)*self.sc
    	else
    		self.pageSelectIdxTb[i]=1
    	end
    end
	self.touchArr={}
    self.minTouchx,self.maxTouchx=0,G_VisibleSizeWidth
    self.minTouchy,self.maxTouchy=G_VisibleSizeHeight-600,G_VisibleSizeHeight-80
    self.moveDisX=100
    self.moveFlag,self.movePageFlag=false,false
    
    local touchLayer=CCLayer:create()
    self.bgLayer:addChild(touchLayer,2)
    touchLayer:setBSwallowsTouches(false)
    touchLayer:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end
    touchLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-5,false)
    touchLayer:setTouchPriority(-(self.layerNum-1)*20-5)

  	self.statueSpTb,self.activeEffectTb={},{}
	--iphonex 适配 调整适配
	local displayAddH=G_VisibleSizeHeight-510
    self.displayCfg={
	    {G_VisibleSizeWidth/2,displayAddH,1,0,10},
	    {G_VisibleSizeWidth/2+210,110+displayAddH,0.9,0.3,8},
	    {G_VisibleSizeWidth/2+110,220+displayAddH,0.75,0.5,6},
	    {G_VisibleSizeWidth/2-110,220+displayAddH,0.75,0.5,6},
	    {G_VisibleSizeWidth/2-210,110+displayAddH,0.9,0.3,8}
    }

   	local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,0)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(616,600),1,1)
    stencil:setPosition(12,G_VisibleSizeHeight-600)
    clipper:setStencil(stencil)
    self.bgLayer:addChild(clipper,2)
    self.clipper=clipper

    self:initShowPage(self.curShowPage) --初始化当前选中的塑像页
	self:initBuffDetail()

    local function refreshBuff(event,data)
    	if data and data.sid then
    		self:refreshWarStatueInfo(data.sid)
    	end
    	if data.rf==nil or data.rf==true then
        	self:refreshBuffDetail(true)
    	end
    	self:refreshTip()
    end
    self.refreshBuffListener=refreshBuff
    eventDispatcher:addEventListener("warstatue.refresh",refreshBuff)

    local function showInfo()
        PlayEffect(audioCfg.mouseClick) 
        local tabStr={"\n",
        getlocal("warStatue_rule4"),"\n",
        getlocal("warStatue_rule3"),"\n",
        getlocal("warStatue_rule2"),"\n",
        getlocal("warStatue_rule1"),"\n",
        "\n",
        }
        local tabColor={}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end
    local infoItem = GetButtonItem("aD_infoBtn.png","aD_infoBtnDown.png","aD_infoBtnDown.png",showInfo,11,nil,nil)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-50,G_VisibleSizeHeight-130))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoBtn)
    
    local btnPic = "warstatue_arrow.png"
    local function leftHandler(tag,object)
    	if self:canMove()==false then
    		do return end
    	end
    	if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.curShowPage > 1 then
    		self:leftShowPage()
    	end
    end
    local selectNL = CCSprite:createWithSpriteFrameName(btnPic)
    local selectSL = CCSprite:createWithSpriteFrameName(btnPic)
    local selectDL = GraySprite:createWithSpriteFrameName(btnPic)
    selectSL:setScale(0.8)
    selectDL:setScale(0.8)
    selectNL:setFlipX(true)
    selectSL:setFlipX(true)
    selectDL:setFlipX(true)
    self.leftBtn = CCMenuItemSprite:create(selectNL,selectSL,selectDL)
    self.leftBtn:registerScriptTapHandler(leftHandler)
    local btnMenuL=CCMenu:createWithItem(self.leftBtn)
    btnMenuL:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenuL:setPosition(ccp(20,G_VisibleSizeHeight-380))
    self.bgLayer:addChild(btnMenuL)


    local function rightHandler()
    	if self:canMove()==false then
    		do return end
    	end
    	if self:canMove()==false then
    		do return end
    	end
    	if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
    	if self.curShowPage<self.maxShowPageNum then
    		self:rightShowPage()
    	end
    end
    local selectNR = CCSprite:createWithSpriteFrameName(btnPic)
    local selectSR = CCSprite:createWithSpriteFrameName(btnPic)
    local selectDR = GraySprite:createWithSpriteFrameName(btnPic)
    selectSR:setScale(0.8)
    selectDR:setScale(0.8)
    self.rightBtn = CCMenuItemSprite:create(selectNR,selectSR,selectDR)
    self.rightBtn:registerScriptTapHandler(rightHandler)
    local btnMenuR=CCMenu:createWithItem(self.rightBtn)
    btnMenuR:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenuR:setPosition(ccp(G_VisibleSizeWidth-20,G_VisibleSizeHeight-380))
    self.bgLayer:addChild(btnMenuR)

   	self.tipSpL=CCSprite:createWithSpriteFrameName("NumBg.png")
    self.tipSpL:setPosition(btnMenuL:getPositionX()+5,btnMenuL:getPositionY()+15)
    self.tipSpL:setScale(0.6)
    self.tipSpL:setVisible(false)
    self.bgLayer:addChild(self.tipSpL,5)

    self.tipSpR=CCSprite:createWithSpriteFrameName("NumBg.png")
    self.tipSpR:setPosition(btnMenuR:getPositionX()+5,btnMenuR:getPositionY()+15)
    self.tipSpR:setScale(0.6)
    self.tipSpR:setVisible(false)
    self.bgLayer:addChild(self.tipSpR,6)

   	self:refreshSwitchBtn()
   	self:refreshTip()
end

function warStatueDialog:initShowPage(page)
	if self.showPageTb[page] then
		do return self.showPageTb[page] end
	end
	local pageLayer=CCLayer:create()
	pageLayer:setAnchorPoint(ccp(0,0))
	pageLayer:setPosition(0,0)
	self.clipper:addChild(pageLayer,2)

	for i=1,self.sc do
		local idx=self.pageSelectIdxTb[page]+i-1
		if idx>self.sc then
			idx=idx-self.sc
		end
		local sid=self:getSidByPageAndIdx(page,idx)
		local statuePic,statueNameStr="warstatue_"..sid..".png",getlocal("warStatue_name_"..sid)
		if warStatueVoApi:isWarStatueExist(sid)==false then --没有该塑像显示默认的塑像
			statueNameStr=getlocal("warStatue_willOpen")
		end
		local zorder,baseTag=self.displayCfg[i][5],100

		local function showWarStatueDetail()
			if self:canMove()==false then
				do return end
			end
	        if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
	        local function realShow(dt)
		        if warStatueVoApi:isWarStatueExist(sid)==false then --雕像不存在的时候提示“敬请期待”
	     			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("warStatue_willOpen"),28)
		        	do return end
		        end
				local unlockFlag,openLv=warStatueVoApi:isWarStatueUnlock(sid)
				if unlockFlag==false then
	     			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("alliance_unlock_str2",{openLv}),28)
					do return end
				end
				warStatueVoApi:showWarStatueDetailDialog(sid,self.layerNum+1)
	        end
			local statueSp=tolua.cast(self.statueSpTb[sid][1],"LuaCCScale9Sprite")
			if statueSp then
				local idx=statueSp:getTag()-baseTag
				if idx~=1 then
					local function callhandler( ... )
						realShow()
					end
					self:resetWarStatueShow(sid,idx,callhandler)
				else
					realShow()
				end
			end
		end
		local sposx,sposy,scale,opacityRatio=self.displayCfg[i][1],self.displayCfg[i][2],self.displayCfg[i][3],self.displayCfg[i][4]

		local iconSp=CCSprite:createWithSpriteFrameName(statuePic)
		local iconBg = CCSprite:createWithSpriteFrameName("warstatue_shipBg.png")
	    local statueSpW,statueSpH = iconSp:getContentSize().width,iconSp:getContentSize().height+30
	    local statueSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),showWarStatueDetail)
	    statueSp:setTouchPriority(-(self.layerNum-1)*20-4)
	    statueSp:setContentSize(CCSizeMake(statueSpW,statueSpH))
	    statueSp:setAnchorPoint(ccp(0.5,0))
	    statueSp:setPosition(sposx,sposy)
		statueSp:setScale(scale)
	    statueSp:setTag(baseTag+i)
	    statueSp:setOpacity(0)
	    pageLayer:addChild(statueSp,zorder)

	    iconBg:setAnchorPoint(ccp(0.5,0))
		iconBg:setPosition(ccp(statueSpW/2,0))
		statueSp:addChild(iconBg,1)

        iconSp:setAnchorPoint(ccp(0.5,0))
		iconSp:setPosition(ccp(statueSpW/2,30))
		statueSp:addChild(iconSp,3)

		local statueInfoBg = CCSprite:createWithSpriteFrameName("warstatue_nameBg.png")
		statueInfoBg:setVisible(false)
		statueInfoBg:setAnchorPoint(ccp(0.5,0))
		statueInfoBg:setPosition(statueSp:getContentSize().width/2,-50)
		statueSp:addChild(statueInfoBg,4)

        local nameLb=GetTTFLabelWrap(statueNameStr,G_getLS(20,16),CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        statueInfoBg:addChild(nameLb)

        if warStatueVoApi:isWarStatueExist(sid)==false then
	        nameLb:setPosition(getCenterPoint(statueInfoBg))
	        nameLb:setColor(G_ColorRed)
        else
	        nameLb:setPosition(statueInfoBg:getContentSize().width/2,statueInfoBg:getContentSize().height-nameLb:getContentSize().height/2-5)
        end

		local shadeBgSp=CCSprite:createWithSpriteFrameName("warstatue_shipBg.png")
		shadeBgSp:setColor(G_ColorBlack)
		shadeBgSp:setOpacity(255*opacityRatio)
		shadeBgSp:setPosition(getCenterPoint(iconBg))
		iconBg:addChild(shadeBgSp)


		local shadeSp=CCSprite:createWithSpriteFrameName(statuePic)
		shadeSp:setColor(G_ColorBlack)
		shadeSp:setOpacity(255*opacityRatio)
		shadeSp:setPosition(getCenterPoint(iconSp))
		iconSp:addChild(shadeSp)

       	local tipSp=CCSprite:createWithSpriteFrameName("NumBg.png")
        tipSp:setPosition(statueSp:getContentSize().width-60,statueSp:getContentSize().height-40)
        tipSp:setVisible(false)
        statueSp:addChild(tipSp,5)

        local activeHeroSpTb,unlockLb=nil,nil
		self.statueSpTb[sid]={statueSp,shadeSp,statueInfoBg,activeHeroSpTb,unlockLb,tipSp,nameLb,iconBg,shadeBgSp}
		self:refreshWarStatueInfo(sid)
	end

	self.showPageTb[page]=pageLayer

	return pageLayer
end

function warStatueDialog:leftShowPage()
	if self.curShowPage<=1 then
		do return end
	end
	if self:canMove()==false then
		do return end
	end
	self.movePageFlag=true
	local curPage=self.showPageTb[self.curShowPage]
	self.curShowPage=self.curShowPage-1
	local nextPage=self.showPageTb[self.curShowPage]
	if nextPage==nil then
		nextPage=self:initShowPage(self.curShowPage)
	end
	local leftPosX,centerPosX,rightPosX=-G_VisibleSizeWidth,0,G_VisibleSizeWidth
	nextPage:setPosition(leftPosX,0)
	local mt=0.5
	local moveTo1=CCMoveTo:create(mt,ccp(rightPosX,0))
	local moveTo2=CCMoveTo:create(mt,ccp(centerPosX,0))
	local function moveEnd()
		self:onMoveShowPageEnd()
	end
	curPage:runAction(moveTo1)
	nextPage:runAction(CCSequence:createWithTwoActions(moveTo2,CCCallFunc:create(moveEnd)))
end

function warStatueDialog:rightShowPage()
	if self.curShowPage>=self.maxShowPageNum then
		do return end
	end
	if self:canMove()==false then
		do return end
	end
	self.movePageFlag=true
	local curPage=self.showPageTb[self.curShowPage]
	self.curShowPage=self.curShowPage+1
	local nextPage=self.showPageTb[self.curShowPage]
	if nextPage==nil then
		nextPage=self:initShowPage(self.curShowPage)
	end
	local leftPosX,centerPosX,rightPosX=-G_VisibleSizeWidth,0,G_VisibleSizeWidth
	nextPage:setPosition(rightPosX,0)
	local mt=0.5
	local moveTo1=CCMoveTo:create(mt,ccp(leftPosX,0))
	local moveTo2=CCMoveTo:create(mt,ccp(centerPosX,0))
	local function moveEnd()
		self:onMoveShowPageEnd()
	end
	curPage:runAction(moveTo1)
	nextPage:runAction(CCSequence:createWithTwoActions(moveTo2,CCCallFunc:create(moveEnd)))
end

function warStatueDialog:onMoveShowPageEnd()
	self.movePageFlag=false
	self:refreshSwitchBtn()
	self:setCurSid()
end

function warStatueDialog:setCurSid()
	self.curSid=(self.curShowPage-1)*self.sc+self.pageSelectIdxTb[self.curShowPage]
	warStatueVoApi:saveSelectSid(self.curSid)
end

function warStatueDialog:canMove()
	if self.moveFlag==true or self.movePageFlag==true then
		return false
	end
	return true
end

function warStatueDialog:refreshWarStatueInfo(sid)
	local baseTag=100
	local statueSp,statueInfoBg=self.statueSpTb[sid][1],self.statueSpTb[sid][3]
	if statueInfoBg then
		local idx=statueSp:getTag()-baseTag
		if idx==3 or idx==4 then
			statueInfoBg:setVisible(false)
		else
			statueInfoBg:setVisible(true)
		end
	end
	if warStatueVoApi:isWarStatueExist(sid)==false then --如果该雕像不存在，没有下面的刷新逻辑
		do return end
	end

	if coordinationCommandVoApi:checkSwitchOpen(false) == true then
		self:refreshCoordinationContent()
	end

	local shadeSp,activeHeroSpTb,unlockLb,tipSp,nameLb=self.statueSpTb[sid][2],self.statueSpTb[sid][4],self.statueSpTb[sid][5],self.statueSpTb[sid][6],self.statueSpTb[sid][7]
	local statueList=warStatueVoApi:getStatueList()
	local herolist=statueCfg.room[sid][2]
	local unlockFlag,openLv=warStatueVoApi:isWarStatueUnlock(sid)
	if unlockFlag==true then
		local ahcount=SizeOfTable(statueList[sid].hero) --激活的将领数量
		if activeHeroSpTb==nil then
			activeHeroSpTb={}
		end
		local iconWidth=26
		local ahero=SizeOfTable(herolist)
		local firstPosX=(statueInfoBg:getContentSize().width-(ahero*iconWidth+(ahero-1)*5))/2
		for i=1,ahero do
			local heroSp=activeHeroSpTb[i]
			local iconStr,tag="heroCap1.png",1000+i
			if i>ahcount then
				iconStr,tag="heroCap2.png",100+i
			end
			if heroSp then
				local curTag=heroSp:getTag()
				if curTag<tag then
			        local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(iconStr)
	            	if frame then
		            	heroSp:setDisplayFrame(frame)
		            end
	            	heroSp:setTag(tag)
				end
			else
				heroSp=CCSprite:createWithSpriteFrameName(iconStr)
				heroSp:setTag(tag)
				heroSp:setPosition(firstPosX+(2*i-1)*iconWidth*0.5+(i-1)*5,5+heroSp:getContentSize().height*0.5)
				statueInfoBg:addChild(heroSp)
				activeHeroSpTb[i]=heroSp
			end
		end
		self.statueSpTb[sid][4]=activeHeroSpTb
		if unlockLb then
			unlockLb:removeFromParentAndCleanup(true)
			unlockLb=nil
			self.statueSpTb[sid][5]=nil
		end

		if nameLb then
			local buffLv=warStatueVoApi:getWarStatueBuffLv(sid)
			local color=heroVoApi:getHeroColor(buffLv)
			nameLb:setColor(color)
		end

		local activeFlag=false
		for k,hid in pairs(herolist) do
			local flag=warStatueVoApi:getHeroActiveState(sid,hid)
			if flag==1 then
				activeFlag=true
				do break end
			end
		end
		if activeFlag==true then
			tipSp:setVisible(true)
			self:addCanActiveEffect(sid)
		else
			tipSp:setVisible(false)
			self:removeCanActiveEffect(sid)
		end
	else
		if unlockLb==nil then
	        unlockLb=GetTTFLabelWrap(getlocal("functionUnlockStr",{openLv}),G_getLS(20,18),CCSizeMake(220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	        unlockLb:setPosition(statueInfoBg:getContentSize().width/2,unlockLb:getContentSize().height/2+10)
	        unlockLb:setColor(G_ColorRed)
	        statueInfoBg:addChild(unlockLb)
			self.statueSpTb[sid][5]=unlockLb
		end
	end
end

function warStatueDialog:refreshSwitchBtn()
	if self.leftBtn and self.rightBtn then
		if self.curShowPage>1 then
			self.leftBtn:setVisible(true)
			self.leftBtn:setEnabled(true)
		else
			self.leftBtn:setVisible(false)
			self.leftBtn:setEnabled(false)
		end
		if self.curShowPage < self.maxShowPageNum then
			self.rightBtn:setVisible(true)
			self.rightBtn:setEnabled(true)
		else
		    self.rightBtn:setVisible(false)
			self.rightBtn:setEnabled(false)
		end
	end
	self:refreshTip()
end

function warStatueDialog:refreshTip()
	if self.tipSpL then
		local tipFlag=warStatueVoApi:hasHeroCanActivate(1,self.curShowPage)
		if tipFlag == true and self.curShowPage > 1 then
			self.tipSpL:setVisible(true)
		else
			self.tipSpL:setVisible(false)
		end
	end

	if self.tipSpR then
		local tipFlag=warStatueVoApi:hasHeroCanActivate(2,self.curShowPage)
		if tipFlag == true and self.curShowPage < self.maxShowPageNum then
			self.tipSpR:setVisible(true)
		else
			self.tipSpR:setVisible(false)
		end
	end
end

function warStatueDialog:addCanActiveEffect(sid)
	local statueSp=self.statueSpTb[sid][1]
	local lightSp = self.activeEffectTb[sid]
	if lightSp==nil and statueSp then
		local idx=statueSp:getTag()-100
		local ex,ey=statueSp:getContentSize().width/2,25
		lightSp=CCSprite:createWithSpriteFrameName("warstatue_shipBgLight.png")
		lightSp:setPosition(ex,ey)
		statueSp:addChild(lightSp,2)
		self.activeEffectTb[sid]=lightSp

		local acArr=CCArray:create()
		-- 忽隐忽现
        local fade1 = CCFadeTo:create(0.8,55)
        local fade2 = CCFadeTo:create(0.8,255)
		acArr:addObject(fade1)
		acArr:addObject(fade2)

		local seq=CCSequence:create(acArr)
		local repeatAc=CCRepeatForever:create(seq)
		lightSp:runAction(repeatAc)
	end
end

function warStatueDialog:removeCanActiveEffect(sid)
	local lightSp=self.activeEffectTb[sid]
	if lightSp then
		lightSp:removeFromParentAndCleanup(true)
		self.activeEffectTb[sid]=nil
	end
end

function warStatueDialog:showActiveEffect(sid)
	local lightSp = self.activeEffectTb[sid]
	if lightSp then
		local statueSp=tolua.cast(self.statueSpTb[sid][1],"LuaCCScale9Sprite")
		if statueSp then
			lightSp:setVisible(true)
		end
	end
end

function warStatueDialog:hideActiveEffect(sid)
	local lightSp = self.activeEffectTb[sid]
	if lightSp then
		lightSp:setVisible(false)
	end
end

function warStatueDialog:isTouchInArea(x,y)
	if (y>=self.minTouchy and y<=self.maxTouchy) then
		return true
	end
	return false
end

function warStatueDialog:touchEvent(fn,x,y,touch)
	if self:canMove()==false then
		do return end
	end
	if fn=="began" then
		if self.touchEnable==false then
			return false
		end
		table.insert(self.touchArr,touch)
		if SizeOfTable(self.touchArr)>1 then
			self.touchArr={}
			return false
		end
		self.startPos=ccp(x,y)
		return true
	elseif fn=="moved" then

	elseif fn=="ended" then
		self.touchArr={}
        if self:isTouchInArea(self.startPos.x,self.startPos.y)==true and self:isTouchInArea(x,y)==true then
			local moveX=self.startPos.x-x
			if moveX<-self.moveDisX then
	            self:leftStatue(1)
			elseif moveX>self.moveDisX then
	            self:rightStatue(1)
			end
        end
	else
		self.touchArr={}
	end
end

function warStatueDialog:leftStatue(movePageNum,callback,mt)
	if self:canMove()==false then
		do return end
	end
	self.moveFlag=true
	local nextSelectIdx=self.pageSelectIdxTb[self.curShowPage]-1
	if nextSelectIdx<1 then
		nextSelectIdx=self.sc
	end
	self.pageSelectIdxTb[self.curShowPage]=nextSelectIdx
	self:setCurSid()

	local wsc=0
	local orderTb={}
	local pageLayer = self.showPageTb[self.curShowPage]
	for i=1,self.sc do
		local sid=self:getSidByPageAndIdx(self.curShowPage,i)
		local v=self.statueSpTb[sid]
		local statueSp,shadeSp,statueInfoBg=tolua.cast(v[1],"LuaCCScale9Sprite"),tolua.cast(v[2],"CCSprite"),tolua.cast(v[3],"LuaCCScale9Sprite")
		local shadeBgSp = tolua.cast(v[9],"CCSprite")
		if statueSp and shadeSp and shadeBgSp then
			statueInfoBg:setVisible(false)
			self:hideActiveEffect(sid)

			local baseTag=100
			local id=statueSp:getTag()-baseTag
			local targetid=id+1
			if targetid>self.sc then
				targetid=1
			end
			orderTb[sid]=targetid
			wsc=wsc+1
			local moveTime=mt or 0.3
			local targetPos,scale,opacityRatio=ccp(self.displayCfg[targetid][1],self.displayCfg[targetid][2]),self.displayCfg[targetid][3],self.displayCfg[targetid][4]
			local zorder=self.displayCfg[targetid][5]
			local acArr=CCArray:create()
			local moveTo=CCMoveTo:create(moveTime,targetPos)
			local scaleTo=CCScaleTo:create(moveTime,scale)
			acArr:addObject(moveTo)
			acArr:addObject(scaleTo)
            local spawn=CCSpawn:create(acArr)
            statueSp:runAction(spawn)

            local acArr2=CCArray:create()
			local fadeTo=CCFadeTo:create(moveTime,255*opacityRatio)
			acArr2:addObject(fadeTo)

			if wsc==self.sc then
				local function moveEnd()
					if wsc==self.sc then
						movePageNum=movePageNum-1
						for i=1,self.sc do
							local sid=self:getSidByPageAndIdx(self.curShowPage,i)
							local v=self.statueSpTb[sid]
							local statueSp=tolua.cast(v[1],"LuaCCScale9Sprite")
							statueSp:setTag(baseTag+orderTb[sid])
							if movePageNum<=0 then
								self:refreshWarStatueInfo(sid)
								self:showActiveEffect(sid)
							end
						end
						self.moveFlag=false
						if movePageNum<=0 then
							if callback then
								callback()
							end
						else
						self:leftStatue(movePageNum,callback,moveTime)
						end
					end
				end
				local moveEndCallBack=CCCallFunc:create(moveEnd)
				acArr2:addObject(moveEndCallBack)
			end
            local seq2=CCSequence:create(acArr2)
            shadeSp:runAction(seq2)

            local fadeTo2=CCFadeTo:create(moveTime,255*opacityRatio)
            shadeBgSp:runAction(fadeTo2)

            pageLayer:reorderChild(statueSp,zorder)
		end
	end
end

function warStatueDialog:rightStatue(movePageNum,callback,mt)
	if self:canMove()==false then
		do return end
	end
	self.moveFlag=true
	local nextSelectIdx=self.pageSelectIdxTb[self.curShowPage]+1
	if nextSelectIdx>self.sc then
		nextSelectIdx=1
	end
	self.pageSelectIdxTb[self.curShowPage]=nextSelectIdx
	self:setCurSid()
	
	local wsc=0
	local orderTb={}
	local pageLayer = self.showPageTb[self.curShowPage]
	for i=1,self.sc do
		local sid=self:getSidByPageAndIdx(self.curShowPage,i)
		local v=self.statueSpTb[sid]
		local statueSp,shadeSp,statueInfoBg=tolua.cast(v[1],"LuaCCScale9Sprite"),tolua.cast(v[2],"CCSprite"),tolua.cast(v[3],"LuaCCScale9Sprite")
		local shadeBgSp = tolua.cast(v[9],"CCSprite")
		if statueSp and shadeSp and shadeBgSp then
			statueInfoBg:setVisible(false)
			self:hideActiveEffect(sid)

			local baseTag=100
			local id=statueSp:getTag()-baseTag
			local targetid=id-1
			if targetid<1 then
				targetid=self.sc
			end
			orderTb[sid]=targetid
			wsc=wsc+1
			local moveTime=mt or 0.3
			local targetPos,scale,opacityRatio=ccp(self.displayCfg[targetid][1],self.displayCfg[targetid][2]),self.displayCfg[targetid][3],self.displayCfg[targetid][4]
			local zorder=self.displayCfg[targetid][5]

			local acArr=CCArray:create()
			local moveTo=CCMoveTo:create(moveTime,targetPos)
			local scaleTo=CCScaleTo:create(moveTime,scale)
			acArr:addObject(moveTo)
			acArr:addObject(scaleTo)
            local spawn=CCSpawn:create(acArr)
            statueSp:runAction(spawn)

            local acArr2=CCArray:create()
			local fadeTo=CCFadeTo:create(moveTime,255*opacityRatio)
			acArr2:addObject(fadeTo)
			if wsc==self.sc then
				local function moveEnd()
					if wsc==self.sc then
						movePageNum=movePageNum-1
						for i=1,self.sc do
							local sid=self:getSidByPageAndIdx(self.curShowPage,i)
							local v=self.statueSpTb[sid]
							local statueSp=tolua.cast(v[1],"LuaCCScale9Sprite")
							statueSp:setTag(baseTag+orderTb[sid])
							if movePageNum<=0 then
								self:refreshWarStatueInfo(sid)
								self:showActiveEffect(sid)
							end
						end
						self.moveFlag=false
						if movePageNum<=0 then
							if callback then
								callback()
							end
						else
							self:rightStatue(movePageNum,callback,moveTime)
						end
					end
				end
				local moveEndCallBack=CCCallFunc:create(moveEnd)
				acArr2:addObject(moveEndCallBack)
			end
            local seq=CCSequence:create(acArr2)
            shadeSp:runAction(seq)

            local fadeTo2=CCFadeTo:create(moveTime,255*opacityRatio)
            shadeBgSp:runAction(fadeTo2)

            pageLayer:reorderChild(statueSp,zorder)
		end
	end
end

function warStatueDialog:getSidByPageAndIdx(page,idx)
	return "s"..(page-1)*self.sc+idx
end

function warStatueDialog:resetWarStatueShow(sid,idx,callback)
	if idx==1 then
		do return end
	end
	local jumpIdx=0
	if idx<=3 then
		jumpIdx=1-idx
	else
		jumpIdx=1-idx+5
	end
	if jumpIdx<0 then
		self:rightStatue(math.abs(jumpIdx),callback,0.2)
	else
		self:leftStatue(math.abs(jumpIdx),callback,0.2)
	end
end

function warStatueDialog:initBuffDetail()
	self:initBuffList(true)

	local isMoved,cellWidth,cellHeight=false,616,50
	if G_isIphone5()==true or G_isIphoneX() == true then
		cellHeight=60
	end
    local function eventHandler(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local labelSize=20
            if self.selectedTabIndex==0 then
            	local nameStartX = 40
            	for i=1,2 do
		        	local buffId=self.buffShowOrderCfg[idx*2+i]
		        	if buffId==nil or buffEffectCfg[buffId]==nil then
	        			do return cell end
		        	end
		        	local buffShowCfg=buffEffectCfg[buffId]
	            	local nameStr,buffKey,valueStr,nameColor,valueColor=getlocal(buffShowCfg.name or ""),buffShowCfg.key,"",G_ColorBlue,G_ownedColor
	            	if buffKey=="first" or buffKey=="add" or buffKey=="armor" or buffKey=="arp" then --先手值和带兵量不是百分比
						valueStr="+"..(self.battleBuff[buffKey] or 0)
					else
						valueStr="+"..((self.battleBuff[buffKey] or 0)*100).."%"
	            	end
	            	if tonumber(self.battleBuff[buffKey])<=0 then
	            		nameColor,valueColor=G_ColorGray,G_ColorGray
	            	end
	                local nameLb=GetTTFLabelWrap(nameStr,labelSize,CCSizeMake(G_VisibleSizeWidth/2 - nameStartX - 10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                nameLb:setAnchorPoint(ccp(0,0.5))
	                nameLb:setPosition(nameStartX+(i-1)*(G_VisibleSizeWidth/2),cellHeight/2)
	                nameLb:setColor(nameColor)
	                cell:addChild(nameLb)
	                local tmpLb=GetTTFLabel(nameStr,labelSize)
	                local realW=tmpLb:getContentSize().width
	                if realW>nameLb:getContentSize().width then
	                	realW=nameLb:getContentSize().width
	                end
	                local valueLb=GetTTFLabel(valueStr,labelSize)
	                valueLb:setAnchorPoint(ccp(0,0.5))
	                valueLb:setColor(valueColor)
	                valueLb:setPosition(nameLb:getPositionX()+realW+10,cellHeight/2)
	                cell:addChild(valueLb)
            	end
            elseif self.selectedTabIndex==1 then
	          	local buffId=self.buffShowOrderCfg[idx+1]
	        	if buffId==nil or buffEffectCfg[buffId]==nil then
        			do return cell end
	        	end
        		local buffShowCfg=buffEffectCfg[buffId]
            	local nameStr,buffKey=getlocal(buffShowCfg.name or ""),buffShowCfg.key
				local valueStr="+"..((self.skillBuff[buffKey] or 0)*100).."%"
				local nameColor,valueColor=G_ColorBlue,G_ownedColor
				if tonumber(self.skillBuff[buffKey])<=0 then
					nameColor,valueColor=G_ColorGray,G_ColorGray
				end
				local nameStartX = 40
		       	local nameLb=GetTTFLabelWrap(nameStr,labelSize,CCSizeMake(cellWidth-nameStartX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0,0.5))
                nameLb:setPosition(nameStartX,cellHeight/2)
                nameLb:setColor(nameColor)
                cell:addChild(nameLb)

                local tmpLb=GetTTFLabel(nameStr,labelSize)
                local realW=tmpLb:getContentSize().width
                if realW>nameLb:getContentSize().width then
                	realW=nameLb:getContentSize().width
                end
                local valueLb=GetTTFLabel(valueStr,labelSize)
                valueLb:setAnchorPoint(ccp(0,0.5))
                valueLb:setColor(valueColor)
                valueLb:setPosition(nameLb:getPositionX()+realW+10,cellHeight/2)
                cell:addChild(valueLb)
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
    local hd=LuaEventHandler:createHandler(eventHandler)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-680),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    tv:setPosition(0,20)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.detailTv=tv
end

function warStatueDialog:initBuffList(reinitFlag)
	if reinitFlag==true then
		self.battleBuff,self.skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff()
	end
	local bufflist={}
	self.buffShowOrderCfg={}
	if self.selectedTabIndex==0 then
		local buffNum=SizeOfTable(self.battleBuff)
		if buffNum%2>0 then
			self.cellNum=(buffNum/2)+1
		else
			self.cellNum=buffNum/2
		end
		for k,v in pairs(self.battleBuff) do
			local id=buffKeyMatchCodeCfg[k]
			table.insert(self.buffShowOrderCfg,id)
		end
		bufflist=self.battleBuff
	else
		self.cellNum=SizeOfTable(self.skillBuff)
		for k,v in pairs(self.skillBuff) do
			local id=buffKeyMatchCodeCfg[k]
			table.insert(self.buffShowOrderCfg,id)
		end
		bufflist=self.skillBuff
	end
	local function sortFunc(a,b)
		local akey,bkey=buffEffectCfg[a].key,buffEffectCfg[b].key
		local aindex,bindex=(buffEffectCfg[a].index or 0),(buffEffectCfg[b].index or 0)
		local aw,bw=0,0
		if bufflist[akey]~=0 then
			aw=10000
		end
		if bufflist[bkey]~=0 then
			bw=10000
		end
		aw=aw+(1000-aindex)
		bw=bw+(1000-bindex)
		if aw>bw then
			return true
		end
		return false
	end
	table.sort(self.buffShowOrderCfg,sortFunc)
end

function warStatueDialog:refreshBuffDetail(reloadBuffData)
	self:initBuffList(reloadBuffData)
	if self.detailTv then
		self.detailTv:reloadData()
	end
end

function warStatueDialog:doUserHandler()

end

function warStatueDialog:dispose()
    if self.refreshBuffListener then
        eventDispatcher:removeEventListener("warstatue.refresh",self.refreshBuffListener)
        self.refreshBuffListener=nil
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/warStatue/warStatueImages2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/warStatue/warStatueImages2.pvr.ccz")

    G_rp("public/allianceDomain/allianceDomainMiniMap")

	-- 协同中心的图
	G_rp("public/warStatue/coordinationImages")
	G_rp("public/warStatue/coordinationEff")
	
    G_rp("public/allianceDomain/allianceDomainImage2")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceDomain/allianceDomainActive.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/allianceDomainActive.pvr.ccz")
	self.battleBuff=nil
	self.skillBuff=nil
	self.buffShowOrderCfg=nil
	self.statueSpTb=nil
	self.activeEffectTb=nil
	self.cellNum=nil
	self.detailTv=nil
	self.moveFlag=nil
	self.curSid=nil
	self.pageSelectIdxTb=nil
	self.movePageFlag=nil
	self.showPageTb=nil
	self.displayCfg=nil
	self.touchArr=nil
    self.minTouchx,self.maxTouchx=nil,nil
    self.minTouchy,self.maxTouchy=nil,nil
    self.moveDisX=nil
    self.leftBtn=nil
    self.rightBtn=nil
    self.tipSpL=nil
    self.tipSpR=nil
    self.curShowPage,self.maxShowPageNum=nil,nil
end
