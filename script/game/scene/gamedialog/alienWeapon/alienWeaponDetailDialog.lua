--异星武器详细信息面板（升级和进阶入口）
alienWeaponDetailDialog=commonDialog:new()

function alienWeaponDetailDialog:new(WID,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.pageList=nil

    self.selectedWeaponID = WID --当前页面选择显示的武器ID

    self.selectedPageIndex = nil --当前显示的页面的Index

    self.strongLb = nil
    self.skillInfoLayer = nil
    self.skillName = nil
    self.skillDesc = nil
    self.noSkill = nil
    self.attInfoLayer = nil
    self.attTv = nil

    self.skillHeight = nil --技能区域的高度

    self.upgradeIcon = nil
    self.advanceIcon = nil

    self.decomposeItem = nil

    nc.parent = parent

    return nc
end

function alienWeaponDetailDialog:doUserHandler()
	self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, G_VisibleSizeHeight-115))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
	self:initPage()
	self:initBtns()
	if G_isIphoneX() == true then
		self.skillHeight = 250
	elseif (G_isIphone5()) then
    	self.skillHeight = 200
    else
    	self.skillHeight = 150
    end 
	    
	self:showDetail(true)
end

function alienWeaponDetailDialog:initPage()

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.pageBg = CCSprite:create("public/alienWeapon/alienWeapon_DetailBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.pageBg:setAnchorPoint(ccp(0.5,1))
    self.pageBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-90))
    self.bgLayer:addChild(self.pageBg,2)



    local function showInfo()
		PlayEffect(audioCfg.mouseClick)
		local tabStr={" ",getlocal("alienWeapon_des_"..self.selectedWeaponID)," "}
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
		sceneGame:addChild(dialog,self.layerNum+1) 
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
	local infoBtn = CCMenu:createWithItem(infoItem)
	infoBtn:setPosition(ccp(self.pageBg:getContentSize().width - 40,self.pageBg:getContentSize().height - 40))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.pageBg:addChild(infoBtn)


	
	local bgSize = CCSizeMake(self.pageBg:getContentSize().width - 60, self.pageBg:getContentSize().height)
    local tabLayerY = 0
	local weaponList = alienWeaponVoApi:getWeaponListForShow()
	local len = SizeOfTable(weaponList)
    self.pageList={}
    self.selectedPageIndex=1--初始显示
    local wID,wVo
	for i=1,len do
		local tabLayer = CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
        tabLayer:setContentSize(bgSize)

        wID = weaponList[i].id
        wVo = alienWeaponVoApi:getWeaponVoById(wID)

        local weaponIcon = CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponPicById(wID))
        if weaponIcon == nil then
        	weaponIcon = CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
        end
        weaponIcon:setAnchorPoint(ccp(0.5, 0))
        weaponIcon:setPosition(ccp(bgSize.width/2, 70))
        tabLayer:addChild(weaponIcon)
        
        local lvBg = CCSprite:createWithSpriteFrameName("alienWeapon_lvBg.png")
        tabLayer:addChild(lvBg)
        lvBg:setAnchorPoint(ccp(0.5,0.5))
        lvBg:setPosition(ccp(bgSize.width/2, 20))

        local lvLb = GetTTFLabel(G_LV()..wVo.lv,G_t11)
	    tabLayer:addChild(lvLb)
	    lvLb:setAnchorPoint(ccp(0.5,0.5))
        lvLb:setPosition(ccp(bgSize.width/2, 20))
        lvLb:setTag(6)

        -- lvBg:setScaleX((lvLb:getContentSize().width + 20)/lvBg:getContentSize().width)

        local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("alienWeapon_nameBg.png",CCRect(37,19,2,1),function ( ... ) end)
        tabLayer:addChild(nameBg)
        nameBg:setAnchorPoint(ccp(0.5,0.5))
        nameBg:setPosition(ccp(bgSize.width/2, 60))
        nameBg:setTag(7)

	    local weaponName = GetTTFLabelWrap(alienWeaponVoApi:getWeaponName(wID,wVo.sLv),G_getLS(20,18),CCSizeMake(G_getLS(200, 360),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    tabLayer:addChild(weaponName)
	    weaponName:setColor(alienWeaponVoApi:getWeaponLbColorByCfg(nil,wID))
	    weaponName:setAnchorPoint(ccp(0.5,0.5))
        weaponName:setPosition(ccp(bgSize.width/2, 60))
        weaponName:setTag(8)

        nameBg:setContentSize(CCSizeMake(weaponName:getContentSize().width + 20, math.max(weaponName:getContentSize().height + 25, 51)))

        tabLayer:setVisible(false)
        tabLayer:setPosition(ccp(30,tabLayerY))

		self.pageBg:addChild(tabLayer,10)
		self.pageList[i]=tabLayer

		if weaponList[i].id == self.selectedWeaponID then
			self.selectedPageIndex = i
			tabLayer:setVisible(true)
		end
	end
	-- 分页滑动
    -- 滑动之后触发页签点击
    
    if len > 1 then
	    local function updateDetail(tag)
	    	self.selectedPageIndex = tag
	        self.selectedWeaponID = weaponList[tag].id
	        self:refresh()
	    end

	    require "luascript/script/componet/pageDialog"
	    local pageLayer=pageDialog:new()
	    local isShowBg=false
	    local isShowPageBtn=true
	    pageLayer:create("panelItemBg.png",bgSize,CCRect(20, 20, 10, 10),self.pageBg,ccp(30,tabLayerY),self.layerNum,self.selectedPageIndex,self.pageList,isShowBg,isShowPageBtn,updateDetail)
    end
end

function alienWeaponDetailDialog:initBtns()
	local btnMenu = CCMenu:create()

	local btnLbSize=25
	if G_isLongLanguage() then
		btnLbSize=18
	end

	local function weaponDecompose()
    	if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		local weared = alienWeaponVoApi:checkIfWeared(self.selectedWeaponID)
		if weared == true then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage12021"),30)
		else
			require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponDecomposeDialog"
			local smallDialog=alienWeaponDecomposeDialog:new()
			smallDialog:init(self.selectedWeaponID,self.layerNum + 1,self)
		end
	end
    --分解
    self.decomposeItem=GetButtonItem("alienWeapon_btn.png","alienWeapon_btnDown.png","alienWeapon_btnDown.png",weaponDecompose,nil,getlocal("decompose"),btnLbSize)
    btnMenu:addChild(self.decomposeItem)
    if alienWeaponVoApi:checkIfWeared(self.selectedWeaponID) == true then
    	self.decomposeItem:setEnabled(false)
    end

    
    local function onUpgrade()
    	if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		alienWeaponVoApi:showAlienWeaponUpgradeDialog(self.layerNum + 1,self.selectedWeaponID,0,self)
    end
    --升级
    local upgradeItem=GetButtonItem("alienWeapon_btn.png","alienWeapon_btnDown.png","alienWeapon_btnDown.png",onUpgrade,nil,getlocal("upgradeBuild"),btnLbSize)
    btnMenu:addChild(upgradeItem)
    
    local capInSet1 = CCRect(17, 17, 1, 1)
	local function touchClick()
	end
	self.upgradeIcon=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
	self.upgradeIcon:setPosition(ccp(upgradeItem:getContentSize().width - 10,upgradeItem:getContentSize().height - 10))
	upgradeItem:addChild(self.upgradeIcon)
    

	local function onAdvance()
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        alienWeaponVoApi:showAlienWeaponUpgradeDialog(self.layerNum + 1,self.selectedWeaponID,1,self)
    end
    --进阶/强化
    local advanceItem=GetButtonItem("alienWeapon_btn.png","alienWeapon_btnDown.png","alienWeapon_btnDown.png",onAdvance,2,getlocal("upgrade"),btnLbSize)
    btnMenu:addChild(advanceItem)

	self.advanceIcon=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
	self.advanceIcon:setPosition(ccp(advanceItem:getContentSize().width - 10,advanceItem:getContentSize().height - 10))
	advanceItem:addChild(self.advanceIcon)
    
    local maxLv,limitType,upLv,allExp,oneNeedExp=alienWeaponVoApi:canMaxUpLevel(self.selectedWeaponID)
    if upLv == nil or upLv == 0 then
        self.upgradeIcon:setVisible(false)
    end

	if alienWeaponVoApi:checkIfCanAdvance(self.selectedWeaponID) == false then
		self.advanceIcon:setVisible(false)
	end


    local function onClickShareBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        --分享
        local hasAlliance=allianceVoApi:isHasAlliance()
        local weaponVo = alienWeaponVoApi:getWeaponVoById(self.selectedWeaponID)
        if hasAlliance==false then
            local sender=playerVoApi:getUid()
            local senderName=playerVoApi:getPlayerName()
            -- local level=playerVoApi:getPlayerLevel()
            -- local rank=playerVoApi:getRank()
            base.lastSendTime=base.serverTime
            local message=getlocal("alienWeapon_shareMsg",{alienWeaponVoApi:getWeaponName(self.selectedWeaponID,weaponVo.sLv)})
            -- local params={subType=1,contentType=2,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),ts=base.serverTime,vip=playerVoApi:getVipLevel(),weapon=weaponVo}--weapon玩家发布的武器
            local params = playerVoApi:getPlayerDataForChatMsg(1,2,message)
            params["weapon"]=weaponVo
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_shareSuccess"),30)
        else
            local function sendReportHandle(tag,object)
                base.lastSendTime=base.serverTime
                local channelType=tag or 1
                local sender=playerVoApi:getUid()
                local senderName=playerVoApi:getPlayerName()
                -- local level=playerVoApi:getPlayerLevel()
                -- local rank=playerVoApi:getRank()
                -- local allianceName
                -- local allianceRole
                -- if allianceVoApi:isHasAlliance() then
                --     local allianceVo=allianceVoApi:getSelfAlliance()
                --     allianceName=allianceVo.name
                --     allianceRole=allianceVo.role
                -- end
                
                local message=getlocal("alienWeapon_shareMsg",{alienWeaponVoApi:getWeaponName(self.selectedWeaponID,weaponVo.sLv)})
                -- local params={subType=channelType,contentType=2,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),weapon=weaponVo}
                local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
	            params["weapon"]=weaponVo
                local aid=playerVoApi:getPlayerAid()
                if channelType==1 then
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                elseif aid then
                    chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_shareSuccess"),30)
            end
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
            allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
        end
    end
	local shareItem=GetButtonItem("alienWeapon_btn.png","alienWeapon_btnDown.png","alienWeapon_btnDown.png",onClickShareBtn,2,getlocal("read_email_report_share"),btnLbSize)
	btnMenu:addChild(shareItem)


	btnMenu:alignItemsHorizontallyWithPadding(20)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(btnMenu)
    btnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2, self.pageBg:getPositionY() - self.pageBg:getContentSize().height - 50))
end

function alienWeaponDetailDialog:showDetail(init)
	local posY = self.pageBg:getPositionY() - self.pageBg:getContentSize().height - 100
	local weaponVo = alienWeaponVoApi:getWeaponVoById(self.selectedWeaponID)
	local weaponCfg = alienWeaponVoApi:getWeaponCfgById(self.selectedWeaponID)
	if init == true then
		local function nilFunc(hd,fn,idx)
	    end

	    local strongBg = LuaCCScale9Sprite:createWithSpriteFrameName("alienWeapon_strongBg.png",CCRect(138, 22, 2, 2),nilFunc)
	    strongBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 60, 40))
	    strongBg:setAnchorPoint(ccp(0.5,1))
	    strongBg:setPosition(ccp(self.bgLayer:getContentSize().width/2, posY))
	    self.bgLayer:addChild(strongBg,4)

	    local nameFontSize = G_t11
	    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
	        nameFontSize = 18
	    end
		self.strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{alienWeaponVoApi:getWeaponStrong(self.selectedWeaponID)}),G_t11)
		self.strongLb:setAnchorPoint(ccp(0.5,0.5))
		self.strongLb:setPosition(ccp(strongBg:getContentSize().width/2, strongBg:getContentSize().height/2))
	    strongBg:addChild(self.strongLb)

	    
	    posY = posY - strongBg:getContentSize().height - 10 - self.skillHeight
		
	    self.skillInfoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
	    self.skillInfoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, self.skillHeight))
	    self.skillInfoLayer:ignoreAnchorPointForPosition(false)
	    self.skillInfoLayer:setTouchPriority(-(self.layerNum-1)*20-3)
	    self.skillInfoLayer:setAnchorPoint(ccp(0,0))
	    self.skillInfoLayer:setPosition(ccp(30,posY))
	    self.bgLayer:addChild(self.skillInfoLayer)

	    local skillTitleBg = LuaCCSprite:createWithSpriteFrameName("attribute_title.png",nilFunc)
	    skillTitleBg:setAnchorPoint(ccp(0.5,1))
	    skillTitleBg:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.skillInfoLayer:getContentSize().height))
	    self.skillInfoLayer:addChild(skillTitleBg)

	    local skillTitleLb=GetTTFLabel(getlocal("alienWeapon_skill"),G_t11)
	    skillTitleLb:setAnchorPoint(ccp(0.5,0.5))
	    skillTitleLb:setPosition(ccp(self.skillInfoLayer:getContentSize().width/2,self.skillInfoLayer:getContentSize().height-skillTitleBg:getContentSize().height/2))
	    self.skillInfoLayer:addChild(skillTitleLb)

	    if weaponCfg.skill then
	    	self.skillName = GetTTFLabel(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv),G_t4)
			self.skillName:setAnchorPoint(ccp(0,1))
			self.skillName:setPosition(ccp(20, self.skillInfoLayer:getContentSize().height - 55))
		    self.skillInfoLayer:addChild(self.skillName)
		    -- self.skillName:setColor(G_ColorBlue)

			local skillDescTv,skillDescLb= G_LabelTableView(CCSizeMake(self.skillInfoLayer:getContentSize().width - 40,self.skillHeight - 90),alienWeaponVoApi:getWeaponSkillDesc(weaponCfg.skill,weaponVo.sLv),G_t6,kCCTextAlignmentLeft,nil)
		    self.skillDesc = skillDescLb
		    skillDescTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
		    skillDescTv:setMaxDisToBottomOrTop(70)

			skillDescTv:setPosition(ccp(20,5))
		    self.skillInfoLayer:addChild(skillDescTv)

		else
			self.noSkill = GetTTFLabel(getlocal("alienWeapon_wear_noSkill"),G_t11)
			self.noSkill:setAnchorPoint(ccp(0.5,0.5))
			self.noSkill:setPosition(ccp(self.skillInfoLayer:getContentSize().width/2, (self.skillInfoLayer:getContentSize().height - 55)/2))
		    self.skillInfoLayer:addChild(self.noSkill)
		    self.noSkill:setColor(G_ColorRed)
		end

	    self.attInfoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
	    self.attInfoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, posY - 10 - 30))
	    self.attInfoLayer:ignoreAnchorPointForPosition(false)
	    self.attInfoLayer:setTouchPriority(-(self.layerNum-1)*20-4)
	    self.attInfoLayer:setAnchorPoint(ccp(0,0))
	    self.attInfoLayer:setPosition(ccp(30,30))
	    self.bgLayer:addChild(self.attInfoLayer)

        local attStartY = self.attInfoLayer:getContentSize().height
	    local titleBg = LuaCCSprite:createWithSpriteFrameName("attribute_title.png",nilFunc)
	    titleBg:setAnchorPoint(ccp(0.5,1))
	    titleBg:setPosition(ccp((G_VisibleSizeWidth-60)/2,attStartY))
	    self.attInfoLayer:addChild(titleBg)

	    local titleLb=GetTTFLabel(getlocal("alienWeapon_addPro"),G_t11)
	    titleLb:setAnchorPoint(ccp(0.5,0.5))
	    titleLb:setPosition(ccp(self.attInfoLayer:getContentSize().width/2,attStartY-titleBg:getContentSize().height/2))
	    self.attInfoLayer:addChild(titleLb)

        attStartY = attStartY-titleBg:getContentSize().height - 10

        self:initTvData()

	    local function callBack(...)
	        return self:tvEventHandler(...)
	    end
	    local hd= LuaEventHandler:createHandler(callBack)
	    self.attTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.attInfoLayer:getContentSize().width,attStartY),nil)
	    self.attTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	    self.attTv:setAnchorPoint(ccp(0,0))
	    self.attTv:setPosition(ccp(0,5))
	    self.attInfoLayer:addChild(self.attTv)
	    self.attTv:setMaxDisToBottomOrTop(120)
	else
		self.strongLb:setString(getlocal("superEquip_infoStrong",{alienWeaponVoApi:getWeaponStrong(self.selectedWeaponID)}))

		if weaponCfg.skill then
			if self.noSkill then
				self.noSkill:setVisible(false)
			end
			if self.skillName == nil then
				self.skillName = GetTTFLabel(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv),25)
				self.skillName:setAnchorPoint(ccp(0,1))
				self.skillName:setPosition(ccp(20, self.skillInfoLayer:getContentSize().height - 55))
			    self.skillInfoLayer:addChild(self.skillName)
			    self.skillName:setColor(G_ColorBlue)
		    else
		    	self.skillName:setVisible(true)
				self.skillName:setString(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv))
            end

			if self.skillDesc == nil then
				local skillDescTv,skillDescLb= G_LabelTableView(CCSizeMake(self.skillInfoLayer:getContentSize().width - 40,self.skillHeight - 90),alienWeaponVoApi:getWeaponSkillDesc(weaponCfg.skill,weaponVo.sLv),24,kCCTextAlignmentLeft,G_ColorYellowPro)
			    self.skillDesc = skillDescLb
			    skillDescTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
			    skillDescTv:setMaxDisToBottomOrTop(70)

				skillDescTv:setPosition(ccp(20,5))
			    self.skillInfoLayer:addChild(skillDescTv)
			else
				self.skillDesc:setVisible(true)
			 	self.skillDesc:setString(alienWeaponVoApi:getWeaponSkillDesc(weaponCfg.skill,weaponVo.sLv))
			end

			
		else
			if self.skillName then
				self.skillName:setVisible(false)
			end
			if self.skillDesc then
				self.skillDesc:setVisible(false)
			end
			if self.noSkill == nil then
				self.noSkill = GetTTFLabel(getlocal("alienWeapon_wear_noSkill"),G_t5)
				self.noSkill:setAnchorPoint(ccp(0.5,0.5))
				self.noSkill:setPosition(ccp(self.skillInfoLayer:getContentSize().width/2, (self.skillInfoLayer:getContentSize().height - 55)/2))
			    self.skillInfoLayer:addChild(self.noSkill)
			    self.noSkill:setColor(G_ColorRed)
			else
				self.noSkill:setVisible(true)
			end
		end
		self:initTvData()
        self.attTv:reloadData()
	end
end

function alienWeaponDetailDialog:initTvData()
	local tmp = alienWeaponVoApi:getWeaponAttUpCfgById(self.selectedWeaponID)
	self.weaponAttUpValue = {}
	for k,v in pairs(tmp) do
		local addValue = alienWeaponVoApi:getAttValueByType(self.selectedWeaponID,v[1])
		self.weaponAttUpValue[v[1]] = addValue
	end
	self.weaponAttUpValue = alienWeaponVoApi:getStoneAttUpByWID(self.selectedWeaponID,self.weaponAttUpValue)
	self.weaponAttUpCfg = alienWeaponVoApi:formatAttUp(self.weaponAttUpValue,true)
	self.weaponAttUpCfg = alienWeaponVoApi:sortAtt(self.weaponAttUpCfg)
	self.tvNum = math.ceil(#self.weaponAttUpCfg/2)
end

function alienWeaponDetailDialog:tvEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgLayer:getContentSize().width-60,80)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width-60
        local cellHeight = 80
    	if self.weaponAttUpCfg then
    		local attIndex,attCfg
	        for k=1,2 do
                attIndex = idx * 2 + k
                attCfg = self.weaponAttUpCfg[attIndex]
                if attCfg then
		            -- 描述文字
		            local detailStr = getlocal(attCfg[4])

		            -- 属性图标
		            local function iconClick()
		            end
		            local attackSp = LuaCCSprite:createWithSpriteFrameName(attCfg[3],iconClick)
		            local iconScale= 50/attackSp:getContentSize().width
		            attackSp:setAnchorPoint(ccp(0,0.5))
		            attackSp:setPosition(ccp(20 + (cellWidth - 40)/2 * (k-1),cellHeight/2))
		            attackSp:setScale(iconScale)
		            cell:addChild(attackSp,2)

		            if attCfg[1] == "first" then
		            	local iconBg = CCSprite:createWithSpriteFrameName("blueBg.png")
		            	iconBg:setPosition(attackSp:getPositionX()+attackSp:getContentSize().width*attackSp:getScale()/2,attackSp:getPositionY())
		            	iconBg:setScale(iconScale)
		            	cell:addChild(iconBg,1)
		            end

		            -- 加成文字  GetTTFLabelWrap
		            local detailLb=GetTTFLabel(detailStr,G_t4)
		            detailLb:setAnchorPoint(ccp(0,0))
		            detailLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2+4))
		            cell:addChild(detailLb,2)

		            local attLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(attCfg[1],attCfg[2]),G_t11)
		            attLb:setAnchorPoint(ccp(0,1))
		            attLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2-4))
		            cell:addChild(attLb,2)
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
        
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
             return 0
        else
             return 1
        end
    end
end

function alienWeaponDetailDialog:refresh()
	local tabLayer = self.pageList[self.selectedPageIndex]
	if tabLayer then
	    local wVo = alienWeaponVoApi:getWeaponVoById(self.selectedWeaponID)
	    
	    local lvLb = tolua.cast(tabLayer:getChildByTag(6),"CCLabelTTF")
	    if lvLb then
		    lvLb:setString(G_LV()..wVo.lv)
		end

		local weaponName = tolua.cast(tabLayer:getChildByTag(8),"CCLabelTTF")
		if weaponName then
			weaponName:setString(alienWeaponVoApi:getWeaponName(self.selectedWeaponID,wVo.sLv))
        end

        local nameBg = tolua.cast(tabLayer:getChildByTag(7),"CCSprite")
        if nameBg then
	        nameBg:setContentSize(CCSizeMake(weaponName:getContentSize().width + 20,weaponName:getContentSize().height + 20))
	    end

	    if alienWeaponVoApi:checkIfWeared(self.selectedWeaponID) == true then
	    	self.decomposeItem:setEnabled(false)
	    else
		    self.decomposeItem:setEnabled(true)
	    end

	    local maxLv,limitType,upLv,allExp,oneNeedExp=alienWeaponVoApi:canMaxUpLevel(self.selectedWeaponID)
	    if upLv == nil or upLv == 0 then
	        self.upgradeIcon:setVisible(false)
	    else
	    	self.upgradeIcon:setVisible(true)
	    end

		if alienWeaponVoApi:checkIfCanAdvance(self.selectedWeaponID,wVo.sLv) == false then
			self.advanceIcon:setVisible(false)
		else
			self.advanceIcon:setVisible(true)
		end
	end
	self:showDetail()
end

function alienWeaponDetailDialog:closeParent()
	self:close()
	if self.parent then
		self.parent:closeParent()
		self.parent = nil
	end
end

function alienWeaponDetailDialog:dispose()
	self.pageList=nil

    self.selectedWeaponID = nil --当前页面选择显示的武器ID

    self.selectedPageIndex = nil --当前显示的页面的Index

    self.strongLb = nil
    self.skillInfoLayer = nil
    self.skillName = nil
    self.skillDesc = nil
    self.noSkill = nil
    self.attInfoLayer = nil
    self.attTv = nil

    self.skillHeight = nil --技能区域的高度

    self.upgradeIcon = nil
    self.advanceIcon = nil

    self.decomposeItem = nil

	alienWeaponVoApi:clearAlienWeaponDetailDialog()
end




