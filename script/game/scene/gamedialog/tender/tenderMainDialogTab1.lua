-- 超时空补给舰第一页  
tenderMainDialogTab1={}

function tenderMainDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.contentBg = nil
	nc.attTvWidth = nil
	nc.attData = nil
	nc.attTvNum = 0

    nc.buffTimeLb = nil

    nc.isRefreshing = false

	return nc
end

function tenderMainDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:refreshContent()

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            self:refreshContent()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("tender.buff.refresh",refreshListener)

	return self.bgLayer
end

function tenderMainDialogTab1:refreshContent()
	
	if self.contentBg~=nil then
		self.contentBg:removeFromParentAndCleanup(true)
		self.contentBg = nil
	end

	self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-45,G_VisibleSizeHeight-200))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-168)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local posY = bgHeight-5

    -- ship 背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local shipContentBg = CCSprite:create("public/tender/tender_ship_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    shipContentBg:setAnchorPoint(ccp(0.5,1))
    shipContentBg:setPosition(bgWidth/2,posY)
    self.contentBg:addChild(shipContentBg)

	-- 补给舰等级
    local levelLb = GetTTFLabel(getlocal("tender_level",{tenderVoApi:getLevel()}),G_t11)
    levelLb:setAnchorPoint(ccp(0.5,0.5))
    levelLb:setPosition(shipContentBg:getContentSize().width/2,shipContentBg:getContentSize().height-25)
    shipContentBg:addChild(levelLb)

    local function infoHandler()
    	PlayEffect(audioCfg.mouseClick)
    	local tabStr={"\n",getlocal("tender_ship_info_5"),getlocal("tender_ship_info_4"),getlocal("tender_ship_info_2",{tenderCfg.main.maxLevel}),getlocal("tender_ship_info_1"),"\n"}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(shipContentBg:getContentSize().width-25,levelLb:getPositionY()-25)

    local nowExp = tenderVoApi:getExp()
    local needExp = tenderVoApi:getLevelUpNeedExp()

    local function expHandler()
    	PlayEffect(audioCfg.mouseClick)
        if tenderVoApi:getExp()<tenderVoApi:getLevelUpNeedExp() then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_exp_not_enough"),30)
            do return end
        end
        if tenderVoApi:getLevel()>=tenderCfg.main.maxLevel then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_max_level"),30)
            do return end
        end
        local function requestCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_upgrade_success"),30)
            self:refreshContent()
        end
        tenderVoApi:requestLevelUp(requestCallBack)
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
            if otherGuideMgr.curStep==81 then
                otherGuideMgr:toNextStep(82)
            end
        end
    end
    local expItemName = getlocal("upgradeBuild")
    if tenderVoApi:getLevel()>=tenderCfg.main.maxLevel then
        expItemName = getlocal("alliance_lvmax")
    end
    local expItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",expHandler,nil,expItemName,25)
    expItem:setAnchorPoint(ccp(0.5,0))
    expItem:setPosition(shipContentBg:getContentSize().width/2,15)
    expItem:setScale(0.8)
    if tenderVoApi:getLevel()>=tenderCfg.main.maxLevel then
        expItem:setEnabled(false)
    end

    -- 当前经验值
    local expLb = GetTTFLabel(getlocal("tender_exp",{FormatNumber(nowExp),FormatNumber(needExp)}),G_t11)
    expLb:setAnchorPoint(ccp(0.5,0))
    expLb:setPosition(shipContentBg:getContentSize().width/2,expItem:getPositionY()+expItem:getContentSize().height*0.85+10)
    shipContentBg:addChild(expLb,1)
    if nowExp>=needExp then
        expLb:setColor(G_ColorEquipGreen)
    else
        expLb:setColor(G_ColorRedFlower)
        expItem:setEnabled(false)
    end

    local function addExpHandler()
    	PlayEffect(audioCfg.mouseClick)
        tenderVoApi:showGetExpSmallDialog(self.layerNum+1,self.parent)
    end
    local addExpItem=GetButtonItem("acc_more_btn.png","acc_more_btnDown.png","acc_more_btnDown.png",addExpHandler)
    addExpItem:setAnchorPoint(ccp(0,0.5))
    addExpItem:setPosition(expLb:getPositionX()+expLb:getContentSize().width/2+20,expLb:getPositionY()+expLb:getContentSize().height/2)
    addExpItem:setScale(0.8)

    local expMenu=CCMenu:createWithItem(expItem)
    expMenu:addChild(infoItem)
    expMenu:addChild(addExpItem)
    expMenu:setPosition(0,0)
    expMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    shipContentBg:addChild(expMenu,1)

    local shipSp = CCSprite:createWithSpriteFrameName("tender_ship.png")
    shipSp:setAnchorPoint(ccp(0.5,0.5))
    shipSp:setPosition(shipContentBg:getContentSize().width/2,shipContentBg:getContentSize().height/2+30)
    shipSp:setScale(0.9)
    shipContentBg:addChild(shipSp)

    posY = posY - shipContentBg:getContentSize().height - 10

    local function gotoUsePropHandler()
        if tenderVoApi:getUsedPropData()==nil then
            tenderVoApi:showPropDialog(self.layerNum+1,1)
        end
    end
    -- 补给品 背景
    local buffContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),gotoUsePropHandler)
    buffContentBg:setContentSize(CCSizeMake(bgWidth,160))
    buffContentBg:setAnchorPoint(ccp(0.5,1))
    buffContentBg:setPosition(bgWidth/2,posY)
    buffContentBg:setTouchPriority(-(self.layerNum-1)*20-3)
    self.contentBg:addChild(buffContentBg)

    local buffEffectBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    buffEffectBg:setAnchorPoint(ccp(0.5,1))
    buffEffectBg:setPosition(buffContentBg:getContentSize().width/2,buffContentBg:getContentSize().height)
    buffContentBg:addChild(buffEffectBg)

    -- 补给品效果
    local buffEffectLb = GetTTFLabel(getlocal("tender_buff_effect"),G_t11)
    buffEffectLb:setAnchorPoint(ccp(0.5,0.5))
    buffEffectLb:setPosition(buffEffectBg:getContentSize().width/2,buffEffectBg:getContentSize().height/2+5)
    buffEffectBg:addChild(buffEffectLb)

    local propBuff = tenderVoApi:getUsedPropData()
    local propBuffTime = tenderVoApi:getUsedPropTime()
    -- 补给品剩余时间
    local buffLeftTime = propBuffTime-base.serverTime
    if propBuff and buffLeftTime>0 then
        -- 补给品配置
        local propBuffCfg = tenderVoApi:getPropCfg(propBuff[1])--tenderSkillCfg.compose[propBuff[1]]

        -- 补给品icon
        local buffIcon = CCSprite:createWithSpriteFrameName(propBuffCfg.icon)
        buffIcon:setAnchorPoint(ccp(0,0.5))
        buffIcon:setPosition(20,buffContentBg:getContentSize().height/2-5)
        buffContentBg:addChild(buffIcon)

        local buffStr = ""
        local attTb = tenderVoApi:getTenderPropAtt(propBuff[1],propBuff[2])
        for k,v in pairs(attTb) do
            local nameStr = tenderVoApi:getBuffNameByAttKey(v)
            local attValueUp = propBuffCfg.attMul
            local upgradeUp = tenderVoApi:getUpgradeAttUpByAttKey(v)
            if upgradeUp>0 then
                attValueUp = attValueUp + upgradeUp
            end
            --补给舰buff解锁判断
            if tenderTechVoApi:getAllTechLv() >= 4 then
                attValueUp = attValueUp + attValueUp * tenderTechVoApi.techCfg.buffList[4].value
            end
            nameStr = getlocal("tender_prop_used_att1",{nameStr,attValueUp})
            if buffStr=="" then
                buffStr = nameStr
            else
                buffStr = buffStr..","..nameStr
            end
        end
        buffStr = getlocal("tender_prop_used_att",{buffStr})
        local skillNameStr,skillDescStr = tenderVoApi:getSkillNameAndDesc(propBuff[3])
        skillDescStr = skillNameStr..":"..skillDescStr
        local cellHeight = 0
        local tmpLb = G_getRichTextLabel(buffStr,nil,G_t11,(bgWidth-80),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
        if tmpLb.getRichTextHeight~=nil then
            cellHeight = cellHeight + tmpLb:getRichTextHeight()*0.85
        else
            cellHeight = cellHeight + tmpLb:getContentSize().height*0.85
        end
        tmpLb = GetTTFLabelWrap(skillDescStr,G_t11,CCSizeMake(bgWidth-160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        cellHeight = cellHeight + tmpLb:getContentSize().height + 15
        local function eventHandler1(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return 1
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(bgWidth-160,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local buffStrLb = G_getRichTextLabel(buffStr,nil,G_t11,(bgWidth-80),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
                buffStrLb:setAnchorPoint(ccp(0,1))
                buffStrLb:setPosition(0,cellHeight-5)
                buffStrLb:setScale(0.85)
                cell:addChild(buffStrLb)

                local skillDescLb = GetTTFLabelWrap(skillDescStr,G_t11,CCSizeMake(bgWidth-160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                skillDescLb:setAnchorPoint(ccp(0,0))
                skillDescLb:setPosition(0,5)
                cell:addChild(skillDescLb)

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local function eventHandlerTv(...)
            return eventHandler1(...)
        end
        local hd1= LuaEventHandler:createHandler(eventHandlerTv)
        local buffSkillTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(bgWidth-160,buffIcon:getContentSize().height+10),nil)
        buffSkillTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        buffSkillTv:setMaxDisToBottomOrTop(30)
        buffSkillTv:setAnchorPoint(ccp(0,0))
        buffSkillTv:setPosition(buffIcon:getPositionX()+buffIcon:getContentSize().width+10,10)
        buffContentBg:addChild(buffSkillTv)

        -- 补给品剩余时间
        self.buffTimeLb = GetTTFLabel("",G_t11)
        self.buffTimeLb:setAnchorPoint(ccp(1,0.5))
        self.buffTimeLb:setPosition(buffContentBg:getContentSize().width-15,buffContentBg:getContentSize().height-25)
        buffContentBg:addChild(self.buffTimeLb)
    else
        -- 补给品icon
        local buffIcon = GraySprite:createWithSpriteFrameName("blueBg.png")
        buffIcon:setAnchorPoint(ccp(0,0.5))
        buffIcon:setPosition(25,buffContentBg:getContentSize().height/2-20)
        buffContentBg:addChild(buffIcon)

        local addIcon = CCSprite:createWithSpriteFrameName("tender_prop_null.png")
        addIcon:setPosition(getCenterPoint(buffIcon))
        buffIcon:addChild(addIcon)

        -- 无
        local noPropBuffLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_t11,CCSizeMake(bgWidth-160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noPropBuffLb:setAnchorPoint(ccp(0.5,0.5))
        noPropBuffLb:setPosition(buffContentBg:getContentSize().width/2,buffIcon:getPositionY())
        buffContentBg:addChild(noPropBuffLb)
    end
    

    posY = posY - buffContentBg:getContentSize().height - 10

    -- 属性数据 背景
    local attContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    attContentBg:setContentSize(CCSizeMake(bgWidth,bgHeight-5-shipContentBg:getContentSize().height-10-buffContentBg:getContentSize().height-5-90))
    attContentBg:setAnchorPoint(ccp(0.5,1))
    attContentBg:setPosition(bgWidth/2,posY)
    self.contentBg:addChild(attContentBg)

    local attTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    attTitleBg:setAnchorPoint(ccp(0.5,1))
    attTitleBg:setPosition(attContentBg:getContentSize().width/2,attContentBg:getContentSize().height)
    attContentBg:addChild(attTitleBg)

    -- 属性加成
    local attTitleLb = GetTTFLabel(getlocal("tender_buff_add"),G_t11)
    attTitleLb:setAnchorPoint(ccp(0.5,0.5))
    attTitleLb:setPosition(attTitleBg:getContentSize().width/2,attTitleBg:getContentSize().height/2+5)
    attTitleBg:addChild(attTitleLb)

    self.attTvWidth = attContentBg:getContentSize().width
    self.attData = tenderVoApi:getSortAtt(tenderVoApi:getAttCfg())
    self.attTvNum = SizeOfTable(self.attData)
    -- 属性tv
    local function tvCallBack(...)
	   	return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(tvCallBack)
	self.attTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(attContentBg:getContentSize().width,attContentBg:getContentSize().height-10-50),nil)
	self.attTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.attTv:setPosition(ccp(0,5))
	attContentBg:addChild(self.attTv)
	self.attTv:setMaxDisToBottomOrTop(80)

    local function upgradeHandler()
    	PlayEffect(audioCfg.mouseClick)
        tenderVoApi:showUpgradeSmallDialog(self.layerNum+1,self)
    end
    local upgradeItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",upgradeHandler,nil,getlocal("upgrade"),23)
    upgradeItem:setAnchorPoint(ccp(0.5,0.5))
    upgradeItem:setPosition(bgWidth/2,35)
    local upgradeMenu=CCMenu:createWithItem(upgradeItem)
    upgradeMenu:setPosition(0,0)
    upgradeMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.contentBg:addChild(upgradeMenu)

    base:addNeedRefresh(self)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tenderMainDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return math.ceil(self.attTvNum/2) 
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.attTvWidth,60)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

        local propBuff = tenderVoApi:getUsedPropData()
        local propBuffCfg,attTb,attIndexTb = nil,nil,nil
        if propBuff then
            propBuffCfg = tenderVoApi:getPropCfg(propBuff[1])--tenderSkillCfg.compose[propBuff[1]]
            -- 需要放大的属性
            attTb,attIndexTb = tenderVoApi:getTenderPropAtt(propBuff[1],propBuff[2])
        end

		for k=1,2 do
			local index = idx*2+k
			local cellData = self.attData[index]
			if cellData then
				local cfg = tenderVoApi:getBuffEffectCfgByAttKey(cellData.key)
				if cfg then
					local iconSp = CCSprite:createWithSpriteFrameName(cfg.icon)
					local iconScale = 50/iconSp:getContentSize().height
					iconSp:setScale(iconScale)
					iconSp:setPosition(60+(k-1)*(self.attTvWidth/2-25),30)
					cell:addChild(iconSp)

					local attNameLb = GetTTFLabelWrap(getlocal(cfg.name),20,CCSizeMake((self.attTvWidth-180)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				    attNameLb:setAnchorPoint(ccp(0,1))
				    attNameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2+5,iconSp:getPositionY()+iconSp:getContentSize().height*iconScale/2)
				    cell:addChild(attNameLb)

                    local valueStr = ""
                    local addValue = cellData.value
                    if attIndexTb and attIndexTb[index]==1 then
                        local attUp = propBuffCfg.attMul
                        local upgradeUp = tenderVoApi:getUpgradeAttUpByAttKey(cellData.key)
                        if upgradeUp>0 then
                            attUp = attUp + upgradeUp
                        end
                        --补给舰buff解锁判断
                        if tenderTechVoApi:getAllTechLv() >= 4 then
                            attUp = attUp + attUp * tenderTechVoApi.techCfg.buffList[4].value
                        end
                        addValue = addValue*attUp
                    end
                    if cellData.key=="arp" or cellData.key=="armor" then
                        valueStr = "+"..(addValue)
                    else
                        valueStr = ("+"..(addValue*100).."%")
                    end
				    local attValueLb = GetTTFLabelWrap(valueStr,20,CCSizeMake((self.attTvWidth-180)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
				    attValueLb:setAnchorPoint(ccp(0,0))
				    attValueLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2+5,iconSp:getPositionY()-iconSp:getContentSize().height*iconScale/2)
				    cell:addChild(attValueLb)

                    if attIndexTb and attIndexTb[index]==1 then
                        attValueLb:setColor(G_ColorEquipBlue) 
                    else
                        attValueLb:setColor(G_ColorWhite)
                    end
				end
			end
		end

		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function tenderMainDialogTab1:tick()
    if self.isRefreshing==true then
        do return end
    end
	if self.buffTimeLb then
        local propBuffTime = tenderVoApi:getUsedPropTime()
        local leftTime = propBuffTime-base.serverTime
        if leftTime>0 then
            self.buffTimeLb:setVisible(true)
            self.buffTimeLb:setString(GetTimeForItemStrState(leftTime))
        else
            self.isRefreshing = true
            self:refreshContent()
            self.isRefreshing = false
        end
    end
end

function tenderMainDialogTab1:dispose()

    eventDispatcher:removeEventListener("tender.buff.refresh",self.refreshListener)

	base:removeFromNeedRefresh(self)
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.contentBg = nil
	self.attTvWidth = nil
    self.attData = nil
    self.buffTimeLb = nil
    self.isRefreshing = nil

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/tender/tender_ship_bg.jpg")
end