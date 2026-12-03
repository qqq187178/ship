vipAndRechargeTabNew={}

function vipAndRechargeTabNew:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.parent=nil
	self.bgLayer=nil
	self.vipRechargeLabel=nil	--显示金币数量与vip等级的label
	self.vipDescLabel=nil	--显示充值多少vip升级的label
	self.vipLevel=nil	--vip等级
	self.vipExp=-1 	--vip经验

	self.gems=-1--0		--现有金币数
	self.layerNum=nil	--层数

	self.topforbidSp=nil 	--顶端遮挡层
	self.tabIndex=0 	--切换按钮的index
	self.switchMenuToggle=nil	--切换按钮
	self.switchMenu=nil
	self.vipTip = nil -- 有可领取的特权礼包的提示

	self.subLayer=nil	--中间显示的layer 充值或vip
	self.subLayerSize=nil  --子layer的size
	self.tabLayer=nil
	
	self.headBg = nil
	self.timerSprite=nil
	self.timerLabel=nil
	self.panelBg = nil

    if  G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008" or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004031" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("efuntw/firstReforRecharge_tw.plist")
    elseif G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
        if G_getCurChoseLanguage()=="de" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/firstReforRecharge_de.plist")
        elseif G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/firstReforRecharge_en.plist")
        elseif G_getCurChoseLanguage()=="nl" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/firstReforRecharge_nl.plist")
        elseif G_getCurChoseLanguage()=="fr" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/firstReforRecharge_fr.plist")
       	elseif G_getCurChoseLanguage()=="es" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/firstReforRecharge_es.plist")
        end
    elseif G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007012" or G_curPlatName()=="9007003" or G_curPlatName()=="9007004" or G_curPlatName()=="9007006"  or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023"  then
        if G_getCurChoseLanguage()=="ja" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ja/firstReforRecharge_ja.plist")
        end
    elseif G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
        if G_getCurChoseLanguage()=="ru" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ru/firstReforRecharge_ru.plist")
        end
    elseif G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" then
        if G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("na/firstReforRecharge_en.plist")
        end
    elseif G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        if G_getCurChoseLanguage()=="ar" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/firstReforRecharge_ar.plist")
        end
    elseif G_curPlatName()=="9014001" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
        if G_getCurChoseLanguage()=="in" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("in/firstReforRecharge_in.plist")
        end
    elseif G_curPlatName()=="9008001" or G_curPlatName()=="9008002" then
        if G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/firstReforRecharge_en.plist")
        elseif G_getCurChoseLanguage()=="tw" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/firstReforRecharge_tw.plist")
        elseif G_getCurChoseLanguage()=="cn" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/firstReforRecharge.plist")
        elseif G_getCurChoseLanguage()=="thai" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/firstReforRecharge_thai.plist")
        end
    elseif G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
        if G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/firstReforRecharge_en.plist")
        elseif G_getCurChoseLanguage()=="tw" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/firstReforRecharge_tw.plist")
        elseif G_getCurChoseLanguage()=="cn" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/firstReforRecharge.plist")
        end
    elseif  G_isKakao()==true then
        if G_getCurChoseLanguage()=="ko" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("koimage/firstReforRecharge_ko.plist")
        end
    else
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/firstReforRecharge.plist")
    end
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/rechargeNewUI.plist")
	--CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/iconGoldImage.plist")

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI/newVipEff.plist")

	return nc
end

function vipAndRechargeTabNew:init(layerNum,parent,size,tabIndex)
	local function refreshListener(event,data)
		if self.bgLayer~=nil and self.parent ~= nil and self.parent:checkCanRefresh() == true then
			self:initYhView()
		end
	end
	self.refreshListener=refreshListener
	eventDispatcher:addEventListener("vipYh.point.refresh",refreshListener)
	self.BoxCanRefresh = true

	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.bgLayer:setContentSize(size)

	-- self.vipLevel=playerVoApi:getVipLevel()
	self.tabIndex=tabIndex
	self.subLayerSize=size

	-- 处理用户特殊要求
	self:doUserHandler()

	local function forbidClick()
	end
	local capInSet1 = CCRect(20, 20, 10, 10);
	local topForbidHeight = 130 -- self.headBg的高度
	if base.dailyvipOpen == 1 then
		topForbidHeight = 170
	end
	self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
	self.topforbidSp:setTouchPriority(-(layerNum-1)*20-5)
	self.topforbidSp:setIsSallow(true)
	self.topforbidSp:setAnchorPoint(ccp(0,0))
	self.topforbidSp:setContentSize(CCSize(self.bgLayer:getContentSize().width,topForbidHeight))
	self.topforbidSp:setPosition(10,self.bgLayer:getContentSize().height-topForbidHeight)
	self.bgLayer:addChild(self.topforbidSp,4)
	self.topforbidSp:setVisible(false)
    
	local subSize = nil
	-- 显示充值界面
	if self.tabIndex == 0 then 
		require "luascript/script/game/scene/gamedialog/vipDialogNew/rechargeTabNew"
		self.panelBg:setVisible(false)
		if base.dailyvipOpen ~= 1 then
			self.addSp:setVisible(false)
		end
		self.tabLayer = rechargeTabNew:new()
		subSize = CCSizeMake(self.subLayerSize.width,self.subLayerSize.height-topForbidHeight)
		if self.yhNode ~= nil then
			self.yhNode:setVisible(false)
		end
	--显示vip界面
	elseif base.dailyvipOpen == 1 then
		require "luascript/script/game/scene/gamedialog/vipDialog/vipTabNew"
		self.panelBg:setVisible(false)
		self.tabLayer = vipTabNew:new()
		subSize = CCSizeMake(G_VisibleSizeWidth,self.subLayerSize.height - topForbidHeight)
		if self.yhNode ~= nil then
			self.yhNode:setVisible(true)
		end
	else
		require "luascript/script/game/scene/gamedialog/vipDialog/vipTab"
		self.panelBg:setVisible(false)
		self.addSp:setVisible(true)
		self.tabLayer = vipTab:new()
		subSize = CCSizeMake(self.subLayerSize.width,self.subLayerSize.height - topForbidHeight)
	end
	self.subLayer = self.tabLayer:init(self.layerNum,self,subSize)

	self.subLayer:setPosition(ccp(0,0))
	self.bgLayer:addChild(self.subLayer,3)

	if G_curPlatName()=="androidlongzhong" or G_curPlatName()=="efunandroid360" or (G_curPlatName()=="efunandroidtw" and G_Version~=nil and G_Version>=2) then
		do
			return nil
		end
	end
	return self.bgLayer
end

-- 处理用户特殊要求
function vipAndRechargeTabNew:doUserHandler()
	-- 切换按钮label字体大小
	local textSize = G_littleBtnSize
	if G_getCurChoseLanguage()=="thai" then
		textSize = 24
	elseif G_getCurChoseLanguage()=="de" then
		textSize = 18
	end
	-- 添加两个layer切换的按钮
	-- Vip按钮触发方法
	local function gotoVipTab()
	end
	-- 充值按钮触发方法
	local function gotoRechargeTab()	
	end
	local size=G_t8
    if G_isLongLanguage() then
        size=20
    end

    local nameStr1 = "rechargeChangeBtn.png"
    local nameStr2 = "rechargeChangeBtn_down.png"
    local nameStr3 = "rechargeHeadBg.png"
    local labelType = nil
    if base.dailyvipOpen == 1 then
    	nameStr1 = "rechargeChangeBtn_daily.png"
    	nameStr2 = "rechargeChangeBtn_daily_down.png"
    	nameStr3 = "rechargeHeadBg_daily.jpg"
    	labelType = 11
    end
	-- 切换vip
	local gotoVipItem = GetButtonItem("vipDaily_goVip.png","vipDaily_goVip.png","vipDaily_goVip.png",gotoVipTab,nil,"",size,nil,labelType)
	-- 切换充值
	local gotoRechargeItem = GetButtonItem("vipDaily_reCharge.png","vipDaily_reCharge.png","vipDaily_reCharge.png",gotoRechargeTab,nil,"",G_t8,nil,labelType)
	-- 切换按钮触发方法
	local function btnChangeHandler()
		local index = self.switchMenuToggle:getSelectedIndex()
		self:changePage(index)
	end

	self.panelBg = CCSprite:createWithSpriteFrameName("rechargePanelBg.png")
	self.panelBg:setScaleX((self.bgLayer:getContentSize().width - 4)/self.panelBg:getContentSize().width)
	self.panelBg:setScaleY((self.bgLayer:getContentSize().height - 4)/self.panelBg:getContentSize().height)
	self.panelBg:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2)
	self.bgLayer:addChild(self.panelBg,1)
	self.panelBg:setVisible(false)
    
    if base.dailyvipOpen~=1 then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    local function nilFunc()
		end
		self.addSp = LuaCCScale9Sprite:create("boatImage/mainUi/activity/activeBgBig.jpg",CCRect(0, 0, 599, 864),CCRect(200, 196, 1, 1),nilFunc)
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    self.addSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
	    self.addSp:setAnchorPoint(ccp(0, 0))
	    self.addSp:setPosition(ccp(0,0))
	    self.bgLayer:addChild(self.addSp,2)
	    self.addSp:setVisible(false)
	end

    self.headBg = CCSprite:createWithSpriteFrameName(nameStr3)
	self.bgLayer:addChild(self.headBg,4)
	self.headBg:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height - self.headBg:getContentSize().height/2)
	self:initYhView()

	local glow1 = CCSprite:createWithSpriteFrameName("vipDaily_vip0.png")
    glow1:setAnchorPoint(ccp(0.5,0.5))
    glow1:setPosition(G_getW(self.headBg)/2, G_getH(self.headBg)-90)
    self.headBg:addChild(glow1)
    G_setBlendFunc(glow1, GL_SRC_ALPHA, GL_ONE)
        
    local g1fun1 = CCFadeTo:create(0,0)
    local g1fun2 = G_getImageSequenceAnimate("vipDaily_vip", 0, 9, 0.1)
    local g1fun3 = CCDelayTime:create(2)
    local g1fadein = CCFadeTo:create(0,255)
    local seq2 = G_getActionSequence({g1fun1,g1fun3,g1fadein,g1fun2,g1fun1})
    glow1:runAction(CCRepeatForever:create(seq2))
	

	-- 切换按钮	充值index=0，充值index=1
	self.switchMenuToggle = CCMenuItemToggle:create(gotoRechargeItem)
	self.switchMenuToggle:addSubItem(gotoVipItem)
	-- 显示btn
	self.switchMenuToggle:setSelectedIndex(1-self.tabIndex)
	self.switchMenuToggle:registerScriptTapHandler(btnChangeHandler)
	self.switchMenuToggle:setAnchorPoint(CCPointMake(1,0))
	self.switchMenuToggle:setPosition(0,0)
	local switchMenu = CCMenu:createWithItem(self.switchMenuToggle)
	switchMenu:setPosition(ccp(self.headBg:getContentSize().width-10,7))
	switchMenu:setTouchPriority(-(self.layerNum-1)*20-6)
	self.headBg:addChild(switchMenu,1)

    if self.vipTip == nil then
		self.vipTip=CCSprite:createWithSpriteFrameName("NumBg.png")
		self.vipTip:setAnchorPoint(ccp(1,1))
		self.vipTip:setPosition(ccp(self.headBg:getContentSize().width-10,120))
		self.vipTip:setOpacity(0)
		self.headBg:addChild(self.vipTip,2)
	end

	if base.dailyvipOpen==1 then
		self.headBg:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height - self.headBg:getContentSize().height/2+11 )
		self.switchMenuToggle:setAnchorPoint(CCPointMake(0.5,0))
		switchMenu:setPosition(ccp(self.headBg:getContentSize().width/2+180,23))
		switchMenu:setAnchorPoint(ccp(0.5,1))
		self.vipTip:setPosition(ccp(self.headBg:getContentSize().width/2+62,71+60))
		self.vipTip:setVisible(false)

		local function toVipShop( tag,object )
			G_goToDialog("vipShop",self.layerNum,nil)
		end

		local boxItem=GetButtonItem("vipShopBox_daily.png","vipShopBox_daily.png","vipShopBox_daily.png",toVipShop,nil,nil,nil)
        local boxBtn=CCMenu:createWithItem(boxItem)
        boxBtn:setAnchorPoint(ccp(0.5,0.5))
		boxBtn:setPosition(ccp(515,70))
        boxBtn:setTouchPriority(-(self.layerNum-1)*20-20)
		boxBtn:setVisible(false)
        self.headBg:addChild(boxBtn)

		--宝箱上加闪光
		G_addOneEff(boxItem, ccp(boxItem:getContentSize().width/2, boxItem:getContentSize().height/2), 10, "vipDaily_light_",{delay=0.1,isblend=true})

		local vipShopLb_Bg = CCSprite:createWithSpriteFrameName("vipshop2title_bg.png")
		vipShopLb_Bg:setAnchorPoint(ccp(0.5,0))
		vipShopLb_Bg:setPosition(ccp(boxItem:getContentSize().width/2+30,10))
		boxItem:addChild(vipShopLb_Bg)

		local VIPShopIcon = CCSprite:createWithSpriteFrameName("VIPShopIcon.png")
		VIPShopIcon:setAnchorPoint(ccp(1,0.5))
		VIPShopIcon:setPosition(ccp(vipShopLb_Bg:getContentSize().width/2-4,vipShopLb_Bg:getContentSize().height/2))
		vipShopLb_Bg:addChild(VIPShopIcon)


		local vipShopLb = GetTTFLabel(getlocal("ac_dresstree_tab2"),G_getLS(20,14))
		vipShopLb:setAnchorPoint(ccp(0,0.5))
		vipShopLb:setPosition(ccp(vipShopLb_Bg:getContentSize().width/2-2,vipShopLb_Bg:getContentSize().height/2))
		vipShopLb_Bg:addChild(vipShopLb)


	end
	self.vipTip:setVisible(false)
	self:tick()
end


function vipAndRechargeTabNew:changePage(index)
	local topForbidHeight = self.bgLayer:getContentSize().height*0.15
	-- 先将子界面移除
	if self.subLayer then
		self.tabLayer:dispose()
		self.subLayer:removeFromParentAndCleanup(true)
		self.subLayer = nil
	end

	local subSize = nil
	-- 点击充值
	if index == 1 then
		self.parent.titleLabel:setString(getlocal("buyGemsTiTle"))
		self.panelBg:setVisible(true)
		if base.dailyvipOpen ~= 1 then
			self.addSp:setVisible(false)
		end
		require "luascript/script/game/scene/gamedialog/vipDialogNew/rechargeTabNew"
		self.tabLayer = rechargeTabNew:new()
		subSize = CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-self.headBg:getContentSize().height)
		if self.yhNode ~= nil then
			self.yhNode:setVisible(true)
		end
	-- 点击vip
	elseif base.dailyvipOpen==1 then
		self.parent.titleLabel:setString(getlocal("vipTitle"))
		self.panelBg:setVisible(false)
		require "luascript/script/game/scene/gamedialog/vipDialog/vipTabNew"
		self.tabLayer = vipTabNew:new()
		subSize = CCSizeMake(G_VisibleSizeWidth,self.bgLayer:getContentSize().height-self.headBg:getContentSize().height) 
		if self.yhNode ~= nil then
			self.yhNode:setVisible(true)
		end
	else
		self.parent.titleLabel:setString(getlocal("vipTitle"))
		self.panelBg:setVisible(false)
		self.addSp:setVisible(true)
		require "luascript/script/game/scene/gamedialog/vipDialog/vipTab"
		self.tabLayer = vipTab:new()
		subSize = CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-self.headBg:getContentSize().height)
	end
	self.subLayer = self.tabLayer:init(self.layerNum,self,subSize)
	self.subLayer:setPosition(ccp(0,0))
	self.bgLayer:addChild(self.subLayer,3)
	
	self.switchMenuToggle:setSelectedIndex(index)
	if index == 1 then
		if vipVoApi:checkIfHasCanGet()==true then
			self.vipTip:setVisible(true)
		else
			self.vipTip:setVisible(false)
		end
	else
		self.vipTip:setVisible(false)
	end
end


function vipAndRechargeTabNew:tick()

	if self.headBg == nil then

		do
		    return
		end
	end
	local vipExp=playerVoApi:getVipExp()

	if vipExp ~= self.vipExp and self.vipExp ~= -1 then
		self:updateProgramTimer()
	end
	
	self:updateGemShow()
	self:updateVipExp()
	self:updateVipShow()
	if self.tabLayer then
		self.tabLayer:tick()
	end

	local dailyData = vipVoApi:getDailyVdata()
	local cdStr = G_getTimeStr((G_getWeeTs(dailyData[1])+24*60*60)-base.serverTime)
	if (G_getWeeTs(dailyData[1])+24*60*60)-base.serverTime < 0 and self.BoxCanRefresh == true then
		vipVoApi:zcRefresh()
		self.BoxCanRefresh = false
		if self.yhLb1 ~= nil and self.yhLb2 ~= nil then
			--self.yhLb1:setString(getlocal("vipYh_lb1",{dailyData[2]}))
			local viewDay = dailyData[2]
			if viewDay > #playerCfg.dailyVScore then
				viewDay = #playerCfg.dailyVScore
			end
			--self.yhLb2:setString(getlocal("vipYh_lb2",{playerCfg.dailyVScore[viewDay]}))
		end
	end
	if self ~= nil and self.cdLb ~= nil and self.showCdLb == true then
		self.cdLb:setString(cdStr)
	end
end

function vipAndRechargeTabNew:updateGemShow()
	if self.gems~=playerVoApi:getGems() then
		-- 显示钻石数量
		self.gems=playerVoApi:getGems()
		-- local vipRechargeStr = getlocal("have")..playerVoApi:getGems().."  "..getlocal("curVipLevel",{playerVoApi:getVipLevel()})
		local vipRechargeStr = ""..playerVoApi:getGems()
		if self.vipRechargeLabel==nil then
			local fontSize = G_textSize
			if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then 
				fontSize = 22
			end

			self.vipRechargeLabel=GetTTFLabel(vipRechargeStr,G_t11)
			self.vipRechargeLabel:setAnchorPoint(ccp(0,0.5))
			self.vipRechargeLabel:setPosition(ccp(self.headBg:getContentSize().width - 80,self.headBg:getContentSize().height-20))
			self.headBg:addChild(self.vipRechargeLabel)

			self.goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
		    self.goldSp:setAnchorPoint(ccp(1,0.5))
		    self.goldSp:setPosition(ccp(self.headBg:getContentSize().width - 85 - self.vipRechargeLabel:getContentSize().width/2,self.headBg:getContentSize().height-20-self.vipRechargeLabel:getContentSize().height/2))
		    self.headBg:addChild(self.goldSp)
		    if base.dailyvipOpen == 1 then
		    	self.vipRechargeLabel:setPosition(ccp(40,20))
		    	self.goldSp:setPosition(ccp(40,20))
		    end
		else
			self.vipRechargeLabel:setString(vipRechargeStr)
		    self.goldSp:setPosition(ccp(self.headBg:getContentSize().width - 85 - self.vipRechargeLabel:getContentSize().width/2,self.headBg:getContentSize().height-20-self.vipRechargeLabel:getContentSize().height/2))
		    if base.dailyvipOpen == 1 then
		    	self.goldSp:setPosition(ccp(40,20))
		    end
		end
		self:updateProgramTimer()
	end
end

function vipAndRechargeTabNew:updateProgramTimer()
	local percentage=0
    local vipLevelCfg=Split(playerCfg.vipLevel,",")
    local gem4vipCfg=Split(playerCfg.gem4vip,",")

    local vipLevel=playerVoApi:getVipLevel()
    
    local nextLevelGems=0
    local needGems = 0
    if tostring(vipLevel) == tostring(vipLevelCfg[SizeOfTable(vipLevelCfg)]) then
      percentage=1
    else
      local curLevelGems=0
      if vipLevel>0 then
        curLevelGems=gem4vipCfg[vipLevel]
      end
      nextLevelGems=gem4vipCfg[vipLevel+1]
      local needGems=nextLevelGems-curLevelGems
      local buyGems=playerVoApi:getVipExp()-curLevelGems
      percentage=buyGems/needGems
    end
    if percentage<0 then
      percentage=0
    end
    if percentage>1 then
      percentage=1
    end
    local precentStr = getlocal("scheduleChapter",{playerVoApi:getVipExp(),nextLevelGems})
	if tostring(vipLevel) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
		precentStr = getlocal("infoStation_mInfo_max")
	end
    local processName1 = "rechargeProcessBg.png"
    local processName2 = "rechargeProcessBar.png"
    local pos = ccp(250,30)
    if base.dailyvipOpen == 1 then
    	processName1 = "rechargeProcessBg_daily.png"
    	processName2 = "rechargeProcessBar_daily.png"
    	pos = ccp(G_VisibleSizeWidth/2,40)
   	end
	if self.timerSprite==nil then
	    AddProgramTimer(self.headBg,pos,10,13,precentStr,processName1,processName2,11)
	    self.timerSprite = tolua.cast(self.headBg:getChildByTag(10),"CCProgressTimer")
	    self.timerLabel = tolua.cast(self.timerSprite:getChildByTag(13),"CCLabelTTF")
		self.timerLabel:setColor(ccc3(123, 62, 14))
		G_addSp(self.timerSprite, ccp(10,G_getH(self.timerSprite)/2), "vipPointSp.png", {anchorCcp=ccp(1,0.5),scale=0.6})
	end
	self.timerSprite:setPercentage(percentage*100)
	self.timerLabel:setString(precentStr)
    if tonumber(vipLevel) >= tonumber(playerVoApi:getMaxLvByKey("maxVip")) then
       self.timerSprite:setPercentage(100)
    end
end


function vipAndRechargeTabNew:updateVipExp()
	local buygems=playerVoApi:getBuygems()
	local vipExp=playerVoApi:getVipExp()

	if self.vipExp~=vipExp then
		self.vipExp=vipExp	
		local vipLevel=playerVoApi:getVipLevel()
		-- local vipLevelCfg=Split(playerCfg.vipLevel,",")
		local gem4vipCfg=Split(playerCfg.gem4vip,",")

		local vipStr = ""
		if tostring(vipLevel) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
			vipStr = getlocal("richMan")
		else
			local nextVip=vipLevel+1
			local nextGem=gem4vipCfg[nextVip]
			local needGem=nextGem-self.vipExp
			--vipStr = getlocal("currentVip",{vipLevel})
			vipStr = vipStr..getlocal("nextVip",{needGem,nextVip})
		end
		if self.vipDescLabel==nil then
			local way = kCCTextAlignmentLeft
			if base.dailyvipOpen == 1 then
				way = kCCVerticalTextAlignmentCenter
			end
			self.vipDescLabel=GetTTFLabelWrap(vipStr,G_getLS(18,15),CCSizeMake(self.headBg:getContentSize().width-200,0),way,kCCVerticalTextAlignmentBottom)--GetTTFLabel(vipStr,25)
			self.vipDescLabel:setAnchorPoint(ccp(0.5,0))
			self.vipDescLabel:setPosition(ccp(self.headBg:getContentSize().width/2,self.headBg:getContentSize().height/2))
			self.headBg:addChild(self.vipDescLabel)
			if base.dailyvipOpen == 1 then
				self.vipDescLabel:setAnchorPoint(CCPointMake(0.5,0))
				self.vipDescLabel:setPosition(ccp(self.headBg:getContentSize().width/2,60))
				self.vipDescLabel:setColor(G_PropertyColor23)
			end
		else
 			self.vipDescLabel:setString(vipStr)
		end
	end

	local gem4vipCfg=Split(playerCfg.gem4vip,",")
	local nextVip=playerVoApi:getVipLevel()+1

	if nextVip > playerVoApi:getMaxLvByKey("maxVip") then
		do return end
	end
    local nextGem=gem4vipCfg[nextVip]
    local needGem=nextGem-self.vipExp
	if needGem<0 and playerVoApi:getVipLevel()<playerVoApi:getMaxLvByKey("maxVip") then
    	local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then

            	-- 刷新vip升级描述
                local nextVip=playerVoApi:getVipLevel()+1
		        local nextGem=gem4vipCfg[nextVip]
		        local needGem=nextGem-self.vipExp

		        local vipStr = ""
		        vipStr = vipStr..getlocal("nextVip",{needGem,nextVip})
		        if tostring(playerVoApi:getVipLevel()) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
			        vipStr = getlocal("richMan")
			    end
		        self.vipDescLabel:setString(vipStr)
                
                -- 刷新当前拥有的钻石数
		        local vipRechargeStr = ""..playerVoApi:getGems()
		        self.vipRechargeLabel:setString(vipRechargeStr)
                
                -- 刷新进度条
                self:updateProgramTimer()
                -- 刷新vip图标
		        self:updateVipShow()
            end
        end
    	socketHelper:userefvip(callback)
    end 
end

function vipAndRechargeTabNew:updateVipShow()
	local currentVip = playerVoApi:getVipLevel()
	if self.vipLevel~= currentVip then
		if self.vipLevelIcon then
            self.vipLevelIcon:removeFromParentAndCleanup(true)
            self.vipLevelIcon = nil
		end
		self.vipLevelIcon=CCSprite:createWithSpriteFrameName("Vip"..currentVip..".png")
		self.vipLevelIcon:setAnchorPoint(ccp(0.5,0.5))
		self.vipLevelIcon:setPosition(-70,30)
		self.headBg:addChild(self.vipLevelIcon)
		if base.dailyvipOpen == 1 then
			--左上角VIP图标底
			self.vipLevelIcon:setAnchorPoint(ccp(0.5,1))
			self.vipLevelIcon:setPosition(G_getW(self.headBg)/2,self.headBg:getContentSize().height-5)

			-- if self.vipLevelNum1 then
	        --     self.vipLevelNum1:removeFromParentAndCleanup(true)
	        --     self.vipLevelNum1 = nil
			-- end
			-- if self.vipLevelNum2 then
	        --     self.vipLevelNum2:removeFromParentAndCleanup(true)
	        --     self.vipLevelNum2 = nil
			-- end
			-- if currentVip<10 then
			-- 	self.vipLevelNum1=CCSprite:createWithSpriteFrameName("vipDaily_number_"..currentVip..".png")
			-- 	self.vipLevelNum1:setAnchorPoint(ccp(0.5,1))
			-- 	self.vipLevelNum1:setPosition(ccp(87,self.headBg:getContentSize().height/2+45))
			-- 	self.headBg:addChild(self.vipLevelNum1)
			-- else
			-- 	local str1 = math.floor(currentVip/10)
			-- 	local str2 = currentVip%10
			-- 	self.vipLevelNum1=CCSprite:createWithSpriteFrameName("vipDaily_number_"..str1..".png")
			-- 	self.vipLevelNum1:setAnchorPoint(ccp(1,1))
			-- 	self.vipLevelNum1:setPosition(80,self.headBg:getContentSize().height/2+45)
			-- 	self.headBg:addChild(self.vipLevelNum1)

			-- 	self.vipLevelNum2=CCSprite:createWithSpriteFrameName("vipDaily_number_"..str2..".png")
			-- 	self.vipLevelNum2:setAnchorPoint(ccp(0,1))
			-- 	self.vipLevelNum2:setPosition(80,self.headBg:getContentSize().height/2+45)
			-- 	self.headBg:addChild(self.vipLevelNum2)

			-- 	if str2 == 1 then
			-- 		self.vipLevelNum2:setPosition(88,self.headBg:getContentSize().height/2+45)
			-- 	end
			-- end


			
		end
		
		if self.vipLevel then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vipLevelUp",{currentVip}),28)
	    end
	    self.vipLevel=playerVoApi:getVipLevel()
	end
end

function vipAndRechargeTabNew:initYhView()--vip优化的界面
	local dailyData = vipVoApi:getDailyVdata()

	if self.yhNode ~= nil then
		self.yhNode:removeFromParentAndCleanup(true)
		self.yhNode = nil
	end
	self.yhNode = CCNode:create()
	self.yhNode:setAnchorPoint(ccp(0,0))
	self.yhNode:setPosition(0,-100)
	self.headBg:addChild(self.yhNode,2)

	local yhBkg = CCSprite:createWithSpriteFrameName("newVip_yhBoxBg.jpg")
	yhBkg:setAnchorPoint(ccp(0.5, 0))
	yhBkg:setPosition(ccp(G_SW/2,2))
	yhBkg:setOpacity(0)
	self.yhNode:addChild(yhBkg,1)
	G_addInfoBtn(yhBkg, self.layerNum+1, ccp(G_SW-5,G_getH(yhBkg)+235), 4, "vipYh_info", {anchorCcp=ccp(1,1),touchNum=9,paramTb={{nil},{playerCfg.dailyVScore[#playerCfg.dailyVScore]}}})

	local lb2Param = dailyData[2]
	if lb2Param > #playerCfg.dailyVScore then
		lb2Param = #playerCfg.dailyVScore
	end
	self.yhLb1 = G_addLb(self.yhNode, ccp(10,320), getlocal("vipYh_lb1",{dailyData[2]}), G_getLS(20,14), {anchorCcp=ccp(0,0.5),fColor=G_PropertyColor23})
	self.yhLb2 = G_addLb(self.yhNode, ccp(10,290), getlocal("vipYh_lb2",{playerCfg.dailyVScore[lb2Param]}), G_getLS(20,14), {anchorCcp=ccp(0,0.5),fColor=G_PropertyColor23})
	local vipPointSp = G_addSp(self.yhNode, ccp(G_getW(self.yhLb2)+10,290), "vipPoint.png", {anchorCcp=ccp(0,0.5),scale=0.5})
	local vipPointNumLb = G_addLb(self.yhNode, ccp(10+G_getW(self.yhLb2) + G_getW(vipPointSp)*0.5,290), getlocal("alliance_email_content93",{playerCfg.dailyVScore[lb2Param]}), G_getLS(20,14), {anchorCcp=ccp(0,0.5),fColor=G_PropertyColor23})


	local cdStr = G_getTimeStr((G_getWeeTs(dailyData[1])+24*60*60)-base.serverTime)
	if (G_getWeeTs(dailyData[1])+24*60*60)-base.serverTime < 0 then
		cdStr = G_getTimeStr(0)
	end
	--self.boxCountDownLb = G_addLb(parent, posTb, str, fsize, ptb)
	local boxState = 1 -- 1可领 2已领
	local boxPic = "vipDaily_dBox1.png"
	local boxYPos = 0
	if dailyData[2] <= dailyData[3] then
		boxState = 2
	end
	if boxState == 2 then
		boxPic = "vipDaily_dBox2.png"
		boxYPos = 0
	end
	local function boxFun()
		if boxState == 2 then
			return
		end
		--领点数
		local function realSwitchSubTab(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true and sData.data.userinfo and sData.data.userinfo.flags and sData.data.userinfo.flags.dailyVInfo then
				vipVoApi:getDailyVInfo(sData.data.userinfo.flags.dailyVInfo)
				playerVo:initWithData(sData.data.userinfo)
				self:initYhView()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vipYh_lb3",{playerCfg.dailyVScore[lb2Param]}),30)
			end
		end
		socketHelper:vipYh_reward(realSwitchSubTab)
	end
	local boxBtn = G_addBtn(self.yhNode, self.layerNum+1, ccp(G_SW-20,200+boxYPos), "", boxPic, boxPic, boxFun, {anchorCcp=ccp(1,1),scale=1,childNum=3,touchNum=10})

	if boxState == 2 then
		self.cdLb = G_addLb(boxBtn, ccp(G_getW(boxBtn)/2,52), cdStr, G_getLS(20,20), {anchorCcp=ccp(0.5,1),fColor=G_PropertyColor18,scale=1})
		self.showCdLb = true
	else
		self.showCdLb = false

		local glow2 = CCSprite:createWithSpriteFrameName("vipDaily_box0.png")
    	glow2:setAnchorPoint(ccp(0.5,0.5))
    	glow2:setPosition(G_getW(boxBtn)/2, G_getH(boxBtn)/2)
    	boxBtn:addChild(glow2)
    	G_setBlendFunc(glow2, GL_SRC_ALPHA, GL_ONE)
        
    	local g2fun1 = CCFadeTo:create(0,0)
    	local g2fun2 = G_getImageSequenceAnimate("vipDaily_box", 0, 9, 0.1)
    	local g2fun3 = CCDelayTime:create(1)
    	local g2fadein = CCFadeTo:create(0,255)
    	local seq3 = G_getActionSequence({g2fun1,g2fun3,g2fadein,g2fun2,g2fun1,g2fun3})
    	glow2:runAction(CCRepeatForever:create(seq3))
	end

end

-- function vipAndRechargeTabNew:addGiftFlicker(giftBox,lightSp,lightSp1)
-- 	local acRotate = CCRotateBy:create(1,90)
-- 	local acForever = CCRepeatForever:create(acRotate)
-- 	lightSp:runAction(acForever)
  
-- 	local acRotate1 = CCRotateBy:create(1,-90)
-- 	local acForever1 = CCRepeatForever:create(acRotate1)
-- 	lightSp1:runAction(acForever1)
  
-- end

function vipAndRechargeTabNew:dispose()
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/rechargeNewUI.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/newUI/newVipEff.plist")

    if  G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008" or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004031" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("efuntw/firstReforRecharge_tw.plist")
    elseif G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
        if G_getCurChoseLanguage()=="de" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("movgade/firstReforRecharge_de.plist")
        elseif G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("movgade/firstReforRecharge_en.plist")
        elseif G_getCurChoseLanguage()=="nl" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("movgade/firstReforRecharge_nl.plist")
        elseif G_getCurChoseLanguage()=="fr" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("movgade/firstReforRecharge_fr.plist")
        elseif G_getCurChoseLanguage()=="es" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("movgade/firstReforRecharge_es.plist")
        end
    elseif G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007012" or G_curPlatName()=="9007003" or G_curPlatName()=="9007004" or G_curPlatName()=="9007006"  or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023"  then
        if G_getCurChoseLanguage()=="ja" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ja/firstReforRecharge_ja.plist")
        end
    elseif G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
        if G_getCurChoseLanguage()=="ru" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ru/firstReforRecharge_ru.plist")
        end
    elseif  G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" then
        if G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("na/firstReforRecharge_en.plist")
        end
    elseif G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        if G_getCurChoseLanguage()=="ar" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/firstReforRecharge_ar.plist")
        end
    elseif G_curPlatName()=="9014001" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
        if G_getCurChoseLanguage()=="in" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("in/firstReforRecharge_in.plist")
        end
    elseif G_curPlatName()=="9008001" or G_curPlatName()=="9008002" then
        if G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("dny/firstReforRecharge_en.plist")
        elseif G_getCurChoseLanguage()=="tw" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("dny/firstReforRecharge_tw.plist")
        elseif G_getCurChoseLanguage()=="cn" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/firstReforRecharge.plist")
        elseif G_getCurChoseLanguage()=="thai" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("dny/firstReforRecharge_thai.plist")
        end
    elseif G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
        if G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("dny/firstReforRecharge_en.plist")
        elseif G_getCurChoseLanguage()=="tw" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("dny/firstReforRecharge_tw.plist")
        elseif G_getCurChoseLanguage()=="cn" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/firstReforRecharge.plist")
        end
    elseif  G_isKakao()==true then
        if G_getCurChoseLanguage()=="ko" then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("koimage/firstReforRecharge_ko.plist")
        end
    else
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/firstReforRecharge.plist")
    end

	self.parent=nil
	self.bgLayer=nil
	self.vipRechargeLabel=nil
	self.vipDescLabel=nil
	self.vipLevel=nil
	self.vipExp=nil

	self.layerNum=nil
	self.gems=nil
	
	self.topforbidSp=nil
	self.tabIndex=0 	--切换按钮的index
	self.switchMenuToggle=nil	--切换按钮
	self.switchMenu=nil
	self.vipTip=nil

	self.subLayer=nil	--中间显示的layer 充值或vip
	self.subLayerSize=nil  --子layer的size

	self.headBg = nil
	self.timerSprite=nil
	self.timerLabel=nil
	self.panelBg = nil
	self.addSp = nil

	eventDispatcher:removeEventListener("vipYh.point.refresh",self.refreshListener)

	if self.tabLayer and self.tabLayer.dispose then
    	self.tabLayer:dispose()
		self.tabLayer=nil
	end
end
