vipAndRechargeTab={}

function vipAndRechargeTab:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/game/scene/gamedialog/vipDialog/rechargeTab"
	require "luascript/script/game/scene/gamedialog/vipDialog/vipTab"
	
	self.parent=nil
	self.bgLayer=nil
	self.vipRechargeLabel=nil	--显示金币数量与vip等级的label
	self.vipDescLabel=nil	--显示充值多少vip升级的label
	self.vipLevel=nil	--vip等级
	self.vipExp=-1 	--vip经验

	self.gems=0		--现有金币数
	self.layerNum=nil	--层数

	self.topforbidSp=nil 	--顶端遮挡层
	self.tabIndex=0 	--切换按钮的index
	self.switchMenuToggle=nil	--切换按钮
	self.switchMenu=nil
	self.vipTip = nil -- 有可领取的特权礼包的提示

	self.subLayer=nil	--中间显示的layer 充值或vip
	self.subLayerSize=nil  --子layer的size
	self.layerDiffX=0   --子layer在X轴偏移距离 
	self.tabLayer=nil
    
	self.vipTabTb = nil -- VIP 页面的按钮

	--CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/iconGoldImage.plist")

	return nc
end

function vipAndRechargeTab:init(layerNum,parent,size,tabIndex,vipTabTb)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.bgLayer:setContentSize(size)
	
	self.vipLevel=playerVoApi:getVipLevel()
	self.tabIndex=tabIndex
	self.subLayerSize=size
	self.vipTabTb = vipTabTb

	-- 处理用户特殊要求
	self:doUserHandler()

	local function forbidClick()
	end
	local capInSet1 = CCRect(20, 20, 10, 10);
	local topForbidHeight = self.bgLayer:getContentSize().height*0.15
	self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
	self.topforbidSp:setTouchPriority(-(layerNum-1)*20-5)
	self.topforbidSp:setIsSallow(true)
	self.topforbidSp:setAnchorPoint(ccp(0,0))
	self.topforbidSp:setContentSize(CCSize(self.bgLayer:getContentSize().width,topForbidHeight))
	self.topforbidSp:setPosition(10,self.bgLayer:getContentSize().height-topForbidHeight)
	self.bgLayer:addChild(self.topforbidSp)
	self.topforbidSp:setVisible(false)
    
    local tabTb = nil
	local subSize = nil
	self.layerDiffX = 0
	-- 显示充值界面
	if self.tabIndex == 0 then 
		self.tabLayer = rechargeTab:new()
		subSize = CCSizeMake(self.subLayerSize.width+20,self.subLayerSize.height-topForbidHeight)
	--显示vip界面
	else
		tabTb = self.vipTabTb
		self.tabLayer = vipTab:new()
		subSize = CCSizeMake(self.subLayerSize.width-20,self.subLayerSize.height - topForbidHeight)
		self.layerDiffX = 20
	end
	if tabTb ~= nil then
		self.subLayer = self.tabLayer:init(self.layerNum,self,subSize,tabTb)
	else
		self.subLayer = self.tabLayer:init(self.layerNum,self,subSize)
	end

	self.subLayer:setPosition(ccp(self.layerDiffX,0))
	self.bgLayer:addChild(self.subLayer,1)

	if G_curPlatName()=="androidlongzhong" or G_curPlatName()=="efunandroid360" or (G_curPlatName()=="efunandroidtw" and G_Version~=nil and G_Version>=2) then
		do
			return nil
		end
	end
    if platCfg.platCfgAppid[G_curPlatName()]==10315 or platCfg.platCfgAppid[G_curPlatName()]==10215 or platCfg.platCfgAppid[G_curPlatName()]==10615 or platCfg.platCfgAppid[G_curPlatName()]==11815  or platCfg.platCfgAppid[G_curPlatName()]==1028 then
        local url="http://tank-android-01.raysns.com/tankheroclient/clickpage.php?uid="..(playerVoApi:getUid()==nil and 0 or playerVoApi:getUid()).."&appid="..platCfg.platCfgAppid[G_curPlatName()].."&tm="..base.serverTime.."&tp=page"
        HttpRequestHelper:sendAsynHttpRequest(url,"")
        print("发送了*****",url)

    end
	return self.bgLayer
end

-- 处理用户特殊要求
function vipAndRechargeTab:doUserHandler()
	-- 切换按钮label字体大小
	local textSize = 29
	if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
		textSize=20
	end
	-- 添加两个layer切换的按钮
	-- Vip按钮触发方法
	local function gotoVipTab()
	end
	-- 充值按钮触发方法
	local function gotoRechargeTab()	
	end
	-- 切换vip
	local gotoVipItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoVipTab,nil,getlocal("gotoVip"),textSize)
	-- 切换充值
	local gotoRechargeItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoRechargeTab,nil,getlocal("gem"),textSize)
	-- 切换按钮触发方法
	local function btnChangeHandler()
		local index = self.switchMenuToggle:getSelectedIndex()
		self:changePage(index)
	end
	

	-- 切换按钮	充值index=0，充值index=1
	self.switchMenuToggle = CCMenuItemToggle:create(gotoRechargeItem)
	self.switchMenuToggle:addSubItem(gotoVipItem)
	-- 根据tabIndex，显示btn
	self.switchMenuToggle:setSelectedIndex(1-self.tabIndex)
	self.switchMenuToggle:registerScriptTapHandler(btnChangeHandler)
	self.switchMenuToggle:setAnchorPoint(CCPointMake(0,0))
	self.switchMenuToggle:setPosition(0,0)
	self.switchMenu = CCMenu:createWithItem(self.switchMenuToggle)
	self.switchMenu:setPosition(ccp(self.bgLayer:getContentSize().width-gotoRechargeItem:getContentSize().width*1.2,self.bgLayer:getContentSize().height-gotoRechargeItem:getContentSize().height*1.5))
	self.switchMenu:setTouchPriority(-(self.layerNum-1)*20-6)
	self.bgLayer:addChild(self.switchMenu,1)

    if self.vipTip == nil then
		self.vipTip=CCSprite:createWithSpriteFrameName("NumBg.png")--IconTip.png
		self.vipTip:setPosition(ccp(self.bgLayer:getContentSize().width-gotoRechargeItem:getContentSize().width*0.2-10,self.bgLayer:getContentSize().height-gotoRechargeItem:getContentSize().height*0.5-10))
		self.bgLayer:addChild(self.vipTip,2)
	end

	if self.tabIndex == 0 then
		if vipVoApi:checkIfHasCanGet()==true then
			self.vipTip:setVisible(true)
		else
			self.vipTip:setVisible(false)
		end
	else
		self.vipTip:setVisible(false)
	end
	self:tick()
end


function vipAndRechargeTab:changePage(index)
	self.layerDiffX = 0
	local topForbidHeight = self.bgLayer:getContentSize().height*0.15
	-- 先将子界面移除
	self.subLayer:removeFromParentAndCleanup(true)
	self.subLayer = nil
	local subSize = nil
	local tabTb = nil
	-- 点击充值
	if index == 1 then
		self.parent.titleLabel:setString(getlocal("buyGemsTiTle"))
		self.tabLayer = rechargeTab:new()
		subSize = CCSizeMake(self.subLayerSize.width+20,self.subLayerSize.height-topForbidHeight)
	-- 点击vip
	else
		tabTb = self.vipTabTb
		self.parent.titleLabel:setString(getlocal("vipTitle"))
		self.tabLayer = vipTab:new()
		subSize = CCSizeMake(self.subLayerSize.width-20,(self.subLayerSize.height-topForbidHeight))
		self.layerDiffX = 20
	end
	if tabTb ~= nil then
		self.subLayer = self.tabLayer:init(self.layerNum,self,subSize,tabTb)
	else
		self.subLayer = self.tabLayer:init(self.layerNum,self,subSize)
	end
	self.subLayer:setPosition(ccp(self.layerDiffX,0))
	self.bgLayer:addChild(self.subLayer,1)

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


function vipAndRechargeTab:tick()
	local labelPosY = 43
	if(base.monthlyCardOpen==1 and platCfg.monthlyCardCfg[G_curPlatName()])then
		labelPosY = 15
	end
	
	if self.gems~=playerVoApi:getGems() then
		self.gems=playerVoApi:getGems()
		local vipRechargeStr = getlocal("have")..playerVoApi:getGems().."  "..getlocal("curVipLevel",{playerVoApi:getVipLevel()})
		if self.vipRechargeLabel==nil then
			local fontSize = 25
			if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then 
				fontSize = 22
			end
			self.vipRechargeLabel=GetTTFLabelWrap(vipRechargeStr,fontSize,CCSizeMake(25*20, 30*6),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			self.vipRechargeLabel:setAnchorPoint(ccp(0,1))
			local posX = 30 
			if G_getCurChoseLanguage()=="ar" then
				posX = -130
			end
			self.vipRechargeLabel:setPosition(ccp(posX,self.bgLayer:getContentSize().height-labelPosY))
			self.bgLayer:addChild(self.vipRechargeLabel,1)
		else
			self.vipRechargeLabel:setString(vipRechargeStr)
		end
	end
	
	local buygems=playerVoApi:getBuygems()
	local vipExp=playerVoApi:getVipExp()
	if self.vipExp~=vipExp then
		self.vipExp=vipExp	
		local vipLevel=playerVoApi:getVipLevel()
		local vipLevelCfg=Split(playerCfg.vipLevel,",")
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
			self.vipDescLabel=GetTTFLabelWrap(vipStr,25,CCSizeMake(25*15, 30*5),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			self.vipDescLabel:setAnchorPoint(ccp(0,1))
			self.vipDescLabel:setPosition(ccp(30,self.bgLayer:getContentSize().height-labelPosY-40))
			self.bgLayer:addChild(self.vipDescLabel,1)
		else
 			self.vipDescLabel:setString(vipStr)
		end
	end

	local gem4vipCfg=Split(playerCfg.gem4vip,",")
	local nextVip=playerVoApi:getVipLevel()+1
    local nextGem=gem4vipCfg[nextVip]
    local needGem=nextGem-self.vipExp
	if needGem<0 and playerVoApi:getVipLevel()<playerVoApi:getMaxLvByKey("maxVip") then
    	local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local nextVip=playerVoApi:getVipLevel()+1
		        local nextGem=gem4vipCfg[nextVip]
		        local needGem=nextGem-self.vipExp
		        local vipStr = ""
		        vipStr = vipStr..getlocal("nextVip",{needGem,nextVip})
		        if tostring(playerVoApi:getVipLevel()) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
			        vipStr = getlocal("richMan")
			    end
		        self.vipDescLabel:setString(vipStr)
		        local vipRechargeStr = getlocal("have")..playerVoApi:getGems().."  "..getlocal("curVipLevel",{playerVoApi:getVipLevel()})
		        self.vipRechargeLabel:setString(vipRechargeStr)

            end
        end
    	socketHelper:userefvip(callback)
    end
	
	if self.vipLevel and self.vipLevel~=playerVoApi:getVipLevel() then
		self.vipLevel=playerVoApi:getVipLevel()
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vipLevelUp",{playerVoApi:getVipLevel()}),28)
	end
	
	if self.tabLayer then
		self.tabLayer:tick()
	end

end

function vipAndRechargeTab:dispose()
	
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
	self.layerDiffX=0 
    
    if self.tabLayer and self.tabLayer.dispose then
    	self.tabLayer:dispose()
		self.tabLayer=nil
	end
end